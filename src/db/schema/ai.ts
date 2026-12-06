/* ------------------------------------------------------------------ AI */
/* ---------------------------------------------------- UNIFIED AI SOLUTION */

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
import { studyMaterials } from "./materials";
import { storageObjects } from "./storage";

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
