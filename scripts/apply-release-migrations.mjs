import { createHash } from "node:crypto";
import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import { Client } from "pg";

const releaseMigrations = [
  "0083_generation_share_reading_bot.sql",
  "0084_pk_bot_system_identities.sql",
  "0085_pk_matchmaking_schema_repair.sql",
  "0086_queue_worker_leases.sql",
  "0087_quiz_history_user_fk_repair.sql",
  "0088_focus_timer_sessions.sql",
  "0089_focus_sessions_completed_at_repair.sql",
  "0090_ai_solution_upload_quota.sql",
  "0091_version_center_feature_gates.sql",
  "0092_maintenance_announcement_history.sql",
  "0093_chemistry_mvp.sql",
  "0094_learning_feature_permissions.sql",
  "0095_error_debug_history.sql",
  "0096_exam_hub_usage_logs.sql",
  "0097_question_usage_stats.sql",
  "0098_ai_conversation_file_contexts.sql",
  "0099_tester_beta_controls.sql",
  "0100_tester_feedback_board.sql",
  "0101_tester_feedback_notifications.sql",
  "0102_identity_group_member_columns.sql",
  "0103_migrate_testers_to_role.sql",
  "0104_tester_applications_and_decision_links.sql",
  "0105_remove_tester_recruitment_announcement.sql",
  "0106_restore_tester_recruitment_announcement.sql",
  "0107_pk_bot_accounts.sql",
  "0108_users_system_column_repair.sql",
  "0120_previous_exam_center.sql",
  "0121_ai_question_converter.sql",
  "0122_exam_vocabulary.sql",
  "0123_exam_vocabulary_import_jobs.sql",
  "0128_exam_pk_rooms.sql",
  "0129_pro_claim_grants.sql",
  "0130_exam_prep_subject_windows.sql",
  "0131_exam_prep_default_deadline.sql",
  "0133_remove_daily_knowledge_add_english_reader_permission.sql",
  "0107_ai_learning_labs.sql",
  "0134_schema_alignment_repairs.sql",
  "0135_ecpay_payment_fields.sql",
  "0136_quota_usage_indexes.sql",
  "0137_exam_hub_feature_flags.sql",
  "0138_content_moderation.sql",
  "0140_feature_permissions_bootstrap_and_essay_quota.sql",
  "0141_learning_video.sql",
  "0142_giftbox_claims.sql",
  "0143_gift_events.sql",
  "0144_learning_paths.sql",
  "0145_referral_codes.sql",
  "0146_quota_bonuses.sql",
  "0147_listening_zones.sql",
  "0148_ielts_listening_sets.sql",
  "0149_toeic_listening_sets.sql",
  "0150_ielts_vocab.sql",
  "0151_toeic_vocab.sql",
  "0152_voa_stories.sql",
  "0153_zone_sharing.sql",
  "0154_zone_pk.sql",
  "0155_speaking.sql",
  "0156_listening_segments.sql",
  "0157_reading.sql",
  "0158_voa_quiz.sql",
  "0159_toeic_chris_grammar.sql",
  "0160_toeic_chris_vocab.sql",
  "0161_toeic_reading_tests.sql",
  "0162_minglun_113_1_civics.sql",
  "0163_minglun_113_1_civics_sprint.sql",
];

if (!process.env.DATABASE_URL) {
  console.error("DATABASE_URL is required to apply the StudyNova release migrations.");
  process.exit(1);
}

const client = new Client({ connectionString: process.env.DATABASE_URL, connectionTimeoutMillis: 10_000 });
const lockKey = "studynova-release-migrations-v1";

try {
  await client.connect();

  const requiredTables = await client.query(`
    SELECT table_name
    FROM information_schema.tables
    WHERE table_schema = 'public'
      AND table_name IN ('users', 'legal_documents')
  `);
  const existingTables = new Set(requiredTables.rows.map(({ table_name }) => table_name));
  const missingTables = ['users', 'legal_documents'].filter((name) => !existingTables.has(name));
  if (missingTables.length > 0) {
    throw new Error(
      `Base schema is incomplete; missing public table(s): ${missingTables.join(', ')}. ` +
      `Initialize the target database with database/neon-init.sql (fresh database only), ` +
      `then run this release migration runner again. No release migration was executed.`,
    );
  }

  await client.query("SELECT pg_advisory_lock(hashtext($1))", [lockKey]);
  await client.query(`
    CREATE TABLE IF NOT EXISTS studynova_release_migrations (
      name text PRIMARY KEY,
      sha256 text NOT NULL,
      applied_at timestamptz NOT NULL DEFAULT now()
    )
  `);

  const applyMigration = async (name) => {
    const sql = await readFile(resolve("drizzle", name), "utf8");
    const sha256 = createHash("sha256").update(sql).digest("hex");
    const existing = await client.query("SELECT sha256 FROM studynova_release_migrations WHERE name = $1", [name]);
    if (existing.rowCount) {
      if (existing.rows[0].sha256 !== sha256) {
        throw new Error(`Applied migration checksum mismatch: ${name}. Restore the original file or add a new migration.`);
      }
      console.log(`Already applied: ${name}`);
      return;
    }

    await client.query("BEGIN");
    try {
      await client.query(sql);
      await client.query("INSERT INTO studynova_release_migrations (name, sha256) VALUES ($1, $2)", [name, sha256]);
      await client.query("COMMIT");
      console.log(`Applied: ${name}`);
    } catch (error) {
      await client.query("ROLLBACK");
      throw new Error(`Failed migration ${name}: ${error instanceof Error ? error.message : "unknown database error"}`);
    }
  };

  for (const name of releaseMigrations) {
    // 0088 alters completed_at but older supported baselines may not have it.
    // Apply the forward-only 0089 repair first, keeping 0088's published checksum unchanged.
    if (name === "0088_focus_timer_sessions.sql") {
      await applyMigration("0089_focus_sessions_completed_at_repair.sql");
    }
    await applyMigration(name);
  }
} catch (error) {
  console.error(error instanceof Error ? error.message : "Migration runner failed.");
  process.exitCode = 1;
} finally {
  try {
    await client.query("SELECT pg_advisory_unlock(hashtext($1))", [lockKey]);
  } catch {
    // Connection may not have been established.
  }
  await client.end().catch(() => undefined);
}
