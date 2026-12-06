/* ---------------------------------------------------- PREVIOUS EXAMS */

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
import { users } from "./auth";
import { ocrDocuments, studyMaterials } from "./materials";
import { questionBanks, questions } from "./quiz";
import { storageObjects } from "./storage";

export const previousExamCollections = pgTable(
  "previous_exam_collections",
  {
    id: id(), slug: text("slug").notNull(), title: text("title").notNull(), examType: text("exam_type").notNull().default("學測"), year: integer("year").notNull(),
    description: text("description").notNull().default(""), sourceFilename: text("source_filename").notNull().default(""), sourceObjectId: uuid("source_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    status: text("status").notNull().default("draft"), isOpen: boolean("is_open").notNull().default(false), settings: jsonb("settings").$type<Record<string, unknown>>().notNull().default({}),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }), publishedAt: timestamp("published_at", { withTimezone: true }), createdAt: created(), updatedAt: updated(),
  },
  (t) => [uniqueIndex("previous_exam_collections_slug_uq").on(t.slug), index("previous_exam_collections_year_idx").on(t.examType, t.year, t.isOpen)],
);

export const previousExamSubjects = pgTable(
  "previous_exam_subjects",
  {
    id: id(), collectionId: uuid("collection_id").notNull().references(() => previousExamCollections.id, { onDelete: "cascade" }), subjectKey: text("subject_key").notNull(), subjectName: text("subject_name").notNull(), category: text("category").notNull().default("學測科目"),
    sortOrder: integer("sort_order").notNull().default(0), isOpen: boolean("is_open").notNull().default(true), questionCount: integer("question_count").notNull().default(0), metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}), createdAt: created(), updatedAt: updated(),
  },
  (t) => [uniqueIndex("previous_exam_subjects_collection_key_uq").on(t.collectionId, t.subjectKey), index("previous_exam_subjects_collection_sort_idx").on(t.collectionId, t.isOpen, t.sortOrder)],
);

export const previousExamQuestions = pgTable(
  "previous_exam_questions",
  {
    id: id(), collectionId: uuid("collection_id").notNull().references(() => previousExamCollections.id, { onDelete: "cascade" }), subjectId: uuid("subject_id").notNull().references(() => previousExamSubjects.id, { onDelete: "cascade" }), questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "cascade" }), questionNumber: integer("question_number").notNull(), questionKind: text("question_kind").notNull().default("選擇題"),
    sourcePageStart: integer("source_page_start"), sourcePageEnd: integer("source_page_end"), explanationPageStart: integer("explanation_page_start"), explanationPageEnd: integer("explanation_page_end"), sourceText: text("source_text").notNull().default(""), explanationText: text("explanation_text").notNull().default(""), assetIds: jsonb("asset_ids").$type<string[]>().notNull().default([]), metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}), createdAt: created(), updatedAt: updated(),
  },
  (t) => [uniqueIndex("previous_exam_questions_subject_number_uq").on(t.subjectId, t.questionNumber), index("previous_exam_questions_collection_subject_idx").on(t.collectionId, t.subjectId, t.questionNumber), index("previous_exam_questions_question_idx").on(t.questionId)],
);

export const previousExamAttempts = pgTable(
  "previous_exam_attempts",
  {
    id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), collectionId: uuid("collection_id").notNull().references(() => previousExamCollections.id, { onDelete: "cascade" }), subjectId: uuid("subject_id").notNull().references(() => previousExamSubjects.id, { onDelete: "cascade" }), previousQuestionId: uuid("previous_question_id").notNull().references(() => previousExamQuestions.id, { onDelete: "cascade" }), response: jsonb("response").$type<string[]>().notNull().default([]), isCorrect: boolean("is_correct").notNull().default(false), durationSec: integer("duration_sec").notNull().default(0), createdAt: created(),
  },
  (t) => [index("previous_exam_attempts_user_idx").on(t.userId, t.collectionId, t.subjectId, t.createdAt), uniqueIndex("previous_exam_attempts_user_question_uq").on(t.userId, t.previousQuestionId)],
);

export const questionSources = pgTable(
  "question_sources",
  {
    id: id(),
    questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "cascade" }),
    sourceType: text("source_type").notNull(),
    sourceId: uuid("source_id"),
    sourceLabel: text("source_label").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [index("question_sources_question_idx").on(t.questionId, t.createdAt), index("question_sources_type_idx").on(t.sourceType, t.sourceId)],
);

