/**
 * Gift box EVENTS (admin-sent, FLUXKIT-style) — replaces the old daily
 * free draw (2026-12-06).
 *
 * An event is announced by the admin first (announcement title + body so
 * users look forward to it), then sent at irregular times. During the event
 * dates the box opens every day from `dailyOpenTime` (default 20:00) until
 * 23:59 Asia/Taipei; outside that window the UI shows a countdown to the
 * next opening. One draw per user per event (maxDrawsPerUser, default 1).
 * No live event = no draw; the UI shows the next announced event instead.
 *
 * The prize table lives on the event row (prizes JSONB), validated to sum
 * to exactly 100%. The platformSettings KV key `giftbox_prizes` survives
 * only as the DEFAULT table new events are prefilled from. Probabilities
 * are public: the gift box UI shows the full table.
 *
 * Only real grant kinds exist (nova / xp / membership days /
 * membership_permanent). A prize may carry more than one amount (e.g.
 * Nova + XP); the server grants every amount present on the rolled tier.
 * Permanent Pro is a real tier "pro" with expiresAt null — never a huge
 * day count.
 *
 * This module is pure (no db, no node imports) so client components can
 * import the defaults and the parser. The weighted roll takes its
 * randomness as a parameter; the server passes crypto.randomInt, tests
 * pass a stub.
 */

export type GiftPrizeKind = "nova" | "xp" | "membership" | "membership_permanent";

export type GiftPrize = {
  id: string;
  label: string;
  kind: GiftPrizeKind;
  nova?: number;
  xp?: number;
  days?: number;
  /** Percent, e.g. 40, 1.5, 0.5. The whole table must sum to 100. */
  probability: number;
};

export const GIFTBOX_PRIZES_KEY = "giftbox_prizes";

/**
 * The default prize table, allocated by Muse per Wei's delegation
 * (2026-12-05). The grand prize is PERMANENT Nova Pro (0.5%).
 * Expected value per open: ~30.5 Nova + ~12.5 XP + ~0.08 PRO days
 * (plus a 0.5% shot at permanent Pro).
 */
export const DEFAULT_GIFT_PRIZES: GiftPrize[] = [
  { id: "nova-10", label: "Nova +10", kind: "nova", nova: 10, probability: 40 },
  { id: "nova-30", label: "Nova +30", kind: "nova", nova: 30, probability: 25 },
  { id: "nova-60", label: "Nova +60", kind: "nova", nova: 60, probability: 15 },
  { id: "nova-100-xp-50", label: "Nova +100、XP +50", kind: "nova", nova: 100, xp: 50, probability: 10 },
  { id: "xp-150", label: "XP +150", kind: "xp", xp: 150, probability: 5 },
  { id: "pro-1", label: "Nova Pro 1 天", kind: "membership", days: 1, probability: 3 },
  { id: "pro-3", label: "Nova Pro 3 天", kind: "membership", days: 3, probability: 1.5 },
  { id: "pro-permanent", label: "Nova Pro 永久", kind: "membership_permanent", probability: 0.5 },
];

export type GiftEventStatus = "draft" | "scheduled" | "live" | "ended";

export const GIFT_EVENT_STATUSES: GiftEventStatus[] = ["draft", "scheduled", "live", "ended"];

export type GiftEventInput = {
  title: string;
  announcementTitle: string;
  announcementBody: string;
  startDate: string; // YYYY-MM-DD, Asia/Taipei, inclusive
  endDate: string; // YYYY-MM-DD, Asia/Taipei, inclusive
  dailyOpenTime: string; // "HH:MM", Asia/Taipei
  maxDrawsPerUser: number;
  prizes: GiftPrize[];
};

export type GiftEventWindowState = "upcoming" | "waiting" | "open" | "ended";

export type GiftEventWindow = {
  state: GiftEventWindowState;
  /** ISO timestamp of the next opening (Taipei time), null when open/ended. */
  nextOpenAt: string | null;
  /** "HH:MM" display of today's opening time. */
  opensAt: string;
  /** ISO timestamp when today's window closes (23:59 Taipei), null when not in range. */
  closesAt: string | null;
};

const KINDS: GiftPrizeKind[] = ["nova", "xp", "membership", "membership_permanent"];

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function asPositiveInt(value: unknown): number | undefined {
  if (typeof value !== "number" || !Number.isInteger(value) || value <= 0) return undefined;
  return value;
}

export function giftPrizesTotal(prizes: GiftPrize[]): number {
  return prizes.reduce((sum, prize) => sum + prize.probability, 0);
}

/**
 * Validate a stored prize table. Accepts the KV shape `{ prizes: [...] }`
 * or a bare array. Returns the cleaned table, or null when anything is
 * wrong (bad shape, duplicate id, bad kind, non-positive amounts or
 * probability, or probabilities that do not sum to 100). The
 * `membership_permanent` kind needs no amount — it is a flag.
 */
