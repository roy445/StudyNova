/**
 * My-page gift box: daily free lottery.
 *
 * The prize table lives in the platformSettings KV table under the
 * `giftbox_prizes` key as `{ prizes: GiftPrize[] }` so an admin can edit it
 * without a deploy. When the key was never saved, DEFAULT_GIFT_PRIZES applies.
 * Probabilities are public: the gift box UI shows the full table.
 *
 * This module is pure (no db, no node imports) so client components can
 * import the defaults and the parser. The weighted roll takes its randomness
 * as a parameter; the server passes crypto.randomInt, tests pass a stub.
 *
 * Only three grant kinds exist (nova / xp / membership days). A prize may
 * carry more than one amount (e.g. Nova + XP); the server grants every
 * amount present on the rolled tier.
 */

export type GiftPrizeKind = "nova" | "xp" | "membership";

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
 * (2026-12-05 "獎勵你幫我分配"). Expected value per open:
 * ~30.5 Nova + ~12.5 XP + ~0.11 PRO days.
 */
export const DEFAULT_GIFT_PRIZES: GiftPrize[] = [
  { id: "nova-10", label: "Nova +10", kind: "nova", nova: 10, probability: 40 },
  { id: "nova-30", label: "Nova +30", kind: "nova", nova: 30, probability: 25 },
  { id: "nova-60", label: "Nova +60", kind: "nova", nova: 60, probability: 15 },
  { id: "nova-100-xp-50", label: "Nova +100、XP +50", kind: "nova", nova: 100, xp: 50, probability: 10 },
  { id: "xp-150", label: "XP +150", kind: "xp", xp: 150, probability: 5 },
  { id: "pro-1", label: "Nova Pro 1 天", kind: "membership", days: 1, probability: 3 },
  { id: "pro-3", label: "Nova Pro 3 天", kind: "membership", days: 3, probability: 1.5 },
  { id: "pro-7", label: "Nova Pro 7 天", kind: "membership", days: 7, probability: 0.5 },
];

const KINDS: GiftPrizeKind[] = ["nova", "xp", "membership"];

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
 * probability, or probabilities that do not sum to 100).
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
    if (nova === undefined && xp === undefined && days === undefined) return null;
    prizes.push({ id: row.id, label: row.label, kind: row.kind as GiftPrizeKind, ...(nova !== undefined ? { nova } : {}), ...(xp !== undefined ? { xp } : {}), ...(days !== undefined ? { days } : {}), probability: row.probability });
  }
  if (Math.abs(giftPrizesTotal(prizes) - 100) > 0.001) return null;
  return prizes;
}

/** Human-readable reward line, e.g. "Nova +100、XP +50" / "Nova Pro 7 天". */
export function prizeRewardText(prize: GiftPrize): string {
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
