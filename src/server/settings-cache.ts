import { eq } from "drizzle-orm";
import { db } from "@/db";
import { platformSettings } from "@/db/schema";

/**
 * Short-lived in-memory cache for rarely-changing platformSettings rows.
 *
 * Neon free-tier connections are scarce, and several settings (festival
 * theme, AI converter config, ...) are read from the database on nearly
 * every request -- e.g. GET /theme/active runs on every page load. A 60s
 * per-isolate TTL turns those reads into memory lookups after the first one,
 * while keeping admin changes visible within a minute. Admin writes do NOT
 * invalidate this cache (they live in admin-routes.ts); the 60s staleness is
 * the accepted trade-off -- the admin UI always shows the value it just saved
 * from the save response itself.
 *
 * Only use this for settings that are safe to be up to 60s stale. Never use
 * it for per-user data, quotas, or anything that must be read-your-writes.
 */
export const SETTINGS_CACHE_TTL_MS = 60_000;

export type SettingLoader = (key: string) => Promise<unknown>;

export class SettingsCache {
  private readonly entries = new Map<string, { value: unknown; expiresAt: number }>();

  constructor(
    private readonly loader: SettingLoader,
    private readonly ttlMs: number = SETTINGS_CACHE_TTL_MS,
  ) {}

  async get(key: string): Promise<unknown> {
    const hit = this.entries.get(key);
    if (hit && hit.expiresAt > Date.now()) return hit.value;
    const value = await this.loader(key);
    this.entries.set(key, { value, expiresAt: Date.now() + this.ttlMs });
    return value;
  }

  invalidate(key: string): void {
    this.entries.delete(key);
  }

  clear(): void {
    this.entries.clear();
  }
}

async function loadPlatformSetting(key: string): Promise<unknown> {
  const row = (await db.select({ value: platformSettings.value }).from(platformSettings).where(eq(platformSettings.key, key)).limit(1))[0];
  return row?.value ?? null;
}

export const platformSettingsCache = new SettingsCache(loadPlatformSetting, SETTINGS_CACHE_TTL_MS);

export async function getCachedSetting(key: string): Promise<unknown> {
  return platformSettingsCache.get(key);
}

export function invalidateCachedSetting(key: string): void {
  platformSettingsCache.invalidate(key);
}
