/**
* Novi 長期記憶 + 註冊問卷答案的共用邏輯（Wei 2026-12-13：Novi 記憶沒在運作、
* 註冊時問的問題要記住，不然就白問了）。
*
* 問題根源（2026-12-13 檢查）：
* 1. 註冊／入門問卷的答案只寫進 user_settings，Novi 對話只在該對話的
* allowContext 包含 "settings" 時才讀；新對話預設 allowContext 是 []，
* 所以 Novi 預設完全不知道使用者的稱呼、年級、英文程度、學習方式——
* 問卷等於白問。
* 2. ai_memory 只有在 AI 主動提出 save_memory 且學生點「執行」確認後才會
* 寫入，而且系統提示把 key 限死在 4 個，實務上幾乎從來不寫，所以
* Novi 跨對話什麼都記不住。
*
* 修正：
* - 註冊問卷答案在存檔時同步寫進 ai_memory（seed），從第一天起 Novi
* 就有使用者的長期記憶。
* - 入門問卷的個人檔案（稱呼、年級、英文程度、學習方式、解釋偏好、
* 每日目標）每一次對話都帶進 context，不再被 "settings" 開關擋住。
* 使用者在入門問卷時就被告知「這些設定會直接影響 AI 建議」，所以
* 這份個人檔案是入門時就同意給 Novi 用的；成績、錯題、教材、計畫、
* 待辦、本頁內容仍維持逐對話授權。
* - save_memory 的 key 放寬到所有長期事實（不只 4 個），仍走確認流程、
* 仍禁存身分證、地址、聯絡方式、健康、財務等敏感資料。
*/
import { and, desc, eq, isNull, ne, sql} from "drizzle-orm";
import { db} from "@/db";
import { aiMemory, userSettings} from "@/db/schema";

/** Novi 可以儲存的長期記憶 key（限長期事實，絕不含敏感個資）。 */
export const NOVI_MEMORY_KEYS = [
"preferred_name",
"grade",
"school_name",
"english_level",
"learning_style",
"explanation_preference",
"reminder_preference",
"goal",
"weak_subject",
"exam_target",
"study_habit",
"favorite_subject",
"daily_goal_minutes",
"daily_word_count",
] as const;

export type NoviMemoryKey = (typeof NOVI_MEMORY_KEYS)[number];

export type UserSettingsRow = typeof userSettings.$inferSelect;

const GRADE_LABEL: Record<number, string> = { 1: "一年級", 2: "二年級", 3: "三年級"};
const SCHOOL_LEVEL_LABEL: Record<string, string> = { junior: "國中", senior: "高中"};
const ENGLISH_LEVEL_LABEL: Record<string, string> = {
A1: "A1 入門",
A2: "A2 基礎",
B1: "B1 進階",
B2: "B2 高階",
C1: "C1 精熟",
};
const EXPLANATION_PREFERENCE_LABEL: Record<string, string> = {
simple_then_deep: "先簡單，需要時深入",
detailed: "一開始就詳細",
examples_first: "先看例子",
visual_first: "先用圖像或比喻",
};

/** 把入門問卷／學習設定轉成要寫進 ai_memory 的 key/value（只取有值的欄位）。 */
export function onboardingMemoryEntries(settings: Partial<UserSettingsRow>): Array<{ key: NoviMemoryKey; value: string}> {
const entries: Array<{ key: NoviMemoryKey; value: string}> = [];
const name = (settings.preferredName?? "").trim();
if (name) entries.push({ key: "preferred_name", value: name});
if (settings.grade) {
const level = SCHOOL_LEVEL_LABEL[settings.schoolLevel?? ""]?? "";
entries.push({ key: "grade", value: `${level}${GRADE_LABEL[settings.grade]?? `${settings.grade}年級`}`.trim()});
}
const school = (settings.schoolName?? "").trim();
if (school) entries.push({ key: "school_name", value: school});
if (settings.englishLevel) entries.push({ key: "english_level", value: ENGLISH_LEVEL_LABEL[settings.englishLevel]?? settings.englishLevel});
const style = (settings.learningStyle?? "").trim();
if (style) entries.push({ key: "learning_style", value: style});
if (settings.explanationPreference) entries.push({ key: "explanation_preference", value: EXPLANATION_PREFERENCE_LABEL[settings.explanationPreference]?? settings.explanationPreference});
if (settings.dailyGoalMinutes) entries.push({ key: "daily_goal_minutes", value: `${settings.dailyGoalMinutes} 分鐘`});
if (settings.dailyWordCount) entries.push({ key: "daily_word_count", value: `每天 ${settings.dailyWordCount} 個單字`});
return entries;
}

