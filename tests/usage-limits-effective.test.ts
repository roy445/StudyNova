import { describe, expect, it } from "vitest";
import {
  computeFeatureLimits,
  isUsageLimitsActive,
  USAGE_LIMITS_EFFECTIVE_FROM_KEY,
} from "@/server/usage-limits";

describe("usage limits effective date", () => {
  it("no date means active immediately", () => {
    expect(isUsageLimitsActive(null)).toBe(true);
    expect(isUsageLimitsActive(undefined)).toBe(true);
    expect(isUsageLimitsActive("")).toBe(true);
  });

  it("past date is active, future date is not, exact start is active", () => {
    const now = new Date("2026-12-06T10:00:00+08:00");
    expect(isUsageLimitsActive("2026-12-01T00:00:00+08:00", now)).toBe(true);
    expect(isUsageLimitsActive("2026-12-07T00:00:00+08:00", now)).toBe(false);
    expect(isUsageLimitsActive("2026-12-06T10:00:00+08:00", now)).toBe(true);
  });

  it("invalid date fails open (limits stay active)", () => {
    expect(isUsageLimitsActive("not-a-date")).toBe(true);
  });

  it("uses the documented platformSettings KV key", () => {
    expect(USAGE_LIMITS_EFFECTIVE_FROM_KEY).toBe("usage_limits_effective_from");
  });
});

describe("computeFeatureLimits", () => {
  const perm = { freeDailyLimit: 3, proDailyLimit: 8, monthlyLimit: 0 };

  it("free users get the free daily limit, Pro users the Pro limit", () => {
    expect(computeFeatureLimits(perm, false, false)).toEqual({ limit: 3, monthlyLimit: 90, unlimited: false });
    expect(computeFeatureLimits(perm, true, false)).toEqual({ limit: 8, monthlyLimit: 240, unlimited: false });
  });

  it("explicit monthly limit wins over the daily x 30 default; -1 means no monthly cap", () => {
    expect(computeFeatureLimits({ ...perm, monthlyLimit: 50 }, false, false).monthlyLimit).toBe(50);
    expect(computeFeatureLimits({ ...perm, monthlyLimit: -1 }, false, false).monthlyLimit).toBe(-1);
  });

  it("-1 daily means unlimited; 0 means not in plan", () => {
    expect(computeFeatureLimits({ freeDailyLimit: -1, proDailyLimit: -1, monthlyLimit: 0 }, false, false).unlimited).toBe(true);
    expect(computeFeatureLimits({ freeDailyLimit: 0, proDailyLimit: 5, monthlyLimit: 0 }, false, false)).toEqual({ limit: 0, monthlyLimit: 0, unlimited: false });
  });

  it("per-user unlimited flag wins", () => {
    expect(computeFeatureLimits(perm, false, true).unlimited).toBe(true);
  });
});
