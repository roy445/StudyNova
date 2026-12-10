import { z } from "zod";
import { route, type RouteDef } from "../router";
import { fail } from "../core";
import {
  ZONE_PK_ASYNC_LABEL,
  ZONE_PK_ASYNC_NOTE,
  createChallenge,
  getChallengeByRoomCode,
  getPkResult,
  joinChallenge,
  submitPkResult,
  type ZonePkMode,
} from "../zone-pk";

const zoneParam = z.enum(["ielts", "toeic"]);
// Friend invite is the ONLY PK mode (Wei 2026-12-07): random stranger
// matchmaking and bot PK were both removed.
const modeParam = z.enum(["friend"]);

/**
 * Zone PK routes — friend-invite async challenges only (see
 * src/server/zone-pk.ts for the scope + feasibility notes). Every
 * response carries the async label so no client can present this as
 * same-time play.
 * Registration: the integration agent adds
 *   import("./routes/zone-pk-routes"),
 * to the route-module list in src/server/router.ts (next to
 * listening-routes). Do NOT register here.
 */

export const routes: RouteDef[] = [
  route({
    method: "POST",
    path: "/zones/pk/challenge",
    auth: "admin",
    rate: { limit: 20, windowSec: 3600, key: "zone-pk-challenge" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(
        z.object({
          zone: zoneParam,
          setId: z.string().uuid(),
          mode: modeParam,
          friendCode: z.string().trim().max(12).optional(),
        }),
      );
      const { challenge, joined } = await createChallenge(body.zone, body.setId, body.mode as ZonePkMode, user.userId, {
        friendCode: body.friendCode,
      });
      return { challenge, joined, asyncLabel: ZONE_PK_ASYNC_LABEL, asyncNote: ZONE_PK_ASYNC_NOTE };
    },
  }),
  route({
    method: "POST",
    path: "/zones/pk/:id/join",
    auth: "admin",
    rate: { limit: 20, windowSec: 3600, key: "zone-pk-join" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const challenge = await joinChallenge(ctx.params.id, user.userId);
      return { challenge, asyncLabel: ZONE_PK_ASYNC_LABEL, asyncNote: ZONE_PK_ASYNC_NOTE };
    },
  }),
  route({
    method: "POST",
    path: "/zones/pk/:id/submit",
    auth: "admin",
    rate: { limit: 60, windowSec: 3600, key: "zone-pk-submit" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ attemptId: z.string().uuid() }));
      // The score is looked up server-side from listening_attempts via
      // attemptId — the client never sends a score.
      const challenge = await submitPkResult(ctx.params.id, user.userId, body.attemptId);
      return { challenge, asyncLabel: ZONE_PK_ASYNC_LABEL, asyncNote: ZONE_PK_ASYNC_NOTE };
    },
  }),
  route({
    method: "GET",
    path: "/zones/pk/:id",
    auth: "admin",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const challenge = await getPkResult(ctx.params.id, user.userId);
      return { challenge, asyncLabel: ZONE_PK_ASYNC_LABEL, asyncNote: ZONE_PK_ASYNC_NOTE };
    },
  }),
  route({
    method: "GET",
    path: "/zones/pk/rooms/:code",
    auth: "admin",
    handler: async (ctx) => {
      // Public pre-join lookup for a friend link (?room=CODE): only the
      // host name + challenge id, never scores.
      const room = await getChallengeByRoomCode(ctx.params.code);
      if (!room) throw fail("REQ_NOTHING_TO_REVIEW", { message: "找不到這個好友 PK 房號。" });
      return { room, asyncLabel: ZONE_PK_ASYNC_LABEL, asyncNote: ZONE_PK_ASYNC_NOTE };
    },
  }),
];
