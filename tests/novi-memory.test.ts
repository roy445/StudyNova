import { describe, expect, it} from "vitest";
import { readFileSync} from "node:fs";
import { resolve} from "node:path";
import { eq, inArray} from "drizzle-orm";
import { db} from "@/db";
import { aiConversations, aiMemory, users, userSettings} from "@/db/schema";
import { buildContext} from "@/server/routes/ai-routes";
import {
formatProfileBlock,
loadNoviMemory,
NOVI_MEMORY_KEYS,
onboardingMemoryEntries,
syncOnboardingMemory,
type UserSettingsRow,
} from "@/server/novi-memory";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const aiRoutes = read("src/server/routes/ai-routes.ts");
const authRoutes = read("src/server/routes/auth-routes.ts");
const moderation = read("src/server/content-moderation.ts");
const aiEngine = read("src/server/ai.ts");

const SETTINGS = {
preferredName: "小明",
schoolLevel: "senior",
schoolName: "清水高中",
grade: 2,
englishLevel: "B1",
learningStyle: "例題＋圖像",
explanationPreference: "simple_then_deep",
dailyGoalMinutes: 45,
dailyWordCount: 10,
} as const;

function settingsRow(overrides: Partial<UserSettingsRow> = {}): UserSettingsRow {
return {
userId: "00000000-0000-4000-8000-000000000000",
schoolLevel: "senior",
schoolName: "清水高中",
grade: 2,
preferredName: "小明",
learningStyle: "例題＋圖像",
explanationPreference: "simple_then_deep",
proactiveAiReminders: true,
dailyGoalMinutes: 45,
favoriteSubjects: ["英文"],
englishLevel: "B1",
dailyWordCount: 10,
reminderTime: "20:00",
aiReminderFrequency: "normal",
theme: "dark",
reducedMotion: false,
updatedAt: new Date(),
...overrides,
};
}

/* --------------------------------------- 註冊問卷答案 → Novi 記憶 */

describe("Novi memory: onboarding answers become memory (Wei 2026-12-13)", () => {
it("onboardingMemoryEntries maps every questionnaire answer to a memory key", () => {
const entries = onboardingMemoryEntries({...SETTINGS});
const byKey = new Map(entries.map((e) => [e.key, e.value]));
expect(byKey.get("preferred_name")).toBe("小明");
expect(byKey.get("grade")).toBe("高中二年級");
expect(byKey.get("school_name")).toBe("清水高中");
expect(byKey.get("english_level")).toBe("B1 進階");
expect(byKey.get("learning_style")).toBe("例題＋圖像");
expect(byKey.get("explanation_preference")).toBe("先簡單，需要時深入");
expect(byKey.get("daily_goal_minutes")).toBe("45 分鐘");
expect(byKey.get("daily_word_count")).toBe("每天 10 個單字");
// every seeded key is in the allowed save_memory list
for (const entry of entries) expect(NOVI_MEMORY_KEYS).toContain(entry.key);
});

it("empty settings produce no memory entries", () => {
expect(onboardingMemoryEntries({})).toEqual([]);
expect(onboardingMemoryEntries({ preferredName: " ", schoolName: ""})).toEqual([]);
});

it("formatProfileBlock renders the onboarding profile for Novi context", () => {
const block = formatProfileBlock(settingsRow());
expect(block).toContain("稱呼：小明");
expect(block).toContain("高中二年級");
expect(block).toContain("清水高中");
expect(block).toContain("英文程度 B1 進階");
expect(block).toContain("學習方式：例題＋圖像");
expect(block).toContain("每日目標 45 分鐘");
expect(formatProfileBlock(null)).toBeNull();
expect(formatProfileBlock(settingsRow({ preferredName: "", schoolName: "", learningStyle: "", grade: 0, dailyGoalMinutes: 0, dailyWordCount: 0, englishLevel: "", explanationPreference: "" }))).toBeNull();
});

it("PATCH /account/settings syncs onboarding answers into ai_memory", () => {
expect(authRoutes).toContain("syncOnboardingMemory");
expect(authRoutes).toContain("await syncOnboardingMemory(user.userId, updated[0])");
});

it("save_memory accepts durable facts, not just the old 4 keys", () => {
expect(aiRoutes).toContain("z.enum(NOVI_MEMORY_KEYS)");
for (const key of ["grade", "goal", "weak_subject", "exam_target", "english_level", "school_name"]) {
expect(NOVI_MEMORY_KEYS).toContain(key);
}
expect(aiRoutes).not.toContain('z.enum(["preferred_name", "learning_style", "explanation_preference", "reminder_preference"])');
expect(aiRoutes).toContain("等學生點「執行」確認後才儲存");
});
});

