import { describe, expect, it } from "vitest";
import { summarizeDailyFeatureUsage } from "@/server/usage-limits";

const FEATURES = [
  { feature: "ai_chat", freeDailyLimit: 5, proDailyLimit: 20 },
  { feature: "ocr", freeDailyLimit: -1, proDailyLimit: -1 },
];

describe("summarizeDailyFeatureUsage", () => {
  it("counts users, totals, and who hit their plan limit", () => {
    const out = summarizeDailyFeatureUsage(
      [
        { userId: "free-a", feature: "ai_chat", count: 5 },
        { userId: "free-b", feature: "ai_chat", count: 2 },
        { userId: "pro-a", feature: "ai_chat", count: 19 },
        { userId: "pro-b", feature: "ai_chat", count: 20 },
        { userId: "free-a", feature: "ocr", count: 99 },
      ],
      FEATURES,
      new Set(["pro-a", "pro-b"]),
    );
    expect(out).toEqual([
      { feature: "ai_chat", users: 4, total: 46, atLimit: 2 },
      { feature: "ocr", users: 1, total: 99, atLimit: 0 },
    ]);
  });

  it("unlimited (-1) or closed (0) limits never count as at-limit; unknown features are skipped", () => {
    const out = summarizeDailyFeatureUsage(
      [
        { userId: "u1", feature: "ocr", count: 1000 },
        { userId: "u1", feature: "ghost", count: 10 },
      ],
      [{ feature: "ocr", freeDailyLimit: -1, proDailyLimit: -1 }],
      new Set(),
    );
    expect(out).toEqual([{ feature: "ocr", users: 1, total: 1000, atLimit: 0 }]);
  });

  it("empty rows give an empty summary", () => {
    expect(summarizeDailyFeatureUsage([], FEATURES, new Set())).toEqual([]);
  });
});
