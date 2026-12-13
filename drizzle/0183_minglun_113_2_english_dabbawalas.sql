-- 明倫高中 113-2 第二次期中考 英文（高二，113 學年度第 2 學期，二段）：
-- 49 single-choice + 29 fill + 1 multiple + 2 translation questions,
-- auto-scored target_score 84 (translation 0 pts, maxPoints 4 each).
-- Source: Wei's own paper (臺北市立明倫高級中學 113學年度 二年級第
-- 二次期中考英文科試題卷 第2學期；範圍：龍騰版課本L4-L6、Review 2、
-- All+雜誌四月（全），10 頁 PDF = 6 頁試題 + 答案卷（空白）1 頁 + 空白
-- 1 頁 + 解答卷 1 頁）。
-- 題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何
-- 題目；答案取自 PDF 第 9 頁解答卷（Q1-67、字彙 68-79、翻譯 80-81），
-- 已逐題核對：49 題單選答案字母皆對應其選項，16 題文意選填答案皆
-- 對應其題組選項銀行，Q67 多選答案 B、D 皆對應其選項。
-- 解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高二 下學期 第二次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The dabbawalas cloze (Q11-20) is the paper's most prominent topic and
-- the SQL filename slug. School/year/scope live only in this header
-- comment and in question metadata (provenance), never in the title.
--
-- GRADE: 2 (高二）. Grade IS in the SQL: formal_scope.grade = 2 and
-- question_banks.grade = "2".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in
-- this SQL: formal_scope.semester = 2 (jsonb, no migration needed;
-- /exam-hubs/available already returns formalScope). Recorded also in
-- the transcription JSONs ("semester": "下學期") and transcription.md.
-- NOT in question_banks (that would need an endpoint change).
-- 段：第二次期中考 = 二段.
--
-- SCORE: 1 point per auto-scored question by default. Exceptions, all
-- per the paper and flagged: Q65 is 2 points (paper: (2%)); Q66 is 4
-- points (paper: (4%), 2 points per blank — (1) and (2) each 2%);
-- Q67 is 2 points (paper: (2%), pick 2 of 6). The paper's section
-- weights are Part I 80% = I 10% + II 30% + III 16% + IV 8% + V 8%
-- + VI 8% (65: 2 + 66: 4 + 67: 2) and Part II 20% = A 12% + B 8% =
-- 100, but the timed-attempt endpoint scores per correct answer
-- (Q65: 2, Q66: 4, Q67: 2); target_score = 84 (the number of
-- auto-scored points in this migration, not the paper's 100). Nothing
-- converts to any other scale, no band / TOEIC / 學測 conversion, no
-- fake content.
-- NOTE: the paper prints no all-or-nothing rule for Q65-67. The online
-- fill scorer grades each blank independently (per-blank points). The
-- paper says spelling 「選項大小寫不分」 only for section III; Part II
-- spelling has no case note, but the online fill scorer is
-- case-insensitive (standing format-doc behaviour). Both flagged here,
-- not silently changed.
--
-- IMAGES: Q65 needs the paper's four-fruit figure (left to right:
-- (A) kiwis, (B) apples, (C) mangoes, (D) watermelons, each drawn
-- above its label). The crop is in this work dir as
-- english-1132-second-q65-stone-fruits.png; Wei uploads it to
-- public/ and Q65 metadata.images points at
-- /english-1132-second-q65-stone-fruits.png (the <img> hides silently
-- until it exists, same pattern as 0164 Q53). The option texts are
-- the printed labels (kiwis / apples / mangoes / watermelons); key: C
-- (mangoes are stone fruits — the passage's box lists peaches,
-- cherries, plums, apricots, and mangoes are drupes). Faint
-- stock-photo watermark text is visible over the fruit images in the
-- scan; kept as printed in the crop. No other question needs an image.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 80 for Q81). now() is
-- constant inside one transaction, so without the offset all rows would
-- tie and ORDER BY created_at (the /exam-hubs/:id/questions endpoint)
-- could return them out of paper order.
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
--   Q1-10 Vocabulary: 10; Q11-40 Cloze Test: 30 (11-20 dabbawalas 10,
--   21-30 Irene Sendler 10, 31-40 Lanyu / Tao people 10); Q41-56
--   Blank-filling Test 文意選填: 16 (41-45 climate refugees 5, 46-50
--   installation art 5, 51-56 Lisbon Tram 28 6) — INCLUDED as type
--   "fill", 1 blank each, 1 pt each, with metadata.wordBank ([A]
--   7-option bank incl. AB/AC; [B] 7-option bank incl. AB/AC; [C]
--   8-option bank incl. AB/AC/AD); Q57-60 Discourse Structure: 4
--   (wheel history, FIVE options A-E); Q61-64 Reading Comprehension:
--   4 (antisemitism); Q65-67 Integrated Questions (harmful foods): 3
--   (65 image single 2 pts, 66 fill 2 blanks 4 pts, 67 multiple
--   pick-2 2 pts); Vocabulary 68-79 (Part II A): 12 fill, 1 pt each,
--   paper letter hints in blanks[].hint; Translation 80-81 (Part II B):
--   2, points 0, maxPoints 4 each.
-- TOTAL in this SQL: 81 questions (49 single + 29 fill + 1 multiple +
-- 2 translation), 1 hub, 1 bank. TOTAL paper questions: 81 (all in
-- SQL now). The paper numbers Part II 68-81, continuing Part I, so
-- online numbering is the same 1-81.
--
-- ANSWER-KEY COVERAGE: all 67 Part I answers plus spelling 68-79 and
-- translation 80-81 read from the paper's PDF p.9 key page (rotated,
-- re-read upright); none guessed. Cross-check (this generator,
-- fail-loud): every single-choice answer letter exists in that
-- question's options; every 文意選填 answer exists in its group option
-- bank (incl. two-letter codes); Q67's two answers exist in its
-- options; Q66's two answers are the key's words.
-- Semantic spot-checks pass: e.g. Q1 A (franchise), Q11 A (whose),
-- Q19 B (In spite of), Q21 B (document), Q27 B (have been rescued),
-- Q31 A (inhabitants), Q40 B (Follow), Q41 C (escaping), Q43 AC
-- (safe), Q49 AC (known), Q54 AB (set), Q57 B, Q61 C, Q62 D, Q63 B,
-- Q64 A, Q65 C (mangoes), Q66 uncooked / undercooked, Q67 B + D.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q19 option (C) is printed
-- "Apart form" (typo for "from") — kept verbatim. (2) Q33's blank
-- number appears twice in one sentence ("boat captains move to the
-- beach __33__ traditional costumes __33__ to pray and make
-- sacrifices") — kept verbatim; the answer is one option ("with;
-- on"), same pattern as 0173 Q16/Q26. (3) Four sentence pairs share
-- ONE sentence between two questions — Q13/Q14, Q17/Q18, Q19/Q20,
-- Q23/Q24. Each question's stem is the verbatim sentence(s) around
-- its own blank (the first of each pair also prefixes the preceding
-- sentence, so the two stems differ and fingerprints stay unique;
-- same pattern as 0182 Q17/Q18). (4) Q66 (1)'s key answer "uncooked"
-- is a paraphrase — the passage says cashews are dangerous "in their
-- raw state"; the key is authoritative. (5) Q67's key note: 「錯一個
-- 選項扣一分，扣完兩分 為止」 (one wrong option deducts 1 point, up to
-- 2) — the online multiple scorer is exact-set (all-or-nothing), not
-- per-option deduction; flagged here, not silently changed. (6) The
-- key page's row label reads "45-48題" but lists answers 46-50
-- (apparent row-label typo on the key page). (7) Q68's stem ends
-- "amaze their guests.." (two dots as printed). (8) Q73 prints
-- "quite a few feedbacks" (uncountable misuse) — kept verbatim. (9)
-- Translation 80 key gives "rushed/burst" and "out (of) her room";
-- stored first-listed: "If I had told the truth last night, my
-- girlfriend would not have rushed out of her room with her eyes full
-- of tears." Translation 81 key prints TWO variants (past tense and
-- present tense); stored first-listed: "Not until I lost her did I
-- seem to realize how much she did for me." Alternates are recorded
-- in transcription.md.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$高二 下學期 第二次段考 專屬題庫$r$, $r$明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c$r$, $r$exam$r$, $r${"examHubId": "d5a1cc44-ccca-46b9-af50-42ae2392ac0c"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c$r$);

