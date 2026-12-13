-- 明倫高中 112-2 期末考 英文（高一，112 學年度第 2 學期，三段）：
-- 49 single-choice + 29 fill + 1 multiple + 2 translation questions.
-- Source: Wei's own paper (臺北市立明倫高級中學 112學年度 一年級期末考
-- 第2學期 英文科試題卷，範圍：龍騰版課本L7-L9、Review 3、Live雜誌六月（全），共 5 頁
-- 試題 + 空白 1 頁 + Answer Sheet 1 頁 + 空白 1 頁 = 8 頁 PDF）。題目、選項與題組
-- 文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目。
--
-- GRADE / TITLE: formal_scope.grade = 1; TITLE: hub name is "高一 下學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」).
-- The most prominent topic is the tamales integrated section (Q65-67); the SQL slug
-- is tamales. School/year/scope live only in this header comment and in question
-- source_label / chapter fields; the public hub shows only the title.
-- formal_scope.grade = 1 and question_banks.grade = "1".
--
-- SEMESTER: semester 2 = 2 (formal_scope.semester = 2, jsonb). Recorded also in
-- transcription.md and the JSON "semester" fields ("下學期").
-- 段：期末考 = 三段 (recorded in transcription.md and this header).
--
-- POINTS: Q1-64 1 pt each; Q65 multiple 4 pts (printed "(4%)"); Q66 single 2 pts
-- (printed "(2%)"); Q67 fill-word 2 pts (printed "(2%)"); Q68-79 spelling 1 pt each;
-- Q80-81 translation 0 pts auto (maxPoints 4 each). target_score = 84.
-- timeLimitSeconds = 81 * 60 = 4860. Q65 is all-or-nothing in the current multiple
-- scorer (the paper gives no partial-credit rule for it); flagged in transcription.md.
-- Q55 is a two-blank fill: the printed sentence has two blanks for the one bank
-- phrase "rewards...with"; stored as two 0.5-pt blanks ("rewards" / "with").
--
-- TARGET_SCORE: 84 (auto-scored only; translations excluded). TIME LIMIT: 4860s
-- (81 questions x 60s). HUB_ID/BANK_ID are fresh uuid4s generated at build time;
-- the SQL is idempotent: hub/bank/question INSERTs use WHERE NOT EXISTS on the
-- fingerprint/scope, memberships ON CONFLICT DO NOTHING.
--
-- BANK createdBy: (SELECT id FROM users WHERE role = 'owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   Q1-10 Vocabulary: 10; Q11-40 Cloze: 30 (11-14 TED 4, 15-20 celebrities 6,
--   21-30 ban-doh 10, 31-40 eponyms 10); Q41-56 Blank-filling: 16
--   (41-46 acne 6, 47-51 summer solstice 5, 52-56 Florence 5)
--   — INCLUDED as type "fill", 1 blank each (Q55 two blanks, one phrase), 1 pt each,
--   with metadata.wordBank from the printed banks; Q57-60 Discourse Structure: 4
--   (beach volleyball, FIVE options A-E); Q61-64 Reading Comprehension: 4 (Mamma Mia!);
--   Q65-67 Integrated: 3 (tamales: Q65 multiple BD 4 pts, Q66 single D 2 pts, Q67 fill
--   "cultural" 2 pts); Q68-79 Vocabulary spelling: 12 — INCLUDED as type "fill", 1 blank
--   each, 1 pt each, letter hints in metadata.blanks[i].hint; Q80-81 Translation: 2
--   — INCLUDED as type "translation", 0 pts, maxPoints 4 each, referenceAnswer
--   verbatim from the Answer Sheet (Q80 with its printed alternates; Q81 both printed
--   variants, joined with " / ").
-- TOTAL in this SQL: 81 questions (49 single + 29 fill + 1 multiple +
-- 2 translation), 1 hub, 1 bank. TOTAL paper questions: 81 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: ALL answers read from the paper's PDF p.7 Answer Sheet
-- (臺北市立明倫高中 112學年度 第二學期 高一英文科期末考 Answer Sheet); none guessed.
-- Fill codes concatenate in the key rows (e.g. "41-46 ACABCABD" = AC AB C A B D;
-- "52-56 ABBEAAC" = AB B E A AC) — decoded and cross-checked against the passages.
-- Cross-check (this generator, fail-loud): every single-choice answer letter exists in
-- that question's options; every blank-filling answer code exists in its group option
-- bank; every spelling word matches its letter hint. Semantic spot-checks pass: e.g.
-- Q1 A (lively), Q11 B (Standing), Q15 A (, who), Q21 C (known as), Q24 A (upon arriving),
-- Q27 D (with, working), Q32 D (on the other hand), Q41 AC (emerges), Q45 B (permanent),
-- Q47 D (depart), Q52 AB (incredible), Q55 A (rewards...with), Q57 D, Q58 B, Q59 E,
-- Q60 A, Q61 C, Q62 B, Q63 A, Q64 D, Q65 BD, Q66 D, Q67 cultural, Q68 alternative,
-- Q72 cooperate, Q79 temporary.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q27 prints its correlative pair as TWO
-- blanks both numbered 27 ("__(27)__ everyone __(27)__ together"); one question, one
-- answer (D with, working). (2) Q55 prints two blanks for one bank phrase (see POINTS).
-- (3) Printed oddities kept verbatim: "Ted" for TED (Q11/Q12 passage), "double-______ fries"
-- (Q3 stem), "keep their chin up and don't let" (Q6 stem, plural subject + don't),
-- "(28)__" (Q28 stem prints the number in parentheses, not "__28__"), "no matter how complex"
-- (Mamma Mia! passage), "has kept/has made Taiwan placed" (Q80 key, verbatim).
-- (4) Q80's key gives alternates (certain/true/sure; has kept/has made) and Q81's key
-- gives two full variants; both stored verbatim in referenceAnswer, joined with " / ".
-- (5) Spelling hint underscore counts are approximate in this paper (e.g. Q68 "a_____ve"
-- for "alternative"); answers taken from the Answer Sheet, hints stored as printed.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$高一 下學期 第三次段考 專屬題庫$r$, $r$臺北市立明倫高級中學 112學年度 一年級期末考英文科試題卷 第2學期：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:cf0fed1d-390a-4259-a670-590dca27ede7$r$, $r$exam$r$, $r${"examHubId": "cf0fed1d-390a-4259-a670-590dca27ede7"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:cf0fed1d-390a-4259-a670-590dca27ede7$r$);

-- Exam hub (published, any school, grade 1, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$cf0fed1d-390a-4259-a670-590dca27ede7$r$::uuid, $r$高一 下學期 第三次段考$r$, $r$senior$r$, $r$$r$, 1, $r$期末考$r$, 84, NULL, NULL, $r$published$r$, $r$高一 下學期 第三次段考：81 題（49 題單選題＋29 題填充題＋1 題多選題＋2 題翻譯），自動計分滿分 84 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "期末考", "semester": 2, "chapters": ["龍騰版課本L7-L9", "Review 3", "Live雜誌六月（全）"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 4860}$r$::jsonb, $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$cf0fed1d-390a-4259-a670-590dca27ede7$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Summer is all about bright and ______ colors to catch perfectly in the sun.$r$, $r$["lively", "solid", "guilty", "raw"]$r$::jsonb, $r$["lively"]$r$::jsonb, $r$正確答案：(A)lively。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$9a51b93e91d5d529b8e6fd679e087f64bdd8da7e865b31baa6e18f5b4a4a28d1$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9a51b93e91d5d529b8e6fd679e087f64bdd8da7e865b31baa6e18f5b4a4a28d1$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Since no one had an alibi to prove they were not at the scene, Shinichi, the detective, claimed that all the people in the house were murder ______.$r$, $r$["witnesses", "athletes", "phantoms", "suspects"]$r$::jsonb, $r$["suspects"]$r$::jsonb, $r$正確答案：(D)suspects。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$253ecc7587f5030f190c155d0a42c0e705660559f74a3fb6f0b013b76543c6c5$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$253ecc7587f5030f190c155d0a42c0e705660559f74a3fb6f0b013b76543c6c5$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Sandra really hates people double-______ fries and nuggets in the ketchup since she thinks it is gross to eat others’ spit.$r$, $r$["shift", "dip", "wrap", "ruin"]$r$::jsonb, $r$["dip"]$r$::jsonb, $r$正確答案：(B)dip。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$254dfecece7a5937f35c73550f0d2138a7e8585e31313b287b293d6bc231b4fb$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$254dfecece7a5937f35c73550f0d2138a7e8585e31313b287b293d6bc231b4fb$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Due to climate change, there’s a higher chance of ______ weather such as heat waves, heavy rain and snow storms.$r$, $r$["distinct", "scarce", "severe", "vital"]$r$::jsonb, $r$["severe"]$r$::jsonb, $r$正確答案：(C)severe。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$c777219b55b0d61e2e1cba992f94d8c5e4d548acb1f139eb526df2062e3b9711$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c777219b55b0d61e2e1cba992f94d8c5e4d548acb1f139eb526df2062e3b9711$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Street style was considered sloppy 20 years ago, but has been in fashion and become a global ______.$r$, $r$["phenomenon", "competition", "intention", "reputation"]$r$::jsonb, $r$["phenomenon"]$r$::jsonb, $r$正確答案：(A)phenomenon。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$8b3e8f1f67fdadbdeecada3da528393fec470d02b25d48d1a4c5f5af5e4d1c48$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8b3e8f1f67fdadbdeecada3da528393fec470d02b25d48d1a4c5f5af5e4d1c48$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The coach always encourages the players to keep their chin up and don’t let a lack of ______ bring you down.$r$, $r$["enthusiasm", "foundation", "convenience", "maximum"]$r$::jsonb, $r$["enthusiasm"]$r$::jsonb, $r$正確答案：(A)enthusiasm。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$b56b79eab545eafaef9d8e73da15b27928baff788db80703af287cbfb1e7b6a3$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b56b79eab545eafaef9d8e73da15b27928baff788db80703af287cbfb1e7b6a3$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Sarah can’t find any ______ for her ex-boyfriend’s wedding so she decides to turn him down.$r$, $r$["creativity", "motivation", "resistance", "concept"]$r$::jsonb, $r$["motivation"]$r$::jsonb, $r$正確答案：(B)motivation。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$1e0b09cefde94aa248fd8b9e8945bbf9d4f269d77546a19470b02f151a007394$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1e0b09cefde94aa248fd8b9e8945bbf9d4f269d77546a19470b02f151a007394$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$While the supply of the product will be better, ______, the prices will not because of the increased costs.$r$, $r$["initially", "definitely", "immediately", "unfortunately"]$r$::jsonb, $r$["unfortunately"]$r$::jsonb, $r$正確答案：(D)unfortunately。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$d4ad5a08004af2b8c41b1070aaf82ee083589ef76b86c26d4fc00b179a383a75$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d4ad5a08004af2b8c41b1070aaf82ee083589ef76b86c26d4fc00b179a383a75$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Laura’s ankle started to ______ after she stepped on another player and sprained it during the volleyball game.$r$, $r$["depart", "collapse", "swell", "curve"]$r$::jsonb, $r$["swell"]$r$::jsonb, $r$正確答案：(C)swell。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$1ebf0a7704c57c17dfeeab2c91b4352e7f9e68573751f0173926b3aff43a5117$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1ebf0a7704c57c17dfeeab2c91b4352e7f9e68573751f0173926b3aff43a5117$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Winning the record award for the third year in a row marked a ______ in the career of Ayumi Hamasaki, who became the best-selling Japanese singer.$r$, $r$["big screen", "turning point", "major split", "sense of humor"]$r$::jsonb, $r$["turning point"]$r$::jsonb, $r$正確答案：(B)turning point。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$f759e0e53b74bb54233b5025c87b1e36cc9426e3bb4c452b15f55e61743c4d79$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f759e0e53b74bb54233b5025c87b1e36cc9426e3bb4c452b15f55e61743c4d79$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Watching videos of TED speeches has been one of the most common ways to acquire knowledge. TED, a nonprofit organization devoted to promoting ideas through short and meaningful talks, began in 1984. __(11)__ for technology, entertainment, and design, Ted has been televised in over a hundred languages __(12)__ their lectures were made accessible online in 2007.

Many advantages may be gained from watching TED Talk videos. In the first place, TED Talk videos are fascinating since they cover __(13)__ subjects from technology to amusement, design, business, science, and global challenges. TED Talks also include a unique “interactive transcript” element combined into each talk. It is a pleasant experience to read and listen to video materials at the same time. Learners’ interest and understanding of the listening contents may be improved __(14)__ using this method.

__(11)__ for technology, entertainment, and design, Ted has been televised in over a hundred languages __(12)__ their lectures were made accessible online in 2007.$r$, $r$["To stand", "Standing", "Being stood", "By standing"]$r$::jsonb, $r$["Standing"]$r$::jsonb, $r$正確答案：(B)Standing。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "11-14"}$r$::jsonb, $r$56273b283ac2b889e21bb5f94cc118936273d6ef1606f8d1aa06f720a55c40c4$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$56273b283ac2b889e21bb5f94cc118936273d6ef1606f8d1aa06f720a55c40c4$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Watching videos of TED speeches has been one of the most common ways to acquire knowledge. TED, a nonprofit organization devoted to promoting ideas through short and meaningful talks, began in 1984. __(11)__ for technology, entertainment, and design, Ted has been televised in over a hundred languages __(12)__ their lectures were made accessible online in 2007.

Many advantages may be gained from watching TED Talk videos. In the first place, TED Talk videos are fascinating since they cover __(13)__ subjects from technology to amusement, design, business, science, and global challenges. TED Talks also include a unique “interactive transcript” element combined into each talk. It is a pleasant experience to read and listen to video materials at the same time. Learners’ interest and understanding of the listening contents may be improved __(14)__ using this method.

Standing for technology, entertainment, and design, Ted has been televised in over a hundred languages __(12)__ their lectures were made accessible online in 2007.$r$, $r$["since", "because", "as", "after"]$r$::jsonb, $r$["since"]$r$::jsonb, $r$正確答案：(A)since。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "11-14"}$r$::jsonb, $r$b3ed7c1b111bca5dfccf58ecacdb616f1b5308db8c2be195e50758f220342137$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b3ed7c1b111bca5dfccf58ecacdb616f1b5308db8c2be195e50758f220342137$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Watching videos of TED speeches has been one of the most common ways to acquire knowledge. TED, a nonprofit organization devoted to promoting ideas through short and meaningful talks, began in 1984. __(11)__ for technology, entertainment, and design, Ted has been televised in over a hundred languages __(12)__ their lectures were made accessible online in 2007.

