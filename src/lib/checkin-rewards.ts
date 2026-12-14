/**
 * Daily check-in Nova rewards (Wei 2026-12-14: 越多天越多，一個月簽滿 1000).
 *
 * Calendar-month cycle, reward by nth check-in of the month:
 *   days 1-7: +10, 8-14: +15, 15-21: +20, 22-28: +25, 29-31: +30
 * Milestones: 7th +50, 14th +80, 21st +120.
 * Uninterrupted full month (signed every day, no miss) gives an EXTRA
 * +1000 Nova on top of daily + milestone rewards (Wei 2026-12-14).
 * Full-month totals: 28d 1740, 29d 1770, 30d 1800, 31d 1830.
 * A missed day means no full-attendance bonus; milestones still count
 * by number of check-ins, streak resets.
 */
export const CHECKIN_FULL_BONUS = 1000;
export const CHECKIN_MILESTONES: Record<number, number> = { 7: 50, 14: 80, 21: 120 };

export function daysInMonth(year: number, month: number): number {
  return new Date(Date.UTC(year, month, 0)).getUTCDate();
}

export function checkinDailyReward(nth: number): number {
  if (nth <= 7) return 10;
  if (nth <= 14) return 15;
  if (nth <= 21) return 20;
  if (nth <= 28) return 25;
  return 30;
}

export function checkinFullBonus(): number {
  return CHECKIN_FULL_BONUS;
}
export function checkinMonthMaxTotal(days: number): number {
  let sum = CHECKIN_FULL_BONUS;
  for (let n = 1; n <= days; n++) sum += checkinDailyReward(n) + (CHECKIN_MILESTONES[n] ?? 0);
  return sum;
}

/** Reward for the nth check-in; fullBonus only when it completes full attendance. */
export function checkinReward(nth: number, days: number, fullAttendance: boolean): { daily: number; milestone: number; fullBonus: number; total: number } {
  const daily = checkinDailyReward(nth);
  const milestone = CHECKIN_MILESTONES[nth] ?? 0;
  const fullBonus = fullAttendance && nth === days ? CHECKIN_FULL_BONUS : 0;
  return { daily, milestone, fullBonus, total: daily + milestone + fullBonus };
}

export function nextMilestone(count: number): { at: number; bonus: number } | null {
  for (const at of [7, 14, 21]) if (count < at) return { at, bonus: CHECKIN_MILESTONES[at] };
  return null;
}

/** Consecutive-day streak ending today (or yesterday if not yet signed today). */
export function checkinStreak(signedDates: Set<string>, today: string): number {
  const cursor = new Date(`${today}T00:00:00Z`);
  if (!signedDates.has(today)) cursor.setUTCDate(cursor.getUTCDate() - 1);
  let streak = 0;
  while (signedDates.has(cursor.toISOString().slice(0, 10))) {
    streak++;
    cursor.setUTCDate(cursor.getUTCDate() - 1);
  }
  return streak;
}
