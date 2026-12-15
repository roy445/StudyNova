import { and, eq, isNull, sql, desc, gte } from "drizzle-orm";
import { db } from "@/db";
import {
  novaAccounts,
  novaTransactions,
  xpTransactions,
  assistantProfiles,
  assistantLevels,
  memberships,
  membershipHistory,
  novaProExchangeTransactions,
  featurePermissions,
  featureUsage,
  achievements,
  userAchievements,
  dailyTasks,
  notifications,
  adminLogs,
  activities,
  activityParticipants,
  users,
  platformSettings,
} from "@/db/schema";
import { fail, todayStr } from "./core";
import { classifyQuotaDatabaseError, type FeaturePermissionPolicy, serverDefaultForFeature } from "./quota-policy";
import { computeFeatureLimits, isUsageLimitsActive, USAGE_LIMITS_EFFECTIVE_FROM_KEY } from "./usage-limits";
import { getUserQuotaBonusMap } from "./quota-bonus";
import { isAiQuotaFeature } from "@/lib/plan-limit-text";
import { recordRankingPoints } from "./ranking";

/* ------------------------------------------------------------ helpers */

export type CommerceAccess = { shopEnabled: boolean; proPurchaseEnabled: boolean };

/** Commerce is opt-in while the owner is updating the store. Every purchase route must call this. */
export async function getCommerceAccess(): Promise<CommerceAccess> {
  const row = (await db.select({ value: platformSettings.value }).from(platformSettings).where(eq(platformSettings.key, "commerce_access")).limit(1))[0];
  const value = row?.value ?? {};
  return { shopEnabled: value.shopEnabled === true, proPurchaseEnabled: value.proPurchaseEnabled === true };
}

/** 用量限制生效日（platformSettings KV）。讀不到或格式不對時回傳 null＝立即生效。 */
export async function readUsageLimitsEffectiveFrom(): Promise<string | null> {
  try {
    const row = (await db.select({ value: platformSettings.value }).from(platformSettings).where(eq(platformSettings.key, USAGE_LIMITS_EFFECTIVE_FROM_KEY)).limit(1))[0];
    const value = row?.value as { effectiveFrom?: unknown } | undefined;
    return typeof value?.effectiveFrom === "string" && value.effectiveFrom ? value.effectiveFrom : null;
  } catch {
    return null;
  }
}

export async function requireCommerceAccess(kind: "shop" | "pro_purchase") {
  const access = await getCommerceAccess();
  if (kind === "shop" && !access.shopEnabled) throw fail("COMMERCE_SHOP_DISABLED", { message: "Novi 商店目前暫停開放，請稍後再試。" });
  if (kind === "pro_purchase" && !access.proPurchaseEnabled) throw fail("COMMERCE_PRO_DISABLED", { message: "Nova Pro 自行購買目前暫停開放；管理員授予與優惠碼仍可正常使用。" });
  return access;
}

export async function ensureUserEconomy(userId: string) {
  await db.insert(novaAccounts).values({ userId }).onConflictDoNothing();
  await db.insert(assistantProfiles).values({ userId }).onConflictDoNothing();
  await db.insert(memberships).values({ userId, tier: "free" }).onConflictDoNothing();
}

export async function isProUser(userId: string): Promise<boolean> {
  const rows = await db.select().from(memberships).where(eq(memberships.userId, userId)).limit(1);
  const m = rows[0];
  if (!m || m.tier !== "pro") return false;
  return !m.expiresAt || new Date(m.expiresAt) > new Date();
}

/* --------------------------------------------------------------- NOVA */

export type NovaGrant = {
  userId: string;
  amount: number;
  reason: string;
  source?: string;
  actorId?: string | null;
  idempotencyKey: string;
  /** 排行榜折算用：試卷年級（學測/聽力 null=100%）與完成題數。 */
  paperGrade?: number | null;
  questions?: number;
};