Many advantages may be gained from watching TED Talk videos. In the first place, TED Talk videos are fascinating since they cover __(13)__ subjects from technology to amusement, design, business, science, and global challenges. TED Talks also include a unique “interactive transcript” element combined into each talk. It is a pleasant experience to read and listen to video materials at the same time. Learners’ interest and understanding of the listening contents may be improved __(14)__ using this method.

TED Talk videos are fascinating since they cover __(13)__ subjects from technology to amusement, design, business, science, and global challenges.$r$, $r$["a large amount of", "a great deal of", "quite a few", "few"]$r$::jsonb, $r$["quite a few"]$r$::jsonb, $r$正確答案：(C)quite a few。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "11-14"}$r$::jsonb, $r$bbfefd253765d18d6e19cf178ef329c4916d028f9b35514a9f97da7a0029ec43$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bbfefd253765d18d6e19cf178ef329c4916d028f9b35514a9f97da7a0029ec43$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Watching videos of TED speeches has been one of the most common ways to acquire knowledge. TED, a nonprofit organization devoted to promoting ideas through short and meaningful talks, began in 1984. __(11)__ for technology, entertainment, and design, Ted has been televised in over a hundred languages __(12)__ their lectures were made accessible online in 2007.

Many advantages may be gained from watching TED Talk videos. In the first place, TED Talk videos are fascinating since they cover __(13)__ subjects from technology to amusement, design, business, science, and global challenges. TED Talks also include a unique “interactive transcript” element combined into each talk. It is a pleasant experience to read and listen to video materials at the same time. Learners’ interest and understanding of the listening contents may be improved __(14)__ using this method.

Learners’ interest and understanding of the listening contents may be improved __(14)__ using this method.$r$, $r$["apart from", "instead of", "into", "by"]$r$::jsonb, $r$["by"]$r$::jsonb, $r$正確答案：(D)by。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "11-14"}$r$::jsonb, $r$650a2026ae4d786ac3b64e7ec7df439c22e29df16e96494b4f1a266e035e4192$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$650a2026ae4d786ac3b64e7ec7df439c22e29df16e96494b4f1a266e035e4192$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-20 題】
Plenty of celebrities have been invited to deliver speeches to share their ideas with Ted video viewers. One of them was Jamie Oliver __(15)__ has been teaching people to eat more healthily. He gave a talk about a food revolution when __(16)__ by the organization. __(17)__ was James Cameron, the director of Avatar, and mentioned his fascination __(18)__ science novels. It was his strong interest in space, aliens, and robots __(19)__ made him produce those blockbuster films. Can you believe Bill Gates’ Ted Talk was focused on Ebola? Instead of talking about computers, the technology giant discussed the importance and the __(20)__ of controlling the spread of diseases.

One of them was Jamie Oliver __(15)__ has been teaching people to eat more healthily.$r$, $r$[", who", ", and", "that", "and who"]$r$::jsonb, $r$[", who"]$r$::jsonb, $r$正確答案：(A), who。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "15-20"}$r$::jsonb, $r$5cdf317c6fd130054f2dd7afa79b3b82a5102b9d0a0e3c206e41f7a58a51f65e$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5cdf317c6fd130054f2dd7afa79b3b82a5102b9d0a0e3c206e41f7a58a51f65e$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-20 題】
Plenty of celebrities have been invited to deliver speeches to share their ideas with Ted video viewers. One of them was Jamie Oliver __(15)__ has been teaching people to eat more healthily. He gave a talk about a food revolution when __(16)__ by the organization. __(17)__ was James Cameron, the director of Avatar, and mentioned his fascination __(18)__ science novels. It was his strong interest in space, aliens, and robots __(19)__ made him produce those blockbuster films. Can you believe Bill Gates’ Ted Talk was focused on Ebola? Instead of talking about computers, the technology giant discussed the importance and the __(20)__ of controlling the spread of diseases.

He gave a talk about a food revolution when __(16)__ by the organization.$r$, $r$["was invited", "he being invited", "being inviting", "invited"]$r$::jsonb, $r$["invited"]$r$::jsonb, $r$正確答案：(D)invited。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "15-20"}$r$::jsonb, $r$a78848c9185edadd05f4fc37d3ae53adddd8d69679bfe235f9c1ca81bb0dbb60$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a78848c9185edadd05f4fc37d3ae53adddd8d69679bfe235f9c1ca81bb0dbb60$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-20 題】
Plenty of celebrities have been invited to deliver speeches to share their ideas with Ted video viewers. One of them was Jamie Oliver __(15)__ has been teaching people to eat more healthily. He gave a talk about a food revolution when __(16)__ by the organization. __(17)__ was James Cameron, the director of Avatar, and mentioned his fascination __(18)__ science novels. It was his strong interest in space, aliens, and robots __(19)__ made him produce those blockbuster films. Can you believe Bill Gates’ Ted Talk was focused on Ebola? Instead of talking about computers, the technology giant discussed the importance and the __(20)__ of controlling the spread of diseases.

__(17)__ was James Cameron, the director of Avatar, and mentioned his fascination __(18)__ science novels.$r$, $r$["The other", "Another", "Still others", "Other"]$r$::jsonb, $r$["Another"]$r$::jsonb, $r$正確答案：(B)Another。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "15-20"}$r$::jsonb, $r$23641a44406793a99b3a1b52317f89ace251c0b9bc7c78107692a5d7febd06af$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$23641a44406793a99b3a1b52317f89ace251c0b9bc7c78107692a5d7febd06af$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-20 題】
Plenty of celebrities have been invited to deliver speeches to share their ideas with Ted video viewers. One of them was Jamie Oliver __(15)__ has been teaching people to eat more healthily. He gave a talk about a food revolution when __(16)__ by the organization. __(17)__ was James Cameron, the director of Avatar, and mentioned his fascination __(18)__ science novels. It was his strong interest in space, aliens, and robots __(19)__ made him produce those blockbuster films. Can you believe Bill Gates’ Ted Talk was focused on Ebola? Instead of talking about computers, the technology giant discussed the importance and the __(20)__ of controlling the spread of diseases.

James Cameron mentioned his fascination __(18)__ science novels.$r$, $r$["of", "with", "on", "about"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(B)with。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "15-20"}$r$::jsonb, $r$3af5e434375420e8447cc15d87040e06da04cb5b4dbb7655ea8012a12734e758$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3af5e434375420e8447cc15d87040e06da04cb5b4dbb7655ea8012a12734e758$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-20 題】
Plenty of celebrities have been invited to deliver speeches to share their ideas with Ted video viewers. One of them was Jamie Oliver __(15)__ has been teaching people to eat more healthily. He gave a talk about a food revolution when __(16)__ by the organization. __(17)__ was James Cameron, the director of Avatar, and mentioned his fascination __(18)__ science novels. It was his strong interest in space, aliens, and robots __(19)__ made him produce those blockbuster films. Can you believe Bill Gates’ Ted Talk was focused on Ebola? Instead of talking about computers, the technology giant discussed the importance and the __(20)__ of controlling the spread of diseases.

It was his strong interest in space, aliens, and robots __(19)__ made him produce those blockbuster films.$r$, $r$["of which", "and", "but for", "that"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(D)that。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "15-20"}$r$::jsonb, $r$41d7d7dd8cd9156c5a9869830371e14e3c99249403f8f0e4dfd000a7aac7757b$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$41d7d7dd8cd9156c5a9869830371e14e3c99249403f8f0e4dfd000a7aac7757b$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-20 題】
Plenty of celebrities have been invited to deliver speeches to share their ideas with Ted video viewers. One of them was Jamie Oliver __(15)__ has been teaching people to eat more healthily. He gave a talk about a food revolution when __(16)__ by the organization. __(17)__ was James Cameron, the director of Avatar, and mentioned his fascination __(18)__ science novels. It was his strong interest in space, aliens, and robots __(19)__ made him produce those blockbuster films. Can you believe Bill Gates’ Ted Talk was focused on Ebola? Instead of talking about computers, the technology giant discussed the importance and the __(20)__ of controlling the spread of diseases.

Instead of talking about computers, the technology giant discussed the importance and the __(20)__ of controlling the spread of diseases.$r$, $r$["factors", "possibilities", "methods", "funds"]$r$::jsonb, $r$["methods"]$r$::jsonb, $r$正確答案：(C)methods。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "15-20"}$r$::jsonb, $r$ab84d603038109b6e387313a920a9d6f0fe3a0f391171712fb7e24c60b29fc12$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ab84d603038109b6e387313a920a9d6f0fe3a0f391171712fb7e24c60b29fc12$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan!$r$, $r$["that called", "that knowing as", "known as", "calling"]$r$::jsonb, $r$["known as"]$r$::jsonb, $r$正確答案：(C)known as。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$4c9b46404362051386b811ce2192561096a0bab607bfbdbf08781dfb1c9ec8f1$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4c9b46404362051386b811ce2192561096a0bab607bfbdbf08781dfb1c9ec8f1$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

A ban-doh is normally held for occasions __(22)__ weddings and important birthdays.$r$, $r$["more than", "along with", "as", "like"]$r$::jsonb, $r$["like"]$r$::jsonb, $r$正確答案：(D)like。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$ee2dfd2b87ffc66abca1cc6d45120d85cf39b0a391d27af2165a8e49d16cf772$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ee2dfd2b87ffc66abca1cc6d45120d85cf39b0a391d27af2165a8e49d16cf772$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.$r$, $r$["from", "between", "with", "at"]$r$::jsonb, $r$["between"]$r$::jsonb, $r$正確答案：(B)between。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$74fe422adeac920741394fd87c59234ea06e0079a8fc624974730ce3f5dff765$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$74fe422adeac920741394fd87c59234ea06e0079a8fc624974730ce3f5dff765$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

You’ll see one __(24)__ at the place where the banquet is held.$r$, $r$["upon arriving", "when arrival", "though arriving", "on arrived"]$r$::jsonb, $r$["upon arriving"]$r$::jsonb, $r$正確答案：(A)upon arriving。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$2742868dd916bb6d3eabdba47887b320c17bfb2ec8666bc93087ef53c0c7946b$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2742868dd916bb6d3eabdba47887b320c17bfb2ec8666bc93087ef53c0c7946b$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

A ban-doh, __(25)__, takes place right out on the street!$r$, $r$["simply put", "for example", "however", "as a result"]$r$::jsonb, $r$["however"]$r$::jsonb, $r$正確答案：(C)however。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$2f793e09c1178ff4565309e94aaa61b51b51e7cf8c93f6bb65a571dacedf7715$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2f793e09c1178ff4565309e94aaa61b51b51e7cf8c93f6bb65a571dacedf7715$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

Under the tent, there are big round plates of __(26)__ food on large round tables.$r$, $r$["deliciously-looking", "delicious-looked", "deliciously-looked", "delicious-looking"]$r$::jsonb, $r$["delicious-looking"]$r$::jsonb, $r$正確答案：(D)delicious-looking。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$9adfc96e23727a878e17030ab27218ec4d34c1df0407827dc4db05929f54432b$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9adfc96e23727a878e17030ab27218ec4d34c1df0407827dc4db05929f54432b$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together.$r$, $r$["and, work", "while, working", "as, works", "with, working"]$r$::jsonb, $r$["with, working"]$r$::jsonb, $r$正確答案：(D)with, working。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$d21aad1d4c37c73bf173c6b75fd76a64517d0f8be13bed4aec1db165579f2cb1$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d21aad1d4c37c73bf173c6b75fd76a64517d0f8be13bed4aec1db165579f2cb1$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

