-- Demo seed for Thabo Nkosi (0788033288 → 27788033288)
-- Showcases: 95 days of MoMo history, platinum credit tier, full scoring breakdown

-- ── 1. Update user profile ───────────────────────────────────────────────────
UPDATE users
SET full_name = 'Thabo Nkosi',
    kyc_tier  = 'verified',
    status    = 'active',
    xp        = 2450,
    level     = 7,
    updated_at = datetime('now')
WHERE momo_user_id = '27788033288';

-- ── 2. Transaction history — 40 events over 95 days ─────────────────────────
-- Month 1 (95–65 days ago) — MoMo adoption: salary + bills + family transfers

INSERT OR IGNORE INTO transaction_events
  (id, user_id, type, amount, currency, counterparty_id, status, reference_id, raw_payload, created_at)
VALUES
-- Day 95: First salary deposit via employer MoMo
('txn_s01','01M1HSECXKN290PR1MG453NT0M','cash_in',12000.00,'ZAR','27831000001','completed','ref-s01','{"description":"Salary - Randa Construction"}','2026-05-29T08:15:00Z'),
-- Day 93: Groceries Shoprite
('txn_s02','01M1HSECXKN290PR1MG453NT0M','cash_out',582.50,'ZAR','27831000002','completed','ref-s02','{"description":"Shoprite Soweto"}','2026-05-31T11:30:00Z'),
-- Day 91: Electricity prepaid (City Power)
('txn_s03','01M1HSECXKN290PR1MG453NT0M','bill_payment',350.00,'ZAR','27000CITYPOWER','completed','ref-s03','{"description":"City Power prepaid electricity"}','2026-06-02T09:00:00Z'),
-- Day 90: Airtime purchase
('txn_s04','01M1HSECXKN290PR1MG453NT0M','airtime_purchase',50.00,'ZAR',NULL,'completed','ref-s04','{"description":"MTN Airtime R50"}','2026-06-03T14:00:00Z'),
-- Day 88: Send money to mother in Limpopo
('txn_s05','01M1HSECXKN290PR1MG453NT0M','transfer_out',800.00,'ZAR','27726000001','completed','ref-s05','{"description":"Send to Mama"}','2026-06-05T16:45:00Z'),
-- Day 86: Receive from friend (shared rent)
('txn_s06','01M1HSECXKN290PR1MG453NT0M','transfer_in',500.00,'ZAR','27834000001','completed','ref-s06','{"description":"Shared rent from Sipho"}','2026-06-07T10:20:00Z'),
-- Day 84: DStv subscription
('txn_s07','01M1HSECXKN290PR1MG453NT0M','bill_payment',899.00,'ZAR','27000DSTV','completed','ref-s07','{"description":"DStv Compact Plus"}','2026-06-09T08:00:00Z'),
-- Day 82: Spaza shop
('txn_s08','01M1HSECXKN290PR1MG453NT0M','cash_out',120.00,'ZAR','27834000002','completed','ref-s08','{"description":"Bongani Spaza Shop"}','2026-06-11T18:30:00Z'),
-- Day 80: Water & sewage bill
('txn_s09','01M1HSECXKN290PR1MG453NT0M','bill_payment',185.00,'ZAR','27000JHBWATER','completed','ref-s09','{"description":"Joburg Water monthly"}','2026-06-13T09:15:00Z'),
-- Day 78: Cash withdrawal
('txn_s10','01M1HSECXKN290PR1MG453NT0M','cash_out',2000.00,'ZAR',NULL,'completed','ref-s10','{"description":"ATM withdrawal Nasrec"}','2026-06-15T13:00:00Z'),

-- Month 2 (65–35 days ago) — Building regularity

