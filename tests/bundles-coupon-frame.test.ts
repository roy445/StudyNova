import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import {
  DECOR_BUNDLES, LEADERBOARD_COUPON_NOVA_BY_RANK, SHOP_BUNDLES,
  bundleItem, bundlePrice, leaderboardCouponNova, pickBundlePlan,
} from "@/lib/shop-bundles";
import { isRankingSource } from "@/lib/ranking";

const read = (p: string) => readFileSync(new URL(`../${p}`, import.meta.url), "utf8");

describe("bundles: frame+title+style, not every bundle includes PRO", () => {
  it("has cosmetic-only bundles priced from existing items", () => {
    expect(DECOR_BUNDLES.map((b) => b.code)).toEqual(["sakura-decor", "ocean-decor"]);
    for (const bundle of DECOR_BUNDLES) {
      expect(bundle.planRank).toBeNull();
      expect(bundle.items.map((i) => i.kind)).toEqual(["frame", "title", "name_style"]);
      const items = bundle.items.map((ref) => ({ ...bundleItem(ref)!, owned: false }));
      expect(bundlePrice(0, items)).toBe(bundle.code === "sakura-decor" ? 400 : 440);
    }
    expect(SHOP_BUNDLES.some((b) => b.planRank !== null)).toBe(true);
    expect(pickBundlePlan([{ days: 7, priceNova: 300 }], null)).toBeNull();
  });

  it("server: cosmetic bundles skip PRO gate, price must be > 0, bundles never grant Nova", () => {
    const routes = read("src/server/routes/avatar-shop-routes.ts");
    expect(routes).toContain('if (includesPro) await requireCommerceAccess("pro_purchase")');
    expect(routes).toContain("if (priceNova <= 0) throw badRequest");
    expect(routes).toContain("p.priceNova > 0 && p.days > 0");
    expect(routes).not.toContain("amount: priceNova, balanceAfter");
  });
});

describe("points cannot buy points", () => {
  it("zero/negative PRO plans are rejected in exchange and filtered from lists", () => {
    const economy = read("src/server/economy.ts");
    expect(economy).toContain("!(params.priceNova > 0)");
    const routes = read("src/server/routes/economy-routes.ts");
    expect(routes).toContain("p.priceNova > 0 && p.days > 0");
  });
  it("leaderboard coupon Nova is not a ranking source (no farming loop)", () => {
    expect(isRankingSource("leaderboard_coupon")).toBe(false);
    expect(isRankingSource("coupon")).toBe(false);
    expect(isRankingSource("shop_bundle")).toBe(false);
  });
});

describe("leaderboard top-5 exclusive coupon", () => {
  it("rank amounts 500/400/300/200/100, rank 6 gets none", () => {
    expect([...LEADERBOARD_COUPON_NOVA_BY_RANK]).toEqual([500, 400, 300, 200, 100]);
    expect(leaderboardCouponNova(1)).toBe(500);
    expect(leaderboardCouponNova(5)).toBe(100);
    expect(leaderboardCouponNova(6)).toBeNull();
  });
  it("settlement issues top-5 coupons idempotently, frames stay top-3", () => {
    const ranking = read("src/server/ranking.ts");
    expect(ranking).toContain("ranked.slice(0, 5)");
    expect(ranking).toContain("leaderboardCoupons");
    expect(ranking).toContain("onConflictDoNothing()");
    expect(ranking).toContain("const top = ranked.slice(0, 3)");
  });
  it("redeem is owner-only, choice nova or decor bundle only, all-owned keeps coupon", () => {
    const routes = read("src/server/routes/avatar-shop-routes.ts");
    expect(routes).toContain('path: "/shop/leaderboard-coupons/:id/redeem"');
    expect(routes).toContain("eq(leaderboardCoupons.userId, user.userId)");
    expect(routes).toContain("DECOR_BUNDLES.find");
    expect(routes).toContain("券還沒用掉");
    expect(routes).toContain('source: "leaderboard_coupon"');
  });
  it("SQL is re-run safe with FK users(id), never users(user_id)", () => {
    const sql = read("drizzle/0234_leaderboard_coupons.sql");
    expect(sql).toContain("CREATE TABLE IF NOT EXISTS leaderboard_coupons");
    expect(sql).toContain("REFERENCES users(id)");
    expect(sql).not.toContain("REFERENCES users(user_id)");
    expect(sql).toContain("CREATE UNIQUE INDEX IF NOT EXISTS leaderboard_coupon_rank_uq");
  });
});

describe("frames/decorations never cover the original avatar", () => {
  it("avatar scaled 0.72 and decoration SVG masked out of the centre disc", () => {
    const frame = read("src/components/AvatarFrame.tsx");
    expect(frame).toContain('transform: "scale(0.72)"');
    expect(frame).toContain('<circle cx="60" cy="60" r="44" fill="#000000" />');
    expect(frame).toContain("mask={`url(#${maskId})`}");
    // avatar radius 43.2 < mask hole 44: whole avatar disc stays visible at any size
    expect(60 * 0.72).toBeLessThan(44);
  });
  it("rank badge is pushed outward, not over the avatar", () => {
    const frame = read("src/components/AvatarFrame.tsx");
    expect(frame).toContain("right: -Math.round(badgeSize * 0.45)");
    expect(frame).not.toContain("right: -4,");
  });
});
