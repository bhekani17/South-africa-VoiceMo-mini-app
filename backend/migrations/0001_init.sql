-- transaction_events: immutable append-only event log
CREATE TABLE IF NOT EXISTS transaction_events (
  id              TEXT PRIMARY KEY,
  user_id         TEXT NOT NULL,
  type            TEXT NOT NULL,
  amount          REAL NOT NULL,
  currency        TEXT NOT NULL DEFAULT 'ZAR',
  counterparty_id TEXT,
  status          TEXT NOT NULL,
  reference_id    TEXT NOT NULL UNIQUE,
  raw_payload     TEXT,
  created_at      TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_txn_user_time ON transaction_events(user_id, created_at);

-- user_features: recomputed nightly
CREATE TABLE IF NOT EXISTS user_features (
  user_id                    TEXT PRIMARY KEY,
  avg_monthly_inflow         REAL DEFAULT 0,
  inflow_regularity          REAL DEFAULT 0,
  balance_floor_ratio        REAL DEFAULT 0,
  txn_frequency_30d          INTEGER DEFAULT 0,
  bill_payment_ontime_rate   REAL DEFAULT 0,
  repayment_success_rate     REAL DEFAULT 1,
  account_age_days           INTEGER DEFAULT 0,
  kyc_tier                   TEXT DEFAULT 'basic',
  computed_at                TEXT NOT NULL
);

-- user_scores
CREATE TABLE IF NOT EXISTS user_scores (
  user_id      TEXT PRIMARY KEY,
  score        INTEGER NOT NULL DEFAULT 0,
  tier         TEXT NOT NULL DEFAULT 'bronze',
  breakdown    TEXT NOT NULL DEFAULT '{}',
  computed_at  TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS user_score_history (
  id          TEXT PRIMARY KEY,
  user_id     TEXT NOT NULL,
  score       INTEGER NOT NULL,
  tier        TEXT NOT NULL,
  computed_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_score_history_user ON user_score_history(user_id, computed_at);

-- scoring_config: config-driven weights, never hardcoded
CREATE TABLE IF NOT EXISTS scoring_config (
  category   TEXT PRIMARY KEY,
  weight     REAL NOT NULL,
  active     INTEGER DEFAULT 1,
  updated_at TEXT
);

-- tier_limits
CREATE TABLE IF NOT EXISTS tier_limits (
  tier             TEXT PRIMARY KEY,
  min_score        INTEGER NOT NULL,
  max_score        INTEGER NOT NULL,
  max_amount       REAL NOT NULL,
  interest_rate    REAL NOT NULL,
  instant_approval INTEGER DEFAULT 0
);

-- users
CREATE TABLE IF NOT EXISTS users (
  id           TEXT PRIMARY KEY,
  momo_user_id TEXT NOT NULL UNIQUE,
  phone_number TEXT,
  kyc_tier     TEXT DEFAULT 'basic',
  status       TEXT DEFAULT 'active',
  created_at   TEXT NOT NULL,
  updated_at   TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_users_momo ON users(momo_user_id);

-- loans
CREATE TABLE IF NOT EXISTS loans (
  id               TEXT PRIMARY KEY,
  user_id          TEXT NOT NULL,
  tier_at_issuance TEXT NOT NULL,
  principal        REAL NOT NULL,
  interest_rate    REAL NOT NULL,
  total_due        REAL NOT NULL,
  status           TEXT NOT NULL DEFAULT 'pending',
  disbursed_ref    TEXT,
  due_date         TEXT,
  created_at       TEXT NOT NULL,
  updated_at       TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_loans_user ON loans(user_id, status);

CREATE TABLE IF NOT EXISTS loan_repayments (
  id              TEXT PRIMARY KEY,
  loan_id         TEXT NOT NULL,
  amount          REAL NOT NULL,
  status          TEXT NOT NULL DEFAULT 'pending',
  collections_ref TEXT,
  created_at      TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_repayments_loan ON loan_repayments(loan_id);

-- partners (B2B monetization surface)
CREATE TABLE IF NOT EXISTS partners (
  id           TEXT PRIMARY KEY,
  name         TEXT NOT NULL,
  api_key_hash TEXT NOT NULL,
  type         TEXT NOT NULL,
  billing_plan TEXT NOT NULL DEFAULT 'per_call',
  active       INTEGER DEFAULT 1,
  created_at   TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS partner_api_usage (
  id         TEXT PRIMARY KEY,
  partner_id TEXT NOT NULL,
  endpoint   TEXT NOT NULL,
  user_id    TEXT,
  called_at  TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_usage_partner ON partner_api_usage(partner_id, called_at);
