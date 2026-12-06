/* ---------------------------------------------------------- WEEKLY EXAM */

import {
  pgTable,
  text,
  integer,
  boolean,
  timestamp,
  jsonb,
  uuid,
  real,
  index,
  uniqueIndex,
  foreignKey,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";
import { storageObjects } from "./storage";

export const weeklyExamWeeks = pgTable(
  "weekly_exam_weeks",
  {
    id: id(),
    weekCode: text("week_code").notNull(), // 2026-W35
    title: text("title").notNull(),
    note: text("note").notNull().default(""),
    status: text("status").notNull().default("draft"), // draft | published | closed | archived
    openMode: text("open_mode").notNull().default("schedule"), // schedule | manual_open | manual_close
    openDays: jsonb("open_days").$type<number[]>().notNull().default([6, 0]),
    openTime: text("open_time").notNull().default("08:00"),
    closeTime: text("close_time").notNull().default("23:59"),
    openFrom: timestamp("open_from", { withTimezone: true }),
    openUntil: timestamp("open_until", { withTimezone: true }),
    templateVersionId: uuid("template_version_id"),
    novaCost: integer("nova_cost").notNull().default(0),
    proOnly: boolean("pro_only").notNull().default(false),
    allowedUserIds: jsonb("allowed_user_ids").$type<string[]>().notNull().default([]),
    allowedGroupIds: jsonb("allowed_group_ids").$type<string[]>().notNull().default([]),
    allowedIdentityGroupIds: jsonb("allowed_identity_group_ids").$type<string[]>().notNull().default([]),
    highlightMap: jsonb("highlight_map").$type<Record<string, string>>().notNull().default({
      yellow: "本次考試",
      green: "重要",
      blue: "句子",
      pink: "單字",
      orange: "注意",
    }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("weeks_code_uq").on(t.weekCode), index("weeks_status_idx").on(t.status)],
);

export const weeklyExamFiles = pgTable(
  "weekly_exam_files",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    fileKind: text("file_kind").notNull(), // paper | answer | magazine | extra
    orderIndex: integer("order_index").notNull().default(0),
    ocrText: text("ocr_text").notNull().default(""),
    ocrStatus: text("ocr_status").notNull().default("pending"),
    highlights: jsonb("highlights").$type<Array<{ color: string; x: number; y: number; w: number; h: number; note?: string }>>().notNull().default([]),
    createdAt: created(),
  },
  (t) => [index("week_files_idx").on(t.weekId, t.fileKind, t.orderIndex)],
);

export const weeklyExamDrafts = pgTable(
  "weekly_exam_drafts",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    templateVersionId: uuid("template_version_id"),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    confidence: real("confidence").notNull().default(0),
    status: text("status").notNull().default("draft"), // draft | confirmed | discarded
    createdAt: created(),
  },
  (t) => [index("week_draft_idx").on(t.weekId, t.status)],
);

