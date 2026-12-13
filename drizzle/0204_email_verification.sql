-- 0204: Email verification registration (Wei 2026-12-14).
-- Existing users are grandfathered as verified. New registrations stay in
-- pending_email_registrations until the 6-digit code is entered; only then
-- is the real user created. Re-run-safe. Run in Neon before/with deploy.

ALTER TABLE "users"
  ADD COLUMN IF NOT EXISTS "email_verified_at" timestamptz;

UPDATE "users"
SET "email_verified_at" = COALESCE("email_verified_at", "created_at", now())
WHERE "email_verified_at" IS NULL;

CREATE TABLE IF NOT EXISTS "pending_email_registrations" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "email" text NOT NULL,
  "canonical_email" text NOT NULL,
  "password_hash" text NOT NULL,
  "display_name" text NOT NULL,
  "terms_version" text NOT NULL,
  "tester_signup" boolean NOT NULL DEFAULT false,
  "referral_code" text,
  "code_salt" text NOT NULL,
  "code_hash" text NOT NULL,
  "code_expires_at" timestamptz NOT NULL,
  "attempts" integer NOT NULL DEFAULT 0,
  "send_count" integer NOT NULL DEFAULT 0,
  "send_window_started_at" timestamptz,
  "last_sent_at" timestamptz,
  "last_send_status" text NOT NULL DEFAULT 'pending',
  "last_send_error_code" text,
  "reminder_count" integer NOT NULL DEFAULT 0,
  "last_reminded_at" timestamptz,
  "ip" text NOT NULL DEFAULT '',
  "user_agent" text NOT NULL DEFAULT '',
  "pending_expires_at" timestamptz NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS "pending_email_registrations_email_uq"
  ON "pending_email_registrations" ("email");
CREATE UNIQUE INDEX IF NOT EXISTS "pending_email_registrations_canonical_uq"
  ON "pending_email_registrations" ("canonical_email");
CREATE INDEX IF NOT EXISTS "pending_email_registrations_expires_idx"
  ON "pending_email_registrations" ("pending_expires_at");

-- Verification: existing users should have email_verified_at populated and
-- the pending table should exist.
SELECT
  to_regclass('public.pending_email_registrations') AS pending_table,
  count(*) FILTER (WHERE email_verified_at IS NULL) AS users_missing_verified_at
FROM users;
