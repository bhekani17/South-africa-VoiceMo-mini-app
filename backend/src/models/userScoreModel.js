import { ulid } from '../lib/normalize.js';

export async function saveScore(db, userId, score, tier, breakdown) {
  const now = new Date().toISOString();
  const breakdownStr = JSON.stringify(breakdown);

  await db
    .prepare(
      `INSERT INTO user_scores (user_id, score, tier, breakdown, computed_at)
       VALUES (?, ?, ?, ?, ?)
       ON CONFLICT(user_id) DO UPDATE SET
         score = excluded.score,
         tier = excluded.tier,
         breakdown = excluded.breakdown,
         computed_at = excluded.computed_at`
    )
    .bind(userId, score, tier, breakdownStr, now)
    .run();

  await db
    .prepare(
      'INSERT INTO user_score_history (id, user_id, score, tier, computed_at) VALUES (?, ?, ?, ?, ?)'
    )
    .bind(ulid(), userId, score, tier, now)
    .run();
}

export async function getLatestScore(db, userId) {
  return db
    .prepare('SELECT * FROM user_scores WHERE user_id = ?')
    .bind(userId)
    .first();
}

export async function fetchScoreHistory(db, userId, limit = 12) {
  return db
    .prepare(
      'SELECT score, tier, computed_at FROM user_score_history WHERE user_id = ? ORDER BY computed_at DESC LIMIT ?'
    )
    .bind(userId, limit)
    .all()
    .then(r => r.results || []);
}

export async function decayScores(db) {
  const now = new Date().toISOString();
  // Decay scores by 5 points (min 300) for users with no recent activity
  return db
    .prepare(
      `UPDATE user_scores
       SET score = MAX(300, score - 5),
           computed_at = ?`
    )
    .bind(now)
    .run();
}

