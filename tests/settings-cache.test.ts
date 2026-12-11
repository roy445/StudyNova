import { describe, expect, it, vi } from "vitest";
import { SettingsCache } from "@/server/settings-cache";

describe("SettingsCache", () => {
  it("serves repeated reads from memory within the TTL", async () => {
    vi.useFakeTimers();
    try {
      let calls = 0;
      const cache = new SettingsCache(
        async (key) => {
          calls += 1;
          return { key, n: calls };
        },
        60_000,
      );
      const first = await cache.get("ai_question_converter");
      const second = await cache.get("ai_question_converter");
      expect(first).toEqual({ key: "ai_question_converter", n: 1 });
      expect(second).toEqual({ key: "ai_question_converter", n: 1 });
      expect(calls).toBe(1);
    } finally {
      vi.useRealTimers();
    }
  });

  it("refetches after the TTL expires", async () => {
    vi.useFakeTimers();
    try {
      let calls = 0;
      const cache = new SettingsCache(async () => {
        calls += 1;
        return calls;
      }, 60_000);
      expect(await cache.get("some_setting_key")).toBe(1);
      await vi.advanceTimersByTimeAsync(59_000);
      expect(await cache.get("some_setting_key")).toBe(1);
      await vi.advanceTimersByTimeAsync(2_000);
      expect(await cache.get("some_setting_key")).toBe(2);
      expect(calls).toBe(2);
    } finally {
      vi.useRealTimers();
    }
  });

  it("invalidate forces a fresh read", async () => {
    let calls = 0;
    const cache = new SettingsCache(async () => {
      calls += 1;
      return calls;
    }, 60_000);
    expect(await cache.get("k")).toBe(1);
    cache.invalidate("k");
    expect(await cache.get("k")).toBe(2);
  });

  it("caches a missing key as null instead of refetching", async () => {
    let calls = 0;
    const cache = new SettingsCache(async () => {
      calls += 1;
      return null;
    }, 60_000);
    expect(await cache.get("nope")).toBeNull();
    expect(await cache.get("nope")).toBeNull();
    expect(calls).toBe(1);
  });
});