export const weeklyExamTemplates = pgTable(
  "weekly_exam_templates",
  {
    id: id(),
    name: text("name").notNull(),
    description: text("description").notNull().default(""),
    educationLevel: text("education_level").notNull().default("senior"),
    grade: text("grade").notNull().default(""),
    textbook: text("textbook").notNull().default(""),
    scope: text("scope").notNull().default(""),
    notes: text("notes").notNull().default(""),
    purpose: text("purpose").notNull().default("UNIT_TEST"),
    activeVersionId: uuid("active_version_id"),
    enabled: boolean("enabled").notNull().default(true),
    createdBy: uuid("created_by").notNull().references(() => users.userId, { onDelete: "restrict" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("weekly_exam_templates_purpose_idx").on(t.purpose, t.enabled), index("weekly_exam_templates_created_idx").on(t.createdAt)],
);

export const weeklyExamTemplateVersions = pgTable(
  "weekly_exam_template_versions",
  {
    id: id(),
    templateId: uuid("template_id").notNull().references(() => weeklyExamTemplates.id, { onDelete: "cascade" }),
    version: integer("version").notNull(),
    status: text("status").notNull().default("draft"), // draft | analyzing | validated | active | failed | archived
    sourceFileId: uuid("source_file_id").references(() => weeklyExamFiles.id, { onDelete: "set null" }),
    sourceFileName: text("source_file_name").notNull().default(""),
    sourceObjectId: uuid("source_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    analysisResult: jsonb("analysis_result").$type<Record<string, unknown>>().notNull().default({}),
    questionStructure: jsonb("question_structure").$type<Record<string, unknown>>().notNull().default({}),
    scoring: jsonb("scoring").$type<Record<string, unknown>>().notNull().default({}),
    changes: jsonb("changes").$type<Record<string, unknown>>().notNull().default({}),
    validationErrors: jsonb("validation_errors").$type<string[]>().notNull().default([]),
    sourcePreviewUrl: text("source_preview_url").notNull().default(""),
    createdBy: uuid("created_by").notNull().references(() => users.userId, { onDelete: "restrict" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("weekly_exam_template_version_uq").on(t.templateId, t.version), index("weekly_exam_template_versions_status_idx").on(t.status)],
);

export const weeklyExamQuestions = pgTable(
  "weekly_exam_questions",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    orderIndex: integer("order_index").notNull().default(0),
    stem: text("stem").notNull(),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: jsonb("answer").$type<string[]>().notNull().default([]),
    explanation: text("explanation").notNull().default(""),
    aiConfidence: real("ai_confidence").notNull().default(0),
    needsReview: boolean("needs_review").notNull().default(false),
    published: boolean("published").notNull().default(false),
  },
  (t) => [index("week_q_idx").on(t.weekId, t.orderIndex)],
);

export const weeklyExamAnswers = pgTable(
  "weekly_exam_answers",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    questionNumber: integer("question_number").notNull(),
    answerText: text("answer_text").notNull(),
    matchedQuestionId: uuid("matched_question_id"),
    confidence: real("confidence").notNull().default(0),
  },
  (t) => [
    index("week_ans_idx").on(t.weekId, t.questionNumber),
    foreignKey({
      columns: [t.matchedQuestionId],
      foreignColumns: [weeklyExamQuestions.id],
      name: "week_answers_question_fk",
    }).onDelete("set null"),
  ],
);

export const weeklyExamWords = pgTable(
  "weekly_exam_words",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    word: text("word").notNull(),
    meaning: text("meaning").notNull().default(""),
    example: text("example").notNull().default(""),
    highlightColor: text("highlight_color").notNull().default("pink"),
    published: boolean("published").notNull().default(false),
  },
  (t) => [index("week_words_idx").on(t.weekId)],
);

export const weeklyExamSentences = pgTable(
  "weekly_exam_sentences",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    en: text("en").notNull(),
    zh: text("zh").notNull().default(""),
    highlightColor: text("highlight_color").notNull().default("blue"),
    published: boolean("published").notNull().default(false),
  },
  (t) => [index("week_sent_idx").on(t.weekId)],
);

export const weeklyExamAttempts = pgTable(
  "weekly_exam_attempts",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("in_progress"),
    responses: jsonb("responses").$type<Record<string, string[]>>().notNull().default({}),
    startedAt: created(),
    submittedAt: timestamp("submitted_at", { withTimezone: true }),
  },
  (t) => [index("week_attempt_idx").on(t.weekId, t.userId)],
);

export const weeklyExamResults = pgTable(
  "weekly_exam_results",
  {
    id: id(),
    weekId: uuid("week_id").notNull().references(() => weeklyExamWeeks.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    attemptId: uuid("attempt_id").references(() => weeklyExamAttempts.id, { onDelete: "set null" }),
    score: real("score").notNull().default(0),
    total: integer("total").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    reciteCompleted: boolean("recite_completed").notNull().default(false),
    rewardGranted: boolean("reward_granted").notNull().default(false),
    createdAt: created(),
  },
  (t) => [uniqueIndex("week_result_uq").on(t.weekId, t.userId)],
);
