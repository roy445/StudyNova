/**
 * Speaking Practice routes.
 *
 * Admin-only (Wei 2026-12-12: IELTS / TOEIC hidden — the speaking API is
 * admin-only like every other zone API; the only caller is the
 * SpeakingPractice component inside the admin-gated zone pages, so no
 * student-facing surface uses these endpoints).
 *
 * Two quota layers, enforced here and shown in the zone UI:
 * (1) TICKET — one ticket per session, deducted at start; re-entry with the
 *     same token inside the grace window does not re-deduct.
 * (2) AI USAGE — each conversation turn, handout and summary consumes the
 *     zone speaking feature via consumeFeature (see src/server/speaking.ts).
 */
import { z } from "zod";
import { speakingSessions } from "../speaking";
import {
  appendSpeakingTurn,
  claimDailySpeakingGrant,
  endSpeakingSession,
  featureForSpeakingZone,
  generateSpeakingHandout,
  generateSpeakingSummary,
  getSpeakingSession,
  getSpeakingStatus,
  getSpeakingTicketSettings,
  getTicketBalance,
  listSpeakingHistory,
  listSpeakingReviews,
  startOrReenterSpeakingSession,
  updateSpeakingTicketSettings,
} from "../speaking";
import { featureState } from "../economy";
import { route, type RouteDef } from "../router";
import { fail } from "../core";
import { taipeiDateStr } from "@/lib/zone-progress";

const zoneParam = z.enum(["ielts", "toeic"]);

function publicSession(session: typeof speakingSessions.$inferSelect) {
  return {
    id: session.id,
    zone: session.zone,
    topic: session.topic,
    stage: session.stage,
    status: session.status,
    token: session.token,
    startedAt: session.startedAt,
    endsAt: session.endsAt,
    transcript: session.transcript,
    handout: session.handout,
    summary: session.summary,
  };
}

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/speaking/status",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      return getSpeakingStatus(user.userId, zone.data);
    },
  }),
  route({
    method: "GET",
    path: "/speaking/tickets",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const balance = await getTicketBalance(user.userId);
      return { tickets: balance, settings: await getSpeakingTicketSettings() };
    },
  }),
  route({
    method: "POST",
    path: "/speaking/tickets/claim-daily",
    auth: "admin",
    rate: { limit: 10, windowSec: 3600, key: "speaking-claim-daily" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      return claimDailySpeakingGrant(user.userId, taipeiDateStr(new Date()));
    },
  }),
  route({
    method: "POST",
    path: "/speaking/sessions",
    auth: "admin",
    rate: { limit: 30, windowSec: 3600, key: "speaking-start" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          zone: zoneParam,
          topic: z.string().trim().min(2).max(200),
          reenterSessionId: z.string().uuid().optional(),
          presentedToken: z.string().max(200).optional(),
        }),
      );
      const result = await startOrReenterSpeakingSession({
        userId: user.userId,
        zone: body.zone,
        topic: body.topic,
        reenterSessionId: body.reenterSessionId,
        presentedToken: body.presentedToken,
      });
      return { reentered: result.reentered, session: publicSession(result.session) };
    },
  }),
  route({
    method: "GET",
    path: "/speaking/sessions/:id",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const session = await getSpeakingSession(user.userId, ctx.params.id);
      return { session: publicSession(session) };
    },
  }),
  route({
    method: "POST",
    path: "/speaking/sessions/:id/turn",
    auth: "admin",
    rate: { limit: 120, windowSec: 3600, key: "speaking-turn" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ text: z.string().trim().min(1).max(2000) }));
      return appendSpeakingTurn({ userId: user.userId, sessionId: ctx.params.id, userText: body.text });
    },
  }),
  route({
    method: "POST",
    path: "/speaking/sessions/:id/handout",
    auth: "admin",
    rate: { limit: 10, windowSec: 3600, key: "speaking-handout" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      return { handout: await generateSpeakingHandout({ userId: user.userId, sessionId: ctx.params.id }) };
    },
  }),
  route({
    method: "POST",
    path: "/speaking/sessions/:id/end",
    auth: "admin",
    rate: { limit: 10, windowSec: 3600, key: "speaking-end" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      return { summary: await endSpeakingSession(user.userId, ctx.params.id) };
    },
  }),
  route({
    method: "GET",
    path: "/speaking/sessions/:id/summary",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const session = await getSpeakingSession(user.userId, ctx.params.id);
      if (!session.summary) {
        return { summary: await generateSpeakingSummary({ userId: user.userId, sessionId: ctx.params.id }) };
      }
      return { summary: session.summary };
    },
  }),
  route({
    method: "GET",
    path: "/speaking/history",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const zoneRaw = ctx.query.get("zone");
      const zone = zoneRaw ? zoneParam.safeParse(zoneRaw) : null;
      if (zoneRaw && !zone?.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      return { sessions: await listSpeakingHistory(user.userId, zone?.success ? zone.data : undefined) };
    },
  }),
  route({
    method: "GET",
    path: "/speaking/reviews",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      return { reviews: await listSpeakingReviews(user.userId) };
    },
  }),
  route({
    method: "GET",
    path: "/speaking/quota",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const zone = zoneParam.safeParse(ctx.query.get("zone"));
      if (!zone.success) throw fail("REQ_VALIDATION", { message: "zone 必須是 ielts 或 toeic" });
      const tickets = await getTicketBalance(user.userId);
      const quota = await featureState(user.userId, featureForSpeakingZone(zone.data));
      return { tickets, quota };
    },
  }),
  // Admin: ticket earning rules / session length / grace window.
  route({
    method: "GET",
    path: "/speaking/admin/settings",
    auth: "admin",
    handler: async () => ({ settings: await getSpeakingTicketSettings() }),
  }),
  route({
    method: "PUT",
    path: "/speaking/admin/settings",
    auth: "admin",
    handler: async (ctx) => {
      const body = await ctx.json(
        z.object({
          freeDailyGrant: z.number().int().min(0).max(10).optional(),
          proDailyGrant: z.number().int().min(0).max(10).optional(),
          streak7Bonus: z.number().int().min(0).max(20).optional(),
          inviteBonus: z.number().int().min(0).max(20).optional(),
          dailyTasksBonus: z.number().int().min(0).max(10).optional(),
          maxTicketsHeld: z.number().int().min(1).max(100).optional(),
          sessionMinutes: z.number().int().min(15).max(120).optional(),
          graceMinutes: z.number().int().min(0).max(60).optional(),
        }),
      );
      return { settings: await updateSpeakingTicketSettings(body) };
    },
  }),
];