export const questionImportJobs = pgTable(
  "question_import_jobs",
  {
    id: id(),
    adminId: uuid("admin_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("created"),
    totalFiles: integer("total_files").notNull().default(0),
    processedFiles: integer("processed_files").notNull().default(0),
    analysisTotalChunks: integer("analysis_total_chunks").notNull().default(0),
    analysisProcessedChunks: integer("analysis_processed_chunks").notNull().default(0),
    analysisStartedAt: timestamp("analysis_started_at", { withTimezone: true }),
    analysisLastChunkAt: timestamp("analysis_last_chunk_at", { withTimezone: true }),
    totalQuestions: integer("total_questions").notNull().default(0),
    acceptedQuestions: integer("accepted_questions").notNull().default(0),
    duplicateQuestions: integer("duplicate_questions").notNull().default(0),
    bankCategory: text("bank_category").notNull().default("匯入題庫"),
    sourceLabel: text("source_label").notNull().default("線上上傳檔案"),
    targetBank: text("target_bank").notNull().default("general"),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "set null" }),
    preview: jsonb("preview").$type<Array<Record<string, unknown>>>().notNull().default([]),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
    (t) => [index("question_import_jobs_admin_idx").on(t.adminId, t.createdAt)],
);

export const questionAnalysisJobs = pgTable(
  "question_analysis_jobs",
  {
    id: id(),
    questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "cascade" }),
    requestedBy: uuid("requested_by").references(() => users.userId, { onDelete: "set null" }),
    status: text("status").notNull().default("queued"), // queued | analyzing | completed | quality_failed | failed
    result: jsonb("result").$type<Record<string, unknown> | null>(),
    quality: jsonb("quality").$type<Record<string, unknown>>().notNull().default({}),
    attempts: integer("attempts").notNull().default(0),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("question_analysis_question_idx").on(t.questionId, t.createdAt), index("question_analysis_status_idx").on(t.status, t.createdAt)],
);

export const questionAnalysisBatches = pgTable(
  "question_analysis_batches",
  {
    id: id(),
    requestedBy: uuid("requested_by").references(() => users.userId, { onDelete: "set null" }),
    status: text("status").notNull().default("queued"), // queued | running | completed | partial | failed | cancelled
    total: integer("total").notNull().default(0),
    processed: integer("processed").notNull().default(0),
    succeeded: integer("succeeded").notNull().default(0),
    failed: integer("failed").notNull().default(0),
    qualityFailed: integer("quality_failed").notNull().default(0),
    questionIds: jsonb("question_ids").$type<string[]>().notNull().default([]),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [index("question_analysis_batch_status_idx").on(t.status, t.createdAt), index("question_analysis_batch_user_idx").on(t.requestedBy, t.createdAt)],
);

export const essayGradingJobs = pgTable(
  "essay_grading_jobs",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    idempotencyKey: text("idempotency_key").notNull(),
    status: text("status").notNull().default("created"), // created | processing | completed | failed | deleted
    originalText: text("original_text").notNull().default(""),
    ocrText: text("ocr_text").notNull().default(""),
    result: jsonb("result").$type<Record<string, unknown> | null>(),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("essay_grading_idem_uq").on(t.idempotencyKey), index("essay_grading_user_idx").on(t.userId, t.createdAt)],
);

export const quizzes = pgTable(
  "quizzes",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    subject: text("subject").notNull().default("其他"),
    difficulty: text("difficulty").notNull().default("normal"),
    source: text("source").notNull().default("ai"),
    materialId: uuid("material_id").references(() => studyMaterials.id, { onDelete: "set null" }),
    weekId: uuid("week_id"),
    timeLimitSec: integer("time_limit_sec").notNull().default(600),
    questionIds: jsonb("question_ids").$type<string[]>().notNull().default([]),
    expiresAt: timestamp("expires_at", { withTimezone: true }),
    visibility: text("visibility").notNull().default("private"),
    shareSlug: text("share_slug"),
    createdAt: created(),
  },
  (t) => [index("quizzes_user_idx").on(t.userId), uniqueIndex("quizzes_slug_uq").on(t.shareSlug)],
);

export const aiQuestionConverterJobs = pgTable(
  "ai_question_converter_jobs",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    // The SQL migration owns this FK because fileContexts is declared later in this schema module.
    sourceContextId: uuid("source_context_id").notNull(),
    sourceFileName: text("source_file_name").notNull().default(""),
    title: text("title").notNull().default("AI 題目互動化題組"),
    status: text("status").notNull().default("queued"),
    stage: text("stage").notNull().default("queued"),
    pageCount: integer("page_count").notNull().default(0),
    totalCount: integer("total_count").notNull().default(0),
    interactiveCount: integer("interactive_count").notNull().default(0),
    skippedCount: integer("skipped_count").notNull().default(0),
    summary: jsonb("summary").$type<Record<string, number>>().notNull().default({}),
    isPro: boolean("is_pro").notNull().default(false),
    aiUsage: integer("ai_usage").notNull().default(0),
    novaCost: integer("nova_cost").notNull().default(0),
    processingMs: integer("processing_ms").notNull().default(0),
    quizId: uuid("quiz_id").references(() => quizzes.id, { onDelete: "set null" }),
    expiresAt: timestamp("expires_at", { withTimezone: true }),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [index("ai_question_converter_user_idx").on(t.userId, t.createdAt), index("ai_question_converter_status_idx").on(t.status, t.createdAt)],
);

