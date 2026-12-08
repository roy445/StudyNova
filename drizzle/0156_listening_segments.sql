-- 0156: listening segments (per-question audio timeline) + relaxed mode.
-- Idempotent: safe to re-run. Run in Neon (neondb) after 0147-0155.
--
-- listening_sets.segments (jsonb, nullable): measured per-question segments
--   [{ "qIndex": 0, "text": "...", "startSec": 0, "endSec": 12,
--      "audioUrl": "<Blob/S3 URL, server-side only, never sent to clients>",
--      "audioObjectId": "<storage object id, if stored via objects table>",
--      "estimated": false }]
-- When NULL, the server computes estimated segments from the script
-- (src/lib/listening-sync.ts splitScriptIntoSegments) and marks them
-- estimated: true. The Kokoro pipeline writes measured segments here
-- (see scripts/kokoro-render/README.md) — never put a public/ URL here;
-- clients only ever receive short-lived /api/audio/listening proxy URLs.
-- listening_attempts.mode gains 'relaxed' (was 'practice' | 'exam').
-- 'practice' rows stay valid; new code writes 'training' instead.
ALTER TABLE "listening_sets" ADD COLUMN IF NOT EXISTS "segments" jsonb;
COMMENT ON COLUMN "listening_sets"."segments" IS 'Per-question audio segments (JSON array, see src/lib/listening-sync.ts). NULL = estimated from script at read time.';
-- No CHECK constraint on mode: old 'practice' rows must keep reading.
-- New writes use 'training' | 'exam' | 'relaxed' (see src/lib/listening-sync.ts).
SELECT 1;
