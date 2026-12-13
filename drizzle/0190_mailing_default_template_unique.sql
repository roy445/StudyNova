-- 0190: mailing — 預設範本情境部分唯一索引（擋住範本重複的資料庫層防線）。
--
-- 問題：mailing_templates 沒有任何唯一約束，ensureDefaultTemplates 舊版是
-- check-then-insert，管理員頁面同時打 GET /admin/mailing/overview 與
-- GET /admin/mailing/templates（兩個都觸發 seed），第一次開頁就把 10 個
-- 預設範本各寫兩份；之後每次並行載入都可能再加一份。
--
-- 這個索引只擋 10 個預設情境（inactivity_warning、welcome、new_paper、
-- exam_reminder、pro_notice、study_reminder、maintenance、festival、
-- nova_reward、invite_friends）每種一筆；管理員自訂的 general／
-- announcement／custom 不在判斷式內，照樣可以多筆。程式層配合：
-- src/server/mailing.ts 的 ensureDefaultTemplates 改走 INSERT ... ON
-- CONFLICT DO NOTHING（仲裁目標就是這個索引），建立／改情境時先檢查，
-- 漏網的並行寫入由索引報 23505 再轉成 400。
--
-- 執行順序（重要）：先跑 drizzle/mailing_dedupe_default_templates.sql
-- 清掉既有重複，再跑這個檔案。如果表裡還有同情境多筆，這個 CREATE
-- UNIQUE INDEX 會直接失敗（Postgres 不允許在有重複的欄位上建唯一索引），
-- 那是預期的——先清重複，再重跑本檔案即可。本檔案本身可重複執行
-- （IF NOT EXISTS）。
-- Run in Neon, after the dedupe cleanup. All statements are idempotent.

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
    'invite_friends'
  );
