-- 0233: mailing campaign — 大改版全員信活動成效追蹤（2026-12-15）。
-- 背景：寄件專區新增「大改版全員信」預設範本（scenario =
-- redesign_announcement，第 11 個預設情境），一次寄給全部註冊者，
-- 信中帶 Wei 自己產生的 30 天 PRO 體驗連結；後台要看成效：
-- 已寄出／開信／點連結／寄信後登入／領取，逐人記錄。
-- 做法：
--   1. mailing_campaigns：一次寄送一筆，綁既有 mailing_bulk_sends 任務
--      與 Wei 產生的體驗兌換碼（coupons）。只存兌換碼 sha256，不存明碼連結。
--   2. mailing_campaign_recipients：逐人成效（寄出／開信／點擊／登入／領取
--      時間與次數）。token_hash 是逐人追蹤 token 的 sha256，明碼只在信裡。
--   3. 部分唯一索引 mailing_templates_default_scenario_uq 更新為 11 個
--      預設情境（含 redesign_announcement）；更新前先清掉該情境的重複列
--      （只留最新一筆），避免建索引失敗。
-- 逐封寄送紀錄仍寫既有 email_message_logs（kind='mailing_bulk'，
-- metadata 另帶 campaignId），不另建寄送紀錄表，與自動信共用同一套。
-- 領取資格權威仍是 coupons + coupon_redemptions（每帳號一次）。
-- Run in Neon. All statements are idempotent (safe to run twice).

CREATE TABLE IF NOT EXISTS "mailing_campaigns" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "bulk_send_id" uuid REFERENCES "mailing_bulk_sends"("id") ON DELETE SET NULL,
  "template_id" uuid REFERENCES "mailing_templates"("id") ON DELETE SET NULL,
  "scenario" text NOT NULL DEFAULT 'redesign_announcement',
  "coupon_id" uuid REFERENCES "coupons"("id") ON DELETE SET NULL,
  "experience_code_hash" text NOT NULL DEFAULT '',
  "claim_days" integer NOT NULL DEFAULT 30,
  "link_expires_at" timestamptz,
  "tracking_window_days" integer NOT NULL DEFAULT 30,
  "is_test" boolean NOT NULL DEFAULT false,
  "created_by" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "mailing_campaigns_bulk_send_uq"
  ON "mailing_campaigns" ("bulk_send_id");
CREATE INDEX IF NOT EXISTS "mailing_campaigns_created_idx"
  ON "mailing_campaigns" ("created_at");
CREATE INDEX IF NOT EXISTS "mailing_campaigns_coupon_idx"
  ON "mailing_campaigns" ("coupon_id");

CREATE TABLE IF NOT EXISTS "mailing_campaign_recipients" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "campaign_id" uuid NOT NULL REFERENCES "mailing_campaigns"("id") ON DELETE CASCADE,
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "email" text NOT NULL DEFAULT '',
  "token_hash" text NOT NULL DEFAULT '',
  "send_status" text NOT NULL DEFAULT 'pending',
  "sent_at" timestamptz,
  "failed_at" timestamptz,
  "opened_at" timestamptz,
  "open_count" integer NOT NULL DEFAULT 0,
  "clicked_at" timestamptz,
  "click_count" integer NOT NULL DEFAULT 0,
  "first_login_after_at" timestamptz,
  "login_count_after" integer NOT NULL DEFAULT 0,
  "claimed_at" timestamptz,
  "claimed_by_user_id" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "mailing_campaign_recipients_campaign_user_uq"
  ON "mailing_campaign_recipients" ("campaign_id", "user_id");
-- 部分唯一：還沒寄出的人 token_hash 是空字串，多人可共存；有 token 後唯一。
CREATE UNIQUE INDEX IF NOT EXISTS "mailing_campaign_recipients_token_uq"
  ON "mailing_campaign_recipients" ("token_hash")
  WHERE "token_hash" <> '';
CREATE INDEX IF NOT EXISTS "mailing_campaign_recipients_user_idx"
  ON "mailing_campaign_recipients" ("user_id", "sent_at");
CREATE INDEX IF NOT EXISTS "mailing_campaign_recipients_campaign_claimed_idx"
  ON "mailing_campaign_recipients" ("campaign_id", "claimed_at");

-- 預設範本情境從 10 個變 11 個：先清 11 個預設情境的重複列
-- （每種只留最新一筆，與 mailing_dedupe_default_templates.sql 相同做法；
-- 一般／自訂範本不動），再重建部分唯一索引。先清重複才不會建索引失敗
-- 又把舊索引弄丟。
DELETE FROM "mailing_templates" t
USING (
  SELECT id,
    ROW_NUMBER() OVER (
      PARTITION BY scenario
      ORDER BY updated_at DESC, created_at DESC, id DESC
    ) AS rn
  FROM "mailing_templates"
  WHERE "scenario" IN (
    'inactivity_warning','welcome','new_paper','exam_reminder','pro_notice',
    'study_reminder','maintenance','festival','nova_reward','invite_friends',
    'redesign_announcement'
  )
) ranked
WHERE t.id = ranked.id
  AND ranked.rn > 1;

DROP INDEX IF EXISTS "mailing_templates_default_scenario_uq";
CREATE UNIQUE INDEX IF NOT EXISTS "mailing_templates_default_scenario_uq"
  ON "mailing_templates" ("scenario")
  WHERE "scenario" IN (
    'inactivity_warning',
    'welcome',
    'new_paper',
    'exam_reminder',
    'pro_notice',
    'study_reminder',
    'maintenance',
    'festival',
    'nova_reward',
    'invite_friends',
    'redesign_announcement'
  );
