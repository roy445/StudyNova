/**
 * Pure helpers for the IELTS / TOEIC immersive zones (Phase 1).
 * No I/O, no React — unit-tested in tests/zone-shell.test.ts.
 * All dates are Asia/Taipei calendar dates ("YYYY-MM-DD").
 */

/** "YYYY-MM-DD" for a Date in the Asia/Taipei timezone. */
export function taipeiDateStr(date: Date): string {
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Taipei", year: "numeric", month: "2-digit", day: "2-digit" }).format(date);
}

/** Today's Taipei date. */
export function taipeiTodayStr(now = new Date()): string {
  return taipeiDateStr(now);
}

/** Whole days from today (Taipei) until `dateStr` ("YYYY-MM-DD"). Null when unparseable. */
export function daysUntilExam(dateStr: string, todayStr = taipeiTodayStr()): number | null {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(dateStr)) return null;
  const target = Date.parse(`${dateStr}T00:00:00+08:00`);
  const today = Date.parse(`${todayStr}T00:00:00+08:00`);
  if (!Number.isFinite(target) || !Number.isFinite(today)) return null;
  return Math.round((target - today) / 86_400_000);
}

/**
 * Consecutive-day streak ending today (or yesterday, if today has no
 * activity yet — the streak is still alive until the day ends).
 * `activeDates` are "YYYY-MM-DD" strings; duplicates are harmless.
 */
export function computeStreak(activeDates: readonly string[], todayStr = taipeiTodayStr()): number {
  const set = new Set(activeDates);
  // Start from today; if today is empty, start from yesterday.
  let cursor = Date.parse(`${todayStr}T00:00:00+08:00`);
  if (!set.has(todayStr)) cursor -= 86_400_000;
  let streak = 0;
  for (;;) {
    // Format in Taipei time: cursor is a Taipei-midnight instant, and
    // toISOString() would render it as the previous UTC day.
    const day = taipeiDateStr(new Date(cursor));
    if (!set.has(day)) break;
    streak += 1;
    cursor -= 86_400_000;
  }
  return streak;
}

/** Daily goal for a zone — a constant, not per-user configurable. */
export const ZONE_DAILY_GOAL = {
  /** Distinct listening sets completed today. */
  listeningSets: 3,
  /** Vocab words reviewed today (FSRS lastReviewedAt). */
  vocabWords: 10,
  /** VOA daily listening completed today (1 = done). */
  voa: 1,
  /** Distinct reading passages completed today (Phase 2). */
  readingSets: 1,
} as const;

/** Exact goal text shown on zone pages: 3 listening + 10 vocab + 1 VOA + 1 reading. */
export const ZONE_DAILY_GOAL_TEXT =
  "每天：完成 3 份聽力・複習 10 個單字・完成 1 篇 VOA・完成 1 篇閱讀";

export type ZoneDailyGoalProgress = {
  listeningSets: number;
  vocabWords: number;
  voaDone: boolean;
  /** Distinct reading passages completed today. */
  readingSets: number;
  /** 0..4 sub-goals fully met. */
  doneCount: number;
  /** 0..100 overall (each sub-goal contributes proportionally, capped). */
  pct: number;
};

/**
 * Pure daily-goal progress from already-measured counts (existing data only).
 * `readingSetsToday` is optional so Phase 1 callers (3 args) keep working;
 * it defaults to 0 (reading not done yet today).
 */
export function computeDailyGoalProgress(input: { listeningSetsToday: number; vocabWordsToday: number; voaDone: boolean; readingSetsToday?: number }): ZoneDailyGoalProgress {
  const listeningSets = Math.max(0, input.listeningSetsToday);
  const vocabWords = Math.max(0, input.vocabWordsToday);
  const voaDone = input.voaDone;
  const readingSets = Math.max(0, input.readingSetsToday ?? 0);
  const listeningRatio = Math.min(1, listeningSets / ZONE_DAILY_GOAL.listeningSets);
  const vocabRatio = Math.min(1, vocabWords / ZONE_DAILY_GOAL.vocabWords);
  const voaRatio = voaDone ? 1 : 0;
  const readingRatio = Math.min(1, readingSets / ZONE_DAILY_GOAL.readingSets);
  const doneCount =
    (listeningSets >= ZONE_DAILY_GOAL.listeningSets ? 1 : 0) +
    (vocabWords >= ZONE_DAILY_GOAL.vocabWords ? 1 : 0) +
    (voaDone ? 1 : 0) +
    (readingSets >= ZONE_DAILY_GOAL.readingSets ? 1 : 0);
  return {
    listeningSets,
    vocabWords,
    voaDone,
    readingSets,
    doneCount,
    pct: Math.round(((listeningRatio + vocabRatio + voaRatio + readingRatio) / 4) * 100),
  };
}
