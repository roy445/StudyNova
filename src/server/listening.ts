import { and, asc, eq, sql } from "drizzle-orm";
import { date, index, integer, jsonb, pgTable, text, timestamp, uniqueIndex, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { users } from "@/db/schema";
import { LISTENING_MODE_META, splitScriptIntoSegments, type ListeningMode, type ListeningSegment } from "@/lib/listening-sync";
import { notFound } from "./core";
import { progressDailyTask } from "./economy";
import { signListeningAudioUrl } from "./audio-proxy";

export type { ListeningMode } from "@/lib/listening-sync";

/**
 * Listening zones (Phase 1: IELTS + TOEIC) + VOA daily listening.
 *
 * Drizzle definitions live HERE (learning-paths / referrals precedent);
 * drizzle/0147_listening_zones.sql is the source of truth for live.
 * The users PK column is "id" (users.userId maps to it) — never "user_id".
 */

const idCol = () => uuid("id").primaryKey().defaultRandom();
const createdCol = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();
const updatedCol = () => timestamp("updated_at", { withTimezone: true }).notNull().defaultNow();

/**
 * A segment as stored in listening_sets.segments (drizzle/0156): the
 * shared ListeningSegment shape plus an optional storage object id.
 * `audioUrl` / `audioObjectId` are server-side only — never serialized
 * to a client (getListeningSet replaces them with a proxy URL).
 */
export type StoredListeningSegment = ListeningSegment & { audioObjectId?: string | null };

/** Loose shape check for a stored segment: numeric qIndex/startSec/endSec. */
export function isValidStoredSegment(value: unknown): value is StoredListeningSegment {
  if (!value || typeof value !== "object") return false;
  const s = value as Record<string, unknown>;
  return typeof s.qIndex === "number" && typeof s.startSec === "number" && typeof s.endSec === "number";
}

export const listeningSets = pgTable(
  "listening_sets",
  {
    id: idCol(),
    zone: text("zone").notNull(), // 'ielts' | 'toeic'
    part: text("part").notNull(), // '1' | '2' | '3' | '4'
    title: text("title").notNull(),
    script: text("script").notNull(),
    audioUrl: text("audio_url"),
    difficulty: text("difficulty").notNull().default("normal"),
    sortOrder: integer("sort_order").notNull().default(0),
    // Measured per-question segments (drizzle/0156_listening_segments.sql).
    // NULL = estimate from the script at read time (see getListeningSet).
    // Stored audioUrl / audioObjectId are server-side only — clients only
    // ever receive short-lived /api/audio/listening proxy URLs.
    segments: jsonb("segments").$type<StoredListeningSegment[] | null>(),
    // GSAT listening (drizzle/0202): { example, audioDurationSec, audioFile,
    // gradeScale } — the key's 等級說明, transcribed verbatim. {} for IELTS/TOEIC.
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: createdCol(),
    updatedAt: updatedCol(),
  },
  (t) => [uniqueIndex("listening_sets_zone_part_order_uq").on(t.zone, t.part, t.sortOrder)],
);

export const listeningQuestions = pgTable(
  "listening_questions",
  {
    id: idCol(),
    setId: uuid("set_id")
      .notNull()
      .references(() => listeningSets.id, { onDelete: "cascade" }),
    qIndex: integer("q_index").notNull(),
    question: text("question").notNull(),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: text("answer").notNull(),
    explanation: text("explanation").notNull().default(""),
    // GSAT listening (drizzle/0202): { part, type, questionImage } — the
    // paper's section, single | multiple (pick-2), and the public picture
    // filename for picture questions. {} for IELTS/TOEIC.
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
  },
  (t) => [
    uniqueIndex("listening_questions_set_q_uq").on(t.setId, t.qIndex),
    index("listening_questions_set_idx").on(t.setId),
  ],
);

export const listeningAttempts = pgTable(
  "listening_attempts",
  {
    id: idCol(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.userId, { onDelete: "cascade" }),
    setId: uuid("set_id")
      .notNull()
      .references(() => listeningSets.id, { onDelete: "cascade" }),
    score: integer("score").notNull(),
    total: integer("total").notNull(),
    answers: jsonb("answers").$type<string[]>().notNull().default([]),
    mode: text("mode").notNull().default("practice"), // 'training' | 'exam' | 'relaxed' (old rows keep 'practice')
    createdAt: createdCol(),
  },
  (t) => [index("listening_attempts_user_idx").on(t.userId, t.createdAt)],
);

export const voaStories = pgTable("voa_stories", {
  id: idCol(),
  title: text("title").notNull(),
  audioUrl: text("audio_url").notNull(),
  transcript: text("transcript").notNull(),
  level: text("level").notNull().default("intermediate"),
  sourceUrl: text("source_url").notNull().default(""),
  publishedDate: date("published_date"),
  sortOrder: integer("sort_order").notNull().default(0),
  createdAt: createdCol(),
});

export type ListeningZone = "ielts" | "toeic" | "gsat";

export type ListeningQuestionInput = { qIndex: number; answer: string; explanation: string };
export type ListeningScoreResult = {
  score: number;
  total: number;
  results: Array<{ qIndex: number; correct: boolean; correctAnswer: string; explanation: string }>;
};

/**
 * Boundary convention for listening question indexes.
 *
 * The database stores listening_questions.q_index 1-BASED
 * (drizzle/0148 + 0149 seed q_index 1..N per set), while the segments in
 * listening_sets.segments and everything the client sees (PublicQuestion,
 * check/submit payloads, mistake-book items) is 0-BASED. Convert at this
 * boundary only — never change the DB, and never let a raw DB q_index
 * leak to a client, or every displayed number lands one too high and the
 * playing highlight/timer match the wrong card.
 */
export const toClientQuestionIndex = (dbQIndex: number): number => dbQIndex - 1;
export const toDbQuestionIndex = (clientQIndex: number): number => clientQIndex + 1;

/**
 * Pure scoring: compares each submitted answer (trimmed) to the key.
 * `questions` use 0-BASED client indexes and `answers` is the positional
 * array the client submits (answers[i] is question i's answer).
 */
export function scoreListeningAnswers(
  questions: ListeningQuestionInput[],
  answers: string[],
): ListeningScoreResult {
  const ordered = [...questions].sort((a, b) => a.qIndex - b.qIndex);
  const results = ordered.map((q) => {
    const given = String(answers[q.qIndex] ?? "").trim();
    const correct = given.length > 0 && given === q.answer.trim();
    return { qIndex: q.qIndex, correct, correctAnswer: q.answer, explanation: q.explanation };
  });
  return { score: results.filter((r) => r.correct).length, total: ordered.length, results };
}

/** 1-based day of year, computed in UTC so it is timezone-independent. */
export function dayOfYear(date: Date): number {
  const start = Date.UTC(date.getUTCFullYear(), 0, 1);
  return Math.floor((Date.UTC(date.getUTCFullYear(), date.getUTCMonth(), date.getUTCDate()) - start) / 86_400_000) + 1;
}

/** Deterministic VOA rotation: which story index a date maps to. -1 when empty. */
export function voaStoryIndexForDate(date: Date, count: number): number {
  if (count <= 0) return -1;
  return (dayOfYear(date) - 1) % count;
}

/** List sets for a zone (optionally one part), with question counts. No script, no answers. */
export async function listListeningSets(zone: ListeningZone, part?: string) {
  const where = part ? sql`${listeningSets.zone} = ${zone} AND ${listeningSets.part} = ${part}` : sql`${listeningSets.zone} = ${zone}`;
  const sets = await db
    .select()
    .from(listeningSets)
    .where(where)
    .orderBy(asc(listeningSets.sortOrder), asc(listeningSets.createdAt));
  const counts = sets.length
    ? await db
        .select({ setId: listeningQuestions.setId, count: sql<number>`count(*)::int` })
        .from(listeningQuestions)
        .groupBy(listeningQuestions.setId)
    : [];
  const bySet = new Map(counts.map((c) => [c.setId, c.count]));
  return sets.map((s) => ({
    id: s.id,
    zone: s.zone,
    part: s.part,
    title: s.title,
    difficulty: s.difficulty,
    questionCount: bySet.get(s.id) ?? 0,
  }));
}

type PublicQuestion = { qIndex: number; question: string; options: string[] };

export type ListeningSetDetail = {
  id: string;
  zone: string;
  part: string;
  title: string;
  script: string;
  difficulty: string;
  questions: PublicQuestion[];
  segments: ListeningSegment[];
  /** True when the segment timeline was estimated from the script. */
  segmentsEstimated: boolean;
};

/**
 * One set with script + questions (options only — NO answers/explanations)
 * + per-question segments.
 *
 * - DB segments are used when listening_sets.segments is a valid array
 *   covering every question (one segment per qIndex, in order); otherwise
 *   segments are estimated from the script with splitScriptIntoSegments
 *   and segmentsEstimated is true.
 * - Each segment's audioUrl is a SHORT-LIVED PROXY URL for this viewer
 *   (or null when the segment has no stored audio). The set's top-level
 *   raw audioUrl is NEVER returned — no Blob/S3 URL ever leaks to clients.
 */
export async function getListeningSet(id: string, viewerId: string): Promise<ListeningSetDetail> {
  const set = (await db.select().from(listeningSets).where(eq(listeningSets.id, id)).limit(1))[0];
  if (!set) throw notFound("找不到這份聽力練習");
  const rows = await db
    .select()
    .from(listeningQuestions)
    .where(eq(listeningQuestions.setId, set.id))
    .orderBy(asc(listeningQuestions.qIndex));
  // DB q_index is 1-based; the client API is 0-based (see boundary note).
  const questions: PublicQuestion[] = rows.map((q) => ({ qIndex: toClientQuestionIndex(q.qIndex), question: q.question, options: q.options ?? [] }));
  const questionCount = rows.length;
  const stored = Array.isArray(set.segments) ? set.segments.filter(isValidStoredSegment) : [];
  // Stored segments only count when they cover every question exactly once
  // (a partial/ragged timeline is treated as invalid and re-estimated).
  const storedComplete =
    stored.length === questionCount && questionCount > 0 && stored.every((s, i) => s.qIndex === i);
  let segments: ListeningSegment[];
  let segmentsEstimated: boolean;
  if (storedComplete) {
    segments = stored.map((s) => ({
      qIndex: s.qIndex,
      text: typeof s.text === "string" ? s.text : "",
      startSec: s.startSec,
      endSec: s.endSec,
      // Stored audio (Blob URL or storage object id) becomes a proxy URL
      // bound to this viewer; no stored audio means browser TTS fallback.
      audioUrl: s.audioUrl || s.audioObjectId ? signListeningAudioUrl(set.id, s.qIndex, viewerId) : null,
      estimated: s.estimated === true,
    }));
    segmentsEstimated = segments.every((s) => s.estimated);
  } else {
    segments = splitScriptIntoSegments(set.script, questionCount);
    segmentsEstimated = true;
  }
  return {
    id: set.id,
    zone: set.zone,
    part: set.part,
    title: set.title,
    script: set.script,
    difficulty: set.difficulty,
    questions,
    segments,
    segmentsEstimated,
  };
}

/** Raw stored segment (server-only): the audio proxy resolves real audio from this. */
export async function getStoredListeningSegment(setId: string, qIndex: number): Promise<StoredListeningSegment | null> {
  const set = (await db.select({ segments: listeningSets.segments }).from(listeningSets).where(eq(listeningSets.id, setId)).limit(1))[0];
  if (!set || !Array.isArray(set.segments)) return null;
  return set.segments.find((s) => isValidStoredSegment(s) && s.qIndex === qIndex) ?? null;
}

/**
 * Training-only immediate feedback: check ONE answer against the key
 * loaded server-side. No quota, no attempt row.
 */
export async function checkSingleAnswer(
  userId: string,
  setId: string,
  // 0-based client index (see boundary note): add 1 back for the DB query.
  qIndex: number,
  answer: string,
): Promise<{ correct: boolean; correctAnswer: string; explanation: string }> {
  // userId is accepted so the route can pass the caller through (future
  // audit / abuse scoping); the check itself needs no per-user state.
  void userId;
  const row = (
    await db
      .select()
      .from(listeningQuestions)
      .where(and(eq(listeningQuestions.setId, setId), eq(listeningQuestions.qIndex, toDbQuestionIndex(qIndex))))
      .limit(1)
  )[0];
  if (!row) throw notFound("找不到這道題目");
  const given = answer.trim();
  return { correct: given.length > 0 && given === row.answer.trim(), correctAnswer: row.answer, explanation: row.explanation };
}

/** Score + persist one attempt. Loads the answer key server-side only. */
export async function recordListeningAttempt(
  userId: string,
  setId: string,
  answers: string[],
  mode: ListeningMode,
): Promise<ListeningScoreResult & { attemptId: string; countsToRecord: boolean }> {
  const set = (await db.select({ id: listeningSets.id }).from(listeningSets).where(eq(listeningSets.id, setId)).limit(1))[0];
  if (!set) throw notFound("找不到這份聽力練習");
  const rows = await db
    .select()
    .from(listeningQuestions)
    .where(eq(listeningQuestions.setId, setId))
    .orderBy(asc(listeningQuestions.qIndex));
  const result = scoreListeningAnswers(
    rows.map((q) => ({ qIndex: toClientQuestionIndex(q.qIndex), answer: q.answer, explanation: q.explanation })),
    answers,
  );
  // Relaxed attempts ARE recorded (needed for the daily goal / daily task)
  // but never count as official record: countsToRecord is false for
  // training + relaxed, true only for exam (LISTENING_MODE_META).
  const countsToRecord = LISTENING_MODE_META[mode].countsToRecord;
  const attempt = (
    await db
      .insert(listeningAttempts)
      .values({ userId, setId, score: result.score, total: result.total, answers, mode })
      .returning({ id: listeningAttempts.id })
  )[0];
  return { ...result, attemptId: attempt.id, countsToRecord };
}

/** Today's VOA story: deterministic rotation over sort_order by day of year. Null when no stories exist. */
export async function getVoaToday(date = new Date()) {
  const stories = await db
    .select()
    .from(voaStories)
    .orderBy(asc(voaStories.sortOrder), asc(voaStories.createdAt));
  const index = voaStoryIndexForDate(date, stories.length);
  if (index < 0) return null;
  const story = stories[index];
  return {
    id: story.id,
    title: story.title,
    audioUrl: story.audioUrl,
    transcript: story.transcript,
    level: story.level,
    sourceUrl: story.sourceUrl,
  };
}

/** Mark today's VOA as done: bumps the existing daily task (no reimplementation). */
export async function recordVoaCompletion(userId: string, storyId: string) {
  const story = (await db.select({ id: voaStories.id }).from(voaStories).where(eq(voaStories.id, storyId)).limit(1))[0];
  if (!story) throw notFound("找不到這則 VOA 聽力");
  await progressDailyTask(userId, "voa_daily", 1);
  return { completed: true };
}
