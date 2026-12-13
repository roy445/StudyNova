/* ------------------------------------------------- AVATAR / FRAMES / SHOP */

import { pgTable, text, timestamp, uuid, index, uniqueIndex } from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";

/**
 * 使用者擁有的頭像框（商店購買或每週排行榜結算獎勵）。
 * frameCode 對應 src/lib/avatar-frames.ts 的目錄（shop 框可購買，
 * weekly_top3 框只由每週結算頒發，不在商店販售）。
 * (userId, frameCode) 唯一：同一框不會重複擁有、重複扣點。
 */
export const userAvatarFrames = pgTable(
  "user_avatar_frames",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    frameCode: text("frame_code").notNull(),
    source: text("source").notNull().default("shop"), // shop | weekly_top3
    weekKey: text("week_key"), // 每週結算頒發時填該週（例如 2026-W51）
    acquiredAt: created(),
  },
  (t) => [
    uniqueIndex("user_avatar_frame_uq").on(t.userId, t.frameCode),
    index("user_avatar_frames_user_idx").on(t.userId),
  ],
);

/**
 * 使用者頭像設定：內建頭像選擇 + 目前裝備的頭像框。
 * avatarChoice: "initial"（預設，顯示名字首字）或內建頭像代碼
 * （fox、panda…，見 src/lib/avatar-frames.ts）。
 * 上傳的自訂頭像仍走 users.avatarSeed（upload:<uuid>），優先於內建頭像。
 * equippedFrameCode: 目前裝備的框（null = 不裝框）；一次只能裝一個。
 */
export const userAvatarSettings = pgTable("user_avatar_settings", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  avatarChoice: text("avatar_choice").notNull().default("initial"),
  equippedFrameCode: text("equipped_frame_code"),
  updatedAt: updated(),
});

/**
 * 每週排行榜結算紀錄。weekKey 唯一（例如 2026-W51）：同一週最多結算
 * 一次，重跑同一週不會重複頒框。top1/2/3 為該週前 3 名（不足 3 人時
 * 為 null；該週無人完成測驗時三者皆 null，但結算紀錄仍會寫入）。
 */
export const weeklyLeaderboardSettlements = pgTable(
  "weekly_leaderboard_settlements",
  {
    id: id(),
    weekKey: text("week_key").notNull(),
    settledAt: created(),
    top1UserId: uuid("top1_user_id").references(() => users.userId, { onDelete: "set null" }),
    top2UserId: uuid("top2_user_id").references(() => users.userId, { onDelete: "set null" }),
    top3UserId: uuid("top3_user_id").references(() => users.userId, { onDelete: "set null" }),
    detail: text("detail").notNull().default(""),
  },
  (t) => [uniqueIndex("weekly_settlement_week_uq").on(t.weekKey)],
);
