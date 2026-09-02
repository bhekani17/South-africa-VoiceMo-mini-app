import { ulid } from '../lib/normalize.js';

export async function createLoanRecord(db, userId, tier, principal, interestRate) {
  const id = ulid();
  const now = new Date().toISOString();
  const totalDue = parseFloat((principal * (1 + interestRate)).toFixed(2));
  const dueDate = new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString();

  await db
    .prepare(
      `INSERT INTO loans
         (id, user_id, tier_at_issuance, principal, interest_rate, total_due, status, due_date, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, ?, 'pending', ?, ?, ?)`
    )
    .bind(id, userId, tier, principal, interestRate, totalDue, dueDate, now, now)
    .run();

  return { id, user_id: userId, tier_at_issuance: tier, principal, interest_rate: interestRate, total_due: totalDue, status: 'pending', due_date: dueDate, created_at: now };
}

export async function markLoanDisbursed(db, loanId, disbursedRef) {
  return db
    .prepare(
      `UPDATE loans
         SET status = 'disbursed',
             disbursed_ref = ?,
             outstanding_balance = total_due,
             disbursed_at = datetime('now'),
             updated_at = datetime('now')
       WHERE id = ?`
    )
    .bind(disbursedRef, loanId)
    .run();
}

export async function getLoan(db, loanId) {
  return db.prepare('SELECT * FROM loans WHERE id = ?').bind(loanId).first();
}

export async function getUserLoans(db, userId) {
  return db
    .prepare('SELECT * FROM loans WHERE user_id = ? ORDER BY created_at DESC')
    .bind(userId)
    .all()
    .then(r => r.results || []);
}

export async function getActiveLoans(db, userId) {
  return db
    .prepare(`SELECT * FROM loans WHERE user_id = ? AND status IN ('disbursed','repaying')`)
    .bind(userId)
    .all()
    .then(r => r.results || []);
}

export async function hasActiveDefault(db, userId) {
  const r = await db
    .prepare(`SELECT COUNT(*) as cnt FROM loans WHERE user_id = ? AND status = 'defaulted'`)
    .bind(userId)
    .first();
  return (r?.cnt || 0) > 0;
}

export async function getLoanHistory(db, userId) {
  return db
    .prepare('SELECT * FROM loans WHERE user_id = ? ORDER BY created_at ASC')
    .bind(userId)
    .all()
    .then(r => r.results || []);
}

export async function getLoanRepayments(db, loanId) {
  return db
    .prepare('SELECT * FROM loan_repayments WHERE loan_id = ? ORDER BY created_at ASC')
    .bind(loanId)
    .all()
    .then(r => r.results || []);
}

export async function createRepaymentRecord(db, loanId, amount, collectionsRef) {
  const id = ulid();
  const now = new Date().toISOString();

  await db
    .prepare(
      `INSERT INTO loan_repayments (id, loan_id, amount, status, collections_ref, created_at)
       VALUES (?, ?, ?, 'completed', ?, ?)`
    )
    .bind(id, loanId, amount, collectionsRef || null, now)
    .run();

  const loan = await getLoan(db, loanId);
  if (loan) {
    const repayments = await getLoanRepayments(db, loanId);
    const totalPaid = repayments.reduce((s, r) => s + r.amount, 0);
    const newStatus = totalPaid >= loan.total_due ? 'completed' : 'repaying';
    await db
      .prepare(`UPDATE loans SET status = ?, updated_at = datetime('now') WHERE id = ?`)
      .bind(newStatus, loanId)
      .run();
  }

  return { id, loan_id: loanId, amount, status: 'completed', collections_ref: collectionsRef, created_at: now };
}
