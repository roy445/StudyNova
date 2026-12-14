-- 排行榜積分 + 寶箱 + 每月年級結算（Wei 2026-12-14 核准）
-- 可重跑（re-run safe）。users 主鍵欄位是 id（不是 user_id）。
CREATE TABLE IF NOT EXISTS "ranking_point_events" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users" ("id") ON DELETE CASCADE,
  "source" text NOT NULL,
  "nova_amount" integer NOT NULL,
  "points" integer NOT NULL,
  "questions" integer NOT NULL DEFAULT 0,
  "paper_grade" integer,
  "season_grade" integer NOT NULL,
  "month_key" text NOT NULL,
  "idempotency_key" text NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "ranking_point_idem_uq" ON "ranking_point_events" ("idempotency_key");
CREATE INDEX IF NOT EXISTS "ranking_point_month_idx" ON "ranking_point_events" ("month_key", "season_grade");
CREATE INDEX IF NOT EXISTS "ranking_point_user_idx" ON "ranking_point_events" ("user_id");

CREATE TABLE IF NOT EXISTS "user_chest_claims" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users" ("id") ON DELETE CASCADE,
  "tier" integer NOT NULL,
  "lifetime_points" integer NOT NULL,
  "claimed_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "user_chest_claim_uq" ON "user_chest_claims" ("user_id", "tier");

CREATE TABLE IF NOT EXISTS "monthly_leaderboard_settlements" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "month_key" text NOT NULL,
  "grade" integer NOT NULL,
  "settled_at" timestamptz NOT NULL DEFAULT now(),
  "top1_user_id" uuid REFERENCES "users" ("id") ON DELETE SET NULL,
  "top2_user_id" uuid REFERENCES "users" ("id") ON DELETE SET NULL,
  "top3_user_id" uuid REFERENCES "users" ("id") ON DELETE SET NULL,
  "detail" text NOT NULL DEFAULT ''
);
CREATE UNIQUE INDEX IF NOT EXISTS "monthly_settlement_uq" ON "monthly_leaderboard_settlements" ("month_key", "grade");

ALTER TABLE "user_avatar_settings" ADD COLUMN IF NOT EXISTS "equipped_chest_avatar_code" text;

-- 歷史回算：白名單來源正數入帳 1 Nova = 1 分。
-- 限制（誠實說明）：舊交易未存試卷年級，歷史不折算（100%）；
-- 賽季年級以目前 user_settings.grade 回算（無設定者高一），
-- 過去月份的年級可能與當時不同；上線後新事件即時正確記錄。
INSERT INTO "ranking_point_events"
  ("user_id", "source", "nova_amount", "points", "questions", "paper_grade", "season_grade", "month_key", "idempotency_key", "created_at")
SELECT t."user_id", t."source", t."amount", t."amount", 0, NULL,
       COALESCE(NULLIF(s."grade", 0), 1),
       to_char(t."created_at" AT TIME ZONE 'Asia/Taipei', 'YYYY-MM'),
       'backfill:' || t."id"::text,
       t."created_at"
FROM "nova_transactions" t
LEFT JOIN "user_settings" s ON s."user_id" = t."user_id"
WHERE t."amount" > 0
  AND t."source" IN ('question_bank', 'daily_checkin', 'referral', 'referral_first_paper', 'referral_tier')
ON CONFLICT ("idempotency_key") DO NOTHING;

SELECT to_regclass('public.ranking_point_events') AS ranking_point_events,
       to_regclass('public.user_chest_claims') AS user_chest_claims,
       to_regclass('public.monthly_leaderboard_settlements') AS monthly_leaderboard_settlements,
       (SELECT count(*) FROM "ranking_point_events") AS point_events;
