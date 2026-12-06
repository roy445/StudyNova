import { and, desc, eq, gte, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "@/db";
import { aiUsageLogs, systemLogs } from "@/db/schema";
import { route, type RouteDef } from "../router";
import { todayStr } from "../core";
import { getObservabilityAlerts } from "../observability-alerts";

const metricSchema = z.object({
  name: z.enum(["FCP", "LCP", "CLS", "TBT", "TTI"]),
  value: z.number().finite().min(0).max(300000),
  route: z.string().max(160).default("/"),
  navigationType: z.string().max(40).optional(),
  device: z.string().max(40).optional(),
});

function percentile(values: number[], p: number) {
  if (!values.length) return null;
  const sorted = [...values].sort((a, b) => a - b);
  return Math.round(sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * p))] * 100) / 100;
}

export type PerfRow = { route?: string; message?: string; method?: string; status?: number; durationMs?: number; requestId?: string; timestamp?: string };

/**
 * Break the API latency window down by route so a slow P95 can be traced to
 * the routes that actually produce it. The site-wide P95 alone cannot tell
 * a slow AI call (up to a 30s provider timeout) apart from a slow page API;
 * the per-route P95 plus the single slowest requests can.
 * `rows` are the most recent perf log rows (newest first); only routes with
 * at least 5 samples get a P95, so one slow outlier cannot fake a route.
 */
export function summarizeRoutePerformance(rows: PerfRow[]) {
  const byRoute = new Map<string, { route: string; method: string; durations: number[]; errors: number }>();
  const tail: Array<{ route: string; method: string; status: number; durationMs: number; requestId: string; timestamp: string }> = [];
  for (const row of rows) {
    const durationMs = Number(row.durationMs ?? 0);
    if (!(durationMs > 0)) continue;
    const route = row.route ?? row.message ?? "";
    const method = row.method ?? "";
    const key = `${method} ${route}`;
    const entry = byRoute.get(key) ?? { route, method, durations: [], errors: 0 };
    entry.durations.push(durationMs);
    if (Number(row.status ?? 200) >= 400) entry.errors += 1;
    byRoute.set(key, entry);
    tail.push({ route, method, status: Number(row.status ?? 0), durationMs, requestId: row.requestId ?? "", timestamp: row.timestamp ?? "" });
  }
  const routes = [...byRoute.values()]
    .map((entry) => ({
      route: entry.route,
      method: entry.method,
      count: entry.durations.length,
      p50: percentile(entry.durations, 0.5),
      p95: entry.durations.length >= 5 ? percentile(entry.durations, 0.95) : null,
      errorRate: entry.durations.length ? entry.errors / entry.durations.length : 0,
    }))
    .sort((a, b) => (b.p95 ?? 0) - (a.p95 ?? 0))
    .slice(0, 10);
  tail.sort((a, b) => b.durationMs - a.durationMs);
  return { byRoute: routes, slowTail: tail.slice(0, 10) };
}

export const routes: RouteDef[] = [
  route({
    method: "POST",
    path: "/performance/vitals",
    auth: "none",
    rate: { limit: 120, windowSec: 3600, key: "performance-vitals" },
    handler: async (ctx) => {
      const body = await ctx.json(metricSchema);
      await db.insert(systemLogs).values({ userId: ctx.user?.userId ?? null, level: "metric", scope: "web-vitals", message: body.name, meta: { name: body.name, value: body.value, route: body.route, navigationType: body.navigationType ?? "", device: body.device ?? "unknown", timestamp: new Date().toISOString() } });
      return { recorded: true };
    },
  }),
  route({
    method: "GET",
    path: "/admin/performance",
    auth: "admin",
    handler: async () => {
      const since = new Date(Date.now() - 7 * 86400000);
      const perfRows = await db.select().from(systemLogs).where(and(eq(systemLogs.level, "perf"), gte(systemLogs.createdAt, since))).orderBy(desc(systemLogs.createdAt)).limit(5000);
      const vitalRows = await db.select().from(systemLogs).where(and(eq(systemLogs.level, "metric"), eq(systemLogs.scope, "web-vitals"), gte(systemLogs.createdAt, since))).orderBy(desc(systemLogs.createdAt)).limit(5000);
      const aiRows = await db.select({ latency: aiUsageLogs.latencyMs, success: aiUsageLogs.success, feature: aiUsageLogs.feature }).from(aiUsageLogs).where(gte(aiUsageLogs.createdAt, since)).limit(5000);
      const durations = perfRows.map((row) => Number(row.meta.durationMs ?? 0)).filter((value) => value > 0);
      const apiErrors = perfRows.filter((row) => Number(row.meta.status ?? 200) >= 400).length;
      const vitals = Object.fromEntries(["FCP", "LCP", "CLS", "TBT", "TTI"].map((name) => {
        const values = vitalRows.filter((row) => row.message === name).map((row) => Number(row.meta.value ?? 0));
        return [name, { count: values.length, p50: percentile(values, 0.5), p95: percentile(values, 0.95) }];
      }));
      const aiLatency = aiRows.map((row) => Number(row.latency ?? 0)).filter((value) => value > 0);
      const apiP95 = percentile(durations, 0.95);
      const routeSummary = summarizeRoutePerformance(perfRows.map((row) => ({ route: (row.meta.route as string | undefined) ?? row.message, method: row.meta.method as string | undefined, status: row.meta.status as number | undefined, durationMs: row.meta.durationMs as number | undefined, requestId: row.meta.requestId as string | undefined, timestamp: row.meta.timestamp as string | undefined })));
      const alerts = getObservabilityAlerts({ apiRequests: durations.length, apiErrorRate: durations.length ? apiErrors / durations.length : 0, apiP95Ms: apiP95, aiRequests: aiRows.length, aiFailures: aiRows.filter((row) => !row.success).length });
      return {
        window: { since: since.toISOString(), until: new Date().toISOString() },
        homepage: vitals,
        api: { requests: durations.length, p50: percentile(durations, 0.5), p95: apiP95, p99: percentile(durations, 0.99), errorRate: durations.length ? apiErrors / durations.length : 0, byRoute: routeSummary.byRoute, slowTail: routeSummary.slowTail },
        ai: { requests: aiRows.length, averageMs: aiLatency.length ? Math.round(aiLatency.reduce((a, b) => a + b, 0) / aiLatency.length) : null, p95: percentile(aiLatency, 0.95), failures: aiRows.filter((row) => !row.success).length },
        health: { status: alerts.some((alert) => alert.severity === "critical") ? "critical" : alerts.length ? "warning" : "healthy", alerts },
        upload: { averageSpeedBytesPerSecond: null, failureRate: null },
        database: { p95: null },
        cache: { hitRate: null },
        recent: perfRows.slice(0, 100).map((row) => ({ route: row.meta.route ?? row.message, method: row.meta.method ?? "", status: row.meta.status ?? 0, durationMs: row.meta.durationMs ?? 0, requestId: row.meta.requestId ?? "", timestamp: row.createdAt })),
        collectedAt: new Date().toISOString(),
        date: todayStr(),
      };
    },
  }),
];
