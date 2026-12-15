import { z } from "zod";
import { and, asc, eq, sql } from "drizzle-orm";
import { db } from "@/db";
import { signGsatListeningAudioUrl } from "../audio-proxy";
import { directSignedAudioUrl } from "../direct-audio";
import { fail, notFound } from "../core";
import { listListeningSets, listeningAttempts, listeningQuestions, listeningSets, recordListeningAttempt, toClientQuestionIndex } from "../listening";
import { grantPaperCompletionReward } from "../question-bank-rewards";
import { route, type RouteDef } from "../router";

/**
 * GSAT listening practice (Wei 2026-12-13): the five CEEC listening
 * examples (listening_sets.zone = 'gsat'), student-facing.
 *
 * This is deliberately SEPARATE from the admin-only IELTS/TOEIC listening
 * routes (src/server/routes/listening-routes.ts, auth: admin): GSAT
 * listening is for every logged-in student, any grade, and it is FREE —
 * no feature quota is consumed (there is no gsat-listening feature; Wei
 * can add one later if he wants). Attempts are recorded as mode "exam"
 * (official record) via the shared recordListeningAttempt.
 *
 * Audio: one full-test mp3 per example, streamed through the signed
 * /api/audio/gsat-listening proxy (private Vercel Blob; the Blob URL never
 * reaches a client). Until Wei uploads an example's mp3 and runs the
 * UPDATE in its migration SQL, that example's audioUrl is NULL and the
 * detail response reports audioReady: false — the questions still work
 * and the UI says so honestly instead of showing a dead player.
 *
 * The no-going-back rule (Wei 2026-12-13: once a listening question is
 * answered it cannot be changed) is enforced in the practice UI, which is
 * forward-only; the server scores whatever answers are submitted.
 */

type GsatSetMeta = {
  example?: number;
  audioDurationSec?: number;
  audioFile?: string;
  gradeScale?: string;
};

type GsatQuestionMeta = {
  part?: string;
  type?: string;
  questionImage?: string;
  optionsSpoken?: boolean;
};

async function requireGsatSet(id: string) {
  const set = (await db.select().from(listeningSets).where(eq(listeningSets.id, id)).limit(1))[0];
  if (!set || set.zone !== "gsat") throw notFound("找不到這份聽力練習");
  return set;
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/gsat-listening/sets",
    auth: "user",
    handler: async () => {
      const sets = await listListeningSets("gsat");
      const rows = sets.length
        ? await db.select({ id: listeningSets.id, audioUrl: listeningSets.audioUrl, metadata: listeningSets.metadata }).from(listeningSets).where(eq(listeningSets.zone, "gsat"))
        : [];
      const byId = new Map(rows.map((row) => [row.id, row]));
      return {
        sets: sets.map((set) => {
          const row = byId.get(set.id);
          const meta = (row?.metadata ?? {}) as GsatSetMeta;
          return {
            ...set,
            example: typeof meta.example === "number" ? meta.example : null,
            audioDurationSec: typeof meta.audioDurationSec === "number" ? meta.audioDurationSec : null,
            audioReady: Boolean(row?.audioUrl),
            gradeScale: typeof meta.gradeScale === "string" ? meta.gradeScale : "",
          };
        }),
      };
    },
  }),
  route({
    method: "GET",
    path: "/gsat-listening/sets/:id",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const set = await requireGsatSet(ctx.params.id);
      const meta = (set.metadata ?? {}) as GsatSetMeta;
      const rows = await db.select().from(listeningQuestions).where(eq(listeningQuestions.setId, set.id)).orderBy(asc(listeningQuestions.qIndex));
      const questions = rows.map((row) => {
        const qmeta = (row.metadata ?? {}) as GsatQuestionMeta;
        return {
          qIndex: toClientQuestionIndex(row.qIndex),
          paperNumber: row.qIndex,
          part: typeof qmeta.part === "string" ? qmeta.part : "",
          type: qmeta.type === "multiple" ? "multiple" : "single",
          question: row.question,
          options: row.options ?? [],
          questionImage: typeof qmeta.questionImage === "string" ? qmeta.questionImage : null,
          optionsSpoken: qmeta.optionsSpoken === true,
        };
      });
      return {
        set: {
          id: set.id,
          zone: set.zone,
          part: set.part,
          title: set.title,
          script: set.script,
          difficulty: set.difficulty,
          example: typeof meta.example === "number" ? meta.example : null,
          audioDurationSec: typeof meta.audioDurationSec === "number" ? meta.audioDurationSec : null,
          audioReady: Boolean(set.audioUrl),
          // Direct short-lived signed Blob URL (65m, GET-only): audio bytes
          // bypass Functions/Fast Origin. Fallback to signed proxy if signing fails.
          audioUrl: set.audioUrl ? await directSignedAudioUrl(set.audioUrl).catch(() => null) ?? signGsatListeningAudioUrl(set.id, user.userId) : null,
          gradeScale: typeof meta.gradeScale === "string" ? meta.gradeScale : "",
          questions,
        },
      };
    },
  }),
  route({
    method: "POST",
    path: "/gsat-listening/sets/:id/submit",
    auth: "user",
    rate: { limit: 60, windowSec: 3600, key: "gsat-listening-submit" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ answers: z.array(z.string().max(500)).max(100) }));
      const set = await requireGsatSet(ctx.params.id);
      const meta = (set.metadata ?? {}) as GsatSetMeta;
      // No quota: GSAT listening practice is free (see header). Mode exam
      // so the attempt is the official record for this example.
      const priorRows = await db.select({ c: sql<number>`count(*)::int` }).from(listeningAttempts).where(and(eq(listeningAttempts.setId, set.id), eq(listeningAttempts.userId, user.userId)));
      const result = await recordListeningAttempt(user.userId, set.id, body.answers, "exam");
      const answered = body.answers.filter((a) => a.trim() !== "").length;
      const novaReward = await grantPaperCompletionReward({ userId: user.userId, paperTitle: set.title, answered, totalQuestions: result.total, percentage: result.total ? Math.round((result.score / result.total) * 100) : 0, priorCompletions: priorRows[0]?.c ?? 0, attemptKey: `listening:${result.attemptId}` }).catch(() => null);
      return {
        score: result.score,
        total: result.total,
        results: result.results,
        attemptId: result.attemptId,
        novaReward,
        gradeScale: typeof meta.gradeScale === "string" ? meta.gradeScale : "",
      };
    },
  }),
];
