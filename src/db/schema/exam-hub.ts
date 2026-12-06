/* -------------------------------------------------------- EXAM HUB */

import {
  pgTable,
  text,
  integer,
  boolean,
  timestamp,
  jsonb,
  uuid,
  index,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";
import { questionBanks } from "./quiz";

export const examHubs = pgTable(
  "exam_hubs",
  {
    id: id(),
    name: text("name").notNull(),
    educationLevel: text("education_level").notNull(),
    schoolName: text("school_name").notNull().default(""),
    grade: integer("grade").notNull(),
    examNumber: text("exam_number").notNull(),
    targetScore: integer("target_score").notNull().default(60),
    openAt: timestamp("open_at", { withTimezone: true }),
    closeAt: timestamp("close_at", { withTimezone: true }),
    status: text("status").notNull().default("draft"),
    announcement: text("announcement").notNull().default(""),
    showMarquee: boolean("show_marquee").notNull().default(false),
    allowVocabulary: boolean("allow_vocabulary").notNull().default(true),
    allowSelfQuiz: boolean("allow_self_quiz").notNull().default(true),
    allowTimedExam: boolean("allow_timed_exam").notNull().default(true),
    allowScoreAnalysis: boolean("allow_score_analysis").notNull().default(true),
    formalScope: jsonb("formal_scope").$type<{ educationLevel: string; schoolName: string; grade: number; subject: string; examNumber: string; chapters: string[]; units: string[]; vocabularyRange: string[]; questionTypes: string[]; difficulty: string }>().notNull().default({ educationLevel: "", schoolName: "", grade: 1, subject: "", examNumber: "", chapters: [], units: [], vocabularyRange: [], questionTypes: [], difficulty: "normal" }),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "set null" }),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_hubs_match_idx").on(t.educationLevel, t.schoolName, t.grade, t.status), index("exam_hubs_window_idx").on(t.openAt, t.closeAt)],
);