Some would cook, (28)__ others would bring tables and chairs or utensils.$r$, $r$["while", "because", "since", "as"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(A)while。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$61eedb8e1553ca2ad7f16d65ce2cd05b20cbd7a99854a8e82a8c6c5ec1ce81ce$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$61eedb8e1553ca2ad7f16d65ce2cd05b20cbd7a99854a8e82a8c6c5ec1ce81ce$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them.$r$, $r$["blow up", "pack up", "make up", "raise up"]$r$::jsonb, $r$["pack up"]$r$::jsonb, $r$正確答案：(B)pack up。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$6cd01bd660d4c893616390eb823e06ab83ce5a2c6898c1dd59edf829349b3cf1$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6cd01bd660d4c893616390eb823e06ab83ce5a2c6898c1dd59edf829349b3cf1$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Attending a traditional banquet __(21)__ a “ban-doh” would be an unforgettable experience for foreigners coming to Taiwan! A ban-doh is normally held for occasions __(22)__ weddings and important birthdays. You may think that there is nothing different __(23)__ a banquet and most banquets that we have experienced.

You’ll see one __(24)__ at the place where the banquet is held. Most banquets happen in a hall or restaurant. A ban-doh, __(25)__, takes place right out on the street! To shelter guests from the fierce sun, a large tent is put up, occupying half of the street in the open air. Under the tent, there are big round plates of __(26)__ food on large round tables. Guests sit around the tables, eating and chatting happily.

The ban-doh started as a party for neighbors, __(27)__ everyone __(27)__ together. The host provided all the food, and the neighbors helped prepare the meal. Nearly everyone had something to do. Some would cook, (28)__ others would bring tables and chairs or utensils. The fun feeling of gathering together also showed at the end. The host helped all the guests __(29)__ the leftovers so they could take some of the feast home with them. The ban-doh is a great old tradition of Taiwan. If you go to one, you’ll take home some food __(30)__ a great memory.

If you go to one, you’ll take home some food __(30)__ a great memory.$r$, $r$["in terms of", "in case of", "as well as", "in relation to"]$r$::jsonb, $r$["as well as"]$r$::jsonb, $r$正確答案：(C)as well as。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$988f65ce011c751ac9ce2b6da3d81a4b9c2129baf46276c08fb64cb37f8abdd6$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$988f65ce011c751ac9ce2b6da3d81a4b9c2129baf46276c08fb64cb37f8abdd6$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named.$r$, $r$["with", "by", "after", "as"]$r$::jsonb, $r$["after"]$r$::jsonb, $r$正確答案：(C)after。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$c5308d6ad996972d6b04297c7486b7b27fab3299a7acbbb5a1c83e4b501f4100$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c5308d6ad996972d6b04297c7486b7b27fab3299a7acbbb5a1c83e4b501f4100$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

Paparazzi, __(32)__, is an example of an eponymous person.$r$, $r$["in turn", "in other words", "in fact", "on the other hand"]$r$::jsonb, $r$["on the other hand"]$r$::jsonb, $r$正確答案：(D)on the other hand。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$2ab4347b8e9d5bbb5680b175145f9ffceeefecef624a1123c5fa04b55573a3ad$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ab4347b8e9d5bbb5680b175145f9ffceeefecef624a1123c5fa04b55573a3ad$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

__(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960.$r$, $r$["It says that", "What says", "It is said to", "It is said that"]$r$::jsonb, $r$["It is said that"]$r$::jsonb, $r$正確答案：(D)It is said that。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$c73e1bbd58d06caf11ea6ac6b6acad942dcc7332fd77c5037c9a7cc45d755777$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c73e1bbd58d06caf11ea6ac6b6acad942dcc7332fd77c5037c9a7cc45d755777$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip.$r$, $r$["featured", "featuring", "to feature", "to be featured"]$r$::jsonb, $r$["featured"]$r$::jsonb, $r$正確答案：(A)featured。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$a398ce52096c3418cd069be5efa062fe5d3765a2091f6c49398559b1fb0ba771$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a398ce52096c3418cd069be5efa062fe5d3765a2091f6c49398559b1fb0ba771$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.$r$, $r$["come", "refer", "appeal", "date"]$r$::jsonb, $r$["refer"]$r$::jsonb, $r$正確答案：(B)refer。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$cf4ba84073fbf1bba0fc34cd2be6dab3412df29b70e9d29d361fa0d9d6576242$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf4ba84073fbf1bba0fc34cd2be6dab3412df29b70e9d29d361fa0d9d6576242$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc.$r$, $r$["image-editing", "image-edited", "editing-image", "edited-image"]$r$::jsonb, $r$["image-editing"]$r$::jsonb, $r$正確答案：(A)image-editing。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$4028ebdf9d466c62f10bcce2a1ec8d8bfa777afd7e9fa36cb8ec6fd6701b0b81$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4028ebdf9d466c62f10bcce2a1ec8d8bfa777afd7e9fa36cb8ec6fd6701b0b81$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world.$r$, $r$["stereotyped", "biased", "standard", "out-of-date"]$r$::jsonb, $r$["standard"]$r$::jsonb, $r$正確答案：(C)standard。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$78abea17312edfa99f837f06496b408afd5c4c3c9759c1a8387cfc8576bad3d0$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78abea17312edfa99f837f06496b408afd5c4c3c9759c1a8387cfc8576bad3d0$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used.$r$, $r$["no matter", "whether or not", "regardless of", "whatever"]$r$::jsonb, $r$["whatever"]$r$::jsonb, $r$正確答案：(D)whatever。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$8c9a22f4e1b40eb1dc55eef9529ede02c53267c22d5351e04a51cc0bd3d019b4$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c9a22f4e1b40eb1dc55eef9529ede02c53267c22d5351e04a51cc0bd3d019b4$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.$r$, $r$["very", "too", "so", "much more"]$r$::jsonb, $r$["too"]$r$::jsonb, $r$正確答案：(B)too。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$732f4d49a1ff8d0ace244f45763f3818e063640b415b70d7038296a2a7995244$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$732f4d49a1ff8d0ace244f45763f3818e063640b415b70d7038296a2a7995244$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
New English words are born every year. How are they formed? In fact, there are about 13 mechanisms through which new words are created. Eponyms are one of them. By definition, an eponym is a place, a person, or a thing __(31)__ whom or which someone or something is named. The word Rome, one of the most obvious place names formed from eponym, is the capital city of modern Italy, and it was the central city of the Roman Empire two thousand years ago. Paparazzi, __(32)__, is an example of an eponymous person. __(33)__ paparazzi first came from a character called Paparazzo in an Italian film released in 1960. In the movie, Paparazzo was a photographer working with a popular newspaper columnist whose articles __(34)__ celebrity gossip. They chased celebrities around to reveal their private lives and secrets. Later on, the word paparazzo and its plural form paparazzi are extended to __(35)__ to all photographers who engage in similar activities.

There is still one other form of eponyms. These are words that are initially brand names but now are used to reference entire categories of things. One of the most popular eponyms is photoshop, which is the brand name of an __(36)__ software program released in 1987 by Adobe Inc. Photographers and designers use it to create, alter, or digitally combine images and photographs. Over years, photoshop became so popular and widely known that it has become the __(37)__ software around the world. People even use “photoshop” as a verb to mean “to edit a photo,” __(38)__ software program is actually used. Nevertheless, in the beginning, Adobe was by no means pleased that people used their product name to describe the work of other companies’ products, but the eponym has become __(39)__ popular for them to stop its widespread usage.

As we can see, eponyms play an important __(40)__ in coining new words in our society. Language is always changing with the inclusion of new words and the different, new uses of existing words.

As we can see, eponyms play an important __(40)__ in coining new words in our society.$r$, $r$["center", "heart", "role", "mind"]$r$::jsonb, $r$["role"]$r$::jsonb, $r$正確答案：(C)role。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$ae6c3b70b7dc8c772172c71fa22c792d2f66fcff7b888c3a8c01276efc9f81f1$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ae6c3b70b7dc8c772172c71fa22c792d2f66fcff7b888c3a8c01276efc9f81f1$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
Acne is caused by the natural oil our skin produces to prevent dryness. However, too much oil can block pores, the small holes in the skin from which oil __(41)__. These blocked pores, filled with dead skin cells and bacteria, become red, __(42)__, and pus-filled, forming pimples. Teenagers are __(43)__ likely to suffer from acne due to hormonal changes during puberty, which increases oil production and results in more zits.

Fortunately, there are ways to manage acne. Washing your face with warm water and soap twice a day can help __(44)__ oil and keep pores clean, lowering the chances of zits developing. However, if you already have a pimple, resist picking or popping it, as this can worsen swelling and cause a __(45)__ scar. Pimples usually heal on their own. If acne persists despite the skincare routines you __(46)__, consult a doctor before using any medication, and carefully follow their instructions. Be patient, as treatments can take time to work.

However, too much oil can block pores, the small holes in the skin from which oil ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["emerges"]$r$::jsonb, $r$正確答案：emerges。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["emerges"]}], "wordBank": ["(A) reduce", "(B) permanent", "(C) more", "(D) adopt", "(E) less", "(AB) tender", "(AC) emerges", "(AD) scarce"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "41-46"}$r$::jsonb, $r$62f678a0078e18ea0db404d568253b525d37bef0b14b24a882c8c7239dce3ef3$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$62f678a0078e18ea0db404d568253b525d37bef0b14b24a882c8c7239dce3ef3$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
Acne is caused by the natural oil our skin produces to prevent dryness. However, too much oil can block pores, the small holes in the skin from which oil __(41)__. These blocked pores, filled with dead skin cells and bacteria, become red, __(42)__, and pus-filled, forming pimples. Teenagers are __(43)__ likely to suffer from acne due to hormonal changes during puberty, which increases oil production and results in more zits.

Fortunately, there are ways to manage acne. Washing your face with warm water and soap twice a day can help __(44)__ oil and keep pores clean, lowering the chances of zits developing. However, if you already have a pimple, resist picking or popping it, as this can worsen swelling and cause a __(45)__ scar. Pimples usually heal on their own. If acne persists despite the skincare routines you __(46)__, consult a doctor before using any medication, and carefully follow their instructions. Be patient, as treatments can take time to work.

These blocked pores, filled with dead skin cells and bacteria, become red, ＿＿＿＿, and pus-filled, forming pimples.$r$, $r$[]$r$::jsonb, $r$["tender"]$r$::jsonb, $r$正確答案：tender。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["tender"]}], "wordBank": ["(A) reduce", "(B) permanent", "(C) more", "(D) adopt", "(E) less", "(AB) tender", "(AC) emerges", "(AD) scarce"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "41-46"}$r$::jsonb, $r$bdd5f0b4986f93c723fc2c85b8a107682095b616324cd579853faf808a4d30d8$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bdd5f0b4986f93c723fc2c85b8a107682095b616324cd579853faf808a4d30d8$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
Acne is caused by the natural oil our skin produces to prevent dryness. However, too much oil can block pores, the small holes in the skin from which oil __(41)__. These blocked pores, filled with dead skin cells and bacteria, become red, __(42)__, and pus-filled, forming pimples. Teenagers are __(43)__ likely to suffer from acne due to hormonal changes during puberty, which increases oil production and results in more zits.

Fortunately, there are ways to manage acne. Washing your face with warm water and soap twice a day can help __(44)__ oil and keep pores clean, lowering the chances of zits developing. However, if you already have a pimple, resist picking or popping it, as this can worsen swelling and cause a __(45)__ scar. Pimples usually heal on their own. If acne persists despite the skincare routines you __(46)__, consult a doctor before using any medication, and carefully follow their instructions. Be patient, as treatments can take time to work.

Teenagers are ＿＿＿＿ likely to suffer from acne due to hormonal changes during puberty, which increases oil production and results in more zits.$r$, $r$[]$r$::jsonb, $r$["more"]$r$::jsonb, $r$正確答案：more。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["more"]}], "wordBank": ["(A) reduce", "(B) permanent", "(C) more", "(D) adopt", "(E) less", "(AB) tender", "(AC) emerges", "(AD) scarce"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "41-46"}$r$::jsonb, $r$b81ee7a84c40c146644555475556f74e7a0e4cb1ae06520e20f6cf655582505d$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b81ee7a84c40c146644555475556f74e7a0e4cb1ae06520e20f6cf655582505d$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
Acne is caused by the natural oil our skin produces to prevent dryness. However, too much oil can block pores, the small holes in the skin from which oil __(41)__. These blocked pores, filled with dead skin cells and bacteria, become red, __(42)__, and pus-filled, forming pimples. Teenagers are __(43)__ likely to suffer from acne due to hormonal changes during puberty, which increases oil production and results in more zits.

Fortunately, there are ways to manage acne. Washing your face with warm water and soap twice a day can help __(44)__ oil and keep pores clean, lowering the chances of zits developing. However, if you already have a pimple, resist picking or popping it, as this can worsen swelling and cause a __(45)__ scar. Pimples usually heal on their own. If acne persists despite the skincare routines you __(46)__, consult a doctor before using any medication, and carefully follow their instructions. Be patient, as treatments can take time to work.

Washing your face with warm water and soap twice a day can help ＿＿＿＿ oil and keep pores clean, lowering the chances of zits developing.$r$, $r$[]$r$::jsonb, $r$["reduce"]$r$::jsonb, $r$正確答案：reduce。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["reduce"]}], "wordBank": ["(A) reduce", "(B) permanent", "(C) more", "(D) adopt", "(E) less", "(AB) tender", "(AC) emerges", "(AD) scarce"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "41-46"}$r$::jsonb, $r$167de8d125eceee852fb3c6ab7d04d969a7c0c13f9360f8a3caf1ae0ab5dea9c$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$167de8d125eceee852fb3c6ab7d04d969a7c0c13f9360f8a3caf1ae0ab5dea9c$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
Acne is caused by the natural oil our skin produces to prevent dryness. However, too much oil can block pores, the small holes in the skin from which oil __(41)__. These blocked pores, filled with dead skin cells and bacteria, become red, __(42)__, and pus-filled, forming pimples. Teenagers are __(43)__ likely to suffer from acne due to hormonal changes during puberty, which increases oil production and results in more zits.

Fortunately, there are ways to manage acne. Washing your face with warm water and soap twice a day can help __(44)__ oil and keep pores clean, lowering the chances of zits developing. However, if you already have a pimple, resist picking or popping it, as this can worsen swelling and cause a __(45)__ scar. Pimples usually heal on their own. If acne persists despite the skincare routines you __(46)__, consult a doctor before using any medication, and carefully follow their instructions. Be patient, as treatments can take time to work.

However, if you already have a pimple, resist picking or popping it, as this can worsen swelling and cause a ＿＿＿＿ scar.$r$, $r$[]$r$::jsonb, $r$["permanent"]$r$::jsonb, $r$正確答案：permanent。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["permanent"]}], "wordBank": ["(A) reduce", "(B) permanent", "(C) more", "(D) adopt", "(E) less", "(AB) tender", "(AC) emerges", "(AD) scarce"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "41-46"}$r$::jsonb, $r$b619a9babf643f66435c5d007226eb7af46cb93a6cb01c4cc1def26aa5dcd2ed$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b619a9babf643f66435c5d007226eb7af46cb93a6cb01c4cc1def26aa5dcd2ed$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
Acne is caused by the natural oil our skin produces to prevent dryness. However, too much oil can block pores, the small holes in the skin from which oil __(41)__. These blocked pores, filled with dead skin cells and bacteria, become red, __(42)__, and pus-filled, forming pimples. Teenagers are __(43)__ likely to suffer from acne due to hormonal changes during puberty, which increases oil production and results in more zits.

