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
