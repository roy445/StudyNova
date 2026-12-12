import { readFileSync } from "node:fs";
import { beforeEach, describe, expect, it, vi } from "vitest";

const { allFeatureStates } = vi.hoisted(() => ({ allFeatureStates: vi.fn() }));
const { dbSelect } = vi.hoisted(() => ({ dbSelect: vi.fn() }));
vi.mock("@/server/economy", () => ({ allFeatureStates }));
vi.mock("@/db", () => ({ db: { select: dbSelect } }));
vi.mock("@/server/auth", () => ({ isAdminRole: (role: string | null | undefined) => role === "admin" || role === "owner" }));

import { routes } from "@/server/routes/economy-routes";
import { SERVER_FEATURE_DEFAULTS } from "@/server/quota-policy";
import { computeTotalUsage, formatTotalUsage } from "@/lib/plan-limit-text";

const quotasRoute = routes.find((item) => item.path === "/quotas" && item.method === "GET") as any;

// 管理員自己的額度：featureState 直接回 unlimited（bypass），選單顯示他自己的「不限量」。
const adminQuotas = [
  { feature: "essay_grading", label: "英文作文批改", enabled: true, proOnly: false, limit: -1, used: 0, remaining: Number.MAX_SAFE_INTEGER, monthlyLimit: -1, monthlyUsed: 0, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: true, novaCost: 50 },
  { feature: "ai_context", label: "情境 AI", enabled: true, proOnly: false, limit: -1, used: 0, remaining: Number.MAX_SAFE_INTEGER, monthlyLimit: -1, monthlyUsed: 0, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: true, novaCost: 0 },
];
const studentQuotas = [
  { feature: "essay_grading", label: "英文作文批改", enabled: true, proOnly: false, limit: 5, used: 2, remaining: 3, monthlyLimit: -1, monthlyUsed: 2, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: false, novaCost: 50 },
  { feature: "ai_context", label: "情境 AI", enabled: true, proOnly: false, limit: 40, used: 10, remaining: 30, monthlyLimit: -1, monthlyUsed: 10, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: false, novaCost: 0 },
];

describe("GET /quotas (admin preview reverted)", () => {
  beforeEach(() => {
    allFeatureStates.mockReset();
    dbSelect.mockReset();
  });

  it("returns the admin's own unlimited quotas with no planLimits", async () => {
    allFeatureStates.mockResolvedValue(adminQuotas);
    const response = await quotasRoute.handler({ requireUser: () => ({ userId: "admin-1", role: "owner", isPro: true }) });
    expect(response).toEqual({ quotas: adminQuotas, isPro: true });
    expect("planLimits" in response).toBe(false);
    expect("isAdmin" in response).toBe(false);
    expect(dbSelect).not.toHaveBeenCalled();
  });

  it("leaves the student response unchanged and does not query plan limits", async () => {
    allFeatureStates.mockResolvedValue(studentQuotas);
    const response = await quotasRoute.handler({ requireUser: () => ({ userId: "user-1", role: "user", isPro: true }) });
    expect(response).toEqual({ quotas: studentQuotas, isPro: true });
    expect("planLimits" in response).toBe(false);
    expect("isAdmin" in response).toBe(false);
    expect(dbSelect).not.toHaveBeenCalled();
  });
});

describe("computeTotalUsage", () => {
  it("sums only limited, enabled features", () => {
    const total = computeTotalUsage([
      { feature: "a", used: 2, limit: 5, unlimited: false, enabled: true },
      { feature: "b", used: 10, limit: 40, unlimited: false, enabled: true },
      { feature: "c", used: 0, limit: -1, unlimited: true, enabled: true },
      { feature: "d", used: 3, limit: 0, unlimited: false, enabled: true },
      { feature: "e", used: 9, limit: 10, unlimited: false, enabled: false },
    ] as any);
    expect(total).toEqual({ used: 12, limit: 45, pct: 27, count: 2 });
  });

  it("returns null when nothing is limited (admin: all unlimited)", () => {
    expect(
      computeTotalUsage([
        { used: 0, limit: -1, unlimited: true, enabled: true },
        { used: 0, limit: -1, unlimited: true, enabled: true },
      ]),
    ).toBeNull();
  });

  it("returns null for an empty list", () => {
    expect(computeTotalUsage([])).toBeNull();
  });

  it("caps the percent at 100 when usage exceeds the limit", () => {
    expect(computeTotalUsage([{ used: 8, limit: 5, unlimited: false, enabled: true }])).toEqual({
      used: 8,
      limit: 5,
      pct: 100,
      count: 1,
    });
  });

  it("treats a missing enabled flag as enabled", () => {
    expect(computeTotalUsage([{ used: 1, limit: 4, unlimited: false }])).toEqual({ used: 1, limit: 4, pct: 25, count: 1 });
  });
});

