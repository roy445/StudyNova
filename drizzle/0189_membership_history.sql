-- 0189: membership_history — 會員／Pro 變動紀錄（發放 Pro 天數、邀請等級獎勵、活躍帳號評選等）。
-- Why this file exists: GET /admin/referrals/analytics（後台「分享與邀請分析」）
-- reads this table, but no migration ever created it — the Drizzle schema
-- (src/db/schema/gift-events.ts) defines membershipHistory while drizzle/
-- contains zero mentions of membership_history. The live Neon DB therefore
-- has no such table, so opening 分享與邀請分析 fails with SN-SYS-9906
-- (SYS_DB_SCHEMA_MISMATCH, 503). Creating the table fixes that page, and
-- also unblocks the other readers/writers of this table: referral tier
-- grants (src/server/referrals.ts), the user membership history list
-- (GET /economy/membership-history), and the AI-governance active-account
-- awards (src/server/routes/ai-governance-routes.ts).
-- The users table PK column is "id" (users.userId in Drizzle maps to
-- column "id"); do NOT reference "user_id" on users.
-- Run once in Neon. All statements are idempotent.
CREATE TABLE IF NOT EXISTS "membership_history" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "action" text NOT NULL,
  "tier" text NOT NULL,
  "days" integer DEFAULT 0 NOT NULL,
  "reason" text DEFAULT '' NOT NULL,
  "actor_id" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "membership_hist_user_idx" ON "membership_history" ("user_id");