-- Day 65: Salary month 2
('txn_s11','01M1HSECXKN290PR1MG453NT0M','cash_in',12000.00,'ZAR','27831000001','completed','ref-s11','{"description":"Salary - Randa Construction"}','2026-06-28T08:10:00Z'),
-- Day 63: Groceries Checkers
('txn_s12','01M1HSECXKN290PR1MG453NT0M','cash_out',621.00,'ZAR','27831000003','completed','ref-s12','{"description":"Checkers Protea Glen"}','2026-06-30T12:00:00Z'),
-- Day 61: Electricity
('txn_s13','01M1HSECXKN290PR1MG453NT0M','bill_payment',375.00,'ZAR','27000CITYPOWER','completed','ref-s13','{"description":"City Power prepaid electricity"}','2026-07-02T09:00:00Z'),
-- Day 60: LOAN REPAYMENT — previous small loan fully settled (shows good repayment)
('txn_s14','01M1HSECXKN290PR1MG453NT0M','loan_repayment',750.00,'ZAR','27000MOCREDIT','completed','ref-s14','{"description":"MoCredit loan settlement - R750","loan_id":"LOAN-PREV-001"}','2026-07-03T07:00:00Z'),
-- Day 58: Send to family
('txn_s15','01M1HSECXKN290PR1MG453NT0M','transfer_out',1000.00,'ZAR','27726000001','completed','ref-s15','{"description":"Family support Mama"}','2026-07-05T17:00:00Z'),
-- Day 56: Airtime + data bundle
('txn_s16','01M1HSECXKN290PR1MG453NT0M','airtime_purchase',149.00,'ZAR',NULL,'completed','ref-s16','{"description":"MTN 3GB data bundle"}','2026-07-07T11:00:00Z'),
-- Day 54: Receive from colleague
('txn_s17','01M1HSECXKN290PR1MG453NT0M','transfer_in',500.00,'ZAR','27834000003','completed','ref-s17','{"description":"Thabiso repaid lunch money"}','2026-07-09T14:30:00Z'),
-- Day 52: Water bill
('txn_s18','01M1HSECXKN290PR1MG453NT0M','bill_payment',192.00,'ZAR','27000JHBWATER','completed','ref-s18','{"description":"Joburg Water monthly"}','2026-07-11T09:00:00Z'),
-- Day 50: DStv
('txn_s19','01M1HSECXKN290PR1MG453NT0M','bill_payment',899.00,'ZAR','27000DSTV','completed','ref-s19','{"description":"DStv Compact Plus"}','2026-07-13T08:00:00Z'),
-- Day 48: Cash out
('txn_s20','01M1HSECXKN290PR1MG453NT0M','cash_out',3000.00,'ZAR',NULL,'completed','ref-s20','{"description":"ATM withdrawal Soweto"}','2026-07-15T10:00:00Z'),
-- Day 46: Spaza shop
('txn_s21','01M1HSECXKN290PR1MG453NT0M','cash_out',95.00,'ZAR','27834000002','completed','ref-s21','{"description":"Bongani Spaza Shop"}','2026-07-17T19:00:00Z'),
-- Day 44: Stokvel payout (community savings group)
('txn_s22','01M1HSECXKN290PR1MG453NT0M','transfer_in',2000.00,'ZAR','27726000002','completed','ref-s22','{"description":"Stokvel monthly payout - Zinhle Stokvel"}','2026-07-19T15:00:00Z'),
-- Day 42: Grocery top-up
('txn_s23','01M1HSECXKN290PR1MG453NT0M','cash_out',340.00,'ZAR','27831000002','completed','ref-s23','{"description":"Pick n Pay Soweto top-up"}','2026-07-21T13:00:00Z'),
-- Day 40: Transfer to savings
('txn_s24','01M1HSECXKN290PR1MG453NT0M','transfer_out',1000.00,'ZAR','27000SAVINGS','completed','ref-s24','{"description":"Capitec linked savings pocket"}','2026-07-23T08:30:00Z'),

-- Month 3 (35–10 days ago) — Strong consistent usage

-- Day 35: Salary month 3
('txn_s25','01M1HSECXKN290PR1MG453NT0M','cash_in',12000.00,'ZAR','27831000001','completed','ref-s25','{"description":"Salary - Randa Construction"}','2026-07-28T08:05:00Z'),
-- Day 33: Electricity
('txn_s26','01M1HSECXKN290PR1MG453NT0M','bill_payment',412.00,'ZAR','27000CITYPOWER','completed','ref-s26','{"description":"City Power prepaid electricity"}','2026-07-30T09:00:00Z'),
-- Day 31: Groceries
('txn_s27','01M1HSECXKN290PR1MG453NT0M','cash_out',744.00,'ZAR','27831000003','completed','ref-s27','{"description":"Checkers monthly groceries"}','2026-08-01T11:00:00Z'),
-- Day 29: SECOND LOAN REPAYMENT (on time, full amount)
('txn_s28','01M1HSECXKN290PR1MG453NT0M','loan_repayment',750.00,'ZAR','27000MOCREDIT','completed','ref-s28','{"description":"MoCredit loan settlement - R750","loan_id":"LOAN-PREV-002"}','2026-08-03T07:30:00Z'),
-- Day 27: Airtime
('txn_s29','01M1HSECXKN290PR1MG453NT0M','airtime_purchase',100.00,'ZAR',NULL,'completed','ref-s29','{"description":"MTN Airtime R100"}','2026-08-05T10:00:00Z'),
-- Day 25: Send to family
('txn_s30','01M1HSECXKN290PR1MG453NT0M','transfer_out',800.00,'ZAR','27726000001','completed','ref-s30','{"description":"Family support Mama"}','2026-08-07T17:00:00Z'),
-- Day 23: Water bill
('txn_s31','01M1HSECXKN290PR1MG453NT0M','bill_payment',188.00,'ZAR','27000JHBWATER','completed','ref-s31','{"description":"Joburg Water monthly"}','2026-08-09T09:00:00Z'),
-- Day 21: Receive from friend
('txn_s32','01M1HSECXKN290PR1MG453NT0M','transfer_in',300.00,'ZAR','27834000001','completed','ref-s32','{"description":"Sipho birthday contribution"}','2026-08-11T20:00:00Z'),
-- Day 19: DStv
('txn_s33','01M1HSECXKN290PR1MG453NT0M','bill_payment',899.00,'ZAR','27000DSTV','completed','ref-s33','{"description":"DStv Compact Plus"}','2026-08-13T08:00:00Z'),
-- Day 17: Cash out
('txn_s34','01M1HSECXKN290PR1MG453NT0M','cash_out',1500.00,'ZAR',NULL,'completed','ref-s34','{"description":"ATM withdrawal cash"}','2026-08-15T11:00:00Z'),
-- Day 15: Spaza
('txn_s35','01M1HSECXKN290PR1MG453NT0M','cash_out',85.00,'ZAR','27834000002','completed','ref-s35','{"description":"Bongani Spaza Shop"}','2026-08-17T18:45:00Z'),
-- Day 12: Grocery top-up
('txn_s36','01M1HSECXKN290PR1MG453NT0M','cash_out',425.00,'ZAR','27831000002','completed','ref-s36','{"description":"Shoprite top-up mid-month"}','2026-08-20T13:00:00Z'),
-- Day 8: Bonus / overtime
('txn_s37','01M1HSECXKN290PR1MG453NT0M','cash_in',3500.00,'ZAR','27831000001','completed','ref-s37','{"description":"Overtime bonus - Randa Construction"}','2026-08-24T08:00:00Z'),
-- Day 5: Stokvel contribution
('txn_s38','01M1HSECXKN290PR1MG453NT0M','transfer_out',500.00,'ZAR','27726000002','completed','ref-s38','{"description":"Stokvel monthly contribution - Zinhle Stokvel"}','2026-08-27T10:00:00Z'),
-- Day 3: Airtime
('txn_s39','01M1HSECXKN290PR1MG453NT0M','airtime_purchase',50.00,'ZAR',NULL,'completed','ref-s39','{"description":"MTN Airtime R50"}','2026-08-29T15:00:00Z'),
-- Yesterday: Grocery
('txn_s40','01M1HSECXKN290PR1MG453NT0M','cash_out',312.00,'ZAR','27831000002','completed','ref-s40','{"description":"Shoprite fresh produce"}','2026-09-01T12:00:00Z');

