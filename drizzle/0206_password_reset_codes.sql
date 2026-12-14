-- StudyNova: in-app password-reset codes (PWA deep-link fallback).
-- Re-run-safe. Until this is run in Neon, password reset by email link keeps
-- working and the 6-digit code is simply not included in the email.
CREATE TABLE IF NOT EXISTS password_reset_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
  code_salt text NOT NULL,
  code_hash text NOT NULL,
  attempts integer NOT NULL DEFAULT 0,
  expires_at timestamptz NOT NULL,
  used_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS prc_user_idx ON password_reset_codes (user_id, created_at);
CREATE INDEX IF NOT EXISTS prc_expires_idx ON password_reset_codes (expires_at);

-- Verification (read-only): should return password_reset_codes.
SELECT to_regclass('public.password_reset_codes') AS password_reset_codes_table;
