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
    source: text("source").notNull().default("shop"), // shop | weekly_top3 | monthly_top3 | chest
    weekKey: text("week_key"), // 每週結算頒發時填該週（例如 2026-W51）
    acquiredAt: created(),
  },
  (t) => [
    uniqueIndex("user_avatar_frame_uq").on(t.userId, t.frameCode),
    index("user_avatar_frames_user_idx").on(t.userId),
  ],
);

/**
 * 使用者頭像設定：目前裝備的頭像框、稱號與名稱樣式。
 * avatarChoice 為舊欄位（曾經的內建頭像選擇），Wei 2026-12-14 起
 * 不再提供可選頭像；顯示層忽略它，保留欄位避免破壞舊資料。
 * 上傳的自訂頭像走 users.avatarSeed（upload:<uuid>）；沒有上傳時
 * 顯示依使用者固定分配的預設機器人。
 */
export const userAvatarSettings = pgTable("user_avatar_settings", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  avatarChoice: text("avatar_choice").notNull().default("initial"),
  equippedFrameCode: text("equipped_frame_code"),
  equippedTitleCode: text("equipped_title_code"),
  equippedNameStyleCode: text("equipped_name_style_code"),
  equippedChestAvatarCode: text("equipped_chest_avatar_code"),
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

/**
 * 使用者購買的稱號／名稱樣式（Wei 2026-12-14）。
 * kind: title | name_style；code 對應 src/lib/cosmetics.ts 目錄。
 * (userId, kind, code) 唯一：同一件不會重複擁有、重複扣點。
 * 裝備狀態在 user_avatar_settings 的 equipped_* 欄位，一次各裝一個。
 */
export const userCosmeticItems = pgTable(
  "user_cosmetic_items",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    kind: text("kind").notNull(), // title | name_style
    code: text("code").notNull(),
    source: text("source").notNull().default("shop"),
    createdAt: created(),
  },
  (t) => [
    uniqueIndex("user_cosmetic_item_uq").on(t.userId, t.kind, t.code),
    index("user_cosmetic_items_user_idx").on(t.userId, t.kind),
  ],
);