/** Atomic, idempotent Nova mutation. Negative amount = spend (never below zero). */
export async function grantNova(g: NovaGrant): Promise<{ applied: boolean; balance: number }> {
  if (!Number.isInteger(g.amount) || g.amount === 0) throw fail("NOVA_INVALID_AMOUNT");
  return db.transaction(async (tx) => {
    const existing = await tx
      .select({ balanceAfter: novaTransactions.balanceAfter })
      .from(novaTransactions)
      .where(eq(novaTransactions.idempotencyKey, g.idempotencyKey))
      .limit(1);
    if (existing[0]) return { applied: false, balance: existing[0].balanceAfter };

    await tx.insert(novaAccounts).values({ userId: g.userId }).onConflictDoNothing();

    const updated = await tx
      .update(novaAccounts)
      .set({
        balance: sql`${novaAccounts.balance} + ${g.amount}`,
        lifetimeEarned: sql`${novaAccounts.lifetimeEarned} + ${g.amount > 0 ? g.amount : 0}`,
        lifetimeSpent: sql`${novaAccounts.lifetimeSpent} + ${g.amount < 0 ? -g.amount : 0}`,
        updatedAt: new Date(),
      })
      .where(
        g.amount < 0
          ? and(eq(novaAccounts.userId, g.userId), gte(novaAccounts.balance, -g.amount))
          : eq(novaAccounts.userId, g.userId),
      )
      .returning({ balance: novaAccounts.balance });

    if (!updated[0]) throw fail("NOVA_INSUFFICIENT");

    await tx.insert(novaTransactions).values({
      userId: g.userId,
      amount: g.amount,
      balanceAfter: updated[0].balance,
      reason: g.reason.slice(0, 200),
      source: g.source ?? "system",
      actorId: g.actorId ?? null,
      idempotencyKey: g.idempotencyKey,
    });
    return { applied: true, balance: updated[0].balance };
  }).then(async (res) => {
    if (res.applied) {
      await recordRankingPoints({ userId: g.userId, amount: g.amount, source: g.source, idempotencyKey: g.idempotencyKey, paperGrade: g.paperGrade, questions: g.questions });
    }
    return res;
  });
}

export async function novaBalance(userId: string): Promise<number> {
  const rows = await db.select({ balance: novaAccounts.balance }).from(novaAccounts).where(eq(novaAccounts.userId, userId)).limit(1);
  return rows[0]?.balance ?? 0;
}

/** Admin-only adjustment: unlike normal spending, this may intentionally produce a negative balance. */
export async function adjustNovaByAdmin(params: { userId: string; amount: number; reason: string; actorId: string; idempotencyKey: string }) {
  if (!Number.isInteger(params.amount) || params.amount === 0) throw fail("NOVA_INVALID_AMOUNT");
  return db.transaction(async (tx) => {
    const existing = await tx.select({ balanceAfter: novaTransactions.balanceAfter }).from(novaTransactions).where(eq(novaTransactions.idempotencyKey, params.idempotencyKey)).limit(1);
    if (existing[0]) return { applied: false, balance: existing[0].balanceAfter };
    await tx.insert(novaAccounts).values({ userId: params.userId }).onConflictDoNothing();
    const updated = await tx.update(novaAccounts).set({ balance: sql`${novaAccounts.balance} + ${params.amount}`, lifetimeEarned: sql`${novaAccounts.lifetimeEarned} + ${params.amount > 0 ? params.amount : 0}`, lifetimeSpent: sql`${novaAccounts.lifetimeSpent} + ${params.amount < 0 ? -params.amount : 0}`, updatedAt: new Date() }).where(eq(novaAccounts.userId, params.userId)).returning({ balance: novaAccounts.balance });
    if (!updated[0]) throw new Error("找不到使用者");
    await tx.insert(novaTransactions).values({ userId: params.userId, amount: params.amount, balanceAfter: updated[0].balance, reason: params.reason.slice(0, 200), source: "admin_adjustment", actorId: params.actorId, idempotencyKey: params.idempotencyKey });
    return { applied: true, balance: updated[0].balance };
  });
}

/* ----------------------------------------------------------------- XP */

export async function grantXp(params: { userId: string; amount: number; reason: string; idempotencyKey: string }) {
  if (!Number.isInteger(params.amount) || params.amount <= 0) throw fail("NOVA_XP_INVALID");
  return db.transaction(async (tx) => {
    const existing = await tx
      .select({ totalAfter: xpTransactions.totalAfter })
      .from(xpTransactions)
      .where(eq(xpTransactions.idempotencyKey, params.idempotencyKey))
      .limit(1);
    if (existing[0]) return { applied: false, total: existing[0].totalAfter };

    await tx.insert(assistantProfiles).values({ userId: params.userId }).onConflictDoNothing();
    const updated = await tx
      .update(assistantProfiles)
      .set({ xp: sql`${assistantProfiles.xp} + ${params.amount}`, updatedAt: new Date() })
      .where(eq(assistantProfiles.userId, params.userId))
      .returning({ xp: assistantProfiles.xp, level: assistantProfiles.level });

    const total = updated[0]?.xp ?? params.amount;
    await tx.insert(xpTransactions).values({
      userId: params.userId,
      amount: params.amount,
      totalAfter: total,
      reason: params.reason.slice(0, 200),
      idempotencyKey: params.idempotencyKey,
    });

    // Novi levels were removed (2026-12-12, Wei): XP is still recorded in
    // the ledger, but it no longer raises a level and never notifies.
    return { applied: true, total };
  });
}

/** Learning reward: Nova Pro doubles Nova. (Novi levels were removed
 *  2026-12-12, Wei — XP is no longer granted with learning rewards.) */
