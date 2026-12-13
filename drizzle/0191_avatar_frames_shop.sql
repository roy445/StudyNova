-- 0191: 頭像框 + 商店 + 每週排行榜結算（Wei 2026-12-13）。
--
-- 新增三張表：
--   user_avatar_frames：使用者擁有的頭像框（商店購買或每週結算獎勵）。
--     (user_id, frame_code) 唯一，同一框不會重複擁有、重複扣點。
--   user_avatar_settings：使用者頭像設定（內建頭像選擇 + 裝備中的框）。
--   weekly_leaderboard_settlements：每週結算紀錄，week_key 唯一，
--     同一週最多結算一次，重跑不會重複頒框。
--
-- 本檔案可重複執行（IF NOT EXISTS）。在 Neon 執行本檔案後，
-- 商店購買、裝備、每週結算才會生效；未執行前商店頁會顯示提示、
-- 購買會回報「請先執行 0191 遷移」，不會扣點、不會當機。
-- Run in Neon. All statements are idempotent.

CREATE TABLE IF NOT EXISTS "user_avatar_frames" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users" ("id") ON DELETE CASCADE,
  "frame_code" text NOT NULL,
  "source" text NOT NULL DEFAULT 'shop',
  "week_key" text,
  "created_at" timestamptz NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS "user_avatar_frame_uq"
  ON "user_avatar_frames" ("user_id", "frame_code");
CREATE INDEX IF NOT EXISTS "user_avatar_frames_user_idx"
  ON "user_avatar_frames" ("user_id");

CREATE TABLE IF NOT EXISTS "user_avatar_settings" (
  "user_id" uuid PRIMARY KEY REFERENCES "users" ("id") ON DELETE CASCADE,
  "avatar_choice" text NOT NULL DEFAULT 'initial',
  "equipped_frame_code" text,
  "updated_at" timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "weekly_leaderboard_settlements" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "week_key" text NOT NULL,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "top1_user_id" uuid REFERENCES "users" ("id") ON DELETE SET NULL,
  "top2_user_id" uuid REFERENCES "users" ("id") ON DELETE SET NULL,
  "top3_user_id" uuid REFERENCES "users" ("id") ON DELETE SET NULL,
  "detail" text NOT NULL DEFAULT ''
);

CREATE UNIQUE INDEX IF NOT EXISTS "weekly_settlement_week_uq"
  ON "weekly_leaderboard_settlements" ("week_key");
