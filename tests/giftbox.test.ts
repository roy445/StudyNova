import { readFile } from "node:fs/promises";
import { describe, expect, it } from "vitest";
import {
  DEFAULT_GIFT_PRIZES,
  giftPrizesTotal,
  normalizeGiftPrize,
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
    expect(DEFAULT_GIFT_PRIZES.find((p) => p.id === "nova-100-xp-50")).toMatchObject({ combo: true, nova: 100, xp: 50 });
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

describe("gift box kind-only prizes (combo is explicit opt-in)", () => {
  const filler = { id: "filler", label: "Nova +10", kind: "nova", nova: 10, probability: 50 };

  it("strips non-kind amounts from non-combo rows of every kind", () => {
    const parsed = parseGiftPrizes([
      { id: "a", label: "A", kind: "nova", nova: 10, xp: 999, days: 30, probability: 25 },
      { id: "b", label: "B", kind: "xp", xp: 20, nova: 999, days: 30, probability: 25 },
      { id: "c", label: "C", kind: "membership", days: 3, nova: 999, xp: 999, probability: 25 },
      { id: "d", label: "D", kind: "membership_permanent", nova: 999, xp: 999, days: 999, probability: 25 },
    ]);
    expect(parsed).toEqual([
      { id: "a", label: "A", kind: "nova", nova: 10, probability: 25 },
      { id: "b", label: "B", kind: "xp", xp: 20, probability: 25 },
      { id: "c", label: "C", kind: "membership", days: 3, probability: 25 },
      { id: "d", label: "D", kind: "membership_permanent", probability: 25 },
    ]);
  });

  it("rejects a row whose own kind amount is missing, even if another amount is present", () => {
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "nova", xp: 50, probability: 100 }])).toBeNull();
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "xp", days: 3, probability: 100 }])).toBeNull();
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "membership", nova: 50, probability: 100 }])).toBeNull();
    // combo does not excuse a missing kind amount either
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "nova", combo: true, xp: 50, probability: 100 }])).toBeNull();
  });

  it("keeps extra amounts only for explicit combo rows, and validates them", () => {
    const parsed = parseGiftPrizes([
      { id: "a", label: "A", kind: "nova", combo: true, nova: 100, xp: 50, days: 2, probability: 50 },
      filler,
    ]);
    expect(parsed?.[0]).toEqual({ id: "a", label: "A", kind: "nova", combo: true, nova: 100, xp: 50, days: 2, probability: 50 });
    expect(prizeRewardText(parsed![0])).toBe("Nova +100、XP +50、Nova Pro 2 天");
    // an explicit combo extra must be a positive integer
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "nova", combo: true, nova: 10, xp: 0, probability: 100 }])).toBeNull();
    expect(parseGiftPrizes([{ id: "a", label: "A", kind: "nova", combo: "yes", nova: 10, probability: 100 }])).toBeNull();
    // combo: false is canonicalised away and its extras stripped
    expect(
      parseGiftPrizes([{ id: "a", label: "A", kind: "nova", combo: false, nova: 10, xp: 50, probability: 100 }]),
    ).toEqual([{ id: "a", label: "A", kind: "nova", nova: 10, probability: 100 }]);
  });

  it("permanent Pro preview is accurate: stray amounts neither shown nor kept, combo extras shown, days never", () => {
    const dirty = { id: "d", label: "D", kind: "membership_permanent" as const, nova: 999, xp: 999, days: 999, probability: 1 };
    expect(normalizeGiftPrize(dirty)).toEqual({ id: "d", label: "D", kind: "membership_permanent", probability: 1 });
    expect(prizeRewardText(dirty)).toBe("Nova Pro 永久");
    const combo = { ...dirty, combo: true, nova: 50, xp: 20 };
    expect(normalizeGiftPrize(combo)).toEqual({
      id: "d", label: "D", kind: "membership_permanent", combo: true, nova: 50, xp: 20, probability: 1,
    });
    expect(prizeRewardText(combo)).toBe("Nova Pro 永久、Nova +50、XP +20");
  });

  it("normalizeGiftPrize and prizeRewardText agree for dirty non-combo rows", () => {
    const dirty = { id: "a", label: "A", kind: "xp" as const, xp: 20, nova: 999, days: 30, probability: 10 };
    expect(normalizeGiftPrize(dirty)).toEqual({ id: "a", label: "A", kind: "xp", xp: 20, probability: 10 });
    expect(prizeRewardText(dirty)).toBe("XP +20");
    expect(prizeRewardText({ id: "a", label: "A", kind: "nova", probability: 10 })).toBe("（尚未填獎勵數量）");
  });

  it("the default table is kind-only except its one explicit combo tier", () => {
    for (const prize of DEFAULT_GIFT_PRIZES) {
      expect(normalizeGiftPrize(prize)).toEqual(prize);
      if (!prize.combo) {
        const amounts = [prize.nova, prize.xp, prize.days].filter((v) => v !== undefined);
        expect(amounts).toHaveLength(prize.kind === "membership_permanent" ? 0 : 1);
      }
    }
    expect(DEFAULT_GIFT_PRIZES.filter((p) => p.combo)).toHaveLength(1);
  });

  it("admin editor shows only the kind field by default and normalizes payloads; routes grant kind-only", async () => {
    const page = await readFile("src/app/admin/giftbox/page.tsx", "utf8");
    expect(page).toContain('const showNova = prize.kind === "nova" || prize.combo === true;');
    expect(page).toContain('const showXp = prize.kind === "xp" || prize.combo === true;');
    expect(page).toContain('prize.kind !== "membership_permanent"');
    expect(page).toContain("組合獎勵");
    expect(page).toContain("prizes: form.prizes.map(normalizeGiftPrize)");
    expect(page).toContain("prizes: prizes.map(normalizeGiftPrize)");
    expect(page).toContain("prizes: form.prizes.map(normalizeGiftPrize),\n        window:");
    const routes = await readFile("src/server/routes/giftbox-routes.ts", "utf8");
    expect(routes).toContain("normalizeGiftPrize(rollGiftPrize(");
    expect(routes).toContain('prize.nova && grantsKind("nova")');
    expect(routes).toContain('prize.xp && grantsKind("xp")');
    expect(routes).toContain('prize.days && grantsKind("membership")');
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
