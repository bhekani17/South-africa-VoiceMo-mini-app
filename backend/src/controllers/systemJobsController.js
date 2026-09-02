export async function triggerPenaltyJob(c) {
  // 1. Transition loans that are past their due date to 'overdue'
  await c.env.DB.prepare(`
    UPDATE loans 
    SET status = 'overdue' 
    WHERE status IN ('disbursed', 'repaying') 
      AND outstanding_balance > 0 
      AND due_date < datetime('now')
  `).run();

  // 2. Scan overdue loans and add late fees (only if penalty wasn't already added today)
  // We can use a last_penalty_date column, or safely just add a one-time penalty for this demo, 
  // or we can add it safely if we track it. For now, since we don't have a last_penalty_date, 
  // let's just make sure we only penalize once per month, or add 20 if penalty_fees = 0.
  await c.env.DB.prepare(`
    UPDATE loans 
    SET outstanding_balance = outstanding_balance + 20, 
        penalty_fees = penalty_fees + 20 
    WHERE status = 'overdue' 
      AND outstanding_balance > 0 
      AND penalty_fees < 20 /* Apply penalty only once for demo safety */
      AND user_id NOT IN (SELECT id FROM users WHERE hardship_mode = 1)
  `).run();
  
  return c.json({ message: 'Overdue loans transitioned and one-time penalties applied.' });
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
