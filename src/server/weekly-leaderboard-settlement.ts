import { and, asc, desc, eq, gte, lt, sql } from "drizzle-orm";
import { db } from "@/db";
import { examHubUsageLogs, notifications, userAvatarFrames, users, weeklyLeaderboardSettlements } from "@/db/schema";
import { localNow } from "./core";
import { EXCLUSIVE_FRAMES } from "@/lib/avatar-frames";

/* ------------------------------------------- 每週排行榜結算（每週一） */
/* 每週一 00:05（台北時間）結算上一個完整週（週一 00:00 至週日 23:59，
   台北時間）的限時段考完成紀錄，前 3 名獲得專屬頭像框：
   第 1 名 冠軍金框、第 2 名 亞軍銀框、第 3 名 季軍銅框。
   排名指標與全站排行榜相同：已完成題數 SUM(total) desc、答對題數
   SUM(score) desc、首次完成時間 asc。只算 action = "completed" 的列，
   放棄的測驗（timed-abandon 只刪 started 列）永遠不計。
   冪等性靠 weekly_leaderboard_settlements 表：weekKey（例如 2026-W51）
   唯一，同一週最多結算一次；重跑、晚跑都不會重複頒框。頒框寫入時
   (user_id, frame_code) 唯一鍵是第二道防線。
   外部排程（cron-job.org）需加一項：每週一 00:05（台北時間），
   GET /system/cron?task=weekly_leaderboard_settlement，帶 x-cron-secret
   標頭。管理員也可手動執行：系統 → Cron / Queue → 立即執行（同一個
   task）。手動執行一樣受週次冪等保護。 */

const TAIPEI_OFFSET_MS = 8 * 60 * 60 * 1000;

export interface TaipeiDateParts {
  year: number;
  month: number; // 1-12
  day: number;
}

/** 台北時間的年月日（沿用 core.ts 的 +8 固定偏移）。 */
export function taipeiDateParts(now = new Date()): TaipeiDateParts {
  const t = localNow(now);
  return { year: t.getUTCFullYear(), month: t.getUTCMonth() + 1, day: t.getUTCDate() };
}

/** ISO 週 key（例如 2026-W51）。週一為一週的第一天。 */
export function isoWeekKey(parts: TaipeiDateParts): string {
  // 用 UTC 日期做純數學，避免本機時區干擾。
  const date = new Date(Date.UTC(parts.year, parts.month - 1, parts.day));
  // ISO 週以週四定年：先移到本週四。
  const day = date.getUTCDay(); // 0 = 週日
  const thursday = new Date(date);
  thursday.setUTCDate(date.getUTCDate() + (4 - (day === 0 ? 7 : day)));
  const isoYear = thursday.getUTCFullYear();
  // 該年第一個週四所在的週一。
  const jan4 = new Date(Date.UTC(isoYear, 0, 4));
  const jan4Day = jan4.getUTCDay();
  const firstMonday = new Date(jan4);
  firstMonday.setUTCDate(jan4.getUTCDate() - (jan4Day === 0 ? 6 : jan4Day - 1));
  const week = Math.floor((thursday.getTime() - firstMonday.getTime()) / (7 * 24 * 60 * 60 * 1000)) + 1;
  return `${isoYear}-W${String(week).padStart(2, "0")}`;
}

/** 某台北日期所在週的週一（台北日期）。 */
export function mondayOfWeek(parts: TaipeiDateParts): TaipeiDateParts {
  const date = new Date(Date.UTC(parts.year, parts.month - 1, parts.day));
  const day = date.getUTCDay(); // 0 = 週日
  const monday = new Date(date);
  monday.setUTCDate(date.getUTCDate() - (day === 0 ? 6 : day - 1));
  return { year: monday.getUTCFullYear(), month: monday.getUTCMonth() + 1, day: monday.getUTCDate() };
}

function addDays(parts: TaipeiDateParts, days: number): TaipeiDateParts {
  const date = new Date(Date.UTC(parts.year, parts.month - 1, parts.day + days));
  return { year: date.getUTCFullYear(), month: date.getUTCMonth() + 1, day: date.getUTCDate() };
}

/** 這個時間點要結算的週（上一個完整週）的 key 與範圍。 */
export function weekToSettle(now = new Date()): { weekKey: string; start: Date; end: Date } {
  const today = taipeiDateParts(now);
  // 本週週一再往前 7 天 = 上週週一；範圍是上週週一 00:00 至本週週一 00:00（台北時間）。
  const prevMonday = addDays(mondayOfWeek(today), -7);
  const thisMonday = mondayOfWeek(today);
  const start = new Date(Date.UTC(prevMonday.year, prevMonday.month - 1, prevMonday.day) - TAIPEI_OFFSET_MS);
  const end = new Date(Date.UTC(thisMonday.year, thisMonday.month - 1, thisMonday.day) - TAIPEI_OFFSET_MS);
  return { weekKey: isoWeekKey(prevMonday), start, end };
}

