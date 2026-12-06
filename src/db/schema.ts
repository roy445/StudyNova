import { sql } from "drizzle-orm";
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
  customType,
  primaryKey,
  foreignKey,
} from "drizzle-orm/pg-core";

export const bytea = customType<{ data: Buffer; driverData: Buffer }>({
  dataType() {
    return "bytea";
  },
});

const id = () => uuid("id").primaryKey().defaultRandom();
const created = () => timestamp("created_at", { withTimezone: true }).notNull().defaultNow();
const updated = () => timestamp("updated_at", { withTimezone: true }).notNull().defaultNow();

/* ------------------------------------------------------------------ AUTH */

export const users = pgTable(
  "users",
  {
    userId: id(),
    novaId: text("nova_id").notNull(),
    email: text("email").notNull(),
    passwordHash: text("password_hash").notNull(),
    displayName: text("display_name").notNull(),
    nameModerationStatus: text("name_moderation_status").notNull().default("clear"), // clear | warned | blocked
    nameModerationReason: text("name_moderation_reason").notNull().default(""),
    nameLastCheckedAt: timestamp("name_last_checked_at", { withTimezone: true }),
    nameWarningCount: integer("name_warning_count").notNull().default(0),
    role: text("role").notNull().default("student"), // student | tester | admin | owner
    status: text("status").notNull().default("active"), // active | blocked
    isSystem: boolean("is_system").notNull().default(false),
    blockedReason: text("blocked_reason").notNull().default(""),
    contentWarningCount: integer("content_warning_count").notNull().default(0),
    contentLastWarningAt: timestamp("content_last_warning_at", { withTimezone: true }),
    deletedReason: text("deleted_reason").notNull().default(""),
    deletedAt: timestamp("deleted_at", { withTimezone: true }),
    blockedAt: timestamp("blocked_at", { withTimezone: true }),
    blockedUntil: timestamp("blocked_until", { withTimezone: true }),
    avatarSeed: text("avatar_seed").notNull().default("nova"),
    bio: text("bio").notNull().default(""),
    onboarded: boolean("onboarded").notNull().default(false),
    lastLoginAt: timestamp("last_login_at", { withTimezone: true }),
    lastSeenAt: timestamp("last_seen_at", { withTimezone: true }),
    inactiveReminderCount: integer("inactive_reminder_count").notNull().default(0),
    inactiveFirstNotifiedAt: timestamp("inactive_first_notified_at", { withTimezone: true }),
    inactiveSecondNotifiedAt: timestamp("inactive_second_notified_at", { withTimezone: true }),
    deletionScheduledAt: timestamp("deletion_scheduled_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("users_nova_id_uq").on(t.novaId),
    uniqueIndex("users_email_uq").on(t.email),
    index("users_role_idx").on(t.role),
  ],
);

export const deletedAccounts = pgTable(
  "deleted_accounts",
  {
    id: id(),
    identifierType: text("identifier_type").notNull(),
    identifier: text("identifier").notNull(),
    reason: text("reason").notNull(),
    deletedAt: timestamp("deleted_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("deleted_accounts_identifier_uq").on(t.identifierType, t.identifier), index("deleted_accounts_deleted_idx").on(t.deletedAt)],
);

export const sessions = pgTable(
  "sessions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    tokenHash: text("token_hash").notNull(),
    userAgent: text("user_agent").notNull().default(""),
    ip: text("ip").notNull().default(""),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    rotatedAt: timestamp("rotated_at", { withTimezone: true }).notNull().defaultNow(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("sessions_token_uq").on(t.tokenHash), index("sessions_user_idx").on(t.userId)],
);

export const analyticsEvents = pgTable(
  "analytics_events",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    sessionKey: text("session_key").notNull().default(""),
    eventName: text("event_name").notNull(),
    route: text("route").notNull().default(""),
    durationMs: integer("duration_ms"),
    metadata: jsonb("metadata").$type<Record<string, string | number | boolean | null>>().notNull().default({}),
    occurredAt: timestamp("occurred_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [index("analytics_event_time_idx").on(t.occurredAt), index("analytics_event_name_idx").on(t.eventName, t.occurredAt), index("analytics_event_user_idx").on(t.userId, t.occurredAt), index("analytics_event_session_idx").on(t.sessionKey, t.occurredAt)],
);

export const passwordResetTokens = pgTable(
  "password_reset_tokens",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    tokenHash: text("token_hash").notNull(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    usedAt: timestamp("used_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("prt_token_uq").on(t.tokenHash), index("prt_user_idx").on(t.userId)],
);

export const userSettings = pgTable("user_settings", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  schoolLevel: text("school_level").notNull().default("junior"), // junior | senior
  schoolName: text("school_name").notNull().default(""),
  grade: integer("grade").notNull().default(1),
  preferredName: text("preferred_name").notNull().default(""),
  learningStyle: text("learning_style").notNull().default(""),
  explanationPreference: text("explanation_preference").notNull().default("simple_then_deep"),
  proactiveAiReminders: boolean("proactive_ai_reminders").notNull().default(true),
  dailyGoalMinutes: integer("daily_goal_minutes").notNull().default(45),
  favoriteSubjects: jsonb("favorite_subjects").$type<string[]>().notNull().default([]),
  englishLevel: text("english_level").notNull().default("A2"),
  dailyWordCount: integer("daily_word_count").notNull().default(10),
  reminderTime: text("reminder_time").notNull().default("20:00"),
  aiReminderFrequency: text("ai_reminder_frequency").notNull().default("normal"),
  theme: text("theme").notNull().default("dark"),
  reducedMotion: boolean("reduced_motion").notNull().default(false),
  updatedAt: updated(),
});

/* --------------------------------------------------------------- GRADES */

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

/* -------------------------------------------------------------- STORAGE */

export const storageObjects = pgTable(
  "storage_objects",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "cascade" }),
    driver: text("driver").notNull().default("db"), // db | s3 | blob
    storageKey: text("storage_key").notNull(),
    bucket: text("bucket").notNull().default(""),
    mimeType: text("mime_type").notNull(),
    sizeBytes: integer("size_bytes").notNull(),
    filename: text("filename").notNull(),
    visibility: text("visibility").notNull().default("private"),
    data: bytea("data"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("storage_key_uq").on(t.storageKey), index("storage_user_idx").on(t.userId)],
);

export const compressionJobs = pgTable(
  "compression_jobs",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    sourceObjectId: uuid("source_object_id").notNull().references(() => storageObjects.id, { onDelete: "cascade" }),
    resultObjectId: uuid("result_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    batchId: uuid("batch_id"),
    zipObjectId: uuid("zip_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    batchName: text("batch_name").notNull().default(""),
    originalFilename: text("original_filename").notNull(),
    mimeType: text("mime_type").notNull(),
    originalSize: integer("original_size").notNull(),
    targetSize: integer("target_size").notNull(),
    mode: text("mode").notNull().default("precise"),
    outputFormat: text("output_format").notNull().default("original"),
    status: text("status").notNull().default("queued"),
    stage: text("stage").notNull().default("QUEUED"),
    compressedSize: integer("compressed_size"),
    compressionRatio: real("compression_ratio"),
    qualityScore: text("quality_score"),
    iterations: integer("iterations").notNull().default(0),
    preview: jsonb("preview").$type<Record<string, unknown>>().notNull().default({}),
    errorCode: text("error_code").notNull().default(""),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [index("compression_user_idx").on(t.userId, t.createdAt), index("compression_status_idx").on(t.status, t.createdAt), index("compression_batch_idx").on(t.batchId)],
);

/* ------------------------------------------------------------ MATERIALS */

export const studyMaterials = pgTable(
  "study_materials",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    subject: text("subject").notNull().default("其他"),
    kind: text("kind").notNull().default("text"), // pdf | txt | image | text
    status: text("status").notNull().default("ready"), // uploading | processing | analyzing | ready | failed
    visibility: text("visibility").notNull().default("private"), // private | friends | group | link | public
    shareSlug: text("share_slug"),
    content: text("content").notNull().default(""),
    summary: text("summary").notNull().default(""),
    tags: jsonb("tags").$type<string[]>().notNull().default([]),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("materials_user_idx").on(t.userId), uniqueIndex("materials_slug_uq").on(t.shareSlug)],
);

export const studyMaterialPages = pgTable(
  "study_material_pages",
  {
    id: id(),
    materialId: uuid("material_id").notNull().references(() => studyMaterials.id, { onDelete: "cascade" }),
    pageNumber: integer("page_number").notNull(),
    text: text("text").notNull().default(""),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
  },
  (t) => [index("mat_pages_idx").on(t.materialId, t.pageNumber)],
);

export const studyMaterialReadingProgress = pgTable(
  "study_material_reading_progress",
  {
    id: id(),
    materialId: uuid("material_id").notNull().references(() => studyMaterials.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    currentPage: integer("current_page").notNull().default(1),
    currentBlockId: uuid("current_block_id"),
    percent: real("percent").notNull().default(0),
    lastReadAt: timestamp("last_read_at", { withTimezone: true }).notNull().defaultNow(),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("material_reading_progress_uq").on(t.materialId, t.userId), index("material_reading_progress_user_idx").on(t.userId, t.lastReadAt)],
);

export const studyMaterialHighlights = pgTable(
  "study_material_highlights",
  {
    id: id(),
    materialId: uuid("material_id").notNull().references(() => studyMaterials.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    pageNumber: integer("page_number").notNull().default(1),
    blockId: uuid("block_id"),
    selectedText: text("selected_text").notNull(),
    color: text("color").notNull().default("yellow"),
    note: text("note").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("material_highlights_user_idx").on(t.userId, t.createdAt), index("material_highlights_material_idx").on(t.materialId, t.pageNumber)],
);

export const englishReadingDocuments = pgTable(
  "english_reading_documents",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    sourceKind: text("source_kind").notNull().default("text"), // text | pdf | image
    sourceObjectId: uuid("source_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    originalText: text("original_text").notNull().default(""),
    summary: text("summary").notNull().default(""),
    status: text("status").notNull().default("ready"), // queued | extracting | analyzing | saving | ready | failed
    progress: integer("progress").notNull().default(0),
    progressStage: text("progress_stage").notNull().default("等待處理"),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("english_reader_documents_user_idx").on(t.userId, t.updatedAt)],
);
export const englishReadingItems = pgTable(
  "english_reading_items",
  {
    id: id(),
    documentId: uuid("document_id").notNull().references(() => englishReadingDocuments.id, { onDelete: "cascade" }),
    itemType: text("item_type").notNull().default("vocabulary"), // vocabulary | sentence
    orderIndex: integer("order_index").notNull().default(0),
    word: text("word").notNull().default(""),
    meaning: text("meaning").notNull().default(""),
    partOfSpeech: text("part_of_speech").notNull().default(""),
    phonetic: text("phonetic").notNull().default(""),
    sentence: text("sentence").notNull().default(""),
    sentenceZh: text("sentence_zh").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("english_reader_items_document_idx").on(t.documentId, t.itemType, t.orderIndex)],
);
export const contentUnderstandingDocuments = pgTable(
  "content_understanding_documents",
  {
    id: id(),
    materialId: uuid("material_id").notNull().references(() => studyMaterials.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    version: integer("version").notNull().default(1),
    status: text("status").notNull().default("queued"), // queued | processing | ready | failed
    language: text("language").notNull().default("zh-TW"),
    summary: text("summary").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("content_understanding_material_version_uq").on(t.materialId, t.version), index("content_understanding_user_idx").on(t.userId, t.createdAt)],
);

export const contentUnderstandingBlocks = pgTable(
  "content_understanding_blocks",
  {
    id: id(),
    documentId: uuid("document_id").notNull().references(() => contentUnderstandingDocuments.id, { onDelete: "cascade" }),
    pageNumber: integer("page_number").notNull().default(1),
    orderIndex: integer("order_index").notNull().default(0),
    blockType: text("block_type").notNull().default("paragraph"), // title | paragraph | list | table | formula | code | quote
    headingPath: jsonb("heading_path").$type<string[]>().notNull().default([]),
    content: text("content").notNull(),
    plainText: text("plain_text").notNull(),
    semanticTags: jsonb("semantic_tags").$type<string[]>().notNull().default([]),
    confidence: real("confidence").notNull().default(0),
    sourceRef: jsonb("source_ref").$type<Record<string, number | string>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [uniqueIndex("content_understanding_block_order_uq").on(t.documentId, t.pageNumber, t.orderIndex), index("content_understanding_block_doc_idx").on(t.documentId, t.pageNumber)],
);

export const contentReadingSegments = pgTable(
  "content_reading_segments",
  {
    id: id(),
    documentId: uuid("document_id").notNull().references(() => contentUnderstandingDocuments.id, { onDelete: "cascade" }),
    blockId: uuid("block_id").references(() => contentUnderstandingBlocks.id, { onDelete: "set null" }),
    orderIndex: integer("order_index").notNull().default(0),
    text: text("text").notNull(),
    language: text("language").notNull().default("zh-TW"),
    pronunciationHints: jsonb("pronunciation_hints").$type<string[]>().notNull().default([]),
    estimatedSeconds: integer("estimated_seconds").notNull().default(0),
    createdAt: created(),
  },
  (t) => [uniqueIndex("content_reading_segment_order_uq").on(t.documentId, t.orderIndex), index("content_reading_segment_doc_idx").on(t.documentId, t.orderIndex)],
);

/** Legacy server-generated audio rows; browser speech no longer creates or processes these jobs. */
export const ttsJobs = pgTable(
  "tts_jobs",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    materialId: uuid("material_id").references(() => studyMaterials.id, { onDelete: "cascade" }),
    documentId: uuid("document_id").references(() => contentUnderstandingDocuments.id, { onDelete: "cascade" }),
    provider: text("provider").notNull().default("cosyvoice"),
    voice: text("voice").notNull().default("default"),
    language: text("language").notNull().default("zh-TW"),
    speed: real("speed").notNull().default(1),
    status: text("status").notNull().default("queued"), // queued | processing | completed | failed | cancelled
    progress: real("progress").notNull().default(0),
    idempotencyKey: text("idempotency_key").notNull(),
    errorCode: text("error_code").notNull().default(""),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("tts_job_idem_uq").on(t.userId, t.idempotencyKey), index("tts_job_user_idx").on(t.userId, t.createdAt), index("tts_job_status_idx").on(t.status, t.updatedAt)],
);

export const ttsSegments = pgTable(
  "tts_segments",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => ttsJobs.id, { onDelete: "cascade" }),
    segmentIndex: integer("segment_index").notNull(),
    text: text("text").notNull(),
    status: text("status").notNull().default("queued"),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    durationMs: integer("duration_ms").notNull().default(0),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("tts_segment_order_uq").on(t.jobId, t.segmentIndex), index("tts_segment_job_idx").on(t.jobId, t.status)],
);

export const ocrDocuments = pgTable(
  "ocr_documents",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull().default("未命名辨識"),
    subject: text("subject").notNull().default("其他"),
    status: text("status").notNull().default("pending"), // pending | processing | completed | failed
    combinedText: text("combined_text").notNull().default(""),
    aiResult: jsonb("ai_result").$type<Record<string, unknown> | null>(),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("ocr_docs_user_idx").on(t.userId)],
);

export const ocrPages = pgTable(
  "ocr_pages",
  {
    id: id(),
    documentId: uuid("document_id").notNull().references(() => ocrDocuments.id, { onDelete: "cascade" }),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    orderIndex: integer("order_index").notNull().default(0),
    rotation: integer("rotation").notNull().default(0),
    crop: jsonb("crop").$type<{ x: number; y: number; w: number; h: number } | null>(),
    highlights: jsonb("highlights").$type<Array<{ color: string; x: number; y: number; w: number; h: number }>>().notNull().default([]),
    text: text("text").notNull().default(""),
    blocks: jsonb("blocks").$type<Array<{ content: string; x: number; y: number; width: number; height: number; confidence: number; page: number; line: number; block: number }>>().notNull().default([]),
    confidence: real("confidence").notNull().default(0),
    status: text("status").notNull().default("pending"),
  },
  (t) => [index("ocr_pages_doc_idx").on(t.documentId, t.orderIndex)],
);

export const notes = pgTable(
  "notes",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    subject: text("subject").notNull().default("其他"),
    body: text("body").notNull().default(""),
    tags: jsonb("tags").$type<string[]>().notNull().default([]),
    template: text("template").notNull().default("自由筆記"),
    backlinks: jsonb("backlinks").$type<string[]>().notNull().default([]),
    source: text("source").notNull().default("manual"),
    materialId: uuid("material_id").references(() => studyMaterials.id, { onDelete: "set null" }),
    visibility: text("visibility").notNull().default("private"),
    shareSlug: text("share_slug"),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("notes_user_idx").on(t.userId), uniqueIndex("notes_slug_uq").on(t.shareSlug)],
);

/* ------------------------------------------------------ LEARNING GRAPH */

export const knowledgeNodes = pgTable(
  "knowledge_nodes",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    subject: text("subject").notNull().default("其他"),
    title: text("title").notNull(),
    kind: text("kind").notNull().default("concept"), // subject | unit | concept | material | note | vocabulary | wrong_question
    description: text("description").notNull().default(""),
    mastery: integer("mastery").notNull().default(0),
    sourceType: text("source_type").notNull().default("manual"),
    sourceId: uuid("source_id"),
    tags: jsonb("tags").$type<string[]>().notNull().default([]),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("knowledge_nodes_user_subject_idx").on(t.userId, t.subject), index("knowledge_nodes_user_kind_idx").on(t.userId, t.kind)],
);

export const knowledgeEdges = pgTable(
  "knowledge_edges",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    fromNodeId: uuid("from_node_id").notNull().references(() => knowledgeNodes.id, { onDelete: "cascade" }),
    toNodeId: uuid("to_node_id").notNull().references(() => knowledgeNodes.id, { onDelete: "cascade" }),
    relation: text("relation").notNull().default("related"), // contains | prerequisite | reinforces | sourced_from | related
    weight: real("weight").notNull().default(1),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [uniqueIndex("knowledge_edges_uq").on(t.userId, t.fromNodeId, t.toNodeId, t.relation), index("knowledge_edges_from_idx").on(t.userId, t.fromNodeId), index("knowledge_edges_to_idx").on(t.userId, t.toNodeId)],
);

/* --------------------------------------------------------------- QUIZ */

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

/* ---------------------------------------------------- PREVIOUS EXAMS */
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

/* -------------------------------------------- EXAM VOCABULARY / 段考總單字 */
export const examVocabularySets = pgTable(
  "exam_vocabulary_sets",
  {
    id: id(),
    title: text("title").notNull(),
    description: text("description").notNull().default(""),
    examLabel: text("exam_label").notNull().default("英文段考"),
    enabled: boolean("enabled").notNull().default(true),
    published: boolean("published").notNull().default(false),
    sortOrder: integer("sort_order").notNull().default(0),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_vocab_sets_public_idx").on(t.enabled, t.published, t.sortOrder), index("exam_vocab_sets_updated_idx").on(t.updatedAt)],
);

export const examVocabularyUnits = pgTable(
  "exam_vocabulary_units",
  {
    id: id(),
    setId: uuid("set_id").notNull().references(() => examVocabularySets.id, { onDelete: "cascade" }),
    title: text("title").notNull(),
    description: text("description").notNull().default(""),
    sortOrder: integer("sort_order").notNull().default(0),
    enabled: boolean("enabled").notNull().default(true),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_vocab_units_set_idx").on(t.setId, t.sortOrder)],
);

export const examVocabularyItems = pgTable(
  "exam_vocabulary_items",
  {
    id: id(),
    setId: uuid("set_id").notNull().references(() => examVocabularySets.id, { onDelete: "cascade" }),
    unitId: uuid("unit_id").notNull().references(() => examVocabularyUnits.id, { onDelete: "cascade" }),
    word: text("word").notNull(),
    meaning: text("meaning").notNull().default(""),
    partOfSpeech: text("part_of_speech").notNull().default(""),
    phonetic: text("phonetic").notNull().default(""),
    phrase: text("phrase").notNull().default(""),
    phraseMeaning: text("phrase_meaning").notNull().default(""),
    example: text("example").notNull().default(""),
    exampleZh: text("example_zh").notNull().default(""),
    sourceFile: text("source_file").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    sortOrder: integer("sort_order").notNull().default(0),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_vocab_items_set_word_uq").on(t.setId, t.word), index("exam_vocab_items_unit_idx").on(t.unitId, t.sortOrder), index("exam_vocab_items_set_idx").on(t.setId, t.sortOrder)],
);

export const examVocabularyImportJobs = pgTable(
  "exam_vocabulary_import_jobs",
  {
    id: id(),
    setId: uuid("set_id").notNull().references(() => examVocabularySets.id, { onDelete: "cascade" }),
    unitId: uuid("unit_id").notNull().references(() => examVocabularyUnits.id, { onDelete: "cascade" }),
    uploadedBy: uuid("uploaded_by").references(() => users.userId, { onDelete: "set null" }),
    objectId: uuid("object_id").notNull().references(() => storageObjects.id, { onDelete: "cascade" }),
    filename: text("filename").notNull(),
    status: text("status").notNull().default("queued"),
    progress: integer("progress").notNull().default(0),
    accepted: integer("accepted").notNull().default(0),
    skipped: integer("skipped").notNull().default(0),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_vocab_import_jobs_set_idx").on(t.setId, t.createdAt), index("exam_vocab_import_jobs_status_idx").on(t.status, t.updatedAt)],
);

/* -------------------------------------------------------- PLAN / STUDY */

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

/* ---------------------------------------------------------- VOCAB/VOICE */

/* ----------------------------------------------- LEARNING INTELLIGENCE */

/**
 * Append-only evidence ledger. Polymorphic object references are intentional:
 * vocabulary, wrong questions, material highlights and knowledge nodes are
 * introduced at different product phases, while this ledger keeps one event
 * contract for analytics and scheduling.
 */
export const learningEvents = pgTable(
  "learning_events",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    eventType: text("event_type").notNull(), // review | answer | hint | read | highlight | note | focus | voice
    objectType: text("object_type").notNull(), // vocabulary | wrong_question | material | knowledge_point | note | sentence
    objectId: uuid("object_id"),
    conceptId: uuid("concept_id"),
    sessionId: uuid("session_id"),
    occurredAt: timestamp("occurred_at", { withTimezone: true }).notNull().defaultNow(),
    durationSec: integer("duration_sec").notNull().default(0),
    responseTimeMs: integer("response_time_ms").notNull().default(0),
    correct: boolean("correct"),
    hintUsed: boolean("hint_used").notNull().default(false),
    confidence: integer("confidence"),
    source: text("source").notNull().default("app"),
    idempotencyKey: text("idempotency_key").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [
    index("learning_events_user_time_idx").on(t.userId, t.occurredAt),
    index("learning_events_object_idx").on(t.objectType, t.objectId),
    index("learning_events_concept_idx").on(t.conceptId, t.occurredAt),
    uniqueIndex("learning_events_idempotency_uq").on(t.userId, t.idempotencyKey),
  ],
);

/** A unified review queue item whose scheduler state is owned by StudyNova. */
export const reviewItems = pgTable(
  "review_items",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    contentType: text("content_type").notNull(), // vocabulary | wrong_question | material_highlight | knowledge_point | sentence
    contentId: uuid("content_id").notNull(),
    conceptId: uuid("concept_id"),
    state: text("state").notNull().default("new"), // new | learning | review | relearning | suspended
    dueAt: timestamp("due_at", { withTimezone: true }).notNull().defaultNow(),
    lastReviewedAt: timestamp("last_reviewed_at", { withTimezone: true }),
    stability: real("stability").notNull().default(0),
    difficulty: real("difficulty").notNull().default(0),
    retrievability: real("retrievability").notNull().default(0),
    reps: integer("reps").notNull().default(0),
    lapses: integer("lapses").notNull().default(0),
    lastRating: text("last_rating").notNull().default(""), // again | hard | good | easy
    sourceEvidenceId: uuid("source_evidence_id"),
    suspendedReason: text("suspended_reason").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("review_items_user_content_uq").on(t.userId, t.contentType, t.contentId),
    index("review_items_due_idx").on(t.userId, t.dueAt),
    index("review_items_concept_idx").on(t.userId, t.conceptId),
  ],
);

export const dailyWords = pgTable(
  "daily_words",
  {
    id: id(),
    word: text("word").notNull(),
    meaning: text("meaning").notNull(),
    meanings: jsonb("meanings").$type<string[]>().notNull().default([]),
    phrases: jsonb("phrases").$type<Array<{ en: string; zh: string }>>().notNull().default([]),
    partOfSpeech: text("part_of_speech").notNull().default(""),
    example: text("example").notNull().default(""),
    exampleZh: text("example_zh").notNull().default(""),
    englishDefinition: text("english_definition").notNull().default(""),
    usPhonetic: text("us_phonetic").notNull().default(""),
    ukPhonetic: text("uk_phonetic").notNull().default(""),
    usAudioUrl: text("us_audio_url").notNull().default(""),
    ukAudioUrl: text("uk_audio_url").notNull().default(""),
    level: text("level").notNull().default("A2"),
    weekId: uuid("week_id"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("daily_words_uq").on(t.word, t.level), index("daily_words_week_idx").on(t.weekId)],
);

export const dailyWordAppearances = pgTable(
  "daily_word_appearances",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    appearanceDate: text("appearance_date").notNull(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("daily_word_appearances_uq").on(t.userId, t.wordId, t.appearanceDate), index("daily_word_appearances_user_idx").on(t.userId, t.appearanceDate)],
);

export const wordSynonyms = pgTable(
  "word_synonyms",
  {
    id: id(),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    word: text("word").notNull(),
    meaning: text("meaning").notNull().default(""),
    partOfSpeech: text("part_of_speech").notNull().default(""),
    difference: text("difference").notNull().default(""),
    usage: text("usage").notNull().default(""),
    sourceKind: text("source_kind").notNull().default("source"),
    createdAt: created(),
  },
  (t) => [index("word_synonyms_word_idx").on(t.wordId)],
);

export const wordExamples = pgTable(
  "word_examples",
  {
    id: id(),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    english: text("english").notNull(),
    chinese: text("chinese").notNull().default(""),
    level: text("level").notNull().default("一般"),
    sourceKind: text("source_kind").notNull().default("source"),
    createdAt: created(),
  },
  (t) => [index("word_examples_word_idx").on(t.wordId)],
);

export const wordPhrases = pgTable(
  "word_phrases",
  {
    id: id(),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    phrase: text("phrase").notNull(),
    meaning: text("meaning").notNull().default(""),
    sourceKind: text("source_kind").notNull().default("source"),
    createdAt: created(),
  },
  (t) => [index("word_phrases_word_idx").on(t.wordId)],
);

export const wordForms = pgTable(
  "word_forms",
  {
    id: id(),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    form: text("form").notNull(),
    partOfSpeech: text("part_of_speech").notNull().default(""),
    meaning: text("meaning").notNull().default(""),
    sourceKind: text("source_kind").notNull().default("source"),
    createdAt: created(),
  },
  (t) => [index("word_forms_word_idx").on(t.wordId)],
);

export const wordExplanations = pgTable(
  "word_explanations",
  {
    id: id(),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    explanation: text("explanation").notNull(),
    sourceKind: text("source_kind").notNull().default("source"),
    createdAt: created(),
  },
  (t) => [index("word_explanations_word_idx").on(t.wordId)],
);

export const wordAiContents = pgTable(
  "word_ai_contents",
  {
    id: id(),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    content: jsonb("content").$type<Record<string, unknown>>().notNull().default({}),
    model: text("model").notNull().default(""),
    generatedAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("word_ai_contents_word_uq").on(t.wordId)],
);

export const wordProgress = pgTable(
  "word_progress",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    wordId: uuid("word_id").notNull().references(() => dailyWords.id, { onDelete: "cascade" }),
    familiarity: integer("familiarity").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    wrongCount: integer("wrong_count").notNull().default(0),
    reviewCount: integer("review_count").notNull().default(0),
    firstSeenAt: timestamp("first_seen_at", { withTimezone: true }),
    lastCorrect: boolean("last_correct"),
    selfRating: text("self_rating").notNull().default(""),
    memoryTip: text("memory_tip").notNull().default(""),
    nextReviewAt: timestamp("next_review_at", { withTimezone: true }).notNull().defaultNow(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("word_progress_uq").on(t.userId, t.wordId), index("word_progress_next_idx").on(t.userId, t.nextReviewAt)],
);

export const sentences = pgTable(
  "sentences",
  {
    id: id(),
    en: text("en").notNull(),
    zh: text("zh").notNull(),
    level: text("level").notNull().default("A2"),
    keywords: jsonb("keywords").$type<string[]>().notNull().default([]),
    weekId: uuid("week_id"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("sentences_uq").on(t.en), index("sentences_week_idx").on(t.weekId)],
);

export const sentenceProgress = pgTable(
  "sentence_progress",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    sentenceId: uuid("sentence_id").notNull().references(() => sentences.id, { onDelete: "cascade" }),
    familiarity: integer("familiarity").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    wrongCount: integer("wrong_count").notNull().default(0),
    memoryTip: text("memory_tip").notNull().default(""),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("sentence_progress_uq").on(t.userId, t.sentenceId)],
);

export const voiceRecords = pgTable(
  "voice_records",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    mode: text("mode").notNull().default("reading"), // reading | recite | speaking
    subject: text("subject").notNull().default("英文"),
    referenceText: text("reference_text").notNull().default(""),
    durationSec: integer("duration_sec").notNull().default(0),
    status: text("status").notNull().default("pending"),
    createdAt: created(),
  },
  (t) => [index("voice_user_idx").on(t.userId)],
);

export const voiceTranscripts = pgTable("voice_transcripts", {
  id: id(),
  recordId: uuid("record_id").notNull().references(() => voiceRecords.id, { onDelete: "cascade" }),
  transcript: text("transcript").notNull().default(""),
  provider: text("provider").notNull().default(""),
  createdAt: created(),
});

export const voiceAnalysis = pgTable("voice_analysis", {
  id: id(),
  recordId: uuid("record_id").notNull().references(() => voiceRecords.id, { onDelete: "cascade" }),
  score: integer("score").notNull().default(0),
  fluency: integer("fluency").notNull().default(0),
  accuracy: integer("accuracy").notNull().default(0),
  completeness: integer("completeness").notNull().default(0),
  pace: integer("pace").notNull().default(0),
  missingWords: jsonb("missing_words").$type<string[]>().notNull().default([]),
  extraWords: jsonb("extra_words").$type<string[]>().notNull().default([]),
  advice: text("advice").notNull().default(""),
  createdAt: created(),
});

/* ------------------------------------------------------------------ AI */

export const aiConversations = pgTable(
  "ai_conversations",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull().default("新的對話"),
    mode: text("mode").notNull().default("teacher"),
    archived: boolean("archived").notNull().default(false),
    contextMaterialId: uuid("context_material_id").references(() => studyMaterials.id, { onDelete: "set null" }),
    allowContext: jsonb("allow_context").$type<string[]>().notNull().default([]),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("ai_conv_user_idx").on(t.userId, t.archived)],
);

/* ---------------------------------------------------- UNIFIED AI SOLUTION */

export const fileContexts = pgTable(
  "file_contexts",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    objectId: uuid("object_id").notNull().references(() => storageObjects.id, { onDelete: "cascade" }),
    uploadBatch: integer("upload_batch").notNull().default(1),
    sha256: text("sha256").notNull().default(""),
    status: text("status").notNull().default("uploaded"), // uploaded | analyzing | ready | failed
    originalName: text("original_name").notNull().default(""),
    detected: jsonb("detected").$type<Array<{ kind: string; text: string; confidence: number; box?: number[] }>>().notNull().default([]),
    error: text("error").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("file_context_user_idx").on(t.userId, t.createdAt), index("file_context_hash_idx").on(t.userId, t.sha256)],
);

export const aiConversationFileContexts = pgTable(
  "ai_conversation_file_contexts",
  {
    id: id(),
    conversationId: uuid("conversation_id").notNull().references(() => aiConversations.id, { onDelete: "cascade" }),
    fileContextId: uuid("file_context_id").notNull().references(() => fileContexts.id, { onDelete: "cascade" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("ai_conv_file_context_uq").on(t.conversationId, t.fileContextId), index("ai_conv_file_context_conv_idx").on(t.conversationId, t.createdAt)],
);

export const analysisScopes = pgTable(
  "analysis_scopes",
  {
    id: id(),
    fileContextId: uuid("file_context_id").notNull().references(() => fileContexts.id, { onDelete: "cascade" }),
    includeQuestion: boolean("include_question").notNull().default(true),
    includeHandwriting: boolean("include_handwriting").notNull().default(true),
    includeNote: boolean("include_note").notNull().default(true),
    highlightPriority: boolean("highlight_priority").notNull().default(false),
    questionColor: text("question_color").notNull().default(""),
    sentenceColor: text("sentence_color").notNull().default(""),
    keywordColor: text("keyword_color").notNull().default(""),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("analysis_scope_context_uq").on(t.fileContextId)],
);

export const aiModes = pgTable(
  "ai_modes",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    solutionSessionId: uuid("solution_session_id"),
    mode: text("mode").notNull().default("tutor"), // tutor | solution | note
    source: text("source").notNull().default("manual"), // manual | router
    locked: boolean("locked").notNull().default(false),
    reason: text("reason").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("ai_mode_user_idx").on(t.userId, t.updatedAt)],
);

export const solutionSessions = pgTable(
  "solution_sessions",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    mode: text("mode").notNull().default("tutor"),
    modeLocked: boolean("mode_locked").notNull().default(false),
    status: text("status").notNull().default("active"),
    fileContextIds: jsonb("file_context_ids").$type<string[]>().notNull().default([]),
    result: jsonb("result").$type<Record<string, unknown> | null>(),
    novaCost: integer("nova_cost").notNull().default(0),
    charged: boolean("charged").notNull().default(false),
    idempotencyKey: text("idempotency_key").notNull().default(""),
    error: text("error").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("solution_session_user_idx").on(t.userId, t.createdAt), uniqueIndex("solution_session_idem_uq").on(t.userId, t.idempotencyKey)],
);

export const aiMessages = pgTable(
  "ai_messages",
  {
    id: id(),
    conversationId: uuid("conversation_id").notNull().references(() => aiConversations.id, { onDelete: "cascade" }),
    role: text("role").notNull(),
    content: text("content").notNull(),
    importance: text("importance").notNull().default("normal"), // normal | important | critical
    provider: text("provider").notNull().default(""),
    model: text("model").notNull().default(""),
    action: jsonb("action").$type<Record<string, unknown> | null>(),
    actionStatus: text("action_status").notNull().default("none"), // none | pending | applied | rejected
    createdAt: created(),
  },
  (t) => [index("ai_msg_conv_idx").on(t.conversationId)],
);

export const aiArtifacts = pgTable(
  "ai_artifacts",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    conversationId: uuid("conversation_id").references(() => aiConversations.id, { onDelete: "set null" }),
    messageId: uuid("message_id").references(() => aiMessages.id, { onDelete: "set null" }),
    kind: text("kind").notNull(),
    title: text("title").notNull(),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    preview: text("preview").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [index("ai_artifacts_user_idx").on(t.userId, t.createdAt)],
);

export const aiMemory = pgTable(
  "ai_memory",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    key: text("key").notNull(),
    value: text("value").notNull(),
    scope: text("scope").notNull().default("profile"), // session | task | profile | mastery | episodic | semantic
    sourceType: text("source_type").notNull().default("user"), // user | ai_conversation | learning_event | import
    sourceId: uuid("source_id"),
    confidence: integer("confidence").notNull().default(50),
    consentStatus: text("consent_status").notNull().default("active"), // active | paused | revoked
    expiresAt: timestamp("expires_at", { withTimezone: true }),
    lastUsedAt: timestamp("last_used_at", { withTimezone: true }),
    deletedAt: timestamp("deleted_at", { withTimezone: true }),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("ai_memory_uq").on(t.userId, t.key), index("ai_memory_active_idx").on(t.userId, t.consentStatus, t.deletedAt)],
);

export const aiUsageLogs = pgTable(
  "ai_usage_logs",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    provider: text("provider").notNull(),
    model: text("model").notNull(),
    feature: text("feature").notNull(),
    success: boolean("success").notNull(),
    inputTokens: integer("input_tokens").notNull().default(0),
    outputTokens: integer("output_tokens").notNull().default(0),
    latencyMs: integer("latency_ms").notNull().default(0),
    fallbackFrom: text("fallback_from").notNull().default(""),
    failureCategory: text("failure_category").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("ai_logs_provider_idx").on(t.provider, t.createdAt), index("ai_logs_feature_idx").on(t.feature)],
);

export const activeAccountScores = pgTable(
  "active_account_scores",
  {
    id: id(),
    period: text("period").notNull(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    score: real("score").notNull().default(0),
    rank: integer("rank").notNull().default(0),
    selected: boolean("selected").notNull().default(false),
    factors: jsonb("factors").$type<Record<string, number>>().notNull().default({}),
    explanation: text("explanation").notNull().default(""),
    proGranted: boolean("pro_granted").notNull().default(false),
    computedAt: created(),
  },
  (t) => [uniqueIndex("active_account_score_period_user_uq").on(t.period, t.userId), index("active_account_score_period_idx").on(t.period, t.score)],
);

export const userTitles = pgTable(
  "user_titles",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    description: text("description").notNull().default(""),
    assignedBy: uuid("assigned_by").references(() => users.userId, { onDelete: "set null" }),
    assignedAt: created(),
    active: boolean("active").notNull().default(true),
  },
  (t) => [index("user_titles_user_idx").on(t.userId, t.active)],
);

export const aiProviderHealth = pgTable("ai_provider_health", {
  provider: text("provider").primaryKey(),
  priority: integer("priority").notNull().default(1),
  model: text("model").notNull(),
  enabled: boolean("enabled").notNull().default(true),
  cooldownUntil: timestamp("cooldown_until", { withTimezone: true }),
  lastSuccessAt: timestamp("last_success_at", { withTimezone: true }),
  lastFailureAt: timestamp("last_failure_at", { withTimezone: true }),
  lastFailureCategory: text("last_failure_category").notNull().default(""),
  inputRatePerMillion: real("input_rate_per_million").notNull().default(0.1),
  outputRatePerMillion: real("output_rate_per_million").notNull().default(0.4),
  updatedAt: updated(),
});

export const aiPolicies = pgTable(
  "ai_policies",
  {
    id: id(),
    feature: text("feature").notNull(),
    strategy: text("strategy").notNull().default("guided"), // direct | guided | teaching | exam | structured | custom
    allowDirectAnswer: boolean("allow_direct_answer").notNull().default(false),
    requireDetailedAnalysis: boolean("require_detailed_analysis").notNull().default(false),
    allowWebSearch: boolean("allow_web_search").notNull().default(false),
    maxHintLevel: integer("max_hint_level").notNull().default(2),
    systemPolicy: text("system_policy").notNull().default(""),
    version: integer("version").notNull().default(1),
    enabled: boolean("enabled").notNull().default(true),
    proOnly: boolean("pro_only").notNull().default(false),
    updatedBy: uuid("updated_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("ai_policies_feature_uq").on(t.feature), index("ai_policies_enabled_idx").on(t.enabled, t.feature)],
);

export const aiPolicyVersions = pgTable(
  "ai_policy_versions",
  {
    id: id(),
    policyId: uuid("policy_id").notNull().references(() => aiPolicies.id, { onDelete: "cascade" }),
    version: integer("version").notNull(),
    before: jsonb("before").$type<Record<string, unknown>>().notNull().default({}),
    after: jsonb("after").$type<Record<string, unknown>>().notNull().default({}),
    changedBy: uuid("changed_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("ai_policy_versions_uq").on(t.policyId, t.version), index("ai_policy_versions_policy_idx").on(t.policyId, t.createdAt)],
);

/* -------------------------------------------------------------- SOCIAL */

export const friends = pgTable(
  "friends",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    friendId: uuid("friend_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("friends_uq").on(t.userId, t.friendId)],
);

export const friendRequests = pgTable(
  "friend_requests",
  {
    id: id(),
    fromUserId: uuid("from_user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    toUserId: uuid("to_user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("pending"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("friend_req_uq").on(t.fromUserId, t.toUserId), index("friend_req_to_idx").on(t.toUserId, t.status)],
);

export const friendBlocks = pgTable(
  "friend_blocks",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    blockedId: uuid("blocked_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("friend_block_uq").on(t.userId, t.blockedId)],
);

export const groups = pgTable(
  "groups",
  {
    id: id(),
    name: text("name").notNull(),
    kind: text("kind").notNull().default("room"), // room | class
    ownerId: uuid("owner_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    joinCode: text("join_code").notNull(),
    goalMinutes: integer("goal_minutes").notNull().default(120),
    createdAt: created(),
  },
  (t) => [uniqueIndex("groups_code_uq").on(t.joinCode)],
);

export const groupMembers = pgTable(
  "group_members",
  {
    groupId: uuid("group_id").notNull().references(() => groups.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    role: text("role").notNull().default("member"),
    joinedAt: created(),
  },
  (t) => [primaryKey({ columns: [t.groupId, t.userId] })],
);

export const identityGroups = pgTable(
  "identity_groups",
  {
    id: id(),
    name: text("name").notNull(),
    description: text("description").notNull().default(""),
    badge: text("badge").notNull().default("身分"),
    color: text("color").notNull().default("#37d3ff"),
    enabled: boolean("enabled").notNull().default(true),
    createdBy: uuid("created_by").notNull().references(() => users.userId, { onDelete: "restrict" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("identity_groups_name_uq").on(t.name), index("identity_groups_enabled_idx").on(t.enabled)],
);

export const identityGroupMembers = pgTable(
  "identity_group_members",
  {
    identityGroupId: uuid("identity_group_id").notNull().references(() => identityGroups.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    addedBy: uuid("added_by").references(() => users.userId, { onDelete: "set null" }),
    joinedAt: created(),
  },
  (t) => [primaryKey({ columns: [t.identityGroupId, t.userId] }), index("identity_group_members_user_idx").on(t.userId)],
);

export const challenges = pgTable(
  "challenges",
  {
    id: id(),
    creatorId: uuid("creator_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    kind: text("kind").notNull().default("word"), // word | quiz
    title: text("title").notNull(),
    quizId: uuid("quiz_id").references(() => quizzes.id, { onDelete: "set null" }),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    status: text("status").notNull().default("open"),
    competitionMode: text("competition_mode").notNull().default("entertainment"), // entertainment | stake
    stakeNova: integer("stake_nova").notNull().default(0),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    createdAt: created(),
  },
  (t) => [index("challenge_creator_idx").on(t.creatorId)],
);

export const challengeParticipants = pgTable(
  "challenge_participants",
  {
    id: id(),
    challengeId: uuid("challenge_id").notNull().references(() => challenges.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    score: integer("score").notNull().default(0),
    points: integer("points").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    wrongCount: integer("wrong_count").notNull().default(0),
    durationSec: integer("duration_sec").notNull().default(0),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
    rewardGranted: boolean("reward_granted").notNull().default(false),
    createdAt: created(),
  },
  (t) => [uniqueIndex("challenge_part_uq").on(t.challengeId, t.userId)],
);

export const shares = pgTable(
  "shares",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    artifactId: uuid("artifact_id").references(() => aiArtifacts.id, { onDelete: "set null" }),
    kind: text("kind").notNull(),
    slug: text("slug").notNull(),
    title: text("title").notNull(),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    visibility: text("visibility").notNull().default("link"),
    viewCount: integer("view_count").notNull().default(0),
    createdAt: created(),
  },
  (t) => [uniqueIndex("shares_slug_uq").on(t.slug), index("shares_user_idx").on(t.userId), index("shares_artifact_idx").on(t.artifactId)],
);

export const shareAnalytics = pgTable(
  "share_analytics",
  {
    id: id(),
    shareId: uuid("share_id").notNull().references(() => shares.id, { onDelete: "cascade" }),
    eventType: text("event_type").notNull(), // shareCreated | shareOpened | shareCopied | imageDownloaded | contentImported | favoriteAdded
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    metadata: jsonb("metadata").$type<Record<string, string | number | boolean | null>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [index("share_analytics_share_idx").on(t.shareId, t.createdAt), index("share_analytics_event_idx").on(t.eventType, t.createdAt)],
);

export const shareCopies = pgTable(
  "share_copies",
  {
    id: id(),
    shareId: uuid("share_id").notNull().references(() => shares.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    copiedKind: text("copied_kind").notNull().default("reference"), // reference | note | material
    copyId: uuid("copy_id"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("share_copies_once_uq").on(t.shareId, t.userId), index("share_copies_user_idx").on(t.userId, t.createdAt)],
);

export const illustrations = pgTable(
  "illustrations",
  {
    id: id(),
    name: text("name").notNull(),
    assetUrl: text("asset_url").notNull().default(""),
    fallbackIcon: text("fallback_icon").notNull().default("✦"),
    category: text("category").notNull().default("STUDY"),
    subjects: jsonb("subjects").$type<string[]>().notNull().default([]),
    keywords: jsonb("keywords").$type<string[]>().notNull().default([]),
    contentTypes: jsonb("content_types").$type<string[]>().notNull().default([]),
    style: text("style").notNull().default("Cute Study"),
    status: text("status").notNull().default("ACTIVE"),
    sortOrder: integer("sort_order").notNull().default(0),
    useContexts: jsonb("use_contexts").$type<string[]>().notNull().default(["share", "note", "pdf", "mind_map"]),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("illustrations_name_uq").on(t.name), index("illustrations_status_idx").on(t.status, t.sortOrder), index("illustrations_category_idx").on(t.category)],
);

export const referrals = pgTable("referrals", {
  id: id(),
  inviterId: uuid("inviter_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  inviteeId: uuid("invitee_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  shareId: uuid("share_id").references(() => shares.id, { onDelete: "set null" }),
  status: text("status").notNull().default("clicked"),
  qualifiedAt: timestamp("qualified_at", { withTimezone: true }),
  rewardedAt: timestamp("rewarded_at", { withTimezone: true }),
  rewardNova: integer("reward_nova").notNull().default(0),
  rewardXp: integer("reward_xp").notNull().default(0),
  createdAt: created(),
}, (t) => [uniqueIndex("referral_pair_uq").on(t.inviterId, t.inviteeId), index("referral_inviter_idx").on(t.inviterId, t.createdAt)]);
export const referralEvents = pgTable("referral_events", {
  id: id(), referralId: uuid("referral_id").notNull().references(() => referrals.id, { onDelete: "cascade" }), eventType: text("event_type").notNull(), occurredAt: created(), metadata: jsonb("metadata").$type<Record<string, string | number | boolean | null>>().notNull().default({}),
}, (t) => [uniqueIndex("referral_event_uq").on(t.referralId, t.eventType)]);
export const softwareReleases = pgTable("software_releases", {
  id: id(), version: text("version").notNull(), versionCode: integer("version_code").notNull().default(sql`nextval('software_release_version_code_seq')`), previousVersion: text("previous_version").notNull().default(""), releaseType: text("release_type").notNull().default("PATCH"), title: text("title").notNull(), subtitle: text("subtitle").notNull().default(""), description: text("description").notNull().default(""), releaseNotes: text("release_notes").notNull().default(""),
  newFeatures: jsonb("new_features").$type<string[]>().notNull().default([]), improvements: jsonb("improvements").$type<string[]>().notNull().default([]), bugFixes: jsonb("bug_fixes").$type<string[]>().notNull().default([]), breakingChanges: jsonb("breaking_changes").$type<string[]>().notNull().default([]), migrationRequired: boolean("migration_required").notNull().default(false), migrationStatus: text("migration_status").notNull().default("NOT_REQUIRED"), migrationStartedAt: timestamp("migration_started_at", { withTimezone: true }), migrationCompletedAt: timestamp("migration_completed_at", { withTimezone: true }), migrationErrorLog: text("migration_error_log").notNull().default(""), migrationUpdatedBy: uuid("migration_updated_by").references(() => users.userId, { onDelete: "set null" }), minimumSupportedVersion: text("minimum_supported_version").notNull().default("1.0.0"), releasedAt: timestamp("released_at", { withTimezone: true }), publishedBy: uuid("published_by").references(() => users.userId, { onDelete: "set null" }), scheduledAt: timestamp("scheduled_at", { withTimezone: true }), archivedAt: timestamp("archived_at", { withTimezone: true }), createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }), status: text("status").notNull().default("DRAFT"), createdAt: created(), updatedAt: updated(),
}, (t) => [uniqueIndex("software_release_version_uq").on(t.version), uniqueIndex("software_release_version_code_uq").on(t.versionCode), index("software_release_status_idx").on(t.status, t.releasedAt), index("software_release_schedule_idx").on(t.status, t.scheduledAt)]);

export const clientVersionSessions = pgTable("client_version_sessions", {
  id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), sessionHash: text("session_hash").notNull(), appVersion: text("app_version").notNull(), firstSeenAt: timestamp("first_seen_at", { withTimezone: true }).notNull().defaultNow(), lastSeenAt: timestamp("last_seen_at", { withTimezone: true }).notNull().defaultNow(),
}, (t) => [uniqueIndex("client_version_session_uq").on(t.userId, t.sessionHash), index("client_version_sessions_version_seen_idx").on(t.appVersion, t.lastSeenAt)]);

export const featureVersionGates = pgTable("feature_version_gates", {
  id: id(), featureKey: text("feature_key").notNull(), featureName: text("feature_name").notNull(), requiredVersion: text("required_version").notNull().default("1.0.0"), minimumVersion: text("minimum_version").notNull().default("1.0.0"), enabled: boolean("enabled").notNull().default(true), releaseStatus: text("release_status").notNull().default("DRAFT"), releaseDate: timestamp("release_date", { withTimezone: true }), updatedBy: uuid("updated_by").references(() => users.userId, { onDelete: "set null" }), createdAt: created(), updatedAt: updated(),
}, (t) => [uniqueIndex("feature_version_gate_key_uq").on(t.featureKey), index("feature_version_gate_status_idx").on(t.releaseStatus, t.enabled)]);

/* --------------------------------------------------- NOTIFY / ECONOMY */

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

/* ---------------------------------------------------------------- NOVI */

export const assistantLevels = pgTable("assistant_levels", {
  level: integer("level").primaryKey(),
  name: text("name").notNull(),
  requiredXp: integer("required_xp").notNull(),
  upgradeCostNova: integer("upgrade_cost_nova").notNull().default(0),
  ability: text("ability").notNull().default(""),
  aura: text("aura").notNull().default("#38bdf8"),
});

export const assistantProfiles = pgTable("assistant_profiles", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  name: text("name").notNull().default("Novi"),
  level: integer("level").notNull().default(1),
  xp: integer("xp").notNull().default(0),
  skin: text("skin").notNull().default("core-classic"),
  core: text("core").notNull().default("none"),
  effect: text("effect").notNull().default("none"),
  float: text("float").notNull().default("none"),
  voice: text("voice").notNull().default("default"),
  title: text("title").notNull().default(""),
  badge: text("badge").notNull().default(""),
  frame: text("frame").notNull().default("frame-default"),
  updatedAt: updated(),
});

export const assistantItems = pgTable(
  "assistant_items",
  {
    id: id(),
    code: text("code").notNull(),
    name: text("name").notNull(),
    category: text("category").notNull(), // skin | core | effect | float | voice | title | badge | pass
    priceNova: integer("price_nova").notNull().default(100),
    description: text("description").notNull().default(""),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    requiredLevel: integer("required_level").notNull().default(1),
    proOnly: boolean("pro_only").notNull().default(false),
    enabled: boolean("enabled").notNull().default(true),
  },
  (t) => [uniqueIndex("assistant_items_code_uq").on(t.code)],
);

export const assistantInventory = pgTable(
  "assistant_inventory",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    itemId: uuid("item_id").notNull().references(() => assistantItems.id, { onDelete: "cascade" }),
    equipped: boolean("equipped").notNull().default(false),
    acquiredAt: created(),
  },
  (t) => [uniqueIndex("assistant_inv_uq").on(t.userId, t.itemId)],
);

export const assistantTransactions = pgTable("assistant_transactions", {
  id: id(),
  userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  itemId: uuid("item_id").references(() => assistantItems.id, { onDelete: "set null" }),
  kind: text("kind").notNull(),
  costNova: integer("cost_nova").notNull().default(0),
  createdAt: created(),
});

/* ------------------------------------------------------- MEMBERSHIP */

export const memberships = pgTable("memberships", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  tier: text("tier").notNull().default("free"), // free | pro
  expiresAt: timestamp("expires_at", { withTimezone: true }),
  grantedBy: uuid("granted_by").references(() => users.userId, { onDelete: "set null" }),
  updatedAt: updated(),
});

export const proClaimGrants = pgTable(
  "pro_claim_grants",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    grantedBy: uuid("granted_by").references(() => users.userId, { onDelete: "set null" }),
    title: text("title").notNull().default("你收到一份 Nova Pro 資格"),
    days: integer("days").notNull(),
    reason: text("reason").notNull().default(""),
    action: text("action").notNull().default("grant"),
    status: text("status").notNull().default("pending"),
    // This table was created with granted_at (not the generic created_at column).
    grantedAt: timestamp("granted_at", { withTimezone: true }).notNull().defaultNow(),
    claimedAt: timestamp("claimed_at", { withTimezone: true }),
    expiresAt: timestamp("expires_at", { withTimezone: true }),
  },
  (t) => [index("pro_claim_user_status_idx").on(t.userId, t.status, t.grantedAt), index("pro_claim_status_idx").on(t.status, t.grantedAt)],
);

/* My-page gift box: one free lottery open per user per Asia/Taipei day.
   The prize table itself lives in platformSettings KV (giftbox_prizes);
   this table is only the winner record. */
/* ------------------------------------------------- GIFT EVENTS (2026-12-06)
   Admin-sent gift events (FLUXKIT-style), replacing the daily free draw.
   The admin announces first, then sends the event at irregular times.
   During the event dates the box opens every day from dailyOpenTime
   (default 20:00) until 23:59 Asia/Taipei. No worker: an event whose
   status is scheduled/live and whose dates cover today opens on its own.
   Defined before giftboxClaims because claims reference it.
   announcementId has no Drizzle FK: the announcements table is defined
   later in this file and the app code owns that row's lifecycle. */
export const giftEvents = pgTable(
  "gift_events",
  {
    id: id(),
    title: text("title").notNull(),
    announcementTitle: text("announcement_title").notNull().default(""),
    announcementBody: text("announcement_body").notNull().default(""),
    status: text("status").notNull().default("draft"), // draft | scheduled | live | ended
    startDate: text("start_date").notNull(), // YYYY-MM-DD, Asia/Taipei, inclusive
    endDate: text("end_date").notNull(), // YYYY-MM-DD, Asia/Taipei, inclusive
    dailyOpenTime: text("daily_open_time").notNull().default("20:00"), // "HH:MM", Asia/Taipei
    prizes: jsonb("prizes").$type<import("../server/giftbox").GiftPrize[]>().notNull().default([]),
    maxDrawsPerUser: integer("max_draws_per_user").notNull().default(1),
    // Announcement row published for this event (site-wide banner); null when unpublished.
    announcementId: uuid("announcement_id"),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("gift_events_status_idx").on(t.status, t.startDate)],
);

export const giftboxClaims = pgTable(
  "giftbox_claims",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    claimDate: text("claim_date").notNull(), // YYYY-MM-DD Asia/Taipei
    prizeId: text("prize_id").notNull(),
    prizeLabel: text("prize_label").notNull(),
    grantedAt: timestamp("granted_at", { withTimezone: true }).notNull().defaultNow(),
    // Event draws (2026-12-06): null for the old daily-draw rows.
    eventId: uuid("event_id").references(() => giftEvents.id, { onDelete: "set null" }),
    // 0-based draw number within the event (supports maxDrawsPerUser > 1).
    drawIndex: integer("draw_index").notNull().default(0),
  },
  (t) => [
    // The old daily-draw unique (userId, claimDate) was dropped in 0143:
    // events let a user draw from different events on the same day, so
    // one draw per day globally no longer holds. History still keeps
    // claimDate for display.
    index("giftbox_claim_date_idx").on(t.claimDate),
    // One draw per (user, event, drawIndex); NULL eventId rows (legacy
    // daily draws) never conflict with each other in Postgres.
    uniqueIndex("giftbox_claim_user_event_draw_uq").on(t.userId, t.eventId, t.drawIndex),
    index("giftbox_claim_event_idx").on(t.eventId),
  ],
);

export const proRenewalRequests = pgTable(
  "pro_renewal_requests",
  {
    id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    wantsRenewal: boolean("wants_renewal").notNull(), reason: text("reason").notNull().default(""),
    requestedFeatures: jsonb("requested_features").$type<string[]>().notNull().default([]), otherFeedback: text("other_feedback").notNull().default(""), submittedAt: timestamp("submitted_at", { withTimezone: true }).notNull().defaultNow(), updatedAt: updated(),
  },
  (t) => [uniqueIndex("pro_renewal_request_user_uq").on(t.userId), index("pro_renewal_request_date_idx").on(t.submittedAt)],
);

export const proExtensionAudits = pgTable("pro_extension_audits", {
  id: id(), adminUserId: uuid("admin_user_id").references(() => users.userId, { onDelete: "set null" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  beforeExpiresAt: timestamp("before_expires_at", { withTimezone: true }), afterExpiresAt: timestamp("after_expires_at", { withTimezone: true }), days: integer("days").notNull(), reason: text("reason").notNull(), adminNote: text("admin_note").notNull().default(""), createdAt: created(),
}, (t) => [index("pro_extension_audit_user_idx").on(t.userId, t.createdAt), index("pro_extension_audit_admin_idx").on(t.adminUserId, t.createdAt)]);

export const proActivationLinks = pgTable("pro_activation_links", {
  id: id(), tokenHash: text("token_hash").notNull(), targetUserId: uuid("target_user_id").references(() => users.userId, { onDelete: "set null" }), targetEmail: text("target_email").notNull().default(""), days: integer("days").notNull().default(3), expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(), usedAt: timestamp("used_at", { withTimezone: true }), createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }), createdAt: created(),
}, (t) => [uniqueIndex("pro_activation_link_hash_uq").on(t.tokenHash), index("pro_activation_link_expiry_idx").on(t.expiresAt), index("pro_activation_link_target_idx").on(t.targetUserId)]);

export const novaProExchangePlans = pgTable("nova_pro_exchange_plans", {
  id: id(),
  days: integer("days").notNull(),
  priceNova: integer("price_nova").notNull(),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
}, (t) => [uniqueIndex("nova_pro_plan_days_uq").on(t.days)]);

export const novaProExchangeTransactions = pgTable("nova_pro_exchange_transactions", {
  id: id(),
  userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
  days: integer("days").notNull(),
  priceNova: integer("price_nova").notNull(),
  idempotencyKey: text("idempotency_key").notNull(),
  createdAt: created(),
}, (t) => [uniqueIndex("nova_pro_exchange_idempotency_uq").on(t.idempotencyKey), index("nova_pro_exchange_user_idx").on(t.userId, t.createdAt)]);

export const membershipHistory = pgTable(
  "membership_history",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    action: text("action").notNull(),
    tier: text("tier").notNull(),
    days: integer("days").notNull().default(0),
    reason: text("reason").notNull().default(""),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [index("membership_hist_user_idx").on(t.userId)],
);

export const featurePermissions = pgTable(
  "feature_permissions",
  {
    id: id(),
    feature: text("feature").notNull(),
    label: text("label").notNull(),
    category: text("category").notNull().default("系統與其他"),
    enabled: boolean("enabled").notNull().default(true),
    testerEnabled: boolean("tester_enabled").notNull().default(false),
    testerDescription: text("tester_description").notNull().default(""),
    proOnly: boolean("pro_only").notNull().default(false),
    freeDailyLimit: integer("free_daily_limit").notNull().default(0),
    proDailyLimit: integer("pro_daily_limit").notNull().default(0),
    monthlyLimit: integer("monthly_limit").notNull().default(0),
    novaCost: integer("nova_cost").notNull().default(0),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("feature_perm_uq").on(t.feature)],
);

export const featureUsage = pgTable(
  "feature_usage",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    feature: text("feature").notNull(),
    usageDate: text("usage_date").notNull(),
    count: integer("count").notNull().default(0),
    unlimited: boolean("unlimited").notNull().default(false),
  },
  (t) => [uniqueIndex("feature_usage_uq").on(t.userId, t.feature, t.usageDate)],
);

export const coupons = pgTable(
  "coupons",
  {
    id: id(),
    code: text("code").notNull(),
    kind: text("kind").notNull().default("nova"), // nova | pro | xp
    value: integer("value").notNull().default(0),
    maxRedemptions: integer("max_redemptions").notNull().default(1),
    redeemedCount: integer("redeemed_count").notNull().default(0),
    startsAt: timestamp("starts_at", { withTimezone: true }).notNull().defaultNow(),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    enabled: boolean("enabled").notNull().default(true),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("coupons_code_uq").on(t.code)],
);

export const couponRedemptions = pgTable(
  "coupon_redemptions",
  {
    id: id(),
    couponId: uuid("coupon_id").notNull().references(() => coupons.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("coupon_redeem_uq").on(t.couponId, t.userId)],
);

/* ---------------------------------------------------------- WEEKLY EXAM */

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

/* --------------------------------------------------- ACTIVITY / ADMIN */

export const activities = pgTable(
  "activities",
  {
    id: id(),
    title: text("title").notNull(),
    description: text("description").notNull().default(""),
    accessSchoolName: text("access_school_name").notNull().default(""),
    cover: text("cover").notNull().default("🎉"),
    kind: text("kind").notNull().default("weekend_double"),
    goalMetric: text("goal_metric").notNull().default("minutes"),
    goalValue: integer("goal_value").notNull().default(60),
    rewardNova: integer("reward_nova").notNull().default(50),
    rewardXp: integer("reward_xp").notNull().default(100),
    questionSources: jsonb("question_sources").$type<string[]>().notNull().default(["activity"]),
    startsAt: timestamp("starts_at", { withTimezone: true }).notNull(),
    endsAt: timestamp("ends_at", { withTimezone: true }).notNull(),
    published: boolean("published").notNull().default(false),
    notifyOnStart: boolean("notify_on_start").notNull().default(true),
    sortOrder: integer("sort_order").notNull().default(0),
    createdAt: created(),
  },
  (t) => [index("activities_pub_idx").on(t.published, t.startsAt)],
);

export const activityParticipants = pgTable(
  "activity_participants",
  {
    id: id(),
    activityId: uuid("activity_id").notNull().references(() => activities.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    progress: integer("progress").notNull().default(0),
    completedAt: timestamp("completed_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("activity_part_uq").on(t.activityId, t.userId)],
);

export const activityRewards = pgTable(
  "activity_rewards",
  {
    id: id(),
    activityId: uuid("activity_id").notNull().references(() => activities.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    nova: integer("nova").notNull().default(0),
    xp: integer("xp").notNull().default(0),
    createdAt: created(),
  },
  (t) => [uniqueIndex("activity_reward_uq").on(t.activityId, t.userId)],
);

export const activityQuestions = pgTable(
  "activity_questions",
  {
    id: id(),
    activityId: uuid("activity_id").notNull().references(() => activities.id, { onDelete: "cascade" }),
    subject: text("subject").notNull().default("英文"),
    type: text("type").notNull().default("single"),
    stem: text("stem").notNull(),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    answer: jsonb("answer").$type<string[]>().notNull().default([]),
    explanation: text("explanation").notNull().default(""),
    orderIndex: integer("order_index").notNull().default(0),
    enabled: boolean("enabled").notNull().default(true),
    createdAt: created(),
  },
  (t) => [index("activity_questions_idx").on(t.activityId, t.enabled, t.orderIndex)],
);

export const announcements = pgTable(
  "announcements",
  {
    id: id(),
    title: text("title").notNull(),
    body: text("body").notNull().default(""),
    link: text("link").notNull().default("/dashboard"),
    targetFeature: text("target_feature").notNull().default("all"),
    category: text("category").notNull().default("general"),
    announcementType: text("type").notNull().default("general"),
    importance: text("importance").notNull().default("normal"),
    tags: jsonb("tags").$type<string[]>().notNull().default([]),
    image: text("image").notNull().default(""),
    audience: text("audience").notNull().default("all"), // all | pro | users | group
    audienceIds: jsonb("audience_ids").$type<string[]>().notNull().default([]),
    pinned: boolean("pinned").notNull().default(false),
    marquee: boolean("marquee").notNull().default(false),
    sortOrder: integer("sort_order").notNull().default(0),
    notify: boolean("notify").notNull().default(true),
    push: boolean("push").notNull().default(false),
    email: boolean("email").notNull().default(false),
    showHome: boolean("show_home").notNull().default(true),
    showPwa: boolean("show_pwa").notNull().default(false),
    ctaLabel: text("cta_label").notNull().default(""),
    ctaUrl: text("cta_url").notNull().default(""),
    status: text("status").notNull().default("published"),
    startsAt: timestamp("starts_at", { withTimezone: true }).notNull().defaultNow(),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
  },
  (t) => [index("announcements_idx").on(t.pinned, t.startsAt)],
);

export const announcementTemplates = pgTable(
  "announcement_templates",
  {
    id: id(),
    name: text("name").notNull(),
    title: text("title").notNull(),
    body: text("body").notNull().default(""),
    announcementType: text("type").notNull().default("general"),
    icon: text("icon").notNull().default("▤"),
    ctaLabel: text("cta_label").notNull().default(""),
    ctaUrl: text("cta_url").notNull().default(""),
    defaultSettings: jsonb("default_settings").$type<Record<string, unknown>>().notNull().default({}),
    enabled: boolean("enabled").notNull().default(true),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("announcement_templates_enabled_idx").on(t.enabled, t.updatedAt)],
);

export const examHubMaterialImports = pgTable(
  "exam_hub_material_imports",
  {
    id: id(),
    examHubId: uuid("exam_hub_id").notNull().references(() => examHubs.id, { onDelete: "cascade" }),
    uploadedBy: uuid("uploaded_by").notNull().references(() => users.userId, { onDelete: "cascade" }),
    filename: text("filename").notNull(),
    mimeType: text("mime_type").notNull().default("application/octet-stream"),
    objectId: uuid("object_id").references(() => storageObjects.id, { onDelete: "set null" }),
    extractedText: text("extracted_text").notNull().default(""),
    status: text("status").notNull().default("pending"),
    materialId: uuid("material_id").references(() => studyMaterials.id, { onDelete: "set null" }),
    reviewedBy: uuid("reviewed_by").references(() => users.userId, { onDelete: "set null" }),
    reviewedAt: timestamp("reviewed_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [index("exam_material_import_hub_idx").on(t.examHubId, t.status), index("exam_material_import_user_idx").on(t.uploadedBy, t.createdAt)],
);

export const adminLogs = pgTable(
  "admin_logs",
  {
    id: id(),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    action: text("action").notNull(),
    targetType: text("target_type").notNull().default(""),
    targetId: text("target_id").notNull().default(""),
    reason: text("reason").notNull().default(""),
    before: jsonb("before").$type<Record<string, unknown> | null>(),
    after: jsonb("after").$type<Record<string, unknown> | null>(),
    ip: text("ip").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("admin_logs_idx").on(t.createdAt), index("admin_logs_actor_idx").on(t.actorId)],
);

export const systemLogs = pgTable(
  "system_logs",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    level: text("level").notNull().default("info"),
    scope: text("scope").notNull().default("app"),
    message: text("message").notNull(),
    meta: jsonb("meta").$type<Record<string, unknown>>().notNull().default({}),
    fingerprint: text("fingerprint").notNull().default(""),
    occurrenceCount: integer("occurrence_count").notNull().default(1),
    firstSeenAt: timestamp("first_seen_at", { withTimezone: true }).notNull().defaultNow(),
    lastSeenAt: timestamp("last_seen_at", { withTimezone: true }).notNull().defaultNow(),
    resolvedAt: timestamp("resolved_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [index("system_logs_idx").on(t.createdAt), index("system_logs_user_idx").on(t.userId, t.createdAt), index("system_logs_fingerprint_idx").on(t.fingerprint, t.lastSeenAt)],
);

export const errorDebugRuns = pgTable(
  "error_debug_runs",
  {
    id: id(),
    systemLogId: uuid("system_log_id").notNull().references(() => systemLogs.id, { onDelete: "cascade" }),
    adminId: uuid("admin_id").references(() => users.userId, { onDelete: "set null" }),
    runType: text("run_type").notNull().default("diagnose"), // diagnose | validation
    status: text("status").notNull().default("completed"), // running | completed | failed | passed | regressed
    result: jsonb("result").$type<Record<string, unknown>>().notNull().default({}),
    note: text("note").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("error_debug_runs_log_idx").on(t.systemLogId, t.createdAt), index("error_debug_runs_status_idx").on(t.status, t.createdAt)],
);

export const jobQueue = pgTable(
  "job_queue",
  {
    id: id(),
    name: text("name").notNull(),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    status: text("status").notNull().default("pending"), // pending | running | done | failed
    uniqueKey: text("unique_key").notNull(),
    attempts: integer("attempts").notNull().default(0),
    lastError: text("last_error").notNull().default(""),
    runAt: timestamp("run_at", { withTimezone: true }).notNull().defaultNow(),
    startedAt: timestamp("started_at", { withTimezone: true }),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [uniqueIndex("job_unique_uq").on(t.uniqueKey), index("job_status_idx").on(t.status, t.runAt)],
);

export const aiBackgroundJobs = pgTable(
  "ai_background_jobs",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    kind: text("kind").notNull(),
    feature: text("feature").notNull(),
    status: text("status").notNull().default("queued"), // queued | processing | paused | completed | partial | failed | cancelled
    totalItems: integer("total_items").notNull().default(0),
    completedItems: integer("completed_items").notNull().default(0),
    failedItems: integer("failed_items").notNull().default(0),
    skippedItems: integer("skipped_items").notNull().default(0),
    batchSize: integer("batch_size").notNull().default(20),
    input: jsonb("input").$type<Record<string, unknown>>().notNull().default({}),
    provider: text("provider").notNull().default(""),
    model: text("model").notNull().default(""),
    idempotencyKey: text("idempotency_key").notNull(),
    lastErrorCode: text("last_error_code").notNull().default(""),
    lastErrorMessage: text("last_error_message").notNull().default(""),
    startedAt: timestamp("started_at", { withTimezone: true }),
    pausedAt: timestamp("paused_at", { withTimezone: true }),
    completedAt: timestamp("completed_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("ai_background_job_idem_uq").on(t.userId, t.idempotencyKey), index("ai_background_job_user_idx").on(t.userId, t.createdAt), index("ai_background_job_status_idx").on(t.status, t.updatedAt)],
);

export const aiBackgroundBatches = pgTable(
  "ai_background_batches",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => aiBackgroundJobs.id, { onDelete: "cascade" }),
    batchIndex: integer("batch_index").notNull(),
    status: text("status").notNull().default("queued"), // queued | processing | paused | completed | partial | failed | cancelled
    totalItems: integer("total_items").notNull().default(0),
    completedItems: integer("completed_items").notNull().default(0),
    failedItems: integer("failed_items").notNull().default(0),
    retryCount: integer("retry_count").notNull().default(0),
    lockedBy: text("locked_by").notNull().default(""),
    lockedAt: timestamp("locked_at", { withTimezone: true }),
    nextRunAt: timestamp("next_run_at", { withTimezone: true }).notNull().defaultNow(),
    errorCode: text("error_code").notNull().default(""),
    errorMessage: text("error_message").notNull().default(""),
    startedAt: timestamp("started_at", { withTimezone: true }),
    completedAt: timestamp("completed_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("ai_background_batch_order_uq").on(t.jobId, t.batchIndex), index("ai_background_batch_status_idx").on(t.status, t.nextRunAt)],
);

export const aiBackgroundItems = pgTable(
  "ai_background_items",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => aiBackgroundJobs.id, { onDelete: "cascade" }),
    batchId: uuid("batch_id").notNull().references(() => aiBackgroundBatches.id, { onDelete: "cascade" }),
    itemIndex: integer("item_index").notNull(),
    input: jsonb("input").$type<Record<string, unknown>>().notNull().default({}),
    output: jsonb("output").$type<Record<string, unknown> | null>(),
    status: text("status").notNull().default("queued"), // queued | processing | completed | failed | cancelled
    errorCode: text("error_code").notNull().default(""),
    errorMessage: text("error_message").notNull().default(""),
    retryCount: integer("retry_count").notNull().default(0),
    maxRetries: integer("max_retries").notNull().default(3),
    idempotencyKey: text("idempotency_key").notNull(),
    provider: text("provider").notNull().default(""),
    model: text("model").notNull().default(""),
    latencyMs: integer("latency_ms").notNull().default(0),
    startedAt: timestamp("started_at", { withTimezone: true }),
    completedAt: timestamp("completed_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("ai_background_item_idem_uq").on(t.jobId, t.idempotencyKey), uniqueIndex("ai_background_item_order_uq").on(t.jobId, t.itemIndex), index("ai_background_item_status_idx").on(t.batchId, t.status)],
);

export const aiBackgroundUsageClaims = pgTable(
  "ai_background_usage_claims",
  {
    id: id(),
    jobId: uuid("job_id").notNull().references(() => aiBackgroundJobs.id, { onDelete: "cascade" }),
    itemId: uuid("item_id").notNull().references(() => aiBackgroundItems.id, { onDelete: "cascade" }),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    idempotencyKey: text("idempotency_key").notNull(),
    units: integer("units").notNull().default(1),
    status: text("status").notNull().default("claimed"), // claimed | committed | released
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("ai_background_usage_claim_idem_uq").on(t.idempotencyKey), index("ai_background_usage_claim_job_idx").on(t.jobId)],
);

export const rateLimits = pgTable(
  "rate_limits",
  {
    id: id(),
    bucket: text("bucket").notNull(),
    windowStart: timestamp("window_start", { withTimezone: true }).notNull(),
    count: integer("count").notNull().default(0),
  },
  (t) => [uniqueIndex("rate_limit_uq").on(t.bucket, t.windowStart)],
);

export const platformSettings = pgTable("platform_settings", {
  key: text("key").primaryKey(),
  value: jsonb("value").$type<Record<string, unknown>>().notNull().default({}),
  updatedAt: updated(),
});

export const maintenanceHistory = pgTable(
  "maintenance_history",
  {
    id: id(),
    category: text("category").notNull().default("maintenance"),
    title: text("title").notNull(),
    reason: text("reason").notNull().default(""),
    description: text("description").notNull().default(""),
    badgeText: text("badge_text").notNull().default(""),
    notice: text("notice").notNull().default(""),
    startedAt: timestamp("started_at", { withTimezone: true }).notNull().defaultNow(),
    estimatedRecoveryAt: timestamp("estimated_recovery_at", { withTimezone: true }),
    endedAt: timestamp("ended_at", { withTimezone: true }),
    actualRecoveryAt: timestamp("actual_recovery_at", { withTimezone: true }),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    updatedBy: uuid("updated_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("maintenance_history_started_idx").on(t.startedAt.desc()), index("maintenance_history_open_idx").on(t.endedAt).where(sql`${t.endedAt} IS NULL`)],
);

/* ------------------------------------------------------ SUPPORT / FAQ */

export const issueReports = pgTable(
  "issue_reports",
  {
    id: id(),
    ticketNo: text("ticket_no").notNull(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    contactEmail: text("contact_email").notNull().default(""),
    category: text("category").notNull().default("bug"), // bug | ai | account | payment | weekly | content | tester | suggestion | other
    severity: text("severity").notNull().default("normal"), // low | normal | high | blocker
    title: text("title").notNull(),
    description: text("description").notNull(),
    errorCode: text("error_code").notNull().default(""),
    requestId: text("request_id").notNull().default(""),
    pageUrl: text("page_url").notNull().default(""),
    userAgent: text("user_agent").notNull().default(""),
    appVersion: text("app_version").notNull().default(""),
    attachmentId: uuid("attachment_id").references(() => storageObjects.id, { onDelete: "set null" }),
    status: text("status").notNull().default("open"), // open | in_progress | resolved | rejected | duplicate
    adminNote: text("admin_note").notNull().default(""),
    handledBy: uuid("handled_by").references(() => users.userId, { onDelete: "set null" }),
    resolvedAt: timestamp("resolved_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [
    uniqueIndex("issue_ticket_uq").on(t.ticketNo),
    index("issue_status_idx").on(t.status, t.createdAt),
    index("issue_user_idx").on(t.userId),
    index("issue_code_idx").on(t.errorCode),
  ],
);

export const accountAppeals = pgTable(
  "account_appeals",
  {
    id: id(),
    ticketNo: text("ticket_no").notNull(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    contactEmail: text("contact_email").notNull(),
    blockedReason: text("blocked_reason").notNull().default(""),
    knowsMistake: text("knows_mistake").notNull(),
    whyChance: text("why_chance").notNull(),
    correctivePlan: text("corrective_plan").notNull(),
    additionalEvidence: text("additional_evidence").notNull().default(""),
    status: text("status").notNull().default("open"), // open | reviewing | approved | rejected
    adminNote: text("admin_note").notNull().default(""),
    handledBy: uuid("handled_by").references(() => users.userId, { onDelete: "set null" }),
    handledAt: timestamp("handled_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("appeal_ticket_uq").on(t.ticketNo), index("appeal_status_idx").on(t.status, t.createdAt), index("appeal_user_idx").on(t.userId)],
);

/* ------------------------------------------------ AI TEACHING ROOM */
export const teachingSessions = pgTable("teaching_sessions", {
  id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), title: text("title").notNull().default("新的教學課堂"), subject: text("subject").notNull().default("綜合"), topic: text("topic").notNull().default(""), teachingMode: text("teaching_mode").notNull().default("free"), createdAt: created(), updatedAt: updated(),
}, (t) => [index("teaching_sessions_user_idx").on(t.userId, t.updatedAt)]);
export const teachingMessages = pgTable("teaching_messages", {
  id: id(), sessionId: uuid("session_id").notNull().references(() => teachingSessions.id, { onDelete: "cascade" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), role: text("role").notNull(), content: text("content").notNull(), boardCommands: jsonb("board_commands").$type<Array<Record<string, unknown>>>().notNull().default([]), sourceRefs: jsonb("source_refs").$type<string[]>().notNull().default([]), createdAt: created(),
}, (t) => [index("teaching_messages_session_idx").on(t.sessionId, t.createdAt)]);
export const teachingMaterials = pgTable("teaching_materials", {
  id: id(), sessionId: uuid("session_id").notNull().references(() => teachingSessions.id, { onDelete: "cascade" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), fileName: text("file_name").notNull(), mimeType: text("mime_type").notNull(), extractedText: text("extracted_text").notNull().default(""), status: text("status").notNull().default("ready"), createdAt: created(),
}, (t) => [index("teaching_materials_user_idx").on(t.userId, t.createdAt)]);
export const teachingBoardStates = pgTable("teaching_board_states", {
  id: id(), sessionId: uuid("session_id").notNull().references(() => teachingSessions.id, { onDelete: "cascade" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), theme: text("theme").notNull().default("dark"), state: jsonb("state").$type<{ elements: Array<Record<string, unknown>> }>().notNull().default({ elements: [] }), updatedAt: updated(),
}, (t) => [uniqueIndex("teaching_board_session_uq").on(t.sessionId), index("teaching_board_user_idx").on(t.userId)]);
export const teachingPreferences = pgTable("teaching_preferences", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }), personality: text("personality").notNull().default("normal"), answerLength: text("answer_length").notNull().default("normal"), detailLevel: text("detail_level").notNull().default("normal"), proactiveQuestions: boolean("proactive_questions").notNull().default(true), hintFirst: boolean("hint_first").notNull().default(false), updatedAt: updated(),
});
export const teachingLearningSummaries = pgTable("teaching_learning_summaries", {
  id: id(), sessionId: uuid("session_id").notNull().references(() => teachingSessions.id, { onDelete: "cascade" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), summary: text("summary").notNull().default(""), misconceptions: jsonb("misconceptions").$type<string[]>().notNull().default([]), createdAt: created(), updatedAt: updated(),
}, (t) => [uniqueIndex("teaching_summary_session_uq").on(t.sessionId)]);
export const moderationEvents = pgTable(
  "moderation_events",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    channel: text("channel").notNull(),
    sourceId: uuid("source_id"),
    content: text("content").notNull(),
    category: text("category").notNull().default("other"),
    severity: text("severity").notNull().default("medium"),
    detector: text("detector").notNull().default(""),
    reason: text("reason").notNull().default(""),
    warningNumber: integer("warning_number").notNull().default(1),
    action: text("action").notNull().default("warning"),
    reviewStatus: text("review_status").notNull().default("pending"),
    ip: text("ip").notNull().default(""),
    userAgent: text("user_agent").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    reviewedBy: uuid("reviewed_by").references(() => users.userId, { onDelete: "set null" }),
    reviewedAt: timestamp("reviewed_at", { withTimezone: true }),
    reviewNote: text("review_note").notNull().default(""),
    createdAt: created(),
  },
  (t) => [index("moderation_user_idx").on(t.userId, t.createdAt), index("moderation_status_idx").on(t.reviewStatus, t.createdAt), index("moderation_channel_idx").on(t.channel, t.createdAt)],
);

export const faqEntries = pgTable(
  "faq_entries",
  {
    id: id(),
    slug: text("slug").notNull(),
    category: text("category").notNull().default("general"),
    question: text("question").notNull(),
    answer: text("answer").notNull(),
    relatedCodes: jsonb("related_codes").$type<string[]>().notNull().default([]),
    sortOrder: integer("sort_order").notNull().default(0),
    published: boolean("published").notNull().default(true),
    helpfulCount: integer("helpful_count").notNull().default(0),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("faq_slug_uq").on(t.slug), index("faq_cat_idx").on(t.category, t.sortOrder)],
);

export const legalDocuments = pgTable("legal_documents", {
  slug: text("slug").primaryKey(), // privacy | terms
  title: text("title").notNull(),
  version: text("version").notNull().default("1.0"),
  body: text("body").notNull(),
  effectiveAt: timestamp("effective_at", { withTimezone: true }).notNull().defaultNow(),
  updatedAt: updated(),
});

export const legalConsents = pgTable(
  "legal_consents",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    documentSlug: text("document_slug").notNull(),
    documentVersion: text("document_version").notNull(),
    consentType: text("consent_type").notNull().default("accept"),
    agreedAt: timestamp("agreed_at", { withTimezone: true }).notNull().defaultNow(),
    ip: text("ip").notNull().default(""),
    userAgent: text("user_agent").notNull().default(""),
  },
  (t) => [index("legal_consent_user_idx").on(t.userId, t.documentSlug, t.agreedAt), index("legal_consent_version_idx").on(t.documentSlug, t.documentVersion)],
);


/* -------------------------------------------------- AUDIT / EDUCATION CONTENT */
export const auditLogs = pgTable(
  "audit_logs",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    occurredAt: timestamp("occurred_at", { withTimezone: true }).notNull().defaultNow(),
    eventType: text("event_type").notNull(),
    module: text("module").notNull(),
    action: text("action").notNull(),
    resourceId: text("resource_id").notNull().default(""),
    outcome: text("outcome").notNull().default("success"),
    errorCategory: text("error_category").notNull().default(""),
    correlationId: text("correlation_id").notNull(),
    ip: text("ip").notNull().default(""),
    userAgent: text("user_agent").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, string | number | boolean | null>>().notNull().default({}),
  },
  (t) => [
    index("audit_user_time_idx").on(t.userId, t.occurredAt),
    index("audit_time_idx").on(t.occurredAt),
    index("audit_event_idx").on(t.eventType, t.occurredAt),
    index("audit_module_idx").on(t.module, t.occurredAt),
    index("audit_outcome_idx").on(t.outcome, t.occurredAt),
    index("audit_resource_idx").on(t.resourceId),
    uniqueIndex("audit_correlation_idx").on(t.correlationId),
  ],
);

export const educationStages = pgTable("education_stages", {
  id: id(),
  key: text("key").notNull(),
  name: text("name").notNull(),
  sortOrder: integer("sort_order").notNull().default(0),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
  updatedAt: updated(),
}, (t) => [uniqueIndex("education_stage_key_uq").on(t.key), index("education_stage_sort_idx").on(t.enabled, t.sortOrder)]);

export const educationSchools = pgTable("education_schools", {
  id: id(),
  name: text("name").notNull(),
  stageId: uuid("stage_id").references(() => educationStages.id, { onDelete: "set null" }),
  sortOrder: integer("sort_order").notNull().default(0),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
  updatedAt: updated(),
}, (t) => [index("education_school_stage_idx").on(t.stageId, t.enabled, t.sortOrder)]);

export const educationGrades = pgTable("education_grades", {
  id: id(),
  name: text("name").notNull(),
  stageId: uuid("stage_id").references(() => educationStages.id, { onDelete: "cascade" }),
  sortOrder: integer("sort_order").notNull().default(0),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
}, (t) => [index("education_grade_stage_idx").on(t.stageId, t.enabled, t.sortOrder)]);

export const educationSubjects = pgTable("education_subjects", {
  id: id(),
  name: text("name").notNull(),
  stageId: uuid("stage_id").references(() => educationStages.id, { onDelete: "set null" }),
  sortOrder: integer("sort_order").notNull().default(0),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
}, (t) => [index("education_subject_stage_idx").on(t.stageId, t.enabled, t.sortOrder)]);

export const textbookEditions = pgTable("textbook_editions", {
  id: id(),
  stageId: uuid("stage_id").references(() => educationStages.id, { onDelete: "set null" }),
  schoolId: uuid("school_id").references(() => educationSchools.id, { onDelete: "set null" }),
  gradeId: uuid("grade_id").references(() => educationGrades.id, { onDelete: "set null" }),
  subjectId: uuid("subject_id").references(() => educationSubjects.id, { onDelete: "set null" }),
  publisher: text("publisher").notNull(),
  version: text("version").notNull().default(""),
  volume: text("volume").notNull().default(""),
  coverObjectId: uuid("cover_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
  coverUrl: text("cover_url").notNull().default("/brand/studynova-logo-square.png"),
  description: text("description").notNull().default(""),
  isbn: text("isbn").notNull().default(""),
  metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
  ocrStatus: text("ocr_status").notNull().default("not_started"),
  enabled: boolean("enabled").notNull().default(true),
  sortOrder: integer("sort_order").notNull().default(0),
  createdAt: created(),
  updatedAt: updated(),
}, (t) => [index("textbook_scope_idx").on(t.stageId, t.schoolId, t.gradeId, t.subjectId), index("textbook_enabled_idx").on(t.enabled, t.sortOrder)]);

export const textbookLessons = pgTable("textbook_lessons", {
  id: id(),
  editionId: uuid("edition_id").notNull().references(() => textbookEditions.id, { onDelete: "cascade" }),
  title: text("title").notNull(),
  description: text("description").notNull().default(""),
  sortOrder: integer("sort_order").notNull().default(0),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
  updatedAt: updated(),
}, (t) => [index("textbook_lesson_edition_idx").on(t.editionId, t.enabled, t.sortOrder)]);

export const textbookContents = pgTable("textbook_contents", {
  id: id(),
  lessonId: uuid("lesson_id").notNull().references(() => textbookLessons.id, { onDelete: "cascade" }),
  type: text("type").notNull(),
  title: text("title").notNull(),
  body: text("body").notNull().default(""),
  metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
  sortOrder: integer("sort_order").notNull().default(0),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
  updatedAt: updated(),
}, (t) => [index("textbook_content_lesson_idx").on(t.lessonId, t.enabled, t.sortOrder), index("textbook_content_type_idx").on(t.type)]);

/* --------------------------------------------------------- VIDEO LEARNING */
export const learningVideos = pgTable("learning_videos", {
  id: id(),
  title: text("title").notNull(),
  description: text("description").notNull().default(""),
  subject: text("subject").notNull().default("英文"),
  chapter: text("chapter").notNull().default(""),
  coverObjectId: uuid("cover_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
  videoObjectId: uuid("video_object_id").references(() => storageObjects.id, { onDelete: "set null" }),
  status: text("status").notNull().default("draft"),
  proOnly: boolean("pro_only").notNull().default(true),
  publishedAt: timestamp("published_at", { withTimezone: true }),
  createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
  createdAt: created(),
  updatedAt: updated(),
}, (t) => [index("learning_videos_status_idx").on(t.status, t.publishedAt), index("learning_videos_subject_idx").on(t.subject, t.chapter)]);

export const learningVideoTrialCodes = pgTable("learning_video_trial_codes", {
  id: id(), videoId: uuid("video_id").notNull().references(() => learningVideos.id, { onDelete: "cascade" }),
  codeHash: text("code_hash").notNull(), codeLast4: text("code_last4").notNull(),
  expiresAt: timestamp("expires_at", { withTimezone: true }), maxUses: integer("max_uses").notNull().default(1),
  usedCount: integer("used_count").notNull().default(0), enabled: boolean("enabled").notNull().default(true),
  createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }), createdAt: created(),
}, (t) => [uniqueIndex("learning_video_trial_code_hash_uq").on(t.codeHash), index("learning_video_trial_code_video_idx").on(t.videoId, t.enabled)]);

export const learningVideoRedemptions = pgTable("learning_video_redemptions", {
  id: id(), codeId: uuid("code_id").notNull().references(() => learningVideoTrialCodes.id, { onDelete: "cascade" }),
  videoId: uuid("video_id").notNull().references(() => learningVideos.id, { onDelete: "cascade" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), redeemedAt: created(),
}, (t) => [uniqueIndex("learning_video_redemption_user_video_uq").on(t.userId, t.videoId), index("learning_video_redemption_code_idx").on(t.codeId, t.redeemedAt)]);

export const learningVideoAuthorizations = pgTable("learning_video_authorizations", {
  id: id(), videoId: uuid("video_id").notNull().references(() => learningVideos.id, { onDelete: "cascade" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), source: text("source").notNull(), lastAuthorizedAt: timestamp("last_authorized_at", { withTimezone: true }).notNull().defaultNow(), createdAt: created(),
}, (t) => [uniqueIndex("learning_video_authorization_user_video_uq").on(t.userId, t.videoId), index("learning_video_authorization_user_idx").on(t.userId, t.lastAuthorizedAt)]);

export const learningVideoWatchLogs = pgTable("learning_video_watch_logs", {
  id: id(), videoId: uuid("video_id").notNull().references(() => learningVideos.id, { onDelete: "cascade" }), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), startedAt: created(), lastHeartbeatAt: timestamp("last_heartbeat_at", { withTimezone: true }).notNull().defaultNow(), watchedSeconds: integer("watched_seconds").notNull().default(0), completed: boolean("completed").notNull().default(false),
}, (t) => [index("learning_video_watch_user_idx").on(t.userId, t.startedAt), index("learning_video_watch_video_idx").on(t.videoId, t.startedAt)]);

export const contentThemes = pgTable("content_themes", {
  id: id(),
  key: text("key").notNull(),
  name: text("name").notNull(),
  tokens: jsonb("tokens").$type<Record<string, string>>().notNull().default({}),
  enabled: boolean("enabled").notNull().default(true),
  createdAt: created(),
}, (t) => [uniqueIndex("content_theme_key_uq").on(t.key)]);


/* ----------------------------------------------- COMMUNICATION AUDIT */
export const linkGenerationLogs = pgTable(
  "link_generation_logs",
  {
    id: id(),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    kind: text("kind").notNull(),
    targetType: text("target_type").notNull().default("user"),
    targetId: uuid("target_id"),
    recipient: text("recipient").notNull().default(""),
    url: text("url").notNull(),
    code: text("code").notNull().default(""),
    value: integer("value"),
    expiresAt: timestamp("expires_at", { withTimezone: true }),
    reason: text("reason").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [index("link_logs_created_idx").on(t.createdAt), index("link_logs_kind_idx").on(t.kind)],
);

export const emailMessageLogs = pgTable(
  "email_message_logs",
  {
    id: id(),
    actorId: uuid("actor_id").references(() => users.userId, { onDelete: "set null" }),
    recipient: text("recipient").notNull(),
    displayName: text("display_name").notNull().default(""),
    kind: text("kind").notNull().default("system"),
    subject: text("subject").notNull(),
    textBody: text("text_body").notNull().default(""),
    htmlBody: text("html_body").notNull().default(""),
    status: text("status").notNull().default("pending"),
    providerMessageId: text("provider_message_id").notNull().default(""),
    error: text("error").notNull().default(""),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
    sentAt: timestamp("sent_at", { withTimezone: true }),
  },
  (t) => [index("email_logs_created_idx").on(t.createdAt), index("email_logs_recipient_idx").on(t.recipient)],
);


export const challengeQuestionHistory = pgTable(
  "challenge_question_history",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    challengeId: uuid("challenge_id").notNull().references(() => challenges.id, { onDelete: "cascade" }),
    questionFingerprint: text("question_fingerprint").notNull(),
    appearedDate: text("appeared_date").notNull().default("1970-01-01"),
    options: jsonb("options").$type<string[]>().notNull().default([]),
    createdAt: created(),
  },
  (t) => [uniqueIndex("challenge_history_question_daily_uq").on(t.userId, t.appearedDate, t.questionFingerprint), index("challenge_history_user_idx").on(t.userId, t.appearedDate, t.createdAt)],
);


export const challengeAnswers = pgTable(
  "challenge_answers",
  {
    id: id(),
    challengeId: uuid("challenge_id").notNull().references(() => challenges.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    questionIndex: integer("question_index").notNull(),
    correct: boolean("correct").notNull().default(false),
    pointsAwarded: integer("points_awarded").notNull().default(0),
    response: text("response").notNull().default(""),
    answeredAt: timestamp("answered_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("challenge_answer_once_uq").on(t.challengeId, t.userId, t.questionIndex), index("challenge_answers_question_idx").on(t.challengeId, t.questionIndex, t.answeredAt)],
);

export const challengeSettlements = pgTable(
  "challenge_settlements",
  {
    id: id(),
    challengeId: uuid("challenge_id").notNull().references(() => challenges.id, { onDelete: "cascade" }),
    winnerId: uuid("winner_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    loserId: uuid("loser_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    amount: integer("amount").notNull(),
    winnerPoints: integer("winner_points").notNull().default(0),
    loserPoints: integer("loser_points").notNull().default(0),
    createdAt: created(),
  },
  (t) => [uniqueIndex("challenge_settlement_once_uq").on(t.challengeId)],
);

/* ----------------------------------------------------------- ONLINE PK */

/** Online PK domain: volatile match state is kept separate from async challenges. */
export const pkRooms = pgTable(
  "pk_rooms",
  {
    id: id(),
    // The reverse FK is added by the migration after both tables exist.
    matchId: uuid("match_id"),
    roomCode: text("room_code").notNull(),
    shareToken: text("share_token").notNull(),
    name: text("name").notNull(),
    visibility: text("visibility").notNull().default("public"),
    passwordHash: text("password_hash").notNull().default(""),
    maxPlayers: integer("max_players").notNull().default(2),
    mode: text("mode").notNull().default("1v1"),
    teamMode: text("team_mode").notNull().default("solo"),
    allowLateJoin: boolean("allow_late_join").notNull().default(false),
    allowSpectators: boolean("allow_spectators").notNull().default(false),
    showRanking: boolean("show_ranking").notNull().default(true),
    hostId: uuid("host_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("waiting"),
    startsAt: timestamp("starts_at", { withTimezone: true }),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_rooms_code_uq").on(t.roomCode), uniqueIndex("pk_rooms_share_uq").on(t.shareToken), index("pk_rooms_status_idx").on(t.status, t.createdAt), index("pk_rooms_host_idx").on(t.hostId)],
);

export const pkMatches = pgTable(
  "pk_matches",
  {
    id: id(),
    roomId: uuid("room_id").references(() => pkRooms.id, { onDelete: "set null" }),
    ownerId: uuid("owner_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    status: text("status").notNull().default("waiting"),
    mode: text("mode").notNull().default("1v1"),
    teamMode: text("team_mode").notNull().default("solo"),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "restrict" }),
    sourceType: text("source_type").notNull().default("bank"), // bank | vocabulary | folder | material
    sourceId: uuid("source_id"),
    subject: text("subject").notNull().default("英文"),
    grade: text("grade").notNull().default(""),
    unit: text("unit").notNull().default(""),
    difficulty: text("difficulty").notNull().default("normal"),
    questionCount: integer("question_count").notNull().default(10),
    questionTimeSec: integer("question_time_sec").notNull().default(30),
    currentQuestion: integer("current_question").notNull().default(0),
    allowLateJoin: boolean("allow_late_join").notNull().default(false),
    allowSpectators: boolean("allow_spectators").notNull().default(false),
    showRanking: boolean("show_ranking").notNull().default(true),
    startsAt: timestamp("starts_at", { withTimezone: true }),
    endsAt: timestamp("ends_at", { withTimezone: true }),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
    eventSeq: integer("event_seq").notNull().default(0),
    rewardNova: integer("reward_nova").notNull().default(20),
    rewardXp: integer("reward_xp").notNull().default(40),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("pk_matches_status_idx").on(t.status, t.createdAt), index("pk_matches_owner_idx").on(t.ownerId, t.createdAt), index("pk_matches_live_idx").on(t.status, t.startsAt), index("pk_matches_source_idx").on(t.sourceType, t.sourceId)],
);

export const pkBotProfiles = pgTable(
  "pk_bot_profiles",
  {
    id: id(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    botKey: text("bot_key").notNull(),
    displayName: text("display_name").notNull(),
    avatarUrl: text("avatar_url").notNull().default(""),
    avatarSeed: text("avatar_seed").notNull().default("nova-bot"),
    personality: text("personality").notNull().default("friendly"),
    gradeLevels: jsonb("grade_levels").$type<string[]>().notNull().default([]),
    subjectPreferences: jsonb("subject_preferences").$type<string[]>().notNull().default([]),
    difficulty: text("difficulty").notNull().default("normal"),
    accuracy: real("accuracy").notNull().default(0.72),
    responseMinMs: integer("response_min_ms").notNull().default(850),
    responseMaxMs: integer("response_max_ms").notNull().default(3200),
    questionPreferences: jsonb("question_preferences").$type<Record<string, unknown>>().notNull().default({}),
    winRate: real("win_rate").notNull().default(0),
    botLevel: integer("bot_level").notNull().default(1),
    botXp: integer("bot_xp").notNull().default(0),
    enabled: boolean("enabled").notNull().default(true),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_bot_profiles_key_uq").on(t.botKey), uniqueIndex("pk_bot_profiles_user_uq").on(t.userId), index("pk_bot_profiles_active_idx").on(t.enabled, t.difficulty)],
);

export const pkTeams = pgTable(
  "pk_teams",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    name: text("name").notNull(),
    color: text("color").notNull().default("#37d3ff"),
    score: integer("score").notNull().default(0),
    rank: integer("rank"),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_teams_match_name_uq").on(t.matchId, t.name), index("pk_teams_match_idx").on(t.matchId)],
);

export const pkMatchPlayers = pgTable(
  "pk_match_players",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "cascade" }),
    botProfileId: uuid("bot_profile_id").references(() => pkBotProfiles.id, { onDelete: "set null" }),
    teamId: uuid("team_id").references(() => pkTeams.id, { onDelete: "set null" }),
    role: text("role").notNull().default("player"),
    connectionState: text("connection_state").notNull().default("connected"),
    reconnectTokenHash: text("reconnect_token_hash"),
    reconnectExpiresAt: timestamp("reconnect_expires_at", { withTimezone: true }),
    optionOrders: jsonb("option_orders").$type<Record<string, string[]>>().notNull().default({}),
    score: integer("score").notNull().default(0),
    combo: integer("combo").notNull().default(0),
    maxCombo: integer("max_combo").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    answeredCount: integer("answered_count").notNull().default(0),
    totalResponseMs: integer("total_response_ms").notNull().default(0),
    fastestResponseMs: integer("fastest_response_ms"),
    rank: integer("rank"),
    joinedAt: created(),
    lastHeartbeatAt: timestamp("last_heartbeat_at", { withTimezone: true }).notNull().defaultNow(),
    currentQuestionStartedAt: timestamp("current_question_started_at", { withTimezone: true }),
    finishedAt: timestamp("finished_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("pk_match_players_uq").on(t.matchId, t.userId, t.role), uniqueIndex("pk_match_players_bot_profile_uq").on(t.matchId, t.botProfileId).where(sql`${t.botProfileId} IS NOT NULL`), index("pk_match_players_match_idx").on(t.matchId, t.score), index("pk_match_players_presence_idx").on(t.userId, t.connectionState)],
);

export const pkBotSessions = pgTable(
  "pk_bot_sessions",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    playerId: uuid("player_id").notNull().references(() => pkMatchPlayers.id, { onDelete: "cascade" }),
    botProfileId: uuid("bot_profile_id").notNull().references(() => pkBotProfiles.id, { onDelete: "cascade" }),
    state: text("state").notNull().default("active"), // active | finished | cancelled
    lastQuestionIndex: integer("last_question_index").notNull().default(-1),
    lastActionAt: timestamp("last_action_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_bot_sessions_match_profile_uq").on(t.matchId, t.botProfileId), uniqueIndex("pk_bot_sessions_player_uq").on(t.playerId), index("pk_bot_sessions_state_idx").on(t.state, t.updatedAt)],
);

export const pkBotJobs = pgTable(
  "pk_bot_jobs",
  {
    id: id(),
    sessionId: uuid("session_id").notNull().references(() => pkBotSessions.id, { onDelete: "cascade" }),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    questionIndex: integer("question_index").notNull(),
    questionId: uuid("question_id"),
    status: text("status").notNull().default("queued"), // queued | running | completed | failed | cancelled
    availableAt: timestamp("available_at", { withTimezone: true }).notNull().defaultNow(),
    attempts: integer("attempts").notNull().default(0),
    idempotencyKey: text("idempotency_key").notNull(),
    errorMessage: text("error_message").notNull().default(""),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("pk_bot_jobs_idem_uq").on(t.idempotencyKey), index("pk_bot_jobs_due_idx").on(t.status, t.availableAt), index("pk_bot_jobs_match_idx").on(t.matchId, t.questionIndex)],
);

export const pkMatchQuestions = pgTable(
  "pk_match_questions",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    sourceQuestionId: uuid("source_question_id").references(() => questions.id, { onDelete: "set null" }),
    orderIndex: integer("order_index").notNull(),
    type: text("type").notNull().default("single"),
    stem: text("stem").notNull(),
    canonicalOptions: jsonb("canonical_options").$type<string[]>().notNull().default([]),
    canonicalAnswer: text("canonical_answer").notNull(),
    explanation: text("explanation").notNull().default(""),
    sourceLabel: text("source_label").notNull().default(""),
    unit: text("unit").notNull().default(""),
    fingerprint: text("fingerprint").notNull(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_match_questions_order_uq").on(t.matchId, t.orderIndex), uniqueIndex("pk_match_questions_fingerprint_uq").on(t.matchId, t.fingerprint), index("pk_match_questions_match_idx").on(t.matchId, t.orderIndex)],
);

export const pkPlayerAnswers = pgTable(
  "pk_player_answers",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    playerId: uuid("player_id").references(() => pkMatchPlayers.id, { onDelete: "cascade" }),
    questionId: uuid("question_id").notNull().references(() => pkMatchQuestions.id, { onDelete: "cascade" }),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "cascade" }),
    selectedOption: text("selected_option").notNull(),
    responseMs: integer("response_ms").notNull().default(0),
    isCorrect: boolean("is_correct").notNull().default(false),
    scoreAwarded: integer("score_awarded").notNull().default(0),
    comboAfter: integer("combo_after").notNull().default(0),
    idempotencyKey: text("idempotency_key").notNull(),
    answeredAt: timestamp("answered_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("pk_player_answers_once_uq").on(t.matchId, t.questionId, t.userId), uniqueIndex("pk_player_answers_player_once_uq").on(t.matchId, t.questionId, t.playerId).where(sql`${t.playerId} IS NOT NULL`), uniqueIndex("pk_player_answers_idem_uq").on(t.idempotencyKey), index("pk_player_answers_match_idx").on(t.matchId, t.answeredAt)],
);

export const pkMatchScores = pgTable(
  "pk_match_scores",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    score: integer("score").notNull().default(0),
    rank: integer("rank").notNull().default(0),
    combo: integer("combo").notNull().default(0),
    correctCount: integer("correct_count").notNull().default(0),
    answeredCount: integer("answered_count").notNull().default(0),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_match_scores_uq").on(t.matchId, t.userId), index("pk_match_scores_rank_idx").on(t.matchId, t.rank)],
);

export const pkMatchEvents = pgTable(
  "pk_match_events",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    sequence: integer("sequence").notNull(),
    eventType: text("event_type").notNull(),
    userId: uuid("user_id").references(() => users.userId, { onDelete: "set null" }),
    payload: jsonb("payload").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_match_events_seq_uq").on(t.matchId, t.sequence), index("pk_match_events_match_idx").on(t.matchId, t.createdAt)],
);

export const pkMatchmakingQueue = pgTable(
  "pk_matchmaking_queue",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    matchType: text("match_type").notNull().default("1v1"),
    subject: text("subject").notNull().default("英文"),
    grade: text("grade").notNull().default(""),
    unit: text("unit").notNull().default(""),
    difficulty: text("difficulty").notNull().default("normal"),
    rating: integer("rating").notNull().default(1000),
    questionCount: integer("question_count").notNull().default(10),
    questionTimeSec: integer("question_time_sec").notNull().default(30),
    questionBankId: uuid("question_bank_id").references(() => questionBanks.id, { onDelete: "restrict" }),
    matchId: uuid("match_id").references(() => pkMatches.id, { onDelete: "set null" }),
    idempotencyKey: text("idempotency_key").notNull().default(sql`gen_random_uuid()::text`),
    status: text("status").notNull().default("waiting"),
    options: jsonb("options").$type<Record<string, unknown>>().notNull().default({}),
    joinedAt: timestamp("joined_at", { withTimezone: true }).notNull().defaultNow(),
    lastHeartbeatAt: timestamp("last_heartbeat_at", { withTimezone: true }).notNull().defaultNow(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  },
  (t) => [uniqueIndex("pk_matchmaking_user_active_uq").on(t.userId).where(sql`${t.status} IN ('waiting', 'matching')`), uniqueIndex("pk_matchmaking_idempotency_uq").on(t.userId, t.idempotencyKey), index("pk_matchmaking_waiting_idx").on(t.status, t.matchType, t.subject, t.difficulty, t.joinedAt), index("pk_matchmaking_match_idx").on(t.matchId)],
);

export const pkPlayerRatings = pgTable(
  "pk_player_ratings",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    rating: integer("rating").notNull().default(1000),
    realMatches: integer("real_matches").notNull().default(0),
    realWins: integer("real_wins").notNull().default(0),
    realDraws: integer("real_draws").notNull().default(0),
    realLosses: integer("real_losses").notNull().default(0),
    updatedAt: updated(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("pk_player_ratings_user_uq").on(t.userId), index("pk_player_ratings_rank_idx").on(t.rating, t.updatedAt)],
);

export const pkPresence = pgTable(
  "pk_presence",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    sessionKey: text("session_key").notNull(),
    state: text("state").notNull().default("online"),
    lastHeartbeatAt: timestamp("last_heartbeat_at", { withTimezone: true }).notNull().defaultNow(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    currentMatchId: uuid("current_match_id").references(() => pkMatches.id, { onDelete: "set null" }),
    currentRoomId: uuid("current_room_id").references(() => pkRooms.id, { onDelete: "set null" }),
    metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("pk_presence_user_session_uq").on(t.userId, t.sessionKey), index("pk_presence_expiry_idx").on(t.expiresAt), index("pk_presence_match_idx").on(t.currentMatchId, t.state)],
);

export const pkActivities = pgTable(
  "pk_activities",
  {
    id: id(),
    name: text("name").notNull(),
    cover: text("cover").notNull().default("⚔️"),
    subject: text("subject").notNull().default("英文"),
    scope: text("scope").notNull().default(""),
    description: text("description").notNull().default(""),
    startsAt: timestamp("starts_at", { withTimezone: true }).notNull(),
    endsAt: timestamp("ends_at", { withTimezone: true }).notNull(),
    questionCount: integer("question_count").notNull().default(10),
    difficulty: text("difficulty").notNull().default("normal"),
    eligibility: jsonb("eligibility").$type<Record<string, unknown>>().notNull().default({}),
    rewardNova: integer("reward_nova").notNull().default(50),
    rewardXp: integer("reward_xp").notNull().default(100),
    status: text("status").notNull().default("draft"),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("pk_activities_status_idx").on(t.status, t.startsAt, t.endsAt)],
);

export const pkActivityParticipants = pgTable(
  "pk_activity_participants",
  {
    id: id(),
    activityId: uuid("activity_id").notNull().references(() => pkActivities.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    progress: integer("progress").notNull().default(0),
    score: integer("score").notNull().default(0),
    rank: integer("rank"),
    joinedAt: created(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("pk_activity_participants_uq").on(t.activityId, t.userId), index("pk_activity_participants_rank_idx").on(t.activityId, t.rank)],
);

export const pkRewards = pgTable(
  "pk_rewards",
  {
    id: id(),
    matchId: uuid("match_id").notNull().references(() => pkMatches.id, { onDelete: "cascade" }),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    nova: integer("nova").notNull().default(0),
    xp: integer("xp").notNull().default(0),
    wrongQuestionCount: integer("wrong_question_count").notNull().default(0),
    vocabularyAdded: integer("vocabulary_added").notNull().default(0),
    idempotencyKey: text("idempotency_key").notNull(),
    grantedAt: timestamp("granted_at", { withTimezone: true }).notNull().defaultNow(),
  },
  (t) => [uniqueIndex("pk_rewards_match_user_uq").on(t.matchId, t.userId), uniqueIndex("pk_rewards_idem_uq").on(t.idempotencyKey)],
);

export const pkAuditLogs = pgTable(
  "pk_audit_logs",
  {
    id: id(),
    adminUserId: uuid("admin_user_id").notNull().references(() => users.userId, { onDelete: "restrict" }),
    matchId: uuid("match_id").references(() => pkMatches.id, { onDelete: "set null" }),
    targetUserId: uuid("target_user_id").references(() => users.userId, { onDelete: "set null" }),
    action: text("action").notNull(),
    reason: text("reason").notNull().default(""),
    before: jsonb("before").$type<Record<string, unknown> | null>(),
    after: jsonb("after").$type<Record<string, unknown> | null>(),
    createdAt: created(),
  },
  (t) => [index("pk_audit_logs_match_idx").on(t.matchId, t.createdAt), index("pk_audit_logs_admin_idx").on(t.adminUserId, t.createdAt)],
);

/* -------------------------------------------------------- PRODUCT EXTENSIONS */

export const examModePolicies = pgTable(
  "exam_mode_policies",
  {
    id: id(),
    mode: text("mode").notNull(), // general | junior_exam | senior_midterm | gsat | tech_exam | custom
    label: text("label").notNull(),
    educationLevel: text("education_level").notNull().default(""),
    description: text("description").notNull().default(""),
    rules: jsonb("rules").$type<Record<string, unknown>>().notNull().default({}),
    enabled: boolean("enabled").notNull().default(true),
    updatedBy: uuid("updated_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("exam_mode_policy_mode_uq").on(t.mode), index("exam_mode_policy_enabled_idx").on(t.enabled)],
);

export const examModeSelections = pgTable(
  "exam_mode_selections",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    examId: uuid("exam_id").references(() => exams.id, { onDelete: "cascade" }),
    mode: text("mode").notNull(),
    subject: text("subject").notNull().default(""),
    scope: text("scope").notNull().default(""),
    settings: jsonb("settings").$type<Record<string, unknown>>().notNull().default({}),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("exam_mode_selection_user_idx").on(t.userId, t.updatedAt), index("exam_mode_selection_exam_idx").on(t.examId)],
);

export const learningPackages = pgTable(
  "learning_packages",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    materialId: uuid("material_id").notNull().references(() => studyMaterials.id, { onDelete: "cascade" }),
    selectedSteps: jsonb("selected_steps").$type<string[]>().notNull().default([]),
    status: text("status").notNull().default("queued"), // queued | processing | completed | partial | failed
    progress: integer("progress").notNull().default(0),
    currentStep: text("current_step").notNull().default(""),
    results: jsonb("results").$type<Record<string, unknown>>().notNull().default({}),
    errors: jsonb("errors").$type<Record<string, string>>().notNull().default({}),
    createdAt: created(),
    updatedAt: updated(),
    completedAt: timestamp("completed_at", { withTimezone: true }),
  },
  (t) => [index("learning_packages_user_idx").on(t.userId, t.createdAt), index("learning_packages_material_idx").on(t.materialId)],
);

export const aiContentReports = pgTable(
  "ai_content_reports",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    feature: text("feature").notNull(),
    contentType: text("content_type").notNull(),
    contentId: uuid("content_id"),
    reason: text("reason").notNull(),
    details: text("details").notNull().default(""),
    snapshot: jsonb("snapshot").$type<Record<string, unknown>>().notNull().default({}),
    status: text("status").notNull().default("pending"), // pending | confirmed | fixed | ignored
    adminNote: text("admin_note").notNull().default(""),
    resolvedBy: uuid("resolved_by").references(() => users.userId, { onDelete: "set null" }),
    resolvedAt: timestamp("resolved_at", { withTimezone: true }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("ai_content_reports_status_idx").on(t.status, t.createdAt), index("ai_content_reports_user_idx").on(t.userId, t.createdAt)],
);

export const aiProactiveAlerts = pgTable(
  "ai_proactive_alerts",
  {
    id: id(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    alertType: text("alert_type").notNull(),
    title: text("title").notNull(),
    body: text("body").notNull(),
    evidence: jsonb("evidence").$type<Record<string, unknown>>().notNull().default({}),
    action: jsonb("action").$type<Record<string, unknown>>().notNull().default({}),
    readAt: timestamp("read_at", { withTimezone: true }),
    dismissedAt: timestamp("dismissed_at", { withTimezone: true }),
    createdAt: created(),
  },
  (t) => [index("ai_proactive_alerts_user_idx").on(t.userId, t.createdAt), index("ai_proactive_alerts_unread_idx").on(t.userId, t.readAt)],
);

export const adminFeatureCustomizations = pgTable(
  "admin_feature_customizations",
  {
    id: id(),
    feature: text("feature").notNull(),
    label: text("label").notNull().default(""),
    enabled: boolean("enabled").notNull().default(true),
    allowedRoles: jsonb("allowed_roles").$type<string[]>().notNull().default(["student"]),
    config: jsonb("config").$type<Record<string, unknown>>().notNull().default({}),
    updatedBy: uuid("updated_by").references(() => users.userId, { onDelete: "set null" }),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("admin_feature_customization_feature_uq").on(t.feature)],
);


/* -------------------------------------------------------- EXAM HUB */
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

/* ---------------------------------------------- EXAM PREP CENTER */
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

/* ------------------------------------------ EXAM PREP MULTIPLAYER ROOMS */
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

/* ------------------------------------------------ DAILY KNOWLEDGE */
export const customizationCategories = pgTable(
  "customization_categories",
  {
    id: id(),
    slug: text("slug").notNull(),
    name: text("name").notNull(),
    description: text("description").notNull().default(""),
    icon: text("icon").notNull().default("spark"),
    routePath: text("route_path").notNull().default(""),
    componentKey: text("component_key").notNull().default("page"),
    enabled: boolean("enabled").notNull().default(true),
    sortOrder: integer("sort_order").notNull().default(0),
    status: text("status").notNull().default("draft"),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [uniqueIndex("customization_category_slug_uq").on(t.slug), index("customization_category_order_idx").on(t.enabled, t.sortOrder)],
);
export const customizationVersions = pgTable(
  "customization_versions",
  {
    id: id(),
    categoryId: uuid("category_id").notNull().references(() => customizationCategories.id, { onDelete: "cascade" }),
    versionNo: integer("version_no").notNull(),
    status: text("status").notNull().default("draft"),
    tokens: jsonb("tokens").$type<Record<string, string>>().notNull().default({}),
    responsive: jsonb("responsive").$type<Record<string, unknown>>().notNull().default({}),
    changeNote: text("change_note").notNull().default(""),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    createdAt: created(),
    publishedAt: timestamp("published_at", { withTimezone: true }),
  },
  (t) => [uniqueIndex("customization_version_no_uq").on(t.categoryId, t.versionNo), index("customization_version_category_idx").on(t.categoryId, t.versionNo)],
);


/* ----------------------------------------------------- SUBJECT LEARNING / CHEMISTRY MVP */

export const chemistryTopics = pgTable("chemistry_topics", {
  id: id(), subject: text("subject").notNull().default("CHEMISTRY"), slug: text("slug").notNull(), title: text("title").notNull(), description: text("description").notNull().default(""), sortOrder: integer("sort_order").notNull().default(0), status: text("status").notNull().default("published"), createdAt: created(), updatedAt: updated(),
}, (t) => [uniqueIndex("chemistry_topics_slug_uq").on(t.subject, t.slug), index("chemistry_topics_status_idx").on(t.subject, t.status, t.sortOrder)]);

export const chemistryConcepts = pgTable("chemistry_concepts", {
  id: id(), topicId: uuid("topic_id").notNull().references(() => chemistryTopics.id, { onDelete: "cascade" }), subject: text("subject").notNull().default("CHEMISTRY"), slug: text("slug").notNull(), title: text("title").notNull(), description: text("description").notNull().default(""), level: integer("level").notNull().default(1), masteryThreshold: integer("mastery_threshold").notNull().default(70), sortOrder: integer("sort_order").notNull().default(0), status: text("status").notNull().default("published"), metadata: jsonb("metadata").$type<Record<string, unknown>>().notNull().default({}), createdAt: created(), updatedAt: updated(),
}, (t) => [uniqueIndex("chemistry_concepts_slug_uq").on(t.subject, t.slug), index("chemistry_concepts_topic_idx").on(t.topicId, t.sortOrder)]);

export const chemistryPrerequisites = pgTable("chemistry_prerequisites", {
  id: id(), prerequisiteConceptId: uuid("prerequisite_concept_id").notNull().references(() => chemistryConcepts.id, { onDelete: "cascade" }), conceptId: uuid("concept_id").notNull().references(() => chemistryConcepts.id, { onDelete: "cascade" }), weight: real("weight").notNull().default(1), createdAt: created(),
}, (t) => [uniqueIndex("chemistry_prerequisites_uq").on(t.prerequisiteConceptId, t.conceptId), index("chemistry_prerequisites_concept_idx").on(t.conceptId)]);

export const chemistryLessons = pgTable("chemistry_lessons", {
  id: id(), conceptId: uuid("concept_id").notNull().references(() => chemistryConcepts.id, { onDelete: "cascade" }), title: text("title").notNull(), subtitle: text("subtitle").notNull().default(""), level: integer("level").notNull().default(0), estimatedMinutes: integer("estimated_minutes").notNull().default(5), sortOrder: integer("sort_order").notNull().default(0), status: text("status").notNull().default("published"), createdAt: created(), updatedAt: updated(),
}, (t) => [index("chemistry_lessons_concept_idx").on(t.conceptId, t.level, t.sortOrder)]);

export const chemistryLessonSteps = pgTable("chemistry_lesson_steps", {
  id: id(), lessonId: uuid("lesson_id").notNull().references(() => chemistryLessons.id, { onDelete: "cascade" }), stepType: text("step_type").notNull().default("explain"), title: text("title").notNull(), body: text("body").notNull(), orderIndex: integer("order_index").notNull().default(0), source: jsonb("source").$type<Record<string, string> | null>(), createdAt: created(),
}, (t) => [uniqueIndex("chemistry_lesson_steps_order_uq").on(t.lessonId, t.orderIndex)]);

export const chemistryMastery = pgTable("chemistry_mastery", {
  id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), conceptId: uuid("concept_id").notNull().references(() => chemistryConcepts.id, { onDelete: "cascade" }), score: real("score").notNull().default(0), confidence: real("confidence").notNull().default(0), attempts: integer("attempts").notNull().default(0), correctCount: integer("correct_count").notNull().default(0), hintCount: integer("hint_count").notNull().default(0), consecutiveCorrect: integer("consecutive_correct").notNull().default(0), lastPracticedAt: timestamp("last_practiced_at", { withTimezone: true }), updatedAt: updated(),
}, (t) => [uniqueIndex("chemistry_mastery_user_concept_uq").on(t.userId, t.conceptId), index("chemistry_mastery_user_idx").on(t.userId, t.score)]);

export const chemistryDiagnosticAttempts = pgTable("chemistry_diagnostic_attempts", {
  id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), status: text("status").notNull().default("started"), questionIds: jsonb("question_ids").$type<string[]>().notNull().default([]), answers: jsonb("answers").$type<Record<string, string[]>>().notNull().default({}), result: jsonb("result").$type<Record<string, unknown> | null>(), startedAt: created(), completedAt: timestamp("completed_at", { withTimezone: true }),
}, (t) => [index("chemistry_diagnostic_user_idx").on(t.userId, t.startedAt)]);

export const chemistryQuestionLinks = pgTable("chemistry_question_links", {
  id: id(), questionId: uuid("question_id").notNull().references(() => questions.id, { onDelete: "cascade" }), conceptId: uuid("concept_id").notNull().references(() => chemistryConcepts.id, { onDelete: "cascade" }), questionStage: text("question_stage").notNull().default("practice"), errorType: text("error_type").notNull().default(""), createdAt: created(),
}, (t) => [uniqueIndex("chemistry_question_links_uq").on(t.questionId, t.conceptId), index("chemistry_question_links_concept_idx").on(t.conceptId, t.questionStage)]);

export const chemistryLessonProgress = pgTable("chemistry_lesson_progress", {
  id: id(), userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }), lessonId: uuid("lesson_id").notNull().references(() => chemistryLessons.id, { onDelete: "cascade" }), completedSteps: integer("completed_steps").notNull().default(0), completed: boolean("completed").notNull().default(false), lastViewedAt: timestamp("last_viewed_at", { withTimezone: true }).notNull().defaultNow(), completedAt: timestamp("completed_at", { withTimezone: true }),
}, (t) => [uniqueIndex("chemistry_lesson_progress_uq").on(t.userId, t.lessonId), index("chemistry_lesson_progress_user_idx").on(t.userId, t.lastViewedAt)]);

export const chemistryFormulas = pgTable("chemistry_formulas", {
  id: id(), conceptId: uuid("concept_id").notNull().references(() => chemistryConcepts.id, { onDelete: "cascade" }), title: text("title").notNull(), expression: text("expression").notNull(), variables: jsonb("variables").$type<Array<{ symbol: string; meaning: string; unit: string }>>().notNull().default([]), usage: text("usage").notNull().default(""), commonMistakes: text("common_mistakes").notNull().default(""), example: text("example").notNull().default(""), status: text("status").notNull().default("published"), createdAt: created(),
}, (t) => [index("chemistry_formulas_concept_idx").on(t.conceptId)]);


export const testerFeedbackPosts = pgTable(
  "tester_feedback_posts",
  {
    id: id(),
    authorId: uuid("author_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    title: text("title").notNull(),
    body: text("body").notNull(),
    category: text("category").notNull().default("心得"),
    status: text("status").notNull().default("open"),
    pinned: boolean("pinned").notNull().default(false),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("tester_feedback_posts_created_idx").on(t.createdAt), index("tester_feedback_posts_status_idx").on(t.status, t.pinned, t.updatedAt)],
);

export const testerFeedbackComments = pgTable(
  "tester_feedback_comments",
  {
    id: id(),
    postId: uuid("post_id").notNull().references(() => testerFeedbackPosts.id, { onDelete: "cascade" }),
    authorId: uuid("author_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    body: text("body").notNull(),
    createdAt: created(),
    updatedAt: updated(),
  },
  (t) => [index("tester_feedback_comments_post_idx").on(t.postId, t.createdAt)],
);


export const testerFeedbackNotificationPreferences = pgTable("tester_feedback_notification_preferences", {
  userId: uuid("user_id").primaryKey().references(() => users.userId, { onDelete: "cascade" }),
  emailEnabled: boolean("email_enabled").notNull().default(false),
  updatedAt: updated(),
});


export const testerDecisionLinks = pgTable(
  "tester_decision_links",
  {
    id: id(),
    tokenHash: text("token_hash").notNull(),
    decision: text("decision").notNull(), // approved | rejected
    targetEmail: text("target_email").notNull(),
    expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
    usedAt: timestamp("used_at", { withTimezone: true }),
    createdBy: uuid("created_by").references(() => users.userId, { onDelete: "set null" }),
    reason: text("reason").notNull().default(""),
    createdAt: created(),
  },
  (t) => [uniqueIndex("tester_decision_token_uq").on(t.tokenHash), index("tester_decision_expiry_idx").on(t.expiresAt), index("tester_decision_email_idx").on(t.targetEmail)],
);
