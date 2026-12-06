import { readFile } from "node:fs/promises";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_GIFT_PRIZES,
  giftPrizesTotal,
  parseGiftPrizes,
  prizeRewardText,
  rollGiftPrize,
} from "@/server/giftbox";

/** Deterministic pseudo-random int in [0, max), for distribution tests. */
function lcg(seed: number) {
  let s = seed;
  return (max: number) => {
    s = (s * 1103515245 + 12345) % 2147483648;
    return Math.floor((s / 2147483648) * max);
  };
}

describe("gift box prize table", () => {
  it("defaults to the 8 allocated tiers summing to 100%", () => {
    expect(DEFAULT_GIFT_PRIZES).toHaveLength(8);
    expect(giftPrizesTotal(DEFAULT_GIFT_PRIZES)).toBeCloseTo(100, 6);
    expect(Object.fromEntries(DEFAULT_GIFT_PRIZES.map((p) => [p.id, p.probability]))).toEqual({
      "nova-10": 40,
      "nova-30": 25,
      "nova-60": 15,
      "nova-100-xp-50": 10,
      "xp-150": 5,
      "pro-1": 3,
      "pro-3": 1.5,
      "pro-permanent": 0.5,
    });
    expect(DEFAULT_GIFT_PRIZES.find((p) => p.id === "nova-100-xp-50")).toMatchObject({ nova: 100, xp: 50 });
    expect(DEFAULT_GIFT_PRIZES.find((p) => p.id === "pro-permanent")).toMatchObject({ kind: "membership_permanent" });
  });

  it("rejects tables whose probabilities do not sum to 100", () => {
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "nova", nova: 10, probability: 99 }])).toBeNull();
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "nova", nova: 10, probability: 100.5 }])).toBeNull();
    expect(parseGiftPrizes([])).toBeNull();
    expect(parseGiftPrizes(null)).toBeNull();
    expect(parseGiftPrizes("nope")).toBeNull();
  });

  it("rejects duplicate ids, bad kinds, and rows without a reward", () => {
    const base = { label: "A", kind: "nova", nova: 10, probability: 50 };
    expect(parseGiftPrizes([{ ...base, id: "a" }, { ...base, id: "a", probability: 50 }])).toBeNull();
    expect(parseGiftPrizes([{ ...base, id: "a", kind: "word-pack", probability: 100 }])).toBeNull();
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "nova", probability: 100 }])).toBeNull();
    expect(parseGiftPrizes([{ ...base, id: "a", nova: 0, probability: 100 }])).toBeNull();
    expect(parseGiftPrizes([{ ...base, id: "a", nova: 10.5, probability: 100 }])).toBeNull();
    expect(parseGiftPrizes([{ ...base, id: "a", probability: 0 }])).toBeNull();
  });

  it("accepts the KV shape { prizes: [...] } and a bare array", () => {
    expect(parseGiftPrizes({ prizes: DEFAULT_GIFT_PRIZES })).toEqual(DEFAULT_GIFT_PRIZES);
    expect(parseGiftPrizes(DEFAULT_GIFT_PRIZES)).toEqual(DEFAULT_GIFT_PRIZES);
  });

  it("describes each reward honestly from its amounts", () => {
    expect(prizeRewardText(DEFAULT_GIFT_PRIZES[3])).toBe("Nova +100、XP +50");
    expect(prizeRewardText(DEFAULT_GIFT_PRIZES[4])).toBe("XP +150");
    expect(prizeRewardText(DEFAULT_GIFT_PRIZES[7])).toBe("Nova Pro 永久");
  });
});

describe("gift box weighted roll", () => {
  it("only ever returns a configured tier", () => {
    const rand = lcg(42);
    const ids = new Set(DEFAULT_GIFT_PRIZES.map((p) => p.id));
    for (let i = 0; i < 2000; i += 1) {
      expect(ids.has(rollGiftPrize(DEFAULT_GIFT_PRIZES, rand).id)).toBe(true);
    }
  });

  it("reaches every tier, including the 0.5% grand prize", () => {
    // Cumulative hundredths: 0-3999, 4000-6499, 6500-7999, 8000-8999,
    // 9000-9499, 9500-9799, 9800-9949, 9950-9999 (permanent Pro).
    const probes: Array<[number, string]> = [
      [0, "nova-10"],
      [4000, "nova-30"],
      [6500, "nova-60"],
      [8000, "nova-100-xp-50"],
      [9000, "xp-150"],
      [9500, "pro-1"],
      [9800, "pro-3"],
      [9950, "pro-permanent"],
      [9999, "pro-permanent"],
    ];
    for (const [value, id] of probes) {
      expect(rollGiftPrize(DEFAULT_GIFT_PRIZES, () => value).id).toBe(id);
    }
  });

  it("throws on an empty or invalid table", () => {
    expect(() => rollGiftPrize([], () => 0)).toThrow();
  });
});

describe("gift box release migration", () => {
  it("creates the claims table with a one-claim-per-user-per-day constraint", async () => {
    const sql = await readFile("drizzle/0142_giftbox_claims.sql", "utf8");
    expect(sql).toMatch(/CREATE TABLE IF NOT EXISTS "giftbox_claims"/i);
    expect(sql).toMatch(/UNIQUE \("user_id", "claim_date"\)/i);
    expect(sql).not.toMatch(/DROP TABLE|DROP COLUMN/i);
  });

  it("is included in the release migration runner", async () => {
    const runner = await readFile("scripts/apply-release-migrations.mjs", "utf8");
    expect(runner).toContain('"0142_giftbox_claims.sql"');
  });
});
