import { and, desc, eq, inArray, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  gradePromotions, leaderboardCoupons, monthlyLeaderboardSettlements, novaTransactions, rankingPointEvents,
  userAvatarFrames, userChestClaims, userCosmeticItems, userSettings, users,
} from "@/db/schema";
import { CHEST_TIERS, chestTierForLifetime, compareRankable, isRankingSource, previousMonthKey, rankingPoints, taipeiMonthKey } from "@/lib/ranking";
import { isMissingRelationError } from "./db-diagnostics";
import { LEADERBOARD_COUPON_VALID_DAYS, leaderboardCouponNova } from "@/lib/shop-bundles";
import { notify } from "./notify";

export const RANKING_MIGRATION_MESSAGE = "排行榜積分表還沒建立，請管理員先在 Neon 執行 drizzle/0207_ranking_chests.sql";
export function isRankingSchemaMissing(err: unknown): boolean {
  return isMissingRelationError(err, ["ranking_point_events", "user_chest_claims", "monthly_leaderboard_settlements", "leaderboard_coupons"]);
}

/** 已畢業（grade_promotions status=graduated）→ seasonGrade 0，只進榮譽/終身榜。 */
async function isGraduated(userId: string): Promise<boolean> {
  try {
    const rows = await db.select({ id: gradePromotions.id }).from(gradePromotions)
      .where(and(eq(gradePromotions.userId, userId), eq(gradePromotions.status, "graduated"))).limit(1);
    return rows.length > 0;
  } catch { return false; }
}
export async function currentGrade(userId: string): Promise<number> {
  if (await isGraduated(userId)) return 0;
  const rows = await db.select({ grade: userSettings.grade }).from(userSettings).where(eq(userSettings.userId, userId)).limit(1);
  const g = rows[0]?.grade ?? 1;
  return g >= 1 && g <= 3 ? g : 1;
}

/**
 * grantNova 成功後記錄積分（白名單來源、正數才計）。
 * 年級鎖定：本月第一筆事件的 seasonGrade 為準，中途改年級下月生效。
 * 0207 未跑時靜默略過（Nova 照發，歷史由遷移回算補上）。
 */
export async function recordRankingPoints(params: {
  userId: string; amount: number; source?: string; idempotencyKey: string;
  paperGrade?: number | null; questions?: number;
}): Promise<void> {
  if (params.amount <= 0 || !isRankingSource(params.source)) return;
  try {
    const monthKey = taipeiMonthKey();
    const locked = (await db.select({ seasonGrade: rankingPointEvents.seasonGrade }).from(rankingPointEvents)
      .where(and(eq(rankingPointEvents.userId, params.userId), eq(rankingPointEvents.monthKey, monthKey))).limit(1))[0];
    const seasonGrade = locked?.seasonGrade ?? (await currentGrade(params.userId));
    const userGradeForDiscount = seasonGrade === 0 ? 3 : seasonGrade;
    await db.insert(rankingPointEvents).values({
      userId: params.userId, source: params.source, novaAmount: params.amount,
      points: rankingPoints(params.amount, userGradeForDiscount, params.paperGrade ?? null),
      questions: params.questions ?? 0, paperGrade: params.paperGrade ?? null,
      seasonGrade, monthKey, idempotencyKey: `ranking:${params.idempotencyKey}`,
    }).onConflictDoNothing();
  } catch (err) {
    if (!isRankingSchemaMissing(err)) console.error("[ranking] record failed", err);
  }
}

export type BoardRow = {
  userId: string; displayName: string; avatarSeed: string; grade: number;
  points: number; questions: number; reachedAt: Date | string | null; lifetimePoints: number;
};

