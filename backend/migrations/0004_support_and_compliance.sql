-- Add email to users for sending statements
ALTER TABLE users ADD COLUMN email TEXT;

-- Create disputes table for when MoMo payments fail or delay
CREATE TABLE IF NOT EXISTS disputes (
  id              TEXT PRIMARY KEY,
  user_id         TEXT NOT NULL,
  loan_id         TEXT NOT NULL,
  reason          TEXT NOT NULL,
  description     TEXT NOT NULL,
  status          TEXT NOT NULL DEFAULT 'open',
  created_at      TEXT NOT NULL,
  resolved_at     TEXT
);
CREATE INDEX IF NOT EXISTS idx_disputes_user ON disputes(user_id, status);
