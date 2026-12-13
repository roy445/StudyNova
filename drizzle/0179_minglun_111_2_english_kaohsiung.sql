-- 明倫高中 111-2 第一次期中考 英文（高一，111 學年度第 2 學期，第一次期中考／一段）：
-- 43 single-choice + 35 fill + 2 translation questions, target_score 78.
-- Source: Wei's own paper (臺北市立明倫高級中學 111學年度 第二學期
-- 第一次期中考 一年級英文科試題卷，適用班級 101-115，考試範圍：龍騰普高
-- Book 2 Lesson 1 ~ Review 1、Live Magazine 2023 2/13-3/24、英文字彙中級
-- Level III U2~U5，【試題共 6 頁】，共 10 頁 PDF：試題 6 頁 + 答案卷 1 頁
-- + 標準答案表 1 頁 + 空白 2 頁）。題目、選項與題組文章逐字轉錄自試卷原文，
-- 未改寫、未改述、未生成任何題目；答案取自本卷自己的答案卷（PDF p.7 填寫式
-- 答案卷 + p.9 標準答案表 1-100，兩份皆已逐題核對：61 題單選答案字母完全一致，
-- Q62-80 來自填寫式答案卷）。解析僅為最簡事實：正確選項的字母與其選項原文，
-- 不做推論、不寫分析。
--
-- TITLE: hub name is "高一 下學期 第一次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」).
-- The Kaohsiung/Taroko tourism reading (Q57-62) is the paper's most prominent
-- topic and gives the SQL slug (kaohsiung). School/year/scope live only in this
-- header comment and in question metadata (provenance), never in the title.
--
-- GRADE: 1 (高一， header 一年級英文科試題卷）. Grade IS in the SQL:
-- formal_scope.grade = 1 and question_banks.grade = "1".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in this SQL:
-- formal_scope.semester = 2 (jsonb, no migration needed; /exam-hubs/available
-- already returns formalScope). Recorded also in the transcription JSONs
-- ("semester": "下學期") and transcription.md. NOT in question_banks (that
-- would need an endpoint change).
-- 段：第一次期中考 = 一段.
--
-- SCORE: 1 point per auto-scored question (single + fill), target 78.
-- Q62 (map, 2 blanks) and Q78 (guided translation, 2 blanks) split their 1 point
-- 0.5 + 0.5 across blanks. Translations (Q79-80) are points 0, maxPoints 4,
-- AI-judged, not in target. The paper's section weights (I 10% + II 24% +
-- III 18% + IV 8% + V 14% + VI 15% + VII 11% = 100%) do not map to uniform
-- integer points, so no percentage conversion is attempted.
--
-- IMAGES: two. (1) Q61: the four Weiwuying pictures (A trees, B honeycomb,
-- C blocks, D roof) are NOT in the repo — cropped to
-- /english-1112-mid1-q61-a.png … -d.png (Wei uploads to public/; metadata.images
-- on Q61 points at them). Q61's options are text descriptions of the pictures,
-- so the question is answerable from the options + passage, but the pictures are
-- needed to verify the options. (2) Q62: the Kaohsiung route map is NOT in the
-- repo — cropped to /english-1112-mid1-q62-map.png (Wei uploads to public/;
-- metadata.images on Q62 points at it). The map is needed to answer Q62.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 79 for Q80). now() is
-- constant inside one transaction,
-- so without the offset all 80 rows would tie and ORDER BY created_at (the
-- /exam-hubs/:id/questions endpoint) could return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role = 'owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-10):
--   Q1-10 Vocabulary: 10; Q11-34 Cloze: 24 (11-17 money/Richard 7,
--   18-25 in-flight meals 8, 26-34 Yuzuru Hanyu 9); Q35-52 Matching: 18
--   (35-39 washing produce 5, 40-43 Goldilocks 4, 44-47 space 4, 48-52
--   climate anxiety 5) — INCLUDED as type "fill", 1 blank each, 1 pt each,
--   with metadata.wordBank (the group's printed option list); Q53-56
--   Discourse Structure: 4 (afternoon tea, FIVE sentence options A-E);
--   Q57-62 Reading Comprehension: 6 (57-59 Silicon Valley Bank 3, 60-61
--   Taroko/Kaohsiung 2 incl. Q61 picture question, 62 Kaohsiung map 2 blanks);
--   Q63-77 Vocabulary (spelling): 15 — INCLUDED as type "fill", 1 blank each,
--   1 pt each, letter hints in metadata.blanks[0].hint; Q78 Guided translation
--   fill: 1 question, 2 blanks (carried / through), 0.5 pt each; Q79-80
--   Translation: 2 — INCLUDED as type "translation", points 0, maxPoints 4.
-- TOTAL in this SQL: 80 questions (43 single + 35 fill + 2 translation),
-- 1 hub, 1 bank. TOTAL paper questions: 80 (all in SQL now; nothing held).
--
-- ANSWER-KEY COVERAGE: all 80 key entries read from the paper's own key
-- (PDF p.7 filled answer sheet + p.9 standard answer table); none guessed.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every matching answer code
-- exists in its group option bank; every spelling hint matches its answer;
-- Q62/Q78 blank answers match answers.json. Semantic spot-checks pass: e.g.
-- Q1 C (cables), Q11 B (lately), Q24 B (are used to eating), Q35 AB
-- (potentially), Q45 AC (satellite), Q53 E, Q57 C, Q61 A (banyan trees),
-- Q63 proud, Q77 Declaration, Q78 carried/through.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q1 option (D) prints
-- "carridges" (for carriages). (2) Q7 prints "keep things work".
-- (3) Q8 option (B) prints "talktive" (for talkative). (4) Q12 prints "he
-- disagree __12__ me" (uninflected disagree). (5) Q13 and Q20 and Q25 each
-- have TWO blanks sharing one number (pair options, e.g. "did; either");
-- stems keep both __N__ markers verbatim. (6) Q18 and Q19 share one printed
-- sentence; Q18's stem appends the next verbatim sentence ("Worse, food
-- tastes bland ...") so the two fingerprints stay unique. (7) Q37 and Q38
-- share one printed sentence; blank-filling stems are the full group passage
-- with only the target marker replaced, so they stay unique. (8) Q55 option
-- (C) prints "attetntion". (9) SVB passage prints "The U.S. policymakers'
-- have offered" and "Bank(SVB)" (no space). (10) Taroko passage prints
-- "Wallriors Street Art Festival". (11) Spelling letter-hint underscore counts
-- follow the missing-letter count (renders show proportional blanks).
-- (12) PDF p.9 is a SECOND key copy whose header says 112學年度 第1學期
-- 第01次期中考 — a misfiled page from another paper — but its Q1-61 letters
-- agree exactly with this paper's p.7 key, so no conflict; the p.7 key is
-- authoritative. (13) PDF pp.8 and p.10 are blank scan pages.
--
-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$高一 下學期 第一次段考 專屬題庫$r$, $r$明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448$r$, $r$exam$r$, $r${"examHubId": "1e0319f9-4ed2-411d-9aa9-1c270fa82448"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448$r$);

-- Exam hub (published, any school, grade 1, 第一次期中考）
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$1e0319f9-4ed2-411d-9aa9-1c270fa82448$r$::uuid, $r$高一 下學期 第一次段考$r$, $r$senior$r$, $r$$r$, 1, $r$第一次期中考$r$, 78, NULL, NULL, $r$published$r$, $r$高一 下學期 第一次段考：80 題（43 題單選題＋35 題填充題＋2 題翻譯題），自動計分滿分 78 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "第一次期中考", "semester": 2, "chapters": ["龍騰 Book 2 Lesson 1 ~ Review 1", "Live Magazine 2023 2/13-3/24", "英文字彙中級 Level III U2~U5"], "units": [], "vocabularyRange": ["Level III U2~U5"], "questionTypes": ["single", "fill", "translation"], "difficulty": "normal", "timeLimitSeconds": 4800}$r$::jsonb, $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$1e0319f9-4ed2-411d-9aa9-1c270fa82448$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The government decided to bury ______, which carry electricity and phone signals under the ground.$r$, $r$["pumps", "tunnels", "cables", "carridges"]$r$::jsonb, $r$["cables"]$r$::jsonb, $r$正確答案：(C)cables。$r$, $r${"paperNumber": 1, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$fd87a267e24de673a690cf4c6843ebae8d4cc4fe94e2c019f849a86be520ce3e$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fd87a267e24de673a690cf4c6843ebae8d4cc4fe94e2c019f849a86be520ce3e$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The races will not be open to the public, but will be ______ online.$r$, $r$["multiplied", "decorated", "broadcasted", "pronounced"]$r$::jsonb, $r$["broadcasted"]$r$::jsonb, $r$正確答案：(C)broadcasted。$r$, $r${"paperNumber": 2, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$14ae7b800f8d7f22a9085285706c06adbddc9134bf2ce36e2ace60480dd60e4f$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$14ae7b800f8d7f22a9085285706c06adbddc9134bf2ce36e2ace60480dd60e4f$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Teacher Barron's ______ has helped me get to this huge moment in my career.$r$, $r$["coughing", "coaching", "absorbing", "assigning"]$r$::jsonb, $r$["coaching"]$r$::jsonb, $r$正確答案：(B)coaching。$r$, $r${"paperNumber": 3, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$1c9a7f2457db4e5f800994c377d59e0f02a95434fde0c9a8d802868674f85592$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1c9a7f2457db4e5f800994c377d59e0f02a95434fde0c9a8d802868674f85592$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Albert joined the development ______ in 2009, hoping to get his business career moving.$r$, $r$["charity", "audience", "historian", "committee"]$r$::jsonb, $r$["committee"]$r$::jsonb, $r$正確答案：(D)committee。$r$, $r${"paperNumber": 4, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$554f38afa61bf6e845fda5db965ee7e88b4739332035d22d699f5e9e8e62ba90$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$554f38afa61bf6e845fda5db965ee7e88b4739332035d22d699f5e9e8e62ba90$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$People with lower income ______ to buy processed food like canned chicken because they are cheaper than fresh food.$r$, $r$["tend", "lead", "pump", "stream"]$r$::jsonb, $r$["tend"]$r$::jsonb, $r$正確答案：(A)tend。$r$, $r${"paperNumber": 5, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$48ca7324547a401583ca26b2134df18fc2fa1c88259c874716913bb0f353e40b$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$48ca7324547a401583ca26b2134df18fc2fa1c88259c874716913bb0f353e40b$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The students were required to correct misspelled words and carefully ______ their essays before handing their works to the teacher.$r$, $r$["pursue", "hammer", "swallow", "structure"]$r$::jsonb, $r$["structure"]$r$::jsonb, $r$正確答案：(D)structure。$r$, $r${"paperNumber": 6, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$4249872d570a1f66adbd3a60c3a252ffd932aa45711b387e854de98cf34726ce$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4249872d570a1f66adbd3a60c3a252ffd932aa45711b387e854de98cf34726ce$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$These new rules ______ new companies from entering the market and make it difficult for businessmen to keep things work.$r$, $r$["prevent", "record", "reduce", "observe"]$r$::jsonb, $r$["prevent"]$r$::jsonb, $r$正確答案：(A)prevent。$r$, $r${"paperNumber": 7, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$256d8b3b541aa4ee05fa4f089266c08a7156a36be35516a8250ace733ff8a11c$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$256d8b3b541aa4ee05fa4f089266c08a7156a36be35516a8250ace733ff8a11c$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Sandra was so ______ that no one wanted to be with her alone to listen to her long and boring speech.$r$, $r$["technique", "talktive", "delicious", "slender"]$r$::jsonb, $r$["talktive"]$r$::jsonb, $r$正確答案：(B)talktive。$r$, $r${"paperNumber": 8, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$aa17fbdcac0558c778617eaaf1b0895d5b118ea3cf84a910d7f60bd4d90dc009$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aa17fbdcac0558c778617eaaf1b0895d5b118ea3cf84a910d7f60bd4d90dc009$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Babies who play with finger puppets will be more ______ at working with their hands and most of them will be more interested in art and craft.$r$, $r$["alarmed", "skillful", "disappointed", "inefficient"]$r$::jsonb, $r$["skillful"]$r$::jsonb, $r$正確答案：(B)skillful。$r$, $r${"paperNumber": 9, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$c43040da8e2fe31fd730caedb233414f72dcb96fb3d9fcca3e8a79c8f8e487e8$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c43040da8e2fe31fd730caedb233414f72dcb96fb3d9fcca3e8a79c8f8e487e8$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Brian is a(n) ______ player and has put in a lot of effort preparing for the World Baseball Classic, which he aims to get the MVP this time.$r$, $r$["moral", "costly", "specific", "determined"]$r$::jsonb, $r$["determined"]$r$::jsonb, $r$正確答案：(D)determined。$r$, $r${"paperNumber": 10, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1"}$r$::jsonb, $r$e7cd028f2a0b9c65d58e3f80a3080bbc2f426933bc951cf0ce206ec00a07929c$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e7cd028f2a0b9c65d58e3f80a3080bbc2f426933bc951cf0ce206ec00a07929c$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
I've always believed in the power of money. Over the years, I've made a million dollars and gained respect. However, my relationship with my son, Richard, has __11__ become strained. Richard had fallen in love with Miss Lantry, but she was leaving for Europe in two days. I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me. I told my sister, Ellen, about what had happened. To my surprise, she __13__ see eye to eye with me, __13__. Instead, she __14__ Richard to pursue his love during the day on their last date. On his way to the theater, Richard accidentally dropped the ring. While he was looking for the ring, their cab was stuck in traffic. Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it. It was at that moment __16__ Richard proposed to her. After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love. I smiled without saying a word.

However, my relationship with my son, Richard, has __11__ become strained.$r$, $r$["hardly", "lately", "extremely", "accurately"]$r$::jsonb, $r$["lately"]$r$::jsonb, $r$正確答案：(B)lately。$r$, $r${"paperNumber": 11, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "11-17"}$r$::jsonb, $r$dd10b15fd6294ecbad8fe8852ba0ac6dbb4d1f0f8a42deb968865c5fcbff5735$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dd10b15fd6294ecbad8fe8852ba0ac6dbb4d1f0f8a42deb968865c5fcbff5735$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
I've always believed in the power of money. Over the years, I've made a million dollars and gained respect. However, my relationship with my son, Richard, has __11__ become strained. Richard had fallen in love with Miss Lantry, but she was leaving for Europe in two days. I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me. I told my sister, Ellen, about what had happened. To my surprise, she __13__ see eye to eye with me, __13__. Instead, she __14__ Richard to pursue his love during the day on their last date. On his way to the theater, Richard accidentally dropped the ring. While he was looking for the ring, their cab was stuck in traffic. Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it. It was at that moment __16__ Richard proposed to her. After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love. I smiled without saying a word.

I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me.$r$, $r$["of", "by", "to", "with"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(D)with。$r$, $r${"paperNumber": 12, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "11-17"}$r$::jsonb, $r$3808c948b8b1e555dcdc2d0bb517e9407ea71512b3a9f1d5ee473fa4b9000616$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3808c948b8b1e555dcdc2d0bb517e9407ea71512b3a9f1d5ee473fa4b9000616$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
I've always believed in the power of money. Over the years, I've made a million dollars and gained respect. However, my relationship with my son, Richard, has __11__ become strained. Richard had fallen in love with Miss Lantry, but she was leaving for Europe in two days. I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me. I told my sister, Ellen, about what had happened. To my surprise, she __13__ see eye to eye with me, __13__. Instead, she __14__ Richard to pursue his love during the day on their last date. On his way to the theater, Richard accidentally dropped the ring. While he was looking for the ring, their cab was stuck in traffic. Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it. It was at that moment __16__ Richard proposed to her. After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love. I smiled without saying a word.

To my surprise, she __13__ see eye to eye with me, __13__.$r$, $r$["did; either", "did; too", "didn't; either", "didn't; too"]$r$::jsonb, $r$["didn't; either"]$r$::jsonb, $r$正確答案：(C)didn't; either。$r$, $r${"paperNumber": 13, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "11-17"}$r$::jsonb, $r$54c0621f2fa1f31948df4d2b13c423c82a60431baaf8e387f155a4c4d42dddd1$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$54c0621f2fa1f31948df4d2b13c423c82a60431baaf8e387f155a4c4d42dddd1$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
I've always believed in the power of money. Over the years, I've made a million dollars and gained respect. However, my relationship with my son, Richard, has __11__ become strained. Richard had fallen in love with Miss Lantry, but she was leaving for Europe in two days. I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me. I told my sister, Ellen, about what had happened. To my surprise, she __13__ see eye to eye with me, __13__. Instead, she __14__ Richard to pursue his love during the day on their last date. On his way to the theater, Richard accidentally dropped the ring. While he was looking for the ring, their cab was stuck in traffic. Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it. It was at that moment __16__ Richard proposed to her. After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love. I smiled without saying a word.

Instead, she __14__ Richard to pursue his love during the day on their last date.$r$, $r$["encouraged", "declared", "satisfied", "confused"]$r$::jsonb, $r$["encouraged"]$r$::jsonb, $r$正確答案：(A)encouraged。$r$, $r${"paperNumber": 14, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "11-17"}$r$::jsonb, $r$37a33d8e5aaa809636e9917db211c080b6890c4f47fb8239f40571459acf9ccc$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$37a33d8e5aaa809636e9917db211c080b6890c4f47fb8239f40571459acf9ccc$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
I've always believed in the power of money. Over the years, I've made a million dollars and gained respect. However, my relationship with my son, Richard, has __11__ become strained. Richard had fallen in love with Miss Lantry, but she was leaving for Europe in two days. I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me. I told my sister, Ellen, about what had happened. To my surprise, she __13__ see eye to eye with me, __13__. Instead, she __14__ Richard to pursue his love during the day on their last date. On his way to the theater, Richard accidentally dropped the ring. While he was looking for the ring, their cab was stuck in traffic. Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it. It was at that moment __16__ Richard proposed to her. After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love. I smiled without saying a word.

Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it.$r$, $r$["that", "if", "since", "what"]$r$::jsonb, $r$["if"]$r$::jsonb, $r$正確答案：(B)if。$r$, $r${"paperNumber": 15, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "11-17"}$r$::jsonb, $r$6428f436e88e7a35d50631418069cdd2241358fb0e2fd77c6bd14a655a46d2f6$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6428f436e88e7a35d50631418069cdd2241358fb0e2fd77c6bd14a655a46d2f6$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
I've always believed in the power of money. Over the years, I've made a million dollars and gained respect. However, my relationship with my son, Richard, has __11__ become strained. Richard had fallen in love with Miss Lantry, but she was leaving for Europe in two days. I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me. I told my sister, Ellen, about what had happened. To my surprise, she __13__ see eye to eye with me, __13__. Instead, she __14__ Richard to pursue his love during the day on their last date. On his way to the theater, Richard accidentally dropped the ring. While he was looking for the ring, their cab was stuck in traffic. Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it. It was at that moment __16__ Richard proposed to her. After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love. I smiled without saying a word.

It was at that moment __16__ Richard proposed to her.$r$, $r$["that", "what", "when", "which"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(A)that。$r$, $r${"paperNumber": 16, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "11-17"}$r$::jsonb, $r$2cbfa31baf97a8515c78c23a7f8dc987e0a0417d74cf199270d02ea85ff19daf$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2cbfa31baf97a8515c78c23a7f8dc987e0a0417d74cf199270d02ea85ff19daf$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
I've always believed in the power of money. Over the years, I've made a million dollars and gained respect. However, my relationship with my son, Richard, has __11__ become strained. Richard had fallen in love with Miss Lantry, but she was leaving for Europe in two days. I suggested that Richard "buy" time because he was about to miss an opportunity to express himself, but he disagree __12__ me. I told my sister, Ellen, about what had happened. To my surprise, she __13__ see eye to eye with me, __13__. Instead, she __14__ Richard to pursue his love during the day on their last date. On his way to the theater, Richard accidentally dropped the ring. While he was looking for the ring, their cab was stuck in traffic. Waiting for the driver to solve the problem, Miss Lantry became curious about the ring and asked Richard __15__ she could take a look at it. It was at that moment __16__ Richard proposed to her. After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love. I smiled without saying a word.

After being informed of the couple's engagement, I was greeted by a few special guests who __17__ to cause the traffic jam so Richard could express his love.$r$, $r$["was hired", "has hired", "had hired", "had been hired"]$r$::jsonb, $r$["had been hired"]$r$::jsonb, $r$正確答案：(D)had been hired。$r$, $r${"paperNumber": 17, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "11-17"}$r$::jsonb, $r$1aedf1f7ba61b1608b0a9a462327e695be6b1324b0c372cb40c6eefe96003ed9$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1aedf1f7ba61b1608b0a9a462327e695be6b1324b0c372cb40c6eefe96003ed9$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise.$r$, $r$["functions", "conditions", "subtraction", "confusions"]$r$::jsonb, $r$["conditions"]$r$::jsonb, $r$正確答案：(B)conditions。$r$, $r${"paperNumber": 18, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$d0d6806f8683c7b498ce2746776369d7013b94f5270532ead4c093a4ae317267$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d0d6806f8683c7b498ce2746776369d7013b94f5270532ead4c093a4ae317267$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors.$r$, $r$["of", "with", "to", "from"]$r$::jsonb, $r$["to"]$r$::jsonb, $r$正確答案：(C)to。$r$, $r${"paperNumber": 19, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$34ac73ea7f3c4048a965d67dce60d74a117bd5f4dee2a33be6f4870b13f63d53$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$34ac73ea7f3c4048a965d67dce60d74a117bd5f4dee2a33be6f4870b13f63d53$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.$r$, $r$["providing; for", "announcing; to", "devoting; to", "applying; for"]$r$::jsonb, $r$["providing; for"]$r$::jsonb, $r$正確答案：(A)providing; for。$r$, $r${"paperNumber": 20, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$311b609e84c0813fa8344dc0bbe29ed08b72ee10e2f5c984a69f5ce66d50d5bd$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$311b609e84c0813fa8344dc0bbe29ed08b72ee10e2f5c984a69f5ce66d50d5bd$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

People have long known that our brain is responsible for sending messages, including __21__ we feel while eating.$r$, $r$["what", "which", "when", "how"]$r$::jsonb, $r$["how"]$r$::jsonb, $r$正確答案：(D)how。$r$, $r${"paperNumber": 21, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$eda7d782019bd9b6d38ebd6d0387752e6e1179252928016cb9b0918cbde33e85$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eda7d782019bd9b6d38ebd6d0387752e6e1179252928016cb9b0918cbde33e85$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience.$r$, $r$["to", "like", "as", "than"]$r$::jsonb, $r$["as"]$r$::jsonb, $r$正確答案：(C)as。$r$, $r${"paperNumber": 22, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$1a1433f6c6a914e0f6b38e81cd419c965e01a32110fa0627e7c828652fd878d9$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a1433f6c6a914e0f6b38e81cd419c965e01a32110fa0627e7c828652fd878d9$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

__23__, people eat with their eyes as well.$r$, $r$["In addition", "By contrast", "For a start", "As a result"]$r$::jsonb, $r$["In addition"]$r$::jsonb, $r$正確答案：(A)In addition。$r$, $r${"paperNumber": 23, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$cc2a43b585f3e074d497796e41f6c244e90ba39bef0032ebbbbe7a8db727516b$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cc2a43b585f3e074d497796e41f6c244e90ba39bef0032ebbbbe7a8db727516b$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

That's why we __24__ food with bright colors.$r$, $r$["are used to eat", "are used to eating", "used to eat", "used to have eaten"]$r$::jsonb, $r$["are used to eating"]$r$::jsonb, $r$正確答案：(B)are used to eating。$r$, $r${"paperNumber": 24, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$0d9663da71ee8c47c1571c29d816453e6531527b61d062ab93e25fde29385aef$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0d9663da71ee8c47c1571c29d816453e6531527b61d062ab93e25fde29385aef$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
People frequently complain about in-flight meals, but this is not the airlines' fault. Based on the studies, the __18__ in the cabin make your food taste "special" because our organs become less sensitive __19__ different flavors. Worse, food tastes bland because our attention may be distracted by cabin noise. To address this issue, airlines have thought of several solutions, including adding more savory foods to the meal and __20__ nasal spray __20__ passengers.

However, these are not the only solutions. People have long known that our brain is responsible for sending messages, including __21__ we feel while eating. If we could have as much dopamine and endorphin, which are the chemicals that make humans feel good, __22__ we do on the ground, an in-flight meal could be another wonderful experience. Many of the "happy chemicals" are found in foods such as chicken, duck, seafood, soybeans, and dairy. __23__, people eat with their eyes as well. That's why we __24__ food with bright colors. From the studies, we could know that people eat more in restaurants which are painted red because the color raises people's blood pressure, which increases their desire to eat. Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food. After all, your appetite is influenced by a variety of factors.

Next time you have an in-flight meal, try not to __25__ the chef __25__ the unusual flavor of the food.$r$, $r$["orbit; around", "expose; to", "offend; by", "blame; for"]$r$::jsonb, $r$["blame; for"]$r$::jsonb, $r$正確答案：(D)blame; for。$r$, $r${"paperNumber": 25, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "18-25"}$r$::jsonb, $r$c41595acb2eebbc97ce323e4871df99141f2ec38d0442afbf40613acfde59c5c$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c41595acb2eebbc97ce323e4871df99141f2ec38d0442afbf40613acfde59c5c$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

He __26__ being a professional skater since he was a child.$r$, $r$["had risen to his feet", "had had his heart set on", "had gotten rid of", "had looked out for"]$r$::jsonb, $r$["had had his heart set on"]$r$::jsonb, $r$正確答案：(B)had had his heart set on。$r$, $r${"paperNumber": 26, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$52fa9add427a1a186f14d19dc011d40b9641f5845787ec9477dce9a6d29b3d2a$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$52fa9add427a1a186f14d19dc011d40b9641f5845787ec9477dce9a6d29b3d2a$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

__27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating.$r$, $r$["All of", "Many", "Little", "Few"]$r$::jsonb, $r$["Few"]$r$::jsonb, $r$正確答案：(D)Few。$r$, $r${"paperNumber": 27, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$d2d86429bc2b2b04df0c301f18528070301394035400bd341dd1a3006ddce591$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2d86429bc2b2b04df0c301f18528070301394035400bd341dd1a3006ddce591$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

Hanyu has a remarkable accomplishment due to his talent and __28__.$r$, $r$["dedication", "indication", "revolution", "assumption"]$r$::jsonb, $r$["dedication"]$r$::jsonb, $r$正確答案：(A)dedication。$r$, $r${"paperNumber": 28, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$bd99d213feb077d4cb639587ed93a46df70127380be9aa8b4e16a80bc72c534b$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bd99d213feb077d4cb639587ed93a46df70127380be9aa8b4e16a80bc72c534b$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

He advanced the sport __29__ moves and achievements that changed the history of skating.$r$, $r$["to", "for", "with", "against"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(C)with。$r$, $r${"paperNumber": 29, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$06b3c3d44de9ee4786a27172948bffa070a29a6e3cefd09d176f0dc9c686851d$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$06b3c3d44de9ee4786a27172948bffa070a29a6e3cefd09d176f0dc9c686851d$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise.$r$, $r$["hold", "held", "holding", "to hold"]$r$::jsonb, $r$["hold"]$r$::jsonb, $r$正確答案：(A)hold。$r$, $r${"paperNumber": 30, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$529c94e131e6a781390c7ec26178470a26895a1d147b6cb778bc9fa34d4abf92$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$529c94e131e6a781390c7ec26178470a26895a1d147b6cb778bc9fa34d4abf92$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

__31__ world records one after another, he has also won seven medals at the world finals.$r$, $r$["Break", "Broken", "To break", "Having broken"]$r$::jsonb, $r$["Having broken"]$r$::jsonb, $r$正確答案：(D)Having broken。$r$, $r${"paperNumber": 31, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$a50445d2d350f24cd5af27913c878c7e7362d91cb548972638452a734bbe1f94$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a50445d2d350f24cd5af27913c878c7e7362d91cb548972638452a734bbe1f94$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

However, he never __32__ his abilities.$r$, $r$["makes his way to", "takes pride in", "runs out of", "comes up with"]$r$::jsonb, $r$["takes pride in"]$r$::jsonb, $r$正確答案：(B)takes pride in。$r$, $r${"paperNumber": 32, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$fbfc650e852f53d12d1e5cdae4c08e6cd0a6b93df9650aeaf62247ed2ddc8636$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fbfc650e852f53d12d1e5cdae4c08e6cd0a6b93df9650aeaf62247ed2ddc8636$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

__33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel.$r$, $r$["Despite", "Throughout", "Although", "Until"]$r$::jsonb, $r$["Although"]$r$::jsonb, $r$正確答案：(C)Although。$r$, $r${"paperNumber": 33, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$081c9bc56747db29160ebb7db2ac8ebcb74094e673f7583b5f5359e860da07df$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$081c9bc56747db29160ebb7db2ac8ebcb74094e673f7583b5f5359e860da07df$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-34 題】
The legendary Japanese skater Yuzuru Hanyu has stated that he will no longer compete in 2022 because he does not need to "seek those kinds of evaluations." He __26__ being a professional skater since he was a child. __27__ athletes aim to interest everyone, but he is the one who captures the attention by displaying the art of skating. Hanyu has a remarkable accomplishment due to his talent and __28__. He advanced the sport __29__ moves and achievements that changed the history of skating. He performs with a rare combination of grace and power that makes his competitors __30__ their breath in praise. __31__ world records one after another, he has also won seven medals at the world finals. However, he never __32__ his abilities. Instead, he seeks out difficulties. __33__ he could have won another gold medal in the 2022 Beijing Olympics simply by performing free skating, he attempted to become the first person to land a quadruple axel. Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills. "I want to keep pushing myself," he said.

Unfortunately, he failed, but this didn't stop him __34__ practicing and learning new skills.$r$, $r$["keep", "keeping", "to keep", "from keep"]$r$::jsonb, $r$["keeping"]$r$::jsonb, $r$正確答案：(B)keeping。$r$, $r${"paperNumber": 34, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "26-34"}$r$::jsonb, $r$0f989ab4f7fc76f699fe1e8097a756be8ea9234e1363830db82c5c441e7cdf03$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0f989ab4f7fc76f699fe1e8097a756be8ea9234e1363830db82c5c441e7cdf03$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 35-39 題】
People have focused more on selecting healthy foods. When it comes to washing produce, however, the situation is quite different. Some have worries about consuming ＿＿＿＿ harmful chemicals and believe that they should wash produce as soon as possible after purchasing it, whereas others believe that certain foods should not be cleaned. In fact, washing produce too soon can promote bacterial growth or cause food to __36__ faster. Experts recommend storing food and washing all produce only until you're ready to eat it. They also suggest several washing methods for produce. For example, __37__ the leafy vegetables' outermost layers, then soak and __38__ rinse the remaining parts in cool water. Before cooking, rinse each part of the broccoli and cauliflower heads by rotating them. When washing firm produce, use a toothbrush to gently __39__ produce under running water to get rid of the dirt. You might wash smarter and eat healthier if you keep these methods in mind.$r$, $r$[]$r$::jsonb, $r$["potentially"]$r$::jsonb, $r$正確答案：potentially。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["potentially"]}], "wordBank": ["(A) scrub", "(B) remove", "(C) spoil", "(D) typically", "(AB) potentially", "(AC) thoroughly"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$868f6536d8841997e6e4951da344fab4fce72e972adc5d4713e401ab6dfd9276$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$868f6536d8841997e6e4951da344fab4fce72e972adc5d4713e401ab6dfd9276$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 35-39 題】
People have focused more on selecting healthy foods. When it comes to washing produce, however, the situation is quite different. Some have worries about consuming __35__ harmful chemicals and believe that they should wash produce as soon as possible after purchasing it, whereas others believe that certain foods should not be cleaned. In fact, washing produce too soon can promote bacterial growth or cause food to ＿＿＿＿ faster. Experts recommend storing food and washing all produce only until you're ready to eat it. They also suggest several washing methods for produce. For example, __37__ the leafy vegetables' outermost layers, then soak and __38__ rinse the remaining parts in cool water. Before cooking, rinse each part of the broccoli and cauliflower heads by rotating them. When washing firm produce, use a toothbrush to gently __39__ produce under running water to get rid of the dirt. You might wash smarter and eat healthier if you keep these methods in mind.$r$, $r$[]$r$::jsonb, $r$["spoil"]$r$::jsonb, $r$正確答案：spoil。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["spoil"]}], "wordBank": ["(A) scrub", "(B) remove", "(C) spoil", "(D) typically", "(AB) potentially", "(AC) thoroughly"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$c99631e1f8b23bdb6c49f55dcab63ea596e26e840baa6054d32480c5f520f005$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c99631e1f8b23bdb6c49f55dcab63ea596e26e840baa6054d32480c5f520f005$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 35-39 題】
People have focused more on selecting healthy foods. When it comes to washing produce, however, the situation is quite different. Some have worries about consuming __35__ harmful chemicals and believe that they should wash produce as soon as possible after purchasing it, whereas others believe that certain foods should not be cleaned. In fact, washing produce too soon can promote bacterial growth or cause food to __36__ faster. Experts recommend storing food and washing all produce only until you're ready to eat it. They also suggest several washing methods for produce. For example, ＿＿＿＿ the leafy vegetables' outermost layers, then soak and __38__ rinse the remaining parts in cool water. Before cooking, rinse each part of the broccoli and cauliflower heads by rotating them. When washing firm produce, use a toothbrush to gently __39__ produce under running water to get rid of the dirt. You might wash smarter and eat healthier if you keep these methods in mind.$r$, $r$[]$r$::jsonb, $r$["remove"]$r$::jsonb, $r$正確答案：remove。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["remove"]}], "wordBank": ["(A) scrub", "(B) remove", "(C) spoil", "(D) typically", "(AB) potentially", "(AC) thoroughly"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$f0a8a003108aa8786952d73ad7df504b4dcaeadfac9a0ca389e06c8998eed3b7$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f0a8a003108aa8786952d73ad7df504b4dcaeadfac9a0ca389e06c8998eed3b7$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 35-39 題】
People have focused more on selecting healthy foods. When it comes to washing produce, however, the situation is quite different. Some have worries about consuming __35__ harmful chemicals and believe that they should wash produce as soon as possible after purchasing it, whereas others believe that certain foods should not be cleaned. In fact, washing produce too soon can promote bacterial growth or cause food to __36__ faster. Experts recommend storing food and washing all produce only until you're ready to eat it. They also suggest several washing methods for produce. For example, __37__ the leafy vegetables' outermost layers, then soak and ＿＿＿＿ rinse the remaining parts in cool water. Before cooking, rinse each part of the broccoli and cauliflower heads by rotating them. When washing firm produce, use a toothbrush to gently __39__ produce under running water to get rid of the dirt. You might wash smarter and eat healthier if you keep these methods in mind.$r$, $r$[]$r$::jsonb, $r$["thoroughly"]$r$::jsonb, $r$正確答案：thoroughly。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["thoroughly"]}], "wordBank": ["(A) scrub", "(B) remove", "(C) spoil", "(D) typically", "(AB) potentially", "(AC) thoroughly"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$6ecea71af81144e811e18fdfc44f285e43b6cb9cbbdaea3715bfb62c7ba93e90$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6ecea71af81144e811e18fdfc44f285e43b6cb9cbbdaea3715bfb62c7ba93e90$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 35-39 題】
People have focused more on selecting healthy foods. When it comes to washing produce, however, the situation is quite different. Some have worries about consuming __35__ harmful chemicals and believe that they should wash produce as soon as possible after purchasing it, whereas others believe that certain foods should not be cleaned. In fact, washing produce too soon can promote bacterial growth or cause food to __36__ faster. Experts recommend storing food and washing all produce only until you're ready to eat it. They also suggest several washing methods for produce. For example, __37__ the leafy vegetables' outermost layers, then soak and __38__ rinse the remaining parts in cool water. Before cooking, rinse each part of the broccoli and cauliflower heads by rotating them. When washing firm produce, use a toothbrush to gently ＿＿＿＿ produce under running water to get rid of the dirt. You might wash smarter and eat healthier if you keep these methods in mind.$r$, $r$[]$r$::jsonb, $r$["scrub"]$r$::jsonb, $r$正確答案：scrub。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["scrub"]}], "wordBank": ["(A) scrub", "(B) remove", "(C) spoil", "(D) typically", "(AB) potentially", "(AC) thoroughly"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$3e92f32e6148675f2d4500843f002a43a428258cf64aef1c07f4dbe02f5fa08c$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3e92f32e6148675f2d4500843f002a43a428258cf64aef1c07f4dbe02f5fa08c$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 40-43 題】
A girl named Goldilocks entered the home of a bear family. She ate their porridge. However, the first bowl was too hot, while the second was too cold. She finished the third bowl because it was the perfect temperature. The Goldilocks principle is derived from this story. The "just right" Goldilocks principle ＿＿＿＿ striking a balance between extremes. You can apply this concept when attempting to master a skill. The most difficult aspect of learning a new skill is staying motivated without becoming bored or __41__. This is where Goldilocks's lesson __42__. The best thing to do is to practice at a level that is only slightly above your current level of ability. Then, progress will feel within your grasp. According to studies, babies learn best when they are __43__ at the appropriate level. Anything that is too simple or too difficult for a baby's mind gets ignored.$r$, $r$[]$r$::jsonb, $r$["refers to"]$r$::jsonb, $r$正確答案：refers to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["refers to"]}], "wordBank": ["(A) thumbs through", "(B) refers to", "(C) comes in", "(D) stimulated", "(AB) recognized", "(AC) discouraged"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$ea0a0f99c0ed0b5b7d5584987273e78a9b77362ac242a5c788ddaae6d740d0e0$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea0a0f99c0ed0b5b7d5584987273e78a9b77362ac242a5c788ddaae6d740d0e0$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 40-43 題】
A girl named Goldilocks entered the home of a bear family. She ate their porridge. However, the first bowl was too hot, while the second was too cold. She finished the third bowl because it was the perfect temperature. The Goldilocks principle is derived from this story. The "just right" Goldilocks principle __40__ striking a balance between extremes. You can apply this concept when attempting to master a skill. The most difficult aspect of learning a new skill is staying motivated without becoming bored or ＿＿＿＿. This is where Goldilocks's lesson __42__. The best thing to do is to practice at a level that is only slightly above your current level of ability. Then, progress will feel within your grasp. According to studies, babies learn best when they are __43__ at the appropriate level. Anything that is too simple or too difficult for a baby's mind gets ignored.$r$, $r$[]$r$::jsonb, $r$["discouraged"]$r$::jsonb, $r$正確答案：discouraged。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["discouraged"]}], "wordBank": ["(A) thumbs through", "(B) refers to", "(C) comes in", "(D) stimulated", "(AB) recognized", "(AC) discouraged"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$f969d1868416fc2861c3da276250a2d91e34624f952bc02990006a6f5de4bd92$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f969d1868416fc2861c3da276250a2d91e34624f952bc02990006a6f5de4bd92$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 40-43 題】
A girl named Goldilocks entered the home of a bear family. She ate their porridge. However, the first bowl was too hot, while the second was too cold. She finished the third bowl because it was the perfect temperature. The Goldilocks principle is derived from this story. The "just right" Goldilocks principle __40__ striking a balance between extremes. You can apply this concept when attempting to master a skill. The most difficult aspect of learning a new skill is staying motivated without becoming bored or __41__. This is where Goldilocks's lesson ＿＿＿＿. The best thing to do is to practice at a level that is only slightly above your current level of ability. Then, progress will feel within your grasp. According to studies, babies learn best when they are __43__ at the appropriate level. Anything that is too simple or too difficult for a baby's mind gets ignored.$r$, $r$[]$r$::jsonb, $r$["comes in"]$r$::jsonb, $r$正確答案：comes in。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["comes in"]}], "wordBank": ["(A) thumbs through", "(B) refers to", "(C) comes in", "(D) stimulated", "(AB) recognized", "(AC) discouraged"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$8c3114448c8e27218c79cf8212268e7b7bbff3bb359266a8bd1f97c2be4f207a$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c3114448c8e27218c79cf8212268e7b7bbff3bb359266a8bd1f97c2be4f207a$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 40-43 題】
A girl named Goldilocks entered the home of a bear family. She ate their porridge. However, the first bowl was too hot, while the second was too cold. She finished the third bowl because it was the perfect temperature. The Goldilocks principle is derived from this story. The "just right" Goldilocks principle __40__ striking a balance between extremes. You can apply this concept when attempting to master a skill. The most difficult aspect of learning a new skill is staying motivated without becoming bored or __41__. This is where Goldilocks's lesson __42__. The best thing to do is to practice at a level that is only slightly above your current level of ability. Then, progress will feel within your grasp. According to studies, babies learn best when they are ＿＿＿＿ at the appropriate level. Anything that is too simple or too difficult for a baby's mind gets ignored.$r$, $r$[]$r$::jsonb, $r$["stimulated"]$r$::jsonb, $r$正確答案：stimulated。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["stimulated"]}], "wordBank": ["(A) thumbs through", "(B) refers to", "(C) comes in", "(D) stimulated", "(AB) recognized", "(AC) discouraged"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$377fc9e9989f284a94e496784ffa6ccf9cb06e2b1c6ea48013cfdda92f605411$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$377fc9e9989f284a94e496784ffa6ccf9cb06e2b1c6ea48013cfdda92f605411$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-47 題】
People have been fascinated by outer space. Let's take a look at space exploration and some of our greatest accomplishments. The space age began on October 4, 1957, with the launch of Sputnik I. It was the first man-made object to ＿＿＿＿ beyond Earth's atmosphere. For the first 21 days, the __45__ circled Earth and sent back data before exploding on reentry three months later. In 1969, the Apollo 11 __46__ launched and sent three American astronauts to the moon. In 1990, the Hubble Space Telescope made its debut. It is one of the most adaptable telescopes in the world. It is still in use today, having been there for more than three decades. In 1998, astronauts began gradually assembling the International Space Station in orbit. Shuttles carried the pieces up. People started to __47__ the James Webb Space Telescope, which was then launched in 2021 and was named after a male official, the former head of NASA.$r$, $r$[]$r$::jsonb, $r$["pass"]$r$::jsonb, $r$正確答案：pass。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["pass"]}], "wordBank": ["(A) past", "(B) pass", "(C) construct", "(D) mission", "(AB) era", "(AC) satellite"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$266f6aa61041e4375ea250a9a9a815495f6fdd36f495266e62111ecfeef2d4b6$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$266f6aa61041e4375ea250a9a9a815495f6fdd36f495266e62111ecfeef2d4b6$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-47 題】
People have been fascinated by outer space. Let's take a look at space exploration and some of our greatest accomplishments. The space age began on October 4, 1957, with the launch of Sputnik I. It was the first man-made object to __44__ beyond Earth's atmosphere. For the first 21 days, the ＿＿＿＿ circled Earth and sent back data before exploding on reentry three months later. In 1969, the Apollo 11 __46__ launched and sent three American astronauts to the moon. In 1990, the Hubble Space Telescope made its debut. It is one of the most adaptable telescopes in the world. It is still in use today, having been there for more than three decades. In 1998, astronauts began gradually assembling the International Space Station in orbit. Shuttles carried the pieces up. People started to __47__ the James Webb Space Telescope, which was then launched in 2021 and was named after a male official, the former head of NASA.$r$, $r$[]$r$::jsonb, $r$["satellite"]$r$::jsonb, $r$正確答案：satellite。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["satellite"]}], "wordBank": ["(A) past", "(B) pass", "(C) construct", "(D) mission", "(AB) era", "(AC) satellite"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$c452fbe2c71aec3d3609b53bcdeec27b786c993da6368bb650da740ad9fddcfa$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c452fbe2c71aec3d3609b53bcdeec27b786c993da6368bb650da740ad9fddcfa$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-47 題】
People have been fascinated by outer space. Let's take a look at space exploration and some of our greatest accomplishments. The space age began on October 4, 1957, with the launch of Sputnik I. It was the first man-made object to __44__ beyond Earth's atmosphere. For the first 21 days, the __45__ circled Earth and sent back data before exploding on reentry three months later. In 1969, the Apollo 11 ＿＿＿＿ launched and sent three American astronauts to the moon. In 1990, the Hubble Space Telescope made its debut. It is one of the most adaptable telescopes in the world. It is still in use today, having been there for more than three decades. In 1998, astronauts began gradually assembling the International Space Station in orbit. Shuttles carried the pieces up. People started to __47__ the James Webb Space Telescope, which was then launched in 2021 and was named after a male official, the former head of NASA.$r$, $r$[]$r$::jsonb, $r$["mission"]$r$::jsonb, $r$正確答案：mission。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["mission"]}], "wordBank": ["(A) past", "(B) pass", "(C) construct", "(D) mission", "(AB) era", "(AC) satellite"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$e8d1b28c8e7e1562e533aa59f335a927f0791adf23afa1b6db5efeac151fcac5$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8d1b28c8e7e1562e533aa59f335a927f0791adf23afa1b6db5efeac151fcac5$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-47 題】
People have been fascinated by outer space. Let's take a look at space exploration and some of our greatest accomplishments. The space age began on October 4, 1957, with the launch of Sputnik I. It was the first man-made object to __44__ beyond Earth's atmosphere. For the first 21 days, the __45__ circled Earth and sent back data before exploding on reentry three months later. In 1969, the Apollo 11 __46__ launched and sent three American astronauts to the moon. In 1990, the Hubble Space Telescope made its debut. It is one of the most adaptable telescopes in the world. It is still in use today, having been there for more than three decades. In 1998, astronauts began gradually assembling the International Space Station in orbit. Shuttles carried the pieces up. People started to ＿＿＿＿ the James Webb Space Telescope, which was then launched in 2021 and was named after a male official, the former head of NASA.$r$, $r$[]$r$::jsonb, $r$["construct"]$r$::jsonb, $r$正確答案：construct。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["construct"]}], "wordBank": ["(A) past", "(B) pass", "(C) construct", "(D) mission", "(AB) era", "(AC) satellite"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$5435ec11583557cb5e7dca88da9bac3db14a2b7c0c8cbb584cad14b1d12e4e60$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5435ec11583557cb5e7dca88da9bac3db14a2b7c0c8cbb584cad14b1d12e4e60$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 48-52 題】
Our planet faces numerous environmental challenges. It's only natural for people to be concerned about the world's future. For some people, these concerns can increase into a more serious ＿＿＿＿ phenomenon known as climate anxiety. Climate anxiety, also known as ecoanxiety, is a fear of environmental issues. In 2021, researchers __49__ residents in ten countries and discovered something. About 45 percent of people aged 16 to 25 experienced daily negative emotions __50__ by environmental concerns. There are so many problems in our world that it's no surprise that people feel this way. However, we should make an effort not to let negative thoughts rule our lives. We must __51__ for our mental health while also positively influencing others and our surroundings. There are some steps you can take if you are depressed about the problems facing our world. To begin, you can improve your mood by doing exercises or outdoor __52__ activities such as running or cycling. Also, try interacting with people in the surrounding areas. Even talking about your negative feelings with friends can help relieve stress.$r$, $r$[]$r$::jsonb, $r$["psychological"]$r$::jsonb, $r$正確答案：psychological。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["psychological"]}], "wordBank": ["(A) psychological", "(B) physical", "(C) brought on", "(D) take action", "(AB) burn up", "(AC) surveyed"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$5ac65c1da63f491ddb6888eb95a44ee53ddc3ffe132bdbb61c911d0a5f668ba1$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5ac65c1da63f491ddb6888eb95a44ee53ddc3ffe132bdbb61c911d0a5f668ba1$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 48-52 題】
Our planet faces numerous environmental challenges. It's only natural for people to be concerned about the world's future. For some people, these concerns can increase into a more serious __48__ phenomenon known as climate anxiety. Climate anxiety, also known as ecoanxiety, is a fear of environmental issues. In 2021, researchers ＿＿＿＿ residents in ten countries and discovered something. About 45 percent of people aged 16 to 25 experienced daily negative emotions __50__ by environmental concerns. There are so many problems in our world that it's no surprise that people feel this way. However, we should make an effort not to let negative thoughts rule our lives. We must __51__ for our mental health while also positively influencing others and our surroundings. There are some steps you can take if you are depressed about the problems facing our world. To begin, you can improve your mood by doing exercises or outdoor __52__ activities such as running or cycling. Also, try interacting with people in the surrounding areas. Even talking about your negative feelings with friends can help relieve stress.$r$, $r$[]$r$::jsonb, $r$["surveyed"]$r$::jsonb, $r$正確答案：surveyed。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["surveyed"]}], "wordBank": ["(A) psychological", "(B) physical", "(C) brought on", "(D) take action", "(AB) burn up", "(AC) surveyed"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$f204879dd5d2db1f684789450de5a2afbd4f84de2a40fe3234f0d996a909dc59$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f204879dd5d2db1f684789450de5a2afbd4f84de2a40fe3234f0d996a909dc59$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 48-52 題】
Our planet faces numerous environmental challenges. It's only natural for people to be concerned about the world's future. For some people, these concerns can increase into a more serious __48__ phenomenon known as climate anxiety. Climate anxiety, also known as ecoanxiety, is a fear of environmental issues. In 2021, researchers __49__ residents in ten countries and discovered something. About 45 percent of people aged 16 to 25 experienced daily negative emotions ＿＿＿＿ by environmental concerns. There are so many problems in our world that it's no surprise that people feel this way. However, we should make an effort not to let negative thoughts rule our lives. We must __51__ for our mental health while also positively influencing others and our surroundings. There are some steps you can take if you are depressed about the problems facing our world. To begin, you can improve your mood by doing exercises or outdoor __52__ activities such as running or cycling. Also, try interacting with people in the surrounding areas. Even talking about your negative feelings with friends can help relieve stress.$r$, $r$[]$r$::jsonb, $r$["brought on"]$r$::jsonb, $r$正確答案：brought on。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["brought on"]}], "wordBank": ["(A) psychological", "(B) physical", "(C) brought on", "(D) take action", "(AB) burn up", "(AC) surveyed"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$109932cf3dc452660e6c331039e2fed2eb1eedc2eb133096769463c1536d5524$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$109932cf3dc452660e6c331039e2fed2eb1eedc2eb133096769463c1536d5524$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 48-52 題】
Our planet faces numerous environmental challenges. It's only natural for people to be concerned about the world's future. For some people, these concerns can increase into a more serious __48__ phenomenon known as climate anxiety. Climate anxiety, also known as ecoanxiety, is a fear of environmental issues. In 2021, researchers __49__ residents in ten countries and discovered something. About 45 percent of people aged 16 to 25 experienced daily negative emotions __50__ by environmental concerns. There are so many problems in our world that it's no surprise that people feel this way. However, we should make an effort not to let negative thoughts rule our lives. We must ＿＿＿＿ for our mental health while also positively influencing others and our surroundings. There are some steps you can take if you are depressed about the problems facing our world. To begin, you can improve your mood by doing exercises or outdoor __52__ activities such as running or cycling. Also, try interacting with people in the surrounding areas. Even talking about your negative feelings with friends can help relieve stress.$r$, $r$[]$r$::jsonb, $r$["take action"]$r$::jsonb, $r$正確答案：take action。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["take action"]}], "wordBank": ["(A) psychological", "(B) physical", "(C) brought on", "(D) take action", "(AB) burn up", "(AC) surveyed"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$83b9d9faab218739f0bb016978befb71c45f2566686053c6fe294e0895f5cf41$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$83b9d9faab218739f0bb016978befb71c45f2566686053c6fe294e0895f5cf41$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 48-52 題】
Our planet faces numerous environmental challenges. It's only natural for people to be concerned about the world's future. For some people, these concerns can increase into a more serious __48__ phenomenon known as climate anxiety. Climate anxiety, also known as ecoanxiety, is a fear of environmental issues. In 2021, researchers __49__ residents in ten countries and discovered something. About 45 percent of people aged 16 to 25 experienced daily negative emotions __50__ by environmental concerns. There are so many problems in our world that it's no surprise that people feel this way. However, we should make an effort not to let negative thoughts rule our lives. We must __51__ for our mental health while also positively influencing others and our surroundings. There are some steps you can take if you are depressed about the problems facing our world. To begin, you can improve your mood by doing exercises or outdoor ＿＿＿＿ activities such as running or cycling. Also, try interacting with people in the surrounding areas. Even talking about your negative feelings with friends can help relieve stress.$r$, $r$[]$r$::jsonb, $r$["physical"]$r$::jsonb, $r$正確答案：physical。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["physical"]}], "wordBank": ["(A) psychological", "(B) physical", "(C) brought on", "(D) take action", "(AB) burn up", "(AC) surveyed"], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$2e6ee5344d78e9490545545dda30e45833c2f9f190fc0ecddb5e021262fc8d99$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2e6ee5344d78e9490545545dda30e45833c2f9f190fc0ecddb5e021262fc8d99$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-56 題】
Afternoon tea, also known as "low tea," is usually served in the mid-afternoon and is served on low tables. __53__ Women, especially those from high-class society, enjoyed it more frequently than men. High tea was much more of a working-class family meal than an elite social gathering. They did not have the leisure time for a luxurious afternoon tea.

__54__ Low tea is traditionally served on a three-tiered tray, with the first course consisting of savories and tea sandwiches. The second course is scones with jam and cream, and sweets are last. The tiers change with each tea venue, but the order of eating remains consistent. Another thing to learn is how to pour tea. If you pour tea directly from the teapot into the cup, you will get tea leaves in your cup.

__55__ Tea etiquette dictates that you take the strainer, place it over the cup, and pour the tea through it so that the leaves stay in the strainer and not in the cup. Also, ladies should consider wearing a dress or a nice skirt and top. Men frequently wear a jacket and tie. But if you're going for tea at a casual café or restaurant, there's no need to dress up.

Last, when it comes to milk, most people prefer black tea with milk to green tea or herbal infusions without. __56__ Stir the tea back and forth, shake the spoon gently over the cup once to remove any excess tea, and place the spoon back on the saucer. After finishing the series on making a proper cup of tea, enjoy it with your thumb and index finger in the handle, then support the handle on your middle finger.

Afternoon tea, also known as "low tea," is usually served in the mid-afternoon and is served on low tables. __53__$r$, $r$["Experts of afternoon tea suggest that you dress up a little to enjoy the exquisite meal.", "Add milk first to make sure the cups don't shatter when the hot tea touched them.", "To drink tea without getting leaves in mouth is something that one should pay attetntion to.", "In contrast to high tea, there are complicated rules to follow when having low tea.", "Low tea was traditionally considered a lady's social occasion."]$r$::jsonb, $r$["Low tea was traditionally considered a lady's social occasion."]$r$::jsonb, $r$正確答案：(E)Low tea was traditionally considered a lady's social occasion.。$r$, $r${"paperNumber": 53, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "53-56"}$r$::jsonb, $r$c4e1dc17295efd6ce7792c3d42d5c5f47665889a43cc4f50994d33215482ce66$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c4e1dc17295efd6ce7792c3d42d5c5f47665889a43cc4f50994d33215482ce66$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-56 題】
Afternoon tea, also known as "low tea," is usually served in the mid-afternoon and is served on low tables. __53__ Women, especially those from high-class society, enjoyed it more frequently than men. High tea was much more of a working-class family meal than an elite social gathering. They did not have the leisure time for a luxurious afternoon tea.

__54__ Low tea is traditionally served on a three-tiered tray, with the first course consisting of savories and tea sandwiches. The second course is scones with jam and cream, and sweets are last. The tiers change with each tea venue, but the order of eating remains consistent. Another thing to learn is how to pour tea. If you pour tea directly from the teapot into the cup, you will get tea leaves in your cup.

__55__ Tea etiquette dictates that you take the strainer, place it over the cup, and pour the tea through it so that the leaves stay in the strainer and not in the cup. Also, ladies should consider wearing a dress or a nice skirt and top. Men frequently wear a jacket and tie. But if you're going for tea at a casual café or restaurant, there's no need to dress up.

Last, when it comes to milk, most people prefer black tea with milk to green tea or herbal infusions without. __56__ Stir the tea back and forth, shake the spoon gently over the cup once to remove any excess tea, and place the spoon back on the saucer. After finishing the series on making a proper cup of tea, enjoy it with your thumb and index finger in the handle, then support the handle on your middle finger.

__54__ Low tea is traditionally served on a three-tiered tray, with the first course consisting of savories and tea sandwiches.$r$, $r$["Experts of afternoon tea suggest that you dress up a little to enjoy the exquisite meal.", "Add milk first to make sure the cups don't shatter when the hot tea touched them.", "To drink tea without getting leaves in mouth is something that one should pay attetntion to.", "In contrast to high tea, there are complicated rules to follow when having low tea.", "Low tea was traditionally considered a lady's social occasion."]$r$::jsonb, $r$["In contrast to high tea, there are complicated rules to follow when having low tea."]$r$::jsonb, $r$正確答案：(D)In contrast to high tea, there are complicated rules to follow when having low tea.。$r$, $r${"paperNumber": 54, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "53-56"}$r$::jsonb, $r$78af102ae099a1796f618d4d05957a4a517d956b59a183cc311104bea1bb9f60$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78af102ae099a1796f618d4d05957a4a517d956b59a183cc311104bea1bb9f60$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-56 題】
Afternoon tea, also known as "low tea," is usually served in the mid-afternoon and is served on low tables. __53__ Women, especially those from high-class society, enjoyed it more frequently than men. High tea was much more of a working-class family meal than an elite social gathering. They did not have the leisure time for a luxurious afternoon tea.

__54__ Low tea is traditionally served on a three-tiered tray, with the first course consisting of savories and tea sandwiches. The second course is scones with jam and cream, and sweets are last. The tiers change with each tea venue, but the order of eating remains consistent. Another thing to learn is how to pour tea. If you pour tea directly from the teapot into the cup, you will get tea leaves in your cup.

__55__ Tea etiquette dictates that you take the strainer, place it over the cup, and pour the tea through it so that the leaves stay in the strainer and not in the cup. Also, ladies should consider wearing a dress or a nice skirt and top. Men frequently wear a jacket and tie. But if you're going for tea at a casual café or restaurant, there's no need to dress up.

Last, when it comes to milk, most people prefer black tea with milk to green tea or herbal infusions without. __56__ Stir the tea back and forth, shake the spoon gently over the cup once to remove any excess tea, and place the spoon back on the saucer. After finishing the series on making a proper cup of tea, enjoy it with your thumb and index finger in the handle, then support the handle on your middle finger.

__55__ Tea etiquette dictates that you take the strainer, place it over the cup, and pour the tea through it so that the leaves stay in the strainer and not in the cup.$r$, $r$["Experts of afternoon tea suggest that you dress up a little to enjoy the exquisite meal.", "Add milk first to make sure the cups don't shatter when the hot tea touched them.", "To drink tea without getting leaves in mouth is something that one should pay attetntion to.", "In contrast to high tea, there are complicated rules to follow when having low tea.", "Low tea was traditionally considered a lady's social occasion."]$r$::jsonb, $r$["To drink tea without getting leaves in mouth is something that one should pay attetntion to."]$r$::jsonb, $r$正確答案：(C)To drink tea without getting leaves in mouth is something that one should pay attetntion to.。$r$, $r${"paperNumber": 55, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "53-56"}$r$::jsonb, $r$0a1beb4abca28e5a6cb48dfad11eb7994ef6e401c08e0063e739374788dd4f90$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a1beb4abca28e5a6cb48dfad11eb7994ef6e401c08e0063e739374788dd4f90$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-56 題】
Afternoon tea, also known as "low tea," is usually served in the mid-afternoon and is served on low tables. __53__ Women, especially those from high-class society, enjoyed it more frequently than men. High tea was much more of a working-class family meal than an elite social gathering. They did not have the leisure time for a luxurious afternoon tea.

__54__ Low tea is traditionally served on a three-tiered tray, with the first course consisting of savories and tea sandwiches. The second course is scones with jam and cream, and sweets are last. The tiers change with each tea venue, but the order of eating remains consistent. Another thing to learn is how to pour tea. If you pour tea directly from the teapot into the cup, you will get tea leaves in your cup.

__55__ Tea etiquette dictates that you take the strainer, place it over the cup, and pour the tea through it so that the leaves stay in the strainer and not in the cup. Also, ladies should consider wearing a dress or a nice skirt and top. Men frequently wear a jacket and tie. But if you're going for tea at a casual café or restaurant, there's no need to dress up.

Last, when it comes to milk, most people prefer black tea with milk to green tea or herbal infusions without. __56__ Stir the tea back and forth, shake the spoon gently over the cup once to remove any excess tea, and place the spoon back on the saucer. After finishing the series on making a proper cup of tea, enjoy it with your thumb and index finger in the handle, then support the handle on your middle finger.

Last, when it comes to milk, most people prefer black tea with milk to green tea or herbal infusions without. __56__$r$, $r$["Experts of afternoon tea suggest that you dress up a little to enjoy the exquisite meal.", "Add milk first to make sure the cups don't shatter when the hot tea touched them.", "To drink tea without getting leaves in mouth is something that one should pay attetntion to.", "In contrast to high tea, there are complicated rules to follow when having low tea.", "Low tea was traditionally considered a lady's social occasion."]$r$::jsonb, $r$["Add milk first to make sure the cups don't shatter when the hot tea touched them."]$r$::jsonb, $r$正確答案：(B)Add milk first to make sure the cups don't shatter when the hot tea touched them.。$r$, $r${"paperNumber": 56, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "53-56"}$r$::jsonb, $r$539e6dc8d2bc846d9e4d882ee43430f0901b38dac2417bf27f7abef1de63fe58$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$539e6dc8d2bc846d9e4d882ee43430f0901b38dac2417bf27f7abef1de63fe58$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-59 題】
The collapse of Silicon Valley Bank and others left many of us again rushing to understand the details of the financial system. It is just very complex, so here's to explain some of the basics.

Bank stocks fell quickly and sharply, hitting midsize and smaller institutions in particular. The U.S. policymakers' have offered emergency assistance for customers of closed banks, but other financial markets still shook as well. The potential for wider fallout threatens people. When banks collapse, other people sometimes fear that their own banks and investments will follow. Even healthy banks don't keep enough cash on hand to pay out all depositors, so if too many people panic at once and pull out their money, it could result in a broader financial and economic disaster.

The Silicon Valley Bank(SVB) invested their money in government bonds, which are widely considered the safest investment. Interest rates on bonds were very low when SVB purchased them, but the interest rate has now been raised to fight growing prices. Now imagine that you want to buy bonds right now. The newer bonds are better for you because they pay out more money. Consequently, SVB could only sell bonds at a discount and take a loss when it needed to raise money to pay for customer withdrawals. This is where the crisis began. The bank claimed that they were so small that they posed little risk to the broader financial system. SVB's collapse had just proved that the banks' claims were wrong: even smaller bank failures can threaten the financial system as a whole.
註：stock 股票；債券 bond 公債；債券 interest rate 利率

In which of the following publications could people find this article?$r$, $r$["A travel guide.", "A robot instruction book.", "An economic magazine.", "A story of an economist."]$r$::jsonb, $r$["An economic magazine."]$r$::jsonb, $r$正確答案：(C)An economic magazine.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "57-59"}$r$::jsonb, $r$6392f80ec2d2753511132dafe38962abce0151fc8acd76e827124e5517ee26fe$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6392f80ec2d2753511132dafe38962abce0151fc8acd76e827124e5517ee26fe$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-59 題】
The collapse of Silicon Valley Bank and others left many of us again rushing to understand the details of the financial system. It is just very complex, so here's to explain some of the basics.

Bank stocks fell quickly and sharply, hitting midsize and smaller institutions in particular. The U.S. policymakers' have offered emergency assistance for customers of closed banks, but other financial markets still shook as well. The potential for wider fallout threatens people. When banks collapse, other people sometimes fear that their own banks and investments will follow. Even healthy banks don't keep enough cash on hand to pay out all depositors, so if too many people panic at once and pull out their money, it could result in a broader financial and economic disaster.

The Silicon Valley Bank(SVB) invested their money in government bonds, which are widely considered the safest investment. Interest rates on bonds were very low when SVB purchased them, but the interest rate has now been raised to fight growing prices. Now imagine that you want to buy bonds right now. The newer bonds are better for you because they pay out more money. Consequently, SVB could only sell bonds at a discount and take a loss when it needed to raise money to pay for customer withdrawals. This is where the crisis began. The bank claimed that they were so small that they posed little risk to the broader financial system. SVB's collapse had just proved that the banks' claims were wrong: even smaller bank failures can threaten the financial system as a whole.
註：stock 股票；債券 bond 公債；債券 interest rate 利率

What is the author's purpose in writing the passage?$r$, $r$["To entertain the readers by telling a story in economic history.", "To convey the concept of reducing losses by investing in different areas.", "To describe the collapse of the bank and explain the reasons that caused the crisis.", "To call for more attention from the government to fix the problem."]$r$::jsonb, $r$["To describe the collapse of the bank and explain the reasons that caused the crisis."]$r$::jsonb, $r$正確答案：(C)To describe the collapse of the bank and explain the reasons that caused the crisis.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "57-59"}$r$::jsonb, $r$6bc60e54ed757348fa0cb14738a57e134eda692a057ed9bda7c243f0dc7237a1$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6bc60e54ed757348fa0cb14738a57e134eda692a057ed9bda7c243f0dc7237a1$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-59 題】
The collapse of Silicon Valley Bank and others left many of us again rushing to understand the details of the financial system. It is just very complex, so here's to explain some of the basics.

Bank stocks fell quickly and sharply, hitting midsize and smaller institutions in particular. The U.S. policymakers' have offered emergency assistance for customers of closed banks, but other financial markets still shook as well. The potential for wider fallout threatens people. When banks collapse, other people sometimes fear that their own banks and investments will follow. Even healthy banks don't keep enough cash on hand to pay out all depositors, so if too many people panic at once and pull out their money, it could result in a broader financial and economic disaster.

The Silicon Valley Bank(SVB) invested their money in government bonds, which are widely considered the safest investment. Interest rates on bonds were very low when SVB purchased them, but the interest rate has now been raised to fight growing prices. Now imagine that you want to buy bonds right now. The newer bonds are better for you because they pay out more money. Consequently, SVB could only sell bonds at a discount and take a loss when it needed to raise money to pay for customer withdrawals. This is where the crisis began. The bank claimed that they were so small that they posed little risk to the broader financial system. SVB's collapse had just proved that the banks' claims were wrong: even smaller bank failures can threaten the financial system as a whole.
註：stock 股票；債券 bond 公債；債券 interest rate 利率

Which of the following can be inferred from the passage?$r$, $r$["People will calm down after pulling out their money from the bank.", "The emergency assistance offered by the government didn't work at all.", "It was the government's fault for raising interest rates, which made the bank collapse.", "People should never underestimate any small bank because they still play important roles in the economic system."]$r$::jsonb, $r$["People should never underestimate any small bank because they still play important roles in the economic system."]$r$::jsonb, $r$正確答案：(D)People should never underestimate any small bank because they still play important roles in the economic system.。$r$, $r${"paperNumber": 59, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "57-59"}$r$::jsonb, $r$3661434528ee7b37b2773e35bd7e2c4a01a0f15e6b03ae6fd34cfdd1dd941490$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3661434528ee7b37b2773e35bd7e2c4a01a0f15e6b03ae6fd34cfdd1dd941490$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 60-62 題】
Many countries continue to struggle to bring back tourism on the same scale that it was before the COVID-19 pandemic. In Taiwan, the government is offering tourists up to NT $ 90,000 to boost tourism.

If you are ready for a trip to explore the magnificent scenery in eastern Taiwan, Taroko National Park would be a must-visit. Taroko Gorge's walls are notable for reaching hundreds of meters in height. The two natural processes resulted in this rock formation. When the earth's surface's giant plates of solid rock collide, they push the land up and form mountains. Simultaneously, rainwater and rivers slowly rub large amounts of rock, resulting in deeper valleys. Tourists who want to enjoy the beauty can take the Shakadang Trail, which is nearby the Gorge and is well-known for its crystal-clear water and massive marble rocks. The trail follows the river cliff, allowing for a peaceful walk surrounded by the sound of gently flowing water. The Yanzikou Trail, also known as Swallow Grotto, is another popular tourist destination near the park. This section was named after two environmental features: the swallows that frequent the area and the indentations in the rock surface, which are frequently misinterpreted as bird nests.

If you're up to having a city tour, you might enjoy having one in Kaohsiung City. It has long been known as an industrial center, but the port city has been transformed into a budding tourist destination. Weiwuying, also known as the National Kaohsiung Center for the Arts, is a must-see on any trip to Kaohsiung. The structure's distinct appearance reminds people of a banyan forest, with the roof's curved design evoking bulging treetops. If you go a bit north from Weiwuying, you will see Weiwu Mimi Art Village, a small public-housing neighborhood full of brightly painted apartment buildings. The Wallriors Street Art Festival, which invites artists to breathe new life into Kaohsiung's old communities, helped to shape Weiwu Mimi Art Village in 2016. Next, take the Kaohsiung MRT west to Yanchengpu station to get to the Kaohsiung Port from the art village. It's a good choice to take a walk in Pier-2 Art Center near the station. The art center was a collection of warehouses, but it holds exhibitions and activities nowadays. Another great photo backdrop is the honeycomb-inspired Pop Music Center, located east of Pier-2.

There are still many other astonishing places awaiting you to explore in Taiwan. After all, the Formosa Island never disappoints any traveler.

According to the passage, which of the following is true about Taroko National Park?$r$, $r$["Because the earth's plates are too active and may pose a danger when people walk by, only two trails are open for tourists to visit.", "The Yanzikou Trail gained its name because swallows often visit it and construct their nests in the rock holes.", "Tourists can enjoy a quiet stroll alongside the river in Shakadang Trail, which is just nearby Taroko Gorge.", "The Taiwan government pays part of the cost only for people who visit Taroko National Park because it's dangerous there."]$r$::jsonb, $r$["Tourists can enjoy a quiet stroll alongside the river in Shakadang Trail, which is just nearby Taroko Gorge."]$r$::jsonb, $r$正確答案：(C)Tourists can enjoy a quiet stroll alongside the river in Shakadang Trail, which is just nearby Taroko Gorge.。$r$, $r${"paperNumber": 60, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "60-62"}$r$::jsonb, $r$fe7e0d90f601ff14899feeb845670a7507cf0ce2a365050b59069f18964c58e4$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fe7e0d90f601ff14899feeb845670a7507cf0ce2a365050b59069f18964c58e4$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 60-62 題】
Many countries continue to struggle to bring back tourism on the same scale that it was before the COVID-19 pandemic. In Taiwan, the government is offering tourists up to NT $ 90,000 to boost tourism.

If you are ready for a trip to explore the magnificent scenery in eastern Taiwan, Taroko National Park would be a must-visit. Taroko Gorge's walls are notable for reaching hundreds of meters in height. The two natural processes resulted in this rock formation. When the earth's surface's giant plates of solid rock collide, they push the land up and form mountains. Simultaneously, rainwater and rivers slowly rub large amounts of rock, resulting in deeper valleys. Tourists who want to enjoy the beauty can take the Shakadang Trail, which is nearby the Gorge and is well-known for its crystal-clear water and massive marble rocks. The trail follows the river cliff, allowing for a peaceful walk surrounded by the sound of gently flowing water. The Yanzikou Trail, also known as Swallow Grotto, is another popular tourist destination near the park. This section was named after two environmental features: the swallows that frequent the area and the indentations in the rock surface, which are frequently misinterpreted as bird nests.

If you're up to having a city tour, you might enjoy having one in Kaohsiung City. It has long been known as an industrial center, but the port city has been transformed into a budding tourist destination. Weiwuying, also known as the National Kaohsiung Center for the Arts, is a must-see on any trip to Kaohsiung. The structure's distinct appearance reminds people of a banyan forest, with the roof's curved design evoking bulging treetops. If you go a bit north from Weiwuying, you will see Weiwu Mimi Art Village, a small public-housing neighborhood full of brightly painted apartment buildings. The Wallriors Street Art Festival, which invites artists to breathe new life into Kaohsiung's old communities, helped to shape Weiwu Mimi Art Village in 2016. Next, take the Kaohsiung MRT west to Yanchengpu station to get to the Kaohsiung Port from the art village. It's a good choice to take a walk in Pier-2 Art Center near the station. The art center was a collection of warehouses, but it holds exhibitions and activities nowadays. Another great photo backdrop is the honeycomb-inspired Pop Music Center, located east of Pier-2.

There are still many other astonishing places awaiting you to explore in Taiwan. After all, the Formosa Island never disappoints any traveler.

According to the passage, which of the following pictures is the closest to the structure of Weiwuying?$r$, $r$["a cluster of trees (a banyan forest)", "honeycomb hexagons", "dark stacked blocks", "a pavilion roof structure"]$r$::jsonb, $r$["a cluster of trees (a banyan forest)"]$r$::jsonb, $r$正確答案：(A)a cluster of trees (a banyan forest)。$r$, $r${"paperNumber": 61, "paper": "明倫高中 111 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid1", "group": "60-62", "images": [{"src": "/english-1112-mid1-q61-a.png", "alt": "第 61 題圖 (A)：一叢樹木樹冠（榕樹林）"}, {"src": "/english-1112-mid1-q61-b.png", "alt": "第 61 題圖 (B)：蜂巢狀六邊形"}, {"src": "/english-1112-mid1-q61-c.png", "alt": "第 61 題圖 (C)：深色堆疊方塊"}, {"src": "/english-1112-mid1-q61-d.png", "alt": "第 61 題圖 (D)：涼亭式屋頂結構"}]}$r$::jsonb, $r$e462fb27dfc19e22f73d57902ff6efe92e3fc2af6970c5fa920ca996a88a2b71$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e462fb27dfc19e22f73d57902ff6efe92e3fc2af6970c5fa920ca996a88a2b71$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Dylan plans to visit Kaohsiung City after reading the article. He wanted to visit the port first and go counterclockwise, so he could end his trip in Weiwu Mimi Art Village. Below is Dylan's track on the map. Please mark the missing part by writing down the name of the place. (Please mark it on the answer sheet.) 註：counterclockwise 逆時鐘方向

Kaohsiung Port → Pier-2 Art Center → ＿＿＿＿ (62-2) → Weiwuying (National Kaohsiung Center for the Arts) → ＿＿＿＿ (62-1) → Weiwu Mimi Art Village.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：62-2 Pop Music Center；62-1 Weiwu Mimi Art Village。$r$, $r${"blanks": [{"answers": ["Pop Music Center"], "hint": "62-2", "points": 0.5}, {"answers": ["Weiwu Mimi Art Village"], "hint": "62-1", "points": 0.5}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考", "images": [{"src": "/english-1112-mid1-q62-map.png", "alt": "第 62 題圖：Dylan 的高雄市旅遊路線圖（高雄港 → 駁二藝術特區 → 62-2 → 衛武營 → 62-1 → 衛武迷迷村）"}]}$r$::jsonb, $r$5cedf0292fd08621cacdcdf6b6a51ccdbf722400d11e15dd9c083631bf81daf5$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5cedf0292fd08621cacdcdf6b6a51ccdbf722400d11e15dd9c083631bf81daf5$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$John was ＿＿＿＿ of his drawing and decided to display it at the school fair.$r$, $r$[]$r$::jsonb, $r$["proud"]$r$::jsonb, $r$正確答案：proud。$r$, $r${"blanks": [{"hint": "p___d", "points": 1, "answers": ["proud"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$5156d4707918786fce7073f7c0d2eceea0be7e793734e579c5e6051641da9e66$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5156d4707918786fce7073f7c0d2eceea0be7e793734e579c5e6051641da9e66$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$At 22, Howard was the youngest world ＿＿＿＿ winning the gold medal in the history of the game.$r$, $r$[]$r$::jsonb, $r$["champion"]$r$::jsonb, $r$正確答案：champion。$r$, $r${"blanks": [{"hint": "c______n", "points": 1, "answers": ["champion"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$6408068b8f29ac3c63e5f3876826aafa741fccdc1b725f1f252968cf30cd8e14$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6408068b8f29ac3c63e5f3876826aafa741fccdc1b725f1f252968cf30cd8e14$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Instead of being ＿＿＿＿ by the bad news, Julia chose to look on the bright side.$r$, $r$[]$r$::jsonb, $r$["affected"]$r$::jsonb, $r$正確答案：affected。$r$, $r${"blanks": [{"hint": "a_____ted", "points": 1, "answers": ["affected"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$aa33f1c7bd6a96571babba85a5ff0a591e37a4171ce964b63bad141b12b0db2b$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aa33f1c7bd6a96571babba85a5ff0a591e37a4171ce964b63bad141b12b0db2b$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The report, which was written by the leader of the labor union, ＿＿＿＿ against tax increases.$r$, $r$[]$r$::jsonb, $r$["argued"]$r$::jsonb, $r$正確答案：argued。$r$, $r${"blanks": [{"hint": "a___ed", "points": 1, "answers": ["argued"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$1cbff1fc963b5342531cf9d33cdf692e995ea57fbe481cbf883fdde1ad4a6688$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1cbff1fc963b5342531cf9d33cdf692e995ea57fbe481cbf883fdde1ad4a6688$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$There is a chance of getting ＿＿＿＿ in almost every sport, which is why warm-ups are necessary.$r$, $r$[]$r$::jsonb, $r$["injured"]$r$::jsonb, $r$正確答案：injured。$r$, $r${"blanks": [{"hint": "i____ed", "points": 1, "answers": ["injured"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$88e0173c0a3873dd41ca8874e43bc08efa273fed9bc38a833ede081b39af83b5$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$88e0173c0a3873dd41ca8874e43bc08efa273fed9bc38a833ede081b39af83b5$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The country nearby has ignored all our ＿＿＿＿, so we consider these attacks to be a sign of war.$r$, $r$[]$r$::jsonb, $r$["warnings"]$r$::jsonb, $r$正確答案：warnings。$r$, $r${"blanks": [{"hint": "w_____gs", "points": 1, "answers": ["warnings"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$ac4479d268df4444a05f2d5b340b7038b885178f55775260dec12c38b84157a7$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ac4479d268df4444a05f2d5b340b7038b885178f55775260dec12c38b84157a7$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The workers refused to go to work yesterday, but all airports in the country are working ＿＿＿＿ today.$r$, $r$[]$r$::jsonb, $r$["normally"]$r$::jsonb, $r$正確答案：normally。$r$, $r${"blanks": [{"hint": "n______y", "points": 1, "answers": ["normally"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$4c4a5cce39e2c9e320185748b7f7445e164b8df31f78e43962cf632f4aa3b824$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4c4a5cce39e2c9e320185748b7f7445e164b8df31f78e43962cf632f4aa3b824$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Henry ＿＿＿＿ the way Annabel had dealt with difficulties in life and had never given up.$r$, $r$[]$r$::jsonb, $r$["admired"]$r$::jsonb, $r$正確答案：admired。$r$, $r${"blanks": [{"hint": "a____red", "points": 1, "answers": ["admired"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$04e87f665244b6b8279386e52325928fbdba346047779007795dbfb382786a88$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$04e87f665244b6b8279386e52325928fbdba346047779007795dbfb382786a88$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The mother told the doctor that the boy was having a fever and that ＿＿＿＿ treatment was necessary.$r$, $r$[]$r$::jsonb, $r$["medical"]$r$::jsonb, $r$正確答案：medical。$r$, $r${"blanks": [{"hint": "m_____l", "points": 1, "answers": ["medical"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$4968aad334ec043e981a157005706f4764c1f726391eaba825efe504ff4d00ec$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4968aad334ec043e981a157005706f4764c1f726391eaba825efe504ff4d00ec$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The team nearly ＿＿＿＿ in winning the first place, but they eventually lost the chance to win a medal.$r$, $r$[]$r$::jsonb, $r$["succeeded"]$r$::jsonb, $r$正確答案：succeeded。$r$, $r${"blanks": [{"hint": "s_____ded", "points": 1, "answers": ["succeeded"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$3dbc41bc2f84ac1d51cb31b6998f39f69d26bd401030bf69b8f308d8c2b1e969$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3dbc41bc2f84ac1d51cb31b6998f39f69d26bd401030bf69b8f308d8c2b1e969$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The couple ＿＿＿＿ wanted a child and had tried all kinds of ways to become parents one day.$r$, $r$[]$r$::jsonb, $r$["desperately"]$r$::jsonb, $r$正確答案：desperately。$r$, $r${"blanks": [{"hint": "d_________y", "points": 1, "answers": ["desperately"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$593dd3e5e22dcb1c7a77447e9420868117e6a12b81d9e6e8e838f60e7c703416$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$593dd3e5e22dcb1c7a77447e9420868117e6a12b81d9e6e8e838f60e7c703416$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When asked how to operate the sweeping robot, the mechanic quickly gave a brief ＿＿＿＿ of the operation.$r$, $r$[]$r$::jsonb, $r$["explanation"]$r$::jsonb, $r$正確答案：explanation。$r$, $r${"blanks": [{"hint": "e_________n", "points": 1, "answers": ["explanation"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$b3aae4e484d536992cee5bfb1c270f71656b5ef9e03d6a36da133b0d996f26d4$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b3aae4e484d536992cee5bfb1c270f71656b5ef9e03d6a36da133b0d996f26d4$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Peter, who is a big fan of ancient civilizations, thought that the experience in seeing the great pyramid in person was beyond ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["description"]$r$::jsonb, $r$正確答案：description。$r$, $r${"blanks": [{"hint": "d_________n", "points": 1, "answers": ["description"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$acc76ed45368eb8f85c3279b572f03b3d89f09db0004aeed8f872509b55d1d12$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$acc76ed45368eb8f85c3279b572f03b3d89f09db0004aeed8f872509b55d1d12$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Charlie is colour-blind and can't ＿＿＿＿ the difference between red and green easily.$r$, $r$[]$r$::jsonb, $r$["distinguish"]$r$::jsonb, $r$正確答案：distinguish。$r$, $r${"blanks": [{"hint": "d_________h", "points": 1, "answers": ["distinguish"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$c477b54474cb2b0e980ef0dbd5a8d61188dc562d382778e51b5a942e867af63d$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c477b54474cb2b0e980ef0dbd5a8d61188dc562d382778e51b5a942e867af63d$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ of Independence, which states the United States' independence from the British Empire, is one of the most important documents in American history.$r$, $r$[]$r$::jsonb, $r$["Declaration"]$r$::jsonb, $r$正確答案：Declaration。$r$, $r${"blanks": [{"hint": "D_________n", "points": 1, "answers": ["Declaration"]}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$7c99b31bca58cc684ae572c6945a7cc0c47e51f6408760f22043fb49fab6273c$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7c99b31bca58cc684ae572c6945a7cc0c47e51f6408760f22043fb49fab6273c$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$幫我度過難關的是我家人的鼓勵和支持。
What ＿＿＿＿ me ＿＿＿＿ was my family's encouragement and support.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：78-1 carried；78-2 through。$r$, $r${"blanks": [{"answers": ["carried"], "hint": "78-1", "points": 0.5}, {"answers": ["through"], "hint": "78-2", "points": 0.5}], "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$f56d66ac89829ba9b8ed3af4ac330ab4b12319fa09ffab522db1b5812fa92434$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f56d66ac89829ba9b8ed3af4ac330ab4b12319fa09ffab522db1b5812fa92434$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$雖然最近很忙碌，Harry 昨天還是從圖書館借了和 Peter 一樣多的書。(請用 In spite of 開頭。)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$In spite of being busy lately, Harry still borrowed as many books as Peter did from the library.$r$, $r${"referenceAnswer": "In spite of being busy lately, Harry still borrowed as many books as Peter did from the library.", "maxPoints": 4, "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$0b624f77405ffd834353670ee796d9e071a40e3e098aa3bc51f8d355c88f1e5f$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b624f77405ffd834353670ee796d9e071a40e3e098aa3bc51f8d355c88f1e5f$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 Book 2 Lesson 1 ~ Review 1；Live Magazine 2023 2/13-3/24；英文字彙中級 Level III U2~U5$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$根據 Jason 所言，他看見了 Harry 走進明倫(Minglun)圖書館，那個他曾經遺失過手機的地方。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Jason said that he saw Harry walk into the library where he had lost his cellphone.$r$, $r${"referenceAnswer": "Jason said that he saw Harry walk into the library where he had lost his cellphone.", "maxPoints": 4, "paperNumber": "111-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$8379c3f2e1a3a6712c31c2e56a0c6c156372a7da17dee240a003b0a896b7d962$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8379c3f2e1a3a6712c31c2e56a0c6c156372a7da17dee240a003b0a896b7d962$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fd87a267e24de673a690cf4c6843ebae8d4cc4fe94e2c019f849a86be520ce3e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$14ae7b800f8d7f22a9085285706c06adbddc9134bf2ce36e2ace60480dd60e4f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1c9a7f2457db4e5f800994c377d59e0f02a95434fde0c9a8d802868674f85592$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$554f38afa61bf6e845fda5db965ee7e88b4739332035d22d699f5e9e8e62ba90$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$48ca7324547a401583ca26b2134df18fc2fa1c88259c874716913bb0f353e40b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4249872d570a1f66adbd3a60c3a252ffd932aa45711b387e854de98cf34726ce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$256d8b3b541aa4ee05fa4f089266c08a7156a36be35516a8250ace733ff8a11c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aa17fbdcac0558c778617eaaf1b0895d5b118ea3cf84a910d7f60bd4d90dc009$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c43040da8e2fe31fd730caedb233414f72dcb96fb3d9fcca3e8a79c8f8e487e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e7cd028f2a0b9c65d58e3f80a3080bbc2f426933bc951cf0ce206ec00a07929c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dd10b15fd6294ecbad8fe8852ba0ac6dbb4d1f0f8a42deb968865c5fcbff5735$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3808c948b8b1e555dcdc2d0bb517e9407ea71512b3a9f1d5ee473fa4b9000616$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$54c0621f2fa1f31948df4d2b13c423c82a60431baaf8e387f155a4c4d42dddd1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$37a33d8e5aaa809636e9917db211c080b6890c4f47fb8239f40571459acf9ccc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6428f436e88e7a35d50631418069cdd2241358fb0e2fd77c6bd14a655a46d2f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2cbfa31baf97a8515c78c23a7f8dc987e0a0417d74cf199270d02ea85ff19daf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1aedf1f7ba61b1608b0a9a462327e695be6b1324b0c372cb40c6eefe96003ed9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d0d6806f8683c7b498ce2746776369d7013b94f5270532ead4c093a4ae317267$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$34ac73ea7f3c4048a965d67dce60d74a117bd5f4dee2a33be6f4870b13f63d53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$311b609e84c0813fa8344dc0bbe29ed08b72ee10e2f5c984a69f5ce66d50d5bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eda7d782019bd9b6d38ebd6d0387752e6e1179252928016cb9b0918cbde33e85$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a1433f6c6a914e0f6b38e81cd419c965e01a32110fa0627e7c828652fd878d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cc2a43b585f3e074d497796e41f6c244e90ba39bef0032ebbbbe7a8db727516b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0d9663da71ee8c47c1571c29d816453e6531527b61d062ab93e25fde29385aef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c41595acb2eebbc97ce323e4871df99141f2ec38d0442afbf40613acfde59c5c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$52fa9add427a1a186f14d19dc011d40b9641f5845787ec9477dce9a6d29b3d2a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2d86429bc2b2b04df0c301f18528070301394035400bd341dd1a3006ddce591$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bd99d213feb077d4cb639587ed93a46df70127380be9aa8b4e16a80bc72c534b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$06b3c3d44de9ee4786a27172948bffa070a29a6e3cefd09d176f0dc9c686851d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$529c94e131e6a781390c7ec26178470a26895a1d147b6cb778bc9fa34d4abf92$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a50445d2d350f24cd5af27913c878c7e7362d91cb548972638452a734bbe1f94$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fbfc650e852f53d12d1e5cdae4c08e6cd0a6b93df9650aeaf62247ed2ddc8636$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$081c9bc56747db29160ebb7db2ac8ebcb74094e673f7583b5f5359e860da07df$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0f989ab4f7fc76f699fe1e8097a756be8ea9234e1363830db82c5c441e7cdf03$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$868f6536d8841997e6e4951da344fab4fce72e972adc5d4713e401ab6dfd9276$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c99631e1f8b23bdb6c49f55dcab63ea596e26e840baa6054d32480c5f520f005$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f0a8a003108aa8786952d73ad7df504b4dcaeadfac9a0ca389e06c8998eed3b7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6ecea71af81144e811e18fdfc44f285e43b6cb9cbbdaea3715bfb62c7ba93e90$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3e92f32e6148675f2d4500843f002a43a428258cf64aef1c07f4dbe02f5fa08c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea0a0f99c0ed0b5b7d5584987273e78a9b77362ac242a5c788ddaae6d740d0e0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f969d1868416fc2861c3da276250a2d91e34624f952bc02990006a6f5de4bd92$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c3114448c8e27218c79cf8212268e7b7bbff3bb359266a8bd1f97c2be4f207a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$377fc9e9989f284a94e496784ffa6ccf9cb06e2b1c6ea48013cfdda92f605411$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$266f6aa61041e4375ea250a9a9a815495f6fdd36f495266e62111ecfeef2d4b6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c452fbe2c71aec3d3609b53bcdeec27b786c993da6368bb650da740ad9fddcfa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8d1b28c8e7e1562e533aa59f335a927f0791adf23afa1b6db5efeac151fcac5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5435ec11583557cb5e7dca88da9bac3db14a2b7c0c8cbb584cad14b1d12e4e60$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5ac65c1da63f491ddb6888eb95a44ee53ddc3ffe132bdbb61c911d0a5f668ba1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f204879dd5d2db1f684789450de5a2afbd4f84de2a40fe3234f0d996a909dc59$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$109932cf3dc452660e6c331039e2fed2eb1eedc2eb133096769463c1536d5524$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$83b9d9faab218739f0bb016978befb71c45f2566686053c6fe294e0895f5cf41$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2e6ee5344d78e9490545545dda30e45833c2f9f190fc0ecddb5e021262fc8d99$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c4e1dc17295efd6ce7792c3d42d5c5f47665889a43cc4f50994d33215482ce66$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78af102ae099a1796f618d4d05957a4a517d956b59a183cc311104bea1bb9f60$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a1beb4abca28e5a6cb48dfad11eb7994ef6e401c08e0063e739374788dd4f90$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$539e6dc8d2bc846d9e4d882ee43430f0901b38dac2417bf27f7abef1de63fe58$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6392f80ec2d2753511132dafe38962abce0151fc8acd76e827124e5517ee26fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6bc60e54ed757348fa0cb14738a57e134eda692a057ed9bda7c243f0dc7237a1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3661434528ee7b37b2773e35bd7e2c4a01a0f15e6b03ae6fd34cfdd1dd941490$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fe7e0d90f601ff14899feeb845670a7507cf0ce2a365050b59069f18964c58e4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e462fb27dfc19e22f73d57902ff6efe92e3fc2af6970c5fa920ca996a88a2b71$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5cedf0292fd08621cacdcdf6b6a51ccdbf722400d11e15dd9c083631bf81daf5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5156d4707918786fce7073f7c0d2eceea0be7e793734e579c5e6051641da9e66$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6408068b8f29ac3c63e5f3876826aafa741fccdc1b725f1f252968cf30cd8e14$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aa33f1c7bd6a96571babba85a5ff0a591e37a4171ce964b63bad141b12b0db2b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1cbff1fc963b5342531cf9d33cdf692e995ea57fbe481cbf883fdde1ad4a6688$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$88e0173c0a3873dd41ca8874e43bc08efa273fed9bc38a833ede081b39af83b5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ac4479d268df4444a05f2d5b340b7038b885178f55775260dec12c38b84157a7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4c4a5cce39e2c9e320185748b7f7445e164b8df31f78e43962cf632f4aa3b824$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$04e87f665244b6b8279386e52325928fbdba346047779007795dbfb382786a88$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4968aad334ec043e981a157005706f4764c1f726391eaba825efe504ff4d00ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3dbc41bc2f84ac1d51cb31b6998f39f69d26bd401030bf69b8f308d8c2b1e969$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$593dd3e5e22dcb1c7a77447e9420868117e6a12b81d9e6e8e838f60e7c703416$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b3aae4e484d536992cee5bfb1c270f71656b5ef9e03d6a36da133b0d996f26d4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$acc76ed45368eb8f85c3279b572f03b3d89f09db0004aeed8f872509b55d1d12$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c477b54474cb2b0e980ef0dbd5a8d61188dc562d382778e51b5a942e867af63d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7c99b31bca58cc684ae572c6945a7cc0c47e51f6408760f22043fb49fab6273c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f56d66ac89829ba9b8ed3af4ac330ab4b12319fa09ffab522db1b5812fa92434$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b624f77405ffd834353670ee796d9e071a40e3e098aa3bc51f8d355c88f1e5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6debf30-a89a-4e15-ae34-cdb5bb68a468$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:1e0319f9-4ed2-411d-9aa9-1c270fa82448", "source": "minglun-111-2-mid1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8379c3f2e1a3a6712c31c2e56a0c6c156372a7da17dee240a003b0a896b7d962$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fd87a267e24de673a690cf4c6843ebae8d4cc4fe94e2c019f849a86be520ce3e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$14ae7b800f8d7f22a9085285706c06adbddc9134bf2ce36e2ace60480dd60e4f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1c9a7f2457db4e5f800994c377d59e0f02a95434fde0c9a8d802868674f85592$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$554f38afa61bf6e845fda5db965ee7e88b4739332035d22d699f5e9e8e62ba90$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$48ca7324547a401583ca26b2134df18fc2fa1c88259c874716913bb0f353e40b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4249872d570a1f66adbd3a60c3a252ffd932aa45711b387e854de98cf34726ce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$256d8b3b541aa4ee05fa4f089266c08a7156a36be35516a8250ace733ff8a11c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aa17fbdcac0558c778617eaaf1b0895d5b118ea3cf84a910d7f60bd4d90dc009$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c43040da8e2fe31fd730caedb233414f72dcb96fb3d9fcca3e8a79c8f8e487e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e7cd028f2a0b9c65d58e3f80a3080bbc2f426933bc951cf0ce206ec00a07929c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dd10b15fd6294ecbad8fe8852ba0ac6dbb4d1f0f8a42deb968865c5fcbff5735$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3808c948b8b1e555dcdc2d0bb517e9407ea71512b3a9f1d5ee473fa4b9000616$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$54c0621f2fa1f31948df4d2b13c423c82a60431baaf8e387f155a4c4d42dddd1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$37a33d8e5aaa809636e9917db211c080b6890c4f47fb8239f40571459acf9ccc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6428f436e88e7a35d50631418069cdd2241358fb0e2fd77c6bd14a655a46d2f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2cbfa31baf97a8515c78c23a7f8dc987e0a0417d74cf199270d02ea85ff19daf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1aedf1f7ba61b1608b0a9a462327e695be6b1324b0c372cb40c6eefe96003ed9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d0d6806f8683c7b498ce2746776369d7013b94f5270532ead4c093a4ae317267$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$34ac73ea7f3c4048a965d67dce60d74a117bd5f4dee2a33be6f4870b13f63d53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$311b609e84c0813fa8344dc0bbe29ed08b72ee10e2f5c984a69f5ce66d50d5bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eda7d782019bd9b6d38ebd6d0387752e6e1179252928016cb9b0918cbde33e85$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a1433f6c6a914e0f6b38e81cd419c965e01a32110fa0627e7c828652fd878d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cc2a43b585f3e074d497796e41f6c244e90ba39bef0032ebbbbe7a8db727516b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0d9663da71ee8c47c1571c29d816453e6531527b61d062ab93e25fde29385aef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c41595acb2eebbc97ce323e4871df99141f2ec38d0442afbf40613acfde59c5c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$52fa9add427a1a186f14d19dc011d40b9641f5845787ec9477dce9a6d29b3d2a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2d86429bc2b2b04df0c301f18528070301394035400bd341dd1a3006ddce591$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bd99d213feb077d4cb639587ed93a46df70127380be9aa8b4e16a80bc72c534b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$06b3c3d44de9ee4786a27172948bffa070a29a6e3cefd09d176f0dc9c686851d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$529c94e131e6a781390c7ec26178470a26895a1d147b6cb778bc9fa34d4abf92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a50445d2d350f24cd5af27913c878c7e7362d91cb548972638452a734bbe1f94$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fbfc650e852f53d12d1e5cdae4c08e6cd0a6b93df9650aeaf62247ed2ddc8636$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$081c9bc56747db29160ebb7db2ac8ebcb74094e673f7583b5f5359e860da07df$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0f989ab4f7fc76f699fe1e8097a756be8ea9234e1363830db82c5c441e7cdf03$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$868f6536d8841997e6e4951da344fab4fce72e972adc5d4713e401ab6dfd9276$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c99631e1f8b23bdb6c49f55dcab63ea596e26e840baa6054d32480c5f520f005$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f0a8a003108aa8786952d73ad7df504b4dcaeadfac9a0ca389e06c8998eed3b7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6ecea71af81144e811e18fdfc44f285e43b6cb9cbbdaea3715bfb62c7ba93e90$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3e92f32e6148675f2d4500843f002a43a428258cf64aef1c07f4dbe02f5fa08c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea0a0f99c0ed0b5b7d5584987273e78a9b77362ac242a5c788ddaae6d740d0e0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f969d1868416fc2861c3da276250a2d91e34624f952bc02990006a6f5de4bd92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c3114448c8e27218c79cf8212268e7b7bbff3bb359266a8bd1f97c2be4f207a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$377fc9e9989f284a94e496784ffa6ccf9cb06e2b1c6ea48013cfdda92f605411$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$266f6aa61041e4375ea250a9a9a815495f6fdd36f495266e62111ecfeef2d4b6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c452fbe2c71aec3d3609b53bcdeec27b786c993da6368bb650da740ad9fddcfa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8d1b28c8e7e1562e533aa59f335a927f0791adf23afa1b6db5efeac151fcac5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5435ec11583557cb5e7dca88da9bac3db14a2b7c0c8cbb584cad14b1d12e4e60$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5ac65c1da63f491ddb6888eb95a44ee53ddc3ffe132bdbb61c911d0a5f668ba1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f204879dd5d2db1f684789450de5a2afbd4f84de2a40fe3234f0d996a909dc59$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$109932cf3dc452660e6c331039e2fed2eb1eedc2eb133096769463c1536d5524$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$83b9d9faab218739f0bb016978befb71c45f2566686053c6fe294e0895f5cf41$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2e6ee5344d78e9490545545dda30e45833c2f9f190fc0ecddb5e021262fc8d99$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c4e1dc17295efd6ce7792c3d42d5c5f47665889a43cc4f50994d33215482ce66$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78af102ae099a1796f618d4d05957a4a517d956b59a183cc311104bea1bb9f60$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a1beb4abca28e5a6cb48dfad11eb7994ef6e401c08e0063e739374788dd4f90$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$539e6dc8d2bc846d9e4d882ee43430f0901b38dac2417bf27f7abef1de63fe58$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6392f80ec2d2753511132dafe38962abce0151fc8acd76e827124e5517ee26fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6bc60e54ed757348fa0cb14738a57e134eda692a057ed9bda7c243f0dc7237a1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3661434528ee7b37b2773e35bd7e2c4a01a0f15e6b03ae6fd34cfdd1dd941490$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fe7e0d90f601ff14899feeb845670a7507cf0ce2a365050b59069f18964c58e4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e462fb27dfc19e22f73d57902ff6efe92e3fc2af6970c5fa920ca996a88a2b71$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5cedf0292fd08621cacdcdf6b6a51ccdbf722400d11e15dd9c083631bf81daf5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5156d4707918786fce7073f7c0d2eceea0be7e793734e579c5e6051641da9e66$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6408068b8f29ac3c63e5f3876826aafa741fccdc1b725f1f252968cf30cd8e14$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aa33f1c7bd6a96571babba85a5ff0a591e37a4171ce964b63bad141b12b0db2b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1cbff1fc963b5342531cf9d33cdf692e995ea57fbe481cbf883fdde1ad4a6688$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$88e0173c0a3873dd41ca8874e43bc08efa273fed9bc38a833ede081b39af83b5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ac4479d268df4444a05f2d5b340b7038b885178f55775260dec12c38b84157a7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4c4a5cce39e2c9e320185748b7f7445e164b8df31f78e43962cf632f4aa3b824$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$04e87f665244b6b8279386e52325928fbdba346047779007795dbfb382786a88$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4968aad334ec043e981a157005706f4764c1f726391eaba825efe504ff4d00ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3dbc41bc2f84ac1d51cb31b6998f39f69d26bd401030bf69b8f308d8c2b1e969$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$593dd3e5e22dcb1c7a77447e9420868117e6a12b81d9e6e8e838f60e7c703416$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b3aae4e484d536992cee5bfb1c270f71656b5ef9e03d6a36da133b0d996f26d4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$acc76ed45368eb8f85c3279b572f03b3d89f09db0004aeed8f872509b55d1d12$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c477b54474cb2b0e980ef0dbd5a8d61188dc562d382778e51b5a942e867af63d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7c99b31bca58cc684ae572c6945a7cc0c47e51f6408760f22043fb49fab6273c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f56d66ac89829ba9b8ed3af4ac330ab4b12319fa09ffab522db1b5812fa92434$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b624f77405ffd834353670ee796d9e071a40e3e098aa3bc51f8d355c88f1e5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-111-2-mid1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8379c3f2e1a3a6712c31c2e56a0c6c156372a7da17dee240a003b0a896b7d962$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
