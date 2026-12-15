import { z } from "zod";
import { route, type RouteDef } from "../router";
import { claimExperience, getExperienceClaimStatus, recordCampaignOpen } from "../mailing-campaign";

/* 大改版全員信領取端點：
   - open：信中 1x1 追蹤圖（開信記錄，定義與限制見 lib/redesign-campaign）。
   - status：領取頁狀態，同時記錄點擊（到達領取頁才算）。
   - claim：登入後明確按下才發 30 天 PRO（冪等，每帳號一次）。 */

const PIXEL_GIF = Buffer.from("R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7", "base64");

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/campaigns/experience/open",
    auth: "none",
    rate: { limit: 600, windowSec: 3600, key: "campaign-open" },
    handler: async (ctx) => {
      try {
        await recordCampaignOpen(ctx.query.get("c") ?? "", ctx.query.get("r") ?? "", ctx.query.get("t") ?? "");
      } catch (error) {
        console.error("[campaign] open tracking failed", error);
      }
      return new Response(new Uint8Array(PIXEL_GIF) as unknown as BodyInit, {
        headers: { "content-type": "image/gif", "cache-control": "private, no-store, max-age=0" },
      });
    },
  }),
  route({
    method: "GET",
    path: "/campaigns/experience/status",
    auth: "optional",
    rate: { limit: 120, windowSec: 3600, key: "campaign-status" },
    handler: async (ctx) => {
      const status = await getExperienceClaimStatus({
        campaignId: ctx.query.get("c") ?? "",
        recipientId: ctx.query.get("r") ?? "",
        token: ctx.query.get("t") ?? "",
        userId: ctx.user?.userId ?? null,
      });
      return { ...status, loggedIn: Boolean(ctx.user) };
    },
  }),
  route({
    method: "POST",
    path: "/campaigns/experience/claim",
    auth: "user",
    rate: { limit: 12, windowSec: 3600, key: "campaign-claim" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ c: z.string().uuid(), r: z.string().uuid(), t: z.string().min(8).max(200) }));
      return claimExperience({ campaignId: body.c, recipientId: body.r, token: body.t, userId: user.userId });
    },
  }),
];
