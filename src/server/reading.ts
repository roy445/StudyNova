import { and, asc, eq, sql } from "drizzle-orm";
import { date, index, integer, jsonb, pgTable, text, timestamp, uniqueIndex, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { dailyTasks, users } from "@/db/schema";
import { LISTENING_MODE_META, type ListeningMode } from "@/lib/listening-sync";
import { notFound, todayStr } from "./core";
import { recordVoaCompletion } from "./listening";

export type { ListeningMode } from "@/lib/listening-sync";

/**
 * Reading passages + VOA comprehension quizzes (Phase 2 starter bank).
 *
 * Mirrors src/server/listening.ts: Drizzle definitions live HERE;
 * drizzle/0157_reading.sql (passages / questions / attempts) and
 * drizzle/0158_voa_quiz.sql (quiz questions) are the source of truth
 * for live. All passages and questions are ORIGINAL StudyNova content.
 * Scores are raw counts only — never converted to a band or TOEIC score.
 * The users PK column is "id" (users.userId maps to it) — never "user_id".
 */

const idCol = () => uuid("id").primaryKey().defaultRandom();
const createdCol = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();
const updatedCol = () => timestamp("updated_at", { withTimezone: true }).notNull().defaultNow();

export const readingPassages = pgTable(
  "reading_passages",
  {
    id: idCol(),
    zone: text("zone").notNull(), // 'ielts' | 'toeic'
    category: text("category").notNull(), // ielts: 'academic' | 'general'; toeic: 'workplace' | 'business' | 'grammar' | 'reading-test' | 'civics'
    title: text("title").notNull(),
    passage: text("passage").notNull(),
    difficulty: text("difficulty").notNull().default("normal"),
    sortOrder: integer("sort_order").notNull().default(0),
    createdAt: createdCol(),
    updatedAt: updatedCol(),
  },
  (t) => [uniqueIndex("reading_passages_zone_order_uq").on(t.zone, t.sortOrder)],
);

export const readingQuestions = pgTable(
  "reading_questions",
  {
    id: idCol(),
    passageId: uuid("passage_id")
      .notNull()
      .references(() => readingPassages.id, { onDelete: "cascade" }),
    qIndex: integer("q_index").notNull(),
    question: text("question").notNull(),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: text("answer").notNull(),
    explanation: text("explanation").notNull().default(""),
  },
  (t) => [
    uniqueIndex("reading_questions_passage_q_uq").on(t.passageId, t.qIndex),
    index("reading_questions_passage_idx").on(t.passageId),
  ],
);

export const readingAttempts = pgTable(
  "reading_attempts",
  {
    id: idCol(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.userId, { onDelete: "cascade" }),
    passageId: uuid("passage_id")
      .notNull()
      .references(() => readingPassages.id, { onDelete: "cascade" }),
    score: integer("score").notNull(),
    total: integer("total").notNull(),
    answers: jsonb("answers").$type<string[]>().notNull().default([]),
    mode: text("mode").notNull().default("practice"), // 'training' | 'exam' | 'relaxed' (old rows keep 'practice')
    createdAt: createdCol(),
  },
  (t) => [index("reading_attempts_user_idx").on(t.userId, t.createdAt)],
);

export const voaQuizQuestions = pgTable(
  "voa_quiz_questions",
  {
    id: idCol(),
    storyId: uuid("story_id").notNull(),
    qIndex: integer("q_index").notNull(),
    question: text("question").notNull(),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: text("answer").notNull(),
    explanation: text("explanation").notNull().default(""),
  },
  (t) => [
    uniqueIndex("voa_quiz_questions_story_q_uq").on(t.storyId, t.qIndex),
    index("voa_quiz_questions_story_idx").on(t.storyId),
  ],
);

export type ReadingZone = "ielts" | "toeic";
export type ReadingMode = ListeningMode;

export type ReadingQuestionInput = { qIndex: number; answer: string; explanation: string };
export type ReadingScoreResult = {
  score: number;
  total: number;
  results: Array<{ qIndex: number; correct: boolean; correctAnswer: string; explanation: string }>;
};

/** Pure scoring: compares each submitted answer (trimmed) to the key. */
export function scoreReadingAnswers(
  questions: ReadingQuestionInput[],
  answers: string[],
): ReadingScoreResult {
  const ordered = [...questions].sort((a, b) => a.qIndex - b.qIndex);
  const results = ordered.map((q) => {
    const given = String(answers[q.qIndex] ?? "").trim();
    const correct = given.length > 0 && given === q.answer.trim();
    return { qIndex: q.qIndex, correct, correctAnswer: q.answer, explanation: q.explanation };
  });
  return { score: results.filter((r) => r.correct).length, total: ordered.length, results };
}

/** List passages for a zone (optionally one category), with question counts. No passage text, no answers. */
export async function listReadingPassages(zone: ReadingZone, category?: string) {
  const where = category
    ? sql`${readingPassages.zone} = ${zone} AND ${readingPassages.category} = ${category}`
    : sql`${readingPassages.zone} = ${zone}`;
  const passages = await db
    .select()
    .from(readingPassages)
    .where(where)
    .orderBy(asc(readingPassages.sortOrder), asc(readingPassages.createdAt));
  const counts = passages.length
    ? await db
        .select({ passageId: readingQuestions.passageId, count: sql<number>`count(*)::int` })
        .from(readingQuestions)
        .groupBy(readingQuestions.passageId)
    : [];
  const byPassage = new Map(counts.map((c) => [c.passageId, c.count]));
  return passages.map((p) => ({
    id: p.id,
    zone: p.zone,
    category: p.category,
    title: p.title,
    difficulty: p.difficulty,
    questionCount: byPassage.get(p.id) ?? 0,
  }));
}

type PublicQuestion = { qIndex: number; question: string; options: string[] };

export type ReadingPassageDetail = {
  id: string;
  zone: string;
  category: string;
  title: string;
  passage: string;
  difficulty: string;
  questions: PublicQuestion[];
};

/** One passage with full text + questions (options only — NO answers/explanations). */
export async function getReadingPassage(id: string): Promise<ReadingPassageDetail> {
  const passage = (await db.select().from(readingPassages).where(eq(readingPassages.id, id)).limit(1))[0];
  if (!passage) throw notFound("找不到這篇閱讀文章");
  const rows = await db
    .select()
    .from(readingQuestions)
    .where(eq(readingQuestions.passageId, passage.id))
    .orderBy(asc(readingQuestions.qIndex));
  return {
    id: passage.id,
    zone: passage.zone,
    category: passage.category,
    title: passage.title,
    passage: passage.passage,
    difficulty: passage.difficulty,
    questions: rows.map((q) => ({ qIndex: q.qIndex, question: q.question, options: q.options ?? [] })),
  };
}

/**
 * Training-only immediate feedback: check ONE answer against the key
 * loaded server-side. No quota, no attempt row.
 */
export async function checkSingleReadingAnswer(
  userId: string,
  passageId: string,
  qIndex: number,
  answer: string,
): Promise<{ correct: boolean; correctAnswer: string; explanation: string }> {
  // userId is accepted so the route can pass the caller through (future
  // audit / abuse scoping); the check itself needs no per-user state.
  void userId;
  const row = (
    await db
      .select()
      .from(readingQuestions)
      .where(and(eq(readingQuestions.passageId, passageId), eq(readingQuestions.qIndex, qIndex)))
      .limit(1)
  )[0];
  if (!row) throw notFound("找不到這道題目");
  const given = answer.trim();
  return { correct: given.length > 0 && given === row.answer.trim(), correctAnswer: row.answer, explanation: row.explanation };
}

/** Score + persist one attempt. Loads the answer key server-side only. */
export async function recordReadingAttempt(
  userId: string,
  passageId: string,
  answers: string[],
  mode: ReadingMode,
): Promise<ReadingScoreResult & { attemptId: string; countsToRecord: boolean }> {
  const passage = (await db.select({ id: readingPassages.id }).from(readingPassages).where(eq(readingPassages.id, passageId)).limit(1))[0];
  if (!passage) throw notFound("找不到這篇閱讀文章");
  const rows = await db
    .select()
    .from(readingQuestions)
    .where(eq(readingQuestions.passageId, passageId))
    .orderBy(asc(readingQuestions.qIndex));
  const result = scoreReadingAnswers(
    rows.map((q) => ({ qIndex: q.qIndex, answer: q.answer, explanation: q.explanation })),
    answers,
  );
  // Relaxed attempts ARE recorded (needed for the daily goal / daily task)
  // but never count as official record: countsToRecord is false for
  // training + relaxed, true only for exam (LISTENING_MODE_META).
  const countsToRecord = LISTENING_MODE_META[mode].countsToRecord;
  const attempt = (
    await db
      .insert(readingAttempts)
      .values({ userId, passageId, score: result.score, total: result.total, answers, mode })
      .returning({ id: readingAttempts.id })
  )[0];
  return { ...result, attemptId: attempt.id, countsToRecord };
}

/** A story's quiz questions (options only — NO answers/explanations). Empty when the story has no quiz rows. */
export async function getVoaQuiz(storyId: string): Promise<PublicQuestion[]> {
  const rows = await db
    .select()
    .from(voaQuizQuestions)
    .where(eq(voaQuizQuestions.storyId, storyId))
    .orderBy(asc(voaQuizQuestions.qIndex));
  return rows.map((q) => ({ qIndex: q.qIndex, question: q.question, options: q.options ?? [] }));
}

/** Instant feedback for ONE VOA quiz answer. No quota, no attempt row. */
export async function checkVoaQuizAnswer(
  storyId: string,
  qIndex: number,
  answer: string,
): Promise<{ correct: boolean; correctAnswer: string; explanation: string }> {
  const row = (
    await db
      .select()
      .from(voaQuizQuestions)
      .where(and(eq(voaQuizQuestions.storyId, storyId), eq(voaQuizQuestions.qIndex, qIndex)))
      .limit(1)
  )[0];
  if (!row) throw notFound("找不到這道測驗題目");
  const given = answer.trim();
  return { correct: given.length > 0 && given === row.answer.trim(), correctAnswer: row.answer, explanation: row.explanation };
}

/**
 * Score a finished VOA quiz. When every quiz question has been answered,
 * the quiz counts toward the daily goal: today's VOA daily task is bumped
 * exactly once — the guard below skips the bump when today's voa_daily
 * progress already reached its target (e.g. the user already pressed
 * 「完成今日聽力」), so listening-only and quiz completions never double-count.
 */
export async function submitVoaQuiz(
  userId: string,
  storyId: string,
  answers: string[],
): Promise<ReadingScoreResult & { voaCompleted: boolean }> {
  const rows = await db
    .select()
    .from(voaQuizQuestions)
    .where(eq(voaQuizQuestions.storyId, storyId))
    .orderBy(asc(voaQuizQuestions.qIndex));
  if (rows.length === 0) throw notFound("這篇 VOA 故事目前沒有測驗題目");
  const result = scoreReadingAnswers(
    rows.map((q) => ({ qIndex: q.qIndex, answer: q.answer, explanation: q.explanation })),
    answers,
  );
  const allAnswered = rows.every((q) => String(answers[q.qIndex] ?? "").trim().length > 0);
  let voaCompleted = false;
  if (allAnswered) {
    const today = todayStr();
    const task = (
      await db
        .select({ progress: dailyTasks.progress, target: dailyTasks.target })
        .from(dailyTasks)
        .where(and(eq(dailyTasks.userId, userId), eq(dailyTasks.taskDate, today), eq(dailyTasks.code, "voa_daily")))
        .limit(1)
    )[0];
    if (!task || task.progress < task.target) {
      await recordVoaCompletion(userId, storyId);
      voaCompleted = true;
    } else {
      // Already completed today (e.g. via 「完成今日聽力」) — the quiz
      // still counts as done for the goal, without a second bump.
      voaCompleted = true;
    }
  }
  return { ...result, voaCompleted };
}
