-- StudyNova 回報表單分類欄位 — 2026-12-13（Wei：表單要根據不同問題給不一樣的欄位）
--
-- 新增 issue_reports.details (JSONB)：存放各分類的補充資訊，例如
-- bug 的重現步驟／裝置、weekly 的週次／題號、content 的教材／題號、
-- account 的 NOVA ID、ai 的 AI 功能、tester 的測試功能、membership 的相關紀錄。
-- 鍵名與中文標籤見 src/lib/support-form.ts（SUPPORT_CATEGORY_FIELDS）。
--
-- Re-run-safe：ADD COLUMN IF NOT EXISTS；已執行過再跑也沒事。
-- 注意：程式碼容忍這個欄位不存在（0203 未執行前，後端會把補充資訊寫進
-- description，不會讓回報失敗；後台讀取也會 fallback）。所以即使先推程式、
-- 晚點才跑這個 SQL，表單也不會壞；但結構化欄位要等跑完才有。
-- 執行後不需要再做任何事；舊回報的 details 會是 {}（空物件）。

ALTER TABLE issue_reports
ADD COLUMN IF NOT EXISTS details jsonb NOT NULL DEFAULT '{}';

-- 檢查：應該看到 details 欄位
SELECT column_name, data_type, column_default
FROM information_schema.columns
WHERE table_name = 'issue_reports' AND column_name = 'details';