export async function grantLearningReward(params: {
  userId: string;
  nova: number;
  reason: string;
  idempotencyKey: string;
}) {
  const pro = await isProUser(params.userId);
  const mult = pro ? 2 : 1;
  const nova = params.nova * mult;
  const novaRes = nova > 0 ? await grantNova({ userId: params.userId, amount: nova, reason: params.reason, source: "learning", idempotencyKey: `nova:${params.idempotencyKey}` }) : null;
  return { nova, doubled: pro, balance: novaRes?.balance ?? (await novaBalance(params.userId)) };
}

/** Atomically exchange Nova for Pro so a partial DB failure cannot charge without granting membership. */
export async function exchangeNovaForPro(params: { userId: string; days: number; priceNova: number; requestId: string }) {
  // 點數不能買點數：0／負價方案等於免費 PRO 再洗雙倍學習獎勵，直接拒絕。
  if (!(params.priceNova > 0) || !(params.days > 0)) throw fail("NOVA_INSUFFICIENT", { message: "這個 PRO 方案定價異常（價格必須大於 0），已暫停兌換，請管理員檢查方案設定" });
  return db.transaction(async (tx) => {
    await tx.insert(memberships).values({ userId: params.userId, tier: "free" }).onConflictDoNothing();
    const membership = (await tx.select().from(memberships).where(eq(memberships.userId, params.userId)).for("update").limit(1))[0];
    const previous = (await tx.select().from(novaProExchangeTransactions).where(eq(novaProExchangeTransactions.idempotencyKey, params.requestId)).limit(1))[0];
    if (previous) return previous.userId === params.userId ? { status: "existing" as const, transaction: previous } : { status: "conflict" as const, transaction: previous };
    if (params.priceNova > 0) {
      const ledgerKey = `proexchange:${params.requestId}`;
      const priorDebit = (await tx.select({ id: novaTransactions.id }).from(novaTransactions).where(eq(novaTransactions.idempotencyKey, ledgerKey)).limit(1))[0];
      if (!priorDebit) {
        await tx.insert(novaAccounts).values({ userId: params.userId }).onConflictDoNothing();
        const debited = await tx.update(novaAccounts).set({ balance: sql`${novaAccounts.balance} - ${params.priceNova}`, lifetimeSpent: sql`${novaAccounts.lifetimeSpent} + ${params.priceNova}`, updatedAt: new Date() }).where(and(eq(novaAccounts.userId, params.userId), gte(novaAccounts.balance, params.priceNova))).returning({ balance: novaAccounts.balance });
        if (!debited[0]) throw fail("NOVA_INSUFFICIENT");
        await tx.insert(novaTransactions).values({ userId: params.userId, amount: -params.priceNova, balanceAfter: debited[0].balance, reason: `Nova 點數兌換 Nova Pro ${params.days} 天`, source: "pro_exchange", actorId: params.userId, idempotencyKey: ledgerKey });
      }
    }

    const now = new Date();
    const base = membership?.tier === "pro" && membership.expiresAt && new Date(membership.expiresAt) > now
      ? new Date(membership.expiresAt)
      : now;
    const expiresAt = new Date(base.getTime() + params.days * 86_400_000);
    await tx.update(memberships).set({ tier: "pro", expiresAt, grantedBy: params.userId, updatedAt: now }).where(eq(memberships.userId, params.userId));
    await tx.insert(membershipHistory).values({ userId: params.userId, action: "extend", tier: "pro", days: params.days, reason: `Nova 點數兌換 ${params.days} 天`, actorId: params.userId });
    const transaction = (await tx.insert(novaProExchangeTransactions).values({ userId: params.userId, days: params.days, priceNova: params.priceNova, idempotencyKey: params.requestId }).returning())[0];
    return { status: "exchanged" as const, transaction, expiresAt };
  });
}

/* ------------------------------------------------------- FEATURE GATE */
type QuotaPermission = FeaturePermissionPolicy;

function throwQuotaDatabaseError(error: unknown, subsystem: string): never {
  const raw = error instanceof Error ? error.message : String(error);
  const category = classifyQuotaDatabaseError(error);
  console.error("[quota] database failure", { subsystem, category, error: raw.slice(0, 240) });
  if (category === "connection") throw fail("SYS_DB_UNAVAILABLE", { details: { subsystem, category } });
  if (category === "permission_denied") throw fail("PERM_DENIED", { details: { subsystem, category } });
  throw fail("SYS_INTERNAL", { details: { subsystem, category } });
}

export type QuotaState = {
  feature: string;
  label: string;
  enabled: boolean;
  proOnly: boolean;
  limit: number;
  used: number;
  remaining: number;
  monthlyLimit: number;
  monthlyUsed: number;
  monthlyRemaining: number;
  unlimited: boolean;
  novaCost: number;
};

