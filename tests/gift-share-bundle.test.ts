import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { sumQuotaBonusForFeature } from "../src/server/quota-bonus";
import {
  DEFAULT_REFERRAL_REWARDS,
  DEFAULT_REFERRAL_TIERS,
  decideReferralAction,
  parseReferralRewards,
  parseReferralTiers,
  referralTierProgress,
  referralTierReason,
} from "../src/server/referrals";
import { totalUsageForUserAsPlan } from "../src/server/usage-limits";
import { computeTotalUsage } from "../src/lib/plan-limit-text";

const repoRoot = join(__dirname, "..");

function readSource(relativePath: string): string {
  return readFileSync(join(repoRoot, relativePath), "utf-8");
}

/* ------------------------------------------------------- quota bonus */

describe("quota bonus (per-user daily quota)", () => {
  it("adds a global bonus to every feature and a feature-specific bonus on top", () => {
    const bonuses = [
      { feature: "all", bonus: 5, expiresAt: null },
      { feature: "ai_practice", bonus: 3, expiresAt: null },
    ];
    expect(sumQuotaBonusForFeature(bonuses, "ai_practice")).toBe(8);
    expect(sumQuotaBonusForFeature(bonuses, "essay_grading")).toBe(5);
    expect(sumQuotaBonusForFeature(bonuses, "ai_speech")).toBe(5);
  });

  it("ignores expired bonuses", () => {
    const bonuses = [
      { feature: "all", bonus: 5, expiresAt: new Date("2020-01-01T00:00:00Z") },
      { feature: "all", bonus: 2, expiresAt: null },
    ];
    expect(sumQuotaBonusForFeature(bonuses, "ai_practice", new Date("2026-12-06T00:00:00Z"))).toBe(2);
  });

  it("returns 0 when there is no bonus", () => {
    expect(sumQuotaBonusForFeature([], "ai_practice")).toBe(0);
  });
});

/* ------------------------------------------------------- referral tiers */

describe("referral tiers", () => {
  it("defaults are T1..T5 with quota on T3+", () => {
    expect(DEFAULT_REFERRAL_TIERS).toHaveLength(5);
    expect(DEFAULT_REFERRAL_TIERS[0]).toEqual({ id: "t1", friends: 1, nova: 50, proDays: 0, quotaBonus: 0 });
    expect(DEFAULT_REFERRAL_TIERS[2]).toEqual({ id: "t3", friends: 5, nova: 300, proDays: 3, quotaBonus: 5 });
    expect(DEFAULT_REFERRAL_TIERS[4]).toEqual({ id: "t5", friends: 20, nova: 1000, proDays: 30, quotaBonus: 20 });
  });

  it("parseReferralTiers falls back to defaults on bad input", () => {
    expect(parseReferralTiers(undefined)).toEqual(DEFAULT_REFERRAL_TIERS);
    expect(parseReferralTiers("nope")).toEqual(DEFAULT_REFERRAL_TIERS);
    expect(parseReferralTiers([])).toEqual(DEFAULT_REFERRAL_TIERS);
    expect(parseReferralTiers([{ id: "", friends: 0 }])).toEqual(DEFAULT_REFERRAL_TIERS);
  });

  it("parseReferralTiers skips invalid entries, dedupes by id, sorts by friends", () => {
    const parsed = parseReferralTiers([
      { id: "b", friends: 10, nova: 100, proDays: 0, quotaBonus: 0 },
      { id: "a", friends: 2, nova: 10, proDays: 0, quotaBonus: 0 },
      { id: "a", friends: 99, nova: 0, proDays: 0, quotaBonus: 0 },
      { id: "bad", friends: 0, nova: 0, proDays: 0, quotaBonus: 0 },
    ]);
    expect(parsed.map((t) => t.id)).toEqual(["a", "b"]);
    expect(parsed[0].friends).toBe(2);
  });

  it("referralTierProgress finds the current and next tier", () => {
    const p0 = referralTierProgress(0, DEFAULT_REFERRAL_TIERS);
    expect(p0.currentTier).toBeNull();
    expect(p0.nextTier?.id).toBe("t1");
    expect(p0.pct).toBe(0);
    const p4 = referralTierProgress(4, DEFAULT_REFERRAL_TIERS);
    expect(p4.currentTier?.id).toBe("t2");
    expect(p4.nextTier?.id).toBe("t3");
    expect(p4.pct).toBe(80);
    const p20 = referralTierProgress(20, DEFAULT_REFERRAL_TIERS);
    expect(p20.currentTier?.id).toBe("t5");
    expect(p20.nextTier).toBeNull();
    expect(p20.pct).toBe(100);
  });

  it("tier reasons are unique per tier", () => {
    expect(referralTierReason("t3")).toBe("邀請等級獎勵 t3");
    expect(referralTierReason("t3")).not.toBe(referralTierReason("t4"));
  });
});

/* ------------------------------------------------------- anti-abuse */

