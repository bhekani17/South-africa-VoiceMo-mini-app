import { getLoan, createRepaymentRecord } from '../models/loanModel.js';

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

      // If this looks like a loan repayment, record it
      const loanRef = extractLoanRef(payload.raw_payload);
      if (loanRef) {
        const loan = await getLoan(DB, loanRef);
        if (loan && ['disbursed', 'repaying'].includes(loan.status)) {
          await createRepaymentRecord(DB, loan.id, payload.amount, payload.reference_id);
        }
      }

      // Append-only insert (OR IGNORE to handle duplicates gracefully)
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
    const note = p.payerMessage || p.payeeNote || '';
    const match = note.match(/loan[:\s]+([A-Z0-9]+)/i);
    return match?.[1] || null;
  } catch {
    return null;
  }
}
