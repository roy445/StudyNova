import { z } from "zod";
import { and, asc, desc, eq, inArray, isNull, lte, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  questions,
  quizzes,
  quizQuestionHistory,
  quizAttempts,
  answers,
  studyRecords,
  wrongQuestions,
  studyMaterials,
  dailyWords,
  dailyWordAppearances,
  wordProgress,
  sentences,
  sentenceProgress,
  examModePolicies,
} from "@/db/schema";
import { route, type RouteDef } from "../router";
import { badRequest, conflict, fail, fingerprint, notFound, forbidden, todayStr } from "../core";
import { consumeFeature, grantLearningReward, progressDailyTask, progressActivities, bumpAchievement } from "../economy";
import { runAiJson, aiConfigured } from "../ai";
import { recordStudy } from "../study-record-service";
import { recordReviewOutcome } from "../review-service";
import { ratingForVocabAnswer } from "@/lib/vocab-review";
import { signObjectUrl } from "../storage";
import { cleanQuestionOptions } from "@/lib/question-options";
import { examPrepMetadata } from "../exam-prep-question-filter";

const difficulty = z.enum(["easy", "normal", "hard", "exam", "advanced"]);
const qType = z.enum(["single", "multiple", "fill", "truefalse", "short", "reading", "part_of_speech", "meaning", "mixed"]);

type GeneratedQuestion = {
  type?: string;
  stem?: string;
  question?: string;
  questionText?: string;
  options?: unknown;
  choices?: unknown;
  answer?: string[] | string;
  correctAnswer?: string[] | string | number;
  correct?: string[] | string | number;
  explanation?: string;
  topic?: string;
  metadata?: Record<string, unknown>;
  optionA?: unknown;
  optionB?: unknown;
  optionC?: unknown;
  optionD?: unknown;
};

export function normalizeQuizOption(value: string): string {
  return String(value ?? "").normalize("NFKC").trim().toLocaleLowerCase().replace(/[\p{P}\p{S}]/gu, "").replace(/\s+/g, " ");
}

/** Accept Gemini string arrays, labelled objects, and option objects. */
export function normalizeQuestionOptions(value: unknown): string[] {
  if (Array.isArray(value)) return value.map((item) => {
    if (typeof item === "string" || typeof item === "number") return String(item).trim();
    if (item && typeof item === "object") {
      const record = item as Record<string, unknown>;
      return String(record.text ?? record.value ?? record.content ?? record.option ?? record.label ?? "").trim();
    }
    return "";
  }).filter(Boolean);
  if (value && typeof value === "object") return Object.values(value as Record<string, unknown>).map((item) => String(item ?? "").trim()).filter(Boolean);
  return [];
}

type NormalizedQuestion = { options: string[]; answer: string[]; stem: string };
export function validateQuizOptionPool(items: NormalizedQuestion[]) {
  const usedOptions: string[] = []; const counts = new Map<string, number>(); const duplicateQuestionIndexes: number[] = []; let sameQuestionDuplicate = false;
  for (const [questionIndex, item] of items.entries()) { const local = new Set<string>(); let duplicateInQuestion = false; for (const option of item.options) { const key = normalizeQuizOption(option); if (!key || local.has(key)) { sameQuestionDuplicate = true; duplicateInQuestion = true; } local.add(key); usedOptions.push(key); counts.set(key, (counts.get(key) ?? 0) + 1); } if (duplicateInQuestion) duplicateQuestionIndexes.push(questionIndex); }
  const totalOptions = usedOptions.length; const uniqueOptions = counts.size; const repeatedOccurrences = [...counts.values()].reduce((sum, count) => sum + Math.max(0, count - 1), 0); const repeatedRate = totalOptions ? repeatedOccurrences / totalOptions : 0;
  return { usedOptions, optionUsageCount: Object.fromEntries(counts), totalOptions, uniqueOptions, repeatedOccurrences, repeatedRate, sameQuestionDuplicate, duplicateQuestionIndexes, excessiveCrossQuestionDuplicates: repeatedOccurrences > Math.max(2, Math.floor(totalOptions * 0.2)) };
}

type StrictEnglishQuestion = NormalizedQuestion & { type?: string };

/**
 * English vocabulary/grammar questions use a strict exam format:
 * four different options, exactly one correct answer, and no repeated
 * option set in the same quiz.  This is intentionally server-side because
 * model output must never be trusted merely because it is valid JSON.
 */
export function validateEnglishQuizOptions(items: StrictEnglishQuestion[]) {
  const invalidQuestionIndexes: number[] = [];
  const duplicateOptionSetIndexes: number[] = [];
  const optionSetOwners = new Map<string, number>();
  const optionUsageCount = new Map<string, number>();

  for (const [index, item] of items.entries()) {
    const normalized = item.options.map(normalizeQuizOption).filter(Boolean);
    const localUnique = new Set(normalized);
    const answerKeys = item.answer.map(normalizeQuizOption).filter(Boolean);
    const invalid =
      normalized.length !== 4 ||
      localUnique.size !== 4 ||
      answerKeys.length !== 1 ||
      !answerKeys.every((answer) => localUnique.has(answer));
    if (invalid) invalidQuestionIndexes.push(index);

    const signature = [...localUnique].sort().join("|");
    if (signature && localUnique.size === 4) {
      const previous = optionSetOwners.get(signature);
      if (previous !== undefined) {
        duplicateOptionSetIndexes.push(index, previous);
      } else {
        optionSetOwners.set(signature, index);
      }
    }
    for (const option of normalized) optionUsageCount.set(option, (optionUsageCount.get(option) ?? 0) + 1);
  }

  const repeatedOptionKeys = [...optionUsageCount.entries()].filter(([, count]) => count > 1).map(([option]) => option);
  return {
    valid: invalidQuestionIndexes.length === 0 && duplicateOptionSetIndexes.length === 0 && repeatedOptionKeys.length === 0,
    invalidQuestionIndexes: [...new Set(invalidQuestionIndexes)],
    duplicateOptionSetIndexes: [...new Set(duplicateOptionSetIndexes)].sort((a, b) => a - b),
    repeatedOptionKeys,
    optionUsageCount: Object.fromEntries(optionUsageCount),
  };
}

export function normalizeQuestionStem(value: string): string {
  return String(value ?? "").normalize("NFKC").trim().toLocaleLowerCase().replace(/[\p{P}\p{S}]/gu, "").replace(/\s+/g, " ");
}

export function filterDuplicateQuestions<T extends { stem: string; options: string[] }>(items: T[], reservedStems: Set<string> = new Set()) {
  const stems = new Set(reservedStems);
  const options = new Set<string>();
  const unique: T[] = [];
  for (const item of items) {
    const stem = normalizeQuestionStem(item.stem);
    const normalizedOptions = item.options.map(normalizeQuizOption).filter(Boolean);
    if (!stem || stems.has(stem) || normalizedOptions.some((option) => options.has(option))) continue;
    stems.add(stem);
    for (const option of normalizedOptions) options.add(option);
    unique.push(item);
  }
  return unique;
}

