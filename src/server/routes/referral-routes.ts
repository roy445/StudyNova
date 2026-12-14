import { desc, eq, inArray, sql } from "drizzle-orm";
import { alias } from "drizzle-orm/pg-core";
import { z } from "zod";
import { db } from "@/db";
import { membershipHistory, referralEvents, referrals, shareAnalytics, users } from "@/db/schema";
import { badRequest } from "../core";
import { extractDatabaseDiagnostics, isMissingRelationError } from "../db-diagnostics";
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


/**
 * Analytics reads several tables whose migrations Wei runs by hand in Neon
 * (user_quota_bonuses = 0146, membership_history = 0189, ...). One missing
 * table must not take the whole page down with SN-SYS-9906: that section
 * falls back to empty/zero and the table is reported in `missingTables` so
 * the admin page can say exactly which SQL still needs running. The same
 * goes for schema drift on an existing table (42703 undefined column —
 * e.g. referral_events.created_at vs the canonical occurred_at): that
 * section falls back and the column is reported in `missingColumns` as
 * "table.column" instead of failing the whole analytics page. Drizzle
 * wraps the driver error, so the 42P01/42703 code lives on err.cause —
 * the db-diagnostics helpers unwrap it. Any other error still throws.
 */
export async function optionalRows<T>(
  table: string,
  missing: string[],
  query: () => Promise<T>,
  fallback: T,
  missingColumns?: string[],
): Promise<T> {
  try {
    return await query();
  } catch (err) {
    if (isMissingRelationError(err, [table])) {
      if (!missing.includes(table)) missing.push(table);
      return fallback;
    }
    const diagnostics = extractDatabaseDiagnostics(err);
    if (diagnostics?.code === "42703") {
      // Prefer the relation named by Postgres (a joined table such as
      // users can be the one missing the column); fall back to the
      // section's own table when the driver does not name one.
      const label = `${diagnostics.table ?? table}.${diagnostics.column ?? "unknown"}`;
      if (missingColumns && !missingColumns.includes(label)) missingColumns.push(label);
      return fallback;
    }
    throw err;
  }
}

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
      const missingTables: string[] = [];
      const missingColumns: string[] = [];
      const [codeRows, referralRows, shareRows, proRows, quotaRows, recentRows, eventRows] = await Promise.all([
        optionalRows("referral_codes", missingTables, () => db.select({ c: sql<number>`count(*)::int` }).from(referralCodes), [] as Array<{ c: number }>, missingColumns),
        optionalRows("referrals", missingTables, () => db.select().from(referrals), [] as Array<typeof referrals.$inferSelect>, missingColumns),
        optionalRows("share_analytics", missingTables, () =>
          db
            .select({ eventType: shareAnalytics.eventType, c: sql<number>`count(*)::int` })
            .from(shareAnalytics)
            .groupBy(shareAnalytics.eventType), [] as Array<{ eventType: string; c: number }>, missingColumns),
        optionalRows("membership_history", missingTables, () =>
          db
            .select({ days: membershipHistory.days })
            .from(membershipHistory)
            .where(
              sql`${membershipHistory.reason} = ${REFERRAL_INVITER_REASON} OR ${membershipHistory.reason} LIKE ${`${REFERRAL_TIER_REASON_PREFIX} %`}`,
            ), [] as Array<{ days: number }>, missingColumns),
        optionalRows("user_quota_bonuses", missingTables, () =>
          db
            .select({ c: sql<number>`count(*)::int`, total: sql<number>`coalesce(sum(${userQuotaBonuses.bonus}), 0)` })
            .from(userQuotaBonuses)
            .where(eq(userQuotaBonuses.source, "referral_tier")), [] as Array<{ c: number; total: number }>, missingColumns),
        optionalRows("referrals", missingTables, () =>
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
            .limit(20), [] as Array<{ id: string; inviterDisplayName: string | null; inviteeDisplayName: string | null; status: string; rewardNova: number; createdAt: Date; rewardedAt: Date | null }>, missingColumns),
        optionalRows("referral_events", missingTables, () => db.select().from(referralEvents).orderBy(desc(referralEvents.occurredAt)).limit(20), [] as Array<typeof referralEvents.$inferSelect>, missingColumns),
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
        const nameRows = await optionalRows(
          "users",
          missingTables,
          () =>
            db
              .select({ userId: users.userId, displayName: users.displayName })
              .from(users)
              .where(inArray(users.userId, topIds.map((t) => t.userId))),
          [] as Array<{ userId: string; displayName: string }>,
          missingColumns,
        );
        for (const row of nameRows) topNames.set(row.userId, row.displayName);
      }
      const topInviters = topIds.map((t) => ({ ...t, displayName: topNames.get(t.userId) ?? "使用者" }));

      return {
        missingTables,
        missingColumns,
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
