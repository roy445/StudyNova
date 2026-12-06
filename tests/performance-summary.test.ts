import { describe, expect, it } from "vitest";
import { summarizeRoutePerformance } from "../src/server/routes/performance-routes";

describe("API route performance summary", () => {
  it("breaks the slow tail down by route and keeps the slowest requests", () => {
    const rows = [
      ...Array.from({ length: 20 }, (_, i) => ({ route: "POST /materials", method: "POST", status: 200, durationMs: 8000 + i * 100, requestId: `m${i}`, timestamp: "2026-12-06T00:00:00.000Z" })),
      ...Array.from({ length: 20 }, (_, i) => ({ route: "GET /api/notes", method: "GET", status: 200, durationMs: 120 + i, requestId: `n${i}`, timestamp: "2026-12-06T00:00:00.000Z" })),
      { route: "POST /admin/ai/provider-test", method: "POST", status: 503, durationMs: 30000, requestId: "slow1", timestamp: "2026-12-06T01:35:17.000Z" },
      { route: "POST /admin/ai/provider-test", method: "POST", status: 503, durationMs: 29000, requestId: "slow2", timestamp: "2026-12-06T01:35:17.000Z" },
    ];
    const { byRoute, slowTail } = summarizeRoutePerformance(rows);
    const materials = byRoute.find((entry) => entry.route === "POST /materials");
    expect(materials?.count).toBe(20);
    expect(materials?.p95).toBeGreaterThan(8000);
    const notes = byRoute.find((entry) => entry.route === "GET /api/notes");
    expect(notes?.p95).toBeLessThan(500);
    expect(byRoute[0]?.route).toBe("POST /materials");
    expect(slowTail[0]).toMatchObject({ requestId: "slow1", durationMs: 30000 });
    expect(slowTail[1]).toMatchObject({ requestId: "slow2", durationMs: 29000 });
  });

  it("does not give a P95 to a route with fewer than 5 samples", () => {
    const { byRoute } = summarizeRoutePerformance([
      { route: "GET /rare", method: "GET", status: 200, durationMs: 9000, requestId: "r1", timestamp: "" },
      { route: "GET /rare", method: "GET", status: 200, durationMs: 9500, requestId: "r2", timestamp: "" },
    ]);
    expect(byRoute[0]?.p95).toBeNull();
    expect(byRoute[0]?.count).toBe(2);
  });

  it("counts errors per route and skips rows without a duration", () => {
    const { byRoute } = summarizeRoutePerformance([
      ...Array.from({ length: 5 }, (_, i) => ({ route: "GET /flaky", method: "GET", status: i < 2 ? 500 : 200, durationMs: 100, requestId: `f${i}`, timestamp: "" })),
      { route: "GET /flaky", method: "GET", status: 200, durationMs: 0, requestId: "zero", timestamp: "" },
    ]);
    expect(byRoute[0]?.count).toBe(5);
    expect(byRoute[0]?.errorRate).toBeCloseTo(0.4);
  });
});
