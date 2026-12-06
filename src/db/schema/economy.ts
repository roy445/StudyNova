/* --------------------------------------------------- NOTIFY / ECONOMY */

import {
  pgTable,
  text,
  integer,
  boolean,
  timestamp,
  jsonb,
  uuid,
  index,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";

export const notifications = pgTable(
  "notifications",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    kind: text("kind").notNull().default("system"),
    title: text("title").notNull(),
    body: text("body").notNull().default(""),
    link: text("link").notNull().default(""),
    readAt: timestamp("read_at", { withTimezone: true }),
    dedupeKey: text("dedupe_key"),
    channel: text("channel").notNull().default("in_app"),
    scheduledAt: timestamp("scheduled_at", { withTimezone: true }),
    attempts: integer("attempts").notNull().default(0),
    deliveredAt: timestamp("delivered_at", { withTimezone: true }),
    lastError: text("last_error").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("notif_user_idx").on(t.userId, t.readAt), uniqueIndex("notif_dedupe_uq").on(t.dedupeKey)],
);

export const pushSubscriptions = pgTable(
  "push_subscriptions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    endpoint: text("endpoint").notNull(),
    p256dh: text("p256dh").notNull(),
    auth: text("auth").notNull(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("push_endpoint_uq").on(t.endpoint), index("push_user_idx").on(t.userId)],
);

export const novaAccounts = pgTable("nova_accounts", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  balance: integer("balance").notNull().default(0),
  lifetimeEarned: integer("lifetime_earned").notNull().default(0),
  lifetimeSpent: integer("lifetime_spent").notNull().default(0),
  updatedAt: updated(),
});

export const novaTransactions = pgTable(
  "nova_transactions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    amount: integer("amount").notNull(),
    balanceAfter: integer("balance_after").notNull(),
    reason: text("reason").notNull(),
    source: text("source").notNull().default("system"),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    idempotencyKey: text("idempotency_key").notNull(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("nova_tx_idem_uq").on(t.idempotencyKey), index("nova_tx_user_idx").on(t.userId)],
);

export const xpTransactions = pgTable(
  "xp_transactions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    amount: integer("amount").notNull(),
    totalAfter: integer("total_after").notNull(),
    reason: text("reason").notNull(),
    idempotencyKey: text("idempotency_key").notNull(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("xp_tx_idem_uq").on(t.idempotencyKey), index("xp_tx_user_idx").on(t.userId)],
);

export const achievements = pgTable(
  "achievements",
  {
    id: id(),
    code: text("code").notNull(),
    title: text("title").notNull(),
    description: text("description").notNull(),
    icon: text("icon").notNull().default("🏅"),
    target: integer("target").notNull().default(1),
    metric: text("metric").notNull(),
    rewardNova: integer("reward_nova").notNull().default(0),
    rewardXp: integer("reward_xp").notNull().default(0),
    rule: jsonb("rule").$type<Record<string, unknown>>().notNull().default({}),
    enabled: boolean("enabled").notNull().default(true),
    sortOrder: integer("sort_order").notNull().default(0),
  },
  (t) => [uniqueIndex("achievements_code_uq").on(t.code)],
);

export const userAchievements = pgTable(
  "user_achievements",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    achievementId: uuid("achievement_id").notNull().references(() => achievements.id, { onDelete: "cascade" }),
    progress: integer("progress").notNull().default(0),
    unlockedAt: timestamp("unlocked_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("user_ach_uq").on(t.userId, t.achievementId)],
);

export const dailyTasks = pgTable(
  "daily_tasks",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    taskDate: text("task_date").notNull(),
    code: text("code").notNull(),
    title: text("title").notNull(),
    target: integer("target").notNull().default(1),
    progress: integer("progress").notNull().default(0),
    rewardNova: integer("reward_nova").notNull().default(5),
    rewardXp: integer("reward_xp").notNull().default(10),
    claimedAt: timestamp("claimed_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("daily_task_uq").on(t.userId, t.taskDate, t.code)],
);