export async function featureState(
  userId: string,
  feature: string,
  opts?: { limitsActive?: boolean; bonusMap?: Map<string, number> },
): Promise<QuotaState> {
  let perm: QuotaPermission | undefined;
  try {
    // `feature` has a unique index; avoid parameterized LIMIT in the production pg path.
    // Some hosted PostgreSQL proxies have emitted an incomplete `limit` fragment here.
    const rows = await db.select().from(featurePermissions).where(eq(featurePermissions.feature, feature));
    perm = rows[0] as QuotaPermission | undefined;
  } catch (error) {
    throwQuotaDatabaseError(error, "feature_permissions");
  }
  perm = perm ?? serverDefaultForFeature(feature);
  if (!perm) {
    return { feature, label: feature, enabled: true, proOnly: false, limit: 0, used: 0, remaining: 0, monthlyLimit: 0, monthlyUsed: 0, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: true, novaCost: 0 };
  }
  const adminRows = await db.select({ role: users.role }).from(users).where(eq(users.userId, userId)).limit(1);
  const isAdmin = adminRows[0]?.role === "admin" || adminRows[0]?.role === "owner";
  if (isAdmin) {
    return { feature, label: perm.label, enabled: perm.enabled, proOnly: false, limit: -1, used: 0, remaining: Number.MAX_SAFE_INTEGER, monthlyLimit: -1, monthlyUsed: 0, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: true, novaCost: 0 };
  }
  const pro = await isProUser(userId);
  // 用量機制只留詢問 AI（Wei 2026-12-12）：只有 ai_solution /
  // ai_solution_upload 還看全域生效日；其他功能一律不限量。
  // 功能開關（enabled）與 Pro 門檻（proOnly）照常執行，Nova 扣點也不變。
  const limitsActive = isAiQuotaFeature(feature) && (opts?.limitsActive ?? isUsageLimitsActive(await readUsageLimitsEffectiveFrom()));
  const today = todayStr();
  const usageRows = await db
    .select()
    .from(featureUsage)
    .where(and(eq(featureUsage.userId, userId), eq(featureUsage.feature, feature), eq(featureUsage.usageDate, today)))
    .limit(1);
  const usage = usageRows[0];
  const month = today.slice(0, 7);
  const monthlyRows = await db.select({ total: sql<number>`coalesce(sum(${featureUsage.count}), 0)` }).from(featureUsage).where(and(eq(featureUsage.userId, userId), eq(featureUsage.feature, feature), sql`${featureUsage.usageDate} like ${month + "%"}`));
  const monthlyUsed = Number(monthlyRows[0]?.total ?? 0);
  const computed = computeFeatureLimits(perm, pro, Boolean(usage?.unlimited));
  // 生效日未到：數字限制尚未開始，視為不限量（功能開關與 Pro 限制仍照常執行）。
  const { limit: baseLimit, monthlyLimit: baseMonthlyLimit, unlimited } = limitsActive ? computed : { limit: -1, monthlyLimit: -1, unlimited: true };
  // Per-user quota bonuses (e.g. referral tier rewards) are added to the
  // daily limit of every limited feature, and to the monthly limit by
  // bonus x 30. A bonus lookup failure fails open to 0 — it must never
  // block the user from using a feature. Admins return early above, so
  // the bonus never applies to them.
  let bonus = 0;
  if (limitsActive && baseLimit > 0) {
    try {
      const bonusMap = opts?.bonusMap ?? (await getUserQuotaBonusMap(userId));
      bonus = (bonusMap.get(feature) ?? 0) + (bonusMap.get("all") ?? 0);
    } catch {
      bonus = 0;
    }
  }
  const limit = baseLimit > 0 ? baseLimit + bonus : baseLimit;
  const monthlyLimit = baseMonthlyLimit > 0 ? baseMonthlyLimit + bonus * 30 : baseMonthlyLimit;
  const used = usage?.count ?? 0;
  return {
    feature,
    label: perm.label,
    enabled: perm.enabled,
    proOnly: perm.proOnly,
    limit,
    used,
    remaining: unlimited ? Number.MAX_SAFE_INTEGER : Math.max(0, limit - used),
    monthlyLimit,
    monthlyUsed,
    monthlyRemaining: monthlyLimit <= 0 ? Number.MAX_SAFE_INTEGER : Math.max(0, monthlyLimit - monthlyUsed),
    unlimited,
    novaCost: perm.novaCost,
  };
}

