/* --------------------------------------------------------------- GRADES */

import {
  pgTable,
  text,
  integer,
  boolean,
  timestamp,
  uuid,
  real,
  index,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";

export const grades = pgTable(
  "grades",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    subject: text("subject").notNull(),
    targetScore: real("target_score"),
    baselineScore: real("baseline_score"),
    achievedAt: timestamp("achieved_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("grades_user_subject_uq").on(t.userId, t.subject)],
);

export const gradeRecords = pgTable(
  "grade_records",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    subject: text("subject").notNull(),
    examName: text("exam_name").notNull(),
    examType: text("exam_type").notNull().default("quiz"), // midterm | quiz | mock | homework | daily
    examDate: text("exam_date").notNull(),
    fullScore: real("full_score").notNull().default(100),
    score: real("score").notNull(),
    percentage: real("percentage").notNull(),
    scope: text("scope").notNull().default(""),
    classAverage: real("class_average"),
    note: text("note").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("gr_user_subject_idx").on(t.userId, t.subject), index("gr_user_date_idx").on(t.userId, t.examDate)],
);

export const exams = pgTable(
  "exams",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    name: text("name").notNull(),
    examDate: text("exam_date").notNull(),
    note: text("note").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("exams_user_idx").on(t.userId, t.examDate)],
);

export const examSubjects = pgTable(
  "exam_subjects",
  {
    id: id(),
    examId: uuid("exam_id").notNull().references(() => exams.id, { onDelete: "cascade" }),
    subject: text("subject").notNull(),
    scope: text("scope").notNull().default(""),
    targetScore: real("target_score"),
  },
  (t) => [index("exam_subjects_exam_idx").on(t.examId)],
);

export const examDateAppeals = pgTable(
  "exam_date_appeals",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    examId: uuid("exam_id").references(() => exams.id, { onDelete: "cascade" }),
    examName: text("exam_name").notNull(),
    subject: text("subject").notNull().default(""),
    currentExamDate: text("current_exam_date").notNull().default(""),
    requestedExamDate: text("requested_exam_date").notNull(),
    requestedDaysRemaining: integer("requested_days_remaining"),
    reason: text("reason").notNull(),
    evidenceObjectId: uuid("evidence_object_id"),
    status: text("status").notNull().default("pending"),
    adminNote: text("admin_note").notNull().default(""),
    handledBy: uuid("handled_by").references(() => users.userId, { onDelete: "set null" }),
    handledAt: timestamp("handled_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_date_appeals_user_idx").on(t.userId, t.createdAt), index("exam_date_appeals_status_idx").on(t.status, t.createdAt)],
);

export const examDatePolicies = pgTable(
  "exam_date_policies",
  {
    id: id(),
    schoolName: text("school_name").notNull().default(""),
    educationLevel: text("education_level").notNull(),
    grade: integer("grade").notNull(),
    term: text("term").notNull(),
    examName: text("exam_name").notNull(),
    examDate: text("exam_date").notNull(),
    enabled: boolean("enabled").notNull().default(true),
    updatedBy: uuid("updated_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_date_policy_uq").on(t.schoolName, t.educationLevel, t.grade, t.term), index("exam_date_policy_match_idx").on(t.schoolName, t.educationLevel, t.grade, t.enabled)],
);
