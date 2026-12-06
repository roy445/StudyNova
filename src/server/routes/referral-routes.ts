import { getReferralRewards, getReferralSummary, normalizeReferralCode, resolveReferralCode } from "../referrals";
import { route, type RouteDef } from "../router";
import { badRequest } from "../core";

export const routes: RouteDef[] = [
  route({
    method: "GET",
    path: "/referrals/resolve",
    auth: "none",
    rate: { limit: 30, windowSec: 3600 },
    handler: async (ctx) => {
      const code = normalizeReferralCode(ctx.query.get("code") ?? "");
      if (!code) throw badRequest("請提供邀請碼");
      const [resolved, rewards] = await Promise.all([resolveReferralCode(code), getReferralRewards()]);
      if (!resolved) return { valid: false, inviterDisplayName: null as string | null, inviteeNova: rewards.inviteeNova };
      return { valid: true, inviterDisplayName: resolved.inviterDisplayName, inviteeNova: rewards.inviteeNova };
    },
  }),

  route({
    method: "GET",
    path: "/referrals/mine",
    auth: "user",
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const summary = await getReferralSummary(user.userId);
      return { ...summary, userId: user.userId };
    },
  }),
];
