-- Per-user daily quota bonuses (e.g. referral tier rewards).
-- The quota system is per-feature per-plan (feature_permissions) with no
-- per-user override, so a bonus a user EARNS needs its own record.
-- featureState adds the active bonus to the daily limit (monthly limit
-- by bonus x 30); consumeFeature enforces the boosted limit because it
-- reads state.limit. `feature` is a feature key or "all" (global bonus
-- applying to every limited feature). `source` / `sourceRef` identify
-- what granted it (e.g. source "referral_tier", sourceRef "t3"); the
-- unique index makes a re-grant a no-op. `expiresAt` null = never expires
-- (referral tier bonuses are permanent).
-- All statements are idempotent.
CREATE TABLE IF NOT EXISTS "user_quota_bonuses" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "feature" text NOT NULL DEFAULT 'all',
  "bonus" integer NOT NULL,
  "source" text NOT NULL,
  "source_ref" text NOT NULL DEFAULT '',
  "granted_at" timestamptz NOT NULL DEFAULT now(),
  "expires_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "user_quota_bonuses_source_uq" ON "user_quota_bonuses" ("user_id", "source", "source_ref", "feature");
CREATE INDEX IF NOT EXISTS "user_quota_bonuses_user_idx" ON "user_quota_bonuses" ("user_id");
