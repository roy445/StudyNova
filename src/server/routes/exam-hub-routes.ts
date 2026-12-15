import { and, asc, desc, eq, inArray, isNull, lte, or, gt, sql } from "drizzle-orm";
import { z } from "zod";
import { createHash, randomUUID } from "node:crypto";
import { db } from "@/db";
import { announcements, examHubAttempts, examHubs, examHubWordProgress, examHubWords, userSettings, questionBanks, questionBankMemberships, questionSources, questions, studyMaterials, studyMaterialPages, examHubMaterialImports, examQuestionGenerationJobs, examQuestionGenerationItems, examHubUsageLogs, users } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { fail, notFound } from "../core";
import { createAiBackgroundJob } from "../ai-background";
import { queue } from "../queue";
import { putObject, readObject } from "../storage";
import { extractText } from "./content-routes";
import { extractPdfQuestionChunks, parseNumberedChoiceQuestionText, renderPdfImagePages } from "../pdf-question-extract";
import { runAiJson } from "../ai";
import { recordQuestionAnswer, recordQuestionAppearance } from "../question-stats";
import { normalizeKkPhonetic } from "../pronunciation";
import { essayMaxPoints, essayRubric, fillBlanksFromMetadata, scoreTimedQuestion, translationMaxPoints, translationReferenceAnswer } from "../exam-scoring";
import { judgeTranslation, type TranslationJudgment } from "../translation-judging";
import { consumeFeature, featureState, refundFeatureUnit } from "../economy";
import { grantPaperCompletionReward } from "../question-bank-rewards";
import { AI_SOLUTION_FEATURE } from "../quota-policy";
import { isWeisPaperHub, parseAvailableGradeParam } from "@/lib/question-bank";
import { resolveExamDurationSeconds } from "@/lib/exam-mode";
import { analysisExportResponse, loadHubUsageExport, parseAnalysisFormat } from "../analysis-export";
import { analysisUnavailableNote, learningReportExportResponse, loadLearningReport, parseReportFormat, type StoredPerQuestion } from "../learning-report";
import { questionExplanationFingerprint, resolveExplanation } from "@/lib/explanation-source";
import {
  POST_EXAM_BATCH_SIZE,
  generatePostExamAnalysis,
  parseStoredPostExamAnalysis,
  type PostExamQuestionInput,
} from "../post-exam-analysis";

function openWindow() {
  const now = new Date();
  return and(eq(examHubs.status, "published"), or(isNull(examHubs.openAt), lte(examHubs.openAt, now)), or(isNull(examHubs.closeAt), gt(examHubs.closeAt, now)));
}
type HubFeature = "allowTimedExam";
const hubFeatureLabels: Record<HubFeature, string> = { allowTimedExam: "限時段考" };
function requireHubFeature(hub: typeof examHubs.$inferSelect, feature: HubFeature) {
  if (!hub[feature]) throw fail("QUOTA_FEATURE_DISABLED", { message: `本段考專區目前未開放${hubFeatureLabels[feature]}。` });
}
const wordInput = z.object({ word: z.string().trim().min(1).max(200), meaning: z.string().max(1000).default(""), partOfSpeech: z.string().max(80).default(""), synonyms: z.array(z.string().max(100)).max(30).default([]), antonyms: z.array(z.string().max(100)).max(30).default([]), collocations: z.array(z.string().max(200)).max(30).default([]), phrases: z.array(z.string().max(200)).max(30).default([]), example: z.string().max(1000).default(""), exampleZh: z.string().max(1000).default(""), phonetic: z.string().max(160).default(""), audioUrl: z.string().max(500).default(""), published: z.boolean().default(true) });
const generationRequirements = z.object({ educationLevel: z.enum(["junior", "senior"]), schoolName: z.string().max(120).default(""), grade: z.number().int().min(1).max(3), subject: z.string().min(1).max(30), examNumber: z.string().min(1).max(40), chapters: z.array(z.string().max(120)).max(50).default([]), units: z.array(z.string().max(120)).max(50).default([]), vocabularyRange: z.array(z.string().max(120)).max(500).default([]), questionTypes: z.array(z.string().max(40)).min(1).max(10), difficulty: z.string().min(1).max(30) });
const sourcePolicy = z.object({ useGlobalBank: z.boolean().default(true), useMaterials: z.boolean().default(false), useExisting: z.boolean().default(true), generateNew: z.boolean().default(true), materialIds: z.array(z.string().uuid()).max(30).default([]), questionIds: z.array(z.string().uuid()).max(100).default([]) });

function questionFingerprint(draft: Record<string, unknown>) {
  return createHash("sha256").update(`${String(draft.subject ?? "")}\n${String(draft.type ?? "")}\n${String(draft.stem ?? "")}`.trim().toLocaleLowerCase()).digest("hex");
}

async function enqueueAiBackground(jobId: string) {
  await queue().enqueue({ name: "ai_background_batch", payload: { jobId }, uniqueKey: `ai-background:${jobId}:wake:${Date.now()}` });
  void queue().drain(1);
}

/**
 * 學生看得到的段考專區：已開放（published＋在開放時間窗內）且學制／學校相符。
 * 年級預設是學生自己的年級（settings.grade）：儀表板學習地圖、段考專區列表、
 * 學習頁都是「我的年級」視圖，靠這個預設。
 * opts.grade 可以改：1／2／3 只看該年級；null 不限年級——題庫用 ?grade=all
 * 抓全部年級再自己分流，點開單一試卷／開始限時考試也用不限年級解析，否則
 * 題庫列出來的試卷點進去會 404。年級只是列表分流，不是取用權限：已開放的
 * 英文試卷任何年級的學生都能練習；學制、學校、開放時間、published 的門不動。
 */
async function matchingUserHubs(userId: string, opts?: { grade?: number | null }) {
  const settings = (await db.select().from(userSettings).where(eq(userSettings.userId, userId)).limit(1))[0];
  if (!settings) return { settings: null, hubs: [] };
  const grade = opts?.grade === undefined ? settings.grade : opts.grade;
  const conditions = [openWindow(), eq(examHubs.educationLevel, settings.schoolLevel), or(eq(examHubs.schoolName, ""), eq(examHubs.schoolName, settings.schoolName))];
  if (grade !== null) conditions.push(eq(examHubs.grade, grade));
  const hubs = await db.select().from(examHubs).where(and(...conditions)).orderBy(asc(examHubs.openAt), desc(examHubs.createdAt));
  return { settings, hubs };
}

type PostExamQuestionRow = {
  id: string;
  type: string;
  topic: string | null;
  stem: string;
  options: string[] | null;
  answer: string[] | null;
  explanation: string | null;
  metadata: Record<string, unknown> | null;
};

/** One 逐題檢討 row: stored result + resolved 解析 (official / cached
 *  AI生成 / none) + this attempt's 評語. */
function postExamItem(row: StoredPerQuestion, question: PostExamQuestionRow | undefined, comment: string | null) {
  const metadata = (question?.metadata ?? {}) as Record<string, unknown>;
  const resolved = question
    ? resolveExplanation({
        type: question.type,
        stem: question.stem,
        options: question.options ?? [],
        answer: question.answer ?? [],
        explanation: question.explanation ?? "",
        metadata,
      })
    : { text: "", source: "none" as const, hasDetailed: false };
  const rawImages = metadata.images;
  const images = Array.isArray(rawImages)
    ? rawImages.filter((img): img is { src: string; alt: string } => typeof img === "object" && img !== null && typeof (img as { src?: unknown }).src === "string")
    : [];
  return {
    ...row,
    stem: question?.stem ?? "",
    explanation: resolved.text,
    hasDetailedExplanation: resolved.hasDetailed,
    explanationSource: resolved.source,
    comment,
    analysisUnavailable:
      row.type === "translation" || row.type === "essay" || !question
        ? null
        : analysisUnavailableNote({ stem: question.stem, images }),
  };
}

/** Real ask-AI quota numbers for the generate button (never hardcoded). */
async function postExamQuota(userId: string) {
  try {
    const state = await featureState(userId, AI_SOLUTION_FEATURE);
    return {
      limit: state.limit,
      remaining: state.unlimited ? state.limit : Math.min(state.remaining, Math.max(state.limit, 0)),
      unlimited: state.unlimited,
    };
  } catch {
    return null;
  }
}