export interface WeeklyAggregate {
  userId: string;
  displayName: string;
  completedQuestions: number;
  correctAnswers: number;
  attempts: number;
  firstCompletedAt: Date | string | null;
}

export interface WeeklyWinner {
  rank: 1 | 2 | 3;
  userId: string;
  displayName: string;
  frameCode: string;
  completedQuestions: number;
  correctAnswers: number;
}

export const WEEKLY_FRAME_BY_RANK: Record<1 | 2 | 3, string> = {
  1: EXCLUSIVE_FRAMES.find((f) => f.rank === 1)?.code ?? "champion-gold",
  2: EXCLUSIVE_FRAMES.find((f) => f.rank === 2)?.code ?? "champion-silver",
  3: EXCLUSIVE_FRAMES.find((f) => f.rank === 3)?.code ?? "champion-bronze",
};

function firstCompletedTime(value: Date | string | null | undefined): number {
  if (value == null) return Number.POSITIVE_INFINITY;
  const time = new Date(value).getTime();
  return Number.isNaN(time) ? Number.POSITIVE_INFINITY : time;
}

/** 純函式排名：與全站排行榜相同規則，取前 3 名並配上專屬框。不碰資料庫。 */
export function rankWeeklyTop3(rows: WeeklyAggregate[]): WeeklyWinner[] {
  const sorted = [...rows].sort(
    (a, b) =>
      b.completedQuestions - a.completedQuestions ||
      b.correctAnswers - a.correctAnswers ||
      firstCompletedTime(a.firstCompletedAt) - firstCompletedTime(b.firstCompletedAt),
  );
  return sorted.slice(0, 3).map((row, index) => {
    const rank = (index + 1) as 1 | 2 | 3;
    return {
      rank,
      userId: row.userId,
      displayName: row.displayName,
      frameCode: WEEKLY_FRAME_BY_RANK[rank],
      completedQuestions: row.completedQuestions,
      correctAnswers: row.correctAnswers,
    };
  });
}

export interface WeeklySettlementStore {
  hasSettlement(weekKey: string): Promise<boolean>;
  weekAggregates(start: Date, end: Date): Promise<WeeklyAggregate[]>;
  award(input: { weekKey: string; winners: WeeklyWinner[]; detail: string }): Promise<boolean>;
}

export const dbWeeklySettlementStore: WeeklySettlementStore = {
  async hasSettlement(weekKey) {
    const rows = await db.select({ id: weeklyLeaderboardSettlements.id }).from(weeklyLeaderboardSettlements).where(eq(weeklyLeaderboardSettlements.weekKey, weekKey)).limit(1);
    return rows.length > 0;
  },

  async weekAggregates(start, end) {
    return db
      .select({
        userId: examHubUsageLogs.userId,
        displayName: users.displayName,
        completedQuestions: sql<number>`coalesce(sum(${examHubUsageLogs.total}), 0)::int`,
        correctAnswers: sql<number>`coalesce(sum(${examHubUsageLogs.score}), 0)::int`,
        attempts: sql<number>`count(*)::int`,
        firstCompletedAt: sql<Date | null>`min(${examHubUsageLogs.completedAt})`,
      })
      .from(examHubUsageLogs)
      .innerJoin(users, eq(examHubUsageLogs.userId, users.userId))
      .where(
        and(
          eq(examHubUsageLogs.action, "completed"),
          gte(examHubUsageLogs.completedAt, start),
          lt(examHubUsageLogs.completedAt, end),
        ),
      )
      .groupBy(examHubUsageLogs.userId, users.displayName)
      .orderBy(
        desc(sql`coalesce(sum(${examHubUsageLogs.total}), 0)`),
        desc(sql`coalesce(sum(${examHubUsageLogs.score}), 0)`),
        asc(sql`min(${examHubUsageLogs.completedAt})`),
      )
      .limit(500);
  },

  async award({ weekKey, winners, detail }) {
    // 同一個 transaction：先寫結算紀錄（weekKey 唯一是防線，衝突代表
    // 另一邊已結算，回傳 false）；再頒框 + 通知；失敗整筆退回，重跑可再試。
    return db.transaction(async (tx) => {
      const inserted = await tx
        .insert(weeklyLeaderboardSettlements)
        .values({
          weekKey,
          top1UserId: winners[0]?.userId ?? null,
          top2UserId: winners[1]?.userId ?? null,
          top3UserId: winners[2]?.userId ?? null,
          detail,
        })
        .onConflictDoNothing()
        .returning({ id: weeklyLeaderboardSettlements.id });
      if (!inserted[0]) return false;
      for (const w of winners) {
        await tx
          .insert(userAvatarFrames)
          .values({ userId: w.userId, frameCode: w.frameCode, source: "weekly_top3", weekKey })
          .onConflictDoNothing();
        const rankLabel = w.rank === 1 ? "冠軍" : w.rank === 2 ? "亞軍" : "季軍";
        await tx.insert(notifications).values({
          userId: w.userId,
          kind: "weekly_leaderboard",
          title: `🏆 恭喜！你獲得本週排行榜${rankLabel}`,
          body: `你在 ${weekKey} 週排行榜獲得第 ${w.rank} 名，專屬頭像框「${EXCLUSIVE_FRAMES.find((f) => f.code === w.frameCode)?.name ?? w.frameCode}」已發放到你的帳號，去商店裝備它吧！`,
          link: "/shop",
          dedupeKey: `weekly-top3:${weekKey}:${w.userId}`,
        }).onConflictDoNothing();
      }
      return true;
    });
  },
};

