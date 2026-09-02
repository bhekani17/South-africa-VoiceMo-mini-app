export async function upsertUserFeatures(db, userId, features) {
  return db
    .prepare(
      `INSERT INTO user_features
         (user_id, avg_monthly_inflow, inflow_regularity, balance_floor_ratio,
          txn_frequency_30d, bill_payment_ontime_rate, repayment_success_rate,
          account_age_days, kyc_tier, computed_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
       ON CONFLICT(user_id) DO UPDATE SET
         avg_monthly_inflow       = excluded.avg_monthly_inflow,
         inflow_regularity        = excluded.inflow_regularity,
         balance_floor_ratio      = excluded.balance_floor_ratio,
         txn_frequency_30d        = excluded.txn_frequency_30d,
         bill_payment_ontime_rate = excluded.bill_payment_ontime_rate,
         repayment_success_rate   = excluded.repayment_success_rate,
         account_age_days         = excluded.account_age_days,
         kyc_tier                 = excluded.kyc_tier,
         computed_at              = excluded.computed_at`
    )
    .bind(
      userId,
      features.avg_monthly_inflow,
      features.inflow_regularity,
      features.balance_floor_ratio,
      features.txn_frequency_30d,
      features.bill_payment_ontime_rate,
      features.repayment_success_rate,
      features.account_age_days,
      features.kyc_tier,
      features.computed_at
    )
    .run();
}

export async function getUserFeatures(db, userId) {
  return db
    .prepare('SELECT * FROM user_features WHERE user_id = ?')
    .bind(userId)
    .first();
}

export async function getAllFeatureValues(db, column) {
  const allowed = [
    'avg_monthly_inflow', 'inflow_regularity', 'balance_floor_ratio',
    'txn_frequency_30d', 'bill_payment_ontime_rate', 'repayment_success_rate',
    'account_age_days',
  ];
  if (!allowed.includes(column)) return [];
  const r = await db
    .prepare(`SELECT ${column} FROM user_features WHERE ${column} IS NOT NULL`)
    .all();
  return (r.results || []).map(row => row[column]);
}

export async function getUsersWithFeatures(db) {
  const r = await db.prepare('SELECT user_id FROM user_features').all();
  return (r.results || []).map(row => row.user_id);
}