type CleanQuestion = { type: string; stem: string; options: string[]; answer: string[]; explanation: string; topic: string; metadata: Record<string, unknown> };
function quizQuestionFingerprint(question: { subject: string; stem: string; answer: string[] }) {
  return fingerprint("quiz-question", question.subject, question.stem, question.answer.join("|"));
}
function cleanGeneratedQuestions(raw: GeneratedQuestion[], topic: string): CleanQuestion[] {
  return raw.map((q) => {
    const type = qType.safeParse(q.type ?? "single").success && q.type !== "mixed" ? (q.type as string) : "single";
    const stem = String(q.stem ?? q.question ?? q.questionText ?? "").trim();
    const options = normalizeQuestionOptions(q.options ?? q.choices ?? [q.optionA, q.optionB, q.optionC, q.optionD]);
    const rawAnswer = q.answer ?? q.correctAnswer ?? q.correct;
    const answerValues = Array.isArray(rawAnswer) ? rawAnswer : rawAnswer === undefined || rawAnswer === null || rawAnswer === "" ? [] : [rawAnswer];
    const answerArr = answerValues.map((value) => {
      if (typeof value === "number" && Number.isInteger(value) && options[value]) return options[value];
      const text = String(value).trim();
      const letterIndex = /^[A-H]$/i.test(text) ? text.toUpperCase().charCodeAt(0) - 65 : -1;
      if (letterIndex >= 0 && options[letterIndex]) return options[letterIndex];
      return options.find((option) => normalizeQuizOption(option) === normalizeQuizOption(text)) ?? text;
    }).filter(Boolean);
    if (!stem || !answerArr.length) return null;
    if (type === "single" && options.length !== 4) return null;
    if (["multiple", "part_of_speech", "meaning"].includes(type) && options.length < 2) return null;
    if (["single", "multiple", "part_of_speech", "meaning"].includes(type) && !answerArr.every((answer) => options.some((option) => normalizeQuizOption(option) === normalizeQuizOption(answer)))) return null;
    return { type, stem: stem.slice(0, 2000), options: options.slice(0, 8), answer: answerArr.slice(0, 8), explanation: String(q.explanation ?? "").slice(0, 2000), metadata: q.metadata ?? {}, topic: String(q.topic ?? topic).slice(0, 60) };
  }).filter(Boolean) as CleanQuestion[];
}

function isEnglishSubject(subject: string) {
  return /^(english|英文|英文科|英語|英語科)$/i.test(subject.trim());
}

function generatedQuestionList(data: { questions?: GeneratedQuestion[]; items?: GeneratedQuestion[] }) {
  return Array.isArray(data.questions) ? data.questions : Array.isArray(data.items) ? data.items : [];
}

function diversityRepairIndexes(items: CleanQuestion[], optionUsageCount: Record<string, number>): number[] {
  const overused = new Set(Object.entries(optionUsageCount).filter(([, count]) => count >= 2).map(([option]) => option));
  return items.map((item, index) => ({ index, repeated: item.options.filter((option) => overused.has(normalizeQuizOption(option))).length })).filter((item) => item.repeated > 0).sort((a, b) => b.repeated - a.repeated).slice(0, Math.max(1, Math.ceil(items.length * 0.25))).map((item) => item.index);
}

export async function generateQuestions(params: {
  userId: string;
  subject: string;
  topic: string;
  sourceText: string;
  count: number;
  difficulty: string;
  type: string;
  level: string;
}) {
  const strictEnglishOptions = isEnglishSubject(params.subject) && ["single", "multiple", "part_of_speech", "meaning", "mixed"].includes(params.type);
  const existingRows = await db.select({ stem: questions.stem }).from(questions).where(and(eq(questions.ownerId, params.userId), eq(questions.subject, params.subject))).limit(2000);
  const reservedQuestionStems = new Set(existingRows.map((row) => normalizeQuestionStem(row.stem)));
  let cleaned: CleanQuestion[] = [];
  let usedOptionPool: string[] = [];
  let bestScore = Number.POSITIVE_INFINITY;
  for (let attempt = 0; attempt < 3; attempt += 1) {
    const usage = usedOptionPool.reduce<Record<string, number>>((counts, option) => { counts[option] = (counts[option] ?? 0) + 1; return counts; }, {});
    const usedQuestionStems = cleaned.map((item) => item.stem).concat([...reservedQuestionStems]).slice(-120);
    const avoid = `${usedOptionPool.length ? `本次測驗選項使用次數（每個選項只能出現 1 次）：${JSON.stringify(usage)}` : "目前尚無已使用選項。"}\n已經用過的題目（不可改寫後重複）：${JSON.stringify(usedQuestionStems)}`;
    const { data } = await runAiJson<{ questions?: GeneratedQuestion[]; items?: GeneratedQuestion[] }>({ feature: "quiz_generate", userId: params.userId, system: `你是台灣國高中題目設計引擎。請只依教材完整內容出題，不得使用預設題庫、常識補寫或杜撰教材沒有的考點。每題都必須能在教材內容中找到依據；若內容不足，回傳較少題目，不要硬湊。回傳 JSON questions，每題欄位為 type、stem、options、answer、explanation、topic、metadata。當題型是 single（單選題）時，options 必須是恰好 4 個互不重複的字串，answer 必須恰好 1 個且存在於 options；即使教材內容不足，也不可省略 options，若無法設計四個合理選項就不要回傳該題。數學與自然科請保留 LaTeX：行內公式使用 $...$，化學式可用 \\ce{H2O}；若教材包含可直接使用的圖片或圖表 URL，放在 metadata.imageUrl，否則不要捏造 URL。${strictEnglishOptions ? "這是英文單字或文法測驗：每一題必須恰好提供 4 個選項 A、B、C、D，四個選項不可重複；single、part_of_speech、meaning、multiple 必須只有一個正確答案（answer 只放一個選項原文）。每題都要依題幹量身設計選項，禁止複製其他題的整組選項。單字干擾項須與題幹相關、同詞性、語意接近、字形易混淆或是常見誤用；文法干擾項須屬同一文法主題下的不同時態、動詞變化或常見學習者錯誤，且必須有明確唯一正解。" : "single 必須提供 4 個合理且互不重複的 options；part_of_speech/meaning 也優先提供 4 個合理 options。"}選項不等於考試範圍：干擾選項可以使用範圍外但合理的合法詞彙。不可為了去重使用不自然或無關選項。整份測驗不得重複相同選項組合；使用繁體中文（英文科目可用英文）。`, parts: [{ kind: "text", text: `科目：${params.subject}\n主題：${params.topic}\n難度：${params.difficulty}\n題型：${params.type}\n學制：${params.level}\n題數：${params.count}\n${avoid}\n教材內容：\n${params.sourceText}` }], maxOutputTokens: 3000 }, { questions: [] });
    let candidate = filterDuplicateQuestions(cleanGeneratedQuestions(generatedQuestionList(data), params.topic), reservedQuestionStems); let validation = validateQuizOptionPool(candidate);
    if (candidate.length && validation.excessiveCrossQuestionDuplicates && attempt < 2) {
      const repairIndexes = diversityRepairIndexes(candidate, validation.optionUsageCount);
      const repairPrompt = repairIndexes.map((index) => `第 ${index + 1} 題：${candidate[index].stem}\n目前答案：${JSON.stringify(candidate[index].answer)}\n目前選項：${JSON.stringify(candidate[index].options)}`).join("\n");
      const repaired = await runAiJson<{ questions?: GeneratedQuestion[]; items?: GeneratedQuestion[] }>({ feature: "quiz_generate_repair", userId: params.userId, system: `只重新生成指定題目的選項與答案。保留原題幹、正確性與難度；${strictEnglishOptions ? "必須恰好輸出 4 個全新且互不重複的英文選項，answer 只能有一個，干擾項要符合單字同詞性近義／易混淆或文法常見錯誤規則，且不得與其他題形成相同選項組合。" : "避免使用已出現 2 次以上的選項，優先選擇相同詞性、易混淆或相同語境的合理干擾選項。"}範圍外單字只能作干擾選項，不得變成正式考點。回傳 JSON questions。`, parts: [{ kind: "text", text: `已使用選項次數：${JSON.stringify(validation.optionUsageCount)}\n請修復以下題目：\n${repairPrompt}` }], maxOutputTokens: 1800 }, { questions: [] });
      const replacements = filterDuplicateQuestions(cleanGeneratedQuestions(generatedQuestionList(repaired.data), params.topic), reservedQuestionStems);
      for (const [position, index] of repairIndexes.entries()) if (replacements[position]) candidate[index] = replacements[position];
      candidate = filterDuplicateQuestions(candidate, reservedQuestionStems);
      validation = validateQuizOptionPool(candidate);
    }
    const strictValidation = strictEnglishOptions ? validateEnglishQuizOptions(candidate) : { valid: true, invalidQuestionIndexes: [], duplicateOptionSetIndexes: [], repeatedOptionKeys: [] };
    const enoughQuestions = candidate.length >= params.count;
    const score = (enoughQuestions ? 0 : 10000) + validation.repeatedOccurrences + Math.round(validation.repeatedRate * 100) + (strictValidation.valid ? 0 : 5000 + strictValidation.invalidQuestionIndexes.length * 100 + strictValidation.duplicateOptionSetIndexes.length * 100 + strictValidation.repeatedOptionKeys.length * 100);
    if (candidate.length && score < bestScore) { cleaned = candidate; bestScore = score; }
    usedOptionPool = validation.usedOptions;
    if (candidate.length >= params.count && !validation.sameQuestionDuplicate && !validation.excessiveCrossQuestionDuplicates && strictValidation.valid) break;
  }
  // Keep every valid question; a specialised or short source may not support
  // the requested count, but that must not discard the valid questions.
  if (!cleaned.length) throw fail("AI_NO_VALID_QUESTIONS");

  const ids: string[] = [];
  for (const q of cleaned) {
    const fp = fingerprint(params.userId, params.subject, q.type, normalizeQuestionStem(q.stem));
    const inserted = await db
      .insert(questions)
      .values({
        ownerId: params.userId,
        origin: "ai",
        subject: params.subject,
        topic: q.topic,
        level: params.level,
        difficulty: params.difficulty,
        type: q.type,
        stem: q.stem,
        options: q.options,
        answer: q.answer,
        explanation: q.explanation,
        metadata: q.metadata,
        fingerprint: fp,
      })
      .onConflictDoNothing()
      .returning({ id: questions.id });
    if (inserted[0]) ids.push(inserted[0].id);
    // Never reuse a conflicting question ID: doing so was the source of
    // identical questions appearing in every newly generated quiz.
  }
  return ids;
}