Fortunately, there are ways to manage acne. Washing your face with warm water and soap twice a day can help __(44)__ oil and keep pores clean, lowering the chances of zits developing. However, if you already have a pimple, resist picking or popping it, as this can worsen swelling and cause a __(45)__ scar. Pimples usually heal on their own. If acne persists despite the skincare routines you __(46)__, consult a doctor before using any medication, and carefully follow their instructions. Be patient, as treatments can take time to work.

If acne persists despite the skincare routines you ＿＿＿＿, consult a doctor before using any medication, and carefully follow their instructions.$r$, $r$[]$r$::jsonb, $r$["adopt"]$r$::jsonb, $r$正確答案：adopt。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["adopt"]}], "wordBank": ["(A) reduce", "(B) permanent", "(C) more", "(D) adopt", "(E) less", "(AB) tender", "(AC) emerges", "(AD) scarce"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "41-46"}$r$::jsonb, $r$c53bd48674424ce1068171c74e281ab86cb91345948b4766593be135dcf945a1$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c53bd48674424ce1068171c74e281ab86cb91345948b4766593be135dcf945a1$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-51 題】
The longest day of the year is called the summer solstice. As winter’s long nights __(47)__, each day seems to become a little longer. This gradual increase in sunlight reaches its __(48)__ in June, marking the longest day of the year before the days start to shorten again.

The summer solstice, due to Earth’s tilt, varies by hemisphere. In June, the northern hemisphere experiences the most daylight as the Earth’s tilt __(49)__ the North Pole to the sun for a longer duration. Similarly, in December, the southern hemisphere has its longest day as the South Pole faces the sun. During these times, the __(50)__ poles experience less sunlight and consequently shorter days. This solar event is traditionally __(51)__ life and fertility. That is the reason why many countries still celebrate the day in various ways nowadays.

As winter’s long nights ＿＿＿＿, each day seems to become a little longer.$r$, $r$[]$r$::jsonb, $r$["depart"]$r$::jsonb, $r$正確答案：depart。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["depart"]}], "wordBank": ["(A) exposes", "(B) opposite", "(C) maximum", "(D) depart", "(E) associated with", "(AB) separated from"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "47-51"}$r$::jsonb, $r$ba76c41eb91dd4f6d99b29513bd40ac8a9ec1fe76e40d2cbc4628f616e9ea69a$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ba76c41eb91dd4f6d99b29513bd40ac8a9ec1fe76e40d2cbc4628f616e9ea69a$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-51 題】
The longest day of the year is called the summer solstice. As winter’s long nights __(47)__, each day seems to become a little longer. This gradual increase in sunlight reaches its __(48)__ in June, marking the longest day of the year before the days start to shorten again.

The summer solstice, due to Earth’s tilt, varies by hemisphere. In June, the northern hemisphere experiences the most daylight as the Earth’s tilt __(49)__ the North Pole to the sun for a longer duration. Similarly, in December, the southern hemisphere has its longest day as the South Pole faces the sun. During these times, the __(50)__ poles experience less sunlight and consequently shorter days. This solar event is traditionally __(51)__ life and fertility. That is the reason why many countries still celebrate the day in various ways nowadays.

This gradual increase in sunlight reaches its ＿＿＿＿ in June, marking the longest day of the year before the days start to shorten again.$r$, $r$[]$r$::jsonb, $r$["maximum"]$r$::jsonb, $r$正確答案：maximum。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["maximum"]}], "wordBank": ["(A) exposes", "(B) opposite", "(C) maximum", "(D) depart", "(E) associated with", "(AB) separated from"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "47-51"}$r$::jsonb, $r$479971fb2b3c10a4d1d31e3be25ee8c171dd120d43daf5e91ce45c7f3ca0ba94$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$479971fb2b3c10a4d1d31e3be25ee8c171dd120d43daf5e91ce45c7f3ca0ba94$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-51 題】
The longest day of the year is called the summer solstice. As winter’s long nights __(47)__, each day seems to become a little longer. This gradual increase in sunlight reaches its __(48)__ in June, marking the longest day of the year before the days start to shorten again.

The summer solstice, due to Earth’s tilt, varies by hemisphere. In June, the northern hemisphere experiences the most daylight as the Earth’s tilt __(49)__ the North Pole to the sun for a longer duration. Similarly, in December, the southern hemisphere has its longest day as the South Pole faces the sun. During these times, the __(50)__ poles experience less sunlight and consequently shorter days. This solar event is traditionally __(51)__ life and fertility. That is the reason why many countries still celebrate the day in various ways nowadays.

In June, the northern hemisphere experiences the most daylight as the Earth’s tilt ＿＿＿＿ the North Pole to the sun for a longer duration.$r$, $r$[]$r$::jsonb, $r$["exposes"]$r$::jsonb, $r$正確答案：exposes。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["exposes"]}], "wordBank": ["(A) exposes", "(B) opposite", "(C) maximum", "(D) depart", "(E) associated with", "(AB) separated from"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "47-51"}$r$::jsonb, $r$31ec00bdcf17a573d704e43f9d7b0088e72939f29411f73b2252044e514b5f62$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31ec00bdcf17a573d704e43f9d7b0088e72939f29411f73b2252044e514b5f62$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-51 題】
The longest day of the year is called the summer solstice. As winter’s long nights __(47)__, each day seems to become a little longer. This gradual increase in sunlight reaches its __(48)__ in June, marking the longest day of the year before the days start to shorten again.

The summer solstice, due to Earth’s tilt, varies by hemisphere. In June, the northern hemisphere experiences the most daylight as the Earth’s tilt __(49)__ the North Pole to the sun for a longer duration. Similarly, in December, the southern hemisphere has its longest day as the South Pole faces the sun. During these times, the __(50)__ poles experience less sunlight and consequently shorter days. This solar event is traditionally __(51)__ life and fertility. That is the reason why many countries still celebrate the day in various ways nowadays.

During these times, the ＿＿＿＿ poles experience less sunlight and consequently shorter days.$r$, $r$[]$r$::jsonb, $r$["opposite"]$r$::jsonb, $r$正確答案：opposite。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["opposite"]}], "wordBank": ["(A) exposes", "(B) opposite", "(C) maximum", "(D) depart", "(E) associated with", "(AB) separated from"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "47-51"}$r$::jsonb, $r$235752fe6b31a56b7cf08329aea2508a2272e08df73bb2ef2f3e4e82740815f5$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$235752fe6b31a56b7cf08329aea2508a2272e08df73bb2ef2f3e4e82740815f5$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-51 題】
The longest day of the year is called the summer solstice. As winter’s long nights __(47)__, each day seems to become a little longer. This gradual increase in sunlight reaches its __(48)__ in June, marking the longest day of the year before the days start to shorten again.

The summer solstice, due to Earth’s tilt, varies by hemisphere. In June, the northern hemisphere experiences the most daylight as the Earth’s tilt __(49)__ the North Pole to the sun for a longer duration. Similarly, in December, the southern hemisphere has its longest day as the South Pole faces the sun. During these times, the __(50)__ poles experience less sunlight and consequently shorter days. This solar event is traditionally __(51)__ life and fertility. That is the reason why many countries still celebrate the day in various ways nowadays.

This solar event is traditionally ＿＿＿＿ life and fertility.$r$, $r$[]$r$::jsonb, $r$["associated with"]$r$::jsonb, $r$正確答案：associated with。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["associated with"]}], "wordBank": ["(A) exposes", "(B) opposite", "(C) maximum", "(D) depart", "(E) associated with", "(AB) separated from"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "47-51"}$r$::jsonb, $r$67f31a003e6c6f80f8f29dd26eef2dc1148eedcac32d4d7c3df46865bd726117$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67f31a003e6c6f80f8f29dd26eef2dc1148eedcac32d4d7c3df46865bd726117$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Florence, sitting on the Arno River in Tuscany, is one of Europe’s most beautiful cities. Rich in centuries of historic and artistic achievements, Florence remains a destination unlike any other, a place that should not be missed. Speaking of its history, Florence’s __(52)__ banking system and wool trade helped it grow into an independent city-state. Nonetheless, it wasn’t until the powerful Medici family gained control of Florence __(53)__ the city really began to shine as a crucial historic center. The Medici family ruled Florence for around 300 years during the Renaissance.

Art lovers flock to Florence, and they should not miss two __(54)__: the Uffizi Gallery and the Galleria dell’Accademia. Furthermore, Florence is also home to many beautiful historic buildings, including The Duomo, one of Italy’s largest churches. Climbing the 463 steps to the top of the Duomo __(55)__ you __(55)__ excellent views across the city. No wonder Florence’s outstanding art and rich history draw visitors __(56)__. Walking through its streets feels like stepping back in time and journeying into the heart of European civilization.

