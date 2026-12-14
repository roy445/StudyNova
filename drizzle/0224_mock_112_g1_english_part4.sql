-- StudyNova mock SQL 0224: 112-G1 part 4/4. Run in number order 0209-0231 in Neon. Re-run safe.
INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":43,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c2dbacaad94c902e83efcece2085aa8a64fe0bff75c17434846a2d420e4bdfec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$46cb02cd00a5215d3a3c6c8d6c67a1175aa07fef5d26d71892a8a54b55b23f31$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":44,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$46cb02cd00a5215d3a3c6c8d6c67a1175aa07fef5d26d71892a8a54b55b23f31$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6b81063065cfc87011be253c1797e5506ea1156b4ca118e383ceaad164b71c3d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":45,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6b81063065cfc87011be253c1797e5506ea1156b4ca118e383ceaad164b71c3d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b1f87ee2823d0776e3334c54ae5c0ca5020f481cdb588e6593ab983652fdeb11$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":46,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b1f87ee2823d0776e3334c54ae5c0ca5020f481cdb588e6593ab983652fdeb11$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4798452233fa848f48b0250fbc9ed694115deb6b13e5d3c931fe2a275195172a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":47,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4798452233fa848f48b0250fbc9ed694115deb6b13e5d3c931fe2a275195172a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2bae30771a08c48f4f21a2d821078f4a0657569ef7f96dada89915132eef10b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":48,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2bae30771a08c48f4f21a2d821078f4a0657569ef7f96dada89915132eef10b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$96411b0c05894fad222f7a00fed19f8afd3446dbaa18e8a3cbddb9b4227cfa5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":49,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$96411b0c05894fad222f7a00fed19f8afd3446dbaa18e8a3cbddb9b4227cfa5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$081b2924f52c9aa26796e2d9a2687fb92c569b1e183cdf2e784ea0e84e392b0a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":50,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$081b2924f52c9aa26796e2d9a2687fb92c569b1e183cdf2e784ea0e84e392b0a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b3fbd099bec51b613b762376c560360be7b44267324321b723f6806509b9b0f8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":51,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b3fbd099bec51b613b762376c560360be7b44267324321b723f6806509b9b0f8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5101b8ae02b0b19decb41a74b5b161e9f11285449088c5fdc5734f03a110d7e3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":52,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5101b8ae02b0b19decb41a74b5b161e9f11285449088c5fdc5734f03a110d7e3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b4d58d856a46024206afbcaf60b37ab508296d6a283181cbf2d8e9f439537c92$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":53,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b4d58d856a46024206afbcaf60b37ab508296d6a283181cbf2d8e9f439537c92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub (published), 1 bank, 53 memberships.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$9311d0fa-b580-5851-ac31-ad62f9dbb075$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:9311d0fa-b580-5851-ac31-ad62f9dbb075$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid) AS memberships;

-- Publish (Wei approved publishing complete mocks; upload images to public/ first):
UPDATE exam_hubs SET status = 'published' WHERE id = $r$9311d0fa-b580-5851-ac31-ad62f9dbb075$r$::uuid;


