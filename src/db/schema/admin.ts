/* --------------------------------------------------- ACTIVITY / ADMIN */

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
import { id, created, updated } from "./helpers";
import { users } from "./auth";
import { examHubs } from "./exam-hub";
import { studyMaterials } from "./materials";
import { storageObjects } from "./storage";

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

/* 年級升學紀錄：每年 9/1 全體升一級，一人一學年度一列；(school_year, user_id)
   唯一，保證重跑、晚跑都不會重複升學。toGrade 為 null 表示已畢業（高三
   升學時年級不變）。 */
export const gradePromotions = pgTable(
  "grade_promotions",
  {
    id: id(),
    schoolYear: integer("school_year").notNull(),
    userId: uuid("user_id").notNull().references(() => users.userId, { onDelete: "cascade" }),
    fromGrade: integer("from_grade").notNull(),
    toGrade: integer("to_grade"),
    status: text("status").notNull(), // promoted | graduated
    promotedAt: timestamp("promoted_at", { withTimezone: true }).notNull().defaultNow(),
    createdAt: created(),
  },
  (t) => [uniqueIndex("grade_promotions_year_user_uq").on(t.schoolYear, t.userId), index("grade_promotions_year_idx").on(t.schoolYear)],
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