/**
* 把入門問卷答案同步寫進 ai_memory（註冊問卷不再白問）。
* 只動 sourceType 是 "user" 的舊列（入門問卷或 save_memory 寫的），
* 不覆蓋其他來源寫的記憶。失敗不丟錯（設定存檔本身不能因此失敗），
* 由呼叫端決定要不要記 log。
*/
export async function syncOnboardingMemory(userId: string, settings: Partial<UserSettingsRow>): Promise<void> {
const entries = onboardingMemoryEntries(settings);
if (!entries.length) return;
await db.transaction(async (tx) => {
const existing = await tx
.select({ key: aiMemory.key, sourceType: aiMemory.sourceType})
.from(aiMemory)
.where(and(eq(aiMemory.userId, userId), isNull(aiMemory.deletedAt)));
const byKey = new Map(existing.map((row) => [row.key, row.sourceType]));
for (const entry of entries) {
const sourceType = byKey.get(entry.key);
if (sourceType!== undefined && sourceType!== "user") continue;
await tx
.insert(aiMemory)
.values({
userId,
key: entry.key,
value: entry.value,
scope: "profile",
sourceType: "user",
confidence: 90,
consentStatus: "active",
lastUsedAt: new Date(),
})
.onConflictDoUpdate({
target: [aiMemory.userId, aiMemory.key],
set: {
value: entry.value,
scope: "profile",
sourceType: "user",
confidence: 90,
consentStatus: "active",
deletedAt: null,
lastUsedAt: new Date(),
updatedAt: new Date(),
},
});
}
});
}

/** 讀取 Novi 可用的長期記憶（未刪除、未過期、同意使用中；對話暫存不算）。 */
export async function loadNoviMemory(userId: string): Promise<Array<{ key: string; value: string}>> {
const rows = await db
.select({ key: aiMemory.key, value: aiMemory.value})
.from(aiMemory)
.where(
and(
eq(aiMemory.userId, userId),
ne(aiMemory.sourceType, "ai_conversation"),
eq(aiMemory.consentStatus, "active"),
isNull(aiMemory.deletedAt),
sql`(${aiMemory.expiresAt} is null or ${aiMemory.expiresAt} > now())`,
),
)
.orderBy(desc(aiMemory.confidence), desc(aiMemory.updatedAt))
.limit(20);
return rows;
}

/**
* 入門問卷個人檔案的 context 區塊：每一次 Novi 對話都帶，不再被
* "settings" 授權開關擋住（見檔頭說明：入門時使用者已同意 Novi 用
* 這些設定來給 AI 建議）。沒有任何設定時回傳 null。
*/
export function formatProfileBlock(settings: UserSettingsRow | null | undefined): string | null {
if (!settings) return null;
const bits: string[] = [];
const name = (settings.preferredName?? "").trim();
if (name) bits.push(`稱呼：${name}`);
if (settings.grade) {
const level = SCHOOL_LEVEL_LABEL[settings.schoolLevel?? ""]?? "";
const school = (settings.schoolName?? "").trim();
bits.push(`${level}${GRADE_LABEL[settings.grade]?? `${settings.grade}年級`}${school? `（${school}）`: ""}`.trim());
}
if (settings.englishLevel) bits.push(`英文程度 ${ENGLISH_LEVEL_LABEL[settings.englishLevel]?? settings.englishLevel}`);
const style = (settings.learningStyle?? "").trim();
if (style) bits.push(`學習方式：${style}`);
if (settings.explanationPreference) bits.push(`解釋偏好：${EXPLANATION_PREFERENCE_LABEL[settings.explanationPreference]?? settings.explanationPreference}`);
if (settings.dailyGoalMinutes) bits.push(`每日目標 ${settings.dailyGoalMinutes} 分鐘`);
if (settings.dailyWordCount) bits.push(`每日單字 ${settings.dailyWordCount} 個`);
if (!bits.length) return null;
return `${bits.join("；")}`;
}

/** 讀取使用者的學習設定（給 buildContext 用）。 */
export async function loadUserSettings(userId: string): Promise<UserSettingsRow | null> {
const rows = await db.select().from(userSettings).where(eq(userSettings.userId, userId)).limit(1);
return rows[0]?? null;
}
