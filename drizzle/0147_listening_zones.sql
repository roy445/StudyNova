-- Listening zones (Phase 1: IELTS + TOEIC) + VOA daily listening.
-- All statements are idempotent. The users table PK column is "id"
-- (users.userId in Drizzle maps to column "id"); a past migration failed
-- by referencing "user_id" on users, so do NOT change that reference.
-- Content rows (listening_sets / listening_questions / voa_stories) are
-- seeded by later migrations; this file only creates the schema + the
-- feature_permissions rows. VOA content rows come from migration 0152.

CREATE TABLE IF NOT EXISTS "listening_sets" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "zone" text NOT NULL, -- 'ielts' | 'toeic'
  "part" text NOT NULL, -- e.g. '1' | '2' | '3' | '4'
  "title" text NOT NULL,
  "script" text NOT NULL,
  "audio_url" text,
  "difficulty" text NOT NULL DEFAULT 'normal',
  "sort_order" integer NOT NULL DEFAULT 0,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "listening_sets_zone_part_order_uq"
  ON "listening_sets" ("zone", "part", "sort_order");

CREATE TABLE IF NOT EXISTS "listening_questions" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "set_id" uuid NOT NULL REFERENCES "listening_sets"("id") ON DELETE CASCADE,
  "q_index" integer NOT NULL,
  "question" text NOT NULL,
  "options" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "answer" text NOT NULL,
  "explanation" text NOT NULL DEFAULT ''
);
CREATE UNIQUE INDEX IF NOT EXISTS "listening_questions_set_q_uq"
  ON "listening_questions" ("set_id", "q_index");
CREATE INDEX IF NOT EXISTS "listening_questions_set_idx"
  ON "listening_questions" ("set_id");

CREATE TABLE IF NOT EXISTS "listening_attempts" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "set_id" uuid NOT NULL REFERENCES "listening_sets"("id") ON DELETE CASCADE,
  "score" integer NOT NULL,
  "total" integer NOT NULL,
  "answers" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "mode" text NOT NULL DEFAULT 'practice', -- 'practice' | 'exam'
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "listening_attempts_user_idx"
  ON "listening_attempts" ("user_id", "created_at");

CREATE TABLE IF NOT EXISTS "voa_stories" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "title" text NOT NULL,
  "audio_url" text NOT NULL,
  "transcript" text NOT NULL,
  "level" text NOT NULL DEFAULT 'intermediate',
  "source_url" text NOT NULL DEFAULT '',
  "published_date" date,
  "sort_order" integer NOT NULL DEFAULT 0,
  "created_at" timestamptz NOT NULL DEFAULT now()
);

-- Feature rows: generous free limits on purpose (30 sets/day free, Pro
-- unlimited). Core listening practice must NOT be Pro-only. VOA daily is
-- unlimited for everyone (-1 = unlimited).
INSERT INTO feature_permissions (feature, label, category, enabled, pro_only, free_daily_limit, pro_daily_limit, monthly_limit, nova_cost) VALUES
  ('ielts_listening', '雅思聽力練習', '考試與段考', true, false, 30, -1, -1, 0),
  ('toeic_listening', '多益聽力練習', '考試與段考', true, false, 30, -1, -1, 0),
  ('voa_daily', 'VOA 每日聽力', '考試與段考', true, false, -1, -1, -1, 0)
ON CONFLICT (feature) DO NOTHING;

-- Verification: tables exist and the three feature rows are present.
SELECT 'listening_sets' AS table_name, count(*) AS rows FROM "listening_sets"
UNION ALL SELECT 'listening_questions', count(*) FROM "listening_questions"
UNION ALL SELECT 'listening_attempts', count(*) FROM "listening_attempts"
UNION ALL SELECT 'voa_stories', count(*) FROM "voa_stories"
UNION ALL SELECT 'feature_permissions:listening', count(*) FROM feature_permissions
  WHERE feature IN ('ielts_listening', 'toeic_listening', 'voa_daily');
