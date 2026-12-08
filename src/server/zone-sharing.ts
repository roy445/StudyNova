import { boolean, pgTable, timestamp, uuid } from "drizzle-orm/pg-core";
import { eq } from "drizzle-orm";
import { db } from "@/db";
import { users } from "@/db/schema";

/**
 * Zone progress sharing consent (Phase 1).
 *
 * No existing user settings/metadata mechanism fits: user_settings has
 * only fixed profile columns (school, grade, goals, theme, …) and no
 * generic metadata column, so consent lives in its own tiny table
 * (drizzle/0153_zone_sharing.sql, idempotent). Default OFF — a friend
 * sees nothing until the user explicitly turns sharing on.
 *
 * The helpers degrade gracefully when the migration has not been run
 * yet: reads return { shareProgress: false, unconfigured: true } and
 * writes throw a clear error naming migration 0153 instead of a raw
 * database error. The coordinator registers the migration; the zone
 * toggle stays usable (OFF) until then.
 */

export const zoneSharing = pgTable("zone_sharing", {
  userId: uuid("user_id")
    .primaryKey()
    .references(() => users.userId, { onDelete: "cascade" }),
  shareProgress: boolean("share_progress").notNull().default(false),
  updatedAt: timestamp("updated_at", { withTimezone: true }).notNull().defaultNow(),
});

export type ZoneSharingState = { shareProgress: boolean; unconfigured: boolean };

function isMissingTable(error: unknown): boolean {
  const message = error instanceof Error ? error.message : String(error);
  return message.includes("zone_sharing") && (message.includes("does not exist") || message.includes("42P01"));
}

export async function getZoneSharing(userId: string): Promise<ZoneSharingState> {
  try {
    const row = (await db.select().from(zoneSharing).where(eq(zoneSharing.userId, userId)).limit(1))[0];
    return { shareProgress: row?.shareProgress ?? false, unconfigured: false };
  } catch (error) {
    if (isMissingTable(error)) return { shareProgress: false, unconfigured: true };
    throw error;
  }
}

export async function setZoneSharing(userId: string, shareProgress: boolean): Promise<ZoneSharingState> {
  try {
    const row = (
      await db
        .insert(zoneSharing)
        .values({ userId, shareProgress })
        .onConflictDoUpdate({ target: zoneSharing.userId, set: { shareProgress, updatedAt: new Date() } })
        .returning()
    )[0];
    return { shareProgress: row.shareProgress, unconfigured: false };
  } catch (error) {
    if (isMissingTable(error)) {
      throw new Error("分享設定尚未就緒：請先執行 migration 0153_zone_sharing.sql 再開啟分享。");
    }
    throw error;
  }
}