describe("referral anti-abuse", () => {
  it("self-referral is blocked", () => {
    const id = "11111111-1111-1111-1111-111111111111";
    expect(decideReferralAction({ inviterId: id, inviteeId: id, existingStatus: null })).toBe("self");
  });

  it("daily cap defaults to 10 and is admin-adjustable", () => {
    expect(DEFAULT_REFERRAL_REWARDS.maxRewardsPerDay).toBe(10);
    expect(parseReferralRewards({ maxRewardsPerDay: 5 }).maxRewardsPerDay).toBe(5);
    expect(parseReferralRewards({ maxRewardsPerDay: 0 }).maxRewardsPerDay).toBe(0);
  });
});

/* ------------------------------------------------------- total usage % */

describe("total usage % bar", () => {
  it("computeTotalUsage sums only limited features", () => {
    expect(computeTotalUsage([])).toBeNull();
    expect(computeTotalUsage([{ used: 0, limit: -1, unlimited: true }])).toBeNull();
    const total = computeTotalUsage([
      { used: 3, limit: 10, unlimited: false },
      { used: 5, limit: 5, unlimited: false },
      { used: 0, limit: -1, unlimited: true },
    ]);
    expect(total).toEqual({ used: 8, limit: 15, pct: 53, count: 2 });
  });

  it("totalUsageForUserAsPlan measures one user against the Pro plan limits", () => {
    const features = [
      { feature: "ai_practice", freeDailyLimit: 3, proDailyLimit: 8 },
      { feature: "essay_grading", freeDailyLimit: 1, proDailyLimit: 5 },
    ];
    const rows = [
      { userId: "u1", feature: "ai_practice", count: 4 },
      { userId: "u1", feature: "essay_grading", count: 5 },
      { userId: "u2", feature: "ai_practice", count: 8 },
    ];
    expect(totalUsageForUserAsPlan(rows, "u1", features, "pro")).toEqual({ used: 9, limit: 13, pct: 69, count: 2 });
    // A user with no usage today has no bar.
    expect(totalUsageForUserAsPlan(rows, "u3", features, "pro")).toBeNull();
  });

  it("totalUsageForUserAsPlan adds the quota bonus to the limit", () => {
    const features = [{ feature: "ai_practice", freeDailyLimit: 3, proDailyLimit: 8 }];
    const rows = [{ userId: "u1", feature: "ai_practice", count: 4 }];
    const bonus = new Map([["all", 5]]);
    expect(totalUsageForUserAsPlan(rows, "u1", features, "pro", bonus)).toEqual({ used: 4, limit: 13, pct: 31, count: 1 });
  });
});

/* ------------------------------------------------------- gift box gone from profile */

describe("gift box removed from the profile", () => {
  it("the profile page has no giftbox tab, import, or card", () => {
    const source = readSource("src/app/(app)/profile/page.tsx");
    expect(source).not.toContain("GiftEventCard");
    expect(source).not.toContain("useApi<GiftboxStatus>");
    expect(source).not.toContain('key: "giftbox"');
    expect(source).not.toContain("禮物盒");
    expect(source).not.toContain("/giftbox/status");
    // An old ?tab=giftbox link falls back to the profile tab.
    expect(source).toContain('t === "giftbox" ? "profile" : t');
  });

  it("the gift event announcement now links to the dashboard", () => {
    const source = readSource("src/server/routes/giftbox-routes.ts");
    expect(source).toContain('link: "/dashboard"');
    expect(source).not.toContain('link: "/profile?tab=giftbox"');
  });
});

/* ------------------------------------------------------- gift popup + notification */

describe("gift popup + notification on publish", () => {
  it("the publish handler notifies all active users (best-effort)", () => {
    const source = readSource("src/server/routes/giftbox-routes.ts");
    expect(source).toContain("notifyGiftEventPublished");
    expect(source).toContain("resolveAudience(\"all\", [])");
    expect(source).toContain("dedupeKey: `gift-event:${event.id}:${userId}`");
    expect(source).toContain('kind: "giftbox"');
    expect(source).toContain("push: true");
    // Only on a publish transition (draft/ended -> scheduled/live).
    expect(source).toContain("wasPublished");
    expect(source).toContain("notifyGiftEventPublished(finalEvent)");
  });

  it("the status endpoint reports a popup flag and the dismiss endpoint exists", () => {
    const source = readSource("src/server/routes/giftbox-routes.ts");
    expect(source).toContain("popup = { show: false, eventId: null as string | null }");
    expect(source).toContain('path: "/giftbox/popup-dismiss"');
    expect(source).toContain("readAt: new Date()");
  });

  it("GiftEventPopup fetches the status and dismisses on close", () => {
    expect(existsSync(join(repoRoot, "src/components/GiftEventPopup.tsx"))).toBe(true);
    const source = readSource("src/components/GiftEventPopup.tsx");
    expect(source).toContain('useApi<GiftboxStatus>("/giftbox/status")');
    expect(source).toContain('apiPost("/giftbox/popup-dismiss"');
    expect(source).toContain("GiftEventCard");
    expect(source).toContain("Modal");
  });

  it("AppShell renders the popup next to GiftRain", () => {
    const source = readSource("src/components/AppShell.tsx");
    expect(source).toContain("GiftEventPopup");
    expect(source).toContain("<GiftEventPopup />");
    expect(source).toContain("<GiftRain />");
  });
});

