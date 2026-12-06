import { desc, eq, inArray, sql } from "drizzle-orm";
import { alias } from "drizzle-orm/pg-core";
import { z } from "zod";
import { db } from "@/db";
import { membershipHistory, referralEvents, referrals, shareAnalytics, users } from "@/db/schema";
import { badRequest } from "../core";
import { userQuotaBonuses } from "../quota-bonus";
import {
  getReferralRewards,
  getReferralSummary,
  getReferralTiers,
  logShareEvent,
  normalizeReferralCode,
  referralCodes,
  REFERRAL_INVITER_REASON,
  REFERRAL_TIER_REASON_PREFIX,
  resolveReferralCode,
} from "../referrals";
import { route, type RouteDef } from "../router";

const inviterAlias = alias(users, "inviter");
const inviteeAlias = alias(users, "invitee");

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
      // Best-effort: someone opened this invite link. A logging failure
      // never breaks resolve.
      try {
        await logShareEvent({ userId: resolved.inviterId, action: "opened" });
      } catch {
        // Ignore — share analytics must never break the register flow.
      }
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

  route({
    method: "POST",
    path: "/referrals/share-event",
    auth: "user",
    rate: { limit: 30, windowSec: 3600, key: "referral-share-event" },
    handler: async (ctx) => {
      const user = ctx.requireUser();
      const body = await ctx.json(z.object({ action: z.enum(["copied", "shared"]), source: z.string().max(50).optional() }));
      await logShareEvent({ userId: user.userId, action: body.action, source: body.source });
      return { ok: true };
    },
  }),

  route({
    method: "GET",
    path: "/admin/referrals/analytics",
    auth: "admin",
    handler: async () => {
      const tiers = await getReferralTiers();
      const [codeRows, referralRows, shareRows, proRows, quotaRows, recentRows, eventRows] = await Promise.all([
        db.select({ c: sql<number>`count(*)::int` }).from(referralCodes),
        db.select().from(referrals),
        db
          .select({ eventType: shareAnalytics.eventType, c: sql<number>`count(*)::int` })
          .from(shareAnalytics)
          .groupBy(shareAnalytics.eventType),
        db
          .select({ days: membershipHistory.days })
          .from(membershipHistory)
          .where(
            sql`${membershipHistory.reason} = ${REFERRAL_INVITER_REASON} OR ${membershipHistory.reason} LIKE ${`${REFERRAL_TIER_REASON_PREFIX} %`}`,
          ),
        db
          .select({ c: sql<number>`count(*)::int`, total: sql<number>`coalesce(sum(${userQuotaBonuses.bonus}), 0)` })
          .from(userQuotaBonuses)
          .where(eq(userQuotaBonuses.source, "referral_tier")),
        db
          .select({
            id: referrals.id,
            inviterDisplayName: inviterAlias.displayName,
            inviteeDisplayName: inviteeAlias.displayName,
            status: referrals.status,
            rewardNova: referrals.rewardNova,
            createdAt: referrals.createdAt,
            rewardedAt: referrals.rewardedAt,
          })
          .from(referrals)
          .leftJoin(inviterAlias, eq(referrals.inviterId, inviterAlias.userId))
          .leftJoin(inviteeAlias, eq(referrals.inviteeId, inviteeAlias.userId))
          .orderBy(desc(referrals.createdAt))
          .limit(20),
        db.select().from(referralEvents).orderBy(desc(referralEvents.occurredAt)).limit(20),
      ]);

      const clicks = referralRows.filter((r) => r.status === "clicked").length;
      const registered = referralRows.filter((r) => r.status === "registered" || r.status === "rewarded").length;
      const rewarded = referralRows.filter((r) => r.status === "rewarded");
      const novaGranted = rewarded.reduce((sum, r) => sum + (r.rewardNova ?? 0), 0);
      const proDaysGranted = proRows.reduce((sum, r) => sum + (r.days ?? 0), 0);
      const shareCounts = new Map(shareRows.map((r) => [r.eventType, r.c]));
      const sharesCreated = shareCounts.get("shareCreated") ?? 0;
      const sharesCopied = shareCounts.get("shareCopied") ?? 0;
      const sharesOpened = shareCounts.get("shareOpened") ?? 0;

      // Per-tier breakdown: how many users have reached each tier.
      const rewardedByUser = new Map<string, number>();
      for (const r of rewarded) rewardedByUser.set(r.inviterId, (rewardedByUser.get(r.inviterId) ?? 0) + 1);
      const tierBreakdown = tiers.map((tier) => ({
        id: tier.id,
        friends: tier.friends,
        users: [...rewardedByUser.values()].filter((c) => c >= tier.friends).length,
      }));

      // Top inviters by rewarded referrals.
      const novaByUser = new Map<string, number>();
      for (const r of rewarded) novaByUser.set(r.inviterId, (novaByUser.get(r.inviterId) ?? 0) + (r.rewardNova ?? 0));
      const topIds = [...rewardedByUser.entries()]
        .map(([userId, rewardedCount]) => ({ userId, rewardedCount, novaEarned: novaByUser.get(userId) ?? 0 }))
        .sort((a, b) => b.rewardedCount - a.rewardedCount)
        .slice(0, 10);
      const topNames = new Map<string, string>();
      if (topIds.length > 0) {
        const nameRows = await db
          .select({ userId: users.userId, displayName: users.displayName })
          .from(users)
          .where(inArray(users.userId, topIds.map((t) => t.userId)));
        for (const row of nameRows) topNames.set(row.userId, row.displayName);
      }
      const topInviters = topIds.map((t) => ({ ...t, displayName: topNames.get(t.userId) ?? "使用者" }));

      return {
        codesIssued: codeRows[0]?.c ?? 0,
        clicks,
        shares: sharesCreated + sharesCopied,
        sharesCreated,
        sharesCopied,
        sharesOpened,
        registrations: registered,
        rewarded: rewarded.length,
        conversion: {
          clickToRegister: clicks > 0 ? Math.round((registered / clicks) * 1000) / 10 : 0,
          registerToReward: registered > 0 ? Math.round((rewarded.length / registered) * 1000) / 10 : 0,
        },
        rewards: {
          nova: novaGranted,
          proDays: proDaysGranted,
          quotaBonuses: { count: quotaRows[0]?.c ?? 0, totalDaily: quotaRows[0]?.total ?? 0 },
        },
        tiers: tierBreakdown,
        topInviters,
        recent: recentRows.map((r) => ({
          id: r.id,
          inviterDisplayName: r.inviterDisplayName ?? "使用者",
          inviteeDisplayName: r.inviteeDisplayName ?? "新朋友",
          status: r.status,
          rewardNova: r.rewardNova ?? 0,
          createdAt: r.createdAt instanceof Date ? r.createdAt.toISOString() : String(r.createdAt),
          rewardedAt: r.rewardedAt ? (r.rewardedAt instanceof Date ? r.rewardedAt.toISOString() : String(r.rewardedAt)) : null,
        })),
        recentEvents: eventRows.map((e) => ({
          id: e.id,
          referralId: e.referralId,
          eventType: e.eventType,
          createdAt: e.occurredAt instanceof Date ? e.occurredAt.toISOString() : String(e.occurredAt),
        })),
      };
    },
  }),
];
