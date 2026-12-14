import { and, eq, like } from "drizzle-orm";
import { db } from "@/db";
import { novaTransactions, users } from "@/db/schema";
import { checkinMonthMaxTotal, checkinReward, checkinStreak, daysInMonth, nextMilestone } from "@/lib/checkin-rewards";
import { grantNova, novaBalance } from "./economy";

/**
 * Daily check-in stored as Nova ledger rows (source=daily_checkin,
 * idempotencyKey=checkin:<userId>:<taipei-date>) — no new table needed,
 * idempotent per Taipei day via grantNova.
 */
export function taipeiToday(now = new Date()): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Taipei", year: "numeric", month: "2-digit", day: "2-digit" }).format(now);
}

async function monthRows(userId: string, monthPrefix: string) {
  return db.select({ key: novaTransactions.idempotencyKey, amount: novaTransactions.amount })
    .from(novaTransactions)
    .where(and(eq(novaTransactions.userId, userId), eq(novaTransactions.source, "daily_checkin"), like(novaTransactions.idempotencyKey, `checkin:${userId}:${monthPrefix}-%`)));
}

export async function checkinStatus(userId: string, now = new Date()) {
  const today = taipeiToday(now);
  const [year, month, day] = today.split("-").map(Number);
  const days = daysInMonth(year, month);
  const rows = await monthRows(userId, today.slice(0, 7));
  const signedDates = new Set(rows.map((r) => r.key.slice(-10)));
  const signedToday = signedDates.has(today);
  const count = signedDates.size;
  const earnedThisMonth = rows.reduce((s, r) => s + r.amount, 0);
  const nextNth = count + 1;
  const fullPossible = count === day - 1 || (signedToday && count === day);
  const todayReward = signedToday ? null : checkinReward(nextNth, days, fullPossible && nextNth === days);
  return {
    today, daysInMonth: days, dayOfMonth: day, signedToday, count,
    streak: checkinStreak(signedDates, today),
    earnedThisMonth, monthTotal: checkinMonthMaxTotal(days), fullBonus: 1000,
    todayReward: todayReward?.total ?? 0,
    nextMilestone: nextMilestone(count),
    fullAttendancePossible: fullPossible,
    signedDates: [...signedDates].sort(),
  };
}

export async function doCheckin(userId: string, now = new Date()) {
  const status = await checkinStatus(userId, now);
  if (status.signedToday) return { ...status, alreadySigned: true, granted: 0, balance: await novaBalance(userId) };
  const nth = status.count + 1;
  const reward = checkinReward(nth, status.daysInMonth, status.fullAttendancePossible && nth === status.daysInMonth);
  const parts = [`每日簽到第 ${nth} 天 +${reward.daily}`];
  if (reward.milestone) parts.push(`連續里程碑 +${reward.milestone}`);
  if (reward.fullBonus) parts.push(`全月不中斷全勤獎勵 +${reward.fullBonus}`);
  const res = await grantNova({
    userId, amount: reward.total, reason: parts.join("，"),
    source: "daily_checkin", idempotencyKey: `checkin:${userId}:${status.today}`,
  });
  const after = await checkinStatus(userId, now);
  return { ...after, alreadySigned: !res.applied, granted: res.applied ? reward.total : 0, balance: res.balance };
}

/** Admin: everyone's check-in status for a month (Wei 2026-12-14). */
export async function adminCheckins(monthPrefix: string, now = new Date()) {
  const today = taipeiToday(now);
  const [year, month] = monthPrefix.split("-").map(Number);
  const days = daysInMonth(year, month);
  const rows = await db.select({
    userId: novaTransactions.userId, key: novaTransactions.idempotencyKey,
    amount: novaTransactions.amount, displayName: users.displayName, novaId: users.novaId,
  }).from(novaTransactions)
    .innerJoin(users, eq(users.userId, novaTransactions.userId))
    .where(and(eq(novaTransactions.source, "daily_checkin"), like(novaTransactions.idempotencyKey, `checkin:%:${monthPrefix}-%`)));
  const byUser = new Map<string, { userId: string; displayName: string; novaId: string; signedDates: string[]; earned: number }>();
  for (const r of rows) {
    const entry = byUser.get(r.userId) ?? { userId: r.userId, displayName: r.displayName, novaId: r.novaId, signedDates: [], earned: 0 };
    entry.signedDates.push(r.key.slice(-10));
    entry.earned += r.amount;
    byUser.set(r.userId, entry);
  }
  const list = [...byUser.values()].map((u) => {
    const set = new Set(u.signedDates);
    return {
      ...u, signedDates: [...set].sort(), count: set.size,
      signedToday: set.has(today),
      streak: checkinStreak(set, today),
      fullMonth: set.size === days,
    };
  }).sort((a, b) => b.count - a.count || b.streak - a.streak);
  return { month: monthPrefix, daysInMonth: days, today, totalUsers: list.length, signedTodayCount: list.filter((u) => u.signedToday).length, fullMonthCount: list.filter((u) => u.fullMonth).length, users: list };
}
