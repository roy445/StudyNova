-- StudyNova mock SQL 0228: 113-E1 part 4/4. Run in number order 0209-0231 in Neon. Re-run safe.
INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 全國模擬考英文$r$, $r${"paperNumber":53,"source":"mock-113-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$32ece3b571f16e36a2d498fc95a46f6d1b2676d67d670ff9384f835a5256ff92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub (published), 1 bank, 53 memberships.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$84ba24b3-ba78-5335-a33e-478ca9259fc7$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:84ba24b3-ba78-5335-a33e-478ca9259fc7$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid) AS memberships;

-- Publish (Wei approved publishing complete mocks; upload images to public/ first):
UPDATE exam_hubs SET status = 'published' WHERE id = $r$84ba24b3-ba78-5335-a33e-478ca9259fc7$r$::uuid;


