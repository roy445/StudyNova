import { readFileSync } from "node:fs";
import { beforeEach, describe, expect, it, vi } from "vitest";

const { allFeatureStates } = vi.hoisted(() => ({ allFeatureStates: vi.fn() }));
const { dbSelect } = vi.hoisted(() => ({ dbSelect: vi.fn() }));
vi.mock("@/server/economy", () => ({ allFeatureStates }));
vi.mock("@/db", () => ({ db: { select: dbSelect } }));
vi.mock("@/server/auth", () => ({ isAdminRole: (role: string | null | undefined) => role === "admin" || role === "owner" }));

import { routes } from "@/server/routes/economy-routes";
import { SERVER_FEATURE_DEFAULTS } from "@/server/quota-policy";
import { formatPlanLimits, formatPlanLimitSide } from "@/lib/plan-limit-text";

const quotasRoute = routes.find((item) => item.path === "/quotas" && item.method === "GET") as any;

const adminQuotas = [
  { feature: "essay_grading", label: "英文作文批改", enabled: true, proOnly: false, limit: -1, used: 0, remaining: Number.MAX_SAFE_INTEGER, monthlyLimit: -1, monthlyUsed: 0, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: true, novaCost: 50 },
];
const studentQuotas = [
  { feature: "essay_grading", label: "英文作文批改", enabled: true, proOnly: false, limit: 5, used: 2, remaining: 3, monthlyLimit: -1, monthlyUsed: 2, monthlyRemaining: Number.MAX_SAFE_INTEGER, unlimited: false, novaCost: 50 },
];
const configuredRows = [
  { feature: "ai_context", label: "情境 AI", enabled: true, proOnly: false, freeDailyLimit: 12, proDailyLimit: 40 },
  { feature: "english_reader", label: "英文雜誌閱讀器", enabled: true, proOnly: true, freeDailyLimit: 0, proDailyLimit: 10 },
  { feature: "essay_grading", label: "英文作文批改", enabled: true, proOnly: false, freeDailyLimit: 1, proDailyLimit: 5 },
];

describe("GET /quotas admin preview", () => {
  beforeEach(() => {
    allFeatureStates.mockReset();
    dbSelect.mockReset();
  });

  it("carries the configured student plan limits for an admin", async () => {
    allFeatureStates.mockResolvedValue(adminQuotas);
    dbSelect.mockReturnValue({ from: () => ({ orderBy: () => Promise.resolve(configuredRows) }) });
    const response = await quotasRoute.handler({ requireUser: () => ({ userId: "admin-1", role: "owner", isPro: true }) });
    expect(response.isAdmin).toBe(true);
    expect(response.quotas).toEqual(adminQuotas);
    expect(response.planLimits).toEqual(configuredRows);
    expect(dbSelect).toHaveBeenCalledTimes(1);
  });

  it("leaves the student response unchanged and does not query plan limits", async () => {
    allFeatureStates.mockResolvedValue(studentQuotas);
    const response = await quotasRoute.handler({ requireUser: () => ({ userId: "user-1", role: "user", isPro: true }) });
    expect(response).toEqual({ quotas: studentQuotas, isPro: true });
    expect("planLimits" in response).toBe(false);
    expect("isAdmin" in response).toBe(false);
    expect(dbSelect).not.toHaveBeenCalled();
  });

  it("still returns quotas when the plan-limits query fails", async () => {
    allFeatureStates.mockResolvedValue(adminQuotas);
    dbSelect.mockReturnValue({ from: () => ({ orderBy: () => Promise.reject(new Error("db down")) }) });
    const response = await quotasRoute.handler({ requireUser: () => ({ userId: "admin-1", role: "admin", isPro: true }) });
    expect(response.quotas).toEqual(adminQuotas);
    expect(response.isAdmin).toBe(true);
    expect(response.planLimits).toEqual([]);
  });
});

describe("formatPlanLimits", () => {
  it("formats free/Pro numbers", () => {
    expect(formatPlanLimits(3, 15, false)).toBe("免費 3/日 · Pro 15/日");
    expect(formatPlanLimits(1, 5, false)).toBe("免費 1/日 · Pro 5/日");
    expect(formatPlanLimits(5, 5, false)).toBe("免費 5/日 · Pro 5/日");
  });

  it("formats Pro-only features with only the Pro side", () => {
    expect(formatPlanLimits(0, 10, true)).toBe("Pro 10/日 · 僅 Pro");
    expect(formatPlanLimits(0, -1, true)).toBe("Pro 不限量 · 僅 Pro");
  });

  it("collapses matching unlimited / not-open sides", () => {
    expect(formatPlanLimits(-1, -1, false)).toBe("不限量");
    expect(formatPlanLimits(0, 0, false)).toBe("未開放");
    expect(formatPlanLimits(0, -1, false)).toBe("免費 未開放 · Pro 不限量");
  });

  it("formats a single side", () => {
    expect(formatPlanLimitSide(-1)).toBe("不限量");
    expect(formatPlanLimitSide(0)).toBe("未開放");
    expect(formatPlanLimitSide(10)).toBe("10/日");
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
    expect(seedLimits.size).toBe(SERVER_FEATURE_DEFAULTS.length);
    for (const def of SERVER_FEATURE_DEFAULTS) {
      expect(seedLimits.get(def.feature), `seed is missing ${def.feature}`).toEqual({ free: def.freeDailyLimit, pro: def.proDailyLimit });
    }
  });
});
