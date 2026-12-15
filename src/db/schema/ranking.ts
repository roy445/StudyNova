import { pgTable, text, integer, timestamp, uuid, index, uniqueIndex } from "drizzle-orm/pg-core";
import { id, created } from "./helpers";
import { users } from "./auth";

/** 排行榜積分事件：白名單 Nova 入帳的折算紀錄（drizzle/0207）。 */
export const rankingPointEvents = pgTable("ranking_point_events", {
  id: id(),
  userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  source: text("source").notNull(),
  novaAmount: integer("nova_amount").notNull(),
  points: integer("points").notNull(),
  questions: integer("questions").notNull().default(0),
  paperGrade: integer("paper_grade"),
  seasonGrade: integer("season_grade").notNull(),
  monthKey: text("month_key").notNull(),
  idempotencyKey: text("idempotency_key").notNull(),
  createdAt: created(),
}, (t) => [
  uniqueIndex("ranking_point_idem_uq").on(t.idempotencyKey),
  index("ranking_point_month_idx").on(t.monthKey, t.seasonGrade),
  index("ranking_point_user_idx").on(t.userId),
]);

/** 寶箱領取：每人每階只能開一次。 */
export const userChestClaims = pgTable("user_chest_claims", {
  id: id(),
  userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  tier: integer("tier").notNull(),
  lifetimePoints: integer("lifetime_points").notNull(),
  claimedAt: created(),
}, (t) => [uniqueIndex("user_chest_claim_uq").on(t.userId, t.tier)]);

/** 每月年級結算：(month, grade) 唯一，冪等。 */
export const monthlyLeaderboardSettlements = pgTable("monthly_leaderboard_settlements", {
  id: id(),
  monthKey: text("month_key").notNull(),
  grade: integer("grade").notNull(),
  settledAt: created(),
  top1UserId: uuid("top1_user_id").references(() => users.userId, { onDelete: "set null" }),
  top2UserId: uuid("top2_user_id").references(() => users.userId, { onDelete: "set null" }),
  top3UserId: uuid("top3_user_id").references(() => users.userId, { onDelete: "set null" }),
  detail: text("detail").notNull().default(""),
}, (t) => [uniqueIndex("monthly_settlement_uq").on(t.monthKey, t.grade)]);

/** 每月每年級前 5 名專屬兌換券：二選一領 Nova 或純裝飾禮包（drizzle/0234）。 */
export const leaderboardCoupons = pgTable("leaderboard_coupons", {
  id: id(),
  userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  monthKey: text("month_key").notNull(),
  grade: integer("grade").notNull(),
  rank: integer("rank").notNull(),
  novaAmount: integer("nova_amount").notNull(),
  status: text("status").notNull().default("available"), // available | redeemed
  redeemedChoice: text("redeemed_choice"), // nova | bundle
  bundleCode: text("bundle_code"),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  redeemedAt: timestamp("redeemed_at", { withTimezone: true }),
  createdAt: created(),
}, (t) => [
  uniqueIndex("leaderboard_coupon_rank_uq").on(t.monthKey, t.grade, t.rank),
  uniqueIndex("leaderboard_coupon_user_uq").on(t.monthKey, t.grade, t.userId),
  index("leaderboard_coupon_user_idx").on(t.userId, t.status),
]);