export const routes: RouteDef[] = [
  route({ method: "GET", path: "/exam-hubs/available", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    // ?grade=（題庫用，Wei 2026-12-13）：all → 全部年級，1／2／3 → 該年級；
    // 不帶或認不得 → 學生自己的年級（儀表板學習地圖、段考專區列表、學習頁
    // 的預設，不動）。沒有 ?grade=all 時，高二／高三的試卷永遠到不了題庫。
    const gradeParam = parseAvailableGradeParam(ctx.query.get("grade"));
    const result = await matchingUserHubs(user.userId, gradeParam === null ? undefined : gradeParam === "all" ? { grade: null } : { grade: gradeParam });
    // 英文專用（Wei 2026-12-12：整個網站都是英文為主，不會有其他科目的題目）：
    // 學生端列表只列出 Wei 給的英文試卷（formalScope.subject === "英文"）。
    // 公民與其他科目、以及沒有標示英文的 hub 都不列出。
    // 只濾這支列表端點；hub 資料與直接路由（/exam-hubs/:id）不動，管理員也不受影響。
    const visibleHubs = result.hubs.filter((hub) => isWeisPaperHub(hub));
    // Published-question count per hub bank (0 when the hub has no bank):
    // the dashboard's subject cards count from the sprint bank, never a
    // hardcoded number.
    const bankIds = visibleHubs.map((hub) => hub.questionBankId).filter((id): id is string => Boolean(id));
    const counts = bankIds.length ? await db.select({ bankId: questionBankMemberships.bankId, count: sql<number>`count(*)::int` }).from(questionBankMemberships).innerJoin(questions, eq(questionBankMemberships.questionId, questions.id)).where(and(inArray(questionBankMemberships.bankId, bankIds), eq(questions.status, "published"))).groupBy(questionBankMemberships.bankId) : [];
    const countByBank = new Map(counts.map((row) => [row.bankId, row.count]));
    // Direction B level map (plan §3.2): per-hub progress for the requesting
    // user, batched (no N+1, no migration). Done = a completed timed attempt
    // at/above the hub's own targetScore; the client computes that from
    // bestScore/bestTotal + hub.targetScore.
    const hubIds = visibleHubs.map((hub) => hub.id);
    const [usageRows, attemptRows, wordRows] = hubIds.length ? await Promise.all([
      db.select({ hubId: examHubUsageLogs.hubId, action: examHubUsageLogs.action, score: examHubUsageLogs.score, total: examHubUsageLogs.total }).from(examHubUsageLogs).where(and(eq(examHubUsageLogs.userId, user.userId), inArray(examHubUsageLogs.hubId, hubIds))),
      db.select({ hubId: examHubAttempts.hubId }).from(examHubAttempts).where(and(eq(examHubAttempts.userId, user.userId), inArray(examHubAttempts.hubId, hubIds))),
      db.select({ hubId: examHubWords.hubId }).from(examHubWordProgress).innerJoin(examHubWords, eq(examHubWordProgress.hubWordId, examHubWords.id)).where(and(eq(examHubWordProgress.userId, user.userId), inArray(examHubWords.hubId, hubIds), gt(examHubWordProgress.familiarity, 0))),
    ]) : [[], [], []];
    const progressByHub = new Map<string, { timedCompleted: boolean; bestScore: number | null; bestTotal: number | null; started: boolean; wordProgress: boolean }>();
    for (const hubId of hubIds) progressByHub.set(hubId, { timedCompleted: false, bestScore: null, bestTotal: null, started: false, wordProgress: false });
    for (const row of usageRows) {
      const p = progressByHub.get(row.hubId); if (!p) continue;
      if (row.action === "started") p.started = true;
      if (row.action === "completed") {
        p.timedCompleted = true;
        if (row.score != null && row.total != null && row.total > 0 && (p.bestScore == null || p.bestTotal == null || row.score / row.total > p.bestScore / p.bestTotal)) { p.bestScore = row.score; p.bestTotal = row.total; }
      }
    }
    for (const row of attemptRows) { const p = progressByHub.get(row.hubId); if (p) p.started = true; }
    for (const row of wordRows) { const p = progressByHub.get(row.hubId); if (p) p.wordProgress = true; }
    return { hubs: visibleHubs.map((hub) => ({ ...hub, questionCount: hub.questionBankId ? (countByBank.get(hub.questionBankId) ?? 0) : 0, myProgress: progressByHub.get(hub.id) ?? null })), profileComplete: Boolean(result.settings?.schoolLevel && result.settings.schoolName && result.settings.grade), needsProfile: !result.settings?.schoolName };
  }}),
  route({ method: "POST", path: "/exam-hubs/:id/timed-start", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的限時段考題庫");
    requireHubFeature(hub, "allowTimedExam");
    const sessionId = randomUUID();
    // The membership row already carries the question id — selecting it from
    // the questions table without joining that table broke the query
    // (Drizzle: "questions is not part of the query"). Look the questions
    // up BEFORE logging the start, so a failed lookup leaves no phantom
    // "started" row.
    const questionRows = await db.select({ id: questionBankMemberships.questionId }).from(questionBankMemberships).where(eq(questionBankMemberships.bankId, hub.questionBankId));
    const row = (await db.insert(examHubUsageLogs).values({ hubId: hub.id, userId: user.userId, action: "started", sessionId, startedAt: new Date(), metadata: { mode: "timed_questions" } }).returning())[0];
    for (const question of questionRows) await recordQuestionAppearance(question.id);
    // Time limit (Wei 2026-12-14): stored limit wins (GSAT papers store
    // 6000 = official 100 min); 段考 defaults to 60 minutes, not 30.
    return { sessionId, startedAt: row.startedAt, hubId: hub.id, timeLimitSeconds: resolveExamDurationSeconds(hub.formalScope as { kind?: string; timeLimitSeconds?: number } | null, hub.examNumber) };
  }}),
  route({ method: "GET", path: "/exam-hubs/:id", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser(); const result = await matchingUserHubs(user.userId, { grade: null }); const hub = result.hubs.find((item) => item.id === ctx.params.id);
    if (!hub) throw notFound("找不到目前開放的段考專區");
    // No vocabulary on the exam hub (Wei 2026-12-11): the detail endpoint
    // returns the hub only; hub words are no longer fetched or rendered.
    return { hub };
  }}),
  route({ method: "GET", path: "/exam-hubs/:id/questions", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的段考題庫");
    requireHubFeature(hub, "allowTimedExam");
    const rows = await db.select({ question: questions }).from(questionBankMemberships).innerJoin(questionBanks, eq(questionBankMemberships.bankId, questionBanks.id)).innerJoin(questions, eq(questionBankMemberships.questionId, questions.id)).where(and(eq(questionBankMemberships.bankId, hub.questionBankId), eq(questionBanks.scope, `exam:${hub.id}`), eq(questionBanks.status, "published"), eq(questions.status, "published"))).orderBy(asc(questions.createdAt));
    return { scope: `exam:${hub.id}`, questions: rows.map(({ question }) => {
      // Question figures (e.g. Civics Q31 圖1/圖2) live in metadata.images;
      // a missing file hides silently on the client — never a broken icon.
      const rawImages = (question.metadata as Record<string, unknown> | null)?.images;
      const images = Array.isArray(rawImages) ? rawImages.filter((img): img is { src: string; alt: string } => typeof img === "object" && img !== null && typeof (img as { src?: unknown }).src === "string" && typeof (img as { alt?: unknown }).alt === "string").map((img) => ({ src: img.src, alt: img.alt })) : [];
      const meta = (question.metadata ?? {}) as Record<string, unknown>;
      // Multi-select: how many options to pick (the paper states it, e.g.
      // "choose TWO"). Fill-in: the hint + points per blank — the accepted
      // answers are NEVER sent to the client.
      const pickCount = question.type === "multiple" ? (typeof meta.pickCount === "number" && meta.pickCount > 0 ? meta.pickCount : Math.max(2, question.answer.length)) : undefined;
      const blanks = question.type === "fill" ? (fillBlanksFromMetadata(meta)?.map((blank) => ({ hint: blank.hint, points: blank.points })) ?? null) : null;
      // Fill-in word bank (Wei 2026-12-12: show it): the paper's printed
      // option list for this question's group, as "(A) word" strings.
      // Display only — the accepted answers are NEVER sent to the client,
      // and questions whose paper prints no bank get none.
      const wordBank = question.type === "fill" && Array.isArray(meta.wordBank) ? meta.wordBank.filter((w): w is string => typeof w === "string" && w.trim() !== "") : [];
      return { id: question.id, subject: question.subject, topic: question.topic, chapter: question.chapter, unit: question.unit, type: question.type, stem: question.stem, options: question.options, points: question.points, estimatedSeconds: question.estimatedSeconds, images, ...(pickCount !== undefined ? { pickCount } : {}), ...(blanks ? { blanks } : {}), ...(wordBank.length ? { wordBank } : {}) };
    }) };
  }}),
  route({ method: "POST", path: "/exam-hubs/:id/timed-attempt", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const body = await ctx.json(z.object({ sessionId: z.string().uuid(), answers: z.record(z.string(), z.union([z.string(), z.array(z.string().max(2000)).max(10)])), durationSeconds: z.number().int().min(0).max(86400) }));
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的限時段考題庫");
    const rows = await db.select({ question: questions }).from(questionBankMemberships).innerJoin(questionBanks, eq(questionBankMemberships.bankId, questionBanks.id)).innerJoin(questions, eq(questionBankMemberships.questionId, questions.id)).where(and(eq(questionBankMemberships.bankId, hub.questionBankId), eq(questionBanks.scope, `exam:${hub.id}`), eq(questionBanks.status, "published"), eq(questions.status, "published"))).orderBy(asc(questions.createdAt));
    let score = 0;
    let answeredCount = 0;
    // Translation questions are never auto-scored: they are AI-judged on
    // meaning after submit (POST timed-judge). Their reference answers
    // come only from the paper's answer key, and they are excluded from
    // the auto-scored total — the result card shows the auto total
    // separately from the translation review, so the total stays honest.
    const translations: Array<{ questionId: string; studentAnswer: string; referenceAnswer: string; maxPoints: number; status: "judging" }> = [];
    let translationTotal = 0;
    // Free-point questions (送分, Wei 2026-12-12): listed in the response
    // so the result card can show 「此題送分」 with the decided answer.
    // The scorer already awarded their points above; this is display only.
    const freePoints: Array<{ questionNumber: number; letter: string; answer: string; points: number }> = [];
    // Per-question results for the learning report (Wei 2026-12-13): stored
    // in the usage log's metadata jsonb (no migration) and returned for the
    // immediate 逐題檢討. Never invented — these are the student's own
    // answers scored by the paper's rules. Translation/essay have no auto
    // right/wrong, so their `correct` is null.
    const perQuestion: StoredPerQuestion[] = [];
    const essays: Array<{ questionId: string; studentAnswer: string; rubric: string; maxPoints: number }> = [];
    let questionNumber = 0;
    for (const { question } of rows) {
      questionNumber += 1;
      const result = scoreTimedQuestion(question, body.answers[question.id]);
      const isFreePoint = (question.metadata as Record<string, unknown> | null)?.freePoint === true;
      if (isFreePoint) {
        const answerText = (question.answer ?? [])[0] ?? "";
        const letterIndex = question.options.indexOf(answerText);
        freePoints.push({ questionNumber, letter: letterIndex >= 0 ? "ABCD"[letterIndex] : "", answer: answerText, points: question.points || 1 });
      }
      if (result.answered) answeredCount += 1;
      const rawAnswer = body.answers[question.id];
      if (question.type === "translation") {
        const maxPoints = translationMaxPoints(question);
        translationTotal += maxPoints;
        const studentAnswer = Array.isArray(rawAnswer) ? (rawAnswer as string[]).join(" ") : String(rawAnswer ?? "");
        translations.push({ questionId: question.id, studentAnswer: studentAnswer.trim(), referenceAnswer: translationReferenceAnswer(question, question.explanation), maxPoints, status: "judging" });
        perQuestion.push({ questionId: question.id, number: questionNumber, type: question.type, topic: question.topic ?? "", answered: result.answered, correct: null, earnedPoints: 0, points: maxPoints, studentAnswer: studentAnswer.trim(), correctAnswer: [translationReferenceAnswer(question, question.explanation)] });
        // No recordQuestionAnswer: a translation has no auto right/wrong,
        // and recording it as wrong would pollute the question's accuracy.
        continue;
      }
      if (question.type === "essay") {
        const studentAnswer = Array.isArray(rawAnswer) ? (rawAnswer as string[]).join(" ") : String(rawAnswer ?? "");
        essays.push({ questionId: question.id, studentAnswer: studentAnswer.trim(), rubric: essayRubric(question), maxPoints: essayMaxPoints(question) });
        perQuestion.push({ questionId: question.id, number: questionNumber, type: question.type, topic: question.topic ?? "", answered: result.answered, correct: null, earnedPoints: 0, points: question.points || 0, studentAnswer: studentAnswer.trim(), correctAnswer: question.answer ?? [] });
        // Essays are never auto-scored and never recorded as right/wrong.
        continue;
      }
      const blanks = question.type === "fill" ? fillBlanksFromMetadata(question.metadata) : null;
      perQuestion.push({
        questionId: question.id,
        number: questionNumber,
        type: question.type,
        topic: question.topic ?? "",
        answered: result.answered,
        correct: result.fullyCorrect,
        earnedPoints: result.earnedPoints,
        points: question.points || 0,
        studentAnswer: rawAnswer ?? "",
        correctAnswer: question.answer ?? [],
        ...(blanks ? { blankAnswers: blanks.map((blank) => blank.answers) } : {}),
        ...(isFreePoint ? { isFreePoint: true } : {}),
      });
      score += result.earnedPoints;
      await recordQuestionAnswer(question.id, result.fullyCorrect, 0);
    }
    const total = rows.filter(({ question }) => question.type !== "translation" && question.type !== "essay").reduce((sum, { question }) => sum + (question.points || 1), 0);
    const completedAt = new Date();
    const session = (await db.select().from(examHubUsageLogs).where(and(eq(examHubUsageLogs.sessionId, body.sessionId), eq(examHubUsageLogs.hubId, hub.id), eq(examHubUsageLogs.userId, user.userId))).limit(1))[0];
    // Nova for completing the paper (Wei 2026-12-14): count this paper's
    // prior completions BEFORE recording this one (repeat reduction).
    const priorRows = await db.select({ c: sql<number>`count(*)::int` }).from(examHubUsageLogs).where(and(eq(examHubUsageLogs.hubId, hub.id), eq(examHubUsageLogs.userId, user.userId), eq(examHubUsageLogs.action, "completed"), sql`${examHubUsageLogs.sessionId} <> ${body.sessionId}`));
    const metadata = { mode: "timed_questions", answered: answeredCount, translations: translations.map((item) => ({ questionId: item.questionId, studentAnswer: item.studentAnswer })), perQuestion, essays };
    if (session) await db.update(examHubUsageLogs).set({ action: "completed", completedAt, durationSeconds: body.durationSeconds, score, total, metadata }).where(eq(examHubUsageLogs.id, session.id));
    else await db.insert(examHubUsageLogs).values({ hubId: hub.id, userId: user.userId, action: "completed", sessionId: body.sessionId, startedAt: new Date(completedAt.getTime() - body.durationSeconds * 1000), completedAt, durationSeconds: body.durationSeconds, score, total, metadata });
    // Per-question review for the result card (逐題檢討）: the stored
    // explanation is the only source — the 23 semester papers + 5 GSAT
    // papers store only a minimal answer fact there, so the client shows
    // that fact as 「正確答案」 and 「尚無詳細解析」 when there is no
    // detailed text. Gated on allowScoreAnalysis like the score itself.
    const questionById = new Map(rows.map(({ question }) => [question.id, question]));
    // Cached AI解析 (from an earlier student) shows immediately, labelled
    // AI生成； 評語 does not exist yet for this attempt.
    const perQuestionReview = hub.allowScoreAnalysis
      ? perQuestion.map((row) => postExamItem(row, questionById.get(row.questionId), null))
      : null;
    const analysisQuota = hub.allowScoreAnalysis ? await postExamQuota(user.userId) : null;
    const novaReward = await grantPaperCompletionReward({ userId: user.userId, paperTitle: hub.name, answered: answeredCount, totalQuestions: rows.length, percentage: total ? Math.round((score / total) * 100) : 0, priorCompletions: priorRows[0]?.c ?? 0, attemptKey: `paper:${body.sessionId}`, paperGrade: hub.grade }).catch(() => null);
    return { score: hub.allowScoreAnalysis ? score : null, total: hub.allowScoreAnalysis ? total : null, percentage: hub.allowScoreAnalysis ? (total ? Math.round((score / total) * 100) : 0) : null, analysisEnabled: hub.allowScoreAnalysis, completedAt, translations, translationTotal, essays, freePoints, perQuestion: perQuestionReview, analysisQuota, novaReward };
  }}),
  route({ method: "POST", path: "/exam-hubs/:id/timed-judge", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const body = await ctx.json(z.object({ sessionId: z.string().uuid() }));
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的限時段考題庫");
    // Only a completed attempt for this session can be judged — the
    // translations come from the attempt's own stored answers, never from
    // client-supplied question ids, so a student cannot judge arbitrary
    // questions or re-judge someone else's attempt.
    const session = (await db.select().from(examHubUsageLogs).where(and(eq(examHubUsageLogs.sessionId, body.sessionId), eq(examHubUsageLogs.hubId, hub.id), eq(examHubUsageLogs.userId, user.userId), eq(examHubUsageLogs.action, "completed"))).limit(1))[0];
    if (!session) throw notFound("找不到已完成的限時段考紀錄");
    const meta = (session.metadata ?? {}) as Record<string, unknown>;
    const stored = (Array.isArray(meta.translationJudgments) ? meta.translationJudgments : []) as TranslationJudgment[];
    const pending = (Array.isArray(meta.translations) ? meta.translations : []) as Array<{ questionId: string; studentAnswer: string }>;
    const questionIds = pending.map((item) => item.questionId);
    const qrows = questionIds.length ? await db.select().from(questions).where(inArray(questions.id, questionIds)) : [];
    const qById = new Map(qrows.map((q) => [q.id, q]));
    const unjudged = (questionId: string, studentAnswer: string, referenceAnswer: string, maxPoints: number): TranslationJudgment => ({ questionId, studentAnswer, referenceAnswer, maxPoints, score: null, reason: null, comment: null, wrongWords: [], suggestions: [], status: "unjudged" });
    const judgments: TranslationJudgment[] = [];
    for (const item of pending) {
      const existing = stored.find((row) => row.questionId === item.questionId);
      if (existing?.status === "judged") { judgments.push(existing); continue; }
      const q = qById.get(item.questionId);
      const studentAnswer = String(item.studentAnswer ?? "").trim();
      const referenceAnswer = q ? translationReferenceAnswer(q, q.explanation) : "";
      const maxPoints = q ? translationMaxPoints(q) : 4;
      if (!q || !referenceAnswer) { judgments.push(unjudged(item.questionId, studentAnswer, referenceAnswer, maxPoints)); continue; }
      if (!studentAnswer) { judgments.push({ ...unjudged(item.questionId, studentAnswer, referenceAnswer, maxPoints), status: "unanswered" }); continue; }
      // Each judgment counts against the ask-AI daily quota (the one quota
      // Wei kept) — but it spends no Nova: judging is part of taking the
      // exam, not an optional AI ask. The idempotency key means a retry of
      // the same question never double-counts a successful charge.
      try {
        await consumeFeature(user.userId, AI_SOLUTION_FEATURE, 1, `translation-judge:${body.sessionId}:${item.questionId}`, { chargeNova: false });
      } catch {
        judgments.push(unjudged(item.questionId, studentAnswer, referenceAnswer, maxPoints));
        continue;
      }
      judgments.push(await judgeTranslation({ questionId: item.questionId, questionStem: q.stem, referenceAnswer, studentAnswer, maxPoints, userId: user.userId }));
    }
    // Persist the judgments on the attempt row (idempotent: a retry returns
    // the stored judgments instead of calling the AI again). score/total
    // stay the auto-scored integers — translation scores run in 0.5 steps
    // and do not fit those columns; the combined total lives here in
    // metadata when every translation is judged.
    const allJudged = judgments.length > 0 && judgments.every((row) => row.status === "judged");
    const translationScore = judgments.reduce((sum, row) => sum + (row.score ?? 0), 0);
    const translationTotal = judgments.reduce((sum, row) => sum + row.maxPoints, 0);
    await db.update(examHubUsageLogs).set({ metadata: { ...meta, translationJudgments: judgments, ...(allJudged ? { combinedScore: (session.score ?? 0) + translationScore, combinedTotal: (session.total ?? 0) + translationTotal } : {}) } }).where(eq(examHubUsageLogs.id, session.id));
    return { judgments };
  }}),
  route({ method: "POST", path: "/exam-hubs/:id/timed-analysis", auth: "user", rate: { limit: 10, windowSec: 3600, key: "post-exam-analysis" }, handler: async (ctx) => {
    // Post-exam 解析 + 評語 (Wei 2026-12-14). Explicit tap only: one call
    // generates up to POST_EXAM_BATCH_SIZE questions (wrong + unanswered
    // first) for exactly 1 ask-AI quota unit, no Nova — the same quota
    // precedent as translation judging. Official 詳解 and cached AI解析
    // are reused; stored 評語 are returned as-is. When nothing is left
    // to generate, nothing is charged. When the AI produces nothing at
    // all, the quota unit is refunded.
    const user = ctx.requireUser();
    const body = await ctx.json(z.object({ sessionId: z.string().uuid() }));
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的限時段考題庫");
    if (!hub.allowScoreAnalysis) throw fail("QUOTA_FEATURE_DISABLED", { message: "本段考專區目前未開放成績分析。" });
    // Only the student's own completed attempt: questions and answers come
    // from the stored per-question results, never from client input.
    const session = (await db.select().from(examHubUsageLogs).where(and(eq(examHubUsageLogs.sessionId, body.sessionId), eq(examHubUsageLogs.hubId, hub.id), eq(examHubUsageLogs.userId, user.userId), eq(examHubUsageLogs.action, "completed"))).limit(1))[0];
    if (!session) throw notFound("找不到已完成的限時段考紀錄");
    const meta = (session.metadata ?? {}) as Record<string, unknown>;
    const storedRows = (Array.isArray(meta.perQuestion) ? meta.perQuestion : []) as StoredPerQuestion[];
    const autoRows = storedRows.filter((row) => row.type !== "translation" && row.type !== "essay");
    if (!autoRows.length) {
      return { items: [], pendingCount: 0, charged: false, quota: await postExamQuota(user.userId), notice: "這次作答沒有記錄逐題結果，無法產生解析與評語；下次作答後就可以產生。" };
    }
    const qrows = await db.select().from(questions).where(inArray(questions.id, autoRows.map((row) => row.questionId)));
    const qById = new Map(qrows.map((q) => [q.id, q]));
    const comments = parseStoredPostExamAnalysis(meta).items;
    const items = autoRows.map((row) => postExamItem(row, qById.get(row.questionId), comments[row.questionId]?.comment ?? null));
    const pending = items
      .filter((item) => !item.analysisUnavailable && (!item.comment || item.explanationSource === "none"))
      .sort((a, b) => Number(a.correct === true) - Number(b.correct === true) || Number(a.answered) - Number(b.answered) || a.number - b.number);
    if (!pending.length) {
      return { items, pendingCount: 0, charged: false, quota: await postExamQuota(user.userId), notice: null };
    }
    const batch = pending.slice(0, POST_EXAM_BATCH_SIZE);
    try {
      await consumeFeature(user.userId, AI_SOLUTION_FEATURE, 1, `post-exam-analysis:${body.sessionId}:${randomUUID()}`, { chargeNova: false });
    } catch (err) {
      // Quota exhausted / feature off: say so plainly, keep showing what
      // is already generated, never fake the rest.
      const message = err instanceof Error ? err.message : "AI 解題額度不足";
      return { items, pendingCount: pending.length, charged: false, quota: await postExamQuota(user.userId), notice: `${message}。已產生的解析與評語仍可查看，額度重置後可再產生剩下的 ${pending.length} 題。` };
    }
    const inputs: PostExamQuestionInput[] = batch.map((item) => {
      const q = qById.get(item.questionId)!;
      return {
        questionId: item.questionId,
        number: item.number,
        type: item.type,
        topic: item.topic,
        stem: q.stem,
        options: q.options ?? [],
        correctAnswer: item.blankAnswers ? item.blankAnswers.map((answers) => answers[0] ?? "") : item.correctAnswer,
        studentAnswer: item.studentAnswer,
        answered: item.answered,
        correct: item.correct,
        needExplanation: item.explanationSource === "none",
        knownExplanation: item.explanationSource === "none" ? "" : item.explanation,
      };
    });
    const generated = await generatePostExamAnalysis({ inputs, userId: user.userId });
    if (!generated.length) {
      await refundFeatureUnit(user.userId, AI_SOLUTION_FEATURE);
      return { items, pendingCount: pending.length, charged: false, quota: await postExamQuota(user.userId), notice: "AI 暫時無法產生解析與評語，這次沒有扣額度，請稍後再試。" };
    }
    const now = new Date().toISOString();
    // Cache each new AI解析 on its question for every later student.
    // Conditional merge: a concurrent generation for the same question
    // content wins once and is never overwritten by a second copy; a
    // stale cache (question edited since) is replaced.
    for (const gen of generated) {
      if (!gen.explanation) continue;
      const q = qById.get(gen.questionId);
      if (!q) continue;
      const fingerprint = questionExplanationFingerprint({ type: q.type, stem: q.stem, options: q.options ?? [], answer: q.answer ?? [] });
      const cached = JSON.stringify({ text: gen.explanation, fingerprint, generatedAt: now, version: 1 });
      await db
        .update(questions)
        .set({ metadata: sql`coalesce(${questions.metadata}, '{}'::jsonb) || jsonb_build_object('aiExplanation', ${cached}::jsonb)` })
        .where(and(eq(questions.id, gen.questionId), sql`coalesce(${questions.metadata} -> 'aiExplanation' ->> 'fingerprint', '') <> ${fingerprint}`))
        .catch(() => undefined);
    }
    // Store 評語 on this attempt only. Re-read metadata first so a
    // concurrent translation-judging write is not clobbered.
    const fresh = (await db.select().from(examHubUsageLogs).where(eq(examHubUsageLogs.id, session.id)).limit(1))[0];
    const freshMeta = ((fresh?.metadata ?? meta) as Record<string, unknown>);
    const freshComments = parseStoredPostExamAnalysis(freshMeta).items;
    for (const gen of generated) {
      if (gen.comment) freshComments[gen.questionId] = { comment: gen.comment, generatedAt: now };
    }
    await db.update(examHubUsageLogs).set({ metadata: { ...freshMeta, postExamAnalysis: { items: freshComments, updatedAt: now } } }).where(eq(examHubUsageLogs.id, session.id));
    // Rebuild items from fresh question rows so cached 解析 (ours or a
    // concurrent student's) is what the client sees, labelled AI生成.
    const freshQrows = await db.select().from(questions).where(inArray(questions.id, autoRows.map((row) => row.questionId)));
    const freshQById = new Map(freshQrows.map((q) => [q.id, q]));
    const nextItems = autoRows.map((row) => postExamItem(row, freshQById.get(row.questionId), freshComments[row.questionId]?.comment ?? null));
    const nextPending = nextItems.filter((item) => !item.analysisUnavailable && (!item.comment || item.explanationSource === "none")).length;
    return {
      items: nextItems,
      pendingCount: nextPending,
      charged: true,
      quota: await postExamQuota(user.userId),
      notice: nextPending > 0 ? `已產生 ${generated.length} 題，還剩 ${nextPending} 題；再按一次可繼續產生（每批使用 1 次 AI 解題額度）。` : null,
    };
  }}),
  route({ method: "POST", path: "/exam-hubs/:id/timed-abandon", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const body = await ctx.json(z.object({ sessionId: z.string().uuid() }));
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的限時段考題庫");
    // Ending early must leave no record (Wei 2026-12-12): delete the
    // "started" usage-log row for this session, so the attempt never appears
    // in admin analytics (totalSessions / usage rows) or the user's learning
    // map (the "started" flag drives its in-progress state). Only a row that
    // is still "started" is deleted — if the attempt was already completed
    // (e.g. auto-submit won the race), the completed row stays: an abandon
    // can never erase a recorded score. Idempotent: a missing row is a no-op.
    const deleted = await db.delete(examHubUsageLogs).where(and(eq(examHubUsageLogs.sessionId, body.sessionId), eq(examHubUsageLogs.hubId, hub.id), eq(examHubUsageLogs.userId, user.userId), eq(examHubUsageLogs.action, "started"))).returning({ id: examHubUsageLogs.id });
    return { abandoned: deleted.length > 0 };
  }}),
  route({ method: "GET", path: "/admin/exam-hubs/:id/usage", auth: "admin", handler: async (ctx) => {
    const rows = await db.select({ id: examHubUsageLogs.id, userId: examHubUsageLogs.userId, displayName: users.displayName, novaId: users.novaId, action: examHubUsageLogs.action, sessionId: examHubUsageLogs.sessionId, startedAt: examHubUsageLogs.startedAt, completedAt: examHubUsageLogs.completedAt, durationSeconds: examHubUsageLogs.durationSeconds, score: examHubUsageLogs.score, total: examHubUsageLogs.total }).from(examHubUsageLogs).innerJoin(users, eq(examHubUsageLogs.userId, users.userId)).where(eq(examHubUsageLogs.hubId, ctx.params.id)).orderBy(desc(examHubUsageLogs.startedAt)).limit(500);
    const completed = rows.filter((row) => row.action === "completed");
    return { summary: { totalSessions: rows.length, completedSessions: completed.length, uniqueUsers: new Set(rows.map((row) => row.userId)).size, averageDurationSeconds: completed.length ? Math.round(completed.reduce((sum, row) => sum + row.durationSeconds, 0) / completed.length) : 0, averageScore: completed.length ? Math.round(completed.reduce((sum, row) => sum + (row.total ? (row.score ?? 0) / row.total * 100 : 0), 0) / completed.length) : 0 }, rows };
  }}),
  route({ method: "GET", path: "/admin/exam-hubs/:id/usage/export", auth: "admin", handler: async (ctx) => {
    // 題庫作答分析匯出 (Wei 2026-12-13): same rows the usage analysis
    // shows, in CSV / XLSX / PDF / JSON / DOCX / TXT / Markdown. No Nova
    // charge — this is the paper's own analysis, not the general export.
    const admin = ctx.requireUser();
    const format = parseAnalysisFormat(ctx.query.get("format"));
    const data = await loadHubUsageExport({ hubId: ctx.params.id });
    return analysisExportResponse(data, format, admin.userId);
  }}),
  route({ method: "GET", path: "/exam-hubs/:id/my-usage/export", auth: "user", handler: async (ctx) => {
    // A student exports only their own attempts on this paper: the loader
    // filters by their own userId, so another student's rows can never
    // appear. Gated on allowScoreAnalysis like the result card — a paper
    // that hides score analysis must not leak scores through export.
    const user = ctx.requireUser();
    const format = parseAnalysisFormat(ctx.query.get("format"));
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的段考專區");
    if (!hub.allowScoreAnalysis) throw fail("QUOTA_FEATURE_DISABLED", { message: "本段考專區目前未開放成績分析。" });
    const data = await loadHubUsageExport({ hubId: hub.id, userId: user.userId });
    return analysisExportResponse(data, format, user.userId);
  }}),
  route({ method: "GET", path: "/exam-hubs/:id/my-attempts", auth: "user", handler: async (ctx) => {
    // The student's own completed sessions on this paper, so the learning
    // report stays reachable after leaving the result page.
    const user = ctx.requireUser();
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的段考專區");
    const rows = await db
      .select({ sessionId: examHubUsageLogs.sessionId, startedAt: examHubUsageLogs.startedAt, completedAt: examHubUsageLogs.completedAt, durationSeconds: examHubUsageLogs.durationSeconds, score: examHubUsageLogs.score, total: examHubUsageLogs.total })
      .from(examHubUsageLogs)
      .where(and(eq(examHubUsageLogs.hubId, hub.id), eq(examHubUsageLogs.userId, user.userId), eq(examHubUsageLogs.action, "completed")))
      .orderBy(desc(examHubUsageLogs.completedAt))
      .limit(50);
    return { attempts: rows };
  }}),
  route({ method: "GET", path: "/exam-hubs/:id/my-attempt/:sessionId/report", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的段考專區");
    const { report } = await loadLearningReport({ hubId: hub.id, sessionId: ctx.params.sessionId, userId: user.userId });
    return { report, analysisQuota: await postExamQuota(user.userId) };
  }}),
  route({ method: "GET", path: "/exam-hubs/:id/my-attempt/:sessionId/report/export", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const format = parseReportFormat(ctx.query.get("format"));
    const hub = (await matchingUserHubs(user.userId, { grade: null })).hubs.find((item) => item.id === ctx.params.id);
    if (!hub || !hub.questionBankId) throw notFound("找不到目前開放的段考專區");
    const { report } = await loadLearningReport({ hubId: hub.id, sessionId: ctx.params.sessionId, userId: user.userId });
    return learningReportExportResponse(report, format, ctx.query.get("card"));
  }}),
  route({ method: "GET", path: "/admin/exam-hubs/:id/attempts/:sessionId/report", auth: "admin", handler: async (ctx) => {
    const { report } = await loadLearningReport({ hubId: ctx.params.id, sessionId: ctx.params.sessionId, userId: ctx.requireUser().userId, admin: true });
    return { report };
  }}),
  route({ method: "GET", path: "/admin/exam-hubs/:id/attempts/:sessionId/report/export", auth: "admin", handler: async (ctx) => {
    const format = parseReportFormat(ctx.query.get("format"));
    const { report } = await loadLearningReport({ hubId: ctx.params.id, sessionId: ctx.params.sessionId, userId: ctx.requireUser().userId, admin: true });
    return learningReportExportResponse(report, format, ctx.query.get("card"));
  }}),
  route({ method: "GET", path: "/admin/exam-hubs", auth: "admin", handler: async () => ({ hubs: await db.select().from(examHubs).orderBy(desc(examHubs.createdAt)) }) }),
  route({ method: "GET", path: "/admin/exam-hubs/:id/questions", auth: "admin", handler: async (ctx) => {
    const hub = (await db.select({ id: examHubs.id, questionBankId: examHubs.questionBankId }).from(examHubs).where(eq(examHubs.id, ctx.params.id)).limit(1))[0];
    if (!hub) throw notFound("找不到段考專區");
    if (!hub.questionBankId) return { questions: [], questionCount: 0 };
    const rows = await db.select({ question: questions }).from(questionBankMemberships).innerJoin(questions, eq(questionBankMemberships.questionId, questions.id)).where(and(eq(questionBankMemberships.bankId, hub.questionBankId), eq(questions.bankId, hub.questionBankId))).orderBy(asc(questions.createdAt));
    return { questions: rows.map(({ question }) => ({ id: question.id, type: question.type, stem: question.stem, options: question.options, answer: question.answer, explanation: question.explanation, status: question.status, sourceLabel: question.sourceLabel, metadata: question.metadata })), questionCount: rows.length };
  }}),
  route({ method: "POST", path: "/admin/exam-hubs", auth: "admin", handler: async (ctx) => { const admin = ctx.requireUser(); const body = await ctx.json(z.object({ name: z.string().min(1).max(120), educationLevel: z.enum(["junior", "senior"]), schoolName: z.string().max(120).default(""), grade: z.number().int().min(1).max(3), examNumber: z.string().min(1).max(40), targetScore: z.number().int().min(0).max(100).default(60), openAt: z.string().datetime().nullable().optional(), closeAt: z.string().datetime().nullable().optional(), status: z.enum(["draft", "published", "closed"]).default("draft"), announcement: z.string().max(2000).default(""), showMarquee: z.boolean().default(false), allowVocabulary: z.boolean().default(true), allowSelfQuiz: z.boolean().default(true), allowTimedExam: z.boolean().default(true), allowScoreAnalysis: z.boolean().default(true) })); const row = (await db.insert(examHubs).values({ ...body, openAt: body.openAt ? new Date(body.openAt) : null, closeAt: body.closeAt ? new Date(body.closeAt) : null, createdBy: admin.userId }).returning())[0]; if (body.showMarquee) await db.insert(announcements).values({ title: "📢 段考專區已開放", body: body.announcement || `${body.name} 已開放，現在可以開始複習英文單字。`, audience: "all", audienceIds: [], pinned: false, marquee: true, notify: true, push: false, sortOrder: 0, startsAt: body.openAt ? new Date(body.openAt) : new Date(), endsAt: body.closeAt ? new Date(body.closeAt) : null, createdBy: admin.userId, link: `/exam-hubs/${row.id}`, targetFeature: "dashboard" }).catch(() => undefined); return { hub: row }; } }),
  route({ method: "PATCH", path: "/admin/exam-hubs/:id", auth: "admin", handler: async (ctx) => { const body = await ctx.json(z.object({ name: z.string().min(1).max(120).optional(), targetScore: z.number().int().min(0).max(100).optional(), status: z.enum(["draft", "published", "closed"]).optional(), openAt: z.string().datetime().nullable().optional(), closeAt: z.string().datetime().nullable().optional(), announcement: z.string().max(2000).optional(), showMarquee: z.boolean().optional(), allowVocabulary: z.boolean().optional(), allowSelfQuiz: z.boolean().optional(), allowTimedExam: z.boolean().optional(), allowScoreAnalysis: z.boolean().optional() })); const { openAt, closeAt, ...patch } = body; const row = (await db.update(examHubs).set({ ...patch, ...(openAt !== undefined ? { openAt: openAt ? new Date(openAt) : null } : {}), ...(closeAt !== undefined ? { closeAt: closeAt ? new Date(closeAt) : null } : {}), updatedAt: new Date() }).where(eq(examHubs.id, ctx.params.id)).returning())[0]; if (!row) throw notFound("找不到段考專區"); return { hub: row }; } }),
  route({ method: "POST", path: "/admin/exam-hubs/:id/materials/upload", auth: "admin", rate: { limit: 20, windowSec: 3600 }, handler: async (ctx) => {
    const admin = ctx.requireUser();
    const hub = (await db.select({ id: examHubs.id, name: examHubs.name }).from(examHubs).where(eq(examHubs.id, ctx.params.id)).limit(1))[0];
    if (!hub) throw notFound("找不到段考專區");
    const form = await ctx.formData();
    const files = form.getAll("files").filter((value): value is File => value instanceof File);
    if (!files.length) throw fail("REQ_NO_FILE", { message: "請至少選擇一個 PDF、TXT、圖片或支援的教材檔案。" });
    if (files.length > 100) throw fail("REQ_VALIDATION", { message: "單次最多上傳 100 個檔案。" });
    const results: Array<{ importId: string; filename: string; status: string; chars: number }> = [];
    for (const file of files) {
      if (file.size > 25 * 1024 * 1024) throw fail("REQ_VALIDATION", { message: `${file.name} 超過 25MB。` });
      const data = Buffer.from(await file.arrayBuffer());
      const mime = file.type || "application/octet-stream";
      const stored = await putObject({ userId: admin.userId, filename: `exam-${hub.id}-${file.name}`, mimeType: mime, data, allow: ["pdf", "text", "image"] });
      let text = "";
      if (mime === "application/pdf") {
        try {
          const chunks = await extractPdfQuestionChunks(data, 12_000);
          text = chunks.map((chunk) => chunk.text).join("\n\n").trim();
        } catch {
          text = "";
        }
        // Scanned PDFs have no text layer. OCR the first pages instead of silently
        // saving an empty material; the original PDF remains in object storage.
        if (!text) {
          try {
            const pages = await renderPdfImagePages(data, 1.2);
            const ocrPages = await Promise.all(pages.slice(0, 8).map((page) => extractText("image/png", Buffer.from(page.base64, "base64"), admin.userId, "其他")));
            text = ocrPages.join("\n\n").trim();
          } catch {
            text = "";
          }
        }
      } else {
        text = await extractText(mime, data, admin.userId, "其他");
      }
      const pending = (await db.insert(examHubMaterialImports).values({ examHubId: hub.id, uploadedBy: admin.userId, filename: file.name, mimeType: mime, objectId: stored.id, extractedText: text, status: "pending" }).returning())[0];
      results.push({ importId: pending.id, filename: file.name, status: "pending", chars: text.length });
    }
    return { uploaded: results.length, imports: results };
  }}),
  route({ method: "GET", path: "/admin/exam-hubs/:id/material-imports", auth: "admin", handler: async (ctx) => {
    const hub = (await db.select({ id: examHubs.id }).from(examHubs).where(eq(examHubs.id, ctx.params.id)).limit(1))[0];
    if (!hub) throw notFound("找不到段考專區");
    const imports = await db.select({ id: examHubMaterialImports.id, filename: examHubMaterialImports.filename, mimeType: examHubMaterialImports.mimeType, status: examHubMaterialImports.status, extractedText: examHubMaterialImports.extractedText, materialId: examHubMaterialImports.materialId, createdAt: examHubMaterialImports.createdAt }).from(examHubMaterialImports).where(eq(examHubMaterialImports.examHubId, hub.id)).orderBy(desc(examHubMaterialImports.createdAt)).limit(200);
    return { imports };
  }}),
  route({ method: "POST", path: "/admin/exam-hubs/:id/material-imports/confirm", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const body = await ctx.json(z.object({ importIds: z.array(z.string().uuid()).min(1).max(100) }));
    const pending = await db.select().from(examHubMaterialImports).where(and(eq(examHubMaterialImports.examHubId, ctx.params.id), inArray(examHubMaterialImports.id, body.importIds), eq(examHubMaterialImports.status, "pending")));
    if (!pending.length) throw fail("SYS_CONFLICT", { message: "沒有可確認匯入的待審核檔案。" });
    const imported: string[] = [];
    await db.transaction(async (tx) => {
      for (const item of pending) {
        const material = (await tx.insert(studyMaterials).values({ userId: admin.userId, title: `段考資料｜${item.filename}`.slice(0, 120), subject: "其他", kind: item.mimeType === "application/pdf" ? "pdf" : item.mimeType.startsWith("image/") ? "image" : "txt", status: "ready", content: item.extractedText, visibility: "private" }).returning())[0];
        await tx.insert(studyMaterialPages).values({ materialId: material.id, pageNumber: 1, text: item.extractedText, objectId: item.objectId });
        await tx.update(examHubMaterialImports).set({ status: "imported", materialId: material.id, reviewedBy: admin.userId, reviewedAt: new Date() }).where(eq(examHubMaterialImports.id, item.id));
        imported.push(material.id);
      }
    });
    return { imported: imported.length, materialIds: imported };
  }}),
  route({ method: "POST", path: "/admin/exam-hubs/:id/material-imports/:importId/analyze", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const hub = (await db.select().from(examHubs).where(eq(examHubs.id, ctx.params.id)).limit(1))[0];
    const material = (await db.select().from(examHubMaterialImports).where(and(eq(examHubMaterialImports.id, ctx.params.importId), eq(examHubMaterialImports.examHubId, ctx.params.id))).limit(1))[0];
    if (!hub || !material) throw notFound("找不到段考資料來源");
    let text = material.extractedText.trim();
    let visionParts: Array<{ kind: "image"; mimeType: string; base64: string }> = [];
    if (!text && material.objectId) {
      const original = await readObject(material.objectId);
      if (original.mimeType === "application/pdf") {
        const chunks = await extractPdfQuestionChunks(original.data, 12_000);
        text = chunks.map((chunk) => chunk.text).join("\n\n").trim();
        if (!text) {
          const pages = await renderPdfImagePages(original.data, 1.65);
          visionParts = pages.slice(0, 8).map((page) => ({ kind: "image" as const, mimeType: "image/png", base64: page.base64 }));
        }
      }
    }
    if (!text && !visionParts.length) throw fail("SYS_CONFLICT", { message: "這份檔案沒有可讀文字或可分析頁面。請改用清楚的 JPG／PNG 題目照片。" });
    const parsed = parseNumberedChoiceQuestionText(text);
    let drafts: Array<Record<string, unknown>> = parsed.map((question) => ({ subject: hub.name.includes("英") ? "英文" : "其他", type: question.type, stem: question.stem, options: question.options, answer: question.answer, acceptedAnswers: [], synonyms: [], variants: [], acceptableTranslations: [], explanation: question.explanation, difficulty: question.difficulty, topic: question.topic, chapter: "", unit: "", learningPoint: "由原卷題目匯入，請管理員確認答案與解析。", aiConfidence: question.confidence, sourceType: "uploaded_exam_paper", sourceMetadata: { filename: material.filename, questionNumber: question.questionNumber, answerSource: question.answerSource }, analysis: { source: "deterministic-pdf-parser", answerSource: question.answerSource } }));
    if (!drafts.length) {
      const ai = await runAiJson<Array<Record<string, unknown>>>({ feature: "exam_paper_question_extract", userId: admin.userId, system: "你是台灣高中英文段考試卷解析器。請逐頁閱讀原卷影像，保留題號、完整題幹、所有選項與圖片／表格資訊。只能輸出 JSON 陣列，每題必須有 stem、type(single或multiple)、options(至少4個字串)、answer(沒有答案就輸出空陣列)、explanation。不要建立空白題目，也不要把閱讀文章或說明文字誤當成題目。", parts: visionParts.length ? [{ kind: "text", text: "請從以下段考試卷影像拆出所有可互動的四選一或多選題；即使沒有答案，也要保留題目與選項。" }, ...visionParts] : [{ kind: "text", text: `請從以下原卷文字拆出所有選擇題：\n${text.slice(0, 60_000)}` }], maxOutputTokens: 10_000, temperature: 0.05 }, []);
      drafts = ai.data.filter((row) => String(row.stem ?? row.question ?? "").trim() && Array.isArray(row.options) && (row.options as unknown[]).length >= 4).map((row, index) => ({ subject: hub.name.includes("英") || material.filename.includes("英文") ? "英文" : "其他", type: String(row.type ?? "single"), stem: String(row.stem ?? row.question), options: (row.options as unknown[]).map(String), answer: Array.isArray(row.answer) ? row.answer.map(String) : [], acceptedAnswers: [], synonyms: [], variants: [], acceptableTranslations: [], explanation: String(row.explanation ?? "請管理員確認答案。"), difficulty: "normal", topic: "段考原卷", chapter: "", unit: "", learningPoint: "由原卷匯入，請管理員確認。", aiConfidence: 0.65, sourceType: "uploaded_exam_paper", sourceMetadata: { filename: material.filename, aiExtracted: true, pageCount: visionParts.length, itemIndex: index }, analysis: { source: "ai-paper-vision-parser" } }));
    }
    if (!drafts.length) throw fail("SYS_CONFLICT", { message: "找不到可互動的四選一／多選題。請使用含清楚題號與選項的檔案，或先手動整理題目。" });
    const job = (await db.insert(examQuestionGenerationJobs).values({ examHubId: hub.id, requestedBy: admin.userId, status: "ready", requirements: { educationLevel: hub.educationLevel, schoolName: hub.schoolName ?? "", grade: hub.grade, subject: "其他", examNumber: hub.examNumber, chapters: [], units: [], vocabularyRange: [], questionTypes: ["single", "multiple"], difficulty: "normal" }, sourcePolicy: { useGlobalBank: false, useMaterials: true, useExisting: false, generateNew: false, materialIds: [material.materialId ?? ""], questionIds: [] } }).returning())[0];
    await db.insert(examQuestionGenerationItems).values(drafts.map((draft, itemIndex) => ({ jobId: job.id, itemIndex, draft, quality: { passed: true, score: 100, checks: { source: true, nonEmpty: true, options: true } }, analysis: (draft.analysis ?? {}) as Record<string, unknown>, sourceMetadata: (draft.sourceMetadata ?? {}) as Record<string, unknown>, status: "generated" })));
    return { job, itemCount: drafts.length, message: `已解析 ${drafts.length} 題，請查看逐題預覽後確認入庫。` };
  }}),
  route({ method: "POST", path: "/admin/exam-hubs/:id/material-imports/:importId/analyze-vocabulary", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const material = (await db.select().from(examHubMaterialImports).where(and(eq(examHubMaterialImports.id, ctx.params.importId), eq(examHubMaterialImports.examHubId, ctx.params.id))).limit(1))[0];
    if (!material) throw notFound("找不到段考資料來源");
    let text = material.extractedText.trim();
    let visionParts: Array<{ kind: "image"; mimeType: string; base64: string }> = [];
    if (!text && material.objectId) {
      const original = await readObject(material.objectId);
      if (original.mimeType === "application/pdf") {
        const chunks = await extractPdfQuestionChunks(original.data, 12_000);
        text = chunks.map((chunk) => chunk.text).join("\n\n").trim();
        if (!text) visionParts = (await renderPdfImagePages(original.data, 1.65)).slice(0, 8).map((page) => ({ kind: "image" as const, mimeType: "image/png", base64: page.base64 }));
      }
    }
    if (!text && !visionParts.length) throw fail("SYS_CONFLICT", { message: "這份檔案尚未讀到文字或可分析頁面，無法分析單字。" });
    const result = await runAiJson<Array<Record<string, unknown>>>({ feature: "exam_vocabulary_extract", userId: admin.userId, system: "你是台灣國高中英文單字範圍整理器。請閱讀原卷影像或文字，只擷取真正的英文單字，不要把句子、題號、選項或功能詞整段當單字。輸出 JSON 陣列，每項包含 word、meaning、partOfSpeech、example、exampleZh、phonetic、collocations、phrases、synonyms、antonyms。phonetic 必須是台灣常用 KK 音標，使用 Unicode 原始字元，可用 / / 或 [ ] 包住；不要輸出 IPA 標籤、KK音標文字、HTML、\\uXXXX、亂碼或不確定結果，看不清楚時 phonetic 請留空。", parts: visionParts.length ? [{ kind: "text", text: "請從這份段考試卷中整理值得複習的英文單字。" }, ...visionParts] : [{ kind: "text", text: text.slice(0, 60_000) }], maxOutputTokens: 10_000, temperature: 0.05 }, []);
    const rows = result.data.map((row) => ({ hubId: ctx.params.id, word: String(row.word ?? "").trim(), normalizedWord: String(row.word ?? "").trim().toLocaleLowerCase("en-US"), meaning: String(row.meaning ?? ""), partOfSpeech: String(row.partOfSpeech ?? ""), example: String(row.example ?? ""), exampleZh: String(row.exampleZh ?? ""), phonetic: normalizeKkPhonetic(row.phonetic), collocations: Array.isArray(row.collocations) ? row.collocations.map(String) : [], phrases: Array.isArray(row.phrases) ? row.phrases.map(String) : [], synonyms: Array.isArray(row.synonyms) ? row.synonyms.map(String) : [], antonyms: Array.isArray(row.antonyms) ? row.antonyms.map(String) : [], published: true })).filter((row) => /^[A-Za-z][A-Za-z' -]{1,80}$/.test(row.word));
    const inserted = rows.length ? await db.insert(examHubWords).values(rows).onConflictDoNothing().returning() : [];
    return { analyzed: rows.length, added: inserted.length, words: inserted };
  }}),
  route({ method: "DELETE", path: "/admin/exam-hubs/:id", auth: "admin", handler: async (ctx) => {
    const deleted = await db.delete(examHubs).where(eq(examHubs.id, ctx.params.id)).returning({ id: examHubs.id });
    if (!deleted.length) throw notFound("找不到段考專區");
    return { deleted: true, id: ctx.params.id };
  }}),
  route({ method: "GET", path: "/admin/exam-hubs/:id/words", auth: "admin", handler: async (ctx) => ({ words: await db.select().from(examHubWords).where(eq(examHubWords.hubId, ctx.params.id)).orderBy(asc(examHubWords.word)) }) }),
  route({ method: "POST", path: "/admin/exam-hubs/:id/words", auth: "admin", handler: async (ctx) => { const body = await ctx.json(z.object({ words: z.array(wordInput).min(1).max(1000) })); const rows = await db.insert(examHubWords).values(body.words.map((word) => ({ ...word, hubId: ctx.params.id, normalizedWord: word.word.toLocaleLowerCase("en-US") }))).onConflictDoNothing().returning(); return { words: rows, added: rows.length }; } }),
  route({ method: "DELETE", path: "/admin/exam-hubs/:hubId/words/:id", auth: "admin", handler: async (ctx) => { await db.delete(examHubWords).where(and(eq(examHubWords.id, ctx.params.id), eq(examHubWords.hubId, ctx.params.hubId))); return { deleted: true }; } }),
  route({ method: "POST", path: "/admin/exam-hubs/:id/ai-generation-jobs", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const hub = (await db.select().from(examHubs).where(eq(examHubs.id, ctx.params.id)).limit(1))[0];
    if (!hub) throw notFound("找不到段考專區");
    const body = await ctx.json(z.object({ requirements: generationRequirements, count: z.number().int().min(1).max(100), sourcePolicy }));
    const requirements = body.requirements;
    if (requirements.educationLevel !== hub.educationLevel || requirements.grade !== hub.grade || (hub.schoolName && requirements.schoolName !== hub.schoolName) || requirements.examNumber !== hub.examNumber) throw fail("SYS_CONFLICT", { message: "AI 出題條件必須與段考專區正式範圍一致。" });
    const existing = body.sourcePolicy.questionIds.length ? await db.select({ id: questions.id, stem: questions.stem, answer: questions.answer, subject: questions.subject, type: questions.type, difficulty: questions.difficulty }).from(questions).where(inArray(questions.id, body.sourcePolicy.questionIds)).limit(100) : [];
    const global = body.sourcePolicy.useGlobalBank ? await db.select({ id: questions.id, stem: questions.stem, answer: questions.answer, subject: questions.subject, type: questions.type, difficulty: questions.difficulty }).from(questions).leftJoin(questionBanks, eq(questions.bankId, questionBanks.id)).where(and(or(eq(questionBanks.scope, "global"), and(isNull(questions.bankId), eq(questions.targetBank, "general"))), eq(questions.status, "published"), eq(questions.subject, requirements.subject))).limit(100) : [];
    const materials = body.sourcePolicy.useMaterials && body.sourcePolicy.materialIds.length ? await db.select({ title: studyMaterials.title, content: studyMaterials.content }).from(studyMaterials).where(inArray(studyMaterials.id, body.sourcePolicy.materialIds)).limit(30) : [];
    const job = (await db.insert(examQuestionGenerationJobs).values({ examHubId: hub.id, requestedBy: admin.userId, status: "generating", requirements, sourcePolicy: body.sourcePolicy }).returning())[0];
    const itemRows = await db.insert(examQuestionGenerationItems).values(Array.from({ length: body.count }, (_, itemIndex) => ({ jobId: job.id, itemIndex, sourceMetadata: { sourcePolicy: body.sourcePolicy } }))).returning();
    const background = await createAiBackgroundJob({ userId: admin.userId, kind: "exam_question_generation", feature: "exam_question_generation", idempotencyKey: `exam-generation:${job.id}`, batchSize: 1, input: { generationJobId: job.id, requirements, sourcePolicy: body.sourcePolicy, candidates: [...global, ...existing], materialText: materials.map((row) => `【${row.title}】\n${row.content}`).join("\n\n") }, items: itemRows.map((item) => ({ generationItemId: item.id, itemIndex: item.itemIndex })) });
    await db.update(examQuestionGenerationJobs).set({ backgroundJobId: background.job.id, updatedAt: new Date() }).where(eq(examQuestionGenerationJobs.id, job.id));
    if (!background.deduplicated) await enqueueAiBackground(background.job.id);
    return { job, backgroundJob: background.job, itemCount: itemRows.length };
  }}),
  route({ method: "GET", path: "/admin/exam-hubs/:id/ai-generation-jobs", auth: "admin", handler: async (ctx) => {
    const hub = (await db.select({ id: examHubs.id }).from(examHubs).where(eq(examHubs.id, ctx.params.id)).limit(1))[0];
    if (!hub) throw notFound("找不到段考專區");
    return { jobs: await db.select().from(examQuestionGenerationJobs).where(eq(examQuestionGenerationJobs.examHubId, hub.id)).orderBy(desc(examQuestionGenerationJobs.createdAt)) };
  }}),
  route({ method: "GET", path: "/admin/exam-question-generation/:id", auth: "admin", handler: async (ctx) => {
    const job = (await db.select().from(examQuestionGenerationJobs).where(eq(examQuestionGenerationJobs.id, ctx.params.id)).limit(1))[0];
    if (!job) throw notFound("找不到段考 AI 出題工作");
    return { job, items: await db.select().from(examQuestionGenerationItems).where(eq(examQuestionGenerationItems.jobId, job.id)).orderBy(asc(examQuestionGenerationItems.itemIndex)) };
  }}),
  route({ method: "PATCH", path: "/admin/exam-question-generation/:id/items/:itemId", auth: "admin", handler: async (ctx) => {
    const body = await ctx.json(z.object({ draft: z.record(z.string(), z.unknown()).optional(), adminNote: z.string().max(2000).optional(), status: z.enum(["generated", "rejected", "approved"]).optional() }));
    const item = (await db.select().from(examQuestionGenerationItems).where(and(eq(examQuestionGenerationItems.id, ctx.params.itemId), eq(examQuestionGenerationItems.jobId, ctx.params.id))).limit(1))[0];
    if (!item) throw notFound("找不到段考 AI 題目草稿");
    return { item: (await db.update(examQuestionGenerationItems).set({ draft: body.draft ?? item.draft, adminNote: body.adminNote ?? item.adminNote, status: body.status ?? item.status, updatedAt: new Date() }).where(eq(examQuestionGenerationItems.id, item.id)).returning())[0] };
  }}),
  route({ method: "POST", path: "/admin/exam-question-generation/:id/confirm", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const job = (await db.select().from(examQuestionGenerationJobs).where(eq(examQuestionGenerationJobs.id, ctx.params.id)).limit(1))[0];
    if (!job) throw notFound("找不到段考 AI 出題工作");
    const hub = (await db.select().from(examHubs).where(eq(examHubs.id, job.examHubId)).limit(1))[0];
    if (!hub) throw notFound("找不到段考專區");
    const body = await ctx.json(z.object({ itemIds: z.array(z.string().uuid()).min(1).max(100) }));
    const items = await db.select().from(examQuestionGenerationItems).where(and(eq(examQuestionGenerationItems.jobId, job.id), inArray(examQuestionGenerationItems.id, body.itemIds)));
    const invalid = items.filter((item) => !["generated", "approved"].includes(item.status) || (item.quality as { passed?: boolean }).passed === false || (item.quality as { answerConflict?: boolean }).answerConflict);
    const stems = items.map((item) => String((item.draft as Record<string, unknown>).stem ?? "").trim().toLocaleLowerCase());
    const repeatedStems = stems.filter((stem, index) => stem && stems.indexOf(stem) !== index);
    const optionCounts = new Map<string, number>();
    for (const item of items) for (const option of Array.isArray((item.draft as Record<string, unknown>).options) ? ((item.draft as Record<string, unknown>).options as unknown[]).map(String) : []) optionCounts.set(option.trim().toLocaleLowerCase(), (optionCounts.get(option.trim().toLocaleLowerCase()) ?? 0) + 1);
    const overusedOptions = [...optionCounts.entries()].filter(([, count]) => count >= Math.max(3, Math.ceil(items.length * 0.6))).map(([option]) => option);
    if (items.length !== body.itemIds.length || invalid.length || repeatedStems.length || overusedOptions.length) throw fail("SYS_CONFLICT", { message: "仍有題目未通過品質檢查、存在 ANSWER_CONFLICT，或跨題選項／題目重複，請先修改後再確認。", details: { invalidItemIds: invalid.map((item) => item.id), repeatedStems: repeatedStems.length, overusedOptions } });
    const requirements = job.requirements as { educationLevel: string; schoolName: string; grade: number; subject: string; examNumber: string; chapters: string[]; units: string[]; vocabularyRange: string[]; questionTypes: string[]; difficulty: string };
    let bankId = hub.questionBankId;
    await db.transaction(async (tx) => {
      if (!bankId) {
        const bank = (await tx.insert(questionBanks).values({ name: `${hub.name} 專屬題庫`, description: "管理員確認後正式發布的段考題庫", subject: String((job.requirements as Record<string, unknown>).subject ?? "其他"), grade: String(hub.grade), educationLevel: hub.educationLevel, scope: `exam:${hub.id}`, bankKind: "exam", scopeMetadata: { examHubId: hub.id, formalScope: job.requirements }, visibility: "private", status: "published", createdBy: admin.userId }).returning())[0];
        bankId = bank.id;
        await tx.update(examHubs).set({ questionBankId: bank.id, formalScope: requirements, updatedAt: new Date() }).where(eq(examHubs.id, hub.id));
      }
      for (const item of items) {
        const draft = item.draft as Record<string, unknown>;
        const fingerprint = questionFingerprint(draft);
        const existing = (await tx.select().from(questions).where(eq(questions.fingerprint, fingerprint)).limit(1))[0];
        const question = existing ?? (await tx.insert(questions).values({ bankId, origin: "ai", targetBank: "exam", bankCategory: "exam", sourceLabel: `AI 段考生成工作 ${job.id}`, subject: String(draft.subject ?? "其他"), topic: String(draft.topic ?? ""), chapter: String(draft.chapter ?? ""), unit: String(draft.unit ?? ""), sourceType: "ai_generated", status: "published", level: hub.educationLevel, difficulty: String(draft.difficulty ?? "normal"), type: String(draft.type ?? "single"), stem: String(draft.stem ?? ""), options: Array.isArray(draft.options) ? draft.options.map(String) : [], answer: Array.isArray(draft.answer) ? draft.answer.map(String) : [], explanation: String(draft.explanation ?? ""), metadata: { acceptedAnswers: draft.acceptedAnswers ?? [], synonyms: draft.synonyms ?? [], variants: draft.variants ?? [], acceptableTranslations: draft.acceptableTranslations ?? [], analysis: draft.analysis ?? {}, aiConfidence: draft.aiConfidence ?? 0, generationJobId: job.id }, fingerprint }).returning())[0];
        await tx.insert(questionBankMemberships).values({ bankId, questionId: question.id, relation: existing ? "referenced" : "generated", sourceMetadata: { generationJobId: job.id, generationItemId: item.id, scope: `exam:${hub.id}` }, addedBy: admin.userId }).onConflictDoNothing();
        await tx.insert(questionSources).values({ questionId: question.id, sourceType: existing ? "referenced" : "ai_generated", sourceId: existing?.id ?? null, sourceLabel: `段考 ${hub.name}`, metadata: { generationJobId: job.id, generationItemId: item.id, sourcePolicy: job.sourcePolicy }, createdBy: admin.userId });
        await tx.update(examQuestionGenerationItems).set({ questionId: question.id, status: "approved", updatedAt: new Date() }).where(eq(examQuestionGenerationItems.id, item.id));
      }
      await tx.update(examQuestionGenerationJobs).set({ status: "confirmed", confirmedAt: new Date(), confirmedBy: admin.userId, updatedAt: new Date() }).where(eq(examQuestionGenerationJobs.id, job.id));
    });
    return { confirmed: items.length, bankId, scope: `exam:${hub.id}` };
  }}),
];