/** 聚合積分；0207 未跑時退回 nova_transactions 白名單回算（不折算、年級用目前設定）。 */
export async function fetchBoardRows(scope: "month" | "lifetime", monthKey: string): Promise<{ rows: BoardRow[]; migrationMissing: boolean }> {
  try {
    const monthCond = scope === "month" ? sql`and e.month_key = ${monthKey}` : sql``;
    const result = await db.execute(sql`
      select e.user_id as "userId", u.display_name as "displayName", u.avatar_seed as "avatarSeed",
        (array_agg(e.season_grade order by e.created_at desc))[1] as grade,
        coalesce(sum(e.points),0)::int as points,
        coalesce(sum(e.questions),0)::int as questions,
        max(e.created_at) as "reachedAt",
        (select coalesce(sum(x.points),0)::int from ranking_point_events x where x.user_id = e.user_id) as "lifetimePoints"
      from ranking_point_events e join users u on u.id = e.user_id
      where true ${monthCond}
      group by e.user_id, u.display_name, u.avatar_seed
      having coalesce(sum(e.points),0) > 0
      order by points desc limit 500`);
    return { rows: result.rows as unknown as BoardRow[], migrationMissing: false };
  } catch (err) {
    if (!isRankingSchemaMissing(err)) throw err;
  }
  const sources = ["question_bank", "daily_checkin", "referral", "referral_first_paper", "referral_tier"];
  const rows = await db.select({
    userId: novaTransactions.userId, displayName: users.displayName, avatarSeed: users.avatarSeed,
    grade: userSettings.grade,
    points: sql<number>`coalesce(sum(${novaTransactions.amount}),0)::int`,
    reachedAt: sql<Date | null>`max(${novaTransactions.createdAt})`,
  }).from(novaTransactions)
    .innerJoin(users, eq(users.userId, novaTransactions.userId))
    .leftJoin(userSettings, eq(userSettings.userId, novaTransactions.userId))
    .where(and(inArray(novaTransactions.source, sources), sql`${novaTransactions.amount} > 0`,
      scope === "month" ? sql`to_char(${novaTransactions.createdAt} at time zone 'Asia/Taipei','YYYY-MM') = ${monthKey}` : sql`true`))
    .groupBy(novaTransactions.userId, users.displayName, users.avatarSeed, userSettings.grade)
    .orderBy(desc(sql`coalesce(sum(${novaTransactions.amount}),0)`)).limit(500);
  return {
    migrationMissing: true,
    rows: rows.map((r) => ({ ...r, grade: r.grade && r.grade >= 1 && r.grade <= 3 ? r.grade : 1, questions: 0, lifetimePoints: r.points })),
  };
}

export function rankRows(rows: BoardRow[]) {
  return [...rows].sort(compareRankable).map((r, i) => ({ ...r, rank: i + 1, chestTier: chestTierForLifetime(r.lifetimePoints) }));
}

export async function lifetimePointsOf(userId: string): Promise<number> {
  try {
    const rows = await db.select({ total: sql<number>`coalesce(sum(${rankingPointEvents.points}),0)::int` })
      .from(rankingPointEvents).where(eq(rankingPointEvents.userId, userId));
    return rows[0]?.total ?? 0;
  } catch (err) {
    if (!isRankingSchemaMissing(err)) throw err;
    const rows = await db.select({ total: sql<number>`coalesce(sum(${novaTransactions.amount}),0)::int` })
      .from(novaTransactions).where(and(eq(novaTransactions.userId, userId), sql`${novaTransactions.amount} > 0`,
        inArray(novaTransactions.source, ["question_bank", "daily_checkin", "referral", "referral_first_paper", "referral_tier"])));
    return rows[0]?.total ?? 0;
  }
}

export async function claimedChestTiers(userId: string): Promise<number[]> {
  try {
    const rows = await db.select({ tier: userChestClaims.tier }).from(userChestClaims).where(eq(userChestClaims.userId, userId));
    return rows.map((r) => r.tier);
  } catch (err) {
    if (isRankingSchemaMissing(err)) return [];
    throw err;
  }
}

/** 開寶箱：固定內容、每箱一次、不可購買。回傳領到的獎勵。 */
export async function claimChest(userId: string, tier: number) {
  const chest = CHEST_TIERS.find((c) => c.tier === tier);
  if (!chest) throw new Error("找不到這個寶箱");
  const lifetime = await lifetimePointsOf(userId);
  if (lifetime < chest.threshold) throw new Error(`終身累計還差 ${chest.threshold - lifetime} 分才能開${chest.name}`);
  let inserted: { id: string }[];
  try {
    inserted = await db.insert(userChestClaims).values({ userId, tier, lifetimePoints: lifetime })
      .onConflictDoNothing().returning({ id: userChestClaims.id });
  } catch (err) {
    if (isRankingSchemaMissing(err)) throw new Error(RANKING_MIGRATION_MESSAGE);
    throw err;
  }
  if (!inserted[0]) throw new Error("這個寶箱已經開過了");
  for (const reward of chest.rewards) {
    if (reward.kind === "frame") {
      await db.insert(userAvatarFrames).values({ userId, frameCode: reward.code, source: "chest" }).onConflictDoNothing();
    } else {
      await db.insert(userCosmeticItems).values({ userId, kind: reward.kind, code: reward.code, source: "chest" }).onConflictDoNothing();
    }
  }
  await notify({ userId, kind: "chest", title: `🎁 開啟${chest.name}！`,
    body: `獲得：${chest.rewards.map((r) => r.name).join("、")}。到商店裝備看看吧。`,
    link: "/shop", dedupeKey: `chest:${userId}:${tier}` }).catch(() => undefined);
  return { chest, lifetimePoints: lifetime };
}

