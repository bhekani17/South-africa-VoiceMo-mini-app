export async function insertTransactionEvent(db, event) {
  return db
    .prepare(
      `INSERT OR IGNORE INTO transaction_events
         (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
    )
    .bind(
      event.id,
      event.user_id,
      event.type,
      event.amount,
      event.currency,
      event.counterparty_id || null,
      event.status,
      event.reference_id,
      event.raw_payload || null,
      event.created_at
    )
    .run();
}

export async function getEventsSince(db, userId, days = 30) {
  const since = new Date(Date.now() - days * 24 * 60 * 60 * 1000).toISOString();
  return db
    .prepare(
      'SELECT * FROM transaction_events WHERE user_id = ? AND created_at >= ? ORDER BY created_at ASC'
    )
    .bind(userId, since)
    .all()
    .then(r => r.results || []);
}

export async function getAllEvents(db, userId) {
  return db
    .prepare('SELECT * FROM transaction_events WHERE user_id = ? ORDER BY created_at ASC')
    .bind(userId)
    .all()
    .then(r => r.results || []);
}

export async function countUserTransactions(db, userId) {
  const r = await db
    .prepare('SELECT COUNT(*) as cnt FROM transaction_events WHERE user_id = ?')
    .bind(userId)
    .first();
  return r?.cnt || 0;
}

export async function getFirstEventDate(db, userId) {
  const r = await db
    .prepare('SELECT MIN(created_at) as first FROM transaction_events WHERE user_id = ?')
    .bind(userId)
    .first();
  return r?.first || null;
}

export async function getAllUserIds(db) {
  const r = await db
    .prepare('SELECT DISTINCT user_id FROM transaction_events')
    .all();
  return (r.results || []).map(row => row.user_id);
}
