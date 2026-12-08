-- Speaking Practice (口說練習): tickets, sessions, reviews.
-- All statements are idempotent. The users table PK column is "id"
-- (users.userId in Drizzle maps to column "id"); a past migration failed
-- by referencing "user_id" on users, so do NOT change that reference.
-- One ticket = one 60-minute session. Tickets are earned only (daily
-- grant, daily tasks, streak, invite) — there is no purchase path.
-- AI usage per turn / handout / summary is charged through the existing
-- consumeFeature quota on ielts_speaking / toeic_speaking.

CREATE TABLE IF NOT EXISTS "speaking_tickets" (
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "balance" integer NOT NULL DEFAULT 0,
  "lifetime_earned" integer NOT NULL DEFAULT 0,
  "lifetime_spent" integer NOT NULL DEFAULT 0,
  "last_daily_grant_date" text,
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "speaking_tickets_user_uq"
  ON "speaking_tickets" ("user_id");

CREATE TABLE IF NOT EXISTS "speaking_ticket_ledger" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "delta" integer NOT NULL,
  "reason" text NOT NULL,
  "session_id" uuid,
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "speaking_ticket_ledger_user_idx"
  ON "speaking_ticket_ledger" ("user_id", "created_at");

CREATE TABLE IF NOT EXISTS "speaking_sessions" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "zone" text NOT NULL, -- 'ielts' | 'toeic'
  "topic" text NOT NULL,
  "stage" text NOT NULL DEFAULT 'part1',
  "status" text NOT NULL DEFAULT 'active', -- 'active' | 'ended' | 'expired'
  "token" text NOT NULL,
  "started_at" timestamptz NOT NULL DEFAULT now(),
  "ends_at" timestamptz NOT NULL,
  "last_seen_at" timestamptz NOT NULL DEFAULT now(),
  "transcript" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "handout" jsonb,
  "summary" jsonb,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "speaking_sessions_user_idx"
  ON "speaking_sessions" ("user_id", "created_at");
CREATE INDEX IF NOT EXISTS "speaking_sessions_token_idx"
  ON "speaking_sessions" ("token");

-- Speaking review items (corrections + golden sentences). The existing
-- wrong_questions table cannot hold them: it requires a questions.id FK
-- and speaking has no exam-question row, so this dedicated table is used.
CREATE TABLE IF NOT EXISTS "speaking_reviews" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "session_id" uuid NOT NULL REFERENCES "speaking_sessions"("id") ON DELETE CASCADE,
  "kind" text NOT NULL, -- 'correction' | 'golden'
  "original" text NOT NULL,
  "corrected" text NOT NULL DEFAULT '',
  "note" text NOT NULL DEFAULT '',
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "speaking_reviews_user_idx"
  ON "speaking_reviews" ("user_id", "created_at");
CREATE INDEX IF NOT EXISTS "speaking_reviews_session_idx"
  ON "speaking_reviews" ("session_id");

-- Feature rows (layer 2 quota: per-turn / handout / summary AI usage).
-- Free 30 AI units/day covers roughly one full 60-minute session of turns
-- plus handout and summary; Pro unlimited. The TICKET still gates access
-- to a session, so quota alone never opens one.
INSERT INTO feature_permissions (feature, label, category, enabled, pro_only, free_daily_limit, pro_daily_limit, monthly_limit, nova_cost) VALUES
  ('ielts_speaking', '雅思口說練習', '考試與段考', true, false, 30, -1, -1, 0),
  ('toeic_speaking', '多益口說練習', '考試與段考', true, false, 30, -1, -1, 0)
ON CONFLICT (feature) DO NOTHING;

-- Default ticket settings (confirmed by Wei 2026-12-07; admin-adjustable
-- at /admin/speaking-tickets). Never overwrite an admin's saved values.
INSERT INTO platform_settings ("key", "value") VALUES
  ('speaking_ticket_settings', '{"freeDailyGrant":1,"proDailyGrant":3,"streak7Bonus":2,"inviteBonus":2,"dailyTasksBonus":1,"maxTicketsHeld":10,"sessionMinutes":60,"graceMinutes":10}'::jsonb)
ON CONFLICT ("key") DO NOTHING;

-- Verification: tables exist and the two feature rows are present.
SELECT 'speaking_tickets' AS table_name, count(*) AS rows FROM "speaking_tickets"
UNION ALL SELECT 'speaking_ticket_ledger', count(*) FROM "speaking_ticket_ledger"
UNION ALL SELECT 'speaking_sessions', count(*) FROM "speaking_sessions"
UNION ALL SELECT 'speaking_reviews', count(*) FROM "speaking_reviews"
UNION ALL SELECT 'feature_permissions:speaking', count(*) FROM feature_permissions
  WHERE feature IN ('ielts_speaking', 'toeic_speaking');
