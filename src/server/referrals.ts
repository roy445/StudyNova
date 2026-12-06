import { and, desc, eq } from "drizzle-orm";
import { index, pgTable, text, timestamp, uniqueIndex, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { membershipHistory, platformSettings, referralEvents, referrals, users } from "@/db/schema";
import { grantMembership, grantNova } from "./economy";
import { notify } from "./notify";

/**
 * Invite-a-friend referrals.
 *
 * A user shares /register?ref=CODE. When a genuinely new account registers
 * with that code, the inviter earns Nova + Pro trial days and the invitee
 * earns a Nova welcome bonus. One reward per invitee, no self-invites.
 *
 * The `referrals` / `referral_events` tables already exist in
 * src/db/schema/social.ts (built for the share-click flow: POST
 * /referrals/click records a "clicked" row). This module REUSES them — do
 * not create a second referrals table. Only `referral_codes` is new, and
 * its Drizzle definition lives here (learning-paths precedent) with
 * drizzle/0145_referral_codes.sql as the source of truth for live. The
 * 0145 migration also creates `referrals` / `referral_events` IF NOT
 * EXISTS, because no drizzle migration ever created them and the live DB
 * may not have them.
 *
 * Rewards are granted ONLY through economy.ts (grantNova / grantMembership),
 * with idempotency keys derived from the referral row id, so a re-run can
 * never double-grant. Amounts are admin-adjustable via the platformSettings
 * KV `referral_rewards` ({ inviterNova, inviterProDays, inviteeNova });
 * the admin controls live in 後台 → 系統 → 開放設定 → 邀請好友獎勵.
 */

const refId = () => uuid("id").primaryKey().defaultRandom();
const refCreated = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();

export const referralCodes = pgTable(
  "referral_codes",
  {
    id: refId(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.userId, { onDelete: "cascade" }),
    code: text("code").notNull(),
    createdAt: refCreated(),
  },
  (t) => [
    uniqueIndex("referral_codes_user_uq").on(t.userId),
    uniqueIndex("referral_codes_code_uq").on(t.code),
    index("referral_codes_created_idx").on(t.createdAt),
  ],
);

export const REFERRAL_REWARDS_KEY = "referral_rewards";

export type ReferralRewards = {
  inviterNova: number;
  inviterProDays: number;
  inviteeNova: number;
};

/** Defaults follow existing precedents: gift-box headline prize 100 pts + PRO 3 days; check-in scale 10/20/50. */
export const DEFAULT_REFERRAL_REWARDS: ReferralRewards = {
  inviterNova: 100,
  inviterProDays: 3,
  inviteeNova: 30,
};

export const REFERRAL_INVITER_REASON = "邀請好友加入獎勵";
export const REFERRAL_INVITEE_REASON = "好友邀請加入獎勵";

/** 8 chars, no ambiguous glyphs (no 0/O, no 1/I). */
export const REFERRAL_CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
export const REFERRAL_CODE_LENGTH = 8;

export function generateReferralCode(random: () => number = Math.random): string {
  let code = "";
  for (let i = 0; i < REFERRAL_CODE_LENGTH; i += 1) {
    code += REFERRAL_CODE_ALPHABET[Math.floor(random() * REFERRAL_CODE_ALPHABET.length)];
  }
  return code;
}

export function normalizeReferralCode(code: string): string {
  return code.trim().toUpperCase();
}

export function buildInviteLink(origin: string, code: string): string {
  return `${origin.replace(/\/$/, "")}/register?ref=${code}`;
}

/**
 * Pure grant decision, kept separate so it is unit-testable without a DB.
 * "grant" means proceed; anything else means no reward is granted.
 */
export function decideReferralAction(params: {
  inviterId: string | null;
  inviteeId: string;
  existingStatus: string | null;
}): "grant" | "invalid_code" | "self" | "already_rewarded" {
  if (!params.inviterId) return "invalid_code";
  if (params.inviterId === params.inviteeId) return "self";
  if (params.existingStatus === "rewarded") return "already_rewarded";
  return "grant";
}

/** Idempotency keys for the grants — deterministic per referral row, so a re-run can never double-grant. */
export function referralGrantKeys(referralId: string): { inviteeNova: string; inviterNova: string } {
  return { inviteeNova: `referral:invitee:${referralId}`, inviterNova: `referral:inviter:${referralId}` };
}

function asNonNegativeInt(value: unknown, fallback: number): number {
  return Number.isInteger(value) && (value as number) >= 0 ? (value as number) : fallback;
}

/** Parse the admin-adjustable KV value; anything missing or invalid falls back to the default. */
export function parseReferralRewards(value: unknown): ReferralRewards {
  const v = (value ?? {}) as Partial<ReferralRewards>;
  return {
    inviterNova: asNonNegativeInt(v.inviterNova, DEFAULT_REFERRAL_REWARDS.inviterNova),
    inviterProDays: asNonNegativeInt(v.inviterProDays, DEFAULT_REFERRAL_REWARDS.inviterProDays),
    inviteeNova: asNonNegativeInt(v.inviteeNova, DEFAULT_REFERRAL_REWARDS.inviteeNova),
  };
}

export async function getReferralRewards(): Promise<ReferralRewards> {
  try {
    const row = (
      await db
        .select({ value: platformSettings.value })
        .from(platformSettings)
        .where(eq(platformSettings.key, REFERRAL_REWARDS_KEY))
        .limit(1)
    )[0];
    return parseReferralRewards(row?.value);
  } catch {
    return DEFAULT_REFERRAL_REWARDS;
  }
}

export async function getOrCreateReferralCode(userId: string): Promise<string> {
  const existing = (
    await db.select({ code: referralCodes.code }).from(referralCodes).where(eq(referralCodes.userId, userId)).limit(1)
  )[0];
  if (existing) return existing.code;
  for (let attempt = 0; attempt < 10; attempt += 1) {
    const code = generateReferralCode();
    const inserted = (
      await db.insert(referralCodes).values({ userId, code }).onConflictDoNothing().returning({ code: referralCodes.code })
    )[0];
    if (inserted) return inserted.code;
    const raced = (
      await db.select({ code: referralCodes.code }).from(referralCodes).where(eq(referralCodes.userId, userId)).limit(1)
    )[0];
    if (raced) return raced.code;
  }
  throw new Error("無法建立邀請碼，請稍後再試。");
}

export async function resolveReferralCode(code: string): Promise<{ inviterId: string; inviterDisplayName: string } | null> {
  const normalized = normalizeReferralCode(code);
  if (!normalized) return null;
  const row = (
    await db
      .select({ inviterId: referralCodes.userId, inviterDisplayName: users.displayName })
      .from(referralCodes)
      .innerJoin(users, eq(referralCodes.userId, users.userId))
      .where(eq(referralCodes.code, normalized))
      .limit(1)
  )[0];
  return row ?? null;
}

export type ReferralRegistrationResult =
  | { applied: true; referralId: string }
  | { applied: false; reason: "no_code" | "invalid_code" | "self" | "already_rewarded" };

/**
 * Run at registration time (after the new account exists). Never throws for
 * referral problems — registration must not fail because a reward could
 * not be granted; the failure is logged by the caller.
 *
 * Exactly-once per invitee: the invitee registers once, so this runs once
 * per invitee; a pre-existing "rewarded" row short-circuits, and the grants
 * themselves are idempotent (keys derived from the referral row id). A
 * "clicked" row left by the share flow is upgraded, not duplicated.
 */
export async function handleReferralRegistration(params: {
  inviteeId: string;
  inviteeDisplayName: string;
  code?: string | null;
}): Promise<ReferralRegistrationResult> {
  const { inviteeId } = params;
  if (!params.code || !normalizeReferralCode(params.code)) return { applied: false, reason: "no_code" };
  const resolved = await resolveReferralCode(params.code);
  const precheck = decideReferralAction({ inviterId: resolved?.inviterId ?? null, inviteeId, existingStatus: null });
  if (precheck === "invalid_code") return { applied: false, reason: "invalid_code" };
  if (precheck === "self") return { applied: false, reason: "self" };
  const inviterId = resolved!.inviterId;
  const rewards = await getReferralRewards();

  const referral = await db.transaction(async (tx) => {
    const existing = (await tx.select().from(referrals).where(eq(referrals.inviteeId, inviteeId)).limit(1))[0];
    if (existing) {
      if (existing.status === "rewarded") return { row: existing, alreadyRewarded: true };
      const updated = (
        await tx
          .update(referrals)
          .set({ inviterId, status: "registered", qualifiedAt: new Date() })
          .where(eq(referrals.id, existing.id))
          .returning()
      )[0];
      return { row: updated, alreadyRewarded: false };
    }
    const inserted = (
      await tx
        .insert(referrals)
        .values({ inviterId, inviteeId, status: "registered", qualifiedAt: new Date() })
        .onConflictDoNothing()
        .returning()
    )[0];
    if (inserted) return { row: inserted, alreadyRewarded: false };
    const raced = (await tx.select().from(referrals).where(eq(referrals.inviteeId, inviteeId)).limit(1))[0];
    if (!raced) throw new Error("邀請紀錄建立失敗");
    return { row: raced, alreadyRewarded: raced.status === "rewarded" };
  });
  if (referral.alreadyRewarded) return { applied: false, reason: "already_rewarded" };
  const row = referral.row;
  const keys = referralGrantKeys(row.id);

  if (rewards.inviteeNova > 0) {
    await grantNova({
      userId: inviteeId,
      amount: rewards.inviteeNova,
      reason: REFERRAL_INVITEE_REASON,
      source: "referral",
      idempotencyKey: keys.inviteeNova,
    });
  }
  if (rewards.inviterNova > 0) {
    await grantNova({
      userId: inviterId,
      amount: rewards.inviterNova,
      reason: REFERRAL_INVITER_REASON,
      source: "referral",
      idempotencyKey: keys.inviterNova,
    });
  }
  if (rewards.inviterProDays > 0) {
    await grantMembership({
      userId: inviterId,
      days: rewards.inviterProDays,
      actorId: inviterId,
      reason: REFERRAL_INVITER_REASON,
      action: "extend",
    });
  }
  await db
    .update(referrals)
    .set({ status: "rewarded", rewardedAt: new Date(), rewardNova: rewards.inviterNova })
    .where(eq(referrals.id, row.id));
  await db
    .insert(referralEvents)
    .values([
      { referralId: row.id, eventType: "registered", metadata: {} },
      {
        referralId: row.id,
        eventType: "rewarded",
        metadata: { inviterNova: rewards.inviterNova, inviterProDays: rewards.inviterProDays, inviteeNova: rewards.inviteeNova },
      },
    ])
    .onConflictDoNothing();

  const proText = rewards.inviterProDays > 0 ? `＋ Pro ${rewards.inviterProDays} 天` : "";
  await notify({
    userId: inviterId,
    kind: "referral",
    title: "🎉 好友透過你的邀請加入了！",
    body: `${params.inviteeDisplayName} 剛完成註冊，你獲得 ${rewards.inviterNova} Nova${proText}。`,
    link: "/invite",
    dedupeKey: keys.inviterNova,
  }).catch(() => undefined);
  if (rewards.inviteeNova > 0) {
    await notify({
      userId: inviteeId,
      kind: "referral",
      title: "🎁 迎新獎勵已發放",
      body: `你透過好友邀請加入 StudyNova，獲得 ${rewards.inviteeNova} Nova 迎新獎勵！`,
      link: "/invite",
      dedupeKey: keys.inviteeNova,
    }).catch(() => undefined);
  }
  return { applied: true, referralId: row.id };
}

export type ReferralListItem = {
  id: string;
  inviteeDisplayName: string;
  inviteeNovaId: string;
  status: string;
  rewardNova: number;
  createdAt: string;
  rewardedAt: string | null;
};

export async function getReferralSummary(userId: string): Promise<{
  code: string;
  rewards: ReferralRewards;
  stats: { invitedCount: number; rewardedCount: number; novaEarned: number; proDaysEarned: number };
  referrals: ReferralListItem[];
}> {
  const [code, rewards] = await Promise.all([getOrCreateReferralCode(userId), getReferralRewards()]);
  const rows = await db
    .select({
      id: referrals.id,
      inviteeDisplayName: users.displayName,
      inviteeNovaId: users.novaId,
      status: referrals.status,
      rewardNova: referrals.rewardNova,
      createdAt: referrals.createdAt,
      rewardedAt: referrals.rewardedAt,
    })
    .from(referrals)
    .innerJoin(users, eq(referrals.inviteeId, users.userId))
    .where(eq(referrals.inviterId, userId))
    .orderBy(desc(referrals.createdAt))
    .limit(50);
  const joined = rows.filter((r) => r.status !== "clicked");
  const rewarded = rows.filter((r) => r.status === "rewarded");
  const novaEarned = rewarded.reduce((sum, r) => sum + (r.rewardNova ?? 0), 0);
  const proRows = await db
    .select({ days: membershipHistory.days })
    .from(membershipHistory)
    .where(and(eq(membershipHistory.userId, userId), eq(membershipHistory.reason, REFERRAL_INVITER_REASON)));
  const proDaysEarned = proRows.reduce((sum, r) => sum + (r.days ?? 0), 0);
  return {
    code,
    rewards,
    stats: { invitedCount: joined.length, rewardedCount: rewarded.length, novaEarned, proDaysEarned },
    referrals: joined.map((r) => ({
      id: r.id,
      inviteeDisplayName: r.inviteeDisplayName,
      inviteeNovaId: r.inviteeNovaId,
      status: r.status,
      rewardNova: r.rewardNova ?? 0,
      createdAt: r.createdAt instanceof Date ? r.createdAt.toISOString() : String(r.createdAt),
      rewardedAt: r.rewardedAt ? (r.rewardedAt instanceof Date ? r.rewardedAt.toISOString() : String(r.rewardedAt)) : null,
    })),
  };
}
