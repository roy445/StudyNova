import { fail } from "./core";

/**
 * Per-user traffic guard (Wei 2026-12-14): generous ceilings a normal
 * student never reaches; only abnormal bursts are stopped. In-memory
 * sliding windows per server instance on top of the existing DB-backed
 * per-route rate limits and AI daily quotas (those stay authoritative).
 * School NAT: many students share one IP, so the IP ceiling is far
 * higher than the per-user ceiling.
 */
export const TRAFFIC_LIMITS = {
  guest: { perMinute: 120, writePerMinute: 30, pollingPerMinute: 60, heavyPerMinute: 10, heavyConcurrency: 1 },
  free: { perMinute: 600, pollingPerMinute: 180, heavyPerMinute: 30, heavyConcurrency: 2 },
  pro: { perMinute: 1200, pollingPerMinute: 360, heavyPerMinute: 60, heavyConcurrency: 4 },
  ipPerMinute: 3000,
} as const;

const WINDOW_MS = 60_000;
const hits = new Map<string, number[]>();
const heavyActive = new Map<string, number>();

export function classifyTraffic(method: string, path: string): "polling" | "heavy" | "write" | "read" {
  if (/(heartbeat|presence|\/status$|\/jobs\/)/.test(path)) return "polling";
  if (method !== "GET" && /(\/ai\/|\/essay|\/compress|generate|export|artifact|image|pdf|upload|material|learning-path|speaking|tts)/i.test(path)) return "heavy";
  return method === "GET" ? "read" : "write";
}

function check(bucket: string, limit: number, now: number) {
  const list = (hits.get(bucket) ?? []).filter((t) => now - t < WINDOW_MS);
  if (list.length >= limit) {
    hits.set(bucket, list);
    const retryAfterSec = Math.max(1, Math.ceil((WINDOW_MS - (now - list[0])) / 1000));
    throw fail("RATE_LIMITED", {
      message: `請求太頻繁，請 ${retryAfterSec} 秒後再試。`,
      details: { retryAfterSec },
    });
  }
  list.push(now);
  hits.set(bucket, list);
  if (hits.size > 20_000) hits.clear();
}

export function enforceTrafficLimit(opts: {
  method: string;
  path: string;
  userId: string | null;
  role: string | null;
  isPro?: boolean;
  ip: string;
  now?: number;
}): () => void {
  const { method, path, userId, role, ip } = opts;
  const tier = opts.isPro ? TRAFFIC_LIMITS.pro : TRAFFIC_LIMITS.free;
  if (role === "admin" || role === "owner" || path === "/health" || path === "/system/cron") return () => {};
  const now = opts.now ?? Date.now();
  const kind = classifyTraffic(method, path);
  if (!userId) {
    check(`guest:${ip}`, TRAFFIC_LIMITS.guest.perMinute, now);
    if (kind === "write" || kind === "heavy") check(`guest-write:${ip}`, TRAFFIC_LIMITS.guest.writePerMinute, now);
    return () => {};
  }
  check(`user:${userId}`, tier.perMinute, now);
  check(`ip:${ip}`, TRAFFIC_LIMITS.ipPerMinute, now);
  if (kind === "polling") check(`poll:${userId}`, tier.pollingPerMinute, now);
  if (kind !== "heavy") return () => {};
  check(`heavy:${userId}`, tier.heavyPerMinute, now);
  const active = heavyActive.get(userId) ?? 0;
  if (active >= tier.heavyConcurrency) {
    throw fail("RATE_LIMITED", {
      message: "同時進行的 AI／生成工作太多了，請等目前的工作完成後再試。",
      details: { retryAfterSec: 10 },
    });
  }
  heavyActive.set(userId, active + 1);
  let released = false;
  return () => {
    if (released) return;
    released = true;
    const next = (heavyActive.get(userId) ?? 1) - 1;
    if (next <= 0) heavyActive.delete(userId);
    else heavyActive.set(userId, next);
  };
}

export function __resetTrafficLimitsForTests() {
  hits.clear();
  heavyActive.clear();
}
