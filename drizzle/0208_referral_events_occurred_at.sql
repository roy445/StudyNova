-- 0208: referral_events.occurred_at — 修復分享邀請分析的欄位漂移（42703）。
--
-- 問題：Drizzle schema（src/db/schema/social.ts）原本把 referralEvents.occurredAt
-- 用 created() 對應到 created_at，但 0064 / 0145 建立的 referral_events 只有
-- occurred_at，沒有 created_at，所以 GET /admin/referrals/analytics 查詢
-- referral_events 時報 column referral_events.created_at does not exist (42703)，
-- 整頁分析失敗。Schema 已改為 timestamp("occurred_at", { withTimezone: true })，
-- occurred_at 是唯一正式欄位；本 SQL 不新增 created_at。
--
-- 本檔案可重複執行（re-run safe），並處理兩種既有形狀：
--   1. 正式版（0064 / 0145）：已有 occurred_at → 只補齊預設值 / NOT NULL / 索引。
--   2. 漂移版（依舊 schema 建表）：只有 created_at → 新增 occurred_at，
--      先用 created_at 回填，剩下的 NULL 用 now() 回填，再設 DEFAULT now()
--      與 NOT NULL。created_at 不刪除（回填後留著無害，也避免新程式部署前
--      舊程式讀不到欄位）；確認新程式上線後可自行 DROP COLUMN created_at。
--   3. referral_events 不存在但 referrals 存在 → 直接建立正式版表格。
--      兩張都不存在 → 跳過並提示先跑 drizzle/0145_referral_codes.sql。
--
-- 注意：建立唯一索引前會清掉重複的 (referral_id, event_type) 事件，
-- 只保留 occurred_at 最早的一筆（同時間保留 id 最小者）。這是程式本來就
-- 假設的不變量（referral_event_uq + onConflictDoNothing）；正式版表格
-- 本來就有唯一約束，所以正常情況下不會刪到任何資料。
-- Run in Neon (StudyNova database). All statements are idempotent.

DO $$
DECLARE
  has_created_at boolean;
BEGIN
  IF to_regclass('public.referral_events') IS NULL THEN
    IF to_regclass('public.referrals') IS NULL THEN
      RAISE NOTICE 'referral_events and referrals are both missing; run drizzle/0145_referral_codes.sql first, skipping 0208.';
      RETURN;
    END IF;
    CREATE TABLE "referral_events" (
      "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      "referral_id" uuid NOT NULL REFERENCES "referrals"("id") ON DELETE CASCADE,
      "event_type" text NOT NULL,
      "occurred_at" timestamptz NOT NULL DEFAULT now(),
      "metadata" jsonb NOT NULL DEFAULT '{}'::jsonb
    );
  END IF;

  -- Canonical timestamp column (nullable first so existing rows can backfill).
  ALTER TABLE "referral_events" ADD COLUMN IF NOT EXISTS "occurred_at" timestamptz;
  ALTER TABLE "referral_events" ADD COLUMN IF NOT EXISTS "metadata" jsonb;

  SELECT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'referral_events'
      AND column_name = 'created_at'
  ) INTO has_created_at;

  IF has_created_at THEN
    EXECUTE 'UPDATE "referral_events" SET "occurred_at" = "created_at" WHERE "occurred_at" IS NULL AND "created_at" IS NOT NULL';
  END IF;

  UPDATE "referral_events" SET "occurred_at" = now() WHERE "occurred_at" IS NULL;
  UPDATE "referral_events" SET "metadata" = '{}'::jsonb WHERE "metadata" IS NULL;

  ALTER TABLE "referral_events" ALTER COLUMN "occurred_at" SET DEFAULT now();
  ALTER TABLE "referral_events" ALTER COLUMN "occurred_at" SET NOT NULL;
  ALTER TABLE "referral_events" ALTER COLUMN "metadata" SET DEFAULT '{}'::jsonb;
  ALTER TABLE "referral_events" ALTER COLUMN "metadata" SET NOT NULL;

  -- Keep only the earliest event per (referral_id, event_type) so the
  -- unique index below can be created on a drifted table without one.
  DELETE FROM "referral_events" a
  USING "referral_events" b
  WHERE a."referral_id" = b."referral_id"
    AND a."event_type" = b."event_type"
    AND (a."occurred_at", a."id") > (b."occurred_at", b."id");

  CREATE UNIQUE INDEX IF NOT EXISTS "referral_event_uq"
    ON "referral_events" ("referral_id", "event_type");
  CREATE INDEX IF NOT EXISTS "referral_events_occurred_idx"
    ON "referral_events" ("occurred_at");
END $$;

-- 驗證：referral_events 不是 NULL、occurred_at_not_null = true 代表修好了。
-- legacy_created_at_present = true 表示舊的 created_at 還留著（無害，可日後自行刪除）。
SELECT
  to_regclass('public.referral_events') AS referral_events,
  EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'referral_events'
      AND column_name = 'occurred_at' AND is_nullable = 'NO'
  ) AS occurred_at_not_null,
  EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public' AND table_name = 'referral_events'
      AND column_name = 'created_at'
  ) AS legacy_created_at_present,
  EXISTS (
    SELECT 1 FROM pg_indexes
    WHERE schemaname = 'public' AND tablename = 'referral_events'
      AND indexname = 'referral_event_uq'
  ) AS referral_event_uq_present;

SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'referral_events'
ORDER BY ordinal_position;