export function parseGiftPrizes(value: unknown): GiftPrize[] | null {
  const raw = isRecord(value) ? value.prizes : value;
  if (!Array.isArray(raw) || raw.length === 0) return null;
  const seen = new Set<string>();
  const prizes: GiftPrize[] = [];
  for (const row of raw) {
    if (!isRecord(row)) return null;
    if (typeof row.id !== "string" || row.id.trim() === "") return null;
    if (seen.has(row.id)) return null;
    seen.add(row.id);
    if (typeof row.label !== "string" || row.label.trim() === "") return null;
    if (typeof row.kind !== "string" || !(KINDS as string[]).includes(row.kind)) return null;
    if (typeof row.probability !== "number" || !Number.isFinite(row.probability) || row.probability <= 0 || row.probability > 100) return null;
    const nova = row.nova === undefined ? undefined : asPositiveInt(row.nova);
    const xp = row.xp === undefined ? undefined : asPositiveInt(row.xp);
    const days = row.days === undefined ? undefined : asPositiveInt(row.days);
    if (row.nova !== undefined && nova === undefined) return null;
    if (row.xp !== undefined && xp === undefined) return null;
    if (row.days !== undefined && days === undefined) return null;
    if (nova === undefined && xp === undefined && days === undefined && row.kind !== "membership_permanent") return null;
    prizes.push({ id: row.id, label: row.label, kind: row.kind as GiftPrizeKind, ...(nova !== undefined ? { nova } : {}), ...(xp !== undefined ? { xp } : {}), ...(days !== undefined ? { days } : {}), probability: row.probability });
  }
  if (Math.abs(giftPrizesTotal(prizes) - 100) > 0.001) return null;
  return prizes;
}

/** Human-readable reward line, e.g. "Nova +100、XP +50" / "Nova Pro 永久". */
export function prizeRewardText(prize: GiftPrize): string {
  if (prize.kind === "membership_permanent") return "Nova Pro 永久";
  const parts: string[] = [];
  if (prize.nova) parts.push(`Nova +${prize.nova}`);
  if (prize.xp) parts.push(`XP +${prize.xp}`);
  if (prize.days) parts.push(`Nova Pro ${prize.days} 天`);
  return parts.join("、") || prize.label;
}

/**
 * Weighted roll. `randInt(max)` must return an integer in [0, max).
 * Probabilities are compared in hundredths so 1.5% / 0.5% tiers are exact.
 * Throws on an empty or invalid table — callers must parse first.
 */
export function rollGiftPrize(prizes: GiftPrize[], randInt: (max: number) => number): GiftPrize {
  if (prizes.length === 0) throw new Error("禮物盒獎品表是空的");
  const totalHundredths = Math.round(giftPrizesTotal(prizes) * 100);
  if (totalHundredths <= 0) throw new Error("禮物盒獎品機率無效");
  let roll = randInt(totalHundredths);
  for (const prize of prizes) {
    roll -= Math.round(prize.probability * 100);
    if (roll < 0) return prize;
  }
  return prizes[prizes.length - 1];
}

/* ------------------------------------------------- event window (Taipei) */

const TAIPEI_OFFSET_MS = 480 * 60_000; // Asia/Taipei = UTC+8

/** Taipei calendar date + minutes since midnight for a moment. */
export function taipeiParts(now: Date): { date: string; minutes: number } {
  const t = new Date(now.getTime() + TAIPEI_OFFSET_MS);
  return { date: t.toISOString().slice(0, 10), minutes: t.getUTCHours() * 60 + t.getUTCMinutes() };
}

/** "HH:MM" -> minutes since midnight, or null when invalid. */
export function parseDailyOpenTime(value: unknown): number | null {
  if (typeof value !== "string") return null;
  const match = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(value);
  if (!match) return null;
  return Number(match[1]) * 60 + Number(match[2]);
}

export function isDateStr(value: unknown): value is string {
  return typeof value === "string" && /^\d{4}-\d{2}-\d{2}$/.test(value) && !Number.isNaN(Date.parse(`${value}T00:00:00Z`));
}

/** ISO timestamp for a Taipei date + "HH:MM" wall time. */
export function taipeiDateTimeIso(date: string, hm: string): string {
  return new Date(Date.parse(`${date}T${hm}:00+08:00`)).toISOString();
}

/**
 * Where an event's draw window is right now (Asia/Taipei).
 * - upcoming: today is before startDate (next opening = startDate at dailyOpenTime)
 * - waiting: today is in range but before dailyOpenTime (next opening = today)
 * - open: today is in range and past dailyOpenTime (closes 23:59 Taipei)
 * - ended: today is after endDate
 * Date ranges are inclusive. `now` defaults to the current moment.
 */
export function giftEventWindow(
  event: { startDate: string; endDate: string; dailyOpenTime: string },
  now = new Date(),
): GiftEventWindow {
  const openMinutes = parseDailyOpenTime(event.dailyOpenTime) ?? 20 * 60;
  const opensAt = `${String(Math.floor(openMinutes / 60)).padStart(2, "0")}:${String(openMinutes % 60).padStart(2, "0")}`;
  const { date: today, minutes } = taipeiParts(now);
  if (today < event.startDate) {
    return { state: "upcoming", nextOpenAt: taipeiDateTimeIso(event.startDate, opensAt), opensAt, closesAt: null };
  }
  if (today > event.endDate) {
    return { state: "ended", nextOpenAt: null, opensAt, closesAt: null };
  }
  if (minutes < openMinutes) {
    return { state: "waiting", nextOpenAt: taipeiDateTimeIso(today, opensAt), opensAt, closesAt: taipeiDateTimeIso(today, "23:59") };
  }
  return { state: "open", nextOpenAt: null, opensAt, closesAt: taipeiDateTimeIso(today, "23:59") };
}

/**
 * An event can be drawn from when its status is scheduled/live and today
 * is inside its date range. Draft and ended events never open; no worker
 * is needed — a scheduled event whose startDate has arrived opens on its
 * own at the daily open time.
 */
export function isGiftEventActive(event: { status: string; startDate: string; endDate: string }, now = new Date()): boolean {
  if (event.status !== "scheduled" && event.status !== "live") return false;
  const { date: today } = taipeiParts(now);
  return today >= event.startDate && today <= event.endDate;
}
