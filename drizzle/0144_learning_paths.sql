-- Learning Paths: goal-based progressive AI curriculum (Sift-style mechanism).
-- A student sets a goal; the AI plans a progressive module sequence; the
-- running summary of covered topics is carried on the path and injected into
-- each next module's prompt so the AI never repeats and always progresses.
-- Deep-dive modules hang off a parent module (parent_module_id) and only
-- see the ancestor chain's summary, not the whole path.
CREATE TABLE IF NOT EXISTS "learning_paths" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "goal" text NOT NULL,
  "subject" text NOT NULL DEFAULT '',
  "level" text NOT NULL DEFAULT '',
  "status" text NOT NULL DEFAULT 'generating', -- generating | active | completed | archived
  "summary" text NOT NULL DEFAULT '',
  "total_modules" integer NOT NULL DEFAULT 0,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now(),
  "completed_at" timestamptz
);
CREATE INDEX IF NOT EXISTS "learning_paths_user_idx" ON "learning_paths" ("user_id", "created_at");

CREATE TABLE IF NOT EXISTS "learning_path_modules" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "path_id" uuid NOT NULL REFERENCES "learning_paths"("id") ON DELETE CASCADE,
  "parent_module_id" uuid REFERENCES "learning_path_modules"("id") ON DELETE CASCADE,
  "order_index" integer NOT NULL DEFAULT 0,
  "title" text NOT NULL,
  "objective" text NOT NULL DEFAULT '',
  "summary" text NOT NULL DEFAULT '',
  "lesson" text NOT NULL DEFAULT '',
  "key_points" jsonb NOT NULL DEFAULT '[]',
  "flashcards" jsonb NOT NULL DEFAULT '[]',
  "question_ids" jsonb NOT NULL DEFAULT '[]',
  "status" text NOT NULL DEFAULT 'locked', -- locked | current | done
  "estimated_minutes" integer NOT NULL DEFAULT 20,
  "completed_at" timestamptz,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "learning_path_modules_path_idx" ON "learning_path_modules" ("path_id", "order_index", "created_at");
CREATE INDEX IF NOT EXISTS "learning_path_modules_parent_idx" ON "learning_path_modules" ("parent_module_id", "created_at");
