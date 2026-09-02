import { getLoan } from '../models/loanModel.js';

export async function handleQueueBatch(batch, env) {
  const { DB } = env;
  const insertStmts = [];

  for (const msg of batch.messages) {
    try {
      const { type, payload } = msg.body;

      if (type !== 'TRANSACTION_EVENT') {
        msg.ack();
        continue;
      }

      // Record transaction
      insertStmts.push(
        DB.prepare(
          `INSERT OR IGNORE INTO transaction_events
             (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
        ).bind(
          payload.id,
          payload.user_id,
          payload.type,
          payload.amount,
          payload.currency,
          payload.counterparty_id || null,
          payload.status,
          payload.reference_id,
          payload.raw_payload || null,
          payload.created_at
        )
      );

      // Handle Ledger Updates
      const loanId = extractLoanRef(payload.raw_payload);
      if (loanId) {
        const loan = await getLoan(DB, loanId);
        if (loan) {
          if (payload.type === 'disbursement') {
            if (payload.status === 'SUCCESSFUL') {
              insertStmts.push(DB.prepare(`UPDATE loans SET status = 'disbursed', disbursed_at = datetime('now'), outstanding_balance = total_due WHERE id = ?`).bind(loan.id));
            } else if (payload.status === 'FAILED' || payload.status === 'REJECTED') {
              insertStmts.push(DB.prepare(`UPDATE loans SET status = 'failed' WHERE id = ?`).bind(loan.id));
            }
          } 
          else if (payload.type === 'collection') {
            if (payload.status === 'SUCCESSFUL') {
              // Mark pending repayment as completed
              insertStmts.push(DB.prepare(`UPDATE loan_repayments SET status = 'completed' WHERE collections_ref = ?`).bind(payload.reference_id));
              
              // Atomic ledger math
              insertStmts.push(
                DB.prepare(`
                  UPDATE loans 
                  SET amount_settled = coalesce(amount_settled, 0) + ?,
                      outstanding_balance = MAX(0, outstanding_balance - ?),
                      status = CASE WHEN outstanding_balance - ? <= 0 THEN 'paid' ELSE 'repaying' END,
                      updated_at = datetime('now')
                  WHERE id = ?
                `).bind(payload.amount, payload.amount, payload.amount, loan.id)
              );
              
              // Award XP
              insertStmts.push(
                DB.prepare(`UPDATE users SET xp = xp + 30 WHERE id = (SELECT user_id FROM loans WHERE id = ? AND outstanding_balance <= 0)`)
                .bind(loan.id)
              );
            } else if (payload.status === 'FAILED' || payload.status === 'REJECTED') {
              insertStmts.push(DB.prepare(`UPDATE loan_repayments SET status = 'failed' WHERE collections_ref = ?`).bind(payload.reference_id));
            }
          }
        }
      }

      msg.ack();
    } catch (err) {
      console.error('[txnEventConsumer] Error processing message:', err);
      msg.retry();
    }
  }

  if (insertStmts.length > 0) {
    await DB.batch(insertStmts);
  }
}

function extractLoanRef(rawPayload) {
  if (!rawPayload) return null;
  try {
    const p = JSON.parse(rawPayload);
    // In requestToPay and disburseLoan, we set externalId to loanId
    return p.externalId || null;
  } catch {
    return null;
  }
}
