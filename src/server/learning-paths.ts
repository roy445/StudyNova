import { z } from "zod";
import { eq } from "drizzle-orm";
import { index, integer, jsonb, pgTable, text, timestamp, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { questions, users } from "@/db/schema";
import { aiConfigured, runAiJson } from "./ai";
import { fingerprint } from "./core";
import { generateExamQuestion } from "./exam-question-generation";

/**
 * Learning Paths — a goal-based progressive AI curriculum.
 *
 * Mechanism (Sift's, not its prompts): a path carries a running `summary`
 * of everything covered so far. When the next module is generated, that
 * summary is injected into the prompt as "PREVIOUSLY COVERED TOPICS" so the
 * AI never repeats a topic and always progresses. Deep-dive modules hang off
 * a parent module and only see their ancestor chain's summary — the summary
 * is sliced to the module being deepened, not the whole path. Generation
 * retries up to 3 attempts with JSON extraction and schema feedback.
 *
 * The drizzle tables live here (not src/db/schema.ts) so this feature ships
 * without touching the shared schema file; drizzle/0144_learning_paths.sql
 * is the source of truth for the live database.
 */

const lpId = () => uuid("id").primaryKey().defaultRandom();
const lpCreated = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();
const lpUpdated = () => timestamp("updated_at", { withTimezone: true }).notNull().defaultNow();

export const learningPaths = pgTable(
  "learning_paths",
  {
    id: lpId(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    goal: text("goal").notNull(),
    subject: text("subject").notNull().default(""),
    level: text("level").notNull().default(""), // junior | senior | ""
    status: text("status").notNull().default("generating"), // generating | active | completed | archived
    summary: text("summary").notNull().default(""),
    totalModules: integer("total_modules").notNull().default(0),
    createdAt: lpCreated(),
    updatedAt: lpUpdated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [index("learning_paths_user_idx").on(t.userId, t.createdAt)],
);

export const learningPathModules = pgTable(
  "learning_path_modules",
  {
    id: lpId(),
    pathId: uuid("path_id").notNull().references(() => learningPaths.id, { onDelete: "cascade" }),
    // Self-FK (parent_module_id -> learning_path_modules.id, ON DELETE CASCADE)
    // lives in drizzle/0144_learning_paths.sql only: a drizzle self-reference
    // here makes the table type circular and uninferable (TS7022/TS7024).
    parentModuleId: uuid("parent_module_id"),
    orderIndex: integer("order_index").notNull().default(0),
    title: text("title").notNull(),
    objective: text("objective").notNull().default(""),
    summary: text("summary").notNull().default(""),
    lesson: text("lesson").notNull().default(""),
    keyPoints: jsonb("key_points").$type<string[]>().notNull().default([]),
    flashcards: jsonb("flashcards").$type<Array<{ front: string; back: string }>>().notNull().default([]),
    questionIds: jsonb("question_ids").$type<string[]>().notNull().default([]),
    status: text("status").notNull().default("locked"), // locked | current | done
    estimatedMinutes: integer("estimated_minutes").notNull().default(20),
    completedAt: timestamp("completed_at", { withTimezone: true }),
    createdAt: lpCreated(),
    updatedAt: lpUpdated(),
  },
  (t) => [
    index("learning_path_modules_path_idx").on(t.pathId, t.orderIndex, t.createdAt),
    index("learning_path_modules_parent_idx").on(t.parentModuleId, t.createdAt),
  ],
);

export type LearningPath = typeof learningPaths.$inferSelect;
export type LearningPathModule = typeof learningPathModules.$inferSelect;
export type LearningPathFlashcard = { front: string; back: string };

/* ---------------------------------------------------------- plan schema */

export const learningPathPlanSchema = z.looseObject({
  modules: z.array(z.object({
    title: z.string().trim().min(1).max(120),
    objective: z.string().trim().min(1).max(500),
    keyPoints: z.array(z.string().trim().min(1)).max(8).catch([]),
    estimatedMinutes: z.coerce.number().int().min(5).max(120).catch(20),
  })).min(3).max(12),
});

export type LearningPathPlan = z.infer<typeof learningPathPlanSchema>;

export const learningPathModuleContentSchema = z.looseObject({
  lesson: z.string().trim().min(1).max(12000),
  summary: z.string().trim().min(1).max(600),
  keyPoints: z.array(z.string().trim().min(1)).min(1).max(8),
  flashcards: z.array(z.object({
    front: z.string().trim().min(1).max(300),
    back: z.string().trim().min(1).max(600),
  })).min(1).max(10),
  questionTopics: z.array(z.string().trim().min(1).max(200)).min(1).max(5),
});

export type LearningPathModuleContent = z.infer<typeof learningPathModuleContentSchema>;

/* ------------------------------------------------------- sequence helpers */

export type ModuleLike = {
  id: string;
  parentModuleId: string | null;
  orderIndex: number;
  title: string;
  summary: string;
  status: string;
  createdAt: Date;
};

/**
 * Linear reading order: top-level modules by orderIndex, each followed
 * immediately by its deep-dive children (oldest first), recursively.
 */
export function linearModuleSequence<T extends ModuleLike>(modules: T[]): T[] {
  const byParent = new Map<string | null, T[]>();
  for (const item of modules) {
    const list = byParent.get(item.parentModuleId) ?? [];
    list.push(item);
    byParent.set(item.parentModuleId, list);
  }
  const sorted = (list: T[]) => [...list].sort(
    (a, b) => a.orderIndex - b.orderIndex || a.createdAt.getTime() - b.createdAt.getTime(),
  );
  const out: T[] = [];
  const walk = (parentId: string | null) => {
    for (const item of sorted(byParent.get(parentId) ?? [])) {
      out.push(item);
      walk(item.id);
    }
  };
  walk(null);
  return out;
}

/**
 * The "PREVIOUSLY COVERED TOPICS" context for a module.
 *
 * Top-level module: summaries of every module that comes before it in the
 * linear sequence, so the AI builds on what was already taught.
 *
 * Deep-dive module: only its ancestor chain's summaries — the summary is
 * sliced to the module being deepened, so the dive stays on its parent's
 * topic instead of rehashing the whole path.
 */
export function coveredSummaryForModule<T extends ModuleLike>(modules: T[], targetId: string): string {
  const target = modules.find((item) => item.id === targetId);
  if (!target) return "";
  if (target.parentModuleId) {
    const chain: T[] = [];
    const seen = new Set<string>();
    let cursor: T | undefined = target;
    while (cursor?.parentModuleId && !seen.has(cursor.id)) {
      seen.add(cursor.id);
      const parent = modules.find((item) => item.id === cursor!.parentModuleId);
      if (!parent) break;
      chain.unshift(parent);
      cursor = parent;
    }
    return chain.map((item) => item.summary).filter(Boolean).join("\n");
  }
  const ordered = linearModuleSequence(modules);
  const index = ordered.findIndex((item) => item.id === targetId);
  if (index < 0) return "";
  return ordered.slice(0, index).map((item) => item.summary).filter(Boolean).join("\n");
}

/** Append a finished item's summary to the path's running summary. */
export function appendModuleSummary(pathSummary: string, moduleSummary: string): string {
  const base = pathSummary.trim();
  const addition = moduleSummary.trim();
  if (!addition) return base;
  if (!base) return addition;
  return `${base}\n${addition}`;
}

/** First item that is not done, in linear order — the current item. */
export function nextModule<T extends ModuleLike>(modules: T[]): T | null {
  return linearModuleSequence(modules).find((item) => item.status !== "done") ?? null;
}

/* --------------------------------------------------------- retry machinery */

/**
 * Call the AI up to `maxAttempts` times, validating each reply against the
 * zod schema. On a schema failure the exact field errors are fed back to
 * the model on the next attempt (same pattern as generateExamQuestion).
 * The AI call itself is injected so the retry behaviour is unit-testable.
 */
export async function generateWithRetries<T>(
  schema: z.ZodType<T>,
  callAi: (feedback: string) => Promise<unknown>,
  maxAttempts = 3,
): Promise<{ ok: true; value: T } | { ok: false; errors: string }> {
  let lastErrors = "";
  for (let attempt = 0; attempt < maxAttempts; attempt += 1) {
    const raw = await callAi(lastErrors);
    const parsed = schema.safeParse(raw);
    if (parsed.success) return { ok: true, value: parsed.data };
    lastErrors = parsed.error.issues
      .map((issue) => `${issue.path.length ? issue.path.join(".") : "(root)"}: ${issue.message}`)
      .join("；");
  }
  return { ok: false, errors: lastErrors };
}

function aiJsonCaller<T>(feature: string, userId: string, system: string, buildPrompt: (feedback: string) => string, maxOutputTokens: number) {
  return async (feedback: string) => {
    const { data } = await runAiJson<T>({
      feature,
      userId,
      system,
      parts: [{ kind: "text", text: buildPrompt(feedback) }],
      maxOutputTokens,
      temperature: 0.3,
    }, {} as T);
    return data;
  };
}

/* ------------------------------------------------------------ AI planning */

export async function planLearningPath(input: {
  userId: string;
  goal: string;
  subject: string;
  level: string;
  moduleCount: number;
}): Promise<LearningPathPlan> {
  if (!aiConfigured()) throw new Error("AI_NOT_CONFIGURED: AI 服務尚未設定，無法產生學習路徑。");
  const count = Math.min(10, Math.max(3, input.moduleCount));
  const subjectLine = input.subject ? `科目：${input.subject}\n` : "";
  const levelLine = input.level ? `程度：${input.level === "junior" ? "國中" : "高中"}\n` : "";
  const result = await generateWithRetries<LearningPathPlan>(
    learningPathPlanSchema,
    aiJsonCaller<unknown>(
      "learning_path_plan",
      input.userId,
      "你是 StudyNova 學習路徑規劃師。請為台灣國高中學生規劃一條由淺入深、循序漸進的學習路徑：每個單元只教一個小主題，後面的單元建立在前面的單元之上，絕不重複。只輸出 JSON。",
      (feedback) => [
        `學習目標：${input.goal}`,
        subjectLine,
        levelLine,
        `單元數量：${count} 個`,
        "請輸出 JSON：{modules:[{title,objective,keyPoints:string[],estimatedMinutes}]}。",
        "title 是單元名稱（20 字內）；objective 是一句話說明這個單元要學會什麼；keyPoints 是這個單元的 3-5 個關鍵概念；estimatedMinutes 是建議學習分鐘數（10-40）。",
        "單元必須由淺入深排列，前面的單元是後面的基礎。",
        feedback ? `\n上一次回傳的 JSON 未通過結構驗證（${feedback}），請修正後只輸出符合結構的 JSON，不要輸出其他文字。` : "",
      ].join("\n"),
      3000,
    ),
    3,
  );
  if (!result.ok) {
    throw new Error(`AI_LEARNING_PATH_PLAN_INVALID: AI 回傳的學習路徑結構不完整（${result.errors}），請稍後重試。`);
  }
  return result.value;
}

/* ------------------------------------------------------- AI item content */

export async function generateModuleContent(input: {
  userId: string;
  goal: string;
  subject: string;
  level: string;
  moduleTitle: string;
  moduleObjective: string;
  coveredSummary: string;
  isDeepDive: boolean;
}): Promise<LearningPathModuleContent> {
  if (!aiConfigured()) throw new Error("AI_NOT_CONFIGURED: AI 服務尚未設定，無法產生單元內容。");
  const covered = input.coveredSummary.trim();
  const result = await generateWithRetries<LearningPathModuleContent>(
    learningPathModuleContentSchema,
    aiJsonCaller<unknown>(
      "learning_path_module",
      input.userId,
      "你是 StudyNova 學習路徑講師。請用繁體中文寫出適合台灣國高中學生的單元教材：講解清楚、有例子、不捏造課本沒有的事實。只輸出 JSON。",
      (feedback) => [
        `學習目標：${input.goal}`,
        input.subject ? `科目：${input.subject}` : "",
        input.level ? `程度：${input.level === "junior" ? "國中" : "高中"}` : "",
        `本單元：${input.moduleTitle}`,
        `單元目標：${input.moduleObjective}`,
        input.isDeepDive ? "這是針對前一個單元的深入探索（deep dive）：請聚焦在該單元的主題上挖深，不要開新主題。" : "",
        "",
        "PREVIOUSLY COVERED TOPICS（先前已涵蓋的主題，絕對不要重複教這些，必須在它們的基礎上繼續推進）：",
        covered || "（這是第一個單元，尚未涵蓋任何主題）",
        "",
        "請輸出 JSON：{lesson,keyPoints,summary,flashcards,questionTopics}。",
        "lesson 是本單元的完整講解（600-1500 字，可用小標題與例子，必須承接已涵蓋主題、只教新內容）；",
        "keyPoints 是 3-5 個本單元關鍵概念；summary 是一到兩句話，總結本單元教了什麼（會被用來記錄學習進度，供下一個單元參考）；",
        "flashcards 是 3-6 張記憶卡 {front,back}，幫助記憶本單元的關鍵內容；",
        "questionTopics 是 2-3 個本單元的練習題主題（例如具體概念或題型），用來出練習題。",
        feedback ? `\n上一次回傳的 JSON 未通過結構驗證（${feedback}），請修正後只輸出符合結構的 JSON，不要輸出其他文字。` : "",
      ].filter(Boolean).join("\n"),
      4200,
    ),
    3,
  );
  if (!result.ok) {
    throw new Error(`AI_LEARNING_PATH_MODULE_INVALID: AI 回傳的單元內容結構不完整（${result.errors}），請稍後重試。`);
  }
  return result.value;
}

/* ------------------------------------------- questions via existing engine */

/**
 * Generate practice questions for a module by reusing the zod-validated
 * generateExamQuestion engine (src/server/exam-question-generation.ts).
 * The module title/topic become the exam scope (chapters/units); each
 * validated draft is stored as a real `questions` row so it can be answered
 * and reviewed like any other question. One failed question never fails the
 * whole module — it is simply skipped.
 */
export async function generateModuleQuestions(input: {
  userId: string;
  pathId: string;
  moduleId: string;
  subject: string;
  level: string;
  moduleTitle: string;
  topics: string[];
}): Promise<string[]> {
  const subject = input.subject.trim() || "其他";
  const ids: string[] = [];
  for (const topic of input.topics.slice(0, 3)) {
    try {
      const result = await generateExamQuestion({
        requirements: {
          educationLevel: input.level || "senior",
          schoolName: "",
          grade: 1,
          subject,
          examNumber: "學習路徑",
          chapters: [input.moduleTitle],
          units: [topic],
          vocabularyRange: [],
          questionTypes: ["single"],
          difficulty: "normal",
        },
        itemIndex: ids.length,
        candidates: [],
        materialText: "",
        userId: input.userId,
        sourcePolicy: { mode: "ai_generated", note: "學習路徑單元練習" },
      });
      const draft = result.draft;
      const fp = fingerprint("learning-path", input.pathId, input.moduleId, draft.stem);
      const saved = await db.insert(questions).values({
        ownerId: input.userId,
        origin: "ai",
        targetBank: "personal",
        bankCategory: "learning-path",
        sourceLabel: "學習路徑",
        subject,
        topic: input.moduleTitle,
        chapter: input.moduleTitle,
        unit: topic,
        sourceType: "learning_path",
        status: "published",
        level: input.level === "junior" ? "junior" : "senior",
        difficulty: "normal",
        type: draft.type,
        stem: draft.stem,
        options: draft.options,
        answer: draft.answer,
        explanation: draft.explanation,
        metadata: {
          pathId: input.pathId,
          moduleId: input.moduleId,
          topic,
          acceptedAnswers: draft.acceptedAnswers,
          synonyms: draft.synonyms,
          variants: draft.variants,
          learningPoint: draft.learningPoint,
          aiConfidence: draft.aiConfidence,
          sourceSupport: result.sourceSupport,
        },
        fingerprint: fp,
      }).onConflictDoNothing().returning({ id: questions.id });
      const existing = saved[0]
        ?? (await db.select({ id: questions.id }).from(questions).where(eq(questions.fingerprint, fp)).limit(1))[0];
      if (existing) ids.push(existing.id);
    } catch {
      // Skip a single failed question; the module keeps the ones that worked.
    }
  }
  return ids;
}
