import { verifyWebhookSignature } from '../lib/auth.js';
import { getLoan, createRepaymentRecord } from '../models/loanModel.js';
import { normalizeCollectionPayload, normalizeDisbursementPayload } from '../services/ingestionService.js';
import { ulid } from '../lib/normalize.js';

/**
 * MoMo webhook handler.
 * MTN calls this URL (configured as X-Callback-Url) when a payment status changes.
 * Handles collection (RequestToPay) and disbursement (Transfer) callbacks.
 */
export async function handleMomoWebhook(c) {
  try {
    const body = await c.req.json();
    const secret = c.env.MOMO_WEBHOOK_SECRET || '';

    // Signature verification — only in prod (secret configured)
    if (secret) {
      const valid = await verifyWebhookSignature(c.req.raw, secret);
      if (!valid) {
        return c.json({ error: 'INVALID_SIGNATURE' }, 401);
      }
    }

    const referenceId = body.referenceId || body.financialTransactionId || body.externalId;
    const status = (body.status || '').toUpperCase();
    const product = c.req.query('product') || 'collection';

    console.log(`[webhook] ${product} callback — ref: ${referenceId}, status: ${status}`);

    if (product === 'collection' || body.payer) {
      await handleCollectionWebhook(c.env.DB, body, referenceId, status);
    } else if (product === 'disbursement' || body.payee) {
      await handleDisbursementWebhook(c.env.DB, body, referenceId, status);
    } else {
      // Detect by payload shape
      if (body.payer?.partyId) {
        await handleCollectionWebhook(c.env.DB, body, referenceId, status);
      } else {
        await handleDisbursementWebhook(c.env.DB, body, referenceId, status);
      }
    }

    return c.json({ received: true, referenceId, status });
  } catch (err) {
    console.error('[webhook] Error processing callback:', err.message);
    // Always return 200 to MoMo so they don't retry indefinitely
    return c.json({ received: true, error: err.message }, 200);
  }
}

async function handleCollectionWebhook(db, body, referenceId, status) {
  if (status !== 'SUCCESSFUL') return;

  // Find a loan whose repayment ref matches
  const amount = parseFloat(body.amount || 0);
  const userId = body.payer?.partyId || null;

  // Store the raw webhook event for auditing
  try {
    const normalised = normalizeCollectionPayload(body);
    await db.prepare(
      `INSERT OR IGNORE INTO transaction_events
         (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
       VALUES (?, ?, 'collection', ?, 'ZAR', ?, 'SUCCESSFUL', ?, ?, datetime('now'))`
    ).bind(
      normalised.id, userId || 'unknown', amount,
      referenceId, referenceId, JSON.stringify(body)
    ).run();
  } catch (e) {
    console.warn('[webhook] Could not store collection event:', e.message);
  }

  // Try to match to a loan repayment that was PENDING
  if (referenceId) {
    try {
      const pending = await db.prepare(
        `SELECT * FROM loan_repayments WHERE collections_ref = ? AND status = 'pending'`
      ).bind(referenceId).first();

      if (pending) {
        await db.prepare(
          `UPDATE loan_repayments SET status = 'completed', updated_at = datetime('now') WHERE id = ?`
        ).bind(pending.id).run();

        // Recheck if loan is now fully paid
        const loan = await getLoan(db, pending.loan_id);
        if (loan) {
          const repayments = await db.prepare(
            `SELECT SUM(amount) as total FROM loan_repayments WHERE loan_id = ? AND status = 'completed'`
          ).bind(pending.loan_id).first();
          const totalPaid = repayments?.total || 0;
          if (totalPaid >= loan.total_due) {
            await db.prepare(
              `UPDATE loans SET status = 'completed', updated_at = datetime('now') WHERE id = ?`
            ).bind(pending.loan_id).run();
          } else {
            await db.prepare(
              `UPDATE loans SET status = 'repaying', outstanding_balance = total_due - ?, updated_at = datetime('now') WHERE id = ?`
            ).bind(totalPaid, pending.loan_id).run();
          }
        }
      }
    } catch (e) {
      console.warn('[webhook] Loan repayment match failed:', e.message);
    }
  }
}

async function handleDisbursementWebhook(db, body, referenceId, status) {
  if (!referenceId) return;

  // Find loan by disbursed_ref
  const loan = await db.prepare(
    `SELECT * FROM loans WHERE disbursed_ref LIKE ?`
  ).bind(`%${referenceId}%`).first();

  if (!loan) return;

  if (status === 'SUCCESSFUL' && loan.status === 'pending_disbursement') {
    await db.prepare(
      `UPDATE loans SET status = 'disbursed', disbursed_at = datetime('now'), updated_at = datetime('now') WHERE id = ?`
    ).bind(loan.id).run();
  } else if (status === 'FAILED') {
    await db.prepare(
      `UPDATE loans SET status = 'failed', updated_at = datetime('now') WHERE id = ?`
    ).bind(loan.id).run();
  }

  // Store disbursement event
  try {
    const normalised = normalizeDisbursementPayload(body);
    await db.prepare(
      `INSERT OR IGNORE INTO transaction_events
         (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
       VALUES (?, ?, 'disbursement', ?, 'ZAR', ?, ?, ?, ?, datetime('now'))`
    ).bind(
      normalised.id, loan.user_id, normalised.amount,
      referenceId, status, referenceId, JSON.stringify(body)
    ).run();
  } catch (e) {
    console.warn('[webhook] Could not store disbursement event:', e.message);
  }
}
