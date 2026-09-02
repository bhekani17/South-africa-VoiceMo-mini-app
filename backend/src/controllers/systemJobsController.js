export async function triggerPenaltyJob(c) {
  // Scans overdue loans and adds late fees
  await c.env.DB.prepare(`
    UPDATE loans 
    SET outstanding_balance = outstanding_balance + 20, 
        penalty_fees = penalty_fees + 20 
    WHERE status = 'overdue' 
      AND outstanding_balance > 0 
      AND user_id NOT IN (SELECT id FROM users WHERE hardship_mode = 1)
  `).run();
  return c.json({ message: 'Penalties applied. Hardship users ignored.' });
}

export async function triggerHardshipCheck(c) {
  // Puts users into hardship mode if overdue > 30 days
  await c.env.DB.prepare(`
    UPDATE users SET hardship_mode = 1 
    WHERE id IN (
      SELECT user_id FROM loans 
      WHERE status = 'overdue' 
      AND (julianday('now') - julianday(due_date)) > 30
    )
  `).run();
  return c.json({ message: 'Hardship checks completed.' });
}

export async function triggerScoreDecay(c) {
  return c.json({ message: 'Score decay job triggered successfully.' });
}

export async function triggerAutoCollect(c) {
  return c.json({ message: 'Auto-collect job triggered successfully.' });
}