/* --------------------------------- 每一次對話都帶個人檔案＋長期記憶 */

describe("Novi memory: profile + memory load on every conversation", () => {
it("buildContext is exported and always loads the onboarding profile", () => {
expect(aiRoutes).toContain("export async function buildContext");
expect(aiRoutes).toContain("formatProfileBlock");
// the profile is loaded unconditionally — never behind an allow.includes("settings") gate
expect(aiRoutes).not.toMatch(/if \(allow\.includes\("settings"\)\)/);
});

it("buildContext loads long-term memory and recent topics every time", () => {
expect(aiRoutes).toContain("loadNoviMemory(userId)");
expect(aiRoutes).toContain("");
expect(aiRoutes).toContain("");
});

it("buildContext runs its independent loaders in parallel", () => {
expect(aiRoutes).toContain("Promise.all([profilePromise, memoryPromise, topicsPromise");
});
});

/* ------------------------------------------------- AI 回覆速度：平行化 */

describe("AI reply speed: moderation classifier runs in parallel (Wei 2026-12-13)", () => {
it("the AI classifier is started before the chat reply and awaited after it", () => {
expect(moderation).toContain("export async function classifyUserContent");
expect(moderation).toContain("export function moderateUserContentLocal");
expect(moderation).toContain("export async function recordModerationViolation");
const start = aiRoutes.indexOf("const classifierPromise = classifyUserContent");
const reply = aiRoutes.indexOf("await runAiJson");
const verdict = aiRoutes.indexOf("const classified = await classifierPromise");
expect(start).toBeGreaterThan(-1);
expect(reply).toBeGreaterThan(start);
expect(verdict).toBeGreaterThan(reply);
});

it("a flagged classifier verdict deletes the user message and never stores a reply", () => {
expect(aiRoutes).toContain("await db.delete(aiMessages).where(eq(aiMessages.id, insertedUser.id))");
expect(aiRoutes).toContain("await recordModerationViolation(moderationParams, classified.match, classified.detector)");
});

it("the sequential moderateUserContent wrapper still exists for other channels", () => {
expect(moderation).toContain("export async function moderateUserContent");
expect(moderation).toContain("moderateUserContentLocal(params)");
expect(moderation).toContain("classifyUserContent(params)");
});

it("pre-model work (history + context + policy + attachments) runs in parallel", () => {
expect(aiRoutes).toContain("const [historyRows, context, policy, attachmentBundle] = await Promise.all([");
});

it("runAi parallelizes its setup reads", () => {
expect(aiEngine).toContain("const [normalizedReq, control, nvidiaModel] = await Promise.all([");
expect(aiEngine).toContain("nvidiaModelForFeature(req.feature, isImageTask(req))");
});
});

/* --------------------------- scratch Postgres（未設 NOVI_SCRATCH_DATABASE_URL 時跳過） */

// 執行方式：DATABASE_URL=<redacted>
// 預設不跑（未設 NOVI_SCRATCH_DATABASE_URL 時跳過）。
const SCRATCH_URL = process.env.NOVI_SCRATCH_DATABASE_URL?? "";
const describeScratch = SCRATCH_URL && process.env.DATABASE_URL === SCRATCH_URL? describe: describe.skip;