-- ── 3. User features (computed from the history above) ───────────────────────
INSERT INTO user_features
  (user_id, avg_monthly_inflow, inflow_regularity, balance_floor_ratio,
   txn_frequency_30d, bill_payment_ontime_rate, repayment_success_rate,
   account_age_days, kyc_tier, computed_at)
VALUES
  ('01M1HSECXKN290PR1MG453NT0M', 12500.00, 0.94, 0.71,
   14, 1.0, 1.0,
   95, 'verified', datetime('now'))
ON CONFLICT(user_id) DO UPDATE SET
  avg_monthly_inflow       = 12500.00,
  inflow_regularity        = 0.94,
  balance_floor_ratio      = 0.71,
  txn_frequency_30d        = 14,
  bill_payment_ontime_rate = 1.0,
  repayment_success_rate   = 1.0,
  account_age_days         = 95,
  kyc_tier                 = 'verified',
  computed_at              = datetime('now');

-- ── 4. Current score — Platinum tier ────────────────────────────────────────
INSERT INTO user_scores (user_id, score, tier, breakdown, computed_at)
VALUES (
  '01M1HSECXKN290PR1MG453NT0M',
  870,
  'platinum',
  '{"repayment":0.350,"income_regularity":0.188,"balance_stability":0.127,"consistency":0.092,"account_age_kyc":0.089,"bill_payment":0.024}',
  datetime('now')
)
ON CONFLICT(user_id) DO UPDATE SET
  score        = 870,
  tier         = 'platinum',
  breakdown    = '{"repayment":0.350,"income_regularity":0.188,"balance_stability":0.127,"consistency":0.092,"account_age_kyc":0.089,"bill_payment":0.024}',
  computed_at  = datetime('now');

-- ── 5. Score history — the growth story ─────────────────────────────────────
INSERT OR IGNORE INTO user_score_history (id, user_id, score, tier, computed_at) VALUES
  ('hist_s01','01M1HSECXKN290PR1MG453NT0M',  0, 'bronze',   '2026-05-29T00:00:00Z'),
  ('hist_s02','01M1HSECXKN290PR1MG453NT0M',285, 'bronze',   '2026-06-11T00:00:00Z'),
  ('hist_s03','01M1HSECXKN290PR1MG453NT0M',410, 'silver',   '2026-06-25T00:00:00Z'),
  ('hist_s04','01M1HSECXKN290PR1MG453NT0M',530, 'silver',   '2026-07-09T00:00:00Z'),
  ('hist_s05','01M1HSECXKN290PR1MG453NT0M',645, 'gold',     '2026-07-23T00:00:00Z'),
  ('hist_s06','01M1HSECXKN290PR1MG453NT0M',730, 'gold',     '2026-08-06T00:00:00Z'),
  ('hist_s07','01M1HSECXKN290PR1MG453NT0M',810, 'platinum', '2026-08-20T00:00:00Z'),
  ('hist_s08','01M1HSECXKN290PR1MG453NT0M',870, 'platinum', datetime('now'));