/** Atomically consume one unit of a gated feature. Throws when unavailable. */
export async function consumeFeature(userId: string, feature: string, units = 1, idempotencyKey?: string, options?: { allowOverage?: boolean; chargeNova?: boolean }): Promise<QuotaState> {
  const state = await featureState(userId, feature);
  const chargeKey = idempotencyKey ?? `feat:${userId}:${feature}:${Date.now()}:${Math.random().toString(36).slice(2, 8)}`;
  const overage = Boolean(options?.allowOverage && !state.unlimited && state.limit > 0 && state.remaining < units);
  const shouldChargeNova = options?.chargeNova ?? state.novaCost > 0;
  if (idempotencyKey && shouldChargeNova && state.novaCost > 0) {
    const priorCharge = await db.select({ id: novaTransactions.id }).from(novaTransactions).where(eq(novaTransactions.idempotencyKey, chargeKey)).limit(1);
    if (priorCharge[0]) return state;
  }
  if (!state.enabled) throw fail("QUOTA_FEATURE_DISABLED", { message: `「${state.label}」目前已停用` });
  const pro = await isProUser(userId);
  if (state.proOnly && !pro) throw fail("QUOTA_PRO_REQUIRED", { message: `「${state.label}」是 Nova Pro 專屬功能` });
  if (!state.unlimited && state.limit <= 0) {
    throw fail("QUOTA_NOT_IN_PLAN", { message: `「${state.label}」在你目前的方案中未開放` });
  }
  if (!overage && state.monthlyLimit > 0 && state.monthlyUsed + units > state.monthlyLimit) {
    throw fail("QUOTA_EXHAUSTED", { message: `本月「${state.label}」已達上限（${state.monthlyLimit} 次）`, details: { feature, limit: state.monthlyLimit, period: "monthly" } });
  }
  const today = todayStr();
  await db
    .insert(featureUsage)
    .values({ userId, feature, usageDate: today, count: 0 })
    .onConflictDoNothing();

  let usageId: string | undefined;
  if (!state.unlimited && !overage) {
    const updated = await db
      .update(featureUsage)
      .set({ count: sql`${featureUsage.count} + ${units}` })
      .where(
        and(
          eq(featureUsage.userId, userId),
          eq(featureUsage.feature, feature),
          eq(featureUsage.usageDate, today),
          sql`(${featureUsage.unlimited} = true or ${featureUsage.count} + ${units} <= ${state.limit})`,
        ),
      )
      .returning({ id: featureUsage.id, count: featureUsage.count });
    if (!updated[0]) {
      throw fail("QUOTA_EXHAUSTED", { message: `今日「${state.label}」已達上限（${state.limit} 次）`, details: { feature, limit: state.limit } });
    }
    usageId = updated[0].id;
  } else {
    const updated = await db
      .update(featureUsage)
      .set({ count: sql`${featureUsage.count} + ${units}` })
      .where(and(eq(featureUsage.userId, userId), eq(featureUsage.feature, feature), eq(featureUsage.usageDate, today)))
      .returning({ id: featureUsage.id });
    usageId = updated[0]?.id;
  }

  if (shouldChargeNova && state.novaCost > 0) {
    try {
      await grantNova({
        userId,
        amount: -state.novaCost * units,
        reason: `使用功能：${state.label}`,
        source: "feature",
        idempotencyKey: chargeKey,
      });
    } catch (error) {
      if (usageId) {
        try {
          await db.update(featureUsage).set({ count: sql`greatest(0, ${featureUsage.count} - ${units})` }).where(eq(featureUsage.id, usageId));
        } catch (rollbackError) {
          console.error("[quota] failed to compensate reservation after Nova charge failure", { userId, feature, usageId, error: rollbackError instanceof Error ? rollbackError.message.slice(0, 180) : "unknown" });
        }
      }
      throw error;
    }
  }
  return featureState(userId, feature);
}

/**
 * Give back one unit consumed by consumeFeature when the work it paid
 * for produced nothing (e.g. post-exam AI analysis generated zero
 * questions). Best-effort and clamped at zero; never throws.
 */
export async function refundFeatureUnit(userId: string, feature: string): Promise<void> {
  await db
    .update(featureUsage)
    .set({ count: sql`greatest(0, ${featureUsage.count} - 1)` })
    .where(and(eq(featureUsage.userId, userId), eq(featureUsage.feature, feature), eq(featureUsage.usageDate, todayStr())))
    .catch(() => undefined);
}

/* ------------------------------------------------------- AVATAR CHANGE LIMIT */

/** Feature key used to count avatar changes in feature_usage (Taipei day). */
export const AVATAR_CHANGE_FEATURE = "avatar_change" as const;
/** Free users may change their avatar this many times per day; PRO is unlimited. */
export const AVATAR_CHANGE_FREE_DAILY_LIMIT = 2;

/**
 * Reserve one avatar change for today (server-side, Taipei midnight reset).
 * Free users: at most AVATAR_CHANGE_FREE_DAILY_LIMIT changes per day.
 * PRO members and admin/owner accounts are unlimited and do not consume a slot.
 * The reservation is atomic (conditional increment), so concurrent requests
 * cannot both pass the limit. Call the returned `release` if the change
 * later fails, so a failed upload does not burn a change.
 * Throws QUOTA_EXHAUSTED when the free daily limit is hit.
 * (This is intentionally separate from the AI-quota feature gate: Wei
 * 2026-12-12 kept daily limits only for AI inquiry, so avatar changes
 * get their own dedicated counter instead of reusing consumeFeature.)
 */