describeScratch("Novi memory + onboarding (scratch Postgres)", () => {
it("buildContext includes the onboarding profile + memory with allowContext=[]", async () => {
const stamp = Date.now().toString(36);
const [user] = await db
.insert(users)
.values({
novaId: `NV-NOVI-${stamp}`,
email: `novi-${stamp}@example.com`,
passwordHash: "test-hash",
displayName: "測試生",
})
.returning({ userId: users.userId});
try {
await db.insert(userSettings).values({ userId: user.userId,...SETTINGS});
await db.insert(aiMemory).values({
userId: user.userId,
key: "weak_subject",
value: "英文文法",
scope: "profile",
sourceType: "user",
confidence: 90,
consentStatus: "active",
});
await db.insert(aiConversations).values([
{ userId: user.userId, title: "段考文法複習", mode: "teacher", allowContext: []},
{ userId: user.userId, title: "單字背誦計畫", mode: "teacher", allowContext: []},
]);
// 新對話預設不授權任何資料：個人檔案＋長期記憶＋最近主題還是要進來，
// 不然註冊問卷等於白問、Novi 也跨對話記不住。
const context = await buildContext(user.userId, [], null);
expect(context).toContain("稱呼：小明");
expect(context).toContain("高中二年級");
expect(context).toContain("英文程度 B1 進階");
expect(context).toContain("");
expect(context).toContain("weak_subject: 英文文法");
expect(context).toContain("");
expect(context).toContain("段考文法複習");
expect(context).toContain("單字背誦計畫");
} finally {
await db.delete(aiConversations).where(eq(aiConversations.userId, user.userId));
await db.delete(aiMemory).where(eq(aiMemory.userId, user.userId));
await db.delete(userSettings).where(eq(userSettings.userId, user.userId));
await db.delete(users).where(eq(users.userId, user.userId));
}
});

it("syncOnboardingMemory writes ai_memory rows and updates them on re-save", async () => {
const stamp = Date.now().toString(36);
const [user] = await db
.insert(users)
.values({
novaId: `NV-NOVI-${stamp}-sync`,
email: `novi-${stamp}-sync@example.com`,
passwordHash: "test-hash",
displayName: "測試生",
})
.returning({ userId: users.userId});
try {
await syncOnboardingMemory(user.userId, {...SETTINGS});
let rows = await db.select().from(aiMemory).where(eq(aiMemory.userId, user.userId));
expect(rows.map((r) => r.key)).toEqual(expect.arrayContaining(["preferred_name", "grade", "english_level"]));
expect(rows.find((r) => r.key === "preferred_name")?.value).toBe("小明");
// 再存一次不重複，且改年級會跟著改
await syncOnboardingMemory(user.userId, {...SETTINGS, grade: 3, preferredName: "小華"});
rows = await db.select().from(aiMemory).where(eq(aiMemory.userId, user.userId));
expect(rows.filter((r) => r.key === "preferred_name")).toHaveLength(1);
expect(rows.find((r) => r.key === "preferred_name")?.value).toBe("小華");
expect(rows.find((r) => r.key === "grade")?.value).toBe("高中三年級");
// loadNoviMemory 讀得到（buildContext 用的就是它）
const loaded = await loadNoviMemory(user.userId);
expect(loaded.map((r) => r.key)).toEqual(expect.arrayContaining(["preferred_name", "grade"]));
} finally {
await db.delete(aiMemory).where(eq(aiMemory.userId, user.userId));
await db.delete(users).where(eq(users.userId, user.userId));
}
});

it("buildContext with all toggles on finishes fast (parallel loads)", async () => {
const stamp = Date.now().toString(36);
const [user] = await db
.insert(users)
.values({
novaId: `NV-NOVI-${stamp}-speed`,
email: `novi-${stamp}-speed@example.com`,
passwordHash: "test-hash",
displayName: "測試生",
})
.returning({ userId: users.userId});
try {
await db.insert(userSettings).values({ userId: user.userId,...SETTINGS});
const started = Date.now();
const context = await buildContext(user.userId, ["grades", "wrong", "plan", "tasks"], null);
const elapsedMs = Date.now() - started;
expect(context).toContain("稱呼：小明");
// 平行載入：本機 scratch DB 上應遠低於循序 7 組查詢的總和；
// 5 秒是寬鬆上限，只防病態變慢。
expect(elapsedMs).toBeLessThan(5000);
} finally {
await db.delete(userSettings).where(eq(userSettings.userId, user.userId));
await db.delete(users).where(eq(users.userId, user.userId));
}
});

it("syncOnboardingMemory never overwrites memory from another source", async () => {
const stamp = Date.now().toString(36);
const [user] = await db
.insert(users)
.values({
novaId: `NV-NOVI-${stamp}-src`,
email: `novi-${stamp}-src@example.com`,
passwordHash: "test-hash",
displayName: "測試生",
})
.returning({ userId: users.userId});
try {
await db.insert(aiMemory).values({
userId: user.userId,
key: "preferred_name",
value: "AI 學到的稱呼",
scope: "profile",
sourceType: "ai_conversation",
confidence: 50,
consentStatus: "active",
});
await syncOnboardingMemory(user.userId, {...SETTINGS});
const rows = await db.select().from(aiMemory).where(eq(aiMemory.userId, user.userId));
expect(rows.find((r) => r.key === "preferred_name")?.value).toBe("AI 學到的稱呼");
expect(rows.find((r) => r.key === "grade")?.value).toBe("高中二年級");
} finally {
await db.delete(aiMemory).where(eq(aiMemory.userId, user.userId));
await db.delete(users).where(eq(users.userId, user.userId));
}
});
});
