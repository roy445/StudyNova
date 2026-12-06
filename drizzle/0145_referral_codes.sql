-- Invite-a-friend referrals: per-user invite codes + reward tracking.
-- A user shares /register?ref=CODE; when a genuinely new account registers
-- with that code, the inviter earns Nova + Pro trial days and the invitee
-- earns a Nova welcome bonus (amounts admin-adjustable via platformSettings
-- KV `referral_rewards`; defaults inviter 100 Nova + Pro 3 days, invitee
-- 30 Nova). One reward per invitee; self-invite blocked in code.
--
-- `referral_codes` is new. `referrals` / `referral_events` already exist in
-- src/db/schema/social.ts (built for the share-click flow) but NO drizzle
-- migration ever created them, so they are created here IF NOT EXISTS —
-- the live DB may or may not have them. All statements are idempotent.
CREATE TABLE IF NOT EXISTS "referral_codes" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "code" text NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "referral_codes_user_uq" ON "referral_codes" ("user_id");
CREATE UNIQUE INDEX IF NOT EXISTS "referral_codes_code_uq" ON "referral_codes" ("code");
CREATE INDEX IF NOT EXISTS "referral_codes_created_idx" ON "referral_codes" ("created_at");

CREATE TABLE IF NOT EXISTS "referrals" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "inviter_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "invitee_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "share_id" uuid REFERENCES "shares"("id") ON DELETE SET NULL,
  "status" text NOT NULL DEFAULT 'clicked', -- clicked | registered | rewarded
  "qualified_at" timestamptz,
  "rewarded_at" timestamptz,
  "reward_nova" integer NOT NULL DEFAULT 0,
  "reward_xp" integer NOT NULL DEFAULT 0,
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "referral_pair_uq" ON "referrals" ("inviter_id", "invitee_id");
CREATE INDEX IF NOT EXISTS "referral_inviter_idx" ON "referrals" ("inviter_id", "created_at");

CREATE TABLE IF NOT EXISTS "referral_events" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "referral_id" uuid NOT NULL REFERENCES "referrals"("id") ON DELETE CASCADE,
  "event_type" text NOT NULL,
  "occurred_at" timestamptz NOT NULL DEFAULT now(),
  "metadata" jsonb NOT NULL DEFAULT '{}'
);
CREATE UNIQUE INDEX IF NOT EXISTS "referral_event_uq" ON "referral_events" ("referral_id", "event_type");