export async function reserveAvatarChange(userId: string): Promise<{ release: () => Promise<void> }> {
  const noOp = { release: async () => {} };
  const adminRows = await db.select({ role: users.role }).from(users).where(eq(users.userId, userId)).limit(1);
  const isAdmin = adminRows[0]?.role === "admin" || adminRows[0]?.role === "owner";
  if (isAdmin) return noOp;
  if (await isProUser(userId)) return noOp;
  const today = todayStr();
  await db
    .insert(featureUsage)
    .values({ userId, feature: AVATAR_CHANGE_FEATURE, usageDate: today, count: 0 })
    .onConflictDoNothing();
  const updated = await db
    .update(featureUsage)
    .set({ count: sql`${featureUsage.count} + 1` })
    .where(
      and(
        eq(featureUsage.userId, userId),
        eq(featureUsage.feature, AVATAR_CHANGE_FEATURE),
        eq(featureUsage.usageDate, today),
        sql`(${featureUsage.unlimited} = true or ${featureUsage.count} + 1 <= ${AVATAR_CHANGE_FREE_DAILY_LIMIT})`,
      ),
    )
    .returning({ id: featureUsage.id });
  if (!updated[0]) {
    throw fail("QUOTA_EXHAUSTED", {
      message: `今日更換頭像已達上限（${AVATAR_CHANGE_FREE_DAILY_LIMIT} 次），明天 00:00 會自動重置；Nova Pro 不限次數。`,
      details: { feature: AVATAR_CHANGE_FEATURE, limit: AVATAR_CHANGE_FREE_DAILY_LIMIT },
    });
  }
  let released = false;
  return {
    release: async () => {
      if (released) return;
      released = true;
      await db
        .update(featureUsage)
        .set({ count: sql`greatest(0, ${featureUsage.count} - 1)` })
        .where(and(eq(featureUsage.userId, userId), eq(featureUsage.feature, AVATAR_CHANGE_FEATURE), eq(featureUsage.usageDate, today)))
        .catch(() => undefined);
    },
  };
}

export async function allFeatureStates(userId: string): Promise<QuotaState[]> {
  let features: string[];
  try {
    const perms = await db.select({ feature: featurePermissions.feature }).from(featurePermissions).orderBy(featurePermissions.feature);
    features = perms.map((p) => p.feature);
  } catch (error) {
    throwQuotaDatabaseError(error, "feature_permissions.list");
  }
  const limitsActive = isUsageLimitsActive(await readUsageLimitsEffectiveFrom());
  // Preload the bonus map once so the per-feature loop does not run N+1
  // bonus queries. A missing table (migration not run yet) fails open to
  // an empty map, so the menu never breaks.
  const bonusMap = await getUserQuotaBonusMap(userId).catch(() => new Map<string, number>());
  const out: QuotaState[] = [];
  for (const feature of features) out.push(await featureState(userId, feature, { limitsActive, bonusMap }));
  return out;
}

/* ---------------------------------------------------------- ACHIEVEMENT */

export async function bumpAchievement(userId: string, metric: string, value: number) {
  const defs = await db.select().from(achievements).where(eq(achievements.metric, metric));
  const unlocked: Array<{ code: string; title: string; icon: string }> = [];
  for (const def of defs) {
    await db.insert(userAchievements).values({ userId, achievementId: def.id, progress: 0 }).onConflictDoNothing();
    const rows = await db
      .update(userAchievements)
      .set({ progress: sql`greatest(${userAchievements.progress}, ${value})` })
      .where(and(eq(userAchievements.userId, userId), eq(userAchievements.achievementId, def.id)))
      .returning({ progress: userAchievements.progress, unlockedAt: userAchievements.unlockedAt });
    const row = rows[0];
    if (row && !row.unlockedAt && row.progress >= def.target) {
      const claim = await db
        .update(userAchievements)
        .set({ unlockedAt: new Date() })
        .where(and(eq(userAchievements.userId, userId), eq(userAchievements.achievementId, def.id), sql`${userAchievements.unlockedAt} is null`))
        .returning({ id: userAchievements.id });
      if (claim[0]) {
        unlocked.push({ code: def.code, title: def.title, icon: def.icon });
        if (def.rewardNova > 0) {
          await grantNova({ userId, amount: def.rewardNova, reason: `成就解鎖：${def.title}`, source: "achievement", idempotencyKey: `ach:nova:${userId}:${def.code}` });
        }
        // Novi levels were removed (2026-12-12, Wei): achievements no
        // longer grant XP (def.rewardXp is ignored).
        await db.insert(notifications).values({
          userId,
          kind: "achievement",
          title: `${def.icon} 成就解鎖：${def.title}`,
          body: def.description,
          link: "/profile",
          dedupeKey: `ach:${userId}:${def.code}`,
        }).onConflictDoNothing();
      }
    }
  }
  return unlocked;
}

