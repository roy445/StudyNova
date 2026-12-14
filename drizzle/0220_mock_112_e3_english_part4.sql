-- StudyNova mock SQL 0220: 112-E3 part 4/4. Run in number order 0209-0231 in Neon. Re-run safe.
INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":43,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d2fe29963a372d22e081cc6d271801f670821122ce33184975ddd1925684fe2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c6b44eda0b7e0d3505bd115f1c8774ec4d0cfe3ebb22416ebf49f27440ab02f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":44,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c6b44eda0b7e0d3505bd115f1c8774ec4d0cfe3ebb22416ebf49f27440ab02f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$758ef02a5827f7725536f4378890375dc79cbd067ba4acd2b81a56a7e2317b03$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":45,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$758ef02a5827f7725536f4378890375dc79cbd067ba4acd2b81a56a7e2317b03$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c2f337cdcf7c5b4c40dc37666b1afe99ad24a88c6a9e448590996a8474081d4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":46,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c2f337cdcf7c5b4c40dc37666b1afe99ad24a88c6a9e448590996a8474081d4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f26171a15fde139fd95f4ef65b51d4c8a69abeca3fe76ec50a2d142113050c96$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":47,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f26171a15fde139fd95f4ef65b51d4c8a69abeca3fe76ec50a2d142113050c96$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ed128b0c0df4b9db02297a763a5faee3ab913982963dc190c801f252b5488ad4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":48,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ed128b0c0df4b9db02297a763a5faee3ab913982963dc190c801f252b5488ad4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$21a10f910599f311902e5c8b61e3acd781b3308593c9fc3cc87b6fde04a01e34$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":49,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$21a10f910599f311902e5c8b61e3acd781b3308593c9fc3cc87b6fde04a01e34$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$30750140db08495e5b0b5f1881ac65cc392a2d84a12e74d71ca919b72b15f21b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":50,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$30750140db08495e5b0b5f1881ac65cc392a2d84a12e74d71ca919b72b15f21b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07534f8593155817f67430f4123ad3302f1e798f101e9cbe8a2e07aad119f0a5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":51,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07534f8593155817f67430f4123ad3302f1e798f101e9cbe8a2e07aad119f0a5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c3a2a7e449144b53172d9e6686c29c9bcf7118166aad9c8dea215bc7e7585b1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":52,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c3a2a7e449144b53172d9e6686c29c9bcf7118166aad9c8dea215bc7e7585b1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0e85aa36c12280947d6453809817d2e461fba6703b196f9f09de9581c67c99c3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":53,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0e85aa36c12280947d6453809817d2e461fba6703b196f9f09de9581c67c99c3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub (published), 1 bank, 53 memberships.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$b2c3dd79-15af-5707-b629-f351cd4f1357$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:b2c3dd79-15af-5707-b629-f351cd4f1357$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid) AS memberships;

-- Publish (Wei approved publishing complete mocks; upload images to public/ first):
UPDATE exam_hubs SET status = 'published' WHERE id = $r$b2c3dd79-15af-5707-b629-f351cd4f1357$r$::uuid;


