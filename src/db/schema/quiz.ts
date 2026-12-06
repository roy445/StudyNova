/* --------------------------------------------------------------- QUIZ */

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

export const questionBanks = pgTable(
  "question_banks",
  {
    id: id(),
    name: text("name").notNull(),
    description: text("description").notNull().default(""),
    subject: text("subject").notNull().default("其他"),
    grade: text("grade").notNull().default(""),
    educationLevel: text("education_level").notNull().default(""),
    semester: text("semester").notNull().default(""),
    publisher: text("publisher").notNull().default(""),
    source: text("source").notNull().default(""),
    tags: jsonb("tags").$type<string[]>().notNull().default([]),
    visibility: text("visibility").notNull().default("private"),
    status: text("status").notNull().default("draft"),
    scope: text("scope").notNull().default("global"), // global | exam:<id> | activity:<id> | challenge:<id> | other:<id>
    bankKind: text("bank_kind").notNull().default("global"), // global | exam | activity | challenge | other
    scopeMetadata: jsonb("scope_metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdBy: uuid("created_by").notNull().references(() => users.userId, { onDelete: "cascade" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("question_banks_subject_idx").on(t.subject, t.status), index("question_banks_creator_idx").on(t.createdBy, t.createdAt)],
);

export const questionVersions = pgTable(
  "question_versions",
  {
    id: id(),
    questionId: uuid("question_id").notNull(),
    version: integer("version").notNull(),
    snapshot: jsonb("snapshot").$type<Record<string, unknown>>().notNull().default({}),
    changeReason: text("change_reason").notNull().default(""),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("question_versions_uq").on(t.questionId, t.version), index("question_versions_question_idx").on(t.questionId, t.createdAt)],
);

export const questions = pgTable(
  "questions",
  {
    id: id(),
    bankId: uuid("bank_id").references(() => questionBanks.id, { onDelete: "set null" }),
    ownerId: uuid("owner_id").references(() => users.userId, { onDelete: "cascade" }),
    origin: text("origin").notNull().default("ai"), // ai | bank | admin | user
    targetBank: text("target_bank").notNull().default("general"),
    bankCategory: text("bank_category").notNull().default("general"),
    sourceLabel: text("source_label").notNull().default(""),
    subject: text("subject").notNull(),
    topic: text("topic").notNull().default(""),
    chapter: text("chapter").notNull().default(""),
    unit: text("unit").notNull().default(""),
    tags: jsonb("tags").$type<string[]>().notNull().default([]),
    sourceType: text("source_type").notNull().default("import"),
    estimatedSeconds: integer("estimated_seconds").notNull().default(90),
    points: integer("points").notNull().default(1),
    status: text("status").notNull().default("draft"),
    level: text("level").notNull().default("junior"),
    availableForPk: boolean("available_for_pk").notNull().default(true),
    difficulty: text("difficulty").notNull().default("normal"),
    type: text("type").notNull().default("single"), // single | multiple | fill | truefalse | short | reading
    stem: text("stem").notNull(),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: jsonb("answer").$type<string[]>().notNull().default([]),
    explanation: text("explanation").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    fingerprint: text("fingerprint").notNull(),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("questions_fingerprint_uq").on(t.fingerprint),
    index("questions_subject_idx").on(t.subject, t.difficulty),
    index("questions_bank_category_idx").on(t.bankCategory, t.type, t.level),
    index("questions_bank_id_idx").on(t.bankId, t.createdAt),
  ],
);

export const questionUsageStats = pgTable(
  "question_usage_stats",
  {
    questionId: uuid("question_id").primaryKey().references(() => questions.id, { onDelete: "cascade" }),
    appearanceCount: integer("appearance_count").notNull().default(0),
    answerCount: integer("answer_count").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    totalResponseMs: integer("total_response_ms").notNull().default(0),
    lastAppearedAt: timestamp("last_appeared_at", { withTimezone: true }),
    lastAnsweredAt: timestamp("last_answered_at", { withTimezone: true }),
    updatedAt: updated(),
  },
  (t) => [index("question_usage_stats_accuracy_idx").on(t.correctCount, t.answerCount), index("question_usage_stats_appearance_idx").on(t.appearanceCount)],
);

export const questionBankMemberships = pgTable(
  "question_bank_memberships",
  {
    id: id(),
    bankId: uuid("bank_id").notNull().references(() => questionBanks.id, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "cascade" }),
    relation: text("relation").notNull().default("included"),
    sourceMetadata: jsonb("source_metadata").$type<Record<string, unknown>>().notNull().default({}),
    addedBy: uuid("added_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("question_bank_membership_uq").on(t.bankId, t.questionId), index("question_bank_membership_question_idx").on(t.questionId), index("question_bank_membership_bank_idx").on(t.bankId, t.createdAt)],
);