/* --------------------------------------------------------- DAILY TASKS */

export const DAILY_TASK_TEMPLATES = [
  { code: "focus_minutes", title: "專注學習 25 分鐘", target: 25, rewardNova: 10, rewardXp: 20 },
  { code: "words", title: "完成今日單字練習", target: 5, rewardNova: 8, rewardXp: 15 },
  { code: "quiz", title: "完成 1 份測驗", target: 1, rewardNova: 12, rewardXp: 25 },
  { code: "wrong_review", title: "複習 3 題錯題", target: 3, rewardNova: 10, rewardXp: 20 },
  { code: "material", title: "整理 1 份教材或筆記", target: 1, rewardNova: 8, rewardXp: 15 },
  { code: "sentence", title: "練習 3 個句子", target: 3, rewardNova: 8, rewardXp: 15 },
  { code: "voa_daily", title: "完成今日 VOA 聽力", target: 1, rewardNova: 10, rewardXp: 20 },
  // 口說練習：endSpeakingSession 完成一場後會 progress 這個任務（code "speaking"）。
  { code: "speaking", title: "完成 1 場口說練習", target: 1, rewardNova: 12, rewardXp: 25 },
];

export async function ensureDailyTasks(userId: string, date = todayStr()) {
  for (const t of DAILY_TASK_TEMPLATES) {
    await db
      .insert(dailyTasks)
      .values({ userId, taskDate: date, code: t.code, title: t.title, target: t.target, rewardNova: t.rewardNova, rewardXp: t.rewardXp })
      .onConflictDoNothing();
  }
  return db.select().from(dailyTasks).where(and(eq(dailyTasks.userId, userId), eq(dailyTasks.taskDate, date)));
}

export async function progressDailyTask(userId: string, code: string, delta: number) {
  const date = todayStr();
  await ensureDailyTasks(userId, date);
  await db
    .update(dailyTasks)
    .set({ progress: sql`${dailyTasks.progress} + ${delta}` })
    .where(and(eq(dailyTasks.userId, userId), eq(dailyTasks.taskDate, date), eq(dailyTasks.code, code)));
}

export async function claimDailyTask(userId: string, taskId: string) {
  const rows = await db
    .update(dailyTasks)
    .set({ claimedAt: new Date() })
    .where(and(eq(dailyTasks.id, taskId), eq(dailyTasks.userId, userId), sql`${dailyTasks.claimedAt} is null`, sql`${dailyTasks.progress} >= ${dailyTasks.target}`))
    .returning();
  const task = rows[0];
  if (!task) throw fail("NOVA_TASK_NOT_CLAIMABLE");
  const reward = await grantLearningReward({
    userId,
    nova: task.rewardNova,
    reason: `每日任務：${task.title}`,
    idempotencyKey: `daily:${task.id}`,
  });
  // 全部每日任務完成獎勵：今天最後一個未領任務被領取時，發口說票獎勵。
  // 只有最後一個領取會看到 0 個未領任務，所以一天最多發一次。
  // Dynamic import：speaking.ts imports this module，static import 會造成循環。
  if (task.taskDate === todayStr()) {
    try {
      await ensureDailyTasks(userId);
      const [pending] = await db
        .select({ count: sql<number>`count(*)::int` })
        .from(dailyTasks)
        .where(and(eq(dailyTasks.userId, userId), eq(dailyTasks.taskDate, task.taskDate), isNull(dailyTasks.claimedAt)));
      if ((pending?.count ?? 0) === 0) {
        const { grantDailyTasksSpeakingBonus } = await import("./speaking");
        await grantDailyTasksSpeakingBonus(userId);
      }
    } catch {
      /* 口說票獎勵是 best-effort，失敗不影響任務領取 */
    }
  }
  return { task, reward };
}

/* ---------------------------------------------------------- MEMBERSHIP */

