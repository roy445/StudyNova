-- GSAT listening metadata (2026-12-13, coordinator E).
--
-- The GSAT listening examples (listening_sets.zone = 'gsat') need two
-- pieces of per-row data the IELTS/TOEIC tables never had:
--   listening_sets.metadata: { example, audioDurationSec, audioFile, gradeScale }
--     gradeScale is the key's 等級說明 (e.g. A = 36+ correct), transcribed
--     verbatim from the reference-answer PDF; the UI shows the level after
--     submit. No 級距/級分 table exists in any supplied GSAT file, so no
--     score-level conversion is stored anywhere (see the per-example SQLs).
--   listening_questions.metadata: { part, type, questionImage }
--     part = the paper's section (圖片聽解 / 對答 / 簡短對話 / 短文聽解 / 長篇聽解),
--     type = single | multiple (pick-2), questionImage = the public picture
--     filename for Q1-8 (and any Part 5 chart), resolved by the UI by
--     convention; absent when the question has no picture.
-- Both columns are plain jsonb with a {} default; the per-example SQLs
-- (0197-0201) fill them. Idempotent: IF NOT EXISTS, safe to rerun.
-- The Drizzle definitions live in src/server/listening.ts (updated in the
-- same batch); drizzle/0147 remains the source of truth for the base tables.
ALTER TABLE listening_sets ADD COLUMN IF NOT EXISTS metadata jsonb NOT NULL DEFAULT '{}'::jsonb;
ALTER TABLE listening_questions ADD COLUMN IF NOT EXISTS metadata jsonb NOT NULL DEFAULT '{}'::jsonb;
