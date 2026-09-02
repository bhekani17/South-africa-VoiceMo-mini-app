-- Add disbursed_at to loans (tracks when funds were actually sent)
ALTER TABLE loans ADD COLUMN disbursed_at TEXT;

-- Back-fill disbursed_at for existing disbursed loans
UPDATE loans SET disbursed_at = updated_at
  WHERE status IN ('disbursed','repaying','completed','defaulted','paid')
    AND (disbursed_at IS NULL OR disbursed_at = '');

-- Gamification: XP, login streaks, quiz completions
CREATE TABLE IF NOT EXISTS user_gamification (
  user_id           TEXT PRIMARY KEY,
  xp_points         INTEGER DEFAULT 0,
  login_streak      INTEGER DEFAULT 0,
  last_login_date   TEXT,
  quizzes_completed INTEGER DEFAULT 0,
  updated_at        TEXT
);
