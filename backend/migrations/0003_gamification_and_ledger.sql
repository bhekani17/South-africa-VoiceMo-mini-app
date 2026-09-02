-- Add gamification columns to users
ALTER TABLE users ADD COLUMN xp INTEGER DEFAULT 0;
ALTER TABLE users ADD COLUMN level INTEGER DEFAULT 1;
ALTER TABLE users ADD COLUMN hardship_mode INTEGER DEFAULT 0;

-- Expand the loan ledger for detailed tracking
ALTER TABLE loans ADD COLUMN interest_accrued REAL DEFAULT 0;
ALTER TABLE loans ADD COLUMN penalty_fees REAL DEFAULT 0;
ALTER TABLE loans ADD COLUMN amount_settled REAL DEFAULT 0;
ALTER TABLE loans ADD COLUMN outstanding_balance REAL DEFAULT 0;
ALTER TABLE loans ADD COLUMN rollover_count INTEGER DEFAULT 0;

-- A quick update script to sync existing loans to the new ledger
UPDATE loans SET 
  outstanding_balance = total_due,
  interest_accrued = (total_due - principal);