-- Exam hub (published, any school, grade 2, second midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$d5a1cc44-ccca-46b9-af50-42ae2392ac0c$r$::uuid, $r$高二 下學期 第二次段考$r$, $r$senior$r$, $r$$r$, 2, $r$第二次期中考$r$, 84, NULL, NULL, $r$published$r$, $r$高二 下學期 第二次段考：81 題（單選 49、填空 29、多選 1、翻譯 2），自動計分滿分 84 分，翻譯每題另計 4 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "subject": "英文", "examNumber": "第二次期中考", "semester": 2, "chapters": ["龍騰版課本 L4-L6", "Review 2", "All+雜誌四月（全）"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 4860}$r$::jsonb, $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$d5a1cc44-ccca-46b9-af50-42ae2392ac0c$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The popular burger chain allows investors to purchase a ______ and open their own restaurant under the brand's name.$r$, $r$["franchise", "diploma", "obstacle", "response"]$r$::jsonb, $r$["franchise"]$r$::jsonb, $r$正確答案：(A)franchise。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$69f070e4a19a30edd7603fdca1b3b125b32f1e6e6047e73590941ad1b3aa5177$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$69f070e4a19a30edd7603fdca1b3b125b32f1e6e6047e73590941ad1b3aa5177$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A well-developed ______ is essential for a country's economy and development, as it enables people to travel and businesses to transport goods, facilitates communication, and ensures reliable utilities.$r$, $r$["philosophy", "infrastructure", "celebration", "agriculture"]$r$::jsonb, $r$["infrastructure"]$r$::jsonb, $r$正確答案：(B)infrastructure。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$ef9165501bb5f402c9deb73329281c9a8149cf1a8e36d5086648bc66ff1f1d1b$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ef9165501bb5f402c9deb73329281c9a8149cf1a8e36d5086648bc66ff1f1d1b$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Scientists are still studying the mysterious ______ of animals sensing earthquakes before they occur.$r$, $r$["specialty", "scenario", "phenomenon", "strategy"]$r$::jsonb, $r$["phenomenon"]$r$::jsonb, $r$正確答案：(C)phenomenon。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$2e7345edf01de18e92973ab95e921e992a078af6b653045b729409eb87e350b4$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2e7345edf01de18e92973ab95e921e992a078af6b653045b729409eb87e350b4$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$He moved to a quiet ______ outside the city to escape the noise and traffic.$r$, $r$["venture", "appreciation", "contract", "district"]$r$::jsonb, $r$["district"]$r$::jsonb, $r$正確答案：(D)district。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$48aa8fb8e7205f427522e19d8d4e92d2476d638adacf73523c8fa3652d8a65fe$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$48aa8fb8e7205f427522e19d8d4e92d2476d638adacf73523c8fa3652d8a65fe$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The psychologist analyzed the child's ______ to determine the cause of his anxiety.$r$, $r$["injection", "function", "tolerance", "behavior"]$r$::jsonb, $r$["behavior"]$r$::jsonb, $r$正確答案：(D)behavior。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$03edda462f6958f584cdf5d2fab9da657ec02e2d64e5fb10a84e56cdec3435b8$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$03edda462f6958f584cdf5d2fab9da657ec02e2d64e5fb10a84e56cdec3435b8$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Students need a password to ______ the online learning materials provided by their school.$r$, $r$["eliminate", "design", "access", "investigate"]$r$::jsonb, $r$["access"]$r$::jsonb, $r$正確答案：(C)access。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$406e1b9340e96aa797c7a19d9c28329f9a5a1d10ef358f48ff5fc8d026517932$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$406e1b9340e96aa797c7a19d9c28329f9a5a1d10ef358f48ff5fc8d026517932$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The virus proved to be extremely ______, leading to a rapid outbreak in the city.$r$, $r$["mechanical", "contagious", "voluntary", "vulnerable"]$r$::jsonb, $r$["contagious"]$r$::jsonb, $r$正確答案：(B)contagious。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$7f21c1af446a889a48372e0f4c6bb2fe340c8c60909ea6e167fdf428ff58eb28$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7f21c1af446a889a48372e0f4c6bb2fe340c8c60909ea6e167fdf428ff58eb28$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A car engine consists of many important ______ that must work together for it to function properly.$r$, $r$["components", "responses", "complaints", "difficulties"]$r$::jsonb, $r$["components"]$r$::jsonb, $r$正確答案：(A)components。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$6bfc9819f30956872e39616f322b080872aaf89043e07e87cdc368a7f74cbdbf$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6bfc9819f30956872e39616f322b080872aaf89043e07e87cdc368a7f74cbdbf$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The introduction of AI and robots in the manufacturing department greatly improved the factory's ______ by increasing production while using less energy.$r$, $r$["attitude", "efficiency", "population", "scenery"]$r$::jsonb, $r$["efficiency"]$r$::jsonb, $r$正確答案：(B)efficiency。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$ce8b8cb69d55e7316ea421137b491cf77a04df934b4f23cfbae7c72e9ca9704f$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ce8b8cb69d55e7316ea421137b491cf77a04df934b4f23cfbae7c72e9ca9704f$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The job of a/an ______ is to create, modify, and pass laws to govern a country or region.$r$, $r$["researcher", "engineer", "legislator", "photographer"]$r$::jsonb, $r$["legislator"]$r$::jsonb, $r$正確答案：(C)legislator。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$5ac7f5868d236fd4d80c23441b4cf0443917e0153b73c9080a653316e48a1937$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5ac7f5868d236fd4d80c23441b4cf0443917e0153b73c9080a653316e48a1937$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it.$r$, $r$["whose", "which", "where", "who"]$r$::jsonb, $r$["whose"]$r$::jsonb, $r$正確答案：(A)whose。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$08f3e303be7ab585cdd013e7c6639f96f0e474d0823879acde3d9bf978030283$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$08f3e303be7ab585cdd013e7c6639f96f0e474d0823879acde3d9bf978030283$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes.$r$, $r$["each of them", "each other", "each of whom", "one another"]$r$::jsonb, $r$["each of whom"]$r$::jsonb, $r$正確答案：(C)each of whom。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$e81a9c8008a4e9270fb765be8dae5f06da33dc4eb3b32dfd9f2a680ba6a44224$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e81a9c8008a4e9270fb765be8dae5f06da33dc4eb3b32dfd9f2a680ba6a44224$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin.$r$, $r$["reflections", "interactions", "festivities", "mix-ups"]$r$::jsonb, $r$["mix-ups"]$r$::jsonb, $r$正確答案：(D)mix-ups。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$571532a6035690c344c1ff938f4151b813a1a637e7cb552157f1649b7676620a$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$571532a6035690c344c1ff938f4151b813a1a637e7cb552157f1649b7676620a$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin.$r$, $r$["toward", "with", "against", "as"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(B)with。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$0bd80e3db18e6b97d7afcff2addce7e8c9cdb387531eca9a6f3049e4c1c82d37$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0bd80e3db18e6b97d7afcff2addce7e8c9cdb387531eca9a6f3049e4c1c82d37$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

These boxes are then sorted according to destination before __15__ the trains.$r$, $r$["having loaded", "they load onto", "being loaded onto", "loading onto"]$r$::jsonb, $r$["being loaded onto"]$r$::jsonb, $r$正確答案：(C)being loaded onto。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$26562f7c2e5204f43b5272a0f6e38c843808be86eb8b131aa1a3ead9ad10c436$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$26562f7c2e5204f43b5272a0f6e38c843808be86eb8b131aa1a3ead9ad10c436$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.$r$, $r$["take up", "give away", "get over", "bring back"]$r$::jsonb, $r$["bring back"]$r$::jsonb, $r$正確答案：(D)bring back。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$b59d4a738cbfe5c6d430da9233d78ffbd4aed8b63e00ad461aef8f3e5325a755$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b59d4a738cbfe5c6d430da9233d78ffbd4aed8b63e00ad461aef8f3e5325a755$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes. This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__.$r$, $r$["in large part", "by no means", "in a small degree", "not at all"]$r$::jsonb, $r$["in large part"]$r$::jsonb, $r$正確答案：(A)in large part。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$735e01c87e0f994aa49eedd867086cf3777340d1b51fe6496364f6be9dc74444$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$735e01c87e0f994aa49eedd867086cf3777340d1b51fe6496364f6be9dc74444$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__.$r$, $r$["versatile", "multilingual", "illiterate", "immature"]$r$::jsonb, $r$["illiterate"]$r$::jsonb, $r$正確答案：(C)illiterate。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$4b181f5d3e3c284b174b6d2d1b2b4005585763d88527c3f39775c9fe0b6ebba6$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4b181f5d3e3c284b174b6d2d1b2b4005585763d88527c3f39775c9fe0b6ebba6$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.$r$, $r$["As for", "In spite of", "Apart form", "Instead of"]$r$::jsonb, $r$["In spite of"]$r$::jsonb, $r$正確答案：(B)In spite of。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$725a5034824e242a4288787ba9ec1407770159073892a9b2202be33abfb8b488$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$725a5034824e242a4288787ba9ec1407770159073892a9b2202be33abfb8b488$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Can you imagine how 200,000 home-made lunches are delivered to office and factory workers? Well, the Nutan Tiffin Box Suppliers Association, __11__ success is mainly due to its employees known as dabbawalas, makes it. The following is how the dabbawalas' delivery network runs: Each geographical area employs 25 dabbawalas, __12__ tours around and collects about thirty tiffin boxes. To avoid __13__, all the boxes collected are marked __14__ special characters and colors to reflect specific delivery details such as neighborhoods, buildings, floors, and train stations of origin. These boxes are then sorted according to destination before __15__ the trains. When they reach their destination train station, the boxes get divided again depending on more specific locations. Finally, the boxes are delivered to their owners in time for lunch. In the afternoon, the dabbawalas follow the same route to collect and __16__ the lunchboxes.

This might not sound too unusual for most people, except for the fact that the whole process is completed __17__ through human labor, and 85% of them are __18__. __19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.

__19__ relying greatly on unskilled workers, the food delivery network still boasts a high level of accuracy, __20__ the service recognized as a classical example of impeccable teamwork.$r$, $r$["which had made", "and having made", "and it making", "making"]$r$::jsonb, $r$["making"]$r$::jsonb, $r$正確答案：(D)making。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$f05f5e35410f1944a52ff4b27d3ca24fcdcb102d6bc8bf70781cf58ed81940da$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f05f5e35410f1944a52ff4b27d3ca24fcdcb102d6bc8bf70781cf58ed81940da$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

On October 20, 1943, several German agents burst into her apartment looking for one important __21__.$r$, $r$["footage", "document", "signature", "official"]$r$::jsonb, $r$["document"]$r$::jsonb, $r$正確答案：(B)document。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$2594847ec3f887712da7fb786d730a1b7525de56e837dbb1355537539c322151$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2594847ec3f887712da7fb786d730a1b7525de56e837dbb1355537539c322151$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend.$r$, $r$["would find", "could be seeing", "would have found", "had seen"]$r$::jsonb, $r$["would have found"]$r$::jsonb, $r$正確答案：(C)would have found。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$89fd05402c6659b6742887e5979565e8efc7efc1e3695e57b3640fc68a2a8e38$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$89fd05402c6659b6742887e5979565e8efc7efc1e3695e57b3640fc68a2a8e38$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness.$r$, $r$["herded", "converted", "involved", "appealed"]$r$::jsonb, $r$["herded"]$r$::jsonb, $r$正確答案：(A)herded。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$1091009b105c732f8d50a25534401406a1d87e2d32ec0590c462a51b53b6aa28$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1091009b105c732f8d50a25534401406a1d87e2d32ec0590c462a51b53b6aa28$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness.$r$, $r$["resulting in", "in relation to", "as opposed to", "owing to"]$r$::jsonb, $r$["owing to"]$r$::jsonb, $r$正確答案：(D)owing to。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$94ae80b5ce2e67e12571f700f3c7cb3ef59b7a2d4d21d7dad9852b6d88347463$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$94ae80b5ce2e67e12571f700f3c7cb3ef59b7a2d4d21d7dad9852b6d88347463$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly.$r$, $r$["bringing", "and had brought", "to have brought", "being brought"]$r$::jsonb, $r$["bringing"]$r$::jsonb, $r$正確答案：(A)bringing。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$b7eb2ddcc3c6d665308b4891626830621c16dd665cb4b7fae8069f68db207e06$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b7eb2ddcc3c6d665308b4891626830621c16dd665cb4b7fae8069f68db207e06$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers.$r$, $r$["although", "unless", "for", "while"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(D)while。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$76f362f9766c0a0c749dc47add27b8b4519c2681165251aed723a465986ab557$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$76f362f9766c0a0c749dc47add27b8b4519c2681165251aed723a465986ab557$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people.$r$, $r$["be rescued", "have been rescued", "were rescued", "have rescued"]$r$::jsonb, $r$["have been rescued"]$r$::jsonb, $r$正確答案：(B)have been rescued。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$9cf795a49427e6a52ea16bc9176230f1d082cff39e84ee3f39d16b2055cd0821$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9cf795a49427e6a52ea16bc9176230f1d082cff39e84ee3f39d16b2055cd0821$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk.$r$, $r$["However", "Though", "Because", "Whenever"]$r$::jsonb, $r$["However"]$r$::jsonb, $r$正確答案：(A)However。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$1659bc50300e38fb9a49d49ddd6bfe3295a2a58788868b651fdc547548ca84f7$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1659bc50300e38fb9a49d49ddd6bfe3295a2a58788868b651fdc547548ca84f7$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing.$r$, $r$["and which", "where", "after which", "after"]$r$::jsonb, $r$["after which"]$r$::jsonb, $r$正確答案：(C)after which。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$02c2676b2b51d48c0597bc8da418a99facf7e088ab3a3b8b5937acd588114c68$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$02c2676b2b51d48c0597bc8da418a99facf7e088ab3a3b8b5937acd588114c68$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
It was a scary but lucky morning for Irene Sendler. On October 20, 1943, several German agents burst into her apartment looking for one important __21__. Fortunately, they failed to see it. If they had arrived just a few seconds earlier, they __22__ the note Irene slipped to a friend. Then the Nazis took control of Warsaw in Poland, established a Ghetto and __23__ 400,000 Jews into this area, where thousands of deaths occurred __24__ hunger and illness. Seeing this, Irene made up her mind to help the Jews and joined an underground resistance group __25__ food and medicine secretly. She wanted to do more, so she and her friends started to sneak out children. Some children were placed in suitcases, __26__ others were hidden under ambulance stretchers. They were given new identities and sent to nearby orphanages or Polish families. In order to remember them all, Sendler recorded their real names, parents' names, and locations. Approximately 2,500 children are said to __27__ with the help of Irene and her fellow people. Unfortunately, what Irene had done was exposed and she was arrested. __28__ brutally she was tortured by the Nazis, she refused to reveal any information about her friends or their rescue operations so as not to put them at risk. Eventually, she herself was rescued by her friends, __29__ she could continue what she had been doing. To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.

To this day, Irene is __30__ a true hero, and her story has been a great inspiration to people all over the world.$r$, $r$["referred to", "thought of", "looked down on", "considered"]$r$::jsonb, $r$["considered"]$r$::jsonb, $r$正確答案：(D)considered。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-30"}$r$::jsonb, $r$8c4ceb6307c8168b06b124d6ad280c34d39d288d07e19a9deab576b4cb467e39$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c4ceb6307c8168b06b124d6ad280c34d39d288d07e19a9deab576b4cb467e39$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean.$r$, $r$["inhabitants", "traders", "emigrants", "colonists"]$r$::jsonb, $r$["inhabitants"]$r$::jsonb, $r$正確答案：(A)inhabitants。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$d067da1ade8c81489c3e074d6e3ee70ed9ef77bdd1e90c461d58f0cfe8bb5e98$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d067da1ade8c81489c3e074d6e3ee70ed9ef77bdd1e90c461d58f0cfe8bb5e98$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

Their annual flying fish season __32__ many customs and carries great importance.$r$, $r$["rises above", "takes over", "comes with", "raises up"]$r$::jsonb, $r$["comes with"]$r$::jsonb, $r$正確答案：(C)comes with。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$d7e2b8df6e3fcc3b51456460f031b67d45d0001181fd2e1e1803cd5368e04306$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d7e2b8df6e3fcc3b51456460f031b67d45d0001181fd2e1e1803cd5368e04306$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits.$r$, $r$["with; in", "within; in", "as; on", "with; on"]$r$::jsonb, $r$["with; on"]$r$::jsonb, $r$正確答案：(D)with; on。$r$, $r${"paperNumber": 33, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$069d9ff11cce031beb492dffea3113490ebc2616e9fc1906ab79390985a50b3a$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$069d9ff11cce031beb492dffea3113490ebc2616e9fc1906ab79390985a50b3a$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

From March to June, local fishermen can only capture fish in __34__ waters.$r$, $r$["isolated", "remote", "shallow", "uncertain"]$r$::jsonb, $r$["shallow"]$r$::jsonb, $r$正確答案：(C)shallow。$r$, $r${"paperNumber": 34, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$d313de6e81d97b1fd46a684299a888fb06537e79ac2b7a2d5c66cc8161bd9e61$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d313de6e81d97b1fd46a684299a888fb06537e79ac2b7a2d5c66cc8161bd9e61$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish.$r$, $r$["how do", "how much", "when", "for how long"]$r$::jsonb, $r$["how much"]$r$::jsonb, $r$正確答案：(B)how much。$r$, $r${"paperNumber": 35, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$92cb0e089467b38072df53311cd360f58d25756c114354b11c9efd568712fb1a$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$92cb0e089467b38072df53311cd360f58d25756c114354b11c9efd568712fb1a$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

This can prevent bad luck and ensure abundance __36__.$r$, $r$["for seasons to come", "thus far", "for the time being", "before long"]$r$::jsonb, $r$["for seasons to come"]$r$::jsonb, $r$正確答案：(A)for seasons to come。$r$, $r${"paperNumber": 36, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$32fd6d3c1f8e2d70d0c676157b6285c2c34c96ed085b651accb96c82b4e85ea4$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$32fd6d3c1f8e2d70d0c676157b6285c2c34c96ed085b651accb96c82b4e85ea4$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission.$r$, $r$["what", "that", "it", "which"]$r$::jsonb, $r$["it"]$r$::jsonb, $r$正確答案：(C)it。$r$, $r${"paperNumber": 37, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$a6767eaab8da0f251bcfa3f185ee8fd27e9683c8505a265a3d6eb74591974c00$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a6767eaab8da0f251bcfa3f185ee8fd27e9683c8505a265a3d6eb74591974c00$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

__38__, don't enter private gardens uninvited to view or sample drying fish.$r$, $r$["To illustrate", "In other words", "To be specific", "In addition"]$r$::jsonb, $r$["In addition"]$r$::jsonb, $r$正確答案：(D)In addition。$r$, $r${"paperNumber": 38, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$2fbe58a3263d2fc43026028a39ebe4313d5739a5a34452893309ec48bfc1d92e$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2fbe58a3263d2fc43026028a39ebe4313d5739a5a34452893309ec48bfc1d92e$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

Also, don't ask the locals about future fishing trips __39__ this act might anger the gods.$r$, $r$["Suppose that", "as long as", "as soon as", "since"]$r$::jsonb, $r$["since"]$r$::jsonb, $r$正確答案：(D)since。$r$, $r${"paperNumber": 39, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$74b2ee27dc3b48f42466ae12f9bc67d1be4e901f256b6113c66de04756a186a9$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$74b2ee27dc3b48f42466ae12f9bc67d1be4e901f256b6113c66de04756a186a9$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Lanyu, or Orchid Island, is truly one of a kind among all offshore islands of Taiwan. The __31__ on Lanyu, the Tao people, the only ocean-dependent indigenous tribe, show great respect for the ocean. Their annual flying fish season __32__ many customs and carries great importance. In February, boat captains move to the beach __33__ traditional costumes __33__ to pray and make sacrifices to the flying fish spirits. From March to June, local fishermen can only capture fish in __34__ waters. They are not allowed to catch deep-sea or coral reef fish. In this way, marine creatures can have time to recover their numbers, demonstrating __35__ the Tao people value their ties with the ocean and never overfish. Furthermore, fishermen stop catching flying fish at the end of June and even stop eating dried fish after the Mid-Autumn Festival. This can prevent bad luck and ensure abundance __36__.

Because of its beautiful scenery and unique culture, many tourists are drawn to this island. To ensure a perfect trip, there are some do's and don'ts tourists need to obey. First, __37__ is strictly banned for visitors to touch or photograph Tao fishing boats without permission. __38__, don't enter private gardens uninvited to view or sample drying fish. Also, don't ask the locals about future fishing trips __39__ this act might anger the gods. Finally, avoid disturbing the local ecosystem by diving or snorkeling in traditional fishing waters during the flying fish season. __40__ these simple rules and you will not feel like a fish out of water. Learning to preserve and value local culture is truly what everyone should do without doubt!

__40__ these simple rules and you will not feel like a fish out of water.$r$, $r$["Following", "Follow", "To follow", "Being followed"]$r$::jsonb, $r$["Follow"]$r$::jsonb, $r$正確答案：(B)Follow。$r$, $r${"paperNumber": 40, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "31-40"}$r$::jsonb, $r$d47173d80b9507f4b65e725d554da0f094d175ec14336cf160b3b5dedd976393$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d47173d80b9507f4b65e725d554da0f094d175ec14336cf160b3b5dedd976393$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Imagine losing your home because the land beneath your feet is disappearing underwater or your fields have turned to dust. For millions of people, this is a harsh reality—they are climate refugees.

Unlike those __41__ war, climate refugees have no legal right to seek asylum, so most must remain within their own countries. They often move to areas with poor basic facilities, adding pressure to __42__ resources and worsening poverty. In Dhaka, Bangladesh's capital, millions of climate refugees live in slums without clean water or __43__ housing. Their presence increases demand for resources and has caused parts of the city to sink from __44__ too much water. As these areas sink, they flood more, trapping many climate refugees in cycles of worsening conditions.

By 2050, there could be over a billion climate refugees. Groups __45__ the United Nations and Environmental Defense Fund are helping, but action from wealthier nations is needed to prevent this number from exploding.

Unlike those ＿＿＿＿ war, climate refugees have no legal right to seek asylum, so most must remain within their own countries.$r$, $r$[]$r$::jsonb, $r$["escaping"]$r$::jsonb, $r$正確答案：escaping。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["escaping"]}], "wordBank": ["(A) with", "(B) like", "(C) escaping", "(D) limited", "(E) drawing", "(AB) expanding", "(AC) safe"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$23999740bb4917bb98839aa29b4ac24758d35c9b8035e345231aa27183a25551$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$23999740bb4917bb98839aa29b4ac24758d35c9b8035e345231aa27183a25551$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Imagine losing your home because the land beneath your feet is disappearing underwater or your fields have turned to dust. For millions of people, this is a harsh reality—they are climate refugees.

Unlike those __41__ war, climate refugees have no legal right to seek asylum, so most must remain within their own countries. They often move to areas with poor basic facilities, adding pressure to __42__ resources and worsening poverty. In Dhaka, Bangladesh's capital, millions of climate refugees live in slums without clean water or __43__ housing. Their presence increases demand for resources and has caused parts of the city to sink from __44__ too much water. As these areas sink, they flood more, trapping many climate refugees in cycles of worsening conditions.

By 2050, there could be over a billion climate refugees. Groups __45__ the United Nations and Environmental Defense Fund are helping, but action from wealthier nations is needed to prevent this number from exploding.

They often move to areas with poor basic facilities, adding pressure to ＿＿＿＿ resources and worsening poverty.$r$, $r$[]$r$::jsonb, $r$["limited"]$r$::jsonb, $r$正確答案：limited。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["limited"]}], "wordBank": ["(A) with", "(B) like", "(C) escaping", "(D) limited", "(E) drawing", "(AB) expanding", "(AC) safe"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$6005718f992fbf6ec95120f82a3bd1e4128e71daadcadfc96ed628976b63683f$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6005718f992fbf6ec95120f82a3bd1e4128e71daadcadfc96ed628976b63683f$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Imagine losing your home because the land beneath your feet is disappearing underwater or your fields have turned to dust. For millions of people, this is a harsh reality—they are climate refugees.

Unlike those __41__ war, climate refugees have no legal right to seek asylum, so most must remain within their own countries. They often move to areas with poor basic facilities, adding pressure to __42__ resources and worsening poverty. In Dhaka, Bangladesh's capital, millions of climate refugees live in slums without clean water or __43__ housing. Their presence increases demand for resources and has caused parts of the city to sink from __44__ too much water. As these areas sink, they flood more, trapping many climate refugees in cycles of worsening conditions.

By 2050, there could be over a billion climate refugees. Groups __45__ the United Nations and Environmental Defense Fund are helping, but action from wealthier nations is needed to prevent this number from exploding.

In Dhaka, Bangladesh's capital, millions of climate refugees live in slums without clean water or ＿＿＿＿ housing.$r$, $r$[]$r$::jsonb, $r$["safe"]$r$::jsonb, $r$正確答案：safe。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["safe"]}], "wordBank": ["(A) with", "(B) like", "(C) escaping", "(D) limited", "(E) drawing", "(AB) expanding", "(AC) safe"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$137eb73f5ef695d07e2617e88ff061327c0a0698de9ff47d7a7e93453cb2e659$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$137eb73f5ef695d07e2617e88ff061327c0a0698de9ff47d7a7e93453cb2e659$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Imagine losing your home because the land beneath your feet is disappearing underwater or your fields have turned to dust. For millions of people, this is a harsh reality—they are climate refugees.

Unlike those __41__ war, climate refugees have no legal right to seek asylum, so most must remain within their own countries. They often move to areas with poor basic facilities, adding pressure to __42__ resources and worsening poverty. In Dhaka, Bangladesh's capital, millions of climate refugees live in slums without clean water or __43__ housing. Their presence increases demand for resources and has caused parts of the city to sink from __44__ too much water. As these areas sink, they flood more, trapping many climate refugees in cycles of worsening conditions.

By 2050, there could be over a billion climate refugees. Groups __45__ the United Nations and Environmental Defense Fund are helping, but action from wealthier nations is needed to prevent this number from exploding.

Their presence increases demand for resources and has caused parts of the city to sink from ＿＿＿＿ too much water.$r$, $r$[]$r$::jsonb, $r$["drawing"]$r$::jsonb, $r$正確答案：drawing。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["drawing"]}], "wordBank": ["(A) with", "(B) like", "(C) escaping", "(D) limited", "(E) drawing", "(AB) expanding", "(AC) safe"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$28188adbbd344de31c8dac6500ea1b0b8b217e47ea0e213b6ab152562133178b$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$28188adbbd344de31c8dac6500ea1b0b8b217e47ea0e213b6ab152562133178b$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Imagine losing your home because the land beneath your feet is disappearing underwater or your fields have turned to dust. For millions of people, this is a harsh reality—they are climate refugees.

Unlike those __41__ war, climate refugees have no legal right to seek asylum, so most must remain within their own countries. They often move to areas with poor basic facilities, adding pressure to __42__ resources and worsening poverty. In Dhaka, Bangladesh's capital, millions of climate refugees live in slums without clean water or __43__ housing. Their presence increases demand for resources and has caused parts of the city to sink from __44__ too much water. As these areas sink, they flood more, trapping many climate refugees in cycles of worsening conditions.

By 2050, there could be over a billion climate refugees. Groups __45__ the United Nations and Environmental Defense Fund are helping, but action from wealthier nations is needed to prevent this number from exploding.

By 2050, there could be over a billion climate refugees. Groups ＿＿＿＿ the United Nations and Environmental Defense Fund are helping, but action from wealthier nations is needed to prevent this number from exploding.$r$, $r$[]$r$::jsonb, $r$["like"]$r$::jsonb, $r$正確答案：like。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["like"]}], "wordBank": ["(A) with", "(B) like", "(C) escaping", "(D) limited", "(E) drawing", "(AB) expanding", "(AC) safe"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$41f4cf29cc6a99344a1f6607dc9bae99a4ec424fd60b6569d6025ae5430b75c2$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$41f4cf29cc6a99344a1f6607dc9bae99a4ec424fd60b6569d6025ae5430b75c2$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
What exactly is installation art? Simply put, it's a type of 3D art that has been popular since the 1970s. Installation artists use __46__ materials and techniques to create immersive environments, which may be created for a __47__ site or designed to be adaptable to different spaces. Unlike traditional art, installation art isn't just about the physical object but the entire experience, __48__ space, time, and viewer interaction.

One of the best __49__ artists is the Swiss artist Urs Fischer, whose shocking installations disrupt the typical gallery experience. For his 2007 exhibition You, Fischer dug an eight-foot-deep pit in the floor of a New York gallery, while some of his other works __50__ punching massive holes through walls.

Good installation art presents us with questions: Does artistic meaning exist within the art itself, or do we, the audience, create it through our act of observing?

Installation artists use ＿＿＿＿ materials and techniques to create immersive environments, which may be created for a __47__ site or designed to be adaptable to different spaces.$r$, $r$[]$r$::jsonb, $r$["a variety of"]$r$::jsonb, $r$正確答案：a variety of。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["a variety of"]}], "wordBank": ["(A) including", "(B) a variety of", "(C) involved", "(D) specific", "(E) entire", "(AB) necessary", "(AC) known"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$3754a88eff4e9d057e8990f9afcf29f38b69843804da7839c4559db76418b1c9$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3754a88eff4e9d057e8990f9afcf29f38b69843804da7839c4559db76418b1c9$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
What exactly is installation art? Simply put, it's a type of 3D art that has been popular since the 1970s. Installation artists use __46__ materials and techniques to create immersive environments, which may be created for a __47__ site or designed to be adaptable to different spaces. Unlike traditional art, installation art isn't just about the physical object but the entire experience, __48__ space, time, and viewer interaction.

One of the best __49__ artists is the Swiss artist Urs Fischer, whose shocking installations disrupt the typical gallery experience. For his 2007 exhibition You, Fischer dug an eight-foot-deep pit in the floor of a New York gallery, while some of his other works __50__ punching massive holes through walls.

Good installation art presents us with questions: Does artistic meaning exist within the art itself, or do we, the audience, create it through our act of observing?

Installation artists use __46__ materials and techniques to create immersive environments, which may be created for a ＿＿＿＿ site or designed to be adaptable to different spaces.$r$, $r$[]$r$::jsonb, $r$["specific"]$r$::jsonb, $r$正確答案：specific。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["specific"]}], "wordBank": ["(A) including", "(B) a variety of", "(C) involved", "(D) specific", "(E) entire", "(AB) necessary", "(AC) known"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$4e56c272aadebd9c34a59b7f53fd30913bcd118b944065dd7a512025965c0cba$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e56c272aadebd9c34a59b7f53fd30913bcd118b944065dd7a512025965c0cba$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
What exactly is installation art? Simply put, it's a type of 3D art that has been popular since the 1970s. Installation artists use __46__ materials and techniques to create immersive environments, which may be created for a __47__ site or designed to be adaptable to different spaces. Unlike traditional art, installation art isn't just about the physical object but the entire experience, __48__ space, time, and viewer interaction.

One of the best __49__ artists is the Swiss artist Urs Fischer, whose shocking installations disrupt the typical gallery experience. For his 2007 exhibition You, Fischer dug an eight-foot-deep pit in the floor of a New York gallery, while some of his other works __50__ punching massive holes through walls.

Good installation art presents us with questions: Does artistic meaning exist within the art itself, or do we, the audience, create it through our act of observing?

Unlike traditional art, installation art isn't just about the physical object but the entire experience, ＿＿＿＿ space, time, and viewer interaction.$r$, $r$[]$r$::jsonb, $r$["including"]$r$::jsonb, $r$正確答案：including。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["including"]}], "wordBank": ["(A) including", "(B) a variety of", "(C) involved", "(D) specific", "(E) entire", "(AB) necessary", "(AC) known"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$fa396195d79b82eda3ec4a0368cbe6539dbe9bfe5375b7b75da873ffe86d25bf$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fa396195d79b82eda3ec4a0368cbe6539dbe9bfe5375b7b75da873ffe86d25bf$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
What exactly is installation art? Simply put, it's a type of 3D art that has been popular since the 1970s. Installation artists use __46__ materials and techniques to create immersive environments, which may be created for a __47__ site or designed to be adaptable to different spaces. Unlike traditional art, installation art isn't just about the physical object but the entire experience, __48__ space, time, and viewer interaction.

One of the best __49__ artists is the Swiss artist Urs Fischer, whose shocking installations disrupt the typical gallery experience. For his 2007 exhibition You, Fischer dug an eight-foot-deep pit in the floor of a New York gallery, while some of his other works __50__ punching massive holes through walls.

Good installation art presents us with questions: Does artistic meaning exist within the art itself, or do we, the audience, create it through our act of observing?

One of the best ＿＿＿＿ artists is the Swiss artist Urs Fischer, whose shocking installations disrupt the typical gallery experience.$r$, $r$[]$r$::jsonb, $r$["known"]$r$::jsonb, $r$正確答案：known。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["known"]}], "wordBank": ["(A) including", "(B) a variety of", "(C) involved", "(D) specific", "(E) entire", "(AB) necessary", "(AC) known"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$2a2120dded80746079cfa69bde549ea592b6b0a7c7e9099e73b73ef4e1338f2e$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2a2120dded80746079cfa69bde549ea592b6b0a7c7e9099e73b73ef4e1338f2e$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
What exactly is installation art? Simply put, it's a type of 3D art that has been popular since the 1970s. Installation artists use __46__ materials and techniques to create immersive environments, which may be created for a __47__ site or designed to be adaptable to different spaces. Unlike traditional art, installation art isn't just about the physical object but the entire experience, __48__ space, time, and viewer interaction.

One of the best __49__ artists is the Swiss artist Urs Fischer, whose shocking installations disrupt the typical gallery experience. For his 2007 exhibition You, Fischer dug an eight-foot-deep pit in the floor of a New York gallery, while some of his other works __50__ punching massive holes through walls.

Good installation art presents us with questions: Does artistic meaning exist within the art itself, or do we, the audience, create it through our act of observing?

For his 2007 exhibition You, Fischer dug an eight-foot-deep pit in the floor of a New York gallery, while some of his other works ＿＿＿＿ punching massive holes through walls.$r$, $r$[]$r$::jsonb, $r$["involved"]$r$::jsonb, $r$正確答案：involved。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["involved"]}], "wordBank": ["(A) including", "(B) a variety of", "(C) involved", "(D) specific", "(E) entire", "(AB) necessary", "(AC) known"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$290dbe9361a60a1f76a2699b69de3bdeb729c29eacea1676ca86a4c45f5359dd$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$290dbe9361a60a1f76a2699b69de3bdeb729c29eacea1676ca86a4c45f5359dd$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
Riding Lisbon's Tram 28 felt like stepping into a time machine. As I sat in one of its iconic yellow cars, dating back to the 1930s, I wound my way through the city's oldest neighborhoods, with each __51__ offering a new adventure.

I hopped off at one stop and took a short walk uphill to Lisbon's oldest and most important church. Its tall stone walls and stained glass windows __52__ intricate patterns of light inside, and I couldn't help but admire how this historic building had __53__ the test of time—it truly felt like a symbol of the city's strength.

Further along the route, I found myself climbing toward Saint George's Castle, __54__ on a hill like something out of a fairy tale. I __55__ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past __56__ through its museum.

For me, Tram 28 wasn't just transportation—it was an experience. From medieval castles to breathtaking viewpoints, every stop along the way displayed a piece of the city's lively past and its exciting present.

As I sat in one of its iconic yellow cars, dating back to the 1930s, I wound my way through the city's oldest neighborhoods, with each ＿＿＿＿ offering a new adventure.$r$, $r$[]$r$::jsonb, $r$["turn"]$r$::jsonb, $r$正確答案：turn。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["turn"]}], "wordBank": ["(A) stood", "(B) wandered", "(C) told", "(D) turn", "(E) cast", "(AB) set", "(AC) reflected", "(AD) situating"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$738868ebde9e8fbadd05e42d5b7a25fc79fcf48e12c9b7e27491e5f14098d265$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$738868ebde9e8fbadd05e42d5b7a25fc79fcf48e12c9b7e27491e5f14098d265$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
Riding Lisbon's Tram 28 felt like stepping into a time machine. As I sat in one of its iconic yellow cars, dating back to the 1930s, I wound my way through the city's oldest neighborhoods, with each __51__ offering a new adventure.

I hopped off at one stop and took a short walk uphill to Lisbon's oldest and most important church. Its tall stone walls and stained glass windows __52__ intricate patterns of light inside, and I couldn't help but admire how this historic building had __53__ the test of time—it truly felt like a symbol of the city's strength.

Further along the route, I found myself climbing toward Saint George's Castle, __54__ on a hill like something out of a fairy tale. I __55__ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past __56__ through its museum.

For me, Tram 28 wasn't just transportation—it was an experience. From medieval castles to breathtaking viewpoints, every stop along the way displayed a piece of the city's lively past and its exciting present.

Its tall stone walls and stained glass windows ＿＿＿＿ intricate patterns of light inside, and I couldn't help but admire how this historic building had __53__ the test of time—it truly felt like a symbol of the city's strength.$r$, $r$[]$r$::jsonb, $r$["cast"]$r$::jsonb, $r$正確答案：cast。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["cast"]}], "wordBank": ["(A) stood", "(B) wandered", "(C) told", "(D) turn", "(E) cast", "(AB) set", "(AC) reflected", "(AD) situating"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$3dd00d3b5741c809514e851b16ee762fbd6859c365bdcc5e3864086dd48867aa$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3dd00d3b5741c809514e851b16ee762fbd6859c365bdcc5e3864086dd48867aa$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
Riding Lisbon's Tram 28 felt like stepping into a time machine. As I sat in one of its iconic yellow cars, dating back to the 1930s, I wound my way through the city's oldest neighborhoods, with each __51__ offering a new adventure.

I hopped off at one stop and took a short walk uphill to Lisbon's oldest and most important church. Its tall stone walls and stained glass windows __52__ intricate patterns of light inside, and I couldn't help but admire how this historic building had __53__ the test of time—it truly felt like a symbol of the city's strength.

Further along the route, I found myself climbing toward Saint George's Castle, __54__ on a hill like something out of a fairy tale. I __55__ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past __56__ through its museum.

For me, Tram 28 wasn't just transportation—it was an experience. From medieval castles to breathtaking viewpoints, every stop along the way displayed a piece of the city's lively past and its exciting present.

Its tall stone walls and stained glass windows __52__ intricate patterns of light inside, and I couldn't help but admire how this historic building had ＿＿＿＿ the test of time—it truly felt like a symbol of the city's strength.$r$, $r$[]$r$::jsonb, $r$["stood"]$r$::jsonb, $r$正確答案：stood。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["stood"]}], "wordBank": ["(A) stood", "(B) wandered", "(C) told", "(D) turn", "(E) cast", "(AB) set", "(AC) reflected", "(AD) situating"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$0bbea54bb54be222bb9b810dc3a5fbef35e4a085ecf111194fca244676128693$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0bbea54bb54be222bb9b810dc3a5fbef35e4a085ecf111194fca244676128693$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
Riding Lisbon's Tram 28 felt like stepping into a time machine. As I sat in one of its iconic yellow cars, dating back to the 1930s, I wound my way through the city's oldest neighborhoods, with each __51__ offering a new adventure.

I hopped off at one stop and took a short walk uphill to Lisbon's oldest and most important church. Its tall stone walls and stained glass windows __52__ intricate patterns of light inside, and I couldn't help but admire how this historic building had __53__ the test of time—it truly felt like a symbol of the city's strength.

Further along the route, I found myself climbing toward Saint George's Castle, __54__ on a hill like something out of a fairy tale. I __55__ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past __56__ through its museum.

For me, Tram 28 wasn't just transportation—it was an experience. From medieval castles to breathtaking viewpoints, every stop along the way displayed a piece of the city's lively past and its exciting present.

Further along the route, I found myself climbing toward Saint George's Castle, ＿＿＿＿ on a hill like something out of a fairy tale.$r$, $r$[]$r$::jsonb, $r$["set"]$r$::jsonb, $r$正確答案：set。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["set"]}], "wordBank": ["(A) stood", "(B) wandered", "(C) told", "(D) turn", "(E) cast", "(AB) set", "(AC) reflected", "(AD) situating"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$17d1d8b9bd7adbc2c08e625043320d357613aafffd1805aabddb887080b5129a$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$17d1d8b9bd7adbc2c08e625043320d357613aafffd1805aabddb887080b5129a$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
Riding Lisbon's Tram 28 felt like stepping into a time machine. As I sat in one of its iconic yellow cars, dating back to the 1930s, I wound my way through the city's oldest neighborhoods, with each __51__ offering a new adventure.

I hopped off at one stop and took a short walk uphill to Lisbon's oldest and most important church. Its tall stone walls and stained glass windows __52__ intricate patterns of light inside, and I couldn't help but admire how this historic building had __53__ the test of time—it truly felt like a symbol of the city's strength.

Further along the route, I found myself climbing toward Saint George's Castle, __54__ on a hill like something out of a fairy tale. I __55__ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past __56__ through its museum.

For me, Tram 28 wasn't just transportation—it was an experience. From medieval castles to breathtaking viewpoints, every stop along the way displayed a piece of the city's lively past and its exciting present.

I ＿＿＿＿ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past __56__ through its museum.$r$, $r$[]$r$::jsonb, $r$["wandered"]$r$::jsonb, $r$正確答案：wandered。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["wandered"]}], "wordBank": ["(A) stood", "(B) wandered", "(C) told", "(D) turn", "(E) cast", "(AB) set", "(AC) reflected", "(AD) situating"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$3050f1d608a9646194832684a61b1240f36117e8580826ac9729e0f66582d321$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3050f1d608a9646194832684a61b1240f36117e8580826ac9729e0f66582d321$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
Riding Lisbon's Tram 28 felt like stepping into a time machine. As I sat in one of its iconic yellow cars, dating back to the 1930s, I wound my way through the city's oldest neighborhoods, with each __51__ offering a new adventure.

I hopped off at one stop and took a short walk uphill to Lisbon's oldest and most important church. Its tall stone walls and stained glass windows __52__ intricate patterns of light inside, and I couldn't help but admire how this historic building had __53__ the test of time—it truly felt like a symbol of the city's strength.

Further along the route, I found myself climbing toward Saint George's Castle, __54__ on a hill like something out of a fairy tale. I __55__ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past __56__ through its museum.

For me, Tram 28 wasn't just transportation—it was an experience. From medieval castles to breathtaking viewpoints, every stop along the way displayed a piece of the city's lively past and its exciting present.

I __55__ through its ancient walls, explored the towers, and lost myself in the stories of Lisbon's past ＿＿＿＿ through its museum.$r$, $r$[]$r$::jsonb, $r$["told"]$r$::jsonb, $r$正確答案：told。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["told"]}], "wordBank": ["(A) stood", "(B) wandered", "(C) told", "(D) turn", "(E) cast", "(AB) set", "(AC) reflected", "(AD) situating"], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$4e962650721e3d988a8162b192755b11e4471cf8ed17bb0632d9cdbade48d97a$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e962650721e3d988a8162b192755b11e4471cf8ed17bb0632d9cdbade48d97a$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
The wheel is one of humanity's greatest inventions. It has helped improve technology, transportation, and industry for thousands of years and still does today. The history of the wheel began around 4500 BC in Mesopotamia, where the Sumerians first used it as a pottery-making tool. __57__ Centuries later, the Sumerians used the wheel for transport. By 2200 BC, the Sintashta people of the Ural Mountains likely invented spoked wheels, which made chariots faster and easier to steer in battle.

__58__ Around AD 100, the Chinese invented the wheelbarrow to help with farming and construction. In Europe, the Romans added iron rings to wheels for durability, which was useful on their vast road network. __59__ They are essential parts of bicycles, cars, trains, and airplanes. Pneumatic tires, filled with compressed air, were introduced in the late 1800s and provide smoother rides and better traction. Wheels continue to develop. New airless and self-repairing tires, like Michelin's 3D-printed Uptis, aim to prevent flat tires. __60__ From ancient carts to space missions, the wheel has always helped move civilization forward.

The history of the wheel began around 4500 BC in Mesopotamia, where the Sumerians first used it as a pottery-making tool. __57__ Centuries later, the Sumerians used the wheel for transport.$r$, $r$["NASA is also designing special wheels for rovers to use on Mars.", "This early wheel helped potters spin clay more easily and make better pots.", "Early wheels spun in the opposite direction of where people wanted to go.", "Other societies also adopted the wheel.", "Today, wheels are most common in transportation."]$r$::jsonb, $r$["This early wheel helped potters spin clay more easily and make better pots."]$r$::jsonb, $r$正確答案：(B)This early wheel helped potters spin clay more easily and make better pots.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$5524e1290a94620e24950fa87a5d2c22c710281c79b6c57db0957c2fd0cb5d6f$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5524e1290a94620e24950fa87a5d2c22c710281c79b6c57db0957c2fd0cb5d6f$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
The wheel is one of humanity's greatest inventions. It has helped improve technology, transportation, and industry for thousands of years and still does today. The history of the wheel began around 4500 BC in Mesopotamia, where the Sumerians first used it as a pottery-making tool. __57__ Centuries later, the Sumerians used the wheel for transport. By 2200 BC, the Sintashta people of the Ural Mountains likely invented spoked wheels, which made chariots faster and easier to steer in battle.

__58__ Around AD 100, the Chinese invented the wheelbarrow to help with farming and construction. In Europe, the Romans added iron rings to wheels for durability, which was useful on their vast road network. __59__ They are essential parts of bicycles, cars, trains, and airplanes. Pneumatic tires, filled with compressed air, were introduced in the late 1800s and provide smoother rides and better traction. Wheels continue to develop. New airless and self-repairing tires, like Michelin's 3D-printed Uptis, aim to prevent flat tires. __60__ From ancient carts to space missions, the wheel has always helped move civilization forward.

__58__ Around AD 100, the Chinese invented the wheelbarrow to help with farming and construction.$r$, $r$["NASA is also designing special wheels for rovers to use on Mars.", "This early wheel helped potters spin clay more easily and make better pots.", "Early wheels spun in the opposite direction of where people wanted to go.", "Other societies also adopted the wheel.", "Today, wheels are most common in transportation."]$r$::jsonb, $r$["Other societies also adopted the wheel."]$r$::jsonb, $r$正確答案：(D)Other societies also adopted the wheel.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$83a9a6dc9c48d795082e5a00d6210a374214ef89268f62ba01a7f444ede864de$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$83a9a6dc9c48d795082e5a00d6210a374214ef89268f62ba01a7f444ede864de$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
The wheel is one of humanity's greatest inventions. It has helped improve technology, transportation, and industry for thousands of years and still does today. The history of the wheel began around 4500 BC in Mesopotamia, where the Sumerians first used it as a pottery-making tool. __57__ Centuries later, the Sumerians used the wheel for transport. By 2200 BC, the Sintashta people of the Ural Mountains likely invented spoked wheels, which made chariots faster and easier to steer in battle.

__58__ Around AD 100, the Chinese invented the wheelbarrow to help with farming and construction. In Europe, the Romans added iron rings to wheels for durability, which was useful on their vast road network. __59__ They are essential parts of bicycles, cars, trains, and airplanes. Pneumatic tires, filled with compressed air, were introduced in the late 1800s and provide smoother rides and better traction. Wheels continue to develop. New airless and self-repairing tires, like Michelin's 3D-printed Uptis, aim to prevent flat tires. __60__ From ancient carts to space missions, the wheel has always helped move civilization forward.

In Europe, the Romans added iron rings to wheels for durability, which was useful on their vast road network. __59__ They are essential parts of bicycles, cars, trains, and airplanes.$r$, $r$["NASA is also designing special wheels for rovers to use on Mars.", "This early wheel helped potters spin clay more easily and make better pots.", "Early wheels spun in the opposite direction of where people wanted to go.", "Other societies also adopted the wheel.", "Today, wheels are most common in transportation."]$r$::jsonb, $r$["Today, wheels are most common in transportation."]$r$::jsonb, $r$正確答案：(E)Today, wheels are most common in transportation.。$r$, $r${"paperNumber": 59, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$f98f864e779cbf034ff38d310b59119894447b2d09c91867626eb7ec2801ae6c$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f98f864e779cbf034ff38d310b59119894447b2d09c91867626eb7ec2801ae6c$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
The wheel is one of humanity's greatest inventions. It has helped improve technology, transportation, and industry for thousands of years and still does today. The history of the wheel began around 4500 BC in Mesopotamia, where the Sumerians first used it as a pottery-making tool. __57__ Centuries later, the Sumerians used the wheel for transport. By 2200 BC, the Sintashta people of the Ural Mountains likely invented spoked wheels, which made chariots faster and easier to steer in battle.

__58__ Around AD 100, the Chinese invented the wheelbarrow to help with farming and construction. In Europe, the Romans added iron rings to wheels for durability, which was useful on their vast road network. __59__ They are essential parts of bicycles, cars, trains, and airplanes. Pneumatic tires, filled with compressed air, were introduced in the late 1800s and provide smoother rides and better traction. Wheels continue to develop. New airless and self-repairing tires, like Michelin's 3D-printed Uptis, aim to prevent flat tires. __60__ From ancient carts to space missions, the wheel has always helped move civilization forward.

New airless and self-repairing tires, like Michelin's 3D-printed Uptis, aim to prevent flat tires. __60__ From ancient carts to space missions, the wheel has always helped move civilization forward.$r$, $r$["NASA is also designing special wheels for rovers to use on Mars.", "This early wheel helped potters spin clay more easily and make better pots.", "Early wheels spun in the opposite direction of where people wanted to go.", "Other societies also adopted the wheel.", "Today, wheels are most common in transportation."]$r$::jsonb, $r$["NASA is also designing special wheels for rovers to use on Mars."]$r$::jsonb, $r$正確答案：(A)NASA is also designing special wheels for rovers to use on Mars.。$r$, $r${"paperNumber": 60, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$e4b07e495b1905cbf27cd4f2a39b20be26849b8b305baa4c13a2f5a38c8bd3f5$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e4b07e495b1905cbf27cd4f2a39b20be26849b8b305baa4c13a2f5a38c8bd3f5$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Antisemitism—the prejudice and discrimination against Jews—has existed for over two thousand years, evolving from ancient misunderstandings to modern racial hatred. This long history of hostility eventually led to the Holocaust, the most horrific tragedy of antisemitic violence in human history, during which six million Jews were systematically murdered by Nazi Germany during World War II.

In the ancient Roman Empire, Jews were often viewed with suspicion because of their unique religion. Unlike other groups in the empire, they worshipped only one God and refused to honor Roman deities or the emperor. This led to conflicts, uprisings, and eventually the destruction of the Second Temple of Jerusalem, a sacred place in Jewish religion, in 70 CE. Many Jews were forced to leave their homeland, spreading across the Roman world in what became known as the Jewish Diaspora.

With the rise of Christianity, new forms of antisemitism emerged. Some early Christian leaders wrongly blamed all Jews for the death of Jesus, labeling them "Christ-killers." This dangerous idea led to centuries of discrimination. Throughout the Middle Ages, Jews were barred from many professions, segregated into ghettos, rejected by the society, and targeted by violence. For example, during the First Crusade in 1096, Christian mobs slaughtered entire Jewish communities in Germany. In 1348, as the Black Death swept through Europe, Jews were falsely accused of poisoning wells, resulting in brutal massacres, including the burning of hundreds of Jews alive in Strasbourg.

By the late Middle Ages, dangerous myths began to spread. One of the most harmful was the "blood libel," the false claim that Jews murdered Christian children for religious rituals. Another stereotype portrayed Jews as greedy moneylenders. Since Christians were forbidden to lend money with interest, Jews often took up that role out of necessity. These stereotypes were used to justify hatred, expulsions, and violence against them.

Beginning in the nineteenth century with Great Britain and ending with the Bolshevik Revolution in Russia and the collapse of the Ottoman Empire in the Balkans, the European nations established in constitutions the principle of equality under the law. They dropped all restrictions on residence or occupational activities for Jews and other national and religious minorities.

This brought some hope but antisemitism took a new form—racial rather than religious. Influenced by misguided scientific ideas, some Europeans began to see Jews as a separate and inferior race. This shift allowed people to continue hating Jews even if they converted to Christianity. Political parties in Germany, Austria, and France promoted antisemitic platforms, blaming Jews for economic problems and portraying them as conspirators seeking world domination. One of the most famous events of this period was the Dreyfus Affair in France. In 1894, a Jewish army officer named Alfred Dreyfus was falsely accused of treason. Though innocent, he was convicted and sent to prison, an incident which later gave rise to a movement for a Jewish homeland.

In the 20th century, antisemitism reached its most horrific depths under Adolf Hitler and the Nazi regime. Exploiting Germany's pain after World War I, Hitler blamed the Jewish people for the nation's struggles, painting them as enemies from within. Through relentless propaganda, Jews were portrayed as subhuman and dangerous, laying the groundwork for unimaginable cruelty. When World War II began, this hatred turned genocidal. Jewish families were torn from their homes, crammed into ghettos, and sent to concentration and extermination camps like Auschwitz and Treblinka. There, millions were gassed, starved, or worked to death.

The Holocaust was not an accident—it was the result of centuries of prejudice and discrimination combined with modern technology, state power, and ideology. It reminds us of how hate can grow when lies go unchallenged and people stay silent. By understanding the long history of antisemitism and the Holocaust, we honor the victims and equip ourselves to build a future where dignity and respect overcome hatred.

What is the main idea of the passage?$r$, $r$["The Holocaust was a result of modern warfare.", "Antisemitism has only existed since the 19th century.", "Antisemitism evolved over time and led to the Holocaust.", "Jews were responsible for Europe's social problems."]$r$::jsonb, $r$["Antisemitism evolved over time and led to the Holocaust."]$r$::jsonb, $r$正確答案：(C)Antisemitism evolved over time and led to the Holocaust.。$r$, $r${"paperNumber": 61, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$482802068e94c490aa3ca52ae2836dc456e2b882c50abb1f1d42308ff747218c$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$482802068e94c490aa3ca52ae2836dc456e2b882c50abb1f1d42308ff747218c$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Antisemitism—the prejudice and discrimination against Jews—has existed for over two thousand years, evolving from ancient misunderstandings to modern racial hatred. This long history of hostility eventually led to the Holocaust, the most horrific tragedy of antisemitic violence in human history, during which six million Jews were systematically murdered by Nazi Germany during World War II.

In the ancient Roman Empire, Jews were often viewed with suspicion because of their unique religion. Unlike other groups in the empire, they worshipped only one God and refused to honor Roman deities or the emperor. This led to conflicts, uprisings, and eventually the destruction of the Second Temple of Jerusalem, a sacred place in Jewish religion, in 70 CE. Many Jews were forced to leave their homeland, spreading across the Roman world in what became known as the Jewish Diaspora.

With the rise of Christianity, new forms of antisemitism emerged. Some early Christian leaders wrongly blamed all Jews for the death of Jesus, labeling them "Christ-killers." This dangerous idea led to centuries of discrimination. Throughout the Middle Ages, Jews were barred from many professions, segregated into ghettos, rejected by the society, and targeted by violence. For example, during the First Crusade in 1096, Christian mobs slaughtered entire Jewish communities in Germany. In 1348, as the Black Death swept through Europe, Jews were falsely accused of poisoning wells, resulting in brutal massacres, including the burning of hundreds of Jews alive in Strasbourg.

By the late Middle Ages, dangerous myths began to spread. One of the most harmful was the "blood libel," the false claim that Jews murdered Christian children for religious rituals. Another stereotype portrayed Jews as greedy moneylenders. Since Christians were forbidden to lend money with interest, Jews often took up that role out of necessity. These stereotypes were used to justify hatred, expulsions, and violence against them.

Beginning in the nineteenth century with Great Britain and ending with the Bolshevik Revolution in Russia and the collapse of the Ottoman Empire in the Balkans, the European nations established in constitutions the principle of equality under the law. They dropped all restrictions on residence or occupational activities for Jews and other national and religious minorities.

This brought some hope but antisemitism took a new form—racial rather than religious. Influenced by misguided scientific ideas, some Europeans began to see Jews as a separate and inferior race. This shift allowed people to continue hating Jews even if they converted to Christianity. Political parties in Germany, Austria, and France promoted antisemitic platforms, blaming Jews for economic problems and portraying them as conspirators seeking world domination. One of the most famous events of this period was the Dreyfus Affair in France. In 1894, a Jewish army officer named Alfred Dreyfus was falsely accused of treason. Though innocent, he was convicted and sent to prison, an incident which later gave rise to a movement for a Jewish homeland.

In the 20th century, antisemitism reached its most horrific depths under Adolf Hitler and the Nazi regime. Exploiting Germany's pain after World War I, Hitler blamed the Jewish people for the nation's struggles, painting them as enemies from within. Through relentless propaganda, Jews were portrayed as subhuman and dangerous, laying the groundwork for unimaginable cruelty. When World War II began, this hatred turned genocidal. Jewish families were torn from their homes, crammed into ghettos, and sent to concentration and extermination camps like Auschwitz and Treblinka. There, millions were gassed, starved, or worked to death.

The Holocaust was not an accident—it was the result of centuries of prejudice and discrimination combined with modern technology, state power, and ideology. It reminds us of how hate can grow when lies go unchallenged and people stay silent. By understanding the long history of antisemitism and the Holocaust, we honor the victims and equip ourselves to build a future where dignity and respect overcome hatred.

According to the passage, which of the following is NOT true?$r$, $r$["Jews were often restricted to certain jobs like money lending in medieval Europe.", "The Dreyfus Affair exposed antisemitism in France.", "Blood libel was a false myth that Jews murdered Christian children.", "Ghettos were areas where Jews were forbidden to enter."]$r$::jsonb, $r$["Ghettos were areas where Jews were forbidden to enter."]$r$::jsonb, $r$正確答案：(D)Ghettos were areas where Jews were forbidden to enter.。$r$, $r${"paperNumber": 62, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$93a1c4966a2362e7d5b4f8f8709beb4c977df3fde17dbb83a010d3ded1c52c17$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$93a1c4966a2362e7d5b4f8f8709beb4c977df3fde17dbb83a010d3ded1c52c17$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Antisemitism—the prejudice and discrimination against Jews—has existed for over two thousand years, evolving from ancient misunderstandings to modern racial hatred. This long history of hostility eventually led to the Holocaust, the most horrific tragedy of antisemitic violence in human history, during which six million Jews were systematically murdered by Nazi Germany during World War II.

In the ancient Roman Empire, Jews were often viewed with suspicion because of their unique religion. Unlike other groups in the empire, they worshipped only one God and refused to honor Roman deities or the emperor. This led to conflicts, uprisings, and eventually the destruction of the Second Temple of Jerusalem, a sacred place in Jewish religion, in 70 CE. Many Jews were forced to leave their homeland, spreading across the Roman world in what became known as the Jewish Diaspora.

With the rise of Christianity, new forms of antisemitism emerged. Some early Christian leaders wrongly blamed all Jews for the death of Jesus, labeling them "Christ-killers." This dangerous idea led to centuries of discrimination. Throughout the Middle Ages, Jews were barred from many professions, segregated into ghettos, rejected by the society, and targeted by violence. For example, during the First Crusade in 1096, Christian mobs slaughtered entire Jewish communities in Germany. In 1348, as the Black Death swept through Europe, Jews were falsely accused of poisoning wells, resulting in brutal massacres, including the burning of hundreds of Jews alive in Strasbourg.

By the late Middle Ages, dangerous myths began to spread. One of the most harmful was the "blood libel," the false claim that Jews murdered Christian children for religious rituals. Another stereotype portrayed Jews as greedy moneylenders. Since Christians were forbidden to lend money with interest, Jews often took up that role out of necessity. These stereotypes were used to justify hatred, expulsions, and violence against them.

Beginning in the nineteenth century with Great Britain and ending with the Bolshevik Revolution in Russia and the collapse of the Ottoman Empire in the Balkans, the European nations established in constitutions the principle of equality under the law. They dropped all restrictions on residence or occupational activities for Jews and other national and religious minorities.

This brought some hope but antisemitism took a new form—racial rather than religious. Influenced by misguided scientific ideas, some Europeans began to see Jews as a separate and inferior race. This shift allowed people to continue hating Jews even if they converted to Christianity. Political parties in Germany, Austria, and France promoted antisemitic platforms, blaming Jews for economic problems and portraying them as conspirators seeking world domination. One of the most famous events of this period was the Dreyfus Affair in France. In 1894, a Jewish army officer named Alfred Dreyfus was falsely accused of treason. Though innocent, he was convicted and sent to prison, an incident which later gave rise to a movement for a Jewish homeland.

In the 20th century, antisemitism reached its most horrific depths under Adolf Hitler and the Nazi regime. Exploiting Germany's pain after World War I, Hitler blamed the Jewish people for the nation's struggles, painting them as enemies from within. Through relentless propaganda, Jews were portrayed as subhuman and dangerous, laying the groundwork for unimaginable cruelty. When World War II began, this hatred turned genocidal. Jewish families were torn from their homes, crammed into ghettos, and sent to concentration and extermination camps like Auschwitz and Treblinka. There, millions were gassed, starved, or worked to death.

The Holocaust was not an accident—it was the result of centuries of prejudice and discrimination combined with modern technology, state power, and ideology. It reminds us of how hate can grow when lies go unchallenged and people stay silent. By understanding the long history of antisemitism and the Holocaust, we honor the victims and equip ourselves to build a future where dignity and respect overcome hatred.

What inference can be drawn from the passage regarding the use of propaganda by the Nazis?$r$, $r$["Propaganda was only used after the war began.", "Propaganda was used to normalize antisemitism and justify violence.", "Nazi propaganda was ineffective in influencing public opinion.", "Only official government channels were allowed to distribute propaganda."]$r$::jsonb, $r$["Propaganda was used to normalize antisemitism and justify violence."]$r$::jsonb, $r$正確答案：(B)Propaganda was used to normalize antisemitism and justify violence.。$r$, $r${"paperNumber": 63, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$1ef614a7e1614eb7b44aafb61c190b7dc13744db7350cb7d70f35b9f833fd476$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1ef614a7e1614eb7b44aafb61c190b7dc13744db7350cb7d70f35b9f833fd476$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Antisemitism—the prejudice and discrimination against Jews—has existed for over two thousand years, evolving from ancient misunderstandings to modern racial hatred. This long history of hostility eventually led to the Holocaust, the most horrific tragedy of antisemitic violence in human history, during which six million Jews were systematically murdered by Nazi Germany during World War II.

In the ancient Roman Empire, Jews were often viewed with suspicion because of their unique religion. Unlike other groups in the empire, they worshipped only one God and refused to honor Roman deities or the emperor. This led to conflicts, uprisings, and eventually the destruction of the Second Temple of Jerusalem, a sacred place in Jewish religion, in 70 CE. Many Jews were forced to leave their homeland, spreading across the Roman world in what became known as the Jewish Diaspora.

With the rise of Christianity, new forms of antisemitism emerged. Some early Christian leaders wrongly blamed all Jews for the death of Jesus, labeling them "Christ-killers." This dangerous idea led to centuries of discrimination. Throughout the Middle Ages, Jews were barred from many professions, segregated into ghettos, rejected by the society, and targeted by violence. For example, during the First Crusade in 1096, Christian mobs slaughtered entire Jewish communities in Germany. In 1348, as the Black Death swept through Europe, Jews were falsely accused of poisoning wells, resulting in brutal massacres, including the burning of hundreds of Jews alive in Strasbourg.

By the late Middle Ages, dangerous myths began to spread. One of the most harmful was the "blood libel," the false claim that Jews murdered Christian children for religious rituals. Another stereotype portrayed Jews as greedy moneylenders. Since Christians were forbidden to lend money with interest, Jews often took up that role out of necessity. These stereotypes were used to justify hatred, expulsions, and violence against them.

Beginning in the nineteenth century with Great Britain and ending with the Bolshevik Revolution in Russia and the collapse of the Ottoman Empire in the Balkans, the European nations established in constitutions the principle of equality under the law. They dropped all restrictions on residence or occupational activities for Jews and other national and religious minorities.

This brought some hope but antisemitism took a new form—racial rather than religious. Influenced by misguided scientific ideas, some Europeans began to see Jews as a separate and inferior race. This shift allowed people to continue hating Jews even if they converted to Christianity. Political parties in Germany, Austria, and France promoted antisemitic platforms, blaming Jews for economic problems and portraying them as conspirators seeking world domination. One of the most famous events of this period was the Dreyfus Affair in France. In 1894, a Jewish army officer named Alfred Dreyfus was falsely accused of treason. Though innocent, he was convicted and sent to prison, an incident which later gave rise to a movement for a Jewish homeland.

In the 20th century, antisemitism reached its most horrific depths under Adolf Hitler and the Nazi regime. Exploiting Germany's pain after World War I, Hitler blamed the Jewish people for the nation's struggles, painting them as enemies from within. Through relentless propaganda, Jews were portrayed as subhuman and dangerous, laying the groundwork for unimaginable cruelty. When World War II began, this hatred turned genocidal. Jewish families were torn from their homes, crammed into ghettos, and sent to concentration and extermination camps like Auschwitz and Treblinka. There, millions were gassed, starved, or worked to death.

The Holocaust was not an accident—it was the result of centuries of prejudice and discrimination combined with modern technology, state power, and ideology. It reminds us of how hate can grow when lies go unchallenged and people stay silent. By understanding the long history of antisemitism and the Holocaust, we honor the victims and equip ourselves to build a future where dignity and respect overcome hatred.

According to the passage, which of the following best describes the shift in antisemitism during the 19th century?$r$, $r$["Antisemitism shifted from being based on religion to being based on race.", "Legal reforms completely eliminated antisemitism in most European countries.", "Antisemitism became more violent due to the collapse of European empires.", "Jews were accepted into all political parties across Europe."]$r$::jsonb, $r$["Antisemitism shifted from being based on religion to being based on race."]$r$::jsonb, $r$正確答案：(A)Antisemitism shifted from being based on religion to being based on race.。$r$, $r${"paperNumber": 64, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$b1651c9c4c162b1c68e958caf4661963a5559ceaf802b767e331843014e5e7ad$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b1651c9c4c162b1c68e958caf4661963a5559ceaf802b767e331843014e5e7ad$r$);

-- Q65 (single, 2 pts, image)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-67 題】
The plants we eat regularly keep us healthy, but some also hide properties that can sicken or even kill us. Here are some potentially harmful foods that many people enjoy.

Lychees
There's nothing like gorging on lychees on a hot summer day, but make sure the lychees you're eating are ripe. Unripe lychees contain a toxin that lowers blood sugar levels. For those who suffer from low blood sugar, eating unripe lychees may lead to brain inflammation or, in extreme cases, death.

Stone Fruits
These include peaches, cherries, plums, and apricots. While the fruits themselves are edible, their pits are poisonous, since they contain a chemical that breaks down into cyanide when eaten. This chemical is easily avoided, since stone pits are tough, and even if one were accidentally swallowed, it would pass through the digestive system whole. But if you were to eat a pit in, say, powdered form, it could cause serious health problems.

Star Fruits
Another delicious yet potentially dangerous fruit, star fruits contain caramboxin. While this toxin can be processed without trouble by people with healthy kidneys, it can lead to vomiting, coma, or death in those with kidney disease.

Fruits aren't the only foods with chemicals that can make you sick. The following items, when eaten undercooked, uncooked, or too late, can cause illness too.

Kidney Beans
Legumes often make us gassy, but eating undercooked kidney beans can be especially bad for our tummies. They contain a chemical that causes diarrhea and vomiting when consumed even in small amounts. So be sure to cook them well!

Cashews
If you go nuts for cashews, then you should know that in their raw state, cashews are covered with an acid that irritates the skin and, when eaten, causes illness. In fact, when you buy cashews in a store, the ones labeled "raw" have actually been cooked, just not roasted.

Potatoes
Potatoes may seem innocent, but ones that have been sitting around for weeks can be harmful. Sprouting or turning green is an indication that a potato has developed a higher concentration of solanine, a toxin that causes stomach pain and other health problems.

The toxic properties of these foods are Mother Nature's way of protecting them from insects and animals. To prevent yourself from getting sick, understand the foods you eat and how you should eat them.

According to the reading, which of the following may be stone fruits?$r$, $r$["kiwis", "apples", "mangoes", "watermelons"]$r$::jsonb, $r$["mangoes"]$r$::jsonb, $r$正確答案：(C)mangoes。$r$, $r${"paperNumber": 65, "paper": "明倫高中 113 學年度第 2 學期二年級第二次期中考英文科試題卷", "source": "minglun-113-2", "group": "65-67", "images": ["/english-1132-second-q65-stone-fruits.png"]}$r$::jsonb, $r$7cca8ad6a77d2ae817962b7c3993dd1757a5ca8eb2a127be20836343399aa0b2$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7cca8ad6a77d2ae817962b7c3993dd1757a5ca8eb2a127be20836343399aa0b2$r$);

-- Q66 (fill, 2 blanks, 4 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-67 題】
The plants we eat regularly keep us healthy, but some also hide properties that can sicken or even kill us. Here are some potentially harmful foods that many people enjoy.

Lychees
There's nothing like gorging on lychees on a hot summer day, but make sure the lychees you're eating are ripe. Unripe lychees contain a toxin that lowers blood sugar levels. For those who suffer from low blood sugar, eating unripe lychees may lead to brain inflammation or, in extreme cases, death.

Stone Fruits
These include peaches, cherries, plums, and apricots. While the fruits themselves are edible, their pits are poisonous, since they contain a chemical that breaks down into cyanide when eaten. This chemical is easily avoided, since stone pits are tough, and even if one were accidentally swallowed, it would pass through the digestive system whole. But if you were to eat a pit in, say, powdered form, it could cause serious health problems.

Star Fruits
Another delicious yet potentially dangerous fruit, star fruits contain caramboxin. While this toxin can be processed without trouble by people with healthy kidneys, it can lead to vomiting, coma, or death in those with kidney disease.

Fruits aren't the only foods with chemicals that can make you sick. The following items, when eaten undercooked, uncooked, or too late, can cause illness too.

Kidney Beans
Legumes often make us gassy, but eating undercooked kidney beans can be especially bad for our tummies. They contain a chemical that causes diarrhea and vomiting when consumed even in small amounts. So be sure to cook them well!

Cashews
If you go nuts for cashews, then you should know that in their raw state, cashews are covered with an acid that irritates the skin and, when eaten, causes illness. In fact, when you buy cashews in a store, the ones labeled "raw" have actually been cooked, just not roasted.

Potatoes
Potatoes may seem innocent, but ones that have been sitting around for weeks can be harmful. Sprouting or turning green is an indication that a potato has developed a higher concentration of solanine, a toxin that causes stomach pain and other health problems.

The toxic properties of these foods are Mother Nature's way of protecting them from insects and animals. To prevent yourself from getting sick, understand the foods you eat and how you should eat them.

(1) People may have skin irritations or illness because they eat cashews in ＿＿＿＿ condition. (2) People may have stomach problems or vomit after they eat kidney beans that are ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["uncooked", "undercooked"]$r$::jsonb, $r$正確答案：(1) uncooked；(2) undercooked。$r$, $r${"blanks": [{"hint": "", "points": 2, "answers": ["uncooked"]}, {"hint": "", "points": 2, "answers": ["undercooked"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$8afaff711753299c2685c7605fe53d0ee3138c2265027e05a0603c369097466e$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8afaff711753299c2685c7605fe53d0ee3138c2265027e05a0603c369097466e$r$);

-- Q67 (multiple, pick 2 of 6, 2 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 65-67 題】
The plants we eat regularly keep us healthy, but some also hide properties that can sicken or even kill us. Here are some potentially harmful foods that many people enjoy.

Lychees
There's nothing like gorging on lychees on a hot summer day, but make sure the lychees you're eating are ripe. Unripe lychees contain a toxin that lowers blood sugar levels. For those who suffer from low blood sugar, eating unripe lychees may lead to brain inflammation or, in extreme cases, death.

Stone Fruits
These include peaches, cherries, plums, and apricots. While the fruits themselves are edible, their pits are poisonous, since they contain a chemical that breaks down into cyanide when eaten. This chemical is easily avoided, since stone pits are tough, and even if one were accidentally swallowed, it would pass through the digestive system whole. But if you were to eat a pit in, say, powdered form, it could cause serious health problems.

Star Fruits
Another delicious yet potentially dangerous fruit, star fruits contain caramboxin. While this toxin can be processed without trouble by people with healthy kidneys, it can lead to vomiting, coma, or death in those with kidney disease.

Fruits aren't the only foods with chemicals that can make you sick. The following items, when eaten undercooked, uncooked, or too late, can cause illness too.

Kidney Beans
Legumes often make us gassy, but eating undercooked kidney beans can be especially bad for our tummies. They contain a chemical that causes diarrhea and vomiting when consumed even in small amounts. So be sure to cook them well!

Cashews
If you go nuts for cashews, then you should know that in their raw state, cashews are covered with an acid that irritates the skin and, when eaten, causes illness. In fact, when you buy cashews in a store, the ones labeled "raw" have actually been cooked, just not roasted.

Potatoes
Potatoes may seem innocent, but ones that have been sitting around for weeks can be harmful. Sprouting or turning green is an indication that a potato has developed a higher concentration of solanine, a toxin that causes stomach pain and other health problems.

The toxic properties of these foods are Mother Nature's way of protecting them from insects and animals. To prevent yourself from getting sick, understand the foods you eat and how you should eat them.

According to the reading, for people who already have some healthy problems, they should avoid eating ______.$r$, $r$["Potatoes", "Lychees", "Cashews", "Star fruits", "Stone fruits", "Kidney beans"]$r$::jsonb, $r$["Lychees", "Star fruits"]$r$::jsonb, $r$正確答案：(B)Lychees；(D)Star fruits。$r$, $r${"pickCount": 2, "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$bac49ea611a1a29047748953c1efa97c18a55c89feffd951811b2ca66f03f785$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bac49ea611a1a29047748953c1efa97c18a55c89feffd951811b2ca66f03f785$r$);

-- Q68 (Vocabulary 68, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$My brother and his fiancée have been busy making the most ＿＿＿＿ preparations for their upcoming wedding this summer. They hope all the detailed arrangements and dazzling decorations can amaze their guests..$r$, $r$[]$r$::jsonb, $r$["elaborate"]$r$::jsonb, $r$正確答案：elaborate。$r$, $r${"blanks": [{"hint": "e___te", "points": 1, "answers": ["elaborate"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$ee39dd35bf4219398f11d730ced22e0acc06eff6485969d06c1516ea62b5727e$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ee39dd35bf4219398f11d730ced22e0acc06eff6485969d06c1516ea62b5727e$r$);

-- Q69 (Vocabulary 69, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$It is no surprise that many supermarkets as well as shopping malls have to ＿＿＿＿ extra staff for the Chinese New Year period.$r$, $r$[]$r$::jsonb, $r$["recruit"]$r$::jsonb, $r$正確答案：recruit。$r$, $r${"blanks": [{"hint": "r___t", "points": 1, "answers": ["recruit"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$728eb26475abb2a882cbacc71fc6ac1713f71e5628318c8b8b89c233ef78435b$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$728eb26475abb2a882cbacc71fc6ac1713f71e5628318c8b8b89c233ef78435b$r$);

-- Q70 (Vocabulary 70, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Being a government-sponsored ＿＿＿＿, the tech company doesn't have to pay tax as other counterparts do every year.$r$, $r$[]$r$::jsonb, $r$["enterprise"]$r$::jsonb, $r$正確答案：enterprise。$r$, $r${"blanks": [{"hint": "e___se", "points": 1, "answers": ["enterprise"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$1e060c211e914483ecc07f17b2ff2bcc073ca52d87fed0a98ab4aa20e71cdfca$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1e060c211e914483ecc07f17b2ff2bcc073ca52d87fed0a98ab4aa20e71cdfca$r$);

-- Q71 (Vocabulary 71, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$How wonderful it will be for every citizen to live in a society where everyone lives together in ＿＿＿＿!$r$, $r$[]$r$::jsonb, $r$["harmony"]$r$::jsonb, $r$正確答案：harmony。$r$, $r${"blanks": [{"hint": "h___y", "points": 1, "answers": ["harmony"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$a5204fcdd1b167301c30f8286b9204bc747b9ab3d7829ecafb87850dfd8e415a$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a5204fcdd1b167301c30f8286b9204bc747b9ab3d7829ecafb87850dfd8e415a$r$);

-- Q72 (Vocabulary 72, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The young police officer ＿＿＿＿ the robber's gun and suppressed him to the ground.$r$, $r$[]$r$::jsonb, $r$["seized"]$r$::jsonb, $r$正確答案：seized。$r$, $r${"blanks": [{"hint": "s___zed", "points": 1, "answers": ["seized"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$0a8e23e1ea59752182122c56856da2bce80bf77758f5093fac2b63e8c7faabd3$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a8e23e1ea59752182122c56856da2bce80bf77758f5093fac2b63e8c7faabd3$r$);

-- Q73 (Vocabulary 73, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The new product is not as ＿＿＿＿ as the company originally claimed because quite a few feedbacks from the consumers are negative as to how unreasonably fast the batteries died when being used.$r$, $r$[]$r$::jsonb, $r$["flawless"]$r$::jsonb, $r$正確答案：flawless。$r$, $r${"blanks": [{"hint": "f___s", "points": 1, "answers": ["flawless"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$de0eb32b0f7e780e237996d40c86a5839e98d2240d14eb7a3f83ad317e7b818c$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de0eb32b0f7e780e237996d40c86a5839e98d2240d14eb7a3f83ad317e7b818c$r$);

-- Q74 (Vocabulary 74, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When my father realized he had lost his wallet, he ＿＿＿＿ where he had gone today, trying to find it by going back over the same route.$r$, $r$[]$r$::jsonb, $r$["retraced"]$r$::jsonb, $r$正確答案：retraced。$r$, $r${"blanks": [{"hint": "r___ced", "points": 1, "answers": ["retraced"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$c8fdce2d4f2345ecaa19e1f15ca563f4517d8e4d8e9954bb052087ec77fbf2b1$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c8fdce2d4f2345ecaa19e1f15ca563f4517d8e4d8e9954bb052087ec77fbf2b1$r$);

-- Q75 (Vocabulary 75, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The shop where we bought our washing machine said they would repair the broken one we bought since it is still under ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["guarantee"]$r$::jsonb, $r$正確答案：guarantee。$r$, $r${"blanks": [{"hint": "g___e", "points": 1, "answers": ["guarantee"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$3af2de46730fb9d1af56df20459175725352eb9df97d08494cb793dbd5ab3268$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3af2de46730fb9d1af56df20459175725352eb9df97d08494cb793dbd5ab3268$r$);

-- Q76 (Vocabulary 76, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Being an ＿＿＿＿ person, my uncle has explored different remote countries all over the world such as Nepal, Bhutan and so on.$r$, $r$[]$r$::jsonb, $r$["adventurous"]$r$::jsonb, $r$正確答案：adventurous。$r$, $r${"blanks": [{"hint": "a___s", "points": 1, "answers": ["adventurous"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$7c17e775914f69e0c465a8fa69dd6d49eae9aff231c6b92f0d3e7204c417c77c$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7c17e775914f69e0c465a8fa69dd6d49eae9aff231c6b92f0d3e7204c417c77c$r$);

-- Q77 (Vocabulary 77, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Jessica gets along so well with all her ＿＿＿＿; they even go for a drink after leaving their office more than twice a week.$r$, $r$[]$r$::jsonb, $r$["colleagues"]$r$::jsonb, $r$正確答案：colleagues。$r$, $r${"blanks": [{"hint": "c___es", "points": 1, "answers": ["colleagues"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$ebdb548c90281465ed9933c155f1e042c9ae1955817cab260d4a334494c08755$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ebdb548c90281465ed9933c155f1e042c9ae1955817cab260d4a334494c08755$r$);

-- Q78 (Vocabulary 78, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The sales manager made a suggestion that their company should change their marketing ＿＿＿＿ to boost the sales of their new product.$r$, $r$[]$r$::jsonb, $r$["tactics"]$r$::jsonb, $r$正確答案：tactics。$r$, $r${"blanks": [{"hint": "t___cs", "points": 1, "answers": ["tactics"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$fca7eaa8ade3b77403d8dc803a9ae9a1135ea4de302ba5e78a5637f50f42a687$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fca7eaa8ade3b77403d8dc803a9ae9a1135ea4de302ba5e78a5637f50f42a687$r$);

-- Q79 (Vocabulary 79, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Whoever is caught ＿＿＿＿ illegal drugs into Thailand will be sentenced to death.$r$, $r$[]$r$::jsonb, $r$["smuggling"]$r$::jsonb, $r$正確答案：smuggling。$r$, $r${"blanks": [{"hint": "s___ling", "points": 1, "answers": ["smuggling"]}], "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$9bb2116dfed76bf055835d4e4de987e9b4bb307d2d71a0a9c42a7dff79c7d76d$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9bb2116dfed76bf055835d4e4de987e9b4bb307d2d71a0a9c42a7dff79c7d76d$r$);

-- Q80 (Translation 1)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$如果我昨晚說了實話，我的女朋友就不會眼睛充滿著淚水衝出她的房間了。(If...with...)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$If I had told the truth last night, my girlfriend would not have rushed out of her room with her eyes full of tears.$r$, $r${"referenceAnswer": "If I had told the truth last night, my girlfriend would not have rushed out of her room with her eyes full of tears.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$475f10c0da327713121705961ab069c0b33e6fb7c8608a1e9d7dc3c706714c25$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$475f10c0da327713121705961ab069c0b33e6fb7c8608a1e9d7dc3c706714c25$r$);

-- Q81 (Translation 2)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L4-L6；Review 2；All+雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$直到我失去她，我似乎才瞭解到她為我做了多少。(Not until...)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Not until I lost her did I seem to realize how much she did for me.$r$, $r${"referenceAnswer": "Not until I lost her did I seem to realize how much she did for me.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高二 下學期 第二次段考"}$r$::jsonb, $r$c0491d76d869f5ecc3c42c7baaec51e072219de1fd8cdff4aae9a4759decb69c$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c0491d76d869f5ecc3c42c7baaec51e072219de1fd8cdff4aae9a4759decb69c$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$69f070e4a19a30edd7603fdca1b3b125b32f1e6e6047e73590941ad1b3aa5177$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ef9165501bb5f402c9deb73329281c9a8149cf1a8e36d5086648bc66ff1f1d1b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2e7345edf01de18e92973ab95e921e992a078af6b653045b729409eb87e350b4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$48aa8fb8e7205f427522e19d8d4e92d2476d638adacf73523c8fa3652d8a65fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$03edda462f6958f584cdf5d2fab9da657ec02e2d64e5fb10a84e56cdec3435b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$406e1b9340e96aa797c7a19d9c28329f9a5a1d10ef358f48ff5fc8d026517932$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7f21c1af446a889a48372e0f4c6bb2fe340c8c60909ea6e167fdf428ff58eb28$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6bfc9819f30956872e39616f322b080872aaf89043e07e87cdc368a7f74cbdbf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ce8b8cb69d55e7316ea421137b491cf77a04df934b4f23cfbae7c72e9ca9704f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5ac7f5868d236fd4d80c23441b4cf0443917e0153b73c9080a653316e48a1937$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$08f3e303be7ab585cdd013e7c6639f96f0e474d0823879acde3d9bf978030283$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e81a9c8008a4e9270fb765be8dae5f06da33dc4eb3b32dfd9f2a680ba6a44224$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$571532a6035690c344c1ff938f4151b813a1a637e7cb552157f1649b7676620a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0bd80e3db18e6b97d7afcff2addce7e8c9cdb387531eca9a6f3049e4c1c82d37$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$26562f7c2e5204f43b5272a0f6e38c843808be86eb8b131aa1a3ead9ad10c436$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b59d4a738cbfe5c6d430da9233d78ffbd4aed8b63e00ad461aef8f3e5325a755$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$735e01c87e0f994aa49eedd867086cf3777340d1b51fe6496364f6be9dc74444$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4b181f5d3e3c284b174b6d2d1b2b4005585763d88527c3f39775c9fe0b6ebba6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$725a5034824e242a4288787ba9ec1407770159073892a9b2202be33abfb8b488$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f05f5e35410f1944a52ff4b27d3ca24fcdcb102d6bc8bf70781cf58ed81940da$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2594847ec3f887712da7fb786d730a1b7525de56e837dbb1355537539c322151$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$89fd05402c6659b6742887e5979565e8efc7efc1e3695e57b3640fc68a2a8e38$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1091009b105c732f8d50a25534401406a1d87e2d32ec0590c462a51b53b6aa28$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$94ae80b5ce2e67e12571f700f3c7cb3ef59b7a2d4d21d7dad9852b6d88347463$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b7eb2ddcc3c6d665308b4891626830621c16dd665cb4b7fae8069f68db207e06$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$76f362f9766c0a0c749dc47add27b8b4519c2681165251aed723a465986ab557$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9cf795a49427e6a52ea16bc9176230f1d082cff39e84ee3f39d16b2055cd0821$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1659bc50300e38fb9a49d49ddd6bfe3295a2a58788868b651fdc547548ca84f7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$02c2676b2b51d48c0597bc8da418a99facf7e088ab3a3b8b5937acd588114c68$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c4ceb6307c8168b06b124d6ad280c34d39d288d07e19a9deab576b4cb467e39$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d067da1ade8c81489c3e074d6e3ee70ed9ef77bdd1e90c461d58f0cfe8bb5e98$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d7e2b8df6e3fcc3b51456460f031b67d45d0001181fd2e1e1803cd5368e04306$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$069d9ff11cce031beb492dffea3113490ebc2616e9fc1906ab79390985a50b3a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d313de6e81d97b1fd46a684299a888fb06537e79ac2b7a2d5c66cc8161bd9e61$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$92cb0e089467b38072df53311cd360f58d25756c114354b11c9efd568712fb1a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$32fd6d3c1f8e2d70d0c676157b6285c2c34c96ed085b651accb96c82b4e85ea4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a6767eaab8da0f251bcfa3f185ee8fd27e9683c8505a265a3d6eb74591974c00$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2fbe58a3263d2fc43026028a39ebe4313d5739a5a34452893309ec48bfc1d92e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$74b2ee27dc3b48f42466ae12f9bc67d1be4e901f256b6113c66de04756a186a9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d47173d80b9507f4b65e725d554da0f094d175ec14336cf160b3b5dedd976393$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$23999740bb4917bb98839aa29b4ac24758d35c9b8035e345231aa27183a25551$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6005718f992fbf6ec95120f82a3bd1e4128e71daadcadfc96ed628976b63683f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$137eb73f5ef695d07e2617e88ff061327c0a0698de9ff47d7a7e93453cb2e659$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$28188adbbd344de31c8dac6500ea1b0b8b217e47ea0e213b6ab152562133178b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$41f4cf29cc6a99344a1f6607dc9bae99a4ec424fd60b6569d6025ae5430b75c2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3754a88eff4e9d057e8990f9afcf29f38b69843804da7839c4559db76418b1c9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e56c272aadebd9c34a59b7f53fd30913bcd118b944065dd7a512025965c0cba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fa396195d79b82eda3ec4a0368cbe6539dbe9bfe5375b7b75da873ffe86d25bf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2a2120dded80746079cfa69bde549ea592b6b0a7c7e9099e73b73ef4e1338f2e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$290dbe9361a60a1f76a2699b69de3bdeb729c29eacea1676ca86a4c45f5359dd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$738868ebde9e8fbadd05e42d5b7a25fc79fcf48e12c9b7e27491e5f14098d265$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3dd00d3b5741c809514e851b16ee762fbd6859c365bdcc5e3864086dd48867aa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0bbea54bb54be222bb9b810dc3a5fbef35e4a085ecf111194fca244676128693$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$17d1d8b9bd7adbc2c08e625043320d357613aafffd1805aabddb887080b5129a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3050f1d608a9646194832684a61b1240f36117e8580826ac9729e0f66582d321$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e962650721e3d988a8162b192755b11e4471cf8ed17bb0632d9cdbade48d97a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5524e1290a94620e24950fa87a5d2c22c710281c79b6c57db0957c2fd0cb5d6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$83a9a6dc9c48d795082e5a00d6210a374214ef89268f62ba01a7f444ede864de$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f98f864e779cbf034ff38d310b59119894447b2d09c91867626eb7ec2801ae6c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e4b07e495b1905cbf27cd4f2a39b20be26849b8b305baa4c13a2f5a38c8bd3f5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$482802068e94c490aa3ca52ae2836dc456e2b882c50abb1f1d42308ff747218c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$93a1c4966a2362e7d5b4f8f8709beb4c977df3fde17dbb83a010d3ded1c52c17$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1ef614a7e1614eb7b44aafb61c190b7dc13744db7350cb7d70f35b9f833fd476$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b1651c9c4c162b1c68e958caf4661963a5559ceaf802b767e331843014e5e7ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7cca8ad6a77d2ae817962b7c3993dd1757a5ca8eb2a127be20836343399aa0b2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8afaff711753299c2685c7605fe53d0ee3138c2265027e05a0603c369097466e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bac49ea611a1a29047748953c1efa97c18a55c89feffd951811b2ca66f03f785$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ee39dd35bf4219398f11d730ced22e0acc06eff6485969d06c1516ea62b5727e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$728eb26475abb2a882cbacc71fc6ac1713f71e5628318c8b8b89c233ef78435b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1e060c211e914483ecc07f17b2ff2bcc073ca52d87fed0a98ab4aa20e71cdfca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a5204fcdd1b167301c30f8286b9204bc747b9ab3d7829ecafb87850dfd8e415a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a8e23e1ea59752182122c56856da2bce80bf77758f5093fac2b63e8c7faabd3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de0eb32b0f7e780e237996d40c86a5839e98d2240d14eb7a3f83ad317e7b818c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c8fdce2d4f2345ecaa19e1f15ca563f4517d8e4d8e9954bb052087ec77fbf2b1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3af2de46730fb9d1af56df20459175725352eb9df97d08494cb793dbd5ab3268$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7c17e775914f69e0c465a8fa69dd6d49eae9aff231c6b92f0d3e7204c417c77c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ebdb548c90281465ed9933c155f1e042c9ae1955817cab260d4a334494c08755$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fca7eaa8ade3b77403d8dc803a9ae9a1135ea4de302ba5e78a5637f50f42a687$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9bb2116dfed76bf055835d4e4de987e9b4bb307d2d71a0a9c42a7dff79c7d76d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$475f10c0da327713121705961ab069c0b33e6fb7c8608a1e9d7dc3c706714c25$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5a4f3a2e-7551-4696-8fd6-486d28b6c140$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d5a1cc44-ccca-46b9-af50-42ae2392ac0c", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c0491d76d869f5ecc3c42c7baaec51e072219de1fd8cdff4aae9a4759decb69c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$69f070e4a19a30edd7603fdca1b3b125b32f1e6e6047e73590941ad1b3aa5177$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ef9165501bb5f402c9deb73329281c9a8149cf1a8e36d5086648bc66ff1f1d1b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2e7345edf01de18e92973ab95e921e992a078af6b653045b729409eb87e350b4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$48aa8fb8e7205f427522e19d8d4e92d2476d638adacf73523c8fa3652d8a65fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$03edda462f6958f584cdf5d2fab9da657ec02e2d64e5fb10a84e56cdec3435b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$406e1b9340e96aa797c7a19d9c28329f9a5a1d10ef358f48ff5fc8d026517932$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7f21c1af446a889a48372e0f4c6bb2fe340c8c60909ea6e167fdf428ff58eb28$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6bfc9819f30956872e39616f322b080872aaf89043e07e87cdc368a7f74cbdbf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ce8b8cb69d55e7316ea421137b491cf77a04df934b4f23cfbae7c72e9ca9704f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5ac7f5868d236fd4d80c23441b4cf0443917e0153b73c9080a653316e48a1937$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$08f3e303be7ab585cdd013e7c6639f96f0e474d0823879acde3d9bf978030283$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e81a9c8008a4e9270fb765be8dae5f06da33dc4eb3b32dfd9f2a680ba6a44224$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$571532a6035690c344c1ff938f4151b813a1a637e7cb552157f1649b7676620a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0bd80e3db18e6b97d7afcff2addce7e8c9cdb387531eca9a6f3049e4c1c82d37$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$26562f7c2e5204f43b5272a0f6e38c843808be86eb8b131aa1a3ead9ad10c436$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b59d4a738cbfe5c6d430da9233d78ffbd4aed8b63e00ad461aef8f3e5325a755$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$735e01c87e0f994aa49eedd867086cf3777340d1b51fe6496364f6be9dc74444$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4b181f5d3e3c284b174b6d2d1b2b4005585763d88527c3f39775c9fe0b6ebba6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$725a5034824e242a4288787ba9ec1407770159073892a9b2202be33abfb8b488$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f05f5e35410f1944a52ff4b27d3ca24fcdcb102d6bc8bf70781cf58ed81940da$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2594847ec3f887712da7fb786d730a1b7525de56e837dbb1355537539c322151$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$89fd05402c6659b6742887e5979565e8efc7efc1e3695e57b3640fc68a2a8e38$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1091009b105c732f8d50a25534401406a1d87e2d32ec0590c462a51b53b6aa28$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$94ae80b5ce2e67e12571f700f3c7cb3ef59b7a2d4d21d7dad9852b6d88347463$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b7eb2ddcc3c6d665308b4891626830621c16dd665cb4b7fae8069f68db207e06$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$76f362f9766c0a0c749dc47add27b8b4519c2681165251aed723a465986ab557$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9cf795a49427e6a52ea16bc9176230f1d082cff39e84ee3f39d16b2055cd0821$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1659bc50300e38fb9a49d49ddd6bfe3295a2a58788868b651fdc547548ca84f7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$02c2676b2b51d48c0597bc8da418a99facf7e088ab3a3b8b5937acd588114c68$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c4ceb6307c8168b06b124d6ad280c34d39d288d07e19a9deab576b4cb467e39$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d067da1ade8c81489c3e074d6e3ee70ed9ef77bdd1e90c461d58f0cfe8bb5e98$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d7e2b8df6e3fcc3b51456460f031b67d45d0001181fd2e1e1803cd5368e04306$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$069d9ff11cce031beb492dffea3113490ebc2616e9fc1906ab79390985a50b3a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d313de6e81d97b1fd46a684299a888fb06537e79ac2b7a2d5c66cc8161bd9e61$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$92cb0e089467b38072df53311cd360f58d25756c114354b11c9efd568712fb1a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$32fd6d3c1f8e2d70d0c676157b6285c2c34c96ed085b651accb96c82b4e85ea4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a6767eaab8da0f251bcfa3f185ee8fd27e9683c8505a265a3d6eb74591974c00$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2fbe58a3263d2fc43026028a39ebe4313d5739a5a34452893309ec48bfc1d92e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$74b2ee27dc3b48f42466ae12f9bc67d1be4e901f256b6113c66de04756a186a9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d47173d80b9507f4b65e725d554da0f094d175ec14336cf160b3b5dedd976393$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$23999740bb4917bb98839aa29b4ac24758d35c9b8035e345231aa27183a25551$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6005718f992fbf6ec95120f82a3bd1e4128e71daadcadfc96ed628976b63683f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$137eb73f5ef695d07e2617e88ff061327c0a0698de9ff47d7a7e93453cb2e659$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$28188adbbd344de31c8dac6500ea1b0b8b217e47ea0e213b6ab152562133178b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$41f4cf29cc6a99344a1f6607dc9bae99a4ec424fd60b6569d6025ae5430b75c2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3754a88eff4e9d057e8990f9afcf29f38b69843804da7839c4559db76418b1c9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e56c272aadebd9c34a59b7f53fd30913bcd118b944065dd7a512025965c0cba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fa396195d79b82eda3ec4a0368cbe6539dbe9bfe5375b7b75da873ffe86d25bf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2a2120dded80746079cfa69bde549ea592b6b0a7c7e9099e73b73ef4e1338f2e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$290dbe9361a60a1f76a2699b69de3bdeb729c29eacea1676ca86a4c45f5359dd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$738868ebde9e8fbadd05e42d5b7a25fc79fcf48e12c9b7e27491e5f14098d265$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3dd00d3b5741c809514e851b16ee762fbd6859c365bdcc5e3864086dd48867aa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0bbea54bb54be222bb9b810dc3a5fbef35e4a085ecf111194fca244676128693$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$17d1d8b9bd7adbc2c08e625043320d357613aafffd1805aabddb887080b5129a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3050f1d608a9646194832684a61b1240f36117e8580826ac9729e0f66582d321$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e962650721e3d988a8162b192755b11e4471cf8ed17bb0632d9cdbade48d97a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5524e1290a94620e24950fa87a5d2c22c710281c79b6c57db0957c2fd0cb5d6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$83a9a6dc9c48d795082e5a00d6210a374214ef89268f62ba01a7f444ede864de$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f98f864e779cbf034ff38d310b59119894447b2d09c91867626eb7ec2801ae6c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e4b07e495b1905cbf27cd4f2a39b20be26849b8b305baa4c13a2f5a38c8bd3f5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$482802068e94c490aa3ca52ae2836dc456e2b882c50abb1f1d42308ff747218c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$93a1c4966a2362e7d5b4f8f8709beb4c977df3fde17dbb83a010d3ded1c52c17$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1ef614a7e1614eb7b44aafb61c190b7dc13744db7350cb7d70f35b9f833fd476$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b1651c9c4c162b1c68e958caf4661963a5559ceaf802b767e331843014e5e7ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7cca8ad6a77d2ae817962b7c3993dd1757a5ca8eb2a127be20836343399aa0b2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8afaff711753299c2685c7605fe53d0ee3138c2265027e05a0603c369097466e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bac49ea611a1a29047748953c1efa97c18a55c89feffd951811b2ca66f03f785$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ee39dd35bf4219398f11d730ced22e0acc06eff6485969d06c1516ea62b5727e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$728eb26475abb2a882cbacc71fc6ac1713f71e5628318c8b8b89c233ef78435b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1e060c211e914483ecc07f17b2ff2bcc073ca52d87fed0a98ab4aa20e71cdfca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a5204fcdd1b167301c30f8286b9204bc747b9ab3d7829ecafb87850dfd8e415a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a8e23e1ea59752182122c56856da2bce80bf77758f5093fac2b63e8c7faabd3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de0eb32b0f7e780e237996d40c86a5839e98d2240d14eb7a3f83ad317e7b818c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c8fdce2d4f2345ecaa19e1f15ca563f4517d8e4d8e9954bb052087ec77fbf2b1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3af2de46730fb9d1af56df20459175725352eb9df97d08494cb793dbd5ab3268$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7c17e775914f69e0c465a8fa69dd6d49eae9aff231c6b92f0d3e7204c417c77c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ebdb548c90281465ed9933c155f1e042c9ae1955817cab260d4a334494c08755$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fca7eaa8ade3b77403d8dc803a9ae9a1135ea4de302ba5e78a5637f50f42a687$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9bb2116dfed76bf055835d4e4de987e9b4bb307d2d71a0a9c42a7dff79c7d76d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$475f10c0da327713121705961ab069c0b33e6fb7c8608a1e9d7dc3c706714c25$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c0491d76d869f5ecc3c42c7baaec51e072219de1fd8cdff4aae9a4759decb69c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
