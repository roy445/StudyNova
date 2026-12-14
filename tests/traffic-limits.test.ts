import { beforeEach, describe, expect, it } from "vitest";
import { classifyTraffic, enforceTrafficLimit, __resetTrafficLimitsForTests } from "@/server/traffic-limits";

const base = { method: "GET", path: "/dashboard", userId: "u1", role: "student", ip: "1.2.3.4", now: 1_000_000 };

describe("traffic limits", () => {
  beforeEach(() => __resetTrafficLimitsForTests());
  it("classifies polling and heavy generation", () => {
    expect(classifyTraffic("POST", "/pk/presence/heartbeat")).toBe("polling");
    expect(classifyTraffic("POST", "/ai/chat")).toBe("heavy");
    expect(classifyTraffic("GET", "/dashboard")).toBe("read");
  });
  it("admin exempt", () => {
    for (let i = 0; i < 700; i++) enforceTrafficLimit({ ...base, role: "admin" });
  });
  it("guest stricter than user with retry-after detail", () => {
    let err: { status?: number; details?: { retryAfterSec?: number } } | null = null;
    try { for (let i = 0; i < 121; i++) enforceTrafficLimit({ ...base, userId: null, role: null }); } catch (e) { err = e as { status?: number; details?: { retryAfterSec?: number } }; }
    expect(err?.status).toBe(429);
    expect(err?.details?.retryAfterSec).toBeGreaterThan(0);
  });
  it("PRO gets higher concurrency than free", () => {
    for (let i = 0; i < 4; i++) enforceTrafficLimit({ ...base, method: "POST", path: "/ai/chat", isPro: true });
    expect(() => enforceTrafficLimit({ ...base, method: "POST", path: "/ai/chat", isPro: true })).toThrow();
  });
  it("heavy concurrency max 2, release frees slot", () => {
    const r1 = enforceTrafficLimit({ ...base, method: "POST", path: "/ai/chat" });
    enforceTrafficLimit({ ...base, method: "POST", path: "/ai/chat" });
    expect(() => enforceTrafficLimit({ ...base, method: "POST", path: "/ai/chat" })).toThrow();
    r1();
    enforceTrafficLimit({ ...base, method: "POST", path: "/ai/chat" });
  });
});
