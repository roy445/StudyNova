-- 0188: mailing — 寄件專區：信件範本 + 大量寄送任務。
-- 手動制：沒有任何自動寄信／自動刪除。提醒候選人門檻 = 30 天未活動（僅列入
-- 名單）；手動提醒後 7 天未回來 = 刪除候選人（僅列入名單，由管理員決定）。
-- 逐人寄送結果寫既有的 email_message_logs（kind='mailing_bulk'，
-- metadata.mailingBulkSendId），不再另建逐人表。
-- Run once in Neon. All statements are idempotent.

CREATE TABLE IF NOT EXISTS "mailing_templates" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "name" text NOT NULL,
  "scenario" text NOT NULL,
  "subject" text NOT NULL DEFAULT '',
  "body" text NOT NULL DEFAULT '',
  "variables" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "created_by" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "updated_by" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "mailing_templates_scenario_idx"
  ON "mailing_templates" ("scenario", "updated_at");

CREATE TABLE IF NOT EXISTS "mailing_bulk_sends" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "template_id" uuid REFERENCES "mailing_templates"("id") ON DELETE SET NULL,
  "scenario" text NOT NULL,
  "channel" text NOT NULL,
  "subject" text NOT NULL DEFAULT '',
  "body" text NOT NULL DEFAULT '',
  "audience" text NOT NULL DEFAULT 'users',
  "audience_ids" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "recipient_ids" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "status" text NOT NULL DEFAULT 'queued',
  "total" integer NOT NULL DEFAULT 0,
  "sent" integer NOT NULL DEFAULT 0,
  "failed" integer NOT NULL DEFAULT 0,
  "skipped" integer NOT NULL DEFAULT 0,
  "cap" integer NOT NULL DEFAULT 400,
  "error" text NOT NULL DEFAULT '',
  "created_by" uuid REFERENCES "users"("id") ON DELETE SET NULL,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now(),
  "completed_at" timestamptz
);
CREATE INDEX IF NOT EXISTS "mailing_bulk_sends_status_idx"
  ON "mailing_bulk_sends" ("status", "created_at");
CREATE INDEX IF NOT EXISTS "mailing_bulk_sends_creator_idx"
  ON "mailing_bulk_sends" ("created_by", "created_at");