export async function grantMembership(params: {
  userId: string;
  days: number;
  actorId: string;
  reason: string;
  action?: "grant" | "extend" | "revoke";
  /**
   * Permanent Pro: tier "pro" with expiresAt null (never a huge day
   * count). Recorded in history as action "grant_permanent".
   */
  permanent?: boolean;
}) {
  const action = params.action ?? "grant";
  await db.insert(memberships).values({ userId: params.userId, tier: "free" }).onConflictDoNothing();
  const current = (await db.select().from(memberships).where(eq(memberships.userId, params.userId)).limit(1))[0];
  const alreadyPermanent = current?.tier === "pro" && !current.expiresAt;

  if (action === "revoke") {
    await db
      .update(memberships)
      .set({ tier: "free", expiresAt: null, grantedBy: params.actorId, updatedAt: new Date() })
      .where(eq(memberships.userId, params.userId));
  } else if (params.permanent) {
    await db
      .update(memberships)
      .set({ tier: "pro", expiresAt: null, grantedBy: params.actorId, updatedAt: new Date() })
      .where(eq(memberships.userId, params.userId));
    await db.insert(notifications).values({
      userId: params.userId,
      kind: "membership",
      title: "🎉 恭喜！你已獲得永久 Nova Pro！",
      body: "永久有效，沒有到期日，享有雙倍 Nova 與 XP、金色身分與全部進階 AI 額度。",
      link: "/profile",
      dedupeKey: `pro-permanent:${params.userId}`,
    }).onConflictDoNothing();
  } else if (!alreadyPermanent) {
    // Never downgrade a permanent Pro back to a dated one.
    const base = action === "extend" && current?.expiresAt && new Date(current.expiresAt) > new Date() ? new Date(current.expiresAt) : new Date();
    const expiresAt = new Date(base.getTime() + params.days * 86_400_000);
    await db
      .update(memberships)
      .set({ tier: "pro", expiresAt, grantedBy: params.actorId, updatedAt: new Date() })
      .where(eq(memberships.userId, params.userId));
    await db.insert(notifications).values({
      userId: params.userId,
      kind: "membership",
      title: "🎉 恭喜！你已獲得 Nova Pro！",
      body: `到期日：${expiresAt.toISOString().slice(0, 10)}，享有雙倍 Nova 與 XP、金色身分與全部進階 AI 額度。`,
      link: "/profile",
      dedupeKey: `pro:${params.userId}:${expiresAt.getTime()}`,
    }).onConflictDoNothing();
  }

  await db.insert(membershipHistory).values({
    userId: params.userId,
    action: params.permanent ? "grant_permanent" : action,
    tier: action === "revoke" ? "free" : "pro",
    days: params.permanent || action === "revoke" ? 0 : params.days,
    reason: params.reason,
    actorId: params.actorId,
  });
  return db.select().from(memberships).where(eq(memberships.userId, params.userId)).limit(1);
}

export async function adminLog(params: {
  actorId: string;
  action: string;
  targetType?: string;
  targetId?: string;
  reason?: string;
  before?: Record<string, unknown> | null;
  after?: Record<string, unknown> | null;
  ip?: string;
}) {
  await db.insert(adminLogs).values({
    actorId: params.actorId,
    action: params.action,
    targetType: params.targetType ?? "",
    targetId: params.targetId ?? "",
    reason: params.reason ?? "",
    before: params.before ?? null,
    after: params.after ?? null,
    ip: params.ip ?? "",
  });
}

/* ----------------------------------------------------------- ACTIVITY */

export async function progressActivities(userId: string, metric: string, delta: number) {
  const now = new Date();
  const live = await db
    .select()
    .from(activities)
    .where(and(eq(activities.published, true), eq(activities.goalMetric, metric), sql`${activities.startsAt} <= ${now}`, sql`${activities.endsAt} >= ${now}`));
  for (const act of live) {
    await db.insert(activityParticipants).values({ activityId: act.id, userId, progress: 0 }).onConflictDoNothing();
    const rows = await db
      .update(activityParticipants)
      .set({ progress: sql`${activityParticipants.progress} + ${delta}` })
      .where(and(eq(activityParticipants.activityId, act.id), eq(activityParticipants.userId, userId)))
      .returning({ progress: activityParticipants.progress, completedAt: activityParticipants.completedAt });
    const p = rows[0];
    if (p && !p.completedAt && p.progress >= act.goalValue) {
      const done = await db
        .update(activityParticipants)
        .set({ completedAt: new Date() })
        .where(and(eq(activityParticipants.activityId, act.id), eq(activityParticipants.userId, userId), sql`${activityParticipants.completedAt} is null`))
        .returning({ id: activityParticipants.id });
      if (done[0]) {
        await grantLearningReward({ userId, nova: act.rewardNova, reason: `活動完成：${act.title}`, idempotencyKey: `activity:${act.id}:${userId}` });
        await db.insert(notifications).values({
          userId,
          kind: "activity",
          title: `${act.cover} 活動完成：${act.title}`,
          body: `你獲得 ${act.rewardNova} Nova 與 ${act.rewardXp} XP！`,
          link: "/challenge",
          dedupeKey: `activity-done:${act.id}:${userId}`,
        }).onConflictDoNothing();
      }
    }
  }
}

export async function novaLedger(userId: string, limit = 50) {
  return db.select().from(novaTransactions).where(eq(novaTransactions.userId, userId)).orderBy(desc(novaTransactions.createdAt)).limit(limit);
}
