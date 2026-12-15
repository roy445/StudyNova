-- 0232：寄送紀錄標記自動／手動 ＋ 待刪除清單案件表（2026-12-15）
-- 可重跑（IF NOT EXISTS）。請在部署這批程式之前或同時執行：
-- 程式改成「先寫寄送紀錄、寫成功才寄信」，origin 欄位不存在時寄信會被擋下。
-- users 主鍵欄位是 id（不是 user_id），外鍵一律 REFERENCES users(id)。

-- 1) 寄送紀錄來源：automatic（系統自動）| manual（管理員手動）| unknown（舊紀錄）
ALTER TABLE "email_message_logs" ADD COLUMN IF NOT EXISTS "origin" text NOT NULL DEFAULT 'unknown';

CREATE INDEX IF NOT EXISTS "email_logs_origin_idx" ON "email_message_logs" ("origin", "created_at");

-- 2) 待刪除清單案件：警告信寄出後開始 7 天倒數（既有政策），
--    到期進清單等管理員決定；系統永遠不自動刪除。
--    status：warning | pre_delete_notice_sent | cancelled_login | cancelled_admin | deleted
CREATE TABLE IF NOT EXISTS "account_deletion_cases" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid REFERENCES users(id) ON DELETE SET NULL,
  "display_name" text NOT NULL DEFAULT '',
  "email" text NOT NULL DEFAULT '',
  "nova_id" text NOT NULL DEFAULT '',
  "status" text NOT NULL DEFAULT 'warning',
  "reason" text NOT NULL DEFAULT '',
  "warning_sent_at" timestamptz NOT NULL DEFAULT now(),
  "deadline_at" timestamptz NOT NULL,
  "login_after_warning_at" timestamptz,
  "pre_delete_notice_sent_at" timestamptz,
  "cancelled_at" timestamptz,
  "deleted_at" timestamptz,
  "created_by" uuid REFERENCES users(id) ON DELETE SET NULL,
  "metadata" jsonb NOT NULL DEFAULT '{}'::jsonb,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS "account_deletion_cases_status_idx" ON "account_deletion_cases" ("status", "deadline_at");

CREATE INDEX IF NOT EXISTS "account_deletion_cases_user_idx" ON "account_deletion_cases" ("user_id");

-- 同一使用者同時只能有一件進行中的案件
CREATE UNIQUE INDEX IF NOT EXISTS "account_deletion_cases_open_user_uq"
  ON "account_deletion_cases" ("user_id")
  WHERE "status" IN ('warning', 'pre_delete_notice_sent');

-- 3) 回填：已寄過警告信、還沒回來登入的使用者，先建案件進待刪除清單
--    （倒數截止＝警告信時間＋7 天，和警告信文案一致）。已回來登入的不建。
--    可重跑：進行中案件已存在時跳過（部分唯一索引仲裁）。
INSERT INTO "account_deletion_cases" ("user_id", "display_name", "email", "nova_id", "status", "reason", "warning_sent_at", "deadline_at")
SELECT
  u."id",
  u."display_name",
  u."email",
  u."nova_id",
  'warning',
  '久未登入，經提醒後仍未回來，由管理員決定刪除',
  u."inactive_first_notified_at",
  u."inactive_first_notified_at" + interval '7 days'
FROM "users" u
WHERE u."inactive_reminder_count" > 0
  AND u."inactive_first_notified_at" IS NOT NULL
  AND u."role" = 'student'
  AND u."is_system" = false
  AND u."status" = 'active'
  AND (u."last_login_at" IS NULL OR u."last_login_at" < u."inactive_first_notified_at")
ON CONFLICT ("user_id") WHERE "status" IN ('warning', 'pre_delete_notice_sent') DO NOTHING;
