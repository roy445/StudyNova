/* ------------------------------------------------------------ MATERIALS */

import {
  pgTable,
  text,
  integer,
  timestamp,
  jsonb,
  uuid,
  real,
  index,
  uniqueIndex,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { users } from "./auth";
import { storageObjects } from "./storage";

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