describe("formatTotalUsage", () => {
  it("formats used/limit and percent", () => {
    expect(formatTotalUsage({ used: 12, limit: 45, pct: 27 })).toBe("12/45 · 27%");
    expect(formatTotalUsage({ used: 0, limit: 10, pct: 0 })).toBe("0/10 · 0%");
  });
});

describe("limits proposal consistency (SQL file vs repo defaults)", () => {
  const sql = readFileSync(new URL("../../proactivity/studynova-limits-proposal.sql", import.meta.url), "utf8");
  const sqlLimits = new Map<string, { free: number; pro: number }>();
  for (const match of sql.matchAll(/UPDATE feature_permissions SET free_daily_limit\s*=\s*(-?\d+),\s*pro_daily_limit\s*=\s*(-?\d+)\s+WHERE feature\s*=\s*'([a-z_]+)'/g)) {
    sqlLimits.set(match[3], { free: Number(match[1]), pro: Number(match[2]) });
  }
  for (const match of sql.matchAll(/VALUES \('([a-z_]+)', '[^']+', (?:true|false), (?:true|false), (-?\d+), (-?\d+), -?\d+, -?\d+\)/g)) {
    sqlLimits.set(match[1], { free: Number(match[2]), pro: Number(match[3]) });
  }

  it("covers every repo default with the same numbers", () => {
    for (const def of SERVER_FEATURE_DEFAULTS) {
      const entry = sqlLimits.get(def.feature);
      expect(entry, `SQL file is missing ${def.feature}`).toBeDefined();
      expect(entry).toEqual({ free: def.freeDailyLimit, pro: def.proDailyLimit });
    }
  });

  it("has no feature key that is not a repo default", () => {
    const known = new Set(SERVER_FEATURE_DEFAULTS.map((def) => def.feature));
    for (const feature of sqlLimits.keys()) expect(known.has(feature), `SQL file has unknown feature ${feature}`).toBe(true);
  });

  it("seed FEATURES match the quota-policy defaults", () => {
    const seed = readFileSync(new URL("../src/server/seed.ts", import.meta.url), "utf8");
    const seedLimits = new Map<string, { free: number; pro: number }>();
    for (const match of seed.matchAll(/\{\s*feature: "([a-z_]+)", label: "[^"]+", freeDailyLimit: (-?\d+), proDailyLimit: (-?\d+)/g)) {
      seedLimits.set(match[1], { free: Number(match[2]), pro: Number(match[3]) });
    }
    // The seed carries 3 extra legacy zone-listening features with no server
    // default (hidden IELTS/TOEIC/VOA zones); everything else must match.
    const legacyZoneFeatures = new Map([
      ["ielts_listening", { free: 30, pro: -1 }],
      ["toeic_listening", { free: 30, pro: -1 }],
      ["voa_daily", { free: -1, pro: -1 }],
    ]);
    expect(seedLimits.size).toBe(SERVER_FEATURE_DEFAULTS.length + legacyZoneFeatures.size);
    for (const def of SERVER_FEATURE_DEFAULTS) {
      expect(seedLimits.get(def.feature), `seed is missing ${def.feature}`).toEqual({ free: def.freeDailyLimit, pro: def.proDailyLimit });
    }
    for (const [feature, limits] of legacyZoneFeatures) {
      expect(seedLimits.get(feature), `seed is missing legacy zone feature ${feature}`).toEqual(limits);
    }
    for (const feature of seedLimits.keys()) {
      expect(SERVER_FEATURE_DEFAULTS.some((def) => def.feature === feature) || legacyZoneFeatures.has(feature), `seed has unknown feature ${feature}`).toBe(true);
    }
  });
});
