/* ---------------------------------------------- EXAM PREP CENTER */
/* ------------------------------------------ EXAM PREP MULTIPLAYER ROOMS */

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
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { aiBackgroundJobs } from "./admin";
import { users } from "./auth";
import { examHubs } from "./exam-hub";
import { questionBanks, questions } from "./quiz";
import { storageObjects } from "./storage";

export const examPrepActivities = pgTable(
  "exam_prep_activities",
  {
    id: id(),
    slug: text("slug").notNull(),
    name: text("name").notNull(),
    description: text("description").notNull().default(""),
    educationLevel: text("education_level").notNull(),
    grade: integer("grade").notNull(),
    semester: text("semester").notNull().default(""),
    examName: text("exam_name").notNull(),
    scope: text("scope").notNull().default(""),
    timezone: text("timezone").notNull().default("Asia/Taipei"),
    openMode: text("open_mode").notNull().default("manual"), // manual | scheduled
    status: text("status").notNull().default("draft"), // draft | analyzing | pending_review | scheduled | open | closed | archived
    openAt: timestamp("open_at", { withTimezone: true }),
    closeAt: timestamp("close_at", { withTimezone: true }),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "set null" }),
    settings: jsonb("settings").$type<Record<string, unknown>>().notNull().default({}),
    createdBy: uuid("created_by").notNull().references(() => users.userId, { onDelete: "restrict" }),
    publishedAt: timestamp("published_at", { withTimezone: true }),
    archivedAt: timestamp("archived_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_prep_activities_slug_uq").on(t.slug), index("exam_prep_activities_status_window_idx").on(t.status, t.openAt, t.closeAt), index("exam_prep_activities_target_idx").on(t.educationLevel, t.grade, t.status)],
);

export const examPrepSubjects = pgTable(
  "exam_prep_subjects",
  {
    id: id(),
    activityId: uuid("activity_id").notNull().references(() => examPrepActivities.id, { onDelete: "cascade" }),
    subject: text("subject").notNull(),
    chapters: jsonb("chapters").$type<string[]>().notNull().default([]),
    units: jsonb("units").$type<string[]>().notNull().default([]),
    questionTypes: jsonb("question_types").$type<string[]>().notNull().default([]),
    difficulty: text("difficulty").notNull().default("normal"),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "set null" }),
    openAt: timestamp("open_at", { withTimezone: true }),
    closeAt: timestamp("close_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_prep_subjects_activity_subject_uq").on(t.activityId, t.subject), index("exam_prep_subjects_activity_idx").on(t.activityId)],
);

export const examPkRooms = pgTable(
  "exam_pk_rooms",
  {
    id: id(),
    roomCode: text("room_code").notNull(),
    activityId: uuid("activity_id").notNull().references(() => examPrepActivities.id, { onDelete: "restrict" }),
    hostUserId: uuid("host_user_id").notNull().references(() => users.userId, { onDelete: "restrict" }),
    subject: text("subject").notNull(),
    scope: text("scope").notNull().default(""),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "restrict" }),
    status: text("status").notNull().default("WAITING"),
    maxPlayers: integer("max_players").notNull().default(50),
    durationMinutes: integer("duration_minutes").notNull().default(50),
    createdAt: created(),
    startedAt: timestamp("started_at", { withTimezone: true }),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("exam_pk_rooms_code_uq").on(t.roomCode), index("exam_pk_rooms_status_idx").on(t.status, t.createdAt), index("exam_pk_rooms_activity_idx").on(t.activityId, t.createdAt)],
);

