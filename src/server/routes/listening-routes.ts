import { z } from "zod";
import { and, desc, eq, inArray, ne, sql } from "drizzle-orm";
import { db } from "@/db";
import { referrals, users } from "@/db/schema";
import { LISTENING_MODE_META } from "@/lib/listening-sync";
import { computeStreak, taipeiDateStr } from "@/lib/zone-progress";
import { consumeFeature } from "../economy";
import { checkSingleAnswer, getListeningSet, getVoaToday, listListeningSets, listeningAttempts, listeningQuestions, listeningSets, recordListeningAttempt, recordVoaCompletion, toClientQuestionIndex, type ListeningMode, type ListeningZone } from "../listening";
import { getZoneSharing, setZoneSharing } from "../zone-sharing";
import { route, type RouteDef } from "../router";
import { fail, notFound } from "../core";

const zoneParam = z.enum(["ielts", "toeic"]);
const partParam = z.enum(["1", "2", "3", "4"]);

function featureForZone(zone: ListeningZone): string {
  return zone === "ielts" ? "ielts_listening" : "toeic_listening";
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/listening/sets",
    auth: "admin",
    handler: async (ctx) => {
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      const partRaw = ctx.query.get("part");
      let part: string | undefined;
      if (partRaw !== null) {
        const parsed = partParam.safeParse(partRaw);
        if (!parsed.success) throw fail("REQ_VALIDATION", { message: "part 必須是 1、2、3 或 4" });
        part = parsed.data;
      }
      const sets = await listListeningSets(zone.data, part);
      return { sets };
    },
  }),
  route({
    method: "GET",
    path: "/listening/sets/:id",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const set = await getListeningSet(ctx.params.id, user.userId);
      return { set };
    },
  }),
  route({
    method: "POST",
    path: "/listening/sets/:id/submit",
    auth: "admin",
    rate: { limit: 60, windowSec: 3600, key: "listening-submit" },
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
      const mode: ListeningMode = body.mode === "practice" ? "training" : body.mode;
      // Load first (404 before any quota is consumed), then consume one unit
      // of the zone's listening feature — training/exam only. Relaxed is
      // free: LISTENING_MODE_META.relaxed.consumesQuota is false, so no
      // quota is ever spent on a relaxed attempt.
      const set = await getListeningSet(ctx.params.id, user.userId);
      const zone = zoneParam.safeParse(set.zone);
      if (!zone.success) throw notFound("找不到這份聽力練習");
      if (LISTENING_MODE_META[mode].consumesQuota) {
        await consumeFeature(user.userId, featureForZone(zone.data), 1, `listening:${user.userId}:${set.id}:${Date.now()}`);
      }
      const result = await recordListeningAttempt(user.userId, set.id, body.answers, mode);
      return { score: result.score, total: result.total, results: result.results, attemptId: result.attemptId };
    },
  }),
  route({
    method: "POST",
    path: "/listening/sets/:id/check",
    auth: "admin",
    rate: { limit: 60, windowSec: 3600, key: "listening-check" },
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
      const result = await checkSingleAnswer(user.userId, ctx.params.id, body.qIndex, body.answer);
      return { correct: result.correct, correctAnswer: result.correctAnswer, explanation: result.explanation };
    },
  }),
  route({
    method: "GET",
    path: "/listening/history",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      const attempts = await db
        .select({
          id: listeningAttempts.id,
          setId: listeningAttempts.setId,
          setTitle: listeningSets.title,
          part: listeningSets.part,
          score: listeningAttempts.score,
          total: listeningAttempts.total,
          mode: listeningAttempts.mode,
          createdAt: listeningAttempts.createdAt,
        })
        .from(listeningAttempts)
        .innerJoin(listeningSets, eq(listeningAttempts.setId, listeningSets.id))
        .where(and(eq(listeningAttempts.userId, user.userId), eq(listeningSets.zone, zone.data)))
        .orderBy(desc(listeningAttempts.createdAt))
        .limit(50);
      // Distinct Taipei calendar dates with at least one attempt in this
      // zone (for the client-side streak; capped — streaks break at the
      // first gap, so 400 days of history is far more than enough).
      const dateRows = await db
        .select({ day: sql<string>`to_char(${listeningAttempts.createdAt} AT TIME ZONE 'Asia/Taipei', 'YYYY-MM-DD')` })
        .from(listeningAttempts)
        .innerJoin(listeningSets, eq(listeningAttempts.setId, listeningSets.id))
        .where(and(eq(listeningAttempts.userId, user.userId), eq(listeningSets.zone, zone.data)))
        .groupBy(sql`to_char(${listeningAttempts.createdAt} AT TIME ZONE 'Asia/Taipei', 'YYYY-MM-DD')`)
        .orderBy(desc(sql`to_char(${listeningAttempts.createdAt} AT TIME ZONE 'Asia/Taipei', 'YYYY-MM-DD')`))
        .limit(400);
      return {
        attempts: attempts.map((a) => ({
          id: a.id,
          setId: a.setId,
          setTitle: a.setTitle,
          part: a.part,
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
        officialAvgPct: (() => {
          const official = attempts.filter((a) => a.mode === "exam" && a.total > 0);
          if (!official.length) return null;
          return Math.round((official.reduce((sum, a) => sum + a.score / a.total, 0) / official.length) * 100);
        })(),
      };
    },
  }),
  route({
    method: "GET",
    path: "/listening/wrong",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      const attempts = await db
        .select({
          id: listeningAttempts.id,
          setId: listeningAttempts.setId,
          setTitle: listeningSets.title,
          answers: listeningAttempts.answers,
          createdAt: listeningAttempts.createdAt,
        })
        .from(listeningAttempts)
        .innerJoin(listeningSets, eq(listeningAttempts.setId, listeningSets.id))
        // Relaxed attempts never enter the wrong-book
        // (LISTENING_MODE_META.relaxed.countsToWrongBook is false).
        .where(and(eq(listeningAttempts.userId, user.userId), eq(listeningSets.zone, zone.data), ne(listeningAttempts.mode, "relaxed")))
        .orderBy(desc(listeningAttempts.createdAt))
        .limit(50);
      const setIds = [...new Set(attempts.map((a) => a.setId))];
      const questions = setIds.length
        ? await db
            .select()
            .from(listeningQuestions)
            .where(inArray(listeningQuestions.setId, setIds))
        : [];
      const bySet = new Map<string, typeof questions>();
      for (const q of questions) {
        const list = bySet.get(q.setId) ?? [];
        list.push(q);
        bySet.set(q.setId, list);
      }
      const items: Array<{
        attemptId: string;
        setId: string;
        setTitle: string;
        qIndex: number;
        question: string;
        userAnswer: string;
        correctAnswer: string;
        explanation: string;
        attemptedAt: string;
      }> = [];
      for (const attempt of attempts) {
        const setQuestions = [...(bySet.get(attempt.setId) ?? [])].sort((a, b) => a.qIndex - b.qIndex);
        for (const q of setQuestions) {
          // answers[] is positional (0-based); DB q_index is 1-based.
          const given = String(attempt.answers[toClientQuestionIndex(q.qIndex)] ?? "").trim();
          if (given.length > 0 && given === q.answer.trim()) continue;
          items.push({
            attemptId: attempt.id,
            setId: attempt.setId,
            setTitle: attempt.setTitle,
            qIndex: toClientQuestionIndex(q.qIndex),
            question: q.question,
            userAnswer: given || "未作答",
            correctAnswer: q.answer,
            explanation: q.explanation,
            attemptedAt: attempt.createdAt instanceof Date ? attempt.createdAt.toISOString() : String(attempt.createdAt),
          });
          if (items.length >= 100) break;
        }
        if (items.length >= 100) break;
      }
      return { items, total: items.length };
    },
  }),
  route({
    method: "GET",
    path: "/listening/teammate",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      const friendId = z.string().uuid().safeParse(ctx.query.get("userId") ?? "");
      if (!friendId.success) throw fail("REQ_VALIDATION", { message: "userId 必須是有效的帳號 ID" });
      // Only a friend who joined via this user's referral link can be a
      // teammate (clicked-only rows do not count as joined).
      const referral = (
        await db
          .select({ status: referrals.status })
          .from(referrals)
          .where(and(eq(referrals.inviterId, user.userId), eq(referrals.inviteeId, friendId.data)))
          .limit(1)
      )[0];
      if (!referral || referral.status === "clicked") {
        return { shared: false, reason: "not_referred", displayName: null as string | null, attempts: 0, avgPct: null as number | null, best: null as { score: number; total: number } | null, streak: 0, recent: [] };
      }
      // The friend's own consent gates everything: default OFF.
      const sharing = await getZoneSharing(friendId.data);
      if (!sharing.shareProgress) {
        return { shared: false, reason: "not_shared", displayName: null as string | null, attempts: 0, avgPct: null as number | null, best: null as { score: number; total: number } | null, streak: 0, recent: [] };
      }
      const friend = (await db.select({ displayName: users.displayName }).from(users).where(eq(users.userId, friendId.data)).limit(1))[0];
      // Teammate aggregates count EXAM attempts only: only exam scores are
      // official record (LISTENING_MODE_META.exam.countsToRecord). Training
      // and relaxed attempts never affect a teammate's stats.
      const rows = await db
        .select({
          id: listeningAttempts.id,
          setTitle: listeningSets.title,
          score: listeningAttempts.score,
          total: listeningAttempts.total,
          createdAt: listeningAttempts.createdAt,
        })
        .from(listeningAttempts)
        .innerJoin(listeningSets, eq(listeningAttempts.setId, listeningSets.id))
        .where(and(eq(listeningAttempts.userId, friendId.data), eq(listeningSets.zone, zone.data), eq(listeningAttempts.mode, "exam")))
        .orderBy(desc(listeningAttempts.createdAt))
        .limit(200);
      const answered = rows.filter((r) => r.total > 0);
      const avgPct = answered.length ? Math.round((answered.reduce((sum, r) => sum + r.score / r.total, 0) / answered.length) * 100) : null;
      const bestRow = [...answered].sort((a, b) => b.score / b.total - a.score / a.total)[0] ?? null;
      const activeDates = [...new Set(rows.map((r) => taipeiDateStr(r.createdAt instanceof Date ? r.createdAt : new Date(r.createdAt))))];
      return {
        shared: true,
        reason: null as string | null,
        displayName: friend?.displayName ?? "好友",
        attempts: rows.length,
        avgPct,
        best: bestRow ? { score: bestRow.score, total: bestRow.total } : null,
        streak: computeStreak(activeDates),
        recent: rows.slice(0, 5).map((r) => ({
          id: r.id,
          setTitle: r.setTitle,
          score: r.score,
          total: r.total,
          createdAt: r.createdAt instanceof Date ? r.createdAt.toISOString() : String(r.createdAt),
        })),
      };
    },
  }),
  route({
    method: "GET",
    path: "/zone-sharing",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      return getZoneSharing(user.userId);
    },
  }),
  route({
    method: "PATCH",
    path: "/zone-sharing",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ shareProgress: z.boolean() }));
      return setZoneSharing(user.userId, body.shareProgress);
    },
  }),
  route({
    method: "GET",
    path: "/voa/today",
    auth: "admin",
    handler: async () => {
      const story = await getVoaToday();
      return { story };
    },
  }),
  route({
    method: "POST",
    path: "/voa/:id/complete",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const result = await recordVoaCompletion(user.userId, ctx.params.id);
      return result;
    },
  }),
];
