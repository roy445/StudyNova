-- 清重複：mailing_templates 預設範本去重（Wei 在 Neon 手動跑一次）。
--
-- 背景：舊版 ensureDefaultTemplates 是 check-then-insert，管理員頁面並行
-- 呼叫時把 11 個預設範本各寫了多份；加上「建立大聲版提醒範本」按鈕沒有
-- 後端防重，inactivity_warning 也可能有多份。
--
-- 做法：11 個預設情境每種只留最新一筆（updatedAt 最新，再比 createdAt），
-- 其餘刪除。留「最新」的原因：預設範本內容除 inactivity_warning 外各份
-- 完全相同，留哪份都一樣；inactivity_warning 的最新一份是正式版品牌文案
-- （舊版是寫入後原地升級，updatedAt 會被刷到最新；若是按鈕後來建立的，
-- 內容本身就是正式版）。注意：如果 Wei 曾經改過「較舊那份」重複範本的
-- 內文，那份改動會被刪掉——執行前請先看一眼 SELECT 預覽（見下方註解）。
--
-- 執行順序（重要）：先跑這個檔案，再跑 drizzle/0190_mailing_default_template_unique.sql
-- 建部分唯一索引。順序反了，建索引會因既有重複而失敗。
-- 只動 11 個預設情境：管理員自訂的 general／announcement／custom 一筆
-- 都不刪。被 mailing_bulk_sends.template_id 指到的範本若被刪，FK 是
-- ON DELETE SET NULL，已寄紀錄（主旨／內文快照）不受影響。
-- 可重複執行：第二次跑時每種情境只剩一筆，rn 都是 1，什麼都不刪。
-- Run once in Neon, BEFORE 0190. Safe to run twice.

-- 執行前先看一眼（確認要留的是哪一筆；不需要可以跳過）：
-- SELECT scenario, id, name, updated_at, created_at
--   FROM mailing_templates
--   WHERE scenario IN ('inactivity_warning','welcome','new_paper','exam_reminder','pro_notice','study_reminder','maintenance','festival','nova_reward','invite_friends','redesign_announcement')
--   ORDER BY scenario, updated_at DESC, created_at DESC;

DELETE FROM "mailing_templates" t
USING (
  SELECT id,
    ROW_NUMBER() OVER (
      PARTITION BY scenario
      ORDER BY updated_at DESC, created_at DESC, id DESC
    ) AS rn
  FROM "mailing_templates"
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
    'invite_friends','redesign_announcement'
  )
) ranked
WHERE t.id = ranked.id
  AND ranked.rn > 1;
