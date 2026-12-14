-- StudyNova mock SQL 0216: 112-E1 part 4/4. Run in number order 0209-0231 in Neon. Re-run safe.
INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c3ea0edf-13bd-536a-9f3e-68cc92cf3390$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:2579219a-1f0e-5edd-b13b-8f783ad4bd02","source":"mock-112-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$84b51b665a9a9a038d0e58625e43bac4350e920a6a46e0da0e2c018a9c60768f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 全國模擬考第一次英文$r$, $r${"paperNumber":49,"source":"mock-112-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$84b51b665a9a9a038d0e58625e43bac4350e920a6a46e0da0e2c018a9c60768f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c3ea0edf-13bd-536a-9f3e-68cc92cf3390$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:2579219a-1f0e-5edd-b13b-8f783ad4bd02","source":"mock-112-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c015d6f863e77a06ab94eb97ab68382f2dfefc6fbeb63676abf19ec5daa56398$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 全國模擬考第一次英文$r$, $r${"paperNumber":50,"source":"mock-112-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c015d6f863e77a06ab94eb97ab68382f2dfefc6fbeb63676abf19ec5daa56398$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c3ea0edf-13bd-536a-9f3e-68cc92cf3390$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:2579219a-1f0e-5edd-b13b-8f783ad4bd02","source":"mock-112-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e0621d93aae54673e597b88df163a521dcb71e761dab3532fec27e26ce572ea0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 全國模擬考第一次英文$r$, $r${"paperNumber":51,"source":"mock-112-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e0621d93aae54673e597b88df163a521dcb71e761dab3532fec27e26ce572ea0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c3ea0edf-13bd-536a-9f3e-68cc92cf3390$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:2579219a-1f0e-5edd-b13b-8f783ad4bd02","source":"mock-112-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$490520b31f383e2c23000870e45b90f6bff3a663d9839c10d8dd2b1e5ecb119a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 全國模擬考第一次英文$r$, $r${"paperNumber":52,"source":"mock-112-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$490520b31f383e2c23000870e45b90f6bff3a663d9839c10d8dd2b1e5ecb119a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c3ea0edf-13bd-536a-9f3e-68cc92cf3390$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:2579219a-1f0e-5edd-b13b-8f783ad4bd02","source":"mock-112-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6da527bad0ba670411d605685046fbc8ccf55bbf97340e7d75d16cf06cfbcf77$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 全國模擬考第一次英文$r$, $r${"paperNumber":53,"source":"mock-112-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6da527bad0ba670411d605685046fbc8ccf55bbf97340e7d75d16cf06cfbcf77$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c3ea0edf-13bd-536a-9f3e-68cc92cf3390$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:2579219a-1f0e-5edd-b13b-8f783ad4bd02","source":"mock-112-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae26dce033fcf7baeedb01809c1a5b6262fc5c7758157a6f9615f1617f5d4f9a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 全國模擬考第一次英文$r$, $r${"paperNumber":54,"source":"mock-112-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae26dce033fcf7baeedb01809c1a5b6262fc5c7758157a6f9615f1617f5d4f9a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub (published), 1 bank, 54 memberships.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$2579219a-1f0e-5edd-b13b-8f783ad4bd02$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:2579219a-1f0e-5edd-b13b-8f783ad4bd02$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$c3ea0edf-13bd-536a-9f3e-68cc92cf3390$r$::uuid) AS memberships;

-- Publish (Wei approved publishing complete mocks; upload images to public/ first):
UPDATE exam_hubs SET status = 'published' WHERE id = $r$2579219a-1f0e-5edd-b13b-8f783ad4bd02$r$::uuid;


