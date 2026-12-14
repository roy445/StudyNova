/* -------------------------------------------------------------- SOCIAL */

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
  primaryKey,
} from "drizzle-orm/pg-core";
import { id, created, updated } from "./helpers";
import { aiArtifacts } from "./ai";
import { users } from "./auth";
import { quizzes } from "./previous-exams";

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
    color: text("color").notNull().default("#1cb0f6"),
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
  // Canonical column is occurred_at (migrations 0064/0145). Do NOT use
  // created() here: it maps to created_at, which does not exist on the
  // live table and broke /admin/referrals/analytics with 42703.
  id: id(), referralId: uuid("referral_id").notNull().references(() => referrals.id, { onDelete: "cascade" }), eventType: text("event_type").notNull(), occurredAt: timestamp("occurred_at", { withTimezone: true }).notNull().defaultNow(), metadata: jsonb("metadata").$type<Record<string, string | number | boolean | null>>().notNull().default({}),
}, (t) => [uniqueIndex("referral_event_uq").on(t.referralId, t.eventType), index("referral_events_occurred_idx").on(t.occurredAt)]);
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
