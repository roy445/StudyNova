/* -------------------------------------------------------- PLAN / STUDY */

import { sql } from "drizzle-orm";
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
import { id, created } from "./helpers";
import { users } from "./auth";

export const studyPlans = pgTable(
  "study_plans",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    planDate: text("plan_date").notNull(),
    totalMinutes: integer("total_minutes").notNull().default(0),
    blocks: jsonb("blocks").$type<Array<{ subject: string; minutes: number; focus: string; done: boolean }>>().notNull().default([]),
    rationale: text("rationale").notNull().default(""),
    generatedBy: text("generated_by").notNull().default("ai"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("plan_user_date_uq").on(t.userId, t.planDate)],
);

export const studyRecords = pgTable(
  "study_records",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    kind: text("kind").notNull(),
    subject: text("subject").notNull().default("其他"),
    minutes: integer("minutes").notNull().default(0),
    detail: jsonb("detail").$type<Record<string, unknown>>().notNull().default({}),
    recordDate: text("record_date").notNull(),
    createdAt: created(),
  },
  (t) => [index("study_records_user_date_idx").on(t.userId, t.recordDate)],
);

export const assignments = pgTable(
  "assignments",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    subject: text("subject").notNull().default("其他"),
    dueDate: text("due_date").notNull(),
    done: boolean("done").notNull().default(false),
    note: text("note").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("assignments_user_idx").on(t.userId, t.dueDate)],
);

export const tasks = pgTable(
  "tasks",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    detail: text("detail").notNull().default(""),
    source: text("source").notNull().default("manual"),
    dueDate: text("due_date"),
    done: boolean("done").notNull().default(false),
    createdAt: created(),
  },
  (t) => [index("tasks_user_idx").on(t.userId)],
);

export const focusSessions = pgTable(
  "focus_sessions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    subject: text("subject").notNull().default("其他"),
    minutes: integer("minutes").notNull(),
    reflection: text("reflection").notNull().default(""),
    roomId: uuid("room_id"),
    startedAt: timestamp("started_at", { withTimezone: true }).notNull().defaultNow(),
    plannedMinutes: integer("planned_minutes").notNull().default(0),
    elapsedSeconds: integer("elapsed_seconds").notNull().default(0),
    pausedAt: timestamp("paused_at", { withTimezone: true }),
    status: text("status").notNull().default("completed"),
    rewardGranted: boolean("reward_granted").notNull().default(true),
    studyRecorded: boolean("study_recorded").notNull().default(true),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [index("focus_user_idx").on(t.userId), uniqueIndex("focus_one_active_per_user_uq").on(t.userId).where(sql`${t.status} in ('running', 'paused')`)],
);
