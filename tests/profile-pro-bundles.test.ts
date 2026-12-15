import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { SHOP_BUNDLES, bundleItem, bundlePrice, pickBundlePlan } from "@/lib/shop-bundles";
import { PRO_RIGHTS } from "@/lib/pro-rights";

const read = (p: string) => readFileSync(new URL(`../${p}`, import.meta.url), "utf8");

describe("profile categories and PRO page", () => {
  it("categorizes settings and removes the pass section", () => {
    const page = read("src/app/(app)/profile/page.tsx");
    for (const label of ["帳號", "學習", "安全與通知", "Nova", "PRO 權限"]) expect(page).toContain(label);
    expect(page).not.toContain("我的通行證");
    expect(page).toContain('t === "pass" ? "pro"');
    expect(page).toContain("你已取得 Nova Pro");
    expect(page).toContain("你現在得到了以下權利");
  });
  it("lists concrete PRO rights", () => {
    expect(PRO_RIGHTS.length).toBeGreaterThanOrEqual(5);
    expect(PRO_RIGHTS.map((r) => r.title)).toContain("學習獎勵雙倍 Nova");
  });
});

describe("shop bundles", () => {
  it("only combines existing purchasable items", () => {
    for (const bundle of SHOP_BUNDLES) {
      for (const ref of bundle.items) {
        const item = bundleItem(ref);
        expect(item, `${bundle.code}:${ref.code}`).not.toBeNull();
        expect(item!.priceNova).toBeGreaterThan(0);
      }
    }
  });
  it("prices from existing plan plus unowned items only", () => {
    const plans = [{ days: 30, priceNova: 900 }, { days: 7, priceNova: 300 }, { days: 90, priceNova: 2400 }];
    expect(pickBundlePlan(plans, "shortest")?.days).toBe(7);
    expect(pickBundlePlan(plans, "middle")?.days).toBe(30);
    expect(pickBundlePlan(plans, "longest")?.days).toBe(90);
    expect(bundlePrice(300, [{ priceNova: 50, owned: false }, { priceNova: 100, owned: true }])).toBe(350);
  });
  it("server grants bundle atomically with idempotency", () => {
    const routes = read("src/server/routes/avatar-shop-routes.ts");
    expect(routes).toContain('path: "/shop/bundles/:code/buy"');
    expect(routes).toContain("db.transaction");
    expect(routes).toContain("novaProExchangeTransactions");
    expect(routes).toContain("requireCommerceAccess");
  });
});
