-- StudyNova 稱號 + 名稱流動樣式（Wei 2026-12-14）
--
-- 新增 user_cosmetic_items（購買的稱號／名稱樣式）與
-- user_avatar_settings.equipped_title_code / equipped_name_style_code
-- （目前裝備的稱號／名稱樣式，一次各一個）。
-- 可重複執行（IF NOT EXISTS）。在 Neon 執行本檔案後，商店的稱號與
-- 名稱樣式才能購買／裝備，排行榜才會顯示；未執行前程式會顯示目錄與
-- 「尚未啟用」提示，排行榜照常運作（不顯示稱號），不會當機。
-- Run in Neon. All statements are idempotent.

CREATE TABLE IF NOT EXISTS "user_avatar_settings" (
  "user_id" uuid PRIMARY KEY REFERENCES "users" ("id") ON DELETE CASCADE,
  "avatar_choice" text NOT NULL DEFAULT 'initial',
  "equipped_frame_code" text,
  "updated_at" timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE "user_avatar_settings"
  ADD COLUMN IF NOT EXISTS "equipped_title_code" text,
  ADD COLUMN IF NOT EXISTS "equipped_name_style_code" text;

CREATE TABLE IF NOT EXISTS "user_cosmetic_items" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users" ("id") ON DELETE CASCADE,
  "kind" text NOT NULL,
  "code" text NOT NULL,
  "source" text NOT NULL DEFAULT 'shop',
  "created_at" timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS "user_cosmetic_item_uq"
  ON "user_cosmetic_items" ("user_id", "kind", "code");
CREATE INDEX IF NOT EXISTS "user_cosmetic_items_user_idx"
  ON "user_cosmetic_items" ("user_id", "kind");

-- Verification (read-only): both should be non-null / present.
SELECT
  to_regclass('public.user_cosmetic_items') AS cosmetic_items_table,
  (SELECT count(*) FROM information_schema.columns
    WHERE table_name = 'user_avatar_settings'
      AND column_name IN ('equipped_title_code', 'equipped_name_style_code')) AS equipped_columns;