export const aiQuestionConverterItems = pgTable(
  "ai_question_converter_items",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => aiQuestionConverterJobs.id, { onDelete: "cascade" }),
    ordinal: integer("ordinal").notNull(),
    pageNumber: integer("page_number").notNull().default(0),
    type: text("type").notNull().default("single"),
    status: text("status").notNull().default("interactive"),
    stem: text("stem").notNull().default(""),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: jsonb("answer").$type<string[]>().notNull().default([]),
    originalExplanation: text("original_explanation").notNull().default(""),
    aiExplanation: text("ai_explanation").notNull().default(""),
    skipReason: text("skip_reason").notNull().default(""),
    sourceText: text("source_text").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [index("ai_question_converter_item_job_idx").on(t.jobId, t.ordinal)],
);

export const quizQuestionHistory = pgTable(
  "quiz_question_history",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    quizId: uuid("quiz_id").notNull().references(() => quizzes.id, { onDelete: "cascade" }),
    questionFingerprint: text("question_fingerprint").notNull(),
    appearedDate: text("appeared_date").notNull(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("quiz_question_history_daily_uq").on(t.userId, t.appearedDate, t.questionFingerprint), index("quiz_question_history_user_date_idx").on(t.userId, t.appearedDate)],
);

export const quizAttempts = pgTable(
  "quiz_attempts",
  {
    id: id(),
    quizId: uuid("quiz_id").notNull().references(() => quizzes.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("in_progress"), // in_progress | paused | submitted | abandoned
    score: real("score").notNull().default(0),
    total: integer("total").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    durationSec: integer("duration_sec").notNull().default(0),
    startedAt: created(),
    submittedAt: timestamp("submitted_at", { withTimezone: true }),
    rewardGranted: boolean("reward_granted").notNull().default(false),
  },
  (t) => [index("attempts_user_idx").on(t.userId), index("attempts_quiz_idx").on(t.quizId)],
);

export const answers = pgTable(
  "answers",
  {
    id: id(),
    attemptId: uuid("attempt_id").notNull().references(() => quizAttempts.id, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "cascade" }),
    response: jsonb("response").$type<string[]>().notNull().default([]),
    isCorrect: boolean("is_correct").notNull().default(false),
    checkedAt: timestamp("checked_at", { withTimezone: true }),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("answers_attempt_question_uq").on(t.attemptId, t.questionId)],
);

export const wrongQuestions = pgTable(
  "wrong_questions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "cascade" }),
    subject: text("subject").notNull().default("其他"),
    wrongCount: integer("wrong_count").notNull().default(1),
    reviewCount: integer("review_count").notNull().default(0),
    mastery: integer("mastery").notNull().default(0),
    reason: text("reason").notNull().default(""),
    aiTip: text("ai_tip").notNull().default(""),
    lastWrongAt: created(),
    nextReviewAt: timestamp("next_review_at", { withTimezone: true }).notNull().defaultNow(),
    resolvedAt: timestamp("resolved_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("wq_user_question_uq").on(t.userId, t.questionId), index("wq_user_next_idx").on(t.userId, t.nextReviewAt)],
);

export const userVocabularies = pgTable(
  "user_vocabularies",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    word: text("word").notNull(),
    normalizedWord: text("normalized_word").notNull(),
    partOfSpeech: text("part_of_speech").notNull().default(""),
    meaning: text("meaning").notNull().default(""),
    phonetic: text("phonetic").notNull().default(""),
    example: text("example").notNull().default(""),
    exampleZh: text("example_zh").notNull().default(""),
    analysis: jsonb("analysis").$type<Record<string, unknown>>().notNull().default({}),
    sourceDocumentId: uuid("source_document_id").references(() => ocrDocuments.id, { onDelete: "set null" }),
    sourceObjectId: uuid("source_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    familiarity: integer("familiarity").notNull().default(0),
    reviewCount: integer("review_count").notNull().default(0),
    lastReviewedAt: timestamp("last_reviewed_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("user_vocabularies_word_uq").on(t.userId, t.normalizedWord), index("user_vocabularies_user_idx").on(t.userId, t.updatedAt)],
);

export const vocabularyFolders = pgTable(
  "vocabulary_folders",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    name: text("name").notNull(),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("vocabulary_folders_user_name_uq").on(t.userId, t.name), index("vocabulary_folders_user_idx").on(t.userId, t.updatedAt)],
);

export const vocabularyFolderItems = pgTable(
  "vocabulary_folder_items",
  {
    id: id(),
    folderId: uuid("folder_id").notNull().references(() => vocabularyFolders.id, { onDelete: "cascade" }),
    vocabularyId: uuid("vocabulary_id").notNull().references(() => userVocabularies.id, { onDelete: "cascade" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("vocabulary_folder_items_uq").on(t.folderId, t.vocabularyId), index("vocabulary_folder_items_folder_idx").on(t.folderId), index("vocabulary_folder_items_vocab_idx").on(t.vocabularyId)],
);
