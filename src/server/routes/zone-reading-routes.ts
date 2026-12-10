import { z } from "zod";
import { and, desc, eq, sql } from "drizzle-orm";
import { db } from "@/db";
import { LISTENING_MODE_META } from "@/lib/listening-sync";
import { consumeFeature } from "../economy";
import {
  checkSingleReadingAnswer,
  checkVoaQuizAnswer,
  getReadingPassage,
  getVoaQuiz,
  listReadingPassages,
  readingAttempts,
  readingPassages,
  recordReadingAttempt,
  submitVoaQuiz,
  type ReadingMode,
  type ReadingZone,
} from "../reading";
import { route, type RouteDef } from "../router";
import { fail, notFound } from "../core";

const zoneParam = z.enum(["ielts", "toeic"]);
const categoryParam = z.enum(["academic", "general", "workplace", "business", "grammar", "reading-test", "civics"]);

function featureForZone(zone: ReadingZone): string {
  return zone === "ielts" ? "ielts_reading" : "toeic_reading";
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/reading/passages",
    auth: "admin",
    handler: async (ctx) => {
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      const categoryRaw = ctx.query.get("category");
      let category: string | undefined;
      if (categoryRaw !== null) {
        const parsed = categoryParam.safeParse(categoryRaw);
        if (!parsed.success) throw fail("REQ_VALIDATION", { message: "category 必須是 academic、general、workplace、business、grammar、reading-test 或 civics" });
        category = parsed.data;
      }
      const passages = await listReadingPassages(zone.data, category);
      return { passages };
    },
  }),
  route({
    method: "GET",
    path: "/reading/passages/:id",
    auth: "admin",
    handler: async (ctx) => {
      const passage = await getReadingPassage(ctx.params.id);
      return { passage };
    },
  }),
  route({
    method: "POST",
    path: "/reading/passages/:id/submit",
    auth: "admin",
    rate: { limit: 60, windowSec: 3600, key: "reading-submit" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          answers: z.array(z.string().max(500)).max(100),
          // "practice" is the old mode name: accepted for backward compat,
          // stored as "training". New clients send training | exam | relaxed.
          mode: z.enum(["training", "exam", "relaxed", "practice"]).default("training"),
        }),
      );
      const mode: ReadingMode = body.mode === "practice" ? "training" : body.mode;
      // Load first (404 before any quota is consumed), then consume one unit
      // of the zone's reading feature — training/exam only. Relaxed is
      // free: LISTENING_MODE_META.relaxed.consumesQuota is false, so no
      // quota is ever spent on a relaxed attempt.
      const passage = await getReadingPassage(ctx.params.id);
      const zone = zoneParam.safeParse(passage.zone);
      if (!zone.success) throw notFound("找不到這篇閱讀文章");
      if (LISTENING_MODE_META[mode].consumesQuota) {
        await consumeFeature(user.userId, featureForZone(zone.data), 1, `reading:${user.userId}:${passage.id}:${Date.now()}`);
      }
      const result = await recordReadingAttempt(user.userId, passage.id, body.answers, mode);
      return { score: result.score, total: result.total, results: result.results, attemptId: result.attemptId };
    },
  }),
  route({
    method: "POST",
    path: "/reading/passages/:id/check",
    auth: "admin",
    rate: { limit: 60, windowSec: 3600, key: "reading-check" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          qIndex: z.number().int().min(0).max(100),
          answer: z.string().max(500),
          mode: z.enum(["training", "exam", "relaxed", "practice"]),
        }),
      );
      // Training-only immediate feedback: exam hides answers until submit
      // and relaxed has no score pressure, so any other mode is a 400.
      if (body.mode !== "training") throw fail("REQ_VALIDATION", { message: "即時批改只適用於訓練模式" });
      const result = await checkSingleReadingAnswer(user.userId, ctx.params.id, body.qIndex, body.answer);
      return { correct: result.correct, correctAnswer: result.correctAnswer, explanation: result.explanation };
    },
  }),
  route({
    method: "GET",
    path: "/reading/history",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      const attempts = await db
        .select({
          id: readingAttempts.id,
          passageId: readingAttempts.passageId,
          passageTitle: readingPassages.title,
          category: readingPassages.category,
          score: readingAttempts.score,
          total: readingAttempts.total,
          mode: readingAttempts.mode,
          createdAt: readingAttempts.createdAt,
        })
        .from(readingAttempts)
        .innerJoin(readingPassages, eq(readingAttempts.passageId, readingPassages.id))
        .where(and(eq(readingAttempts.userId, user.userId), eq(readingPassages.zone, zone.data)))
        .orderBy(desc(readingAttempts.createdAt))
        .limit(50);
      // Distinct Taipei calendar dates with at least one attempt in this
      // zone (for the client-side streak; capped — streaks break at the
      // first gap, so 400 days of history is far more than enough).
      const dateRows = await db
        .select({ day: sql<string>`to_char(${readingAttempts.createdAt} AT TIME ZONE 'Asia/Taipei', 'YYYY-MM-DD')` })
        .from(readingAttempts)
        .innerJoin(readingPassages, eq(readingAttempts.passageId, readingPassages.id))
        .where(and(eq(readingAttempts.userId, user.userId), eq(readingPassages.zone, zone.data)))
        .groupBy(sql`to_char(${readingAttempts.createdAt} AT TIME ZONE 'Asia/Taipei', 'YYYY-MM-DD')`)
        .orderBy(desc(sql`to_char(${readingAttempts.createdAt} AT TIME ZONE 'Asia/Taipei', 'YYYY-MM-DD')`))
        .limit(400);
      return {
        attempts: attempts.map((a) => ({
          id: a.id,
          passageId: a.passageId,
          passageTitle: a.passageTitle,
          category: a.category,
          score: a.score,
          total: a.total,
          mode: a.mode,
          createdAt: a.createdAt instanceof Date ? a.createdAt.toISOString() : String(a.createdAt),
        })),
        activeDates: dateRows.map((r) => r.day),
        // Official record = exam attempts only (LISTENING_MODE_META.exam
        // is the only mode with countsToRecord true). Training + relaxed
        // attempts stay in `attempts` but never count here.
        officialCount: attempts.filter((a) => a.mode === "exam").length,
      };
    },
  }),
  route({
    method: "GET",
    path: "/voa/:id/quiz",
    auth: "admin",
    handler: async (ctx) => {
      const questions = await getVoaQuiz(ctx.params.id);
      return { questions };
    },
  }),
  route({
    method: "POST",
    path: "/voa/:id/quiz/check",
    auth: "admin",
    rate: { limit: 60, windowSec: 3600, key: "voa-quiz-check" },
    handler: async (ctx) => {
      const body = await ctx.json(
        z.object({
          qIndex: z.number().int().min(0).max(100),
          answer: z.string().max(500),
        }),
      );
      const result = await checkVoaQuizAnswer(ctx.params.id, body.qIndex, body.answer);
      return { correct: result.correct, correctAnswer: result.correctAnswer, explanation: result.explanation };
    },
  }),
  route({
    method: "POST",
    path: "/voa/:id/quiz/submit",
    auth: "admin",
    rate: { limit: 60, windowSec: 3600, key: "voa-quiz-submit" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          answers: z.array(z.string().max(500)).max(100),
        }),
      );
      const result = await submitVoaQuiz(user.userId, ctx.params.id, body.answers);
      return { score: result.score, total: result.total, results: result.results, voaCompleted: result.voaCompleted };
    },
  }),
];
