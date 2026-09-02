-- Default scoring weights (sum = 1.0)
INSERT OR IGNORE INTO scoring_config (category, weight, active, updated_at) VALUES
  ('repayment',         0.35, 1, datetime('now')),
  ('income_regularity', 0.20, 1, datetime('now')),
  ('balance_stability', 0.15, 1, datetime('now')),
  ('consistency',       0.10, 1, datetime('now')),
  ('account_age_kyc',   0.10, 1, datetime('now')),
  ('bill_payment',      0.10, 1, datetime('now'));

-- Default tier limits
INSERT OR IGNORE INTO tier_limits (tier, min_score, max_score, max_amount, interest_rate, instant_approval) VALUES
  ('bronze',    0,   399,  500,   0.15, 0),
  ('silver',  400,   599, 2000,   0.12, 0),
  ('gold',    600,   799, 5000,   0.09, 1),
  ('platinum',800,  1000, 10000,  0.06, 1);
