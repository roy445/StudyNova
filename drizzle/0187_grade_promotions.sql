-- 0187: grade_promotions — yearly grade rollover log (one row per user per school year).
-- Every September 1 (Taipei) the grade_promotion cron advances every user one
-- grade (1->2, 2->3; grade 3 is recorded as graduated and stays at 3).
-- The UNIQUE (school_year, user_id) makes the rollover idempotent: a re-run
-- or a late run in the same school year promotes nobody twice. The users
-- table PK column is "id" (users.userId in Drizzle maps to column "id");
-- do NOT reference "user_id" on users. All statements are idempotent.
-- Run once in Neon. Code tolerates this table being absent (the job reports
-- "migration not run" instead of crashing) until this file has been run.

CREATE TABLE IF NOT EXISTS "grade_promotions" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "school_year" integer NOT NULL,
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "from_grade" integer NOT NULL,
  "to_grade" integer,
  "status" text NOT NULL,
  "promoted_at" timestamptz NOT NULL DEFAULT now(),
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "grade_promotions_year_user_uq"
  ON "grade_promotions" ("school_year", "user_id");
CREATE INDEX IF NOT EXISTS "grade_promotions_year_idx"
  ON "grade_promotions" ("school_year");