export function canonicalQuizAnswer(value: string, options: string[]): string {
  const norm = normalizeQuizOption(value);
  const optionIndex = options.findIndex((option) => {
    const optionNorm = normalizeQuizOption(option);
    const withoutLabel = optionNorm.replace(/^[a-z][\s.、:：)）-]+/i, "");
    return optionNorm === norm || withoutLabel === norm;
  });
  if (optionIndex >= 0) return `option:${optionIndex}`;
  const label = norm.match(/^(?:option|answer|選項)?([a-z])$/i)?.[1];
  if (label) {
    const index = label.toUpperCase().charCodeAt(0) - 65;
    if (index >= 0 && index < options.length) return `option:${index}`;
  }
  const ordinal = norm.match(/^(?:option|answer|選項)?(\d+)$/i)?.[1];
  if (ordinal) {
    const index = Number(ordinal) - 1;
    if (index >= 0 && index < options.length) return `option:${index}`;
  }
  return `text:${norm}`;
}

export function isCorrect(type: string, expected: string[], got: string[], options: string[] = []) {
  const norm = (s: string) => canonicalQuizAnswer(s, options);
  if (type === "multiple") {
    const a = [...new Set(expected.map(norm))].sort();
    const b = [...new Set(got.map(norm))].sort();
    return a.length === b.length && a.every((v, i) => v === b[i]);
  }
  if (type === "fill" || type === "short") {
    if (!got[0]) return false;
    const gotValue = normalizeQuizOption(got[0]);
    return expected.some((e) => {
      const expectedValue = normalizeQuizOption(e);
      return expectedValue === gotValue || gotValue.includes(expectedValue);
    });
  }
  return Boolean(got[0]) && expected.some((e) => norm(e) === norm(got[0]));
}

async function addWrongQuestion(userId: string, questionId: string, subject: string, reason: string) {
  await db
    .insert(wrongQuestions)
    .values({ userId, questionId, subject, reason })
    .onConflictDoUpdate({
      target: [wrongQuestions.userId, wrongQuestions.questionId],
      set: {
        wrongCount: sql`${wrongQuestions.wrongCount} + 1`,
        lastWrongAt: new Date(),
        resolvedAt: null,
        mastery: sql`greatest(0, ${wrongQuestions.mastery} - 20)`,
        nextReviewAt: new Date(Date.now() + 86_400_000),
      },
    });
}

