import { and, desc, eq, sql } from "drizzle-orm";
import { index, pgTable, text, timestamp, uniqueIndex, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { featureUsage, membershipHistory, platformSettings, referralEvents, referrals, shareAnalytics, shares, users } from "@/db/schema";
import { todayStr } from "./core";
import { grantMembership, grantNova } from "./economy";
import { grantInviteSpeakingBonus } from "./speaking";
import { notify } from "./notify";
import { getUserQuotaBonusMap, grantQuotaBonus } from "./quota-bonus";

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
  /** Max inviter rewards granted per day (Taipei day); 0 = no cap. */
  maxRewardsPerDay: number;
};

/** Defaults follow existing precedents: gift-box headline prize 100 pts + PRO 3 days; check-in scale 10/20/50. */
export const DEFAULT_REFERRAL_REWARDS: ReferralRewards = {
  inviterNova: 100,
  inviterProDays: 3,
  inviteeNova: 30,
  maxRewardsPerDay: 10,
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
    maxRewardsPerDay: asNonNegativeInt(v.maxRewardsPerDay, DEFAULT_REFERRAL_REWARDS.maxRewardsPerDay),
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

/* ------------------------------------------------------- referral tiers */

export const REFERRAL_TIERS_KEY = "referral_tiers";

/**
 * One tier of the invite progress ladder. `friends` is how many
 * rewarded (qualified) referrals it takes to reach the tier. A tier's
 * reward may be Nova, Pro days, AND/OR a daily quota bonus — the quota
 * bonus is extra daily uses applied to every limited feature (see
 * quota-bonus.ts); it is the practical reward the owner asked for
 * ("分享獎勵要可以給用量和額度").
 */
export type ReferralTier = {
  id: string;
  friends: number;
  nova: number;
  proDays: number;
  quotaBonus: number;
};

/** Defaults: the more friends join, the more (and better) the reward. */
export const DEFAULT_REFERRAL_TIERS: ReferralTier[] = [
  { id: "t1", friends: 1, nova: 50, proDays: 0, quotaBonus: 0 },
  { id: "t2", friends: 3, nova: 150, proDays: 0, quotaBonus: 0 },
  { id: "t3", friends: 5, nova: 300, proDays: 3, quotaBonus: 5 },
  { id: "t4", friends: 10, nova: 500, proDays: 7, quotaBonus: 10 },
  { id: "t5", friends: 20, nova: 1000, proDays: 30, quotaBonus: 20 },
];

export const REFERRAL_TIER_REASON_PREFIX = "邀請等級獎勵";

/** membershipHistory / Nova reason for a tier grant (unique per tier). */
export function referralTierReason(tierId: string): string {
  return `${REFERRAL_TIER_REASON_PREFIX} ${tierId}`;
}

/** Parse the admin-adjustable KV value; anything invalid falls back to defaults. */
export function parseReferralTiers(value: unknown): ReferralTier[] {
  if (!Array.isArray(value)) return DEFAULT_REFERRAL_TIERS;
  const parsed: ReferralTier[] = [];
  for (const item of value) {
    const v = item as Partial<ReferralTier> | null;
    if (typeof v !== "object" || v === null) continue;
    const id = typeof v.id === "string" && v.id.trim() ? v.id.trim() : "";
    const friends = asNonNegativeInt(v.friends, 0);
    if (!id || friends < 1) continue;
    parsed.push({
      id,
      friends,
      nova: asNonNegativeInt(v.nova, 0),
      proDays: asNonNegativeInt(v.proDays, 0),
      quotaBonus: asNonNegativeInt(v.quotaBonus, 0),
    });
  }
  if (parsed.length === 0) return DEFAULT_REFERRAL_TIERS;
  const seen = new Set<string>();
  const deduped = parsed.filter((t) => {
    if (seen.has(t.id)) return false;
    seen.add(t.id);
    return true;
  });
  return deduped.sort((a, b) => a.friends - b.friends);
}

export async function getReferralTiers(): Promise<ReferralTier[]> {
  try {
    const row = (
      await db
        .select({ value: platformSettings.value })
        .from(platformSettings)
        .where(eq(platformSettings.key, REFERRAL_TIERS_KEY))
        .limit(1)
    )[0];
    return parseReferralTiers(row?.value);
  } catch {
    return DEFAULT_REFERRAL_TIERS;
  }
}

/** Pure: tier progress from the rewarded referral count (for the progress bar). */
export function referralTierProgress(
  rewardedCount: number,
  tiers: readonly ReferralTier[],
): { currentTier: ReferralTier | null; nextTier: ReferralTier | null; nextTarget: number; pct: number } {
  const reached = tiers.filter((t) => rewardedCount >= t.friends);
  const currentTier = reached.length ? reached[reached.length - 1] : null;
  const nextTier = tiers.find((t) => rewardedCount < t.friends) ?? null;
  const nextTarget = nextTier ? nextTier.friends : currentTier ? currentTier.friends : 0;
  const pct = nextTier ? Math.min(100, Math.round((rewardedCount / nextTier.friends) * 100)) : 100;
  return { currentTier, nextTier, nextTarget, pct };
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
 *
 * Qualified gating (anti-abuse): the INVITEE welcome bonus is granted
 * immediately, but the INVITER reward is only granted once the invitee
 * has actually used the product (at least one feature_usage row). Until
 * then the row stays "registered" and qualifiedAt stays null;
 * maybeQualifyReferral (called on login) grants it. qualifiedAt is the
 * time the invitee qualified, not the registration time.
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
          .set({ inviterId, status: "registered", qualifiedAt: null })
          .where(eq(referrals.id, existing.id))
          .returning()
      )[0];
      return { row: updated, alreadyRewarded: false };
    }
    const inserted = (
      await tx
        .insert(referrals)
        .values({ inviterId, inviteeId, status: "registered" })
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

  // Invitee welcome bonus: granted immediately (unchanged).
  if (rewards.inviteeNova > 0) {
    await grantNova({
      userId: inviteeId,
      amount: rewards.inviteeNova,
      reason: REFERRAL_INVITEE_REASON,
      source: "referral",
      idempotencyKey: keys.inviteeNova,
    });
  }
  // Inviter reward: DEFERRED until the invitee qualifies (has used the
  // product at least once). maybeQualifyReferral (called on login) grants
  // it; until then the row stays "registered" and qualifiedAt stays null.
  await db
    .insert(referralEvents)
    .values([{ referralId: row.id, eventType: "registered", metadata: {} }])
    .onConflictDoNothing();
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

type ReferralRow = typeof referrals.$inferSelect;

/** How many referrals this inviter has already been rewarded for today (Taipei day). */
async function countRewardedToday(inviterId: string): Promise<number> {
  const today = todayStr();
  const start = new Date(`${today}T00:00:00+08:00`);
  const end = new Date(start.getTime() + 86_400_000);
  const rows = await db
    .select({ c: sql<number>`count(*)::int` })
    .from(referrals)
    .where(
      and(
        eq(referrals.inviterId, inviterId),
        eq(referrals.status, "rewarded"),
        sql`${referrals.rewardedAt} >= ${start}`,
        sql`${referrals.rewardedAt} < ${end}`,
      ),
    );
  return rows[0]?.c ?? 0;
}

/**
 * Grant the inviter reward for a qualified referral. The status flip is
 * atomic (WHERE status = "registered"), so concurrent calls can never
 * double-grant; if a grant fails after the flip, the row is flipped back
 * so the reward can be retried on the next login. The daily cap is a soft
 * control (a race between two simultaneous qualifications can exceed it
 * by one); the grants themselves are exact-once per row.
 */
export async function grantInviterReward(row: ReferralRow): Promise<{ granted: boolean; reason: string }> {
  const rewards = await getReferralRewards();
  if (rewards.maxRewardsPerDay > 0) {
    const todayCount = await countRewardedToday(row.inviterId);
    if (todayCount >= rewards.maxRewardsPerDay) return { granted: false, reason: "daily_cap" };
  }
  const now = new Date();
  const keys = referralGrantKeys(row.id);
  const claimed = (
    await db
      .update(referrals)
      .set({ status: "rewarded", qualifiedAt: now, rewardedAt: now, rewardNova: rewards.inviterNova })
      .where(and(eq(referrals.id, row.id), eq(referrals.status, "registered")))
      .returning({ id: referrals.id })
  )[0];
  if (!claimed) return { granted: false, reason: "already_rewarded" };
  try {
    if (rewards.inviterNova > 0) {
      await grantNova({
        userId: row.inviterId,
        amount: rewards.inviterNova,
        reason: REFERRAL_INVITER_REASON,
        source: "referral",
        idempotencyKey: keys.inviterNova,
      });
    }
    if (rewards.inviterProDays > 0) {
      await grantMembership({
        userId: row.inviterId,
        days: rewards.inviterProDays,
        actorId: row.inviterId,
        reason: REFERRAL_INVITER_REASON,
        action: "extend",
      });
    }
    // 口說票邀請獎勵 — best-effort：失敗絕不能觸發外層 catch（會把
    // referral row 翻回 registered 並重拋），所以錯誤直接吞掉。
    await grantInviteSpeakingBonus(row.inviterId).catch(() => undefined);
  } catch (error) {
    // Compensating action: the row was ours but a grant failed — flip it
    // back so the reward can be retried instead of being lost.
    await db
      .update(referrals)
      .set({ status: "registered", qualifiedAt: null, rewardedAt: null, rewardNova: 0 })
      .where(eq(referrals.id, row.id))
      .catch(() => undefined);
    throw error;
  }
  await db
    .insert(referralEvents)
    .values([
      {
        referralId: row.id,
        eventType: "rewarded",
        metadata: { inviterNova: rewards.inviterNova, inviterProDays: rewards.inviterProDays, inviteeNova: rewards.inviteeNova },
      },
    ])
    .onConflictDoNothing();
  const tierGranted = await grantTierRewards(row.inviterId).catch(() => []);
  const proText = rewards.inviterProDays > 0 ? `＋ Pro ${rewards.inviterProDays} 天` : "";
  const tierText = tierGranted.length ? `；同時達成邀請等級 ${tierGranted.map((t) => t.id.toUpperCase()).join("、")}，額外獎勵已發放` : "";
  await notify({
    userId: row.inviterId,
    kind: "referral",
    title: "🎉 好友透過你的邀請加入了！",
    body: `好友已開始使用 StudyNova，你獲得 ${rewards.inviterNova} Nova${proText}${tierText}。`,
    link: "/invite",
    dedupeKey: keys.inviterNova,
  }).catch(() => undefined);
  return { granted: true, reason: "granted" };
}

/**
 * Called on login (best-effort, never throws): if this user registered via
 * an invite and has now used the product at least once, grant the inviter
 * reward. The referral stays "registered" until then, so a delayed login
 * simply grants it later.
 */
export async function maybeQualifyReferral(inviteeId: string): Promise<{ qualified: boolean; granted: boolean; reason: string }> {
  const row = (
    await db
      .select()
      .from(referrals)
      .where(and(eq(referrals.inviteeId, inviteeId), eq(referrals.status, "registered")))
      .limit(1)
  )[0];
  if (!row) return { qualified: false, granted: false, reason: "no_pending" };
  const used = (await db.select({ id: featureUsage.id }).from(featureUsage).where(eq(featureUsage.userId, inviteeId)).limit(1))[0];
  if (!used) return { qualified: false, granted: false, reason: "not_used_yet" };
  const result = await grantInviterReward(row);
  return { qualified: true, granted: result.granted, reason: result.reason };
}

/**
 * Grant every tier the user has newly reached. Tier progress counts only
 * rewarded (qualified) referrals. Each component is idempotent on its own
 * (Nova via idempotency key, Pro via a membershipHistory reason check,
 * quota via the unique index), so calling this again after a partial
 * failure only grants what is still missing. Returns the tiers that
 * granted something new this call.
 */
export async function grantTierRewards(userId: string): Promise<ReferralTier[]> {
  const [tiers, rewardedCount] = await Promise.all([
    getReferralTiers(),
    db
      .select({ c: sql<number>`count(*)::int` })
      .from(referrals)
      .where(and(eq(referrals.inviterId, userId), eq(referrals.status, "rewarded")))
      .then((r) => r[0]?.c ?? 0),
  ]);
  const granted: ReferralTier[] = [];
  for (const tier of tiers) {
    if (rewardedCount < tier.friends) continue;
    let didGrant = false;
    if (tier.nova > 0) {
      const res = await grantNova({
        userId,
        amount: tier.nova,
        reason: referralTierReason(tier.id),
        source: "referral_tier",
        idempotencyKey: `referral-tier:${userId}:${tier.id}:nova`,
      });
      if (res.applied) didGrant = true;
    }
    if (tier.proDays > 0) {
      const reason = referralTierReason(tier.id);
      const already = (
        await db
          .select({ id: membershipHistory.id })
          .from(membershipHistory)
          .where(and(eq(membershipHistory.userId, userId), eq(membershipHistory.reason, reason)))
          .limit(1)
      )[0];
      if (!already) {
        await grantMembership({ userId, days: tier.proDays, actorId: userId, reason, action: "extend" });
        didGrant = true;
      }
    }
    if (tier.quotaBonus > 0) {
      const res = await grantQuotaBonus({ userId, feature: "all", bonus: tier.quotaBonus, source: "referral_tier", sourceRef: tier.id });
      if (res.applied) didGrant = true;
    }
    if (didGrant) granted.push(tier);
  }
  return granted;
}

export type ReferralListItem = {
  id: string;
  inviteeId: string;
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
  tiers: ReferralTier[];
  tierProgress: { rewardedCount: number; currentTierId: string | null; nextTier: ReferralTier | null; pct: number };
  quotaBonus: number;
}> {
  const [code, rewards, tiers, bonusMap] = await Promise.all([
    getOrCreateReferralCode(userId),
    getReferralRewards(),
    getReferralTiers(),
    getUserQuotaBonusMap(userId).catch(() => new Map<string, number>()),
  ]);
  const rows = await db
    .select({
      id: referrals.id,
      inviteeId: referrals.inviteeId,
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
  const progress = referralTierProgress(rewarded.length, tiers);
  return {
    code,
    rewards,
    stats: { invitedCount: joined.length, rewardedCount: rewarded.length, novaEarned, proDaysEarned },
    referrals: joined.map((r) => ({
      id: r.id,
      inviteeId: r.inviteeId,
      inviteeDisplayName: r.inviteeDisplayName,
      inviteeNovaId: r.inviteeNovaId,
      status: r.status,
      rewardNova: r.rewardNova ?? 0,
      createdAt: r.createdAt instanceof Date ? r.createdAt.toISOString() : String(r.createdAt),
      rewardedAt: r.rewardedAt ? (r.rewardedAt instanceof Date ? r.rewardedAt.toISOString() : String(r.rewardedAt)) : null,
    })),
    tiers,
    tierProgress: {
      rewardedCount: rewarded.length,
      currentTierId: progress.currentTier?.id ?? null,
      nextTier: progress.nextTier,
      pct: progress.pct,
    },
    quotaBonus: (bonusMap.get("all") ?? 0) + [...bonusMap.entries()].filter(([k]) => k !== "all").reduce((a, [, v]) => a + v, 0),
  };
}

/* ------------------------------------------------------- share events */

/**
 * Lazily create the one invite `shares` row per user (kind "invite", slug
 * = the user's referral code) so share actions can be counted in the admin
 * analytics. slug is unique; onConflictDoNothing + a re-read makes a
 * concurrent double-create harmless.
 */
export async function getOrCreateInviteShare(userId: string): Promise<{ id: string } | null> {
  const code = await getOrCreateReferralCode(userId);
  const existing = (await db.select({ id: shares.id }).from(shares).where(eq(shares.slug, code)).limit(1))[0];
  if (existing) return existing;
  const inserted = (
    await db
      .insert(shares)
      .values({ kind: "invite", slug: code, title: "邀請好友", userId, payload: {} })
      .onConflictDoNothing()
      .returning({ id: shares.id })
  )[0];
  if (inserted) return inserted;
  return (await db.select({ id: shares.id }).from(shares).where(eq(shares.slug, code)).limit(1))[0] ?? null;
}

/**
 * Log a share action to share_analytics. The share-event types are
 * fixed ("shareCreated" | "shareOpened" | "shareCopied" | ...), so a
 * copy maps to "shareCopied" and an actual share to "shareCreated".
 * Best-effort: a logging failure never breaks the page that called it.
 */
export async function logShareEvent(params: {
  userId: string;
  action: "copied" | "shared" | "opened";
  source?: string;
}): Promise<void> {
  try {
    const share = await getOrCreateInviteShare(params.userId);
    if (!share) return;
    const eventType = params.action === "copied" ? "shareCopied" : params.action === "opened" ? "shareOpened" : "shareCreated";
    await db.insert(shareAnalytics).values({
      shareId: share.id,
      eventType,
      userId: params.userId,
      metadata: params.source ? { source: params.source } : {},
    });
  } catch {
    // Share analytics must never break the share flow.
  }
}
