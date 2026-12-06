/* ---------------------------------------------------------- VOCAB/VOICE */
/* ----------------------------------------------- LEARNING INTELLIGENCE */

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
import { storageObjects } from "./storage";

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