export const examPkParticipants = pgTable(
  "exam_pk_participants",
  {
    id: id(),
    roomId: uuid("room_id").notNull().references(() => examPkRooms.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    // The production migration names this timestamp joined_at.
    joinedAt: timestamp("joined_at", { withTimezone: true }).notNull().defaultNow(),
    status: text("status").notNull().default("JOINED"),
    submittedAt: timestamp("submitted_at", { withTimezone: true }),
    score: real("score"),
    correctCount: integer("correct_count").notNull().default(0),
    wrongCount: integer("wrong_count").notNull().default(0),
    unansweredCount: integer("unanswered_count").notNull().default(0),
    rank: integer("rank"),
    lastSeenAt: timestamp("last_seen_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("exam_pk_participants_room_user_uq").on(t.roomId, t.userId), index("exam_pk_participants_room_idx").on(t.roomId, t.joinedAt), index("exam_pk_participants_user_idx").on(t.userId, t.joinedAt)],
);

export const examPkQuestions = pgTable(
  "exam_pk_questions",
  {
    id: id(),
    roomId: uuid("room_id").notNull().references(() => examPkRooms.id, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "restrict" }),
    orderIndex: integer("order_index").notNull(),
    questionVersion: integer("question_version").notNull().default(1),
    snapshot: jsonb("snapshot").$type<Record<string, unknown>>().notNull().default({}),
  },
  (t) => [uniqueIndex("exam_pk_questions_room_order_uq").on(t.roomId, t.orderIndex), uniqueIndex("exam_pk_questions_room_question_uq").on(t.roomId, t.questionId), index("exam_pk_questions_room_idx").on(t.roomId, t.orderIndex)],
);

export const examPkAnswers = pgTable(
  "exam_pk_answers",
  {
    id: id(),
    roomId: uuid("room_id").notNull().references(() => examPkRooms.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => examPkQuestions.id, { onDelete: "cascade" }),
    answer: jsonb("answer").$type<string[]>().notNull().default([]),
    isCorrect: boolean("is_correct").notNull().default(false),
    answeredAt: timestamp("answered_at", { withTimezone: true }).notNull().defaultNow(),
    submittedAt: timestamp("submitted_at", { withTimezone: true }),
    timeSpent: integer("time_spent").notNull().default(0),
    changedCount: integer("changed_count").notNull().default(0),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_pk_answers_room_user_question_uq").on(t.roomId, t.userId, t.questionId), index("exam_pk_answers_room_idx").on(t.roomId, t.updatedAt), index("exam_pk_answers_user_idx").on(t.userId, t.roomId)],
);

export const examPkAnswerHistory = pgTable(
  "exam_pk_answer_history",
  {
    id: id(),
    roomId: uuid("room_id").notNull().references(() => examPkRooms.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => examPkQuestions.id, { onDelete: "cascade" }),
    oldAnswer: jsonb("old_answer").$type<string[]>().notNull().default([]),
    newAnswer: jsonb("new_answer").$type<string[]>().notNull().default([]),
    changedAt: created(),
  },
  (t) => [index("exam_pk_answer_history_room_idx").on(t.roomId, t.changedAt), index("exam_pk_answer_history_user_idx").on(t.userId, t.roomId)],
);

export const examPrepImportJobs = pgTable(
  "exam_prep_import_jobs",
  {
    id: id(),
    activityId: uuid("activity_id").notNull().references(() => examPrepActivities.id, { onDelete: "cascade" }),
    uploadedBy: uuid("uploaded_by").notNull().references(() => users.userId, { onDelete: "restrict" }),
    filename: text("filename").notNull(),
    mimeType: text("mime_type").notNull(),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    checksum: text("checksum").notNull().default(""),
    status: text("status").notNull().default("uploaded"), // uploaded | processing | pending_review | completed | failed | cancelled
    stage: text("stage").notNull().default("uploaded"), // upload | pages | ocr | question_split | ready | failed
    progress: integer("progress").notNull().default(0),
    pageCount: integer("page_count").notNull().default(0),
    draftCount: integer("draft_count").notNull().default(0),
    errorMessage: text("error_message").notNull().default(""),
    startedAt: timestamp("started_at", { withTimezone: true }),
    completedAt: timestamp("completed_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_prep_import_jobs_activity_idx").on(t.activityId, t.createdAt), index("exam_prep_import_jobs_status_idx").on(t.status, t.updatedAt), index("exam_prep_import_jobs_uploader_idx").on(t.uploadedBy, t.createdAt)],
);

export const examPrepImportPages = pgTable(
  "exam_prep_import_pages",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => examPrepImportJobs.id, { onDelete: "cascade" }),
    pageNumber: integer("page_number").notNull(),
    pageEnd: integer("page_end").notNull().default(0),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    extractedText: text("extracted_text").notNull().default(""),
    ocrBlocks: jsonb("ocr_blocks").$type<Array<Record<string, unknown>>>().notNull().default([]),
    width: integer("width"),
    height: integer("height"),
    status: text("status").notNull().default("ready"), // ready | needs_ocr | failed
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
  },
  (t) => [uniqueIndex("exam_prep_import_pages_job_page_uq").on(t.jobId, t.pageNumber), index("exam_prep_import_pages_job_idx").on(t.jobId, t.pageNumber)],
);

export const examPrepImportAssets = pgTable(
  "exam_prep_import_assets",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => examPrepImportJobs.id, { onDelete: "cascade" }),
    pageId: uuid("page_id").references(() => examPrepImportPages.id, { onDelete: "set null" }),
    assetType: text("asset_type").notNull().default("image"), // image | figure | table | diagram
    objectId: uuid("object_id").notNull().references(() => storageObjects.id, { onDelete: "cascade" }),
    pageNumber: integer("page_number"),
    bbox: jsonb("bbox").$type<{ x: number; y: number; width: number; height: number } | null>(),
    label: text("label").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [index("exam_prep_import_assets_job_idx").on(t.jobId, t.pageNumber), index("exam_prep_import_assets_page_idx").on(t.pageId)],
);

