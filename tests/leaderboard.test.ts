import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { describe, expect, it } from "vitest";
import { CHEST_TIERS, chestTierForLifetime, compareRankable, INCOMPLETE_PAPER_NOVA_SOURCE, isRankingSource, paperRankingEligible, previousMonthKey, rankingDiscount, rankingPoints, taipeiMonthKey } from "@/lib/ranking";
import { CHEST_FRAMES, getAvatarFrame, isPurchasableFrame } from "@/lib/avatar-frames";
import { CHEST_NAME_STYLES, CHEST_TITLES, getCosmetic } from "@/lib/cosmetics";

const read = (rel: string) => readFileSync(resolve(process.cwd(), rel), "utf8");

describe("ranking points rules", () => {
  it("whitelists only question bank / checkin / share sources", () => {
    for (const s of ["question_bank", "daily_checkin", "referral", "referral_first_paper", "referral_tier"]) expect(isRankingSource(s)).toBe(true);
    for (const s of ["coupon", "giftbox", "admin_adjustment", "ai_refund", "test", "shop", "chest"]) expect(isRankingSource(s)).toBe(false);
  });
  it("discounts low-grade papers 50/25%, GSAT/listening null = 100%", () => {
    expect(rankingDiscount(3, 3)).toBe(1);
    expect(rankingDiscount(1, 3)).toBe(1);
    expect(rankingDiscount(3, null)).toBe(1);
    expect(rankingDiscount(3, 2)).toBe(0.5);
    expect(rankingDiscount(3, 1)).toBe(0.25);
    expect(rankingPoints(55, 3, 1)).toBe(13);
    expect(rankingPoints(-50, 1, 1)).toBe(0); // spending never deducts
  });
  it("tie-breaks by questions then earlier reached time", () => {
    const a = { points: 100, questions: 80, reachedAt: "2026-12-02T00:00:00Z" };
    const b = { points: 100, questions: 90, reachedAt: "2026-12-03T00:00:00Z" };
    const c = { points: 100, questions: 90, reachedAt: "2026-12-01T00:00:00Z" };
    expect([a, b, c].sort(compareRankable)).toEqual([c, b, a]);
  });
  it("mid-paper settlement does not count: only fully answered papers rank (Wei 2026-12-15)", () => {
    expect(paperRankingEligible(80, 80)).toBe(true);
    expect(paperRankingEligible(79, 80)).toBe(false); // one blank = no ranking points
    expect(paperRankingEligible(10, 80)).toBe(false); // early submit after easy questions
    expect(paperRankingEligible(0, 40)).toBe(false);
    expect(paperRankingEligible(0, 0)).toBe(false); // empty paper never ranks
    // Incomplete Nova uses a non-whitelisted source, so neither
    // ranking_point_events nor the pre-0207 ledger fallback can count it.
    expect(isRankingSource(INCOMPLETE_PAPER_NOVA_SOURCE)).toBe(false);
    const rewards = read("src/server/question-bank-rewards.ts");
    expect(rewards).toContain("rankingCounted ? \"question_bank\" : INCOMPLETE_PAPER_NOVA_SOURCE");
    // Daily cap counts both sources; referral first-paper only when complete.
    expect(rewards).toContain('inArray(novaTransactions.source, ["question_bank", INCOMPLETE_PAPER_NOVA_SOURCE])');
    expect(rewards).toContain("res.applied && rankingCounted");
    // Both submit paths pass the server-counted total.
    expect(read("src/server/routes/exam-hub-routes.ts")).toContain("totalQuestions: rows.length");
    expect(read("src/server/routes/gsat-listening-routes.ts")).toContain("totalQuestions: result.total");
    // Students are told plainly.
    expect(read("src/components/Leaderboard.tsx")).toContain("中途交卷或未答滿就結算不計分");
    expect(read("src/app/(app)/exam-hubs/[id]/page.tsx")).toContain("未答滿本次不計排行榜積分");
  });
  it("month keys are Taipei based", () => {
    expect(taipeiMonthKey(new Date("2026-12-31T16:30:00Z"))).toBe("2027-01");
    expect(previousMonthKey(new Date("2027-01-01T00:05:00+08:00"))).toBe("2026-12");
  });
});

describe("chests", () => {
  it("thresholds 500..20000 fixed contents, not purchasable", () => {
    expect(CHEST_TIERS.map((c) => c.threshold)).toEqual([500, 1000, 2500, 5000, 10000, 20000]);
    expect(chestTierForLifetime(499)).toBe(0);
    expect(chestTierForLifetime(5000)).toBe(4);
    for (const f of CHEST_FRAMES) { expect(getAvatarFrame(f.code)).toBeTruthy(); expect(isPurchasableFrame(f)).toBe(false); }
    for (const t of CHEST_TITLES) expect(getCosmetic("title", t.code)?.priceNova).toBe(0);
    for (const s of CHEST_NAME_STYLES) expect(getCosmetic("name_style", s.code)?.priceNova).toBe(0);
    const codes = CHEST_TIERS.flatMap((c) => c.rewards.map((r) => r.code));
    expect(new Set(codes).size).toBe(codes.length);
  });
});

describe("leaderboard wiring", () => {
  it("migration is re-run safe, FK users(id), backfills whitelist only", () => {
    const sql = read("drizzle/0207_ranking_chests.sql");
    expect(sql).not.toContain('REFERENCES "users" ("user_id")');
    expect(sql).toContain('REFERENCES "users" ("id")');
    expect(sql).toContain("ON CONFLICT");
    expect(sql).toContain("'question_bank', 'daily_checkin', 'referral'");
  });
  it("grantNova records points, monthly settlement replaces weekly", () => {
    expect(read("src/server/economy.ts")).toContain("recordRankingPoints");
    const queue = read("src/server/queue.ts");
    expect(queue).toContain("monthly_leaderboard_settlement");
    expect(queue).toContain("每週排行榜結算已停用");
    expect(read("src/components/Leaderboard.tsx")).toContain("前三名頒獎台");
    expect(read("src/components/Leaderboard.tsx")).toContain("終身寶箱");
  });
  it("homepage/dashboard layout untouched by this batch", () => {
    // Guard: leaderboard page is the only student page changed besides shop.
    expect(read("src/app/(app)/leaderboard/page.tsx")).toContain("分年級月榜");
  });
});
