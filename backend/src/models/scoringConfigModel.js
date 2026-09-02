export async function getScoringWeights(db) {
  const r = await db
    .prepare('SELECT category, weight FROM scoring_config WHERE active = 1')
    .all();
  const weights = {};
  for (const row of r.results || []) {
    weights[row.category] = row.weight;
  }
  return weights;
}

export async function getAllScoringConfig(db) {
  return db
    .prepare('SELECT * FROM scoring_config ORDER BY category')
    .all()
    .then(r => r.results || []);
}

export async function updateScoringConfig(db, category, weight) {
  return db
    .prepare(
      `INSERT INTO scoring_config (category, weight, active, updated_at)
       VALUES (?, ?, 1, datetime('now'))
       ON CONFLICT(category) DO UPDATE SET
         weight = excluded.weight,
         updated_at = excluded.updated_at`
    )
    .bind(category, weight)
    .run();
}

export async function getTierLimits(db) {
  return db
    .prepare('SELECT * FROM tier_limits ORDER BY min_score')
    .all()
    .then(r => r.results || []);
}

export async function getTierLimit(db, tier) {
  return db
    .prepare('SELECT * FROM tier_limits WHERE tier = ?')
    .bind(tier)
    .first();
}

export async function updateTierLimit(db, tier, updates) {
  const validFields = ['min_score', 'max_score', 'max_amount', 'interest_rate', 'instant_approval'];
  const filtered = Object.fromEntries(
    Object.entries(updates).filter(([k]) => validFields.includes(k))
  );
  if (Object.keys(filtered).length === 0) return;
  const fields = Object.keys(filtered).map(k => `${k} = ?`).join(', ');
  const values = Object.values(filtered);
  return db
    .prepare(`UPDATE tier_limits SET ${fields} WHERE tier = ?`)
    .bind(...values, tier)
    .run();
}