const MONTHLY_FRAMES = ["champion-gold", "champion-silver", "champion-bronze"] as const;

/** 每月 1 日結算上月：每年級前 3 名頒專屬框、前 5 名各發一張專屬兌換券，(month,grade) 冪等。 */
export async function runMonthlyLeaderboardSettlement(now = new Date()) {
  const monthKey = previousMonthKey(now);
  const { rows, migrationMissing } = await fetchBoardRows("month", monthKey);
  if (migrationMissing) return { ran: false, monthKey, detail: RANKING_MIGRATION_MESSAGE };
  const awarded: string[] = [];
  for (const grade of [1, 2, 3]) {
    const ranked = rankRows(rows.filter((r) => r.grade === grade));
    const top = ranked.slice(0, 3);
    // 前 5 名專屬券：獨立唯一鍵冪等，已結算月份重跑也可補發，不重複發。
    // 0234 未跑時只略過發券，專屬框照常頒發。
    for (const entry of ranked.slice(0, 5)) {
      const novaAmount = leaderboardCouponNova(entry.rank);
      if (!novaAmount) continue;
      try {
        const issued = await db.insert(leaderboardCoupons).values({
          userId: entry.userId, monthKey, grade, rank: entry.rank, novaAmount,
          expiresAt: new Date(Date.now() + LEADERBOARD_COUPON_VALID_DAYS * 86_400_000),
        }).onConflictDoNothing().returning({ id: leaderboardCoupons.id });
        if (issued[0]) {
          awarded.push(`${grade}年級第${entry.rank}名專屬券`);
          await notify({ userId: entry.userId, kind: "leaderboard",
            title: `🎟️ ${monthKey} 年級排行榜第 ${entry.rank} 名專屬券！`,
            body: `到商店二選一兌換：${novaAmount} Nova，或任一純裝飾禮包（頭像框＋稱號＋名稱樣式）。${LEADERBOARD_COUPON_VALID_DAYS} 天內有效。`,
            link: "/shop", dedupeKey: `monthly-top5-coupon:${monthKey}:${grade}:${entry.userId}` }).catch(() => undefined);
        }
      } catch (err) {
        if (!isMissingRelationError(err, ["leaderboard_coupons"])) throw err;
      }
    }
    const inserted = await db.insert(monthlyLeaderboardSettlements).values({
      monthKey, grade,
      top1UserId: top[0]?.userId ?? null, top2UserId: top[1]?.userId ?? null, top3UserId: top[2]?.userId ?? null,
      detail: top.map((t) => `#${t.rank} ${t.displayName} ${t.points}分`).join("；"),
    }).onConflictDoNothing().returning({ id: monthlyLeaderboardSettlements.id });
    if (!inserted[0]) continue; // 已結算
    for (const [i, entry] of top.entries()) {
      await db.insert(userAvatarFrames).values({ userId: entry.userId, frameCode: MONTHLY_FRAMES[i], source: "monthly_top3", weekKey: monthKey }).onConflictDoNothing();
      awarded.push(`${grade}年級第${i + 1}名`);
      await notify({ userId: entry.userId, kind: "leaderboard",
        title: `🏆 ${monthKey} 年級排行榜第 ${i + 1} 名！`,
        body: `恭喜獲得專屬頭像框，到商店裝備吧。`, link: "/leaderboard",
        dedupeKey: `monthly-top3:${monthKey}:${grade}:${entry.userId}` }).catch(() => undefined);
    }
  }
  return { ran: true, monthKey, detail: `每月排行榜結算完成（${monthKey}）：${awarded.length ? awarded.join("、") : "無新頒發（已結算或無人上榜）"}` };
}