Speaking of its history, Florence’s ＿＿＿＿ banking system and wool trade helped it grow into an independent city-state.$r$, $r$[]$r$::jsonb, $r$["incredible"]$r$::jsonb, $r$正確答案：incredible。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["incredible"]}], "wordBank": ["(A) rewards...with", "(B) that", "(C) costumes", "(D) fills...with", "(E) must-sees", "(AB) incredible", "(AC) worldwide"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$51566afa18d517e80e62253f6ae96292288f3a9608abca65ee0838e713a54487$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$51566afa18d517e80e62253f6ae96292288f3a9608abca65ee0838e713a54487$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Florence, sitting on the Arno River in Tuscany, is one of Europe’s most beautiful cities. Rich in centuries of historic and artistic achievements, Florence remains a destination unlike any other, a place that should not be missed. Speaking of its history, Florence’s __(52)__ banking system and wool trade helped it grow into an independent city-state. Nonetheless, it wasn’t until the powerful Medici family gained control of Florence __(53)__ the city really began to shine as a crucial historic center. The Medici family ruled Florence for around 300 years during the Renaissance.

Art lovers flock to Florence, and they should not miss two __(54)__: the Uffizi Gallery and the Galleria dell’Accademia. Furthermore, Florence is also home to many beautiful historic buildings, including The Duomo, one of Italy’s largest churches. Climbing the 463 steps to the top of the Duomo __(55)__ you __(55)__ excellent views across the city. No wonder Florence’s outstanding art and rich history draw visitors __(56)__. Walking through its streets feels like stepping back in time and journeying into the heart of European civilization.

Nonetheless, it wasn’t until the powerful Medici family gained control of Florence ＿＿＿＿ the city really began to shine as a crucial historic center.$r$, $r$[]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：that。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["that"]}], "wordBank": ["(A) rewards...with", "(B) that", "(C) costumes", "(D) fills...with", "(E) must-sees", "(AB) incredible", "(AC) worldwide"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$2acd96afab34a02abf5cde741549f0a19663aa100a971b42857184ebf8de9478$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2acd96afab34a02abf5cde741549f0a19663aa100a971b42857184ebf8de9478$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Florence, sitting on the Arno River in Tuscany, is one of Europe’s most beautiful cities. Rich in centuries of historic and artistic achievements, Florence remains a destination unlike any other, a place that should not be missed. Speaking of its history, Florence’s __(52)__ banking system and wool trade helped it grow into an independent city-state. Nonetheless, it wasn’t until the powerful Medici family gained control of Florence __(53)__ the city really began to shine as a crucial historic center. The Medici family ruled Florence for around 300 years during the Renaissance.

Art lovers flock to Florence, and they should not miss two __(54)__: the Uffizi Gallery and the Galleria dell’Accademia. Furthermore, Florence is also home to many beautiful historic buildings, including The Duomo, one of Italy’s largest churches. Climbing the 463 steps to the top of the Duomo __(55)__ you __(55)__ excellent views across the city. No wonder Florence’s outstanding art and rich history draw visitors __(56)__. Walking through its streets feels like stepping back in time and journeying into the heart of European civilization.

Art lovers flock to Florence, and they should not miss two ＿＿＿＿: the Uffizi Gallery and the Galleria dell’Accademia.$r$, $r$[]$r$::jsonb, $r$["must-sees"]$r$::jsonb, $r$正確答案：must-sees。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["must-sees"]}], "wordBank": ["(A) rewards...with", "(B) that", "(C) costumes", "(D) fills...with", "(E) must-sees", "(AB) incredible", "(AC) worldwide"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$2d1d144a3ef07506703c01661cd2c498a6e6b61637475c87fca5f683ee0a9ac2$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2d1d144a3ef07506703c01661cd2c498a6e6b61637475c87fca5f683ee0a9ac2$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Florence, sitting on the Arno River in Tuscany, is one of Europe’s most beautiful cities. Rich in centuries of historic and artistic achievements, Florence remains a destination unlike any other, a place that should not be missed. Speaking of its history, Florence’s __(52)__ banking system and wool trade helped it grow into an independent city-state. Nonetheless, it wasn’t until the powerful Medici family gained control of Florence __(53)__ the city really began to shine as a crucial historic center. The Medici family ruled Florence for around 300 years during the Renaissance.

Art lovers flock to Florence, and they should not miss two __(54)__: the Uffizi Gallery and the Galleria dell’Accademia. Furthermore, Florence is also home to many beautiful historic buildings, including The Duomo, one of Italy’s largest churches. Climbing the 463 steps to the top of the Duomo __(55)__ you __(55)__ excellent views across the city. No wonder Florence’s outstanding art and rich history draw visitors __(56)__. Walking through its streets feels like stepping back in time and journeying into the heart of European civilization.

Climbing the 463 steps to the top of the Duomo ＿＿＿＿ you ＿＿＿＿ excellent views across the city.$r$, $r$[]$r$::jsonb, $r$["rewards...with"]$r$::jsonb, $r$正確答案：rewards...with。$r$, $r${"blanks": [{"hint": "", "points": 0.5, "answers": ["rewards"]}, {"hint": "", "points": 0.5, "answers": ["with"]}], "wordBank": ["(A) rewards...with", "(B) that", "(C) costumes", "(D) fills...with", "(E) must-sees", "(AB) incredible", "(AC) worldwide"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$6e0396916bfb3d7003fdc33012ed05733cb99d7bc372bf240b7c167e9dddb4d0$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6e0396916bfb3d7003fdc33012ed05733cb99d7bc372bf240b7c167e9dddb4d0$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Florence, sitting on the Arno River in Tuscany, is one of Europe’s most beautiful cities. Rich in centuries of historic and artistic achievements, Florence remains a destination unlike any other, a place that should not be missed. Speaking of its history, Florence’s __(52)__ banking system and wool trade helped it grow into an independent city-state. Nonetheless, it wasn’t until the powerful Medici family gained control of Florence __(53)__ the city really began to shine as a crucial historic center. The Medici family ruled Florence for around 300 years during the Renaissance.

Art lovers flock to Florence, and they should not miss two __(54)__: the Uffizi Gallery and the Galleria dell’Accademia. Furthermore, Florence is also home to many beautiful historic buildings, including The Duomo, one of Italy’s largest churches. Climbing the 463 steps to the top of the Duomo __(55)__ you __(55)__ excellent views across the city. No wonder Florence’s outstanding art and rich history draw visitors __(56)__. Walking through its streets feels like stepping back in time and journeying into the heart of European civilization.

No wonder Florence’s outstanding art and rich history draw visitors ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["worldwide"]$r$::jsonb, $r$正確答案：worldwide。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["worldwide"]}], "wordBank": ["(A) rewards...with", "(B) that", "(C) costumes", "(D) fills...with", "(E) must-sees", "(AB) incredible", "(AC) worldwide"], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$264f8080ff318dd75be1627fc41995dd3abb87d50908d732f81e8bafc503c674$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$264f8080ff318dd75be1627fc41995dd3abb87d50908d732f81e8bafc503c674$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Born humbly on the shores of Hawaii in 1915, beach volleyball has blossomed into a global trend. This fun and competitive sport quickly spread from Waikiki Beach to sunny California, where beach volleyball clubs sprang up. __(57)__ By 1996, beach volleyball reached a major milestone, becoming an official Olympic event.

__(58)__ Unlike most sports, it requires minimal equipment: just a ball, a net, and a beach! But its appeal goes beyond mere convenience. The often stunning surroundings and the athletes’ impressive skills make it a captivating display.

While beach volleyball bears similarities to its indoor counterpart, key differences set it apart. Beach courts are smaller, fostering a faster-paced game. __(59)__ Scoring is also slightly adjusted — the first team to 21 points wins a set (instead of 25 in indoor volleyball), and victory requires only two sets (instead of three).

This summer, the sport takes center stage as the world’s best players battle for Olympic gold in Paris! __(60)__ Beach volleyball has come a long way since its humble beginnings, and with the Olympics approaching, fans are eagerly anticipating the next chapter in this exciting story.

This fun and competitive sport quickly spread from Waikiki Beach to sunny California, where beach volleyball clubs sprang up. __________ By 1996, beach volleyball reached a major milestone, becoming an official Olympic event.$r$, $r$["The competition will be held in a specially built outdoor arena at the Champ-de-Mars park, right by the Eiffel Tower.", "Beach volleyball’s rising popularity was partly due to its accessibility.", "Interestingly, the first official beach volleyball rules borrowed heavily from those used in traditional backyard badminton.", "Formal tournaments soon followed, attracting audiences all over the world.", "Another distinction lies in the number of players: beach volleyball has just two per team compared to six indoors, demanding greater quickness from each player."]$r$::jsonb, $r$["Formal tournaments soon followed, attracting audiences all over the world."]$r$::jsonb, $r$正確答案：(D)Formal tournaments soon followed, attracting audiences all over the world.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$27ebc54a1dd279c9f53d83a49b3dbb57251aa5017ac7c66a758d20ec2c2acc08$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$27ebc54a1dd279c9f53d83a49b3dbb57251aa5017ac7c66a758d20ec2c2acc08$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Born humbly on the shores of Hawaii in 1915, beach volleyball has blossomed into a global trend. This fun and competitive sport quickly spread from Waikiki Beach to sunny California, where beach volleyball clubs sprang up. __(57)__ By 1996, beach volleyball reached a major milestone, becoming an official Olympic event.

__(58)__ Unlike most sports, it requires minimal equipment: just a ball, a net, and a beach! But its appeal goes beyond mere convenience. The often stunning surroundings and the athletes’ impressive skills make it a captivating display.

While beach volleyball bears similarities to its indoor counterpart, key differences set it apart. Beach courts are smaller, fostering a faster-paced game. __(59)__ Scoring is also slightly adjusted — the first team to 21 points wins a set (instead of 25 in indoor volleyball), and victory requires only two sets (instead of three).

This summer, the sport takes center stage as the world’s best players battle for Olympic gold in Paris! __(60)__ Beach volleyball has come a long way since its humble beginnings, and with the Olympics approaching, fans are eagerly anticipating the next chapter in this exciting story.

__________ Unlike most sports, it requires minimal equipment: just a ball, a net, and a beach!$r$, $r$["The competition will be held in a specially built outdoor arena at the Champ-de-Mars park, right by the Eiffel Tower.", "Beach volleyball’s rising popularity was partly due to its accessibility.", "Interestingly, the first official beach volleyball rules borrowed heavily from those used in traditional backyard badminton.", "Formal tournaments soon followed, attracting audiences all over the world.", "Another distinction lies in the number of players: beach volleyball has just two per team compared to six indoors, demanding greater quickness from each player."]$r$::jsonb, $r$["Beach volleyball’s rising popularity was partly due to its accessibility."]$r$::jsonb, $r$正確答案：(B)Beach volleyball’s rising popularity was partly due to its accessibility.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$d0bf5721e5d7706fa4364e1c210e981b6b6be50f59df241ab978bf4b4bcebb37$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d0bf5721e5d7706fa4364e1c210e981b6b6be50f59df241ab978bf4b4bcebb37$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Born humbly on the shores of Hawaii in 1915, beach volleyball has blossomed into a global trend. This fun and competitive sport quickly spread from Waikiki Beach to sunny California, where beach volleyball clubs sprang up. __(57)__ By 1996, beach volleyball reached a major milestone, becoming an official Olympic event.

__(58)__ Unlike most sports, it requires minimal equipment: just a ball, a net, and a beach! But its appeal goes beyond mere convenience. The often stunning surroundings and the athletes’ impressive skills make it a captivating display.

While beach volleyball bears similarities to its indoor counterpart, key differences set it apart. Beach courts are smaller, fostering a faster-paced game. __(59)__ Scoring is also slightly adjusted — the first team to 21 points wins a set (instead of 25 in indoor volleyball), and victory requires only two sets (instead of three).

This summer, the sport takes center stage as the world’s best players battle for Olympic gold in Paris! __(60)__ Beach volleyball has come a long way since its humble beginnings, and with the Olympics approaching, fans are eagerly anticipating the next chapter in this exciting story.

While beach volleyball bears similarities to its indoor counterpart, key differences set it apart. Beach courts are smaller, fostering a faster-paced game. __________ Scoring is also slightly adjusted — the first team to 21 points wins a set (instead of 25 in indoor volleyball), and victory requires only two sets (instead of three).$r$, $r$["The competition will be held in a specially built outdoor arena at the Champ-de-Mars park, right by the Eiffel Tower.", "Beach volleyball’s rising popularity was partly due to its accessibility.", "Interestingly, the first official beach volleyball rules borrowed heavily from those used in traditional backyard badminton.", "Formal tournaments soon followed, attracting audiences all over the world.", "Another distinction lies in the number of players: beach volleyball has just two per team compared to six indoors, demanding greater quickness from each player."]$r$::jsonb, $r$["Another distinction lies in the number of players: beach volleyball has just two per team compared to six indoors, demanding greater quickness from each player."]$r$::jsonb, $r$正確答案：(E)Another distinction lies in the number of players: beach volleyball has just two per team compared to six indoors, demanding greater quickness from each player.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$f08fa30a3b930315f19ecf5b14a67b26a9b4a581aed604f83e26ba6101aad8b3$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f08fa30a3b930315f19ecf5b14a67b26a9b4a581aed604f83e26ba6101aad8b3$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Born humbly on the shores of Hawaii in 1915, beach volleyball has blossomed into a global trend. This fun and competitive sport quickly spread from Waikiki Beach to sunny California, where beach volleyball clubs sprang up. __(57)__ By 1996, beach volleyball reached a major milestone, becoming an official Olympic event.

__(58)__ Unlike most sports, it requires minimal equipment: just a ball, a net, and a beach! But its appeal goes beyond mere convenience. The often stunning surroundings and the athletes’ impressive skills make it a captivating display.

While beach volleyball bears similarities to its indoor counterpart, key differences set it apart. Beach courts are smaller, fostering a faster-paced game. __(59)__ Scoring is also slightly adjusted — the first team to 21 points wins a set (instead of 25 in indoor volleyball), and victory requires only two sets (instead of three).

This summer, the sport takes center stage as the world’s best players battle for Olympic gold in Paris! __(60)__ Beach volleyball has come a long way since its humble beginnings, and with the Olympics approaching, fans are eagerly anticipating the next chapter in this exciting story.

This summer, the sport takes center stage as the world’s best players battle for Olympic gold in Paris! __________ Beach volleyball has come a long way since its humble beginnings, and with the Olympics approaching, fans are eagerly anticipating the next chapter in this exciting story.$r$, $r$["The competition will be held in a specially built outdoor arena at the Champ-de-Mars park, right by the Eiffel Tower.", "Beach volleyball’s rising popularity was partly due to its accessibility.", "Interestingly, the first official beach volleyball rules borrowed heavily from those used in traditional backyard badminton.", "Formal tournaments soon followed, attracting audiences all over the world.", "Another distinction lies in the number of players: beach volleyball has just two per team compared to six indoors, demanding greater quickness from each player."]$r$::jsonb, $r$["The competition will be held in a specially built outdoor arena at the Champ-de-Mars park, right by the Eiffel Tower."]$r$::jsonb, $r$正確答案：(A)The competition will be held in a specially built outdoor arena at the Champ-de-Mars park, right by the Eiffel Tower.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$3e29faa526b5686512a2834634d911ef176d647fc6fc38c25ca142972bf1d1f2$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3e29faa526b5686512a2834634d911ef176d647fc6fc38c25ca142972bf1d1f2$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
“Mamma Mia!” is a joyful and nostalgic musical, adapted from the first script by British playwright Catherine Johnson and based on the songs of the famous Swedish pop group ABBA. Since its premiere in London’s West End in 1999, this musical has been beloved and welcomed by audiences around the world, and was adapted into a film of the same name in 2008.

The story unfolds on a beautiful Greek island, revolving around the impending wedding of the young girl Sophie. Raised solely by her mother Donna, Sophie is unaware of her father’s identity. On the eve of her wedding, Sophie discovers from her mother’s diary that there are three men who could potentially be her father: Sam, Bill, and Harry. To uncover her true parentage, Sophie secretly invites these three men to attend her wedding.

As the wedding approaches, Sophie’s mother Donna is both surprised and perplexed by the arrival of these three former lovers. The plot gradually unfolds amidst nostalgic music and humorous situations, revealing the past relationships between Donna and these three men. Each potential father brings with himself a different personality and story, adding to the liveliness and surprises of the wedding.

The most notable feature of “Mamma Mia!” is its cheerful music and dance. ABBA’s classic songs such as “Dancing Queen,” “Mamma Mia,” and “Super Trouper” are cleverly woven into the storyline, serving as crucial elements driving the plot forward. These songs not only allow audiences to relive the pop music of the 70s but also express the emotions and thoughts of the characters through the power of music.

This musical has achieved tremendous success globally, attracting countless audiences both in stage productions and the film adaptation. Its success lies not only in the widespread influence of ABBA’s music but also in its heartwarming, humorous, and enchanting storyline. Through Sophie’s journey to find her father, audiences can experience multiple themes of family, love, and self-discovery.

In addition to its music and story, the visual effects of “Mamma Mia!” are equally impressive. The beautiful landscapes of the Greek islands, dazzling costume designs, and energetic dance choreography all provide great visual satisfaction to the audience.

In summary, “Mamma Mia!” is a vibrant and charming musical whose success is not only attributed to its excellent music and dance but also to its portrayal of a touching story about love, family, and self-discovery. This musical reminds us that no matter how complex the past may be, love and understanding can always lead to a brighter future.

What is the passage mainly about?$r$, $r$["A famous writer successfully adapting her story into a blockbuster.", "A funny story about a young lady finding her real father in Greece.", "A popular musical with its joyful music and dance and touching plot.", "A well-known band playing many classic songs for a popular musical."]$r$::jsonb, $r$["A popular musical with its joyful music and dance and touching plot."]$r$::jsonb, $r$正確答案：(C)A popular musical with its joyful music and dance and touching plot.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$9b872f722efad61856e26f27acd42762d8e1d78f43fef0407301821d37ea8ce0$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b872f722efad61856e26f27acd42762d8e1d78f43fef0407301821d37ea8ce0$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
“Mamma Mia!” is a joyful and nostalgic musical, adapted from the first script by British playwright Catherine Johnson and based on the songs of the famous Swedish pop group ABBA. Since its premiere in London’s West End in 1999, this musical has been beloved and welcomed by audiences around the world, and was adapted into a film of the same name in 2008.

The story unfolds on a beautiful Greek island, revolving around the impending wedding of the young girl Sophie. Raised solely by her mother Donna, Sophie is unaware of her father’s identity. On the eve of her wedding, Sophie discovers from her mother’s diary that there are three men who could potentially be her father: Sam, Bill, and Harry. To uncover her true parentage, Sophie secretly invites these three men to attend her wedding.

As the wedding approaches, Sophie’s mother Donna is both surprised and perplexed by the arrival of these three former lovers. The plot gradually unfolds amidst nostalgic music and humorous situations, revealing the past relationships between Donna and these three men. Each potential father brings with himself a different personality and story, adding to the liveliness and surprises of the wedding.

The most notable feature of “Mamma Mia!” is its cheerful music and dance. ABBA’s classic songs such as “Dancing Queen,” “Mamma Mia,” and “Super Trouper” are cleverly woven into the storyline, serving as crucial elements driving the plot forward. These songs not only allow audiences to relive the pop music of the 70s but also express the emotions and thoughts of the characters through the power of music.

This musical has achieved tremendous success globally, attracting countless audiences both in stage productions and the film adaptation. Its success lies not only in the widespread influence of ABBA’s music but also in its heartwarming, humorous, and enchanting storyline. Through Sophie’s journey to find her father, audiences can experience multiple themes of family, love, and self-discovery.

In addition to its music and story, the visual effects of “Mamma Mia!” are equally impressive. The beautiful landscapes of the Greek islands, dazzling costume designs, and energetic dance choreography all provide great visual satisfaction to the audience.

In summary, “Mamma Mia!” is a vibrant and charming musical whose success is not only attributed to its excellent music and dance but also to its portrayal of a touching story about love, family, and self-discovery. This musical reminds us that no matter how complex the past may be, love and understanding can always lead to a brighter future.

According to the passage, which statement about the plot in “Mamma Mia” is true?$r$, $r$["Sophie is adopted and raised by her single mother Donna.", "Donna doesn’t know her former lovers will come to the wedding.", "Donna tells Sophie that one of the three men could be her father.", "Sophie surprisingly marries one of her possible fathers."]$r$::jsonb, $r$["Donna doesn’t know her former lovers will come to the wedding."]$r$::jsonb, $r$正確答案：(B)Donna doesn’t know her former lovers will come to the wedding.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$2418ad66d2a3a06fd9cdff52fbadf8ba61987d66f0e1f66fac73e81f33f66523$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2418ad66d2a3a06fd9cdff52fbadf8ba61987d66f0e1f66fac73e81f33f66523$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
“Mamma Mia!” is a joyful and nostalgic musical, adapted from the first script by British playwright Catherine Johnson and based on the songs of the famous Swedish pop group ABBA. Since its premiere in London’s West End in 1999, this musical has been beloved and welcomed by audiences around the world, and was adapted into a film of the same name in 2008.

The story unfolds on a beautiful Greek island, revolving around the impending wedding of the young girl Sophie. Raised solely by her mother Donna, Sophie is unaware of her father’s identity. On the eve of her wedding, Sophie discovers from her mother’s diary that there are three men who could potentially be her father: Sam, Bill, and Harry. To uncover her true parentage, Sophie secretly invites these three men to attend her wedding.

As the wedding approaches, Sophie’s mother Donna is both surprised and perplexed by the arrival of these three former lovers. The plot gradually unfolds amidst nostalgic music and humorous situations, revealing the past relationships between Donna and these three men. Each potential father brings with himself a different personality and story, adding to the liveliness and surprises of the wedding.

The most notable feature of “Mamma Mia!” is its cheerful music and dance. ABBA’s classic songs such as “Dancing Queen,” “Mamma Mia,” and “Super Trouper” are cleverly woven into the storyline, serving as crucial elements driving the plot forward. These songs not only allow audiences to relive the pop music of the 70s but also express the emotions and thoughts of the characters through the power of music.

This musical has achieved tremendous success globally, attracting countless audiences both in stage productions and the film adaptation. Its success lies not only in the widespread influence of ABBA’s music but also in its heartwarming, humorous, and enchanting storyline. Through Sophie’s journey to find her father, audiences can experience multiple themes of family, love, and self-discovery.

In addition to its music and story, the visual effects of “Mamma Mia!” are equally impressive. The beautiful landscapes of the Greek islands, dazzling costume designs, and energetic dance choreography all provide great visual satisfaction to the audience.

In summary, “Mamma Mia!” is a vibrant and charming musical whose success is not only attributed to its excellent music and dance but also to its portrayal of a touching story about love, family, and self-discovery. This musical reminds us that no matter how complex the past may be, love and understanding can always lead to a brighter future.

Why does the writer mention ABBA’s songs in paragraph 4?$r$, $r$["To show that the music and story perfectly match.", "To prove the popularity of the Swedish pop group.", "To emphasize the power of pop music in the 1970s.", "To recall the lifestyle, music and fashion in the past."]$r$::jsonb, $r$["To show that the music and story perfectly match."]$r$::jsonb, $r$正確答案：(A)To show that the music and story perfectly match.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$be4d49507447dffb1c05ad7a4d53f1cdc5ca1973f530c2cef7e309340f32dd37$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$be4d49507447dffb1c05ad7a4d53f1cdc5ca1973f530c2cef7e309340f32dd37$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
“Mamma Mia!” is a joyful and nostalgic musical, adapted from the first script by British playwright Catherine Johnson and based on the songs of the famous Swedish pop group ABBA. Since its premiere in London’s West End in 1999, this musical has been beloved and welcomed by audiences around the world, and was adapted into a film of the same name in 2008.

The story unfolds on a beautiful Greek island, revolving around the impending wedding of the young girl Sophie. Raised solely by her mother Donna, Sophie is unaware of her father’s identity. On the eve of her wedding, Sophie discovers from her mother’s diary that there are three men who could potentially be her father: Sam, Bill, and Harry. To uncover her true parentage, Sophie secretly invites these three men to attend her wedding.

As the wedding approaches, Sophie’s mother Donna is both surprised and perplexed by the arrival of these three former lovers. The plot gradually unfolds amidst nostalgic music and humorous situations, revealing the past relationships between Donna and these three men. Each potential father brings with himself a different personality and story, adding to the liveliness and surprises of the wedding.

The most notable feature of “Mamma Mia!” is its cheerful music and dance. ABBA’s classic songs such as “Dancing Queen,” “Mamma Mia,” and “Super Trouper” are cleverly woven into the storyline, serving as crucial elements driving the plot forward. These songs not only allow audiences to relive the pop music of the 70s but also express the emotions and thoughts of the characters through the power of music.

This musical has achieved tremendous success globally, attracting countless audiences both in stage productions and the film adaptation. Its success lies not only in the widespread influence of ABBA’s music but also in its heartwarming, humorous, and enchanting storyline. Through Sophie’s journey to find her father, audiences can experience multiple themes of family, love, and self-discovery.

In addition to its music and story, the visual effects of “Mamma Mia!” are equally impressive. The beautiful landscapes of the Greek islands, dazzling costume designs, and energetic dance choreography all provide great visual satisfaction to the audience.

In summary, “Mamma Mia!” is a vibrant and charming musical whose success is not only attributed to its excellent music and dance but also to its portrayal of a touching story about love, family, and self-discovery. This musical reminds us that no matter how complex the past may be, love and understanding can always lead to a brighter future.

Where can you possibly find this passage?$r$, $r$["A feature of a band in a pop music magazine", "Film criticism post on a newspaper column", "A foreword at the beginning of a romance novel", "An introduction to a play in a programme booklet"]$r$::jsonb, $r$["An introduction to a play in a programme booklet"]$r$::jsonb, $r$正確答案：(D)An introduction to a play in a programme booklet。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$e70e09fd6239e34bb4d46e4acebe52fe03359f2a5afa7b16cc4a4149e816a123$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e70e09fd6239e34bb4d46e4acebe52fe03359f2a5afa7b16cc4a4149e816a123$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 65-67 題】
Loved by people across South and Central America and beyond, tamales are a food that many couldn’t imagine living without. No one can resist the smell of steaming corn masa stuffed with juicy meat and other ingredients and wrapped in a corn husk to hold it all together. They’ve been a staple dish for thousands of years.

Tamales were created in what is now known as Mexico over 9,000 years ago, in around 7000 BC. Later, Aztec people took tamales into battle with them because they were a complete meal, fully assembled and easily carried. They also gave tamales as gifts to the gods, and used different fillings depending on which ones each god preferred.

When the Spanish arrived in Central America, the Aztec civilization was destroyed, but tamales lived on. People started serving them at Christmas and other religious festivals, and recipes continued to be passed down from generation to generation. Proper tamales took time and effort, but the ingredients weren’t expensive, making them a food that anyone with the right skills could cook up and enjoy.

Because tamales are made from inexpensive ingredients, Mexico’s upper class blamed them for the general population’s poor health back in the nineteenth century. The people wouldn’t let their leaders insult such a major part of their food heritage, to the extent that some historians even think tamales helped start the Mexican Revolution!

Today, tamales come in hundreds of varieties, but they remain strongly tied to culture and tradition. In Mexico, people eat a special cake on January 6, Three Kings’ Day. The cake contains a small doll, and whoever gets the slice with the doll has to invite everyone over for tamales on February 2, the festival of Candlemas. When tamales came to North America in the early 1900s, they were so popular that tamale stands filled the streets in San Antonio, Los Angeles, and other major cities. The local government in Los Angeles tried to ban the stands because there were so many, but they soon found that tamales were better liked than the government officials!

You can find tamales in any place where there has been Spanish influence, such as Venezuela, Peru, the Philippines, and Guam. Wherever you take a bite, you’ll be tasting a delicious piece of culinary history.

Which of the following situation did Aztec people prepare tamales? There might be more than one answer. (4%)$r$, $r$["When they celebrated their birthdays.", "When they were on the battlefields.", "When they honored elderly people.", "When they were at a religious ceremony."]$r$::jsonb, $r$["When they were on the battlefields.", "When they were at a religious ceremony."]$r$::jsonb, $r$正確答案：(B)When they were on the battlefields.、(D)When they were at a religious ceremony.。$r$, $r${"pickCount": 2, "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "65-67"}$r$::jsonb, $r$69b1846a949ab4f2aeea54ffa68db5ab2630f67ab7e5702623e5ca3caf26895f$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$69b1846a949ab4f2aeea54ffa68db5ab2630f67ab7e5702623e5ca3caf26895f$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-67 題】
Loved by people across South and Central America and beyond, tamales are a food that many couldn’t imagine living without. No one can resist the smell of steaming corn masa stuffed with juicy meat and other ingredients and wrapped in a corn husk to hold it all together. They’ve been a staple dish for thousands of years.

Tamales were created in what is now known as Mexico over 9,000 years ago, in around 7000 BC. Later, Aztec people took tamales into battle with them because they were a complete meal, fully assembled and easily carried. They also gave tamales as gifts to the gods, and used different fillings depending on which ones each god preferred.

When the Spanish arrived in Central America, the Aztec civilization was destroyed, but tamales lived on. People started serving them at Christmas and other religious festivals, and recipes continued to be passed down from generation to generation. Proper tamales took time and effort, but the ingredients weren’t expensive, making them a food that anyone with the right skills could cook up and enjoy.

Because tamales are made from inexpensive ingredients, Mexico’s upper class blamed them for the general population’s poor health back in the nineteenth century. The people wouldn’t let their leaders insult such a major part of their food heritage, to the extent that some historians even think tamales helped start the Mexican Revolution!

Today, tamales come in hundreds of varieties, but they remain strongly tied to culture and tradition. In Mexico, people eat a special cake on January 6, Three Kings’ Day. The cake contains a small doll, and whoever gets the slice with the doll has to invite everyone over for tamales on February 2, the festival of Candlemas. When tamales came to North America in the early 1900s, they were so popular that tamale stands filled the streets in San Antonio, Los Angeles, and other major cities. The local government in Los Angeles tried to ban the stands because there were so many, but they soon found that tamales were better liked than the government officials!

You can find tamales in any place where there has been Spanish influence, such as Venezuela, Peru, the Philippines, and Guam. Wherever you take a bite, you’ll be tasting a delicious piece of culinary history.

In the last paragraph, the author mentioned “Spanish influence.” Which of the following historic periods or events might be associated with Spanish influence? (2%)$r$, $r$["Renaissance.", "The Black Death.", "Mexican Revolution.", "The Age of Exploration."]$r$::jsonb, $r$["The Age of Exploration."]$r$::jsonb, $r$正確答案：(D)The Age of Exploration.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "65-67"}$r$::jsonb, $r$bec130bf21224a19611e28994b0045a834cecb78d0538cd5505539a8aab5e3c4$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bec130bf21224a19611e28994b0045a834cecb78d0538cd5505539a8aab5e3c4$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-67 題】
Loved by people across South and Central America and beyond, tamales are a food that many couldn’t imagine living without. No one can resist the smell of steaming corn masa stuffed with juicy meat and other ingredients and wrapped in a corn husk to hold it all together. They’ve been a staple dish for thousands of years.

Tamales were created in what is now known as Mexico over 9,000 years ago, in around 7000 BC. Later, Aztec people took tamales into battle with them because they were a complete meal, fully assembled and easily carried. They also gave tamales as gifts to the gods, and used different fillings depending on which ones each god preferred.

When the Spanish arrived in Central America, the Aztec civilization was destroyed, but tamales lived on. People started serving them at Christmas and other religious festivals, and recipes continued to be passed down from generation to generation. Proper tamales took time and effort, but the ingredients weren’t expensive, making them a food that anyone with the right skills could cook up and enjoy.

Because tamales are made from inexpensive ingredients, Mexico’s upper class blamed them for the general population’s poor health back in the nineteenth century. The people wouldn’t let their leaders insult such a major part of their food heritage, to the extent that some historians even think tamales helped start the Mexican Revolution!

Today, tamales come in hundreds of varieties, but they remain strongly tied to culture and tradition. In Mexico, people eat a special cake on January 6, Three Kings’ Day. The cake contains a small doll, and whoever gets the slice with the doll has to invite everyone over for tamales on February 2, the festival of Candlemas. When tamales came to North America in the early 1900s, they were so popular that tamale stands filled the streets in San Antonio, Los Angeles, and other major cities. The local government in Los Angeles tried to ban the stands because there were so many, but they soon found that tamales were better liked than the government officials!

You can find tamales in any place where there has been Spanish influence, such as Venezuela, Peru, the Philippines, and Guam. Wherever you take a bite, you’ll be tasting a delicious piece of culinary history.

Fill in the blank with one word from the article. Please make changes to the word when necessary.(2%)

The tamale is much more than just a popular food; it carries traditional and ＿＿＿＿ meaning. It used to be the source of energy for Aztec warriors and a gift for gods back in ancient times. Its influence later spread throughout Central America and then to other countries like Venezuela. There, people loved the food so much that they were willing to fight their government for it. The same thing happened again in the US in the early 1900s. With so many people enjoying the tamale in their own favorite way, the food’s popularity is clear proof of its importance.$r$, $r$[]$r$::jsonb, $r$["cultural"]$r$::jsonb, $r$正確答案：cultural。$r$, $r${"blanks": [{"hint": "", "points": 2, "answers": ["cultural"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2", "group": "65-67"}$r$::jsonb, $r$f65ed4f6f0ad70682217dfa7dc8f1cab8bcedd57e720ae2ef643e3dc6fda88a4$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f65ed4f6f0ad70682217dfa7dc8f1cab8bcedd57e720ae2ef643e3dc6fda88a4$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Doctors nowadays tend to be more open-minded about ＿＿＿＿ medicine. Unconventional treatment sometimes works like magic.$r$, $r$[]$r$::jsonb, $r$["alternative"]$r$::jsonb, $r$正確答案：alternative。$r$, $r${"blanks": [{"hint": "a_____ve", "points": 1, "answers": ["alternative"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$b136a04f34c9643c422a9fc34ba52ed12a2df545b6dfa611137be34b77e29e5f$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b136a04f34c9643c422a9fc34ba52ed12a2df545b6dfa611137be34b77e29e5f$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Tracy is fed up with being ＿＿＿＿ nagged about her poor academic performance. Today, she finally yelled back at her parents.$r$, $r$[]$r$::jsonb, $r$["constantly"]$r$::jsonb, $r$正確答案：constantly。$r$, $r${"blanks": [{"hint": "c_____ly", "points": 1, "answers": ["constantly"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$7eb9a301a301ef7f3e73c988669879b61fe3237052c593229b5178d2c7937d6d$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7eb9a301a301ef7f3e73c988669879b61fe3237052c593229b5178d2c7937d6d$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The charity ＿＿＿＿ its income entirely from donations of cash and invoices.$r$, $r$[]$r$::jsonb, $r$["derives"]$r$::jsonb, $r$正確答案：derives。$r$, $r${"blanks": [{"hint": "d_____ves", "points": 1, "answers": ["derives"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$46e88ad434d5b11cb9bb81c41fc2e568f31b81c6e62ab7d47fc113c99d9a50e6$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$46e88ad434d5b11cb9bb81c41fc2e568f31b81c6e62ab7d47fc113c99d9a50e6$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$People always ＿＿＿＿ their behavior if they know a camera is running. They tend to behave better.$r$, $r$[]$r$::jsonb, $r$["modify"]$r$::jsonb, $r$正確答案：modify。$r$, $r${"blanks": [{"hint": "m_____fy", "points": 1, "answers": ["modify"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$91366db4b8d7b0f851c99b582034cac3202036e6786de7867f526560dcbc6062$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$91366db4b8d7b0f851c99b582034cac3202036e6786de7867f526560dcbc6062$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$A two-year-old toddler is very likely to ＿＿＿＿ with you when he or she is told to get dressed as they tend to obey orders.$r$, $r$[]$r$::jsonb, $r$["cooperate"]$r$::jsonb, $r$正確答案：cooperate。$r$, $r${"blanks": [{"hint": "c_____e", "points": 1, "answers": ["cooperate"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$c955a48cfce04d42f5fd9495923bf1761417cdfe2dfdcee12fb87c08e6135af0$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c955a48cfce04d42f5fd9495923bf1761417cdfe2dfdcee12fb87c08e6135af0$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The book includes ＿＿＿＿ color photographs, but many of them are not clear.$r$, $r$[]$r$::jsonb, $r$["numerous"]$r$::jsonb, $r$正確答案：numerous。$r$, $r${"blanks": [{"hint": "n_____s", "points": 1, "answers": ["numerous"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$ab2b22441e67a952a4cf546f387b1692c9a2169ea42d1abb544d2e057b20e79d$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ab2b22441e67a952a4cf546f387b1692c9a2169ea42d1abb544d2e057b20e79d$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$There is no way through the center of city hall in a ＿＿＿＿ on weekends, for it is only for pedestrians.$r$, $r$[]$r$::jsonb, $r$["vehicle"]$r$::jsonb, $r$正確答案：vehicle。$r$, $r${"blanks": [{"hint": "v_____e", "points": 1, "answers": ["vehicle"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$4f6d9fe518948b68d9a2a0d5d06b7ac3dd9fb38a93e9009a9e265b1ce22c421e$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4f6d9fe518948b68d9a2a0d5d06b7ac3dd9fb38a93e9009a9e265b1ce22c421e$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The governor complained that his ＿＿＿＿ statement has been mistaken by the media.$r$, $r$[]$r$::jsonb, $r$["original"]$r$::jsonb, $r$正確答案：original。$r$, $r${"blanks": [{"hint": "o_____l", "points": 1, "answers": ["original"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$9e03c3ab0808571c9525d8886cff59a25a4e23eb97d1f49cdb6370c27490211e$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9e03c3ab0808571c9525d8886cff59a25a4e23eb97d1f49cdb6370c27490211e$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$We organized these ＿＿＿＿ to try to get people together and discuss the issues in what we thought were useful ways.$r$, $r$[]$r$::jsonb, $r$["conferences"]$r$::jsonb, $r$正確答案：conferences。$r$, $r${"blanks": [{"hint": "c_____ces", "points": 1, "answers": ["conferences"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$e45d648d4ce6f94cf205c9de6d38475131be6c9675aff5a8e07f590c5ba79151$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e45d648d4ce6f94cf205c9de6d38475131be6c9675aff5a8e07f590c5ba79151$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The book is a work of ＿＿＿＿ and not intended as a true historical event.$r$, $r$[]$r$::jsonb, $r$["fiction"]$r$::jsonb, $r$正確答案：fiction。$r$, $r${"blanks": [{"hint": "f_____n", "points": 1, "answers": ["fiction"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a924854c5bc78ce31acddb5830a6a1fcf4ef3cd081ee97ca1063d46043cf2f88$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a924854c5bc78ce31acddb5830a6a1fcf4ef3cd081ee97ca1063d46043cf2f88$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Our marketing people have come up with a great idea for the ＿＿＿＿ of the latest product.$r$, $r$[]$r$::jsonb, $r$["launch"]$r$::jsonb, $r$正確答案：launch。$r$, $r${"blanks": [{"hint": "l_____ch", "points": 1, "answers": ["launch"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$b04e87cb1ec5f4bb4dcccbf0a22849417e0b8a536209409797b0d53cd7ccff5a$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b04e87cb1ec5f4bb4dcccbf0a22849417e0b8a536209409797b0d53cd7ccff5a$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Jane plans to go abroad for further studies next year, so she works in the office as a ＿＿＿＿ worker to save some money for it.$r$, $r$[]$r$::jsonb, $r$["temporary"]$r$::jsonb, $r$正確答案：temporary。$r$, $r${"blanks": [{"hint": "t_____y", "points": 1, "answers": ["temporary"]}], "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$0c7d31b11740da312ba6310270272a60eae48a32d4ed559c82f605730368c7ff$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0c7d31b11740da312ba6310270272a60eae48a32d4ed559c82f605730368c7ff$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$可以肯定的是，人工智慧技術讓台灣這些年一直處於世界中心。(4%，一格1分，每格可能不只填一字）

__________ is __________ that the AI technology __________ Taiwan __________ at the center of the world these years.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$It is certain/true/sure that the AI technology has kept/has made Taiwan placed at the center of the world these years.$r$, $r${"referenceAnswer": "It is certain/true/sure that the AI technology has kept/has made Taiwan placed at the center of the world these years.", "maxPoints": 4, "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$792d802db480f5bbe9f6ded1855b2c0635c2ab39017ea00a85501d4441818bf3$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$792d802db480f5bbe9f6ded1855b2c0635c2ab39017ea00a85501d4441818bf3$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本L7-L9、Review 3、Live雜誌六月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$據報導，其他國家太依賴台灣而無法為自己提供足夠的先進晶片(chips)。(請用It is...開頭，否則不予計分）(4%)

________________________________________________________________________$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$It is reported that / other countries depend/rely/count on Taiwan too much / to provide themselves with / sufficient/enough advanced/up to date/cutting-edge/high-tech chips. / It is reported that / other countries depend/rely/count on Taiwan too much / to provide sufficient/enough advanced/up to date/cutting-edge/high-tech chips / for themselves.$r$, $r${"referenceAnswer": "It is reported that / other countries depend/rely/count on Taiwan too much / to provide themselves with / sufficient/enough advanced/up to date/cutting-edge/high-tech chips. / It is reported that / other countries depend/rely/count on Taiwan too much / to provide sufficient/enough advanced/up to date/cutting-edge/high-tech chips / for themselves.", "maxPoints": 4, "paperNumber": "112-2", "paper": "高一 下學期 第三次段考", "source": "minglun-112-2"}$r$::jsonb, $r$c905627419c3db7958a63b268101d13d5a25007c08af83bd4631606b66ae63a6$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c905627419c3db7958a63b268101d13d5a25007c08af83bd4631606b66ae63a6$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9a51b93e91d5d529b8e6fd679e087f64bdd8da7e865b31baa6e18f5b4a4a28d1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$253ecc7587f5030f190c155d0a42c0e705660559f74a3fb6f0b013b76543c6c5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$254dfecece7a5937f35c73550f0d2138a7e8585e31313b287b293d6bc231b4fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c777219b55b0d61e2e1cba992f94d8c5e4d548acb1f139eb526df2062e3b9711$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8b3e8f1f67fdadbdeecada3da528393fec470d02b25d48d1a4c5f5af5e4d1c48$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b56b79eab545eafaef9d8e73da15b27928baff788db80703af287cbfb1e7b6a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1e0b09cefde94aa248fd8b9e8945bbf9d4f269d77546a19470b02f151a007394$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d4ad5a08004af2b8c41b1070aaf82ee083589ef76b86c26d4fc00b179a383a75$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1ebf0a7704c57c17dfeeab2c91b4352e7f9e68573751f0173926b3aff43a5117$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f759e0e53b74bb54233b5025c87b1e36cc9426e3bb4c452b15f55e61743c4d79$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$56273b283ac2b889e21bb5f94cc118936273d6ef1606f8d1aa06f720a55c40c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b3ed7c1b111bca5dfccf58ecacdb616f1b5308db8c2be195e50758f220342137$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bbfefd253765d18d6e19cf178ef329c4916d028f9b35514a9f97da7a0029ec43$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$650a2026ae4d786ac3b64e7ec7df439c22e29df16e96494b4f1a266e035e4192$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5cdf317c6fd130054f2dd7afa79b3b82a5102b9d0a0e3c206e41f7a58a51f65e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a78848c9185edadd05f4fc37d3ae53adddd8d69679bfe235f9c1ca81bb0dbb60$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$23641a44406793a99b3a1b52317f89ace251c0b9bc7c78107692a5d7febd06af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3af5e434375420e8447cc15d87040e06da04cb5b4dbb7655ea8012a12734e758$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$41d7d7dd8cd9156c5a9869830371e14e3c99249403f8f0e4dfd000a7aac7757b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ab84d603038109b6e387313a920a9d6f0fe3a0f391171712fb7e24c60b29fc12$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4c9b46404362051386b811ce2192561096a0bab607bfbdbf08781dfb1c9ec8f1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ee2dfd2b87ffc66abca1cc6d45120d85cf39b0a391d27af2165a8e49d16cf772$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$74fe422adeac920741394fd87c59234ea06e0079a8fc624974730ce3f5dff765$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2742868dd916bb6d3eabdba47887b320c17bfb2ec8666bc93087ef53c0c7946b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2f793e09c1178ff4565309e94aaa61b51b51e7cf8c93f6bb65a571dacedf7715$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9adfc96e23727a878e17030ab27218ec4d34c1df0407827dc4db05929f54432b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d21aad1d4c37c73bf173c6b75fd76a64517d0f8be13bed4aec1db165579f2cb1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$61eedb8e1553ca2ad7f16d65ce2cd05b20cbd7a99854a8e82a8c6c5ec1ce81ce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6cd01bd660d4c893616390eb823e06ab83ce5a2c6898c1dd59edf829349b3cf1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$988f65ce011c751ac9ce2b6da3d81a4b9c2129baf46276c08fb64cb37f8abdd6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c5308d6ad996972d6b04297c7486b7b27fab3299a7acbbb5a1c83e4b501f4100$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ab4347b8e9d5bbb5680b175145f9ffceeefecef624a1123c5fa04b55573a3ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c73e1bbd58d06caf11ea6ac6b6acad942dcc7332fd77c5037c9a7cc45d755777$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a398ce52096c3418cd069be5efa062fe5d3765a2091f6c49398559b1fb0ba771$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf4ba84073fbf1bba0fc34cd2be6dab3412df29b70e9d29d361fa0d9d6576242$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4028ebdf9d466c62f10bcce2a1ec8d8bfa777afd7e9fa36cb8ec6fd6701b0b81$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78abea17312edfa99f837f06496b408afd5c4c3c9759c1a8387cfc8576bad3d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c9a22f4e1b40eb1dc55eef9529ede02c53267c22d5351e04a51cc0bd3d019b4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$732f4d49a1ff8d0ace244f45763f3818e063640b415b70d7038296a2a7995244$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae6c3b70b7dc8c772172c71fa22c792d2f66fcff7b888c3a8c01276efc9f81f1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$62f678a0078e18ea0db404d568253b525d37bef0b14b24a882c8c7239dce3ef3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bdd5f0b4986f93c723fc2c85b8a107682095b616324cd579853faf808a4d30d8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b81ee7a84c40c146644555475556f74e7a0e4cb1ae06520e20f6cf655582505d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$167de8d125eceee852fb3c6ab7d04d969a7c0c13f9360f8a3caf1ae0ab5dea9c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b619a9babf643f66435c5d007226eb7af46cb93a6cb01c4cc1def26aa5dcd2ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c53bd48674424ce1068171c74e281ab86cb91345948b4766593be135dcf945a1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ba76c41eb91dd4f6d99b29513bd40ac8a9ec1fe76e40d2cbc4628f616e9ea69a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$479971fb2b3c10a4d1d31e3be25ee8c171dd120d43daf5e91ce45c7f3ca0ba94$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31ec00bdcf17a573d704e43f9d7b0088e72939f29411f73b2252044e514b5f62$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$235752fe6b31a56b7cf08329aea2508a2272e08df73bb2ef2f3e4e82740815f5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67f31a003e6c6f80f8f29dd26eef2dc1148eedcac32d4d7c3df46865bd726117$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$51566afa18d517e80e62253f6ae96292288f3a9608abca65ee0838e713a54487$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2acd96afab34a02abf5cde741549f0a19663aa100a971b42857184ebf8de9478$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2d1d144a3ef07506703c01661cd2c498a6e6b61637475c87fca5f683ee0a9ac2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6e0396916bfb3d7003fdc33012ed05733cb99d7bc372bf240b7c167e9dddb4d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$264f8080ff318dd75be1627fc41995dd3abb87d50908d732f81e8bafc503c674$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$27ebc54a1dd279c9f53d83a49b3dbb57251aa5017ac7c66a758d20ec2c2acc08$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d0bf5721e5d7706fa4364e1c210e981b6b6be50f59df241ab978bf4b4bcebb37$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f08fa30a3b930315f19ecf5b14a67b26a9b4a581aed604f83e26ba6101aad8b3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3e29faa526b5686512a2834634d911ef176d647fc6fc38c25ca142972bf1d1f2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b872f722efad61856e26f27acd42762d8e1d78f43fef0407301821d37ea8ce0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2418ad66d2a3a06fd9cdff52fbadf8ba61987d66f0e1f66fac73e81f33f66523$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$be4d49507447dffb1c05ad7a4d53f1cdc5ca1973f530c2cef7e309340f32dd37$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e70e09fd6239e34bb4d46e4acebe52fe03359f2a5afa7b16cc4a4149e816a123$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$69b1846a949ab4f2aeea54ffa68db5ab2630f67ab7e5702623e5ca3caf26895f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bec130bf21224a19611e28994b0045a834cecb78d0538cd5505539a8aab5e3c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f65ed4f6f0ad70682217dfa7dc8f1cab8bcedd57e720ae2ef643e3dc6fda88a4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b136a04f34c9643c422a9fc34ba52ed12a2df545b6dfa611137be34b77e29e5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7eb9a301a301ef7f3e73c988669879b61fe3237052c593229b5178d2c7937d6d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$46e88ad434d5b11cb9bb81c41fc2e568f31b81c6e62ab7d47fc113c99d9a50e6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$91366db4b8d7b0f851c99b582034cac3202036e6786de7867f526560dcbc6062$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c955a48cfce04d42f5fd9495923bf1761417cdfe2dfdcee12fb87c08e6135af0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ab2b22441e67a952a4cf546f387b1692c9a2169ea42d1abb544d2e057b20e79d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4f6d9fe518948b68d9a2a0d5d06b7ac3dd9fb38a93e9009a9e265b1ce22c421e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e03c3ab0808571c9525d8886cff59a25a4e23eb97d1f49cdb6370c27490211e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e45d648d4ce6f94cf205c9de6d38475131be6c9675aff5a8e07f590c5ba79151$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a924854c5bc78ce31acddb5830a6a1fcf4ef3cd081ee97ca1063d46043cf2f88$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b04e87cb1ec5f4bb4dcccbf0a22849417e0b8a536209409797b0d53cd7ccff5a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0c7d31b11740da312ba6310270272a60eae48a32d4ed559c82f605730368c7ff$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$792d802db480f5bbe9f6ded1855b2c0635c2ab39017ea00a85501d4441818bf3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c51dc61d-7352-40cd-b34d-480b1d46cd37$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:cf0fed1d-390a-4259-a670-590dca27ede7", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c905627419c3db7958a63b268101d13d5a25007c08af83bd4631606b66ae63a6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9a51b93e91d5d529b8e6fd679e087f64bdd8da7e865b31baa6e18f5b4a4a28d1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$253ecc7587f5030f190c155d0a42c0e705660559f74a3fb6f0b013b76543c6c5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$254dfecece7a5937f35c73550f0d2138a7e8585e31313b287b293d6bc231b4fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c777219b55b0d61e2e1cba992f94d8c5e4d548acb1f139eb526df2062e3b9711$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8b3e8f1f67fdadbdeecada3da528393fec470d02b25d48d1a4c5f5af5e4d1c48$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b56b79eab545eafaef9d8e73da15b27928baff788db80703af287cbfb1e7b6a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1e0b09cefde94aa248fd8b9e8945bbf9d4f269d77546a19470b02f151a007394$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d4ad5a08004af2b8c41b1070aaf82ee083589ef76b86c26d4fc00b179a383a75$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1ebf0a7704c57c17dfeeab2c91b4352e7f9e68573751f0173926b3aff43a5117$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f759e0e53b74bb54233b5025c87b1e36cc9426e3bb4c452b15f55e61743c4d79$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$56273b283ac2b889e21bb5f94cc118936273d6ef1606f8d1aa06f720a55c40c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b3ed7c1b111bca5dfccf58ecacdb616f1b5308db8c2be195e50758f220342137$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bbfefd253765d18d6e19cf178ef329c4916d028f9b35514a9f97da7a0029ec43$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$650a2026ae4d786ac3b64e7ec7df439c22e29df16e96494b4f1a266e035e4192$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5cdf317c6fd130054f2dd7afa79b3b82a5102b9d0a0e3c206e41f7a58a51f65e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a78848c9185edadd05f4fc37d3ae53adddd8d69679bfe235f9c1ca81bb0dbb60$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$23641a44406793a99b3a1b52317f89ace251c0b9bc7c78107692a5d7febd06af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3af5e434375420e8447cc15d87040e06da04cb5b4dbb7655ea8012a12734e758$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$41d7d7dd8cd9156c5a9869830371e14e3c99249403f8f0e4dfd000a7aac7757b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ab84d603038109b6e387313a920a9d6f0fe3a0f391171712fb7e24c60b29fc12$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4c9b46404362051386b811ce2192561096a0bab607bfbdbf08781dfb1c9ec8f1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ee2dfd2b87ffc66abca1cc6d45120d85cf39b0a391d27af2165a8e49d16cf772$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$74fe422adeac920741394fd87c59234ea06e0079a8fc624974730ce3f5dff765$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2742868dd916bb6d3eabdba47887b320c17bfb2ec8666bc93087ef53c0c7946b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2f793e09c1178ff4565309e94aaa61b51b51e7cf8c93f6bb65a571dacedf7715$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9adfc96e23727a878e17030ab27218ec4d34c1df0407827dc4db05929f54432b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d21aad1d4c37c73bf173c6b75fd76a64517d0f8be13bed4aec1db165579f2cb1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$61eedb8e1553ca2ad7f16d65ce2cd05b20cbd7a99854a8e82a8c6c5ec1ce81ce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6cd01bd660d4c893616390eb823e06ab83ce5a2c6898c1dd59edf829349b3cf1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$988f65ce011c751ac9ce2b6da3d81a4b9c2129baf46276c08fb64cb37f8abdd6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c5308d6ad996972d6b04297c7486b7b27fab3299a7acbbb5a1c83e4b501f4100$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ab4347b8e9d5bbb5680b175145f9ffceeefecef624a1123c5fa04b55573a3ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c73e1bbd58d06caf11ea6ac6b6acad942dcc7332fd77c5037c9a7cc45d755777$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a398ce52096c3418cd069be5efa062fe5d3765a2091f6c49398559b1fb0ba771$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf4ba84073fbf1bba0fc34cd2be6dab3412df29b70e9d29d361fa0d9d6576242$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4028ebdf9d466c62f10bcce2a1ec8d8bfa777afd7e9fa36cb8ec6fd6701b0b81$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78abea17312edfa99f837f06496b408afd5c4c3c9759c1a8387cfc8576bad3d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c9a22f4e1b40eb1dc55eef9529ede02c53267c22d5351e04a51cc0bd3d019b4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$732f4d49a1ff8d0ace244f45763f3818e063640b415b70d7038296a2a7995244$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae6c3b70b7dc8c772172c71fa22c792d2f66fcff7b888c3a8c01276efc9f81f1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$62f678a0078e18ea0db404d568253b525d37bef0b14b24a882c8c7239dce3ef3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bdd5f0b4986f93c723fc2c85b8a107682095b616324cd579853faf808a4d30d8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b81ee7a84c40c146644555475556f74e7a0e4cb1ae06520e20f6cf655582505d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$167de8d125eceee852fb3c6ab7d04d969a7c0c13f9360f8a3caf1ae0ab5dea9c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b619a9babf643f66435c5d007226eb7af46cb93a6cb01c4cc1def26aa5dcd2ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c53bd48674424ce1068171c74e281ab86cb91345948b4766593be135dcf945a1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ba76c41eb91dd4f6d99b29513bd40ac8a9ec1fe76e40d2cbc4628f616e9ea69a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$479971fb2b3c10a4d1d31e3be25ee8c171dd120d43daf5e91ce45c7f3ca0ba94$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31ec00bdcf17a573d704e43f9d7b0088e72939f29411f73b2252044e514b5f62$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$235752fe6b31a56b7cf08329aea2508a2272e08df73bb2ef2f3e4e82740815f5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67f31a003e6c6f80f8f29dd26eef2dc1148eedcac32d4d7c3df46865bd726117$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$51566afa18d517e80e62253f6ae96292288f3a9608abca65ee0838e713a54487$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2acd96afab34a02abf5cde741549f0a19663aa100a971b42857184ebf8de9478$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2d1d144a3ef07506703c01661cd2c498a6e6b61637475c87fca5f683ee0a9ac2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6e0396916bfb3d7003fdc33012ed05733cb99d7bc372bf240b7c167e9dddb4d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$264f8080ff318dd75be1627fc41995dd3abb87d50908d732f81e8bafc503c674$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$27ebc54a1dd279c9f53d83a49b3dbb57251aa5017ac7c66a758d20ec2c2acc08$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d0bf5721e5d7706fa4364e1c210e981b6b6be50f59df241ab978bf4b4bcebb37$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f08fa30a3b930315f19ecf5b14a67b26a9b4a581aed604f83e26ba6101aad8b3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3e29faa526b5686512a2834634d911ef176d647fc6fc38c25ca142972bf1d1f2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b872f722efad61856e26f27acd42762d8e1d78f43fef0407301821d37ea8ce0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2418ad66d2a3a06fd9cdff52fbadf8ba61987d66f0e1f66fac73e81f33f66523$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$be4d49507447dffb1c05ad7a4d53f1cdc5ca1973f530c2cef7e309340f32dd37$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e70e09fd6239e34bb4d46e4acebe52fe03359f2a5afa7b16cc4a4149e816a123$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$69b1846a949ab4f2aeea54ffa68db5ab2630f67ab7e5702623e5ca3caf26895f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bec130bf21224a19611e28994b0045a834cecb78d0538cd5505539a8aab5e3c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f65ed4f6f0ad70682217dfa7dc8f1cab8bcedd57e720ae2ef643e3dc6fda88a4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 68, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b136a04f34c9643c422a9fc34ba52ed12a2df545b6dfa611137be34b77e29e5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 69, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7eb9a301a301ef7f3e73c988669879b61fe3237052c593229b5178d2c7937d6d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 70, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$46e88ad434d5b11cb9bb81c41fc2e568f31b81c6e62ab7d47fc113c99d9a50e6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 71, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$91366db4b8d7b0f851c99b582034cac3202036e6786de7867f526560dcbc6062$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 72, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c955a48cfce04d42f5fd9495923bf1761417cdfe2dfdcee12fb87c08e6135af0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 73, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ab2b22441e67a952a4cf546f387b1692c9a2169ea42d1abb544d2e057b20e79d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 74, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4f6d9fe518948b68d9a2a0d5d06b7ac3dd9fb38a93e9009a9e265b1ce22c421e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 75, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e03c3ab0808571c9525d8886cff59a25a4e23eb97d1f49cdb6370c27490211e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 76, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e45d648d4ce6f94cf205c9de6d38475131be6c9675aff5a8e07f590c5ba79151$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 77, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a924854c5bc78ce31acddb5830a6a1fcf4ef3cd081ee97ca1063d46043cf2f88$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 78, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b04e87cb1ec5f4bb4dcccbf0a22849417e0b8a536209409797b0d53cd7ccff5a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 79, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0c7d31b11740da312ba6310270272a60eae48a32d4ed559c82f605730368c7ff$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 80, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$792d802db480f5bbe9f6ded1855b2c0635c2ab39017ea00a85501d4441818bf3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 期末考 英文$r$, $r${"paperNumber": 81, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c905627419c3db7958a63b268101d13d5a25007c08af83bd4631606b66ae63a6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