/* ------------------------------------------------------- share page */

describe("share page (/invite)", () => {
  it("AppShell shows share only in the account menu (Wei 2026-12-11: share reconnected)", () => {
    const source = readSource("src/components/AppShell.tsx");
    // Exactly one /invite entry: the account-menu item. No header/nav entry.
    expect(source.match(/href="\/invite"/g)?.length).toBe(1);
    expect(source).toContain("分享給好友");
    // The bell itself stays.
    expect(source).toContain('aria-label="通知"');
  });

  it("the share page renders the tier progress bar, the tiers, and the total usage %", () => {
    const source = readSource("src/app/(app)/invite/page.tsx");
    expect(source).toContain("邀請等級");
    expect(source).toContain("tierProgress");
    expect(source).toContain("今日總用量");
    expect(source).toContain("computeTotalUsage");
    expect(source).toContain("Progress");
    expect(source).toContain("quotaBonus");
  });

  it("the share page offers LINE / WhatsApp / Facebook and logs share events", () => {
    const source = readSource("src/app/(app)/invite/page.tsx");
    expect(source).toContain("social-plugins.line.me/lineit/share");
    expect(source).toContain("wa.me/?text=");
    expect(source).toContain("facebook.com/sharer/sharer.php");
    expect(source).toContain('apiPost("/referrals/share-event"');
    expect(source).toContain("/register?ref=");
  });

  it("the share page explains qualified gating and the daily cap", () => {
    const source = readSource("src/app/(app)/invite/page.tsx");
    expect(source).toContain("真的開始使用");
    expect(source).toContain("maxRewardsPerDay");
  });
});

/* ------------------------------------------------------- admin analytics */

describe("admin sharing analytics", () => {
  it("the analytics endpoint and page exist; the admin nav link is hidden by the pivot", () => {
    expect(existsSync(join(repoRoot, "src/app/admin/referrals/page.tsx"))).toBe(true);
    const routes = readSource("src/server/routes/referral-routes.ts");
    expect(routes).toContain('path: "/admin/referrals/analytics"');
    expect(routes).toContain('path: "/referrals/share-event"');
    expect(routes).toContain("logShareEvent");
    expect(routes).toContain("quotaBonuses");
    expect(routes).toContain("topInviters");
    // Pivot 2026-12-12 (Wei: 後台只留現在前端所需的): the referrals page
    // still exists and the endpoint still works — only the nav entry is hidden.
    const nav = readSource("src/app/admin/nav-sections.ts");
    expect(nav).not.toContain('href: "/admin/referrals"');
    expect(nav).not.toContain('label: "分享與邀請分析"');
    const page = readSource("src/app/admin/referrals/page.tsx");
    expect(page).toContain("/admin/referrals/analytics");
    expect(page).toContain("轉換率");
  });

  it("the admin system page has tier controls and the daily cap field", () => {
    const source = readSource("src/app/admin/system/page.tsx");
    expect(source).toContain("referral_tiers");
    expect(source).toContain("邀請等級");
    expect(source).toContain("referral-max-rewards-per-day");
    expect(source).toContain("每日額度");
  });
});

/* ------------------------------------------------------- total usage % for the owner */

describe("total usage % visible to the owner/admin", () => {
  it("GET /admin/features returns the owner's total measured against Pro limits", () => {
    const source = readSource("src/server/routes/admin-routes.ts");
    expect(source).toContain("myTotalAsPro");
    expect(source).toContain("totalUsageForUserAsPlan");
  });

  it("the admin features page renders the owner's total % bar", () => {
    const source = readSource("src/app/admin/features/page.tsx");
    expect(source).toContain("myTotalAsPro");
    expect(source).toContain("我的總用量（以 Pro 學生額度計算）");
  });

  it("the share page shows the total % bar to students", () => {
    const source = readSource("src/app/(app)/invite/page.tsx");
    expect(source).toContain("今日總用量");
    expect(source).toContain("computeTotalUsage");
  });
});

/* ------------------------------------------------------- quota bonus migration */

describe("quota bonus migration", () => {
  it("migration 0146 exists and is registered in the runner", () => {
    expect(existsSync(join(repoRoot, "drizzle/0146_quota_bonuses.sql"))).toBe(true);
    const sql = readSource("drizzle/0146_quota_bonuses.sql");
    expect(sql).toContain("CREATE TABLE IF NOT EXISTS \"user_quota_bonuses\"");
    expect(sql).toContain("user_quota_bonuses_source_uq");
    const runner = readSource("scripts/apply-release-migrations.mjs");
    expect(runner).toContain("0146_quota_bonuses.sql");
  });

  it("the quota bonus is wired into featureState enforcement", () => {
    const source = readSource("src/server/economy.ts");
    expect(source).toContain("getUserQuotaBonusMap");
    expect(source).toContain("bonusMap");
    expect(source).toContain("baseLimit + bonus");
  });
});