function isMissingTableError(err: unknown): boolean {
  if (!err || typeof err !== "object") return false;
  if ((err as { code?: unknown }).code === "42P01") return true;
  const message = err instanceof Error ? err.message : String(err);
  return (
    (message.includes("user_avatar_frames") || message.includes("weekly_leaderboard_settlements")) &&
    message.includes("does not exist")
  );
}

export type WeeklySettlementResult =
  | { ran: true; weekKey: string; winners: WeeklyWinner[]; detail: string }
  | { ran: false; weekKey: string; reason: "already-settled" | "migration-missing"; detail: string };

export async function runWeeklyLeaderboardSettlement(opts: { now?: Date; store?: WeeklySettlementStore } = {}): Promise<WeeklySettlementResult> {
  const now = opts.now ?? new Date();
  const { weekKey, start, end } = weekToSettle(now);
  const store = opts.store ?? dbWeeklySettlementStore;
  let already: boolean;
  try {
    already = await store.hasSettlement(weekKey);
  } catch (err) {
    if (isMissingTableError(err)) {
      return { ran: false, weekKey, reason: "migration-missing", detail: "每週排行榜結算未執行：尚未執行 0191 遷移（頭像框表不存在），請先在 Neon 執行 drizzle/0191_avatar_frames_shop.sql" };
    }
    throw err;
  }
  if (already) {
    return { ran: false, weekKey, reason: "already-settled", detail: `${weekKey} 週已經結算過，不會重複頒框` };
  }
  const aggregates = await store.weekAggregates(start, end);
  const winners = rankWeeklyTop3(aggregates);
  const detail =
    winners.length === 0
      ? `${weekKey} 週結算完成：該週沒有人完成限時段考，無人獲獎`
      : `${weekKey} 週結算完成：${winners.map((w) => `第 ${w.rank} 名 ${w.displayName}（完成 ${w.completedQuestions} 題）`).join("、")}`;
  const awarded = await store.award({ weekKey, winners, detail });
  if (!awarded) {
    return { ran: false, weekKey, reason: "already-settled", detail: `${weekKey} 週已經結算過（另一邊先完成），不會重複頒框` };
  }
  return { ran: true, weekKey, winners, detail };
}

/** 最近一次結算的摘要（給管理後台看）；沒跑過或表不存在回傳 null。 */
export async function getWeeklySettlementSummary(): Promise<{ weekKey: string; settledAt: string | null; winners: number } | null> {
  try {
    const latest = await db
      .select({ weekKey: weeklyLeaderboardSettlements.weekKey, settledAt: weeklyLeaderboardSettlements.settledAt })
      .from(weeklyLeaderboardSettlements)
      .orderBy(desc(weeklyLeaderboardSettlements.settledAt))
      .limit(1);
    const row = latest[0];
    if (!row) return null;
    const count = await db
      .select({ c: sql<number>`count(*)::int` })
      .from(userAvatarFrames)
      .where(and(eq(userAvatarFrames.source, "weekly_top3"), eq(userAvatarFrames.weekKey, row.weekKey)));
    return { weekKey: row.weekKey, settledAt: row.settledAt?.toISOString() ?? null, winners: count[0]?.c ?? 0 };
  } catch (err) {
    if (isMissingTableError(err)) return null;
    throw err;
  }
}