export const examPrepQuestionDrafts = pgTable(
  "exam_prep_question_drafts",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => examPrepImportJobs.id, { onDelete: "cascade" }),
    activityId: uuid("activity_id").notNull().references(() => examPrepActivities.id, { onDelete: "cascade" }),
    questionNumber: integer("question_number"),
    pageStart: integer("page_start"),
    pageEnd: integer("page_end"),
    type: text("type").notNull().default("single"),
    subject: text("subject").notNull().default("其他"),
    stem: text("stem").notNull(),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: jsonb("answer").$type<string[]>().notNull().default([]),
    explanation: text("explanation").notNull().default(""),
    confidence: real("confidence").notNull().default(0),
    sourceMetadata: jsonb("source_metadata").$type<Record<string, unknown>>().notNull().default({}),
    analysis: jsonb("analysis").$type<Record<string, unknown>>().notNull().default({}),
    quality: jsonb("quality").$type<Record<string, unknown>>().notNull().default({}),
    analysisStatus: text("analysis_status").notNull().default("queued"), // queued | analyzing | completed | quality_failed | failed
    analysisAttempts: integer("analysis_attempts").notNull().default(0),
    analysisError: text("analysis_error").notNull().default(""),
    analyzedAt: timestamp("analyzed_at", { withTimezone: true }),
    status: text("status").notNull().default("needs_review"), // needs_review | approved | rejected
    questionId: uuid("question_id").references(() => questions.id, { onDelete: "set null" }),
    adminNote: text("admin_note").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_prep_question_drafts_job_idx").on(t.jobId, t.questionNumber), index("exam_prep_question_drafts_activity_idx").on(t.activityId, t.status), index("exam_prep_question_drafts_page_idx").on(t.jobId, t.pageStart)],
);

