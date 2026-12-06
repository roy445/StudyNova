import { eq } from "drizzle-orm";
import { index, integer, pgTable, text, timestamp, uniqueIndex, uuid } from "drizzle-orm/pg-core";
import { db } from "@/db";
import { users } from "@/db/schema";

/**
 * Per-user daily quota bonuses (e.g. referral tier rewards).
 *
 * The quota system is per-feature per-plan (featurePermissions) with no
 * per-user override, so a bonus that a user EARNS (by inviting friends)
 * needs its own record. featureState adds the active bonus to the daily
 * limit (and the monthly limit by bonus x 30), and consumeFeature
 * enforces the boosted limit automatically because it reads state.limit.
 *
 * A bonus is an extra DAILY allowance. `feature` is a feature key, or
 * "all" for a global bonus that applies to every limited feature.
 * `source` / `sourceRef` identify what granted it (e.g. source
 * "referral_tier", sourceRef "t3"); the unique index makes a re-grant a
 * no-op, so a tier can never be granted twice. `expiresAt` null means
 * the bonus never expires (referral tier bonuses are permanent).
 *
 * Drizzle definition lives here (learning-paths / referrals precedent);
 * drizzle/0146_quota_bonuses.sql is the source of truth for live.
 */

const qbId = () => uuid("id").primaryKey().defaultRandom();
const qbCreated = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();

export const userQuotaBonuses = pgTable(
  "user_quota_bonuses",
  {
    id: qbId(),
    userId: uuid("user_id")
      .notNull()
      .references(() => users.userId, { onDelete: "cascade" }),
    feature: text("feature").notNull().default("all"),
    bonus: integer("bonus").notNull(),
    source: text("source").notNull(),
    sourceRef: text("source_ref").notNull().default(""),
    grantedAt: timestamp("granted_at", { withTimezone: true }).notNull().defaultNow(),
    expiresAt: timestamp("expires_at", { withTimezone: true }),
    createdAt: qbCreated(),
  },
  (t) => [
    uniqueIndex("user_quota_bonuses_source_uq").on(t.userId, t.source, t.sourceRef, t.feature),
    index("user_quota_bonuses_user_idx").on(t.userId),
  ],
);

export type QuotaBonusRow = { feature: string; bonus: number; expiresAt: Date | null };

/** Pure: sum the active bonuses that apply to a feature ("all" applies everywhere). */
export function sumQuotaBonusForFeature(bonuses: readonly QuotaBonusRow[], feature: string, now = new Date()): number {
  let total = 0;
  for (const b of bonuses) {
    if (b.expiresAt && new Date(b.expiresAt) <= now) continue;
    if (b.feature === "all" || b.feature === feature) total += b.bonus;
  }
  return total;
}

/** One query: all active bonuses for a user, grouped by feature key. */
export async function getUserQuotaBonusMap(userId: string): Promise<Map<string, number>> {
  const rows = await db
    .select({ feature: userQuotaBonuses.feature, bonus: userQuotaBonuses.bonus, expiresAt: userQuotaBonuses.expiresAt })
    .from(userQuotaBonuses)
    .where(eq(userQuotaBonuses.userId, userId));
  const map = new Map<string, number>();
  const now = new Date();
  for (const row of rows) {
    if (row.expiresAt && new Date(row.expiresAt) <= now) continue;
    map.set(row.feature, (map.get(row.feature) ?? 0) + row.bonus);
  }
  return map;
}

/** Single-feature total (feature-specific bonus + the global "all" bonus). */
export async function getUserQuotaBonus(userId: string, feature: string): Promise<number> {
  const map = await getUserQuotaBonusMap(userId);
  return (map.get(feature) ?? 0) + (map.get("all") ?? 0);
}

/**
 * Idempotent grant: the unique index on (userId, source, sourceRef,
 * feature) makes a re-grant a no-op, so a tier reward can never be
 * granted twice even if the grant check runs again.
 */
export async function grantQuotaBonus(params: {
  userId: string;
  feature?: string;
  bonus: number;
  source: string;
  sourceRef?: string;
  expiresAt?: Date | null;
}): Promise<{ applied: boolean }> {
  if (params.bonus <= 0) return { applied: false };
  const inserted = await db
    .insert(userQuotaBonuses)
    .values({
      userId: params.userId,
      feature: params.feature ?? "all",
      bonus: params.bonus,
      source: params.source,
      sourceRef: params.sourceRef ?? "",
      expiresAt: params.expiresAt ?? null,
    })
    .onConflictDoNothing()
    .returning({ id: userQuotaBonuses.id });
  return { applied: Boolean(inserted[0]) };
}

/** All bonuses a user holds (for display on the share page / admin). */
export async function listUserQuotaBonuses(
  userId: string,
): Promise<Array<{ feature: string; bonus: number; source: string; sourceRef: string; grantedAt: Date; expiresAt: Date | null }>> {
  const rows = await db.select().from(userQuotaBonuses).where(eq(userQuotaBonuses.userId, userId)).orderBy(userQuotaBonuses.grantedAt);
  return rows.map((r) => ({ feature: r.feature, bonus: r.bonus, source: r.source, sourceRef: r.sourceRef, grantedAt: r.grantedAt, expiresAt: r.expiresAt }));
}
