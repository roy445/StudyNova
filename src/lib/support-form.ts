/**
* 回報問題表單的分分類欄位設定（Wei 2026-12-13 21:43：選了分類就顯示不同的欄位）。
*
* 這個模組是前後端共用的唯一真相來源：
* - 公開表單 (src/app/(public)/support/page.tsx) 依分類渲染欄位、做必填驗證。
* - 後端 (src/server/routes/support-routes.ts) 用同一份設定驗證 details、
* 並在 details 欄位尚未遷移時把補充資訊寫進 description（fallback，不丟資料）。
* - 後台工單頁用同一份設定顯示補充資訊的中文標籤。
*
* 儲存方式：補充資訊存在 issue_reports.details (JSONB, drizzle/0203)。
* 後端沒有該欄位時（Wei 還沒跑 0191 前）一律以區塊寫進
* description，管理員在工單描述裡就看得到，不會遺失。
*/

export type SupportFieldType = "text" | "textarea" | "select";

export type SupportFieldDef = {
key: string;
label: string;
type: SupportFieldType;
required: boolean;
placeholder?: string;
hint?: string;
options?: Array<{ value: string; label: string}>;
maxLength?: number;
};

export const SUPPORT_CATEGORY_FIELDS: Record<string, SupportFieldDef[]> = {
bug: [
{ key: "repro", label: "重現步驟", type: "textarea", required: true, placeholder: "例如：打開題庫 → 點高二 → 畫面空白", hint: "寫出你做了什麼、做到哪一步出問題", maxLength: 1000},
{ key: "device", label: "裝置／瀏覽器", type: "text", required: false, placeholder: "例如：iPhone Safari、Windows Chrome", maxLength: 120},
{ key: "expected", label: "預期結果", type: "text", required: false, placeholder: "例如：應該要顯示高二考卷", maxLength: 200},
],
ai: [
{
key: "aiFeature",
label: "哪個 AI 功能",
type: "select",
required: true,
options: [
{ value: "novi", label: "Novi 對話"},
{ value: "ai_solution", label: "AI 解題"},
{ value: "ai_workspace", label: "AI 教材工作區"},
{ value: "essay", label: "英文作文批改"},
{ value: "ocr", label: "拍照辨識（OCR）"},
{ value: "speech", label: "AI 朗讀／錄音評分"},
{ value: "other", label: "其他 AI 功能"},
],
},
{ key: "aiPrompt", label: "你問了什麼／做了什麼", type: "textarea", required: false, placeholder: "貼上你問 Novi 的問題，或說明你當時在做什麼", hint: "不要貼密碼或個人資料", maxLength: 1000},
],
account: [
{ key: "novaId", label: "NOVA ID", type: "text", required: false, placeholder: "例如：NV-XXXX-XXXX", hint: "在「我的 Nova」頁面可以找到，方便管理員定位你的帳號", maxLength: 20},
{ key: "regEmail", label: "註冊 Email", type: "text", required: false, placeholder: "你註冊時用的 Email", maxLength: 180},
],
weekly: [
{ key: "week", label: "哪一週", type: "text", required: true, placeholder: "例如：2026-12-08 那週，或週次標題", maxLength: 120},
{ key: "question", label: "哪一題", type: "text", required: false, placeholder: "例如：單字第 5 題、考卷第 12 題", maxLength: 120},
],
content: [
{ key: "material", label: "哪份教材／考卷", type: "text", required: true, placeholder: "例如：高一上學期第三次段考、某份教材名稱", maxLength: 200},
{ key: "question", label: "哪一題", type: "text", required: false, placeholder: "例如：第 8 題", maxLength: 120},
],
tester: [
{ key: "testedFeature", label: "測試的功能", type: "text", required: true, placeholder: "例如：新版 Novi 星旅、排行榜", maxLength: 200},
{ key: "device", label: "測試裝置", type: "text", required: false, placeholder: "例如：iPhone Safari、Windows Chrome", maxLength: 120},
],
membership: [
{ key: "record", label: "相關紀錄", type: "textarea", required: false, placeholder: "例如：12/13 完成每日任務但沒拿到 Nova；或寫下大概的時間", hint: "寫下發生時間與相關紀錄，方便對帳", maxLength: 500},
],
suggestion: [],
other: [],
};

/** 會顯示「錯誤代碼／追蹤編號」的分類（技術類）；其他分類不需要這兩個欄位。 */
export const SUPPORT_TECH_CATEGORIES = new Set(["bug", "ai", "account", "weekly"]);

export const SUPPORT_DESCRIPTION_HINTS: Record<string, string> = {
bug: "請說明：1) 你做了什麼 2) 預期結果 3) 實際結果 4) 使用的裝置／瀏覽器",
ai: "請說明 AI 回答哪裡不對、你原本想問什麼；可以貼上對話內容（不要貼密碼）",
account: "請說明登入或帳號遇到的狀況，例如在哪一步卡住、畫面顯示什麼",
weekly: "請說明小考哪裡有問題，例如題目錯誤、無法作答、成績不對",
content: "請說明哪裡錯了、正確的應該是什麼",
tester: "請說明測試時發現的問題、發生的步驟",
membership: "請說明 Nova、會員或點數遇到的問題",
suggestion: "請說明你希望新增或改進的功能、想解決什麼問題",
other: "請說明：1) 你做了什麼 2) 預期結果 3) 實際結果 4) 使用的裝置／瀏覽器",
};

/** 顯示用的中文值：select 欄位存 value、顯示 label。 */
export function supportFieldDisplayValue(field: SupportFieldDef, value: string): string {
if (field.type === "select" && field.options) {
return field.options.find((o) => o.value === value)?.label?? value;
}
return value;
}

/**
* 把補充資訊格式化成寫進 description 的區塊（只有 details 欄位尚未遷移時才用）。
* 只列出有填的值；沒有任何值時回傳空字串。
*/
export function formatSupportDetailsBlock(category: string, details: Record<string, string>): string {
const fields = SUPPORT_CATEGORY_FIELDS[category]?? [];
const lines = fields
.map((f) => ({ label: f.label, value: supportFieldDisplayValue(f, (details[f.key]?? "").trim()) }))
.filter((x) => x.value.length > 0)
.map((x) => `${x.label}：${x.value}`);
if (!lines.length) return "";
return `【分類補充資訊】\n${lines.join("\n")}`;
}

/** 只保留目前分類的欄位鍵（切換分類送出時用；其他分類的舊值不送出）。 */
export function filterSupportDetails(category: string, details: Record<string, string>): Record<string, string> {
const keys = new Set((SUPPORT_CATEGORY_FIELDS[category]?? []).map((f) => f.key));
const out: Record<string, string> = {};
for (const [k, v] of Object.entries(details)) {
const value = v.trim();
if (keys.has(k) && value.length > 0) out[k] = value.slice(0, 1000);
}
return out;
}