export const examHubWords = pgTable(
  "exam_hub_words",
  {
    id: id(),
    hubId: uuid("hub_id").notNull().references(() => examHubs.id, { onDelete: "cascade" }),
    word: text("word").notNull(),
    normalizedWord: text("normalized_word").notNull(),
    meaning: text("meaning").notNull().default(""),
    partOfSpeech: text("part_of_speech").notNull().default(""),
    synonyms: jsonb("synonyms").$type<string[]>().notNull().default([]),
    antonyms: jsonb("antonyms").$type<string[]>().notNull().default([]),
    collocations: jsonb("collocations").$type<string[]>().notNull().default([]),
    phrases: jsonb("phrases").$type<string[]>().notNull().default([]),
    example: text("example").notNull().default(""),
    exampleZh: text("example_zh").notNull().default(""),
    phonetic: text("phonetic").notNull().default(""),
    audioUrl: text("audio_url").notNull().default(""),
    published: boolean("published").notNull().default(true),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_hub_words_uq").on(t.hubId, t.normalizedWord), index("exam_hub_words_hub_idx").on(t.hubId, t.published)],
);

export const examHubWordProgress = pgTable(
  "exam_hub_word_progress",
  {
    id: id(),
    hubWordId: uuid("hub_word_id").notNull().references(() => examHubWords.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    familiarity: integer("familiarity").notNull().default(0),
    wrongCount: integer("wrong_count").notNull().default(0),
    reviewCount: integer("review_count").notNull().default(0),
    lastReviewedAt: timestamp("last_reviewed_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_hub_word_progress_uq").on(t.hubWordId, t.userId), index("exam_hub_word_progress_user_idx").on(t.userId, t.updatedAt)],
);

export const examHubAttempts = pgTable(
  "exam_hub_attempts",
  {
    id: id(),
    hubId: uuid("hub_id").notNull().references(() => examHubs.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    mode: text("mode").notNull(),
    direction: text("direction").notNull().default("en2zh"),
    score: integer("score").notNull().default(0),
    total: integer("total").notNull().default(0),
    responses: jsonb("responses").$type<Record<string, string>>().notNull().default({}),
    wrongWordIds: jsonb("wrong_word_ids").$type<string[]>().notNull().default([]),
    createdAt: created(),
  },
  (t) => [index("exam_hub_attempts_user_idx").on(t.userId, t.createdAt), index("exam_hub_attempts_hub_idx").on(t.hubId, t.createdAt)],
);

export const examHubUsageLogs = pgTable(
  "exam_hub_usage_logs",
  {
    id: id(),
    hubId: uuid("hub_id").notNull().references(() => examHubs.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    action: text("action").notNull().default("started"),
    sessionId: text("session_id").notNull().default(""),
    startedAt: timestamp("started_at", { withTimezone: true }).notNull().defaultNow(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
    durationSeconds: integer("duration_seconds").notNull().default(0),
    score: integer("score"),
    total: integer("total"),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [index("exam_hub_usage_hub_time_idx").on(t.hubId, t.createdAt), index("exam_hub_usage_user_time_idx").on(t.userId, t.createdAt)],
);

export const examQuestionGenerationJobs = pgTable(
  "exam_question_generation_jobs",
  {
    id: id(),
    examHubId: uuid("exam_hub_id").notNull().references(() => examHubs.id, { onDelete: "cascade" }),
    requestedBy: uuid("requested_by").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("draft"), // draft | generating | ready | partially_failed | confirmed | cancelled
    requirements: jsonb("requirements").$type<Record<string, unknown>>().notNull().default({}),
    sourcePolicy: jsonb("source_policy").$type<{ useGlobalBank: boolean; useMaterials: boolean; useExisting: boolean; generateNew: boolean; materialIds: string[]; questionIds: string[] }>().notNull().default({ useGlobalBank: true, useMaterials: false, useExisting: true, generateNew: true, materialIds: [], questionIds: [] }),
    qualitySummary: jsonb("quality_summary").$type<Record<string, unknown>>().notNull().default({}),
    backgroundJobId: uuid("background_job_id").references(() => aiBackgroundJobs.id, { onDelete: "set null" }),
    confirmedAt: timestamp("confirmed_at", { withTimezone: true }),
    confirmedBy: uuid("confirmed_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_question_generation_hub_idx").on(t.examHubId, t.createdAt), index("exam_question_generation_status_idx").on(t.status, t.createdAt)],
);

export const examQuestionGenerationItems = pgTable(
  "exam_question_generation_items",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => examQuestionGenerationJobs.id, { onDelete: "cascade" }),
    itemIndex: integer("item_index").notNull(),
    status: text("status").notNull().default("queued"), // queued | generated | quality_failed | answer_conflict | approved | rejected
    draft: jsonb("draft").$type<Record<string, unknown>>().notNull().default({}),
    quality: jsonb("quality").$type<Record<string, unknown>>().notNull().default({}),
    analysis: jsonb("analysis").$type<Record<string, unknown>>().notNull().default({}),
    sourceMetadata: jsonb("source_metadata").$type<Record<string, unknown>>().notNull().default({}),
    questionId: uuid("question_id").references(() => questions.id, { onDelete: "set null" }),
    adminNote: text("admin_note").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_question_generation_item_uq").on(t.jobId, t.itemIndex), index("exam_question_generation_item_status_idx").on(t.jobId, t.status)],
);
