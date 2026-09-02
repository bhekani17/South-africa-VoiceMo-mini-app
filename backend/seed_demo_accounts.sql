-- ════════════════════════════════════════════════════════════════════════════
-- Demo seed: 4 accounts showing the full spectrum of the credit engine
-- Account 1: Thabo Nkosi    27788033288  Platinum 870  R10,000  (already seeded)
-- Account 2: Nomsa Dlamini  27761000001  Gold     660  R5,000   Irregular income
-- Account 3: Sipho Mahlangu 27834000001  Bronze   310  R500     Informal worker
-- Account 4: Zanele Mokoena 27726000001  No score        -      Too new / fails gates
-- ════════════════════════════════════════════════════════════════════════════

-- ── ACCOUNT 2: Nomsa Dlamini — Gold tier ────────────────────────────────────
INSERT OR IGNORE INTO users
  (id, momo_user_id, phone_number, full_name, kyc_tier, status, xp, level, hardship_mode, created_at, updated_at)
VALUES
  ('USR_NOMSA','27761000001','27761000001','Nomsa Dlamini','verified','active',1640,5,0,datetime('now'),datetime('now'));

-- 28 transactions, 75 days, irregular income (part-time teacher)
INSERT OR IGNORE INTO transaction_events
  (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
VALUES
  ('n01','USR_NOMSA','cash_in',  7200.00,'ZAR','27831000010','completed','nref-01','{"description":"Part-time teaching salary"}',     '2026-06-18T08:00:00Z'),
  ('n02','USR_NOMSA','cash_out',  420.00,'ZAR',NULL,         'completed','nref-02','{"description":"Shoprite groceries"}',             '2026-06-20T11:00:00Z'),
  ('n03','USR_NOMSA','bill_payment',280.00,'ZAR','27000CITYPOWER','completed','nref-03','{"description":"Electricity prepaid"}',       '2026-06-22T09:00:00Z'),
  ('n04','USR_NOMSA','transfer_out',500.00,'ZAR','27726000001','completed','nref-04','{"description":"Rent share"}',                   '2026-06-24T15:00:00Z'),
  ('n05','USR_NOMSA','cash_in',  4800.00,'ZAR','27831000011','completed','nref-05','{"description":"Tutoring income"}',               '2026-06-27T08:00:00Z'),
  ('n06','USR_NOMSA','airtime_purchase',99.00,'ZAR',NULL,    'completed','nref-06','{"description":"MTN 1GB data"}',                  '2026-06-29T10:00:00Z'),
  ('n07','USR_NOMSA','cash_out',  390.00,'ZAR',NULL,         'completed','nref-07','{"description":"Checkers groceries"}',            '2026-07-02T12:00:00Z'),
  ('n08','USR_NOMSA','bill_payment',155.00,'ZAR','27000JHBWATER','completed','nref-08','{"description":"Water bill"}',                '2026-07-05T09:00:00Z'),
  ('n09','USR_NOMSA','cash_in',  9100.00,'ZAR','27831000010','completed','nref-09','{"description":"July salary (marking bonus)"}',   '2026-07-08T08:00:00Z'),
  ('n10','USR_NOMSA','transfer_in',300.00,'ZAR','27788033288','completed','nref-10','{"description":"Thabo shared taxi fare"}',        '2026-07-10T17:00:00Z'),
  ('n11','USR_NOMSA','cash_out',  510.00,'ZAR',NULL,         'completed','nref-11','{"description":"Monthly groceries Shoprite"}',    '2026-07-13T11:00:00Z'),
  ('n12','USR_NOMSA','bill_payment',899.00,'ZAR','27000DSTV','completed','nref-12','{"description":"DStv subscription"}',             '2026-07-15T08:00:00Z'),
  ('n13','USR_NOMSA','airtime_purchase',50.00,'ZAR',NULL,    'completed','nref-13','{"description":"Airtime R50"}',                   '2026-07-17T14:00:00Z'),
  ('n14','USR_NOMSA','cash_out',1500.00,'ZAR',NULL,          'completed','nref-14','{"description":"ATM cash withdrawal"}',           '2026-07-20T10:00:00Z'),
  ('n15','USR_NOMSA','transfer_out',400.00,'ZAR','27726000003','completed','nref-15','{"description":"Stokvel contribution"}',         '2026-07-22T09:00:00Z'),
  ('n16','USR_NOMSA','cash_in',  5600.00,'ZAR','27831000011','completed','nref-16','{"description":"Tutoring - 8 students"}',         '2026-07-25T08:00:00Z'),
  ('n17','USR_NOMSA','bill_payment',290.00,'ZAR','27000CITYPOWER','completed','nref-17','{"description":"Electricity prepaid"}',      '2026-07-28T09:00:00Z'),
  ('n18','USR_NOMSA','cash_out',  470.00,'ZAR',NULL,         'completed','nref-18','{"description":"Pick n Pay groceries"}',          '2026-07-30T11:00:00Z'),
  ('n19','USR_NOMSA','transfer_in',2000.00,'ZAR','27726000003','completed','nref-19','{"description":"Stokvel payout"}',              '2026-08-01T15:00:00Z'),
  ('n20','USR_NOMSA','cash_in',  8200.00,'ZAR','27831000010','completed','nref-20','{"description":"August salary"}',                 '2026-08-05T08:00:00Z'),
  ('n21','USR_NOMSA','bill_payment',160.00,'ZAR','27000JHBWATER','completed','nref-21','{"description":"Water bill"}',                '2026-08-07T09:00:00Z'),
  ('n22','USR_NOMSA','bill_payment',899.00,'ZAR','27000DSTV', 'completed','nref-22','{"description":"DStv subscription"}',            '2026-08-09T08:00:00Z'),
  ('n23','USR_NOMSA','cash_out',  385.00,'ZAR',NULL,         'completed','nref-23','{"description":"Shoprite groceries"}',            '2026-08-12T11:00:00Z'),
  ('n24','USR_NOMSA','airtime_purchase',149.00,'ZAR',NULL,   'completed','nref-24','{"description":"MTN 3GB bundle"}',                '2026-08-15T10:00:00Z'),
  ('n25','USR_NOMSA','transfer_out',500.00,'ZAR','27726000001','completed','nref-25','{"description":"Sister support"}',              '2026-08-18T16:00:00Z'),
  ('n26','USR_NOMSA','cash_out',1000.00,'ZAR',NULL,          'completed','nref-26','{"description":"ATM withdrawal"}',                '2026-08-21T10:00:00Z'),
  ('n27','USR_NOMSA','bill_payment',295.00,'ZAR','27000CITYPOWER','completed','nref-27','{"description":"Electricity prepaid"}',      '2026-08-25T09:00:00Z'),
  ('n28','USR_NOMSA','cash_out',  290.00,'ZAR',NULL,         'completed','nref-28','{"description":"Checkers fresh produce"}',        '2026-09-01T12:00:00Z');

INSERT INTO user_features
  (user_id, avg_monthly_inflow, inflow_regularity, balance_floor_ratio,
   txn_frequency_30d, bill_payment_ontime_rate, repayment_success_rate,
   account_age_days, kyc_tier, computed_at)
VALUES ('USR_NOMSA', 7025.00, 0.71, 0.54, 10, 0.80, 1.0, 75, 'verified', datetime('now'))
ON CONFLICT(user_id) DO UPDATE SET
  avg_monthly_inflow=7025.00, inflow_regularity=0.71, balance_floor_ratio=0.54,
  txn_frequency_30d=10, bill_payment_ontime_rate=0.80, repayment_success_rate=1.0,
  account_age_days=75, kyc_tier='verified', computed_at=datetime('now');

INSERT INTO user_scores (user_id, score, tier, breakdown, computed_at)
VALUES ('USR_NOMSA', 660, 'gold',
  '{"repayment":0.350,"income_regularity":0.138,"balance_stability":0.094,"consistency":0.065,"account_age_kyc":0.075,"bill_payment":0.019}',
  datetime('now'))
ON CONFLICT(user_id) DO UPDATE SET score=660, tier='gold',
  breakdown='{"repayment":0.350,"income_regularity":0.138,"balance_stability":0.094,"consistency":0.065,"account_age_kyc":0.075,"bill_payment":0.019}',
  computed_at=datetime('now');

INSERT OR IGNORE INTO user_score_history (id, user_id, score, tier, computed_at) VALUES
  ('nh1','USR_NOMSA',  0,'bronze',  '2026-06-18T00:00:00Z'),
  ('nh2','USR_NOMSA',220,'bronze',  '2026-07-02T00:00:00Z'),
  ('nh3','USR_NOMSA',390,'bronze',  '2026-07-16T00:00:00Z'),
  ('nh4','USR_NOMSA',490,'silver',  '2026-07-30T00:00:00Z'),
  ('nh5','USR_NOMSA',580,'silver',  '2026-08-13T00:00:00Z'),
  ('nh6','USR_NOMSA',660,'gold',    datetime('now'));


-- ── ACCOUNT 3: Sipho Mahlangu — Bronze tier (informal worker) ───────────────
INSERT OR IGNORE INTO users
  (id, momo_user_id, phone_number, full_name, kyc_tier, status, xp, level, hardship_mode, created_at, updated_at)
VALUES
  ('USR_SIPHO','27834000001','27834000001','Sipho Mahlangu','verified','active',420,2,0,datetime('now'),datetime('now'));

-- 13 transactions, 68 days, informal income — just clears all gates
INSERT OR IGNORE INTO transaction_events
  (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
VALUES
  ('s01','USR_SIPHO','cash_in', 2800.00,'ZAR','27831000020','completed','sref-01','{"description":"Construction day work"}',          '2026-06-25T08:00:00Z'),
  ('s02','USR_SIPHO','cash_out', 320.00,'ZAR',NULL,         'completed','sref-02','{"description":"Spaza shop groceries"}',           '2026-06-28T13:00:00Z'),
  ('s03','USR_SIPHO','airtime_purchase',30.00,'ZAR',NULL,   'completed','sref-03','{"description":"Airtime R30"}',                    '2026-07-01T10:00:00Z'),
  ('s04','USR_SIPHO','cash_in', 1900.00,'ZAR','27831000021','completed','sref-04','{"description":"Tile laying contract"}',           '2026-07-05T08:00:00Z'),
  ('s05','USR_SIPHO','transfer_out',200.00,'ZAR','27726000004','completed','sref-05','{"description":"Send to wife"}',                '2026-07-08T17:00:00Z'),
  ('s06','USR_SIPHO','cash_out', 180.00,'ZAR',NULL,         'completed','sref-06','{"description":"Transport and food"}',             '2026-07-12T12:00:00Z'),
  ('s07','USR_SIPHO','cash_in', 3200.00,'ZAR','27831000020','completed','sref-07','{"description":"Week wages - painting"}',          '2026-07-18T08:00:00Z'),
  ('s08','USR_SIPHO','cash_out', 500.00,'ZAR',NULL,         'completed','sref-08','{"description":"ATM cash"}',                      '2026-07-21T10:00:00Z'),
  ('s09','USR_SIPHO','airtime_purchase',50.00,'ZAR',NULL,   'completed','sref-09','{"description":"Airtime R50"}',                   '2026-07-25T11:00:00Z'),
  ('s10','USR_SIPHO','cash_in', 2500.00,'ZAR','27831000022','completed','sref-10','{"description":"Plumbing job Soweto"}',            '2026-07-31T08:00:00Z'),
  ('s11','USR_SIPHO','transfer_in',300.00,'ZAR','27788033288','completed','sref-11','{"description":"Thabo lent money"}',             '2026-08-05T15:00:00Z'),
  ('s12','USR_SIPHO','cash_out', 240.00,'ZAR',NULL,         'completed','sref-12','{"description":"Groceries and household"}',       '2026-08-15T12:00:00Z'),
  ('s13','USR_SIPHO','cash_in', 1600.00,'ZAR','27831000021','completed','sref-13','{"description":"Weekend odd jobs"}',              '2026-08-28T08:00:00Z');

INSERT INTO user_features
  (user_id, avg_monthly_inflow, inflow_regularity, balance_floor_ratio,
   txn_frequency_30d, bill_payment_ontime_rate, repayment_success_rate,
   account_age_days, kyc_tier, computed_at)
VALUES ('USR_SIPHO', 2750.00, 0.42, 0.28, 4, 0.0, 1.0, 68, 'verified', datetime('now'))
ON CONFLICT(user_id) DO UPDATE SET
  avg_monthly_inflow=2750.00, inflow_regularity=0.42, balance_floor_ratio=0.28,
  txn_frequency_30d=4, bill_payment_ontime_rate=0.0, repayment_success_rate=1.0,
  account_age_days=68, kyc_tier='verified', computed_at=datetime('now');

INSERT INTO user_scores (user_id, score, tier, breakdown, computed_at)
VALUES ('USR_SIPHO', 310, 'bronze',
  '{"repayment":0.350,"income_regularity":0.058,"balance_stability":0.038,"consistency":0.018,"account_age_kyc":0.060,"bill_payment":0.000}',
  datetime('now'))
ON CONFLICT(user_id) DO UPDATE SET score=310, tier='bronze',
  breakdown='{"repayment":0.350,"income_regularity":0.058,"balance_stability":0.038,"consistency":0.018,"account_age_kyc":0.060,"bill_payment":0.000}',
  computed_at=datetime('now');

INSERT OR IGNORE INTO user_score_history (id, user_id, score, tier, computed_at) VALUES
  ('sh1','USR_SIPHO',  0,'bronze','2026-06-25T00:00:00Z'),
  ('sh2','USR_SIPHO',180,'bronze','2026-07-16T00:00:00Z'),
  ('sh3','USR_SIPHO',260,'bronze','2026-08-06T00:00:00Z'),
  ('sh4','USR_SIPHO',310,'bronze',datetime('now'));


-- ── ACCOUNT 4: Zanele Mokoena — Fails gates (too new) ───────────────────────
INSERT OR IGNORE INTO users
  (id, momo_user_id, phone_number, full_name, kyc_tier, status, xp, level, hardship_mode, created_at, updated_at)
VALUES
  ('USR_ZANELE','27726000001','27726000001','Zanele Mokoena','verified','active',80,1,0,datetime('now'),datetime('now'));

-- Only 8 transactions, only 42 days — fails both age and history gates
INSERT OR IGNORE INTO transaction_events
  (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
VALUES
  ('z01','USR_ZANELE','cash_in', 5500.00,'ZAR','27831000030','completed','zref-01','{"description":"First salary via MoMo"}',         '2026-07-21T08:00:00Z'),
  ('z02','USR_ZANELE','cash_out', 350.00,'ZAR',NULL,         'completed','zref-02','{"description":"Shoprite groceries"}',            '2026-07-23T11:00:00Z'),
  ('z03','USR_ZANELE','airtime_purchase',99.00,'ZAR',NULL,   'completed','zref-03','{"description":"MTN data bundle"}',               '2026-07-26T10:00:00Z'),
  ('z04','USR_ZANELE','bill_payment',280.00,'ZAR','27000CITYPOWER','completed','zref-04','{"description":"Electricity prepaid"}',      '2026-07-29T09:00:00Z'),
  ('z05','USR_ZANELE','cash_out', 800.00,'ZAR',NULL,         'completed','zref-05','{"description":"ATM withdrawal"}',                '2026-08-02T10:00:00Z'),
  ('z06','USR_ZANELE','transfer_out',300.00,'ZAR','27726000005','completed','zref-06','{"description":"Sent to mom"}',                '2026-08-08T17:00:00Z'),
  ('z07','USR_ZANELE','cash_in', 5500.00,'ZAR','27831000030','completed','zref-07','{"description":"August salary"}',                 '2026-08-20T08:00:00Z'),
  ('z08','USR_ZANELE','cash_out', 420.00,'ZAR',NULL,         'completed','zref-08','{"description":"Monthly groceries"}',             '2026-08-25T12:00:00Z');

-- No user_features or user_scores — she has no score yet (engine hasn't run for new users)