export const routes: RouteDef[] = [
  /* -------------------------------------------------------- quizzes */
  route({
    method: "GET",
    path: "/quizzes",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db.select().from(quizzes).where(eq(quizzes.userId, user.userId)).orderBy(desc(quizzes.createdAt)).limit(60);
      const attempts = await db.select().from(quizAttempts).where(eq(quizAttempts.userId, user.userId)).orderBy(desc(quizAttempts.startedAt)).limit(60);
      return { quizzes: rows.map((q) => ({ ...q, questionCount: q.questionIds.length })), attempts };
    },
  }),

  route({
    method: "POST",
    path: "/quizzes/generate",
    auth: "user",
    rate: { limit: 30, windowSec: 3600 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          title: z.string().max(80).optional(),
          subject: z.string().min(1).max(20),
          topic: z.string().max(80).optional(),
          materialId: z.string().uuid().nullable().optional(),
          sourceText: z.string().max(20000).optional(),
          exampleText: z.string().max(12000).optional(),
          count: z.number().int().min(1).max(50).default(5),
          difficulty,
          type: qType.default("single"),
          timeLimitSec: z.number().int().min(60).max(7200).default(600),
          examMode: z.string().max(40).default("general"),
          educationLevel: z.enum(["junior", "senior"]).default("junior"),
        }),
      );
      if (!aiConfigured()) throw fail("AI_NOT_CONFIGURED");
      let sourceText = body.sourceText ?? "";
      if (body.materialId) {
        const m = (await db.select().from(studyMaterials).where(eq(studyMaterials.id, body.materialId)).limit(1))[0];
        if (!m) throw notFound("找不到教材");
        if (m.userId !== user.userId) throw fail("PERM_NOT_OWNER");
        if (m.status !== "ready") throw fail("REQ_VALIDATION", { message: "教材尚未完成處理，請等待教材狀態變成 ready 後再出題。" });
        sourceText = `【指定教材：${m.title}】\n【教材完整內容開始】\n${m.content?.trim() || m.summary?.trim() || m.title}\n【教材完整內容結束】`;
      }
      if (body.exampleText?.trim()) sourceText += `${sourceText.trim() ? "\n\n" : ""}【範例題目與風格參考】\n${body.exampleText.trim()}`;
      if (!sourceText.trim() && body.topic?.trim()) sourceText = `【使用者指定考試範圍】\n${body.topic.trim()}`;
      if (!sourceText.trim()) throw fail("REQ_CONTENT_TOO_SHORT", { message: "請選擇教材、輸入考試範圍、貼上內容或提供範例題。" });
      await consumeFeature(user.userId, "ai_practice");
      const policy = (await db.select().from(examModePolicies).where(and(eq(examModePolicies.mode, body.examMode), eq(examModePolicies.enabled, true))).limit(1))[0];
      if (!policy) throw fail("REQ_VALIDATION", { message: "找不到可用的考試模式" });
      sourceText = `【正式考試模式：${policy.label}】\n${policy.description}\n模式規則：${JSON.stringify(policy.rules)}\n請依此規則設計題型、閱讀理解與能力取向，不可只更改標籤。\n${sourceText}`;

      const appearedDate = todayStr();
      const oldHistory = await db.select({ questionFingerprint: quizQuestionHistory.questionFingerprint }).from(quizQuestionHistory).where(and(eq(quizQuestionHistory.userId, user.userId), eq(quizQuestionHistory.appearedDate, appearedDate)));
      const usedFingerprints = new Set(oldHistory.map((row) => row.questionFingerprint));
      const ids: string[] = [];
      for (let round = 0; round < 4 && ids.length < body.count; round += 1) {
        const remaining = body.count - ids.length;
        const avoid = usedFingerprints.size ? `\n不可使用以下今日已出現題目指紋（必須重新設計不同題幹與答案）：${JSON.stringify([...usedFingerprints].slice(-300))}` : "";
        let generated: string[] = [];
        try {
          generated = await generateQuestions({ userId: user.userId, subject: body.subject, topic: body.topic ?? "", sourceText: `${sourceText}${avoid}`, count: remaining, difficulty: body.difficulty, type: body.type, level: body.educationLevel });
        } catch {
          // Continue to the next round/provider result; one empty model response
          // must not discard questions already generated in earlier rounds.
          continue;
        }
        const generatedRows = generated.length ? await db.select({ id: questions.id, subject: questions.subject, stem: questions.stem, answer: questions.answer }).from(questions).where(inArray(questions.id, generated)) : [];
        for (const row of generatedRows) {
          const key = quizQuestionFingerprint(row);
          if (!usedFingerprints.has(key) && !ids.includes(row.id)) { usedFingerprints.add(key); ids.push(row.id); }
        }
      }
      if (!ids.length) throw fail("AI_NO_VALID_QUESTIONS", { message: "AI 暫時沒有產生可用題目，請稍後再試。" });
      const rows = await db
        .insert(quizzes)
        .values({
          userId: user.userId,
          title: body.title || `${policy.label}・${body.subject} AI 測驗 ${todayStr()}`,
          subject: body.subject,
          difficulty: body.difficulty,
          source: "ai",
          materialId: body.materialId ?? null,
          timeLimitSec: body.timeLimitSec,
          questionIds: ids,
          expiresAt: new Date(Date.now() + 3 * 86_400_000),
        })
        .returning();
      const selectedRows = await db.select({ subject: questions.subject, stem: questions.stem, answer: questions.answer }).from(questions).where(inArray(questions.id, ids));
      await db.insert(quizQuestionHistory).values(selectedRows.map((question) => ({ userId: user.userId, quizId: rows[0].id, questionFingerprint: quizQuestionFingerprint(question), appearedDate }))).onConflictDoNothing();
      return { quiz: rows[0], generated: ids.length };
    },
  }),

  route({
    method: "POST",
    path: "/quizzes/from-wrong",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ subject: z.string().max(20).optional(), count: z.number().int().min(1).max(50).default(10) }));
      const conds = [eq(wrongQuestions.userId, user.userId), isNull(wrongQuestions.resolvedAt)];
      if (body.subject) conds.push(eq(wrongQuestions.subject, body.subject));
      const rows = await db.select().from(wrongQuestions).where(and(...conds)).orderBy(asc(wrongQuestions.nextReviewAt)).limit(body.count);
      if (!rows.length) throw fail("REQ_NOTHING_TO_REVIEW");
      const quiz = await db
        .insert(quizzes)
        .values({
          userId: user.userId,
          title: `錯題複習 ${todayStr()}`,
          subject: body.subject ?? "綜合",
          difficulty: "normal",
          source: "wrong",
          timeLimitSec: rows.length * 90,
          questionIds: rows.map((r) => r.questionId),
          expiresAt: new Date(Date.now() + 3 * 86_400_000),
        })
        .returning();
      return { quiz: quiz[0] };
    },
  }),

  route({
    method: "GET",
    path: "/quizzes/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const quiz = (await db.select().from(quizzes).where(eq(quizzes.id, ctx.params.id)).limit(1))[0];
      if (!quiz) throw notFound("找不到測驗");
      if (quiz.expiresAt && quiz.expiresAt <= new Date()) throw fail("REQ_VALIDATION", { message: "這份 AI 測驗已超過 3 天保存期限，請重新產生。" });
      if (quiz.userId !== user.userId && quiz.visibility === "private") throw forbidden();
      const qs = quiz.questionIds.length ? await db.select().from(questions).where(inArray(questions.id, quiz.questionIds)) : [];
      const ordered = quiz.questionIds.map((qid) => qs.find((q) => q.id === qid)).filter(Boolean);
      const attempt = (
        await db
          .select()
          .from(quizAttempts)
          .where(and(eq(quizAttempts.quizId, quiz.id), eq(quizAttempts.userId, user.userId)))
          .orderBy(desc(quizAttempts.startedAt))
          .limit(1)
      )[0];
      const saved = attempt ? await db.select().from(answers).where(eq(answers.attemptId, attempt.id)) : [];
      const reviewAvailable = attempt?.status === "submitted";
      return {
        quiz,
        questions: ordered.map((q) => ({
          id: q!.id,
          type: q!.type,
          stem: q!.stem,
          options: cleanQuestionOptions(normalizeQuestionOptions(q!.options)),
          subject: q!.subject,
          difficulty: q!.difficulty,
          metadata: (() => {
            const metadata = examPrepMetadata(q!);
            const ids = metadata.cropStatus === "ready" && Array.isArray(metadata.assetObjectIds) ? metadata.assetObjectIds.filter((id): id is string => typeof id === "string") : [];
            return { ...metadata, imageUrls: ids.slice(0, 6).map((id) => signObjectUrl(id, user.userId)) };
          })(),
        })),
        attempt: attempt ?? null,
        reviewAvailable,
        saved: saved.map((s) => ({ questionId: s.questionId, response: s.response, isCorrect: reviewAvailable ? s.isCorrect : undefined, checkedAt: s.checkedAt })),
        checkedReviews: saved.filter((s) => s.checkedAt).map((s) => {
          const q = ordered.find((item) => item!.id === s.questionId)!;
          return { questionId: q.id, stem: q.stem, options: normalizeQuestionOptions(q.options), answer: q.answer, explanation: q.explanation, response: s.response, isCorrect: s.isCorrect };
        }),
        review: reviewAvailable ? ordered.map((q) => {
          const savedAnswer = saved.find((s) => s.questionId === q!.id);
          return { questionId: q!.id, stem: q!.stem, options: normalizeQuestionOptions(q!.options), answer: q!.answer, explanation: q!.explanation, response: savedAnswer?.response ?? [], isCorrect: savedAnswer?.isCorrect ?? false };
        }) : null,
      };
    },
  }),

  route({
    method: "POST",
    path: "/quizzes/:id/start",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const quiz = (await db.select().from(quizzes).where(eq(quizzes.id, ctx.params.id)).limit(1))[0];
      if (!quiz) throw notFound("找不到測驗");
      if (quiz.expiresAt && quiz.expiresAt <= new Date()) throw fail("REQ_VALIDATION", { message: "這份 AI 測驗已超過 3 天保存期限，請重新產生。" });
      if (quiz.userId !== user.userId && quiz.visibility === "private") throw forbidden();
      const existing = (
        await db
          .select()
          .from(quizAttempts)
          .where(and(eq(quizAttempts.quizId, quiz.id), eq(quizAttempts.userId, user.userId), eq(quizAttempts.status, "in_progress")))
          .limit(1)
      )[0];
      if (existing) return { attempt: existing, resumed: true };
      const paused = (
        await db
          .select()
          .from(quizAttempts)
          .where(and(eq(quizAttempts.quizId, quiz.id), eq(quizAttempts.userId, user.userId), eq(quizAttempts.status, "paused")))
          .orderBy(desc(quizAttempts.startedAt))
          .limit(1)
      )[0];
      if (paused) {
        const resumed = (await db.update(quizAttempts).set({ status: "in_progress" }).where(and(eq(quizAttempts.id, paused.id), eq(quizAttempts.status, "paused"))).returning())[0];
        return { attempt: resumed ?? paused, resumed: true };
      }
      const submitted = (
        await db
          .select()
          .from(quizAttempts)
          .where(and(eq(quizAttempts.quizId, quiz.id), eq(quizAttempts.userId, user.userId), eq(quizAttempts.status, "submitted")))
          .orderBy(desc(quizAttempts.submittedAt))
          .limit(1)
      )[0];
      if (submitted) return { attempt: submitted, resumed: true };
      const rows = await db
        .insert(quizAttempts)
        .values({ quizId: quiz.id, userId: user.userId, total: quiz.questionIds.length })
        .returning();
      return { attempt: rows[0], resumed: false };
    },
  }),

  route({
    method: "POST",
    path: "/attempts/:id/pause",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ durationSec: z.number().int().min(0).max(36000) }));
      const attempt = (await db.select().from(quizAttempts).where(eq(quizAttempts.id, ctx.params.id)).limit(1))[0];
      if (!attempt) throw notFound("找不到作答紀錄");
      if (attempt.userId !== user.userId) throw forbidden();
      if (attempt.status !== "in_progress") throw fail("WEEK_ALREADY_SUBMITTED", { message: "這份測驗目前不能暫停" });
      const updated = (await db.update(quizAttempts).set({ status: "paused", durationSec: Math.max(attempt.durationSec, body.durationSec) }).where(and(eq(quizAttempts.id, attempt.id), eq(quizAttempts.status, "in_progress"))).returning())[0];
      if (!updated) throw conflict("測驗狀態已變更，請重新整理後再試");
      return { attempt: updated, paused: true };
    },
  }),

  route({
    method: "POST",
    path: "/attempts/:id/save",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ questionId: z.string().uuid(), response: z.array(z.string().max(500)).max(8) }));
      const attempt = (await db.select().from(quizAttempts).where(eq(quizAttempts.id, ctx.params.id)).limit(1))[0];
      if (!attempt) throw notFound("找不到作答紀錄");
      if (attempt.userId !== user.userId) throw forbidden();
      if (attempt.status !== "in_progress") throw fail("WEEK_ALREADY_SUBMITTED", { message: "這份測驗已經結束" });
      await db
        .insert(answers)
        .values({ attemptId: attempt.id, questionId: body.questionId, response: body.response })
        .onConflictDoUpdate({ target: [answers.attemptId, answers.questionId], set: { response: body.response, updatedAt: new Date() } });
      return { saved: true };
    },
  }),

  route({
    method: "POST",
    path: "/attempts/:id/reset",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const attempt = (await db.select().from(quizAttempts).where(eq(quizAttempts.id, ctx.params.id)).limit(1))[0];
      if (!attempt) throw notFound("找不到作答紀錄");
      if (attempt.userId !== user.userId) throw forbidden();
      if (attempt.status !== "in_progress") throw fail("WEEK_ALREADY_SUBMITTED", { message: "已交卷的測驗不能重新開始" });
      await db.delete(answers).where(eq(answers.attemptId, attempt.id));
      return { reset: true };
    },
  }),

  route({
    method: "POST",
    path: "/attempts/:id/submit",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({
        durationSec: z.number().int().min(0).max(36000).default(0),
        responses: z.record(z.string().uuid(), z.array(z.string().max(500)).max(8)).default({}),
      }));
      const attempt = (await db.select().from(quizAttempts).where(eq(quizAttempts.id, ctx.params.id)).limit(1))[0];
      if (!attempt) throw notFound("找不到作答紀錄");
      if (attempt.userId !== user.userId) throw forbidden();
      if (attempt.status === "submitted") throw fail("WEEK_ALREADY_SUBMITTED", { message: "這份測驗已經交卷" });

      const quiz = (await db.select().from(quizzes).where(eq(quizzes.id, attempt.quizId)).limit(1))[0];
      const qs = quiz.questionIds.length ? await db.select().from(questions).where(inArray(questions.id, quiz.questionIds)) : [];
      const saved = await db.select().from(answers).where(eq(answers.attemptId, attempt.id));

      let correct = 0;
      const review: Array<Record<string, unknown>> = [];
      const answerRows: Array<{ attemptId: string; questionId: string; response: string[]; isCorrect: boolean; checkedAt: Date }> = [];
      const wrongRows: Array<{ questionId: string; subject: string }> = [];
      for (const q of qs) {
        const got = body.responses[q.id] ?? saved.find((s) => s.questionId === q.id)?.response ?? [];
        const ok = isCorrect(q.type, q.answer, got, normalizeQuestionOptions(q.options));
        if (ok) correct += 1;
        else wrongRows.push({ questionId: q.id, subject: q.subject });
        answerRows.push({ attemptId: attempt.id, questionId: q.id, response: got, isCorrect: ok, checkedAt: new Date() });
        review.push({ questionId: q.id, stem: q.stem, options: q.options, type: q.type, answer: q.answer, explanation: q.explanation, response: got, isCorrect: ok });
      }
      if (answerRows.length) {
        await db.insert(answers).values(answerRows).onConflictDoUpdate({
          target: [answers.attemptId, answers.questionId],
          set: {
            response: sql`excluded.response`,
            isCorrect: sql`excluded.is_correct`,
            checkedAt: sql`excluded.checked_at`,
            updatedAt: new Date(),
          },
        });
      }
      await Promise.all(wrongRows.map((row) => addWrongQuestion(user.userId, row.questionId, row.subject, "測驗答錯")));
      const total = qs.length || 1;
      const score = Math.round((correct / total) * 1000) / 10;

      const updated = await db
        .update(quizAttempts)
        .set({ status: "submitted", score, total: qs.length, correctCount: correct, durationSec: body.durationSec, submittedAt: new Date() })
        .where(and(eq(quizAttempts.id, attempt.id), eq(quizAttempts.status, "in_progress")))
        .returning();
      if (!updated[0]) throw fail("WEEK_ALREADY_SUBMITTED", { message: "這份測驗已經交卷" });

      let reward = null;
      const claimed = await db
        .update(quizAttempts)
        .set({ rewardGranted: true })
        .where(and(eq(quizAttempts.id, attempt.id), eq(quizAttempts.rewardGranted, false)))
        .returning({ id: quizAttempts.id });
      if (claimed[0]) {
        reward = await grantLearningReward({
          userId: user.userId,
          nova: 10 + Math.round(score / 10),
          xp: 20 + correct * 5,
          reason: `完成測驗：${quiz.title}`,
          idempotencyKey: `quiz:${attempt.id}`,
        });
        await progressDailyTask(user.userId, "quiz", 1);
        await progressActivities(user.userId, "quiz", 1);
        await recordStudy({ userId: user.userId, kind: "quiz", subject: quiz.subject, minutes: Math.max(1, Math.round(body.durationSec / 60)), detail: { score } });
        const totalAttempts = await db.select({ c: sql<number>`count(*)::int` }).from(quizAttempts).where(and(eq(quizAttempts.userId, user.userId), eq(quizAttempts.status, "submitted")));
        await bumpAchievement(user.userId, "quiz_count", totalAttempts[0]?.c ?? 1);
        const answered = await db.select({ c: sql<number>`count(*)::int` }).from(answers).innerJoin(quizAttempts, eq(answers.attemptId, quizAttempts.id)).where(eq(quizAttempts.userId, user.userId));
        await bumpAchievement(user.userId, "questions_answered", answered[0]?.c ?? 0);
      }
      return { attempt: updated[0], score, correct, total: qs.length, review, reward };
    },
  }),

  route({
    method: "GET",
    path: "/attempts/:id/summary",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const attempt = (await db.select().from(quizAttempts).where(eq(quizAttempts.id, ctx.params.id)).limit(1))[0];
      if (!attempt) throw notFound("找不到作答紀錄");
      if (attempt.userId !== user.userId) throw forbidden();
      const quiz = (await db.select().from(quizzes).where(eq(quizzes.id, attempt.quizId)).limit(1))[0];
      if (!quiz) throw notFound("找不到測驗");
      const qs = quiz.questionIds.length ? await db.select().from(questions).where(inArray(questions.id, quiz.questionIds)) : [];
      const saved = await db.select().from(answers).where(eq(answers.attemptId, attempt.id));
      let correct = 0;
      const review: Array<Record<string, unknown>> = [];
      for (const q of qs) {
        const answer = saved.find((item) => item.questionId === q.id);
        const response = answer?.response ?? [];
        const isCorrectAnswer = answer?.isCorrect ?? isCorrect(q.type, q.answer, response, normalizeQuestionOptions(q.options));
        if (isCorrectAnswer) correct += 1;
        review.push({ questionId: q.id, stem: q.stem, options: q.options, type: q.type, answer: q.answer, explanation: q.explanation, response, isCorrect: isCorrectAnswer });
      }
      const total = qs.length;
      const score = total ? Math.round((correct / total) * 1000) / 10 : 0;
      return { score, correct, total, review, summaryOnly: true };
    },
  }),

  route({
    method: "POST",
    path: "/attempts/:id/check",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ questionId: z.string().uuid(), response: z.array(z.string().max(500)).max(8) }));
      const attempt = (await db.select().from(quizAttempts).where(eq(quizAttempts.id, ctx.params.id)).limit(1))[0];
      if (!attempt) throw notFound("找不到作答紀錄");
      if (attempt.userId !== user.userId) throw forbidden();
      if (attempt.status !== "in_progress") throw fail("WEEK_ALREADY_SUBMITTED", { message: "這份測驗已經結束" });
      const quiz = (await db.select().from(quizzes).where(eq(quizzes.id, attempt.quizId)).limit(1))[0];
      const question = (await db.select().from(questions).where(eq(questions.id, body.questionId)).limit(1))[0];
      if (!quiz || !question || !quiz.questionIds.includes(question.id)) throw notFound("找不到這一題");
      const isCorrectAnswer = isCorrect(question.type, question.answer, body.response, normalizeQuestionOptions(question.options));
      await db.insert(answers).values({ attemptId: attempt.id, questionId: question.id, response: body.response, isCorrect: isCorrectAnswer, checkedAt: new Date() }).onConflictDoUpdate({ target: [answers.attemptId, answers.questionId], set: { response: body.response, isCorrect: isCorrectAnswer, checkedAt: new Date(), updatedAt: new Date() } });
      return { isCorrect: isCorrectAnswer, answer: question.answer, explanation: question.explanation };
    },
  }),

  route({
    method: "GET",
    path: "/attempts/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const attempt = (await db.select().from(quizAttempts).where(eq(quizAttempts.id, ctx.params.id)).limit(1))[0];
      if (!attempt) throw notFound("找不到作答紀錄");
      if (attempt.userId !== user.userId) throw forbidden();
      const quiz = (await db.select().from(quizzes).where(eq(quizzes.id, attempt.quizId)).limit(1))[0];
      const saved = await db.select().from(answers).where(eq(answers.attemptId, attempt.id));
      const qs = quiz.questionIds.length ? await db.select().from(questions).where(inArray(questions.id, quiz.questionIds)) : [];
      return {
        attempt,
        quiz,
        // 正解與解析只在提交後開放；進行中的 attempt 仍可查看題幹與自己的作答。
        reviewAvailable: attempt.status === "submitted",
        review: qs.map((q) => {
          const a = saved.find((s) => s.questionId === q.id);
          const submitted = attempt.status === "submitted";
          return { questionId: q.id, stem: q.stem, options: q.options, type: q.type, ...(submitted ? { answer: q.answer, explanation: q.explanation, isCorrect: a?.isCorrect ?? false } : {}), response: a?.response ?? [] };
        }),
      };
    },
  }),

  /* ---------------------------------------------------- wrong book */
  route({
    method: "GET",
    path: "/wrong",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db
        .select({
          id: wrongQuestions.id,
          questionId: wrongQuestions.questionId,
          subject: wrongQuestions.subject,
          wrongCount: wrongQuestions.wrongCount,
          reviewCount: wrongQuestions.reviewCount,
          mastery: wrongQuestions.mastery,
          reason: wrongQuestions.reason,
          aiTip: wrongQuestions.aiTip,
          nextReviewAt: wrongQuestions.nextReviewAt,
          resolvedAt: wrongQuestions.resolvedAt,
          stem: questions.stem,
          options: questions.options,
          answer: questions.answer,
          explanation: questions.explanation,
          type: questions.type,
        })
        .from(wrongQuestions)
        .innerJoin(questions, eq(questions.id, wrongQuestions.questionId))
        .where(eq(wrongQuestions.userId, user.userId))
        .orderBy(asc(wrongQuestions.nextReviewAt))
        .limit(200);
      const due = rows.filter((r) => !r.resolvedAt && new Date(r.nextReviewAt) <= new Date()).length;
      return { items: rows, due };
    },
  }),

  route({
    method: "POST",
    path: "/wrong/:id/review",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ correct: z.boolean() }));
      const row = (await db.select().from(wrongQuestions).where(eq(wrongQuestions.id, ctx.params.id)).limit(1))[0];
      if (!row) throw notFound("找不到錯題");
      if (row.userId !== user.userId) throw forbidden();
      const mastery = Math.max(0, Math.min(100, row.mastery + (body.correct ? 25 : -15)));
      const intervalDays = body.correct ? Math.min(21, Math.max(1, Math.round(mastery / 20))) : 1;
      const updated = await db
        .update(wrongQuestions)
        .set({
          reviewCount: sql`${wrongQuestions.reviewCount} + 1`,
          mastery,
          nextReviewAt: new Date(Date.now() + intervalDays * 86_400_000),
          resolvedAt: mastery >= 100 ? new Date() : null,
        })
        .where(eq(wrongQuestions.id, row.id))
        .returning();
      await progressDailyTask(user.userId, "wrong_review", 1);
      await recordReviewOutcome({
        userId: user.userId,
        contentType: "wrong_question",
        contentId: row.id,
        rating: body.correct ? "good" : "again",
        source: "wrong_review",
        metadata: { questionId: row.questionId, mastery },
      });
      if (mastery >= 100) {
        await grantLearningReward({ userId: user.userId, nova: 8, xp: 15, reason: "錯題完全掌握", idempotencyKey: `wrongmastered:${row.id}` });
        const resolved = await db.select({ c: sql<number>`count(*)::int` }).from(wrongQuestions).where(and(eq(wrongQuestions.userId, user.userId), sql`${wrongQuestions.resolvedAt} is not null`));
        await bumpAchievement(user.userId, "wrong_resolved", resolved[0]?.c ?? 1);
      }
      return { item: updated[0] };
    },
  }),

  route({
    method: "POST",
    path: "/wrong/:id/ai-tip",
    auth: "user",
    rate: { limit: 40, windowSec: 3600 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const row = (await db.select().from(wrongQuestions).where(eq(wrongQuestions.id, ctx.params.id)).limit(1))[0];
      if (!row) throw notFound("找不到錯題");
      if (row.userId !== user.userId) throw forbidden();
      await consumeFeature(user.userId, "wrong_review_ai");
      const q = (await db.select().from(questions).where(eq(questions.id, row.questionId)).limit(1))[0];
      const { data } = await runAiJson<{ simple?: string; memory?: string; similar?: string; nextStep?: string }>(
        {
          feature: "wrong_tip",
          userId: user.userId,
          system: '你是耐心的家教。回傳 JSON：{"simple":"更簡單的解法","memory":"記憶方法","similar":"一題類似題","nextStep":"下次複習建議"}。繁體中文。',
          parts: [{ kind: "text", text: `題目：${q.stem}\n選項：${q.options.join(" / ")}\n正解：${q.answer.join(",")}\n原解析：${q.explanation}` }],
          maxOutputTokens: 900,
        },
        {},
      );
      const tip = [data.simple, data.memory, data.similar, data.nextStep].filter(Boolean).join("\n\n");
      await db.update(wrongQuestions).set({ aiTip: tip }).where(eq(wrongQuestions.id, row.id));
      return { tip, detail: data };
    },
  }),

  /* --------------------------------------------------------- words */
  route({
    method: "POST",
    path: "/words/answer",
    auth: "user",
    rate: { limit: 120, windowSec: 3600, key: "words-answer" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ wordId: z.string().uuid(), correct: z.boolean(), mode: z.string().max(20).default("card"), selfRating: z.enum(["again", "hard", "good", "easy"]).optional(), addToWrongBook: z.boolean().default(false) }));
      const word = (await db.select().from(dailyWords).where(eq(dailyWords.id, body.wordId)).limit(1))[0];
      if (!word) throw notFound("找不到單字");
      const appeared = await db.select({ wordId: dailyWordAppearances.wordId }).from(dailyWordAppearances).where(and(eq(dailyWordAppearances.userId, user.userId), eq(dailyWordAppearances.wordId, word.id))).limit(1);
      if (!appeared[0]) throw forbidden("這個單字尚未解鎖，請先完成每日單字安排");
      const now = new Date();
      await db.insert(wordProgress).values({ userId: user.userId, wordId: word.id, firstSeenAt: now }).onConflictDoNothing();
      // FSRS is the single scheduler: record the outcome first and mirror its
      // due date into wordProgress.nextReviewAt, instead of a fixed +2d / +0.5d
      // interval. Daily words and exam vocabulary now share one schedule.
      const fsrsItem = await recordReviewOutcome({
        userId: user.userId,
        contentType: "vocabulary",
        contentId: word.id,
        rating: ratingForVocabAnswer(body.correct, body.selfRating),
        source: `word_answer:${body.mode}`,
        metadata: { word: word.word, mode: body.mode },
      });
      const rows = await db
        .update(wordProgress)
        .set({
          familiarity: sql`greatest(0, least(100, ${wordProgress.familiarity} + ${body.correct ? 20 : -10}))`,
          correctCount: sql`${wordProgress.correctCount} + ${body.correct ? 1 : 0}`,
          wrongCount: sql`${wordProgress.wrongCount} + ${body.correct ? 0 : 1}`,
          reviewCount: sql`${wordProgress.reviewCount} + 1`,
          lastCorrect: body.correct,
          selfRating: body.selfRating ?? (body.correct ? "good" : "again"),
          nextReviewAt: fsrsItem?.dueAt ? new Date(fsrsItem.dueAt) : new Date(Date.now() + (body.correct ? 2 : 0.5) * 86_400_000),
          updatedAt: new Date(),
        })
        .where(and(eq(wordProgress.userId, user.userId), eq(wordProgress.wordId, word.id)))
        .returning();
      await progressDailyTask(user.userId, "words", 1);
      await progressActivities(user.userId, "words", 1);
      if (!body.correct && body.addToWrongBook) {
        const qRows = await db.insert(questions).values({
          ownerId: user.userId,
          origin: "word_challenge",
          subject: "英文單字",
          topic: "單字挑戰錯題",
          level: word.level,
          difficulty: "normal",
          type: "short",
          stem: `請寫出「${word.meaning}」的英文。`,
          options: [],
          answer: [word.word],
          explanation: `${word.word}：${word.meaning}`,
          fingerprint: fingerprint("英文單字", word.word, word.meaning),
        }).onConflictDoNothing().returning({ id: questions.id });
        const q = qRows[0] ?? (await db.select({ id: questions.id }).from(questions).where(eq(questions.fingerprint, fingerprint("英文單字", word.word, word.meaning))).limit(1))[0];
        if (q) await addWrongQuestion(user.userId, q.id, "英文單字", "挑戰答錯，使用者選擇加入錯題本");
      }
      const mastered = await db
        .select({ c: sql<number>`count(*)::int` })
        .from(wordProgress)
        .where(and(eq(wordProgress.userId, user.userId), sql`${wordProgress.familiarity} >= 80`));
      await bumpAchievement(user.userId, "words_mastered", mastered[0]?.c ?? 0);
      return { progress: rows[0] };
    },
  }),

  route({
    method: "POST",
    path: "/words/session-complete",
    auth: "user",
    rate: { limit: 5, windowSec: 3600, key: "words-session-complete" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      await ctx.json(z.object({ correct: z.number().int().min(0).max(200), total: z.number().int().min(1).max(200), seconds: z.number().int().min(0).max(7200) }));
      const date = todayStr();
      const appearances = await db.select({ wordId: dailyWordAppearances.wordId }).from(dailyWordAppearances).where(and(eq(dailyWordAppearances.userId, user.userId), eq(dailyWordAppearances.appearanceDate, date)));
      const appearedIds = appearances.map((item) => item.wordId);
      if (!appearedIds.length) throw badRequest("今天尚未安排可完成的單字，請先載入每日單字");
      const reviewRows = await db.select({ wordId: wordProgress.wordId, lastCorrect: wordProgress.lastCorrect }).from(wordProgress).where(and(eq(wordProgress.userId, user.userId), inArray(wordProgress.wordId, appearedIds), sql`${wordProgress.updatedAt} >= now() - interval '24 hours'`));
      if (reviewRows.length < Math.min(3, appearedIds.length)) throw badRequest("請先完成至少三個今日已解鎖單字的複習");
      const correct = reviewRows.filter((row) => row.lastCorrect === true).length;
      const total = reviewRows.length;
      const minutes = Math.max(1, Math.min(30, Math.round(total / 2)));
      const sessionKey = `words:${user.userId}:${date}`;
      const reward = await grantLearningReward({
        userId: user.userId,
        nova: 5 + Math.round((correct / total) * 10),
        xp: 10 + correct * 2,
        reason: `完成單字練習 ${correct}/${total}`,
        idempotencyKey: sessionKey,
      });
      const recorded = await db.select({ id: studyRecords.id }).from(studyRecords).where(and(eq(studyRecords.userId, user.userId), eq(studyRecords.kind, "words"), sql`${studyRecords.detail}->>'sessionKey' = ${sessionKey}`)).limit(1);
      if (!recorded[0]) await recordStudy({ userId: user.userId, kind: "words", subject: "英文", minutes, detail: { sessionKey, total, correct } });
      return { reward, total, correct, minutes };
    },
  }),

  route({
    method: "POST",
    path: "/words/memory-tip",
    auth: "user",
    rate: { limit: 40, windowSec: 3600 },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ wordId: z.string().uuid() }));
      const word = (await db.select().from(dailyWords).where(eq(dailyWords.id, body.wordId)).limit(1))[0];
      if (!word) throw notFound("找不到單字");
      await consumeFeature(user.userId, "ai_context");
      const { data } = await runAiJson<{ association?: string; roots?: string; story?: string; pronunciation?: string; contrast?: string }>(
        {
          feature: "memory_tip",
          userId: user.userId,
          system: '你是英語記憶法專家。回傳 JSON：{"association":"聯想","roots":"字根拆解","story":"小故事","pronunciation":"發音提示","contrast":"易混淆對比"}。繁體中文。',
          parts: [{ kind: "text", text: `單字：${word.word}\n中文：${word.meaning}\n例句：${word.example}` }],
          maxOutputTokens: 700,
        },
        {},
      );
      const tip = [data.association, data.roots, data.story, data.pronunciation, data.contrast].filter(Boolean).join("\n");
      await db.insert(wordProgress).values({ userId: user.userId, wordId: word.id, memoryTip: tip }).onConflictDoUpdate({
        target: [wordProgress.userId, wordProgress.wordId],
        set: { memoryTip: tip, updatedAt: new Date() },
      });
      return { tip, detail: data };
    },
  }),

  /* ----------------------------------------------------- sentences */
  route({
    method: "GET",
    path: "/sentences",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db.execute(sql`
        select s.id, s.en, s.zh, s.level, s.keywords, coalesce(p.familiarity,0) as familiarity, p.memory_tip
        from sentences s left join sentence_progress p on p.sentence_id = s.id and p.user_id = ${user.userId}
        order by coalesce(p.familiarity, -1) asc, s.id limit 40`);
      return { sentences: rows.rows };
    },
  }),

  route({
    method: "POST",
    path: "/sentences/answer",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ sentenceId: z.string().uuid(), correct: z.boolean() }));
      const s = (await db.select().from(sentences).where(eq(sentences.id, body.sentenceId)).limit(1))[0];
      if (!s) throw notFound("找不到句子");
      await db.insert(sentenceProgress).values({ userId: user.userId, sentenceId: s.id }).onConflictDoNothing();
      const rows = await db
        .update(sentenceProgress)
        .set({
          familiarity: sql`greatest(0, least(100, ${sentenceProgress.familiarity} + ${body.correct ? 20 : -10}))`,
          correctCount: sql`${sentenceProgress.correctCount} + ${body.correct ? 1 : 0}`,
          wrongCount: sql`${sentenceProgress.wrongCount} + ${body.correct ? 0 : 1}`,
          updatedAt: new Date(),
        })
        .where(and(eq(sentenceProgress.userId, user.userId), eq(sentenceProgress.sentenceId, s.id)))
        .returning();
      await progressDailyTask(user.userId, "sentence", 1);
      return { progress: rows[0] };
    },
  }),

  route({
    method: "GET",
    path: "/wrong/due",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const rows = await db
        .select({ count: sql<number>`count(*)::int` })
        .from(wrongQuestions)
        .where(and(eq(wrongQuestions.userId, user.userId), isNull(wrongQuestions.resolvedAt), lte(wrongQuestions.nextReviewAt, new Date())));
      return { due: rows[0]?.count ?? 0 };
    },
  }),
];
