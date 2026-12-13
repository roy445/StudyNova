-- 明倫高中 111-2 第一次期中考 英文（高二，111 學年度第 2 學期，一段）：
-- 49 single-choice + 29 fill + 1 multiple + 4 translation questions,
-- auto-scored target_score 81 (translation 0 pts, maxPoints 4 each).
-- Source: Wei's own paper (臺北市立明倫高級中學 111學年度 二年級期中考
-- 英文科試題卷 第2學期；適用班級 201-215；考試範圍：Sanming B4 L1-L3,
-- A11+ Mar.；【試題共 6 頁】；8 頁 PDF = 填寫式答案卷 1 頁 + 空白 1 頁 +
-- 試題 6 頁）。題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、
-- 未生成任何題目；答案取自 PDF 第 1 頁答案卷（(1)-(64) 選擇題答案表 +
-- VI 混合題 + VII 單字 1-13 + VIII 翻譯 1-4），已逐題核對：49 題單選答案
-- 字母皆對應其選項，15 題文意選填答案皆對應其題組單字庫，Q66 多選答案
-- B、G 皆對應其選項。解析僅為最簡事實：正確選項的字母與其選項原文，
-- 不做推論、不寫分析。
--
-- TITLE: hub name is "高二 下學期 第一次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The Henrietta Lacks / HeLa cells cloze (Q1-10) is the paper's first and
-- joint-largest passage and the SQL filename slug. School/year/scope live
-- only in this header comment and in question metadata (provenance), never
-- in the title.
--
-- GRADE: 2 (高二）. Grade IS in the SQL: formal_scope.grade = 2 and
-- question_banks.grade = "2".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in
-- this SQL: formal_scope.semester = 2 (jsonb, no migration needed;
-- /exam-hubs/available already returns formalScope). Recorded also in
-- the transcription JSONs ("semester": "下學期") and transcription.md.
-- NOT in question_banks (that would need an endpoint change).
-- 段：第一次期中考 = 一段 — BUT FLAGGED: the paper header prints only
-- 「期中考」 (no 第一次/第二次/期末 anywhere on the exam pages or the
-- answer sheet). 第一次 is inferred from the range Sanming B4 L1-L3 +
-- A11+ Mar. (start-of-book range, same pattern as the 113-2 G2 first
-- midterm 0182 L1-L3 and the 111-2 G1 first midterm 0179 Book 2
-- L1~Review 1, Feb-Mar). If Wei says it is the second midterm, only
-- EXAM_NUMBER / this 段 note / SOURCE_LABEL need changing.
--
-- SCORE: 1 point per auto-scored question by default. Exceptions, all
-- per the paper and flagged: Q65 is 2 points (paper: (A) 1% + (B) 1%,
-- one per blank); Q66 is 2 points (paper: 2%, pick 2 of 9). The paper's
-- section weights are I 27% + II 15% + III 15% + IV 8% + V 6% + VI 4%
-- + VII 13% + VIII 12% = 100, but the timed-attempt endpoint scores
-- per correct answer (Q65: 2, Q66: 2); target_score = 81 (the number of
-- auto-scored points in this migration, not the paper's 100). Nothing
-- converts to any other scale, no band / TOEIC / 學測 conversion, no fake
-- content.
-- NOTE: the paper prints no all-or-nothing rule for Q65-66. The online
-- fill scorer grades each blank independently (per-blank points); the
-- multiple scorer requires the exact set (all-or-nothing, standing
-- format-doc behaviour). The paper says VII spelling 「注意題號順序、
-- 大小寫及字頭字尾，全對才給分」 (case MATTERS on paper), but the
-- online fill scorer is case-insensitive (standing format-doc
-- behaviour) — flagged here, not silently changed.
--
-- IMAGES: Q65 + Q66 need the paper's deforestation bar chart (Our World
-- in Data, "Humanity destroyed one third of the world's forests by
-- expanding agricultural land", exam p.4 right column). The crop is in
-- this work dir as english-1112-g2-q65-deforestation-chart.png; Wei
-- uploads it to public/ and Q65/Q66 metadata.images points at
-- /english-1112-g2-q65-deforestation-chart.png (the <img> hides silently
-- until it exists, same pattern as 0164 Q53 / 0182 Q65). No other
-- question needs an image.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 82 for Q83). now() is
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
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   Q1-27 Cloze Test: 27 (1-10 Henrietta Lacks 10, 11-20 fake news 10,
--   21-27 AI speech translation 7); Q28-42 Blank Fillings (Live): 15
--   (28-32 Taylor Swift 5, 33-37 Oscars 5, 38-42 climate protests 5) —
--   INCLUDED as type "fill", 1 blank each, 1 pt each, with
--   metadata.wordBank (each group's printed 6-option bank incl. AB);
--   Q43-57 Vocabulary (Live): 15 single; Q58-61 Discourse: 4 single
--   (FIVE sentence options A-E, same options for all four); Q62-64
--   Reading Comprehension: 3 single (Ukraine and Russia); Q65-66
--   混合題: 2 (65 fill 2 blanks 2 pts, 66 multiple pick-2 2 pts);
--   Vocabulary 67-79 (VII 1-13): 13 fill, 1 pt each, paper letter hints
--   in blanks[].hint; Translation 80-83 (VIII 1-4): 4, points 0,
--   maxPoints 4 each.
-- TOTAL in this SQL: 83 questions (49 single + 29 fill + 1 multiple +
-- 4 translation), 1 hub, 1 bank. TOTAL paper questions: 83 (all in
-- SQL now). The paper numbers VI 1-2, VII 1-13, VIII 1-4 within their
-- sections; online numbering continues Part I as 65-83, same pattern as
-- 0182 (Part II 68-81).
--
-- ANSWER-KEY COVERAGE: all 64 choice letters plus VI (1-2), VII (1-13)
-- and VIII (1-4) read from the paper's PDF p.1 answer sheet (the filled
-- key table + the VI/VII/VIII key blocks on the same page); none
-- guessed. Key rows 1-30 and 41-64 were re-read by zooming the render.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every 文意選填 answer code
-- exists in its group option bank (incl. two-letter code AB); Q65's
-- two answers are the key's (A)/(B) texts and its (B) alternate is the
-- key's parenthesised "agricultural land"; Q66's two answers exist in
-- its options.
-- Semantic spot-checks pass: e.g. Q1 D (unaware of), Q4 C (laid), Q9 D
-- (owes...to), Q14 C (rise), Q22 D (instantly), Q26 C (sees...as),
-- Q28 A (debut), Q31 AB (narrative), Q33 AB (longest-running), Q36 B
-- (prohibits), Q39 A (viral), Q42 B (perceptions), Q43 C (collapsing),
-- Q47 C (conduct), Q50 D (ultimate), Q53 D (prosperous), Q57 C
-- (unremarkable), Q58 C, Q59 E, Q60 A, Q61 D, Q62 A, Q63 C, Q64 D,
-- Q65 Expansion / land for agriculture, Q66 B + G, spelling 1 crucial,
-- 8 exaggeration, 13 rejection, translation 2 "Hard as she works,
-- she hasn't accomplished her goal to be a successful actress."
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Exam number: header says
-- only 「期中考」 — 第一次 is inferred from the range (see 段 note
-- above). (2) Q8 key B ("whereas") is grammatically odd ("...sold for
-- decades, whereas her family found out...") but it IS the key; the
-- key is authoritative and was not second-guessed. (3) Q9 and Q26 each
-- print TWO blanks sharing one number (__9__/__9__, __26__/__26__);
-- stored verbatim as single-choice with "..." pair options. (4) The
-- Oscars passage says the ceremony "is regarded as a forgettable
-- experience" — kept verbatim (the source almost certainly means
-- "unforgettable"). (5) Q57 prints the answer word "unremarkable"
-- in the stem with no visible blank ("We can see apparently how
-- unremarkable the book is although it is very popular among
-- teenagers."); stem kept verbatim as printed, key C — Wei may want
-- to confirm whether a blank was intended. (6) Q58-61 Discourse is
-- stored as single-choice (5 sentence options A-E), following the
-- 0170/0182/0175 discourse handling; the paper's （不管大小寫） note
-- is moot online (click, not type). Option (C) alone ends with a
-- period — kept verbatim. (7) The Ukraine passage paragraph ending
-- "...by the international community" has no closing full stop in
-- print — kept verbatim. (8) Q64 stem prints "which of the following
-- answer is NOT" — kept verbatim. (9) Mixed Q66 option (H) has no
-- trailing period — kept verbatim. (10) VII spelling: paper says case
-- matters, online scorer is case-insensitive (see SCORE note). (11)
-- Translation: the key's "/" segment separators are removed and the
-- segments joined into single sentences; the key's typographic
-- apostrophe in "hasn't" is normalised to a straight apostrophe.
-- (12) PDF p.2 is a blank scan page; exam pages 1-6 are PDF pp.3-8;
-- p.1 is the filled answer sheet (exam p.7).

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$高二 下學期 第一次段考 專屬題庫$r$, $r$明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4$r$, $r$exam$r$, $r${"examHubId": "39845f40-1dc5-4ae5-9101-9a4f0b5600e4"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4$r$);

-- Exam hub (published, any school, grade 2, first midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$39845f40-1dc5-4ae5-9101-9a4f0b5600e4$r$::uuid, $r$高二 下學期 第一次段考$r$, $r$senior$r$, $r$$r$, 2, $r$第一次期中考$r$, 81, NULL, NULL, $r$published$r$, $r$高二 下學期 第一次段考：83 題（單選 49、填空 29、多選 1、翻譯 4），自動計分滿分 81 分，翻譯每題另計 4 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "subject": "英文", "examNumber": "第一次期中考", "semester": 2, "chapters": ["Sanming B4 L1-L3", "A11+ Mar."], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 4980}$r$::jsonb, $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$39845f40-1dc5-4ae5-9101-9a4f0b5600e4$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine.$r$, $r$["used to", "noted for", "conscious of", "unaware of"]$r$::jsonb, $r$["unaware of"]$r$::jsonb, $r$正確答案：(D)unaware of。$r$, $r${"paperNumber": 1, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$ef283cb8a9a86a6d11aa529be40b485492218b55583050658b3fedd15c73aa78$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ef283cb8a9a86a6d11aa529be40b485492218b55583050658b3fedd15c73aa78$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine.$r$, $r$["resorted to", "gave rise to", "took pity on", "ranged from"]$r$::jsonb, $r$["gave rise to"]$r$::jsonb, $r$正確答案：(B)gave rise to。$r$, $r${"paperNumber": 2, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$dd30cf4156779bdffecd8dcc844db34d9a69f7a607ada720b132866883b9ede7$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dd30cf4156779bdffecd8dcc844db34d9a69f7a607ada720b132866883b9ede7$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory.$r$, $r$["others", "another", "the ones", "all the others"]$r$::jsonb, $r$["others"]$r$::jsonb, $r$正確答案：(A)others。$r$, $r${"paperNumber": 3, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$38726606ae61eed999745f9016e96c5654ebf519a04a60f8fdf5dbf00be7257d$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$38726606ae61eed999745f9016e96c5654ebf519a04a60f8fdf5dbf00be7257d$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times.$r$, $r$["lied", "lying", "laid", "lay"]$r$::jsonb, $r$["laid"]$r$::jsonb, $r$正確答案：(C)laid。$r$, $r${"paperNumber": 4, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$209230ce88e174c93844233ace08a911558a9cc699522c5b12b1379cc473ecf0$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$209230ce88e174c93844233ace08a911558a9cc699522c5b12b1379cc473ecf0$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

However, __5__ the importance of her cells, not many knew about the woman behind them.$r$, $r$["owing to", "despite", "in addition to", "no matter what"]$r$::jsonb, $r$["despite"]$r$::jsonb, $r$正確答案：(B)despite。$r$, $r${"paperNumber": 5, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$a784497e56bc897c58bd0d11ed0db78b982b8a0e5686a3b7b2f259c66b6c17fa$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a784497e56bc897c58bd0d11ed0db78b982b8a0e5686a3b7b2f259c66b6c17fa$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.$r$, $r$["without", "instead of", "as", "from"]$r$::jsonb, $r$["without"]$r$::jsonb, $r$正確答案：(A)without。$r$, $r${"paperNumber": 6, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$ae70c18dda1c63a3f26f78cd18fc90c091cb27cfe614bb5d70d8fa4d88cff3f1$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ae70c18dda1c63a3f26f78cd18fc90c091cb27cfe614bb5d70d8fa4d88cff3f1$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge.$r$, $r$["seriousness", "conclusion", "exploitation", "expectation"]$r$::jsonb, $r$["exploitation"]$r$::jsonb, $r$正確答案：(C)exploitation。$r$, $r${"paperNumber": 7, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$da7cc29bd730a89f3e53284679a5252c6353a87d60a63e8ce1dd01a0ba7e3ece$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$da7cc29bd730a89f3e53284679a5252c6353a87d60a63e8ce1dd01a0ba7e3ece$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later.$r$, $r$["because", "whereas", "although", "if"]$r$::jsonb, $r$["whereas"]$r$::jsonb, $r$正確答案：(B)whereas。$r$, $r${"paperNumber": 8, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$cf865f43993bbf406ac0fda89739d32cbc7b3585f1872221de517ea594a1c905$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf865f43993bbf406ac0fda89739d32cbc7b3585f1872221de517ea594a1c905$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

The world __9__ gratitude __9__ both the cells and the woman they came from.$r$, $r$["devotes...to", "replaces...with", "views...as", "owes...to"]$r$::jsonb, $r$["owes...to"]$r$::jsonb, $r$正確答案：(D)owes...to。$r$, $r${"paperNumber": 9, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$f4064ad70c9b772c84a83bec062c110d045d229d886eb466a379ff80a41e4888$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f4064ad70c9b772c84a83bec062c110d045d229d886eb466a379ff80a41e4888$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】
Henrietta Lacks is remembered for her contributions to science through her cells, known as HeLa cells. Her photo, appearing in many research papers and publications, reminds people of her story. Henrietta was __1__ the lump growing inside her, which left her five children motherless but __2__ breakthroughs in medicine. Her cells were different from __3__ as they reproduced an entire generation every twenty-four hours, becoming the first immortal human cells ever grown in a laboratory. HeLa cells have been used in many advances in medicine, such as the polio vaccine, chemotherapy, cloning, gene mapping, and in vitro fertilization.

It is estimated that there are more than 50 billion kilograms of HeLa cells alive today, and if __4__ end-to-end, they would wrap around the earth at least three times. However, __5__ the importance of her cells, not many knew about the woman behind them. Henrietta died in 1951 from cervical cancer, and her cells were taken __6__ her consent.

Her family was angered by the __7__ of her cells and the publication of articles without their knowledge. HeLa cells have been used and sold for decades, __8__ her family found out about the existence of her cells in many years later. The world __9__ gratitude __9__ both the cells and the woman they came from. The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.

The story of Lacks and her cells has inspired numerous books, documentaries, and other works of art, and has led to increased awareness and discussion about the importance of informed consent and patient __10__ in medical research.$r$, $r$["privacy", "disease", "disagreement", "curiosity"]$r$::jsonb, $r$["privacy"]$r$::jsonb, $r$正確答案：(A)privacy。$r$, $r${"paperNumber": 10, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "1-10"}$r$::jsonb, $r$7e366b2e5adc048ea305f020112467aaafea96824fbb4561142108aa34246273$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e366b2e5adc048ea305f020112467aaafea96824fbb4561142108aa34246273$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

__11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it.$r$, $r$["In fact", "That is", "In addition", "For example"]$r$::jsonb, $r$["For example"]$r$::jsonb, $r$正確答案：(D)For example。$r$, $r${"paperNumber": 11, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$348f5ad71f5ad2231da8798cb74d8d22b08944f4d6205ab21da168283a2a3b3e$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$348f5ad71f5ad2231da8798cb74d8d22b08944f4d6205ab21da168283a2a3b3e$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths.$r$, $r$["making up", "resulting in", "composed of", "breaking down"]$r$::jsonb, $r$["resulting in"]$r$::jsonb, $r$正確答案：(B)resulting in。$r$, $r${"paperNumber": 12, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$830b097224bef02c5616a6c74f5f287b67ce58cb4dfaa5cd28d079e9902801ab$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$830b097224bef02c5616a6c74f5f287b67ce58cb4dfaa5cd28d079e9902801ab$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public.$r$, $r$["is defined as", "considers", "comes up with", "applies for"]$r$::jsonb, $r$["is defined as"]$r$::jsonb, $r$正確答案：(A)is defined as。$r$, $r${"paperNumber": 13, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$7203aaf7782dea17a91c35bf20f92c70b1d97bc9a2e466c58b69e0dfb7861e0e$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7203aaf7782dea17a91c35bf20f92c70b1d97bc9a2e466c58b69e0dfb7861e0e$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

With the __14__ of social media and other online platforms, fake news is more prevalent than ever.$r$, $r$["raise", "subject", "rise", "policy"]$r$::jsonb, $r$["rise"]$r$::jsonb, $r$正確答案：(C)rise。$r$, $r${"paperNumber": 14, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$6b194d730268bee36d1e9c02e432cca300033c9de1778579e1ccc6dd48c9fbc4$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6b194d730268bee36d1e9c02e432cca300033c9de1778579e1ccc6dd48c9fbc4$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts.$r$, $r$["misrepresent", "lack", "consume", "regard"]$r$::jsonb, $r$["lack"]$r$::jsonb, $r$正確答案：(B)lack。$r$, $r${"paperNumber": 15, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$92bf5df4076fff03d6a4416ae01661a4df8046af9855a86e2d2acf4911b719be$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$92bf5df4076fff03d6a4416ae01661a4df8046af9855a86e2d2acf4911b719be$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.$r$, $r$["after all", "in a nutshell", "to put it differently", "on the other hand"]$r$::jsonb, $r$["on the other hand"]$r$::jsonb, $r$正確答案：(D)on the other hand。$r$, $r${"paperNumber": 16, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$ec7040f327f015c3a2a6ac7a37e9c560977e91016894c0133b85fda2dd9cbdb9$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ec7040f327f015c3a2a6ac7a37e9c560977e91016894c0133b85fda2dd9cbdb9$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news.$r$, $r$["tempt", "promote", "gather", "combat"]$r$::jsonb, $r$["combat"]$r$::jsonb, $r$正確答案：(D)combat。$r$, $r${"paperNumber": 17, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$b64ed05217b6ee1b23784244e8ec27dece9a9256390723d995565c110a694c53$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b64ed05217b6ee1b23784244e8ec27dece9a9256390723d995565c110a694c53$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

__18__, there have been concerns about potential bias in these efforts.$r$, $r$["Furthermore", "However", "Consequently", "Generally"]$r$::jsonb, $r$["However"]$r$::jsonb, $r$正確答案：(B)However。$r$, $r${"paperNumber": 18, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$3d23d6d8a87a3d731a0f1f86061da40ee5dc664cd7079adacbc3fdb37a114861$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d23d6d8a87a3d731a0f1f86061da40ee5dc664cd7079adacbc3fdb37a114861$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true.$r$, $r$["satisfying to", "consisting of", "falling for", "being accused of"]$r$::jsonb, $r$["falling for"]$r$::jsonb, $r$正確答案：(C)falling for。$r$, $r${"paperNumber": 19, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$26b2a03df1f7eeec230149be74587fa50229fc3581f498a1eb04d6bedafffe79$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$26b2a03df1f7eeec230149be74587fa50229fc3581f498a1eb04d6bedafffe79$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Fake news can take many forms, and its dissemination through social media and other online channels can have serious consequences. __11__, a fake buy-one-get-one-free coupon for a coffee shop can lead to embarrassment or even tragedy if someone tries to use it. In another case, school authorities in India cancelled a vaccination campaign for potentially fatal diseases based on fake news that vaccines cause autism, potentially __12__ unnecessary deaths. Fake news __13__ intentionally misleading articles, statements, and stories that are designed to confuse or deceive the public. With the __14__ of social media and other online platforms, fake news is more prevalent than ever.

There are different types of fake news, including clickbait and propaganda. Clickbait headlines are designed to attract attention but often __15__ details and exaggerate or fabricate facts. Propaganda, __16__, can be political or cover other topics such as vaccines, and is intended to frighten people into taking a particular action or avoiding something else.

Various companies and organizations have taken steps to __17__ fake news, such as establishing fact-checking services and promising to highlight and report fake news. __18__, there have been concerns about potential bias in these efforts. To avoid __19__ fake news, people must be vigilant and check the accuracy of news stories before accepting them as true. __20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.

__20__ increased awareness and critical thinking, it is possible to reduce the impact of fake news and misinformation on the public.$r$, $r$["With", "Because", "Within", "For"]$r$::jsonb, $r$["With"]$r$::jsonb, $r$正確答案：(A)With。$r$, $r${"paperNumber": 20, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "11-20"}$r$::jsonb, $r$d2fec5bcf6e6937ee13ab77dd7880ff1f41e526d723f0844c39d9a902ff1466f$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2fec5bcf6e6937ee13ab77dd7880ff1f41e526d723f0844c39d9a902ff1466f$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-27 題】
The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken. To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language. At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form. The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien. __25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages. The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.

The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken.$r$, $r$["since", "as long as", "whether", "before"]$r$::jsonb, $r$["since"]$r$::jsonb, $r$正確答案：(A)since。$r$, $r${"paperNumber": 21, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "21-27"}$r$::jsonb, $r$126f3434e7d36b369d09cb4205fa45f144bb60be248d188c851296fa296212a0$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$126f3434e7d36b369d09cb4205fa45f144bb60be248d188c851296fa296212a0$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-27 題】
The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken. To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language. At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form. The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien. __25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages. The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.

To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language.$r$, $r$["eventually", "hardly", "sufficiently", "instantly"]$r$::jsonb, $r$["instantly"]$r$::jsonb, $r$正確答案：(D)instantly。$r$, $r${"paperNumber": 22, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "21-27"}$r$::jsonb, $r$2e370a0be65b0d43ae181c3be8649722ffb41daa7951a1245d5cb0d0b5f42f01$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2e370a0be65b0d43ae181c3be8649722ffb41daa7951a1245d5cb0d0b5f42f01$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-27 題】
The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken. To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language. At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form. The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien. __25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages. The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.

At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form.$r$, $r$["finally", "only", "also", "not"]$r$::jsonb, $r$["only"]$r$::jsonb, $r$正確答案：(B)only。$r$, $r${"paperNumber": 23, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "21-27"}$r$::jsonb, $r$fd101e7c0f75cd6ae1e4a5bf6f215bd865aa14fc7f7da555f386c73e356b971c$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fd101e7c0f75cd6ae1e4a5bf6f215bd865aa14fc7f7da555f386c73e356b971c$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-27 題】
The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken. To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language. At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form. The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien. __25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages. The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.

The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien.$r$, $r$["produced", "to produce", "producing", "produce"]$r$::jsonb, $r$["producing"]$r$::jsonb, $r$正確答案：(C)producing。$r$, $r${"paperNumber": 24, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "21-27"}$r$::jsonb, $r$23f934f5988a11b447ac7cf9b545c4723cd30cd6b282d05bf9a2e6b916da8468$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$23f934f5988a11b447ac7cf9b545c4723cd30cd6b282d05bf9a2e6b916da8468$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-27 題】
The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken. To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language. At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form. The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien. __25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages. The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.

__25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages.$r$, $r$["While", "Once", "Unless", "Whenever"]$r$::jsonb, $r$["While"]$r$::jsonb, $r$正確答案：(A)While。$r$, $r${"paperNumber": 25, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "21-27"}$r$::jsonb, $r$3567a39aabaa49bbd419e8dc1b56803a77b7f8b1c9fdb8f84a1ba65cfca6b913$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3567a39aabaa49bbd419e8dc1b56803a77b7f8b1c9fdb8f84a1ba65cfca6b913$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-27 題】
The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken. To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language. At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form. The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien. __25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages. The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.

Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages.$r$, $r$["sets...up", "hands...in", "sees...as", "puts...off"]$r$::jsonb, $r$["sees...as"]$r$::jsonb, $r$正確答案：(C)sees...as。$r$, $r${"paperNumber": 26, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "21-27"}$r$::jsonb, $r$6a839561e9e979172a1c5094b46651373a94290f0eefa274dcb2e61cf1f8e098$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a839561e9e979172a1c5094b46651373a94290f0eefa274dcb2e61cf1f8e098$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-27 題】
The conventional approach to AI-powered speech translation involves converting speech to text, translating it, and then converting it back to speech, which is problematic __21__ there are about 3,000 languages that are only spoken. To overcome this limitation, Facebook's parent company, Meta, is creating an open-source system that can __22__ translate spoken language. At present, the system can __23__ provide rough translations between English and Hokkien, a Chinese dialect without a standard written form. The system employs various techniques, such as transforming speech into acoustic input and __24__ waveforms from it, and training AI models with Mandarin text as an intermediary between English and Hokkien. __25__ the system currently only translates one sentence at a time, Meta __26__ this __26__ a crucial first step toward developing real-time translation between languages. The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.

The company intends to use this technology to enhance communication in both the physical and digital worlds, with the aim of __27__ language barriers and fostering greater understanding and cooperation among people who speak different languages.$r$, $r$["standing up to", "breaking down", "dotted with", "holding up"]$r$::jsonb, $r$["breaking down"]$r$::jsonb, $r$正確答案：(B)breaking down。$r$, $r${"paperNumber": 27, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "21-27"}$r$::jsonb, $r$ea13f23e9a24c3ff76b4e7dfd5c83293cd91d356523e7f1729fba931a024ecb4$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea13f23e9a24c3ff76b4e7dfd5c83293cd91d356523e7f1729fba931a024ecb4$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 28-32 題】
Taylor Swift is an American singer-songwriter who was born on December 13, 1989, in Reading, Pennsylvania. She began her career as a country music artist and rose to fame with her __28__ album, "Taylor Swift," which was released in 2006. Since then, she has released several successful albums. Recently, she has been making headlines for breaking records once again. She has achieved a historic feat of claiming all top 10 spots on the Billboard's Hot 100 chart with songs from her latest album "Midnights." This has made her the first artist ever to __29__ this feat. She now holds the record for the most top 10 hits of any woman and is close to breaking the overall record. __30__ facing difficulties in her career, Swift has remained true to herself by writing or cowriting all her songs. She is known for her __31__ songwriting style, which often draws inspiration from her personal experiences and relationships. Her emotional openness has given her millions of fans an intimate look into her life.

Swift's former label owned her __32__ recordings and refused to sell them to her for a fair price, which has caused her some setbacks. However, she owns the rights to the compositions and has started rerecording her early albums to regain ownership. While facing self-doubt and setbacks, Swift is not letting fear stop her from continuing her success.

She began her career as a country music artist and rose to fame with her ＿＿＿＿ album, "Taylor Swift," which was released in 2006.$r$, $r$[]$r$::jsonb, $r$["debut"]$r$::jsonb, $r$正確答案：debut。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["debut"]}], "wordBank": ["(A) debut", "(B) recognize", "(C) despite", "(D) original", "(E) accomplish", "(AB) narrative"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$1a2877f4d8e4bc5f746c917e1d0001f06d0bc113b52daf02ea41d305dad16b2a$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a2877f4d8e4bc5f746c917e1d0001f06d0bc113b52daf02ea41d305dad16b2a$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 28-32 題】
Taylor Swift is an American singer-songwriter who was born on December 13, 1989, in Reading, Pennsylvania. She began her career as a country music artist and rose to fame with her __28__ album, "Taylor Swift," which was released in 2006. Since then, she has released several successful albums. Recently, she has been making headlines for breaking records once again. She has achieved a historic feat of claiming all top 10 spots on the Billboard's Hot 100 chart with songs from her latest album "Midnights." This has made her the first artist ever to __29__ this feat. She now holds the record for the most top 10 hits of any woman and is close to breaking the overall record. __30__ facing difficulties in her career, Swift has remained true to herself by writing or cowriting all her songs. She is known for her __31__ songwriting style, which often draws inspiration from her personal experiences and relationships. Her emotional openness has given her millions of fans an intimate look into her life.

Swift's former label owned her __32__ recordings and refused to sell them to her for a fair price, which has caused her some setbacks. However, she owns the rights to the compositions and has started rerecording her early albums to regain ownership. While facing self-doubt and setbacks, Swift is not letting fear stop her from continuing her success.

This has made her the first artist ever to ＿＿＿＿ this feat.$r$, $r$[]$r$::jsonb, $r$["accomplish"]$r$::jsonb, $r$正確答案：accomplish。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["accomplish"]}], "wordBank": ["(A) debut", "(B) recognize", "(C) despite", "(D) original", "(E) accomplish", "(AB) narrative"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$4dc632999e290c3d1d77854d795a484f4bf5fbb98e0248c0ff67347293ad2602$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4dc632999e290c3d1d77854d795a484f4bf5fbb98e0248c0ff67347293ad2602$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 28-32 題】
Taylor Swift is an American singer-songwriter who was born on December 13, 1989, in Reading, Pennsylvania. She began her career as a country music artist and rose to fame with her __28__ album, "Taylor Swift," which was released in 2006. Since then, she has released several successful albums. Recently, she has been making headlines for breaking records once again. She has achieved a historic feat of claiming all top 10 spots on the Billboard's Hot 100 chart with songs from her latest album "Midnights." This has made her the first artist ever to __29__ this feat. She now holds the record for the most top 10 hits of any woman and is close to breaking the overall record. __30__ facing difficulties in her career, Swift has remained true to herself by writing or cowriting all her songs. She is known for her __31__ songwriting style, which often draws inspiration from her personal experiences and relationships. Her emotional openness has given her millions of fans an intimate look into her life.

Swift's former label owned her __32__ recordings and refused to sell them to her for a fair price, which has caused her some setbacks. However, she owns the rights to the compositions and has started rerecording her early albums to regain ownership. While facing self-doubt and setbacks, Swift is not letting fear stop her from continuing her success.

＿＿＿＿ facing difficulties in her career, Swift has remained true to herself by writing or cowriting all her songs.$r$, $r$[]$r$::jsonb, $r$["despite"]$r$::jsonb, $r$正確答案：despite。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["despite"]}], "wordBank": ["(A) debut", "(B) recognize", "(C) despite", "(D) original", "(E) accomplish", "(AB) narrative"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$feb317dfbf2a9201b7641aaaada76a2cf2d0a8cddea7e38e99923fbf70e577a5$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$feb317dfbf2a9201b7641aaaada76a2cf2d0a8cddea7e38e99923fbf70e577a5$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 28-32 題】
Taylor Swift is an American singer-songwriter who was born on December 13, 1989, in Reading, Pennsylvania. She began her career as a country music artist and rose to fame with her __28__ album, "Taylor Swift," which was released in 2006. Since then, she has released several successful albums. Recently, she has been making headlines for breaking records once again. She has achieved a historic feat of claiming all top 10 spots on the Billboard's Hot 100 chart with songs from her latest album "Midnights." This has made her the first artist ever to __29__ this feat. She now holds the record for the most top 10 hits of any woman and is close to breaking the overall record. __30__ facing difficulties in her career, Swift has remained true to herself by writing or cowriting all her songs. She is known for her __31__ songwriting style, which often draws inspiration from her personal experiences and relationships. Her emotional openness has given her millions of fans an intimate look into her life.

Swift's former label owned her __32__ recordings and refused to sell them to her for a fair price, which has caused her some setbacks. However, she owns the rights to the compositions and has started rerecording her early albums to regain ownership. While facing self-doubt and setbacks, Swift is not letting fear stop her from continuing her success.

She is known for her ＿＿＿＿ songwriting style, which often draws inspiration from her personal experiences and relationships.$r$, $r$[]$r$::jsonb, $r$["narrative"]$r$::jsonb, $r$正確答案：narrative。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["narrative"]}], "wordBank": ["(A) debut", "(B) recognize", "(C) despite", "(D) original", "(E) accomplish", "(AB) narrative"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$031bf0dcf7c49543157a543c76b0887387cc0b2f9c0a81786e6aebce971b9e6d$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$031bf0dcf7c49543157a543c76b0887387cc0b2f9c0a81786e6aebce971b9e6d$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 28-32 題】
Taylor Swift is an American singer-songwriter who was born on December 13, 1989, in Reading, Pennsylvania. She began her career as a country music artist and rose to fame with her __28__ album, "Taylor Swift," which was released in 2006. Since then, she has released several successful albums. Recently, she has been making headlines for breaking records once again. She has achieved a historic feat of claiming all top 10 spots on the Billboard's Hot 100 chart with songs from her latest album "Midnights." This has made her the first artist ever to __29__ this feat. She now holds the record for the most top 10 hits of any woman and is close to breaking the overall record. __30__ facing difficulties in her career, Swift has remained true to herself by writing or cowriting all her songs. She is known for her __31__ songwriting style, which often draws inspiration from her personal experiences and relationships. Her emotional openness has given her millions of fans an intimate look into her life.

Swift's former label owned her __32__ recordings and refused to sell them to her for a fair price, which has caused her some setbacks. However, she owns the rights to the compositions and has started rerecording her early albums to regain ownership. While facing self-doubt and setbacks, Swift is not letting fear stop her from continuing her success.

Swift's former label owned her ＿＿＿＿ recordings and refused to sell them to her for a fair price, which has caused her some setbacks.$r$, $r$[]$r$::jsonb, $r$["original"]$r$::jsonb, $r$正確答案：original。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["original"]}], "wordBank": ["(A) debut", "(B) recognize", "(C) despite", "(D) original", "(E) accomplish", "(AB) narrative"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$682072cb61ae3386a45585f8f1129d807c1d6887ca3bd5d6a11c9309b6759602$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$682072cb61ae3386a45585f8f1129d807c1d6887ca3bd5d6a11c9309b6759602$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-37 題】
In March, people all over the world eagerly anticipate the Academy Awards ceremony, which celebrates the best in film. The Oscars have been awarded for 94 consecutive years, making it the __33__ entertainment awards ceremony. The first ceremony was held in 1929 and lasted only 15 minutes. __34__ it is unclear why the awards are called "the Oscars," every winner receives a golden statuette called the Academy Award of Merit.

Walt Disney holds the __35__ for the most Oscars, having won 26 of them. Each Oscar statuette is made of solid bronze and plated in 24-karat gold, and weighs almost four kilograms. Although the Oscar is worth about $1,000 if melted down, a legal clause from the 1950s __36__ winners from selling their awards for more than one dollar. Although the televised Oscar ceremony is accessible to anyone, only Hollywood's elite are privileged to attend the event in person, which is regarded as a forgettable experience. On this night, hundreds of stars gather, offering a __37__ into what it would be like to be among the most celebrated individuals in the entertainment industry.

The Oscars have been awarded for 94 consecutive years, making it the ＿＿＿＿ entertainment awards ceremony.$r$, $r$[]$r$::jsonb, $r$["longest-running"]$r$::jsonb, $r$正確答案：longest-running。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["longest-running"]}], "wordBank": ["(A) record", "(B) prohibits", "(C) while", "(D) once-in-a-lifetime", "(E) glimpse", "(AB) longest-running"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$33b5c45217b7da7da4ac51616f269ca6a330ff9410e1015ae59052269b15858f$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$33b5c45217b7da7da4ac51616f269ca6a330ff9410e1015ae59052269b15858f$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-37 題】
In March, people all over the world eagerly anticipate the Academy Awards ceremony, which celebrates the best in film. The Oscars have been awarded for 94 consecutive years, making it the __33__ entertainment awards ceremony. The first ceremony was held in 1929 and lasted only 15 minutes. __34__ it is unclear why the awards are called "the Oscars," every winner receives a golden statuette called the Academy Award of Merit.

Walt Disney holds the __35__ for the most Oscars, having won 26 of them. Each Oscar statuette is made of solid bronze and plated in 24-karat gold, and weighs almost four kilograms. Although the Oscar is worth about $1,000 if melted down, a legal clause from the 1950s __36__ winners from selling their awards for more than one dollar. Although the televised Oscar ceremony is accessible to anyone, only Hollywood's elite are privileged to attend the event in person, which is regarded as a forgettable experience. On this night, hundreds of stars gather, offering a __37__ into what it would be like to be among the most celebrated individuals in the entertainment industry.

＿＿＿＿ it is unclear why the awards are called "the Oscars," every winner receives a golden statuette called the Academy Award of Merit.$r$, $r$[]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：while。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["while"]}], "wordBank": ["(A) record", "(B) prohibits", "(C) while", "(D) once-in-a-lifetime", "(E) glimpse", "(AB) longest-running"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$54d60005ee15fae26e34030756c35d05d646d551859d4ba1a927ada620c59562$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$54d60005ee15fae26e34030756c35d05d646d551859d4ba1a927ada620c59562$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-37 題】
In March, people all over the world eagerly anticipate the Academy Awards ceremony, which celebrates the best in film. The Oscars have been awarded for 94 consecutive years, making it the __33__ entertainment awards ceremony. The first ceremony was held in 1929 and lasted only 15 minutes. __34__ it is unclear why the awards are called "the Oscars," every winner receives a golden statuette called the Academy Award of Merit.

Walt Disney holds the __35__ for the most Oscars, having won 26 of them. Each Oscar statuette is made of solid bronze and plated in 24-karat gold, and weighs almost four kilograms. Although the Oscar is worth about $1,000 if melted down, a legal clause from the 1950s __36__ winners from selling their awards for more than one dollar. Although the televised Oscar ceremony is accessible to anyone, only Hollywood's elite are privileged to attend the event in person, which is regarded as a forgettable experience. On this night, hundreds of stars gather, offering a __37__ into what it would be like to be among the most celebrated individuals in the entertainment industry.

Walt Disney holds the ＿＿＿＿ for the most Oscars, having won 26 of them.$r$, $r$[]$r$::jsonb, $r$["record"]$r$::jsonb, $r$正確答案：record。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["record"]}], "wordBank": ["(A) record", "(B) prohibits", "(C) while", "(D) once-in-a-lifetime", "(E) glimpse", "(AB) longest-running"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$a0327354e767c648c3111cd5255ffc64f89fdd4778e9fc96d74bae14564339f9$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a0327354e767c648c3111cd5255ffc64f89fdd4778e9fc96d74bae14564339f9$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-37 題】
In March, people all over the world eagerly anticipate the Academy Awards ceremony, which celebrates the best in film. The Oscars have been awarded for 94 consecutive years, making it the __33__ entertainment awards ceremony. The first ceremony was held in 1929 and lasted only 15 minutes. __34__ it is unclear why the awards are called "the Oscars," every winner receives a golden statuette called the Academy Award of Merit.

Walt Disney holds the __35__ for the most Oscars, having won 26 of them. Each Oscar statuette is made of solid bronze and plated in 24-karat gold, and weighs almost four kilograms. Although the Oscar is worth about $1,000 if melted down, a legal clause from the 1950s __36__ winners from selling their awards for more than one dollar. Although the televised Oscar ceremony is accessible to anyone, only Hollywood's elite are privileged to attend the event in person, which is regarded as a forgettable experience. On this night, hundreds of stars gather, offering a __37__ into what it would be like to be among the most celebrated individuals in the entertainment industry.

Although the Oscar is worth about $1,000 if melted down, a legal clause from the 1950s ＿＿＿＿ winners from selling their awards for more than one dollar.$r$, $r$[]$r$::jsonb, $r$["prohibits"]$r$::jsonb, $r$正確答案：prohibits。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["prohibits"]}], "wordBank": ["(A) record", "(B) prohibits", "(C) while", "(D) once-in-a-lifetime", "(E) glimpse", "(AB) longest-running"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$3ad435c6d4f48b5256c3859df9fe4b45f29c9fc745e28274ad5a713ee83736ed$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3ad435c6d4f48b5256c3859df9fe4b45f29c9fc745e28274ad5a713ee83736ed$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-37 題】
In March, people all over the world eagerly anticipate the Academy Awards ceremony, which celebrates the best in film. The Oscars have been awarded for 94 consecutive years, making it the __33__ entertainment awards ceremony. The first ceremony was held in 1929 and lasted only 15 minutes. __34__ it is unclear why the awards are called "the Oscars," every winner receives a golden statuette called the Academy Award of Merit.

Walt Disney holds the __35__ for the most Oscars, having won 26 of them. Each Oscar statuette is made of solid bronze and plated in 24-karat gold, and weighs almost four kilograms. Although the Oscar is worth about $1,000 if melted down, a legal clause from the 1950s __36__ winners from selling their awards for more than one dollar. Although the televised Oscar ceremony is accessible to anyone, only Hollywood's elite are privileged to attend the event in person, which is regarded as a forgettable experience. On this night, hundreds of stars gather, offering a __37__ into what it would be like to be among the most celebrated individuals in the entertainment industry.

On this night, hundreds of stars gather, offering a ＿＿＿＿ into what it would be like to be among the most celebrated individuals in the entertainment industry.$r$, $r$[]$r$::jsonb, $r$["glimpse"]$r$::jsonb, $r$正確答案：glimpse。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["glimpse"]}], "wordBank": ["(A) record", "(B) prohibits", "(C) while", "(D) once-in-a-lifetime", "(E) glimpse", "(AB) longest-running"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$cb2c12c315eef591cdd436ddeb96964bc53f081b5d6b10d11772fe76f9875074$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb2c12c315eef591cdd436ddeb96964bc53f081b5d6b10d11772fe76f9875074$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 38-42 題】
Protests against climate change have become increasingly disruptive, with activists __38__ attention-grabbing movements, such as throwing soup at a Van Gogh painting, gluing their hands to famous paintings, and pouring milk out in grocery stores. These activists believe that more extreme actions are necessary since previous, less shocking protests have failed to achieve their goals. They hope that by going __39__, videos of these stunts will raise awareness of the importance of stopping climate change.

However, not everyone agrees with this approach. Some critics argue that while they __40__ the urgency of addressing climate change, such protests are too extreme and ineffective. They suggest that real change can only be achieved __41__ systemic changes within the existing political system, rather than through disruptive tactics.

It is unclear whether such protests will have a lasting effect on public __42__ of climate change or whether they will quickly become mundane and lose their impact. In any case, the jury is still out on whether these extreme strategies will cause the necessary change.

Protests against climate change have become increasingly disruptive, with activists ＿＿＿＿ attention-grabbing movements, such as throwing soup at a Van Gogh painting, gluing their hands to famous paintings, and pouring milk out in grocery stores.$r$, $r$[]$r$::jsonb, $r$["engaging in"]$r$::jsonb, $r$正確答案：engaging in。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["engaging in"]}], "wordBank": ["(A) viral", "(B) perceptions", "(C) engaging in", "(D) recognize", "(E) through", "(AB) wrong"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$d48243987a264de3c3b6e7c945eeb416d4a2eea9f593e6cc4f8f39054426e0d5$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d48243987a264de3c3b6e7c945eeb416d4a2eea9f593e6cc4f8f39054426e0d5$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 38-42 題】
Protests against climate change have become increasingly disruptive, with activists __38__ attention-grabbing movements, such as throwing soup at a Van Gogh painting, gluing their hands to famous paintings, and pouring milk out in grocery stores. These activists believe that more extreme actions are necessary since previous, less shocking protests have failed to achieve their goals. They hope that by going __39__, videos of these stunts will raise awareness of the importance of stopping climate change.

However, not everyone agrees with this approach. Some critics argue that while they __40__ the urgency of addressing climate change, such protests are too extreme and ineffective. They suggest that real change can only be achieved __41__ systemic changes within the existing political system, rather than through disruptive tactics.

It is unclear whether such protests will have a lasting effect on public __42__ of climate change or whether they will quickly become mundane and lose their impact. In any case, the jury is still out on whether these extreme strategies will cause the necessary change.

They hope that by going ＿＿＿＿, videos of these stunts will raise awareness of the importance of stopping climate change.$r$, $r$[]$r$::jsonb, $r$["viral"]$r$::jsonb, $r$正確答案：viral。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["viral"]}], "wordBank": ["(A) viral", "(B) perceptions", "(C) engaging in", "(D) recognize", "(E) through", "(AB) wrong"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$fb26a6be5297561499d2ec69a52db364abd4504276b1cb76b3d4b5cc3b5cbc54$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fb26a6be5297561499d2ec69a52db364abd4504276b1cb76b3d4b5cc3b5cbc54$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 38-42 題】
Protests against climate change have become increasingly disruptive, with activists __38__ attention-grabbing movements, such as throwing soup at a Van Gogh painting, gluing their hands to famous paintings, and pouring milk out in grocery stores. These activists believe that more extreme actions are necessary since previous, less shocking protests have failed to achieve their goals. They hope that by going __39__, videos of these stunts will raise awareness of the importance of stopping climate change.

However, not everyone agrees with this approach. Some critics argue that while they __40__ the urgency of addressing climate change, such protests are too extreme and ineffective. They suggest that real change can only be achieved __41__ systemic changes within the existing political system, rather than through disruptive tactics.

It is unclear whether such protests will have a lasting effect on public __42__ of climate change or whether they will quickly become mundane and lose their impact. In any case, the jury is still out on whether these extreme strategies will cause the necessary change.

Some critics argue that while they ＿＿＿＿ the urgency of addressing climate change, such protests are too extreme and ineffective.$r$, $r$[]$r$::jsonb, $r$["recognize"]$r$::jsonb, $r$正確答案：recognize。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["recognize"]}], "wordBank": ["(A) viral", "(B) perceptions", "(C) engaging in", "(D) recognize", "(E) through", "(AB) wrong"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$6807590050d98e9611d95d802fa3f1f8416192329582e0899bb5a985f12fb7d2$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6807590050d98e9611d95d802fa3f1f8416192329582e0899bb5a985f12fb7d2$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 38-42 題】
Protests against climate change have become increasingly disruptive, with activists __38__ attention-grabbing movements, such as throwing soup at a Van Gogh painting, gluing their hands to famous paintings, and pouring milk out in grocery stores. These activists believe that more extreme actions are necessary since previous, less shocking protests have failed to achieve their goals. They hope that by going __39__, videos of these stunts will raise awareness of the importance of stopping climate change.

However, not everyone agrees with this approach. Some critics argue that while they __40__ the urgency of addressing climate change, such protests are too extreme and ineffective. They suggest that real change can only be achieved __41__ systemic changes within the existing political system, rather than through disruptive tactics.

It is unclear whether such protests will have a lasting effect on public __42__ of climate change or whether they will quickly become mundane and lose their impact. In any case, the jury is still out on whether these extreme strategies will cause the necessary change.

They suggest that real change can only be achieved ＿＿＿＿ systemic changes within the existing political system, rather than through disruptive tactics.$r$, $r$[]$r$::jsonb, $r$["through"]$r$::jsonb, $r$正確答案：through。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["through"]}], "wordBank": ["(A) viral", "(B) perceptions", "(C) engaging in", "(D) recognize", "(E) through", "(AB) wrong"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$0ea7b0f322ce1c8059314cb1ae836b8358c092c21607b0b1b0c9412f870d9cb6$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0ea7b0f322ce1c8059314cb1ae836b8358c092c21607b0b1b0c9412f870d9cb6$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 38-42 題】
Protests against climate change have become increasingly disruptive, with activists __38__ attention-grabbing movements, such as throwing soup at a Van Gogh painting, gluing their hands to famous paintings, and pouring milk out in grocery stores. These activists believe that more extreme actions are necessary since previous, less shocking protests have failed to achieve their goals. They hope that by going __39__, videos of these stunts will raise awareness of the importance of stopping climate change.

However, not everyone agrees with this approach. Some critics argue that while they __40__ the urgency of addressing climate change, such protests are too extreme and ineffective. They suggest that real change can only be achieved __41__ systemic changes within the existing political system, rather than through disruptive tactics.

It is unclear whether such protests will have a lasting effect on public __42__ of climate change or whether they will quickly become mundane and lose their impact. In any case, the jury is still out on whether these extreme strategies will cause the necessary change.

It is unclear whether such protests will have a lasting effect on public ＿＿＿＿ of climate change or whether they will quickly become mundane and lose their impact.$r$, $r$[]$r$::jsonb, $r$["perceptions"]$r$::jsonb, $r$正確答案：perceptions。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["perceptions"]}], "wordBank": ["(A) viral", "(B) perceptions", "(C) engaging in", "(D) recognize", "(E) through", "(AB) wrong"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$b8b4378bd18834b5a47b61cc6092d1168fed6b501764dd6baba694bb47e3c79e$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b8b4378bd18834b5a47b61cc6092d1168fed6b501764dd6baba694bb47e3c79e$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The sight of newly constructed apartments ______ in the earthquakes that hit Turkey has sparked anger.$r$, $r$["mounting", "requiring", "collapsing", "commanding"]$r$::jsonb, $r$["collapsing"]$r$::jsonb, $r$正確答案：(C)collapsing。$r$, $r${"paperNumber": 43, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$6e55087db37874d7182c7ea263d9660137dc8b229586d8da1125f8be9bcaf085$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6e55087db37874d7182c7ea263d9660137dc8b229586d8da1125f8be9bcaf085$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The police are keeping the suspect under tight ______.$r$, $r$["combination", "observation", "information", "preservation"]$r$::jsonb, $r$["observation"]$r$::jsonb, $r$正確答案：(B)observation。$r$, $r${"paperNumber": 44, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$0e10508f2c75b9204e3ddd4dfd2e219d6d16e29eee4d2819820b9a68b77bee59$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0e10508f2c75b9204e3ddd4dfd2e219d6d16e29eee4d2819820b9a68b77bee59$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In the novel, the doctor wanted to make a ______ with the Devil to gain a special power.$r$, $r$["promotion", "bargain", "dessert", "coupon"]$r$::jsonb, $r$["bargain"]$r$::jsonb, $r$正確答案：(B)bargain。$r$, $r${"paperNumber": 45, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$07635bae68bb9f825c3910365f0236a58f2a5e5f3a181397e55a7ccf357043ce$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07635bae68bb9f825c3910365f0236a58f2a5e5f3a181397e55a7ccf357043ce$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Rampant cheating at an examination in the school left a section of students ______.$r$, $r$["frustrated", "brilliant", "determined", "amused"]$r$::jsonb, $r$["frustrated"]$r$::jsonb, $r$正確答案：(A)frustrated。$r$, $r${"paperNumber": 46, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$451e8e6ac19248dbf24d613d83f88b4fa52b1898c59524eabb41370cca609839$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$451e8e6ac19248dbf24d613d83f88b4fa52b1898c59524eabb41370cca609839$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The two countries will ______ joint military drill to strengthen defense of remote islands.$r$, $r$["grill", "assign", "conduct", "obtain"]$r$::jsonb, $r$["conduct"]$r$::jsonb, $r$正確答案：(C)conduct。$r$, $r${"paperNumber": 47, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$500aaddbb602af5b249d56b1d946afbfb15981268c6f86f87f681035a27b9654$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$500aaddbb602af5b249d56b1d946afbfb15981268c6f86f87f681035a27b9654$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Limiting students' use of digital ______ may sound like a good solution to forcing them to concentrate in class, but it would be like putting a Band-Aid on a gaping wound.$r$, $r$["devices", "infants", "categories", "chores"]$r$::jsonb, $r$["devices"]$r$::jsonb, $r$正確答案：(A)devices。$r$, $r${"paperNumber": 48, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$373f21e2890632a3edf926607f96e703f30b61435c50927d0be0cb657acdc204$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$373f21e2890632a3edf926607f96e703f30b61435c50927d0be0cb657acdc204$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Heumann has been called the "mother of the disability rights movement" for she is a lifelong ______ on behalf of disabled people through protests and legal action.$r$, $r$["nutrient", "advocate", "venue", "aquarium"]$r$::jsonb, $r$["advocate"]$r$::jsonb, $r$正確答案：(B)advocate。$r$, $r${"paperNumber": 49, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$955c54448c1d3890e033ec6a5b7d8ebf93f20bda7b02d565075474e5e26fe60c$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$955c54448c1d3890e033ec6a5b7d8ebf93f20bda7b02d565075474e5e26fe60c$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Whether you're looking for beautiful beaches or world-class theme parks, LA is the ______ summer getaway.$r$, $r$["massive", "tragic", "concrete", "ultimate"]$r$::jsonb, $r$["ultimate"]$r$::jsonb, $r$正確答案：(D)ultimate。$r$, $r${"paperNumber": 50, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$10c77e51f8dd00c69a5b7a3d3747421625e40d295c91b2e0cd2036a5d165a073$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$10c77e51f8dd00c69a5b7a3d3747421625e40d295c91b2e0cd2036a5d165a073$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$With all the birds on the floor area or in ______, controlling the feces is extremely hard and can lead to the spread of diseases.$r$, $r$["requirements", "telescopes", "perches", "installation"]$r$::jsonb, $r$["perches"]$r$::jsonb, $r$正確答案：(C)perches。$r$, $r${"paperNumber": 51, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$930bf4bf594e28a13446dbed5d54075094e64b0a8ba718e1cd932ca612445c8c$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$930bf4bf594e28a13446dbed5d54075094e64b0a8ba718e1cd932ca612445c8c$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The sales forecast is predicated on the ______ that the economy will grow by four percent this year.$r$, $r$["assumption", "behavior", "chemistry", "status"]$r$::jsonb, $r$["assumption"]$r$::jsonb, $r$正確答案：(A)assumption。$r$, $r${"paperNumber": 52, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$d6b9316172da0e6c6ff1d7eb56bb80a5e7de591e2d2407eca17a3456457faf65$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d6b9316172da0e6c6ff1d7eb56bb80a5e7de591e2d2407eca17a3456457faf65$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$If you failed in this ______ world, it was due to a lack of character, not circumstances.$r$, $r$["slight", "delicate", "widespread", "prosperous"]$r$::jsonb, $r$["prosperous"]$r$::jsonb, $r$正確答案：(D)prosperous。$r$, $r${"paperNumber": 53, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$4e8da5112747747d198db4901c43a76ad77ac9a94cf6cf8ff0d3ba260cbfad1f$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e8da5112747747d198db4901c43a76ad77ac9a94cf6cf8ff0d3ba260cbfad1f$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The purpose of this paper is to provide a theoretical framework for adequate assessment ______ to testing foreign language vocabulary.$r$, $r$["donation", "procedures", "allergies", "circulation"]$r$::jsonb, $r$["procedures"]$r$::jsonb, $r$正確答案：(B)procedures。$r$, $r${"paperNumber": 54, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$959da9b6d970331a9123c40c9c76ae66080dbd432f1bd20fbde793f099e58d66$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$959da9b6d970331a9123c40c9c76ae66080dbd432f1bd20fbde793f099e58d66$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Mont Blanc has a ______ snow cap.$r$, $r$["potential", "alternative", "deadly", "permanent"]$r$::jsonb, $r$["permanent"]$r$::jsonb, $r$正確答案：(D)permanent。$r$, $r${"paperNumber": 55, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$5126b0bc0e8584d34a60450d524beff5a8979a30d61238117e4535a25ac3037a$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5126b0bc0e8584d34a60450d524beff5a8979a30d61238117e4535a25ac3037a$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In fact, elderly migrants appear to be much more ______ to poverty than elderly citizens in several countries.$r$, $r$["fantastic", "vulnerable", "royal", "aggressive"]$r$::jsonb, $r$["vulnerable"]$r$::jsonb, $r$正確答案：(B)vulnerable。$r$, $r${"paperNumber": 56, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$4b944b0f5d75500a5afcf67b85fff49ed9bc1be9c6bb1d950d84044f4e7e24e0$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4b944b0f5d75500a5afcf67b85fff49ed9bc1be9c6bb1d950d84044f4e7e24e0$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$We can see apparently how unremarkable the book is although it is very popular among teenagers.$r$, $r$["secure", "worthwhile", "unremarkable", "iconic"]$r$::jsonb, $r$["unremarkable"]$r$::jsonb, $r$正確答案：(C)unremarkable。$r$, $r${"paperNumber": 57, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2"}$r$::jsonb, $r$47da3e5d8ee785532e8a2f56a7d6f1a0f4de6e7ff3b9c7eca3e7d5b60bdeb3f4$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$47da3e5d8ee785532e8a2f56a7d6f1a0f4de6e7ff3b9c7eca3e7d5b60bdeb3f4$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-61 題】
The United Nations released a report last year revealing that the demand for sand, a vital component of modern life, has increased to around 50 billion metric tons per year, which is three times the amount used just two decades ago. The majority of sand is used in construction, including the production of concrete and asphalt used to build towns and cities, as well as land reclamation projects along coasts. Additionally, __58__.

However, this high demand for sand is causing environmental damage, as we are depleting our rivers and lakes to meet the demand. While sourcing sand from deserts may seem like a solution, desert sand is not suitable for most purposes due to its smooth texture. Therefore, __59__, such as ash from burning trash, shredded tires, waste plastic, and crushed concrete from torn-down buildings.

Dr. John Orr from Cambridge University has researched the use of plastic in concrete and found that up to 10% of the sand content in concrete can be replaced with plastic without affecting the final product's strength or durability. __60__. In India, where 15,000 metric tons of plastic are thrown away each day, repurposing this waste could save approximately 820 million metric tons of sand annually.

__61__, they cannot meet the predicted increase in demand in the future. Therefore, entirely new approaches are necessary, including designing buildings that require less concrete and refurbishing old structures rather than building new ones. Experts agree that a less resource-intensive lifestyle is necessary for a sustainable future for all.

Additionally, __58__.$r$, $r$["this approach is not only cost-effective but also removes unwanted plastic from circulation", "a number of experts predict there would be artificial sand in the future", "sand is used in the manufacturing of electronic devices, glass, and other products.", "while alternative materials can slow the consumption of sand", "researchers are exploring alternative materials to use in concrete"]$r$::jsonb, $r$["sand is used in the manufacturing of electronic devices, glass, and other products."]$r$::jsonb, $r$正確答案：(C)sand is used in the manufacturing of electronic devices, glass, and other products.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "58-61"}$r$::jsonb, $r$275cb89bc1df13e74163d5f7b00b6c3eb3f714bca22f7a2f2ccc8490b611c6ff$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$275cb89bc1df13e74163d5f7b00b6c3eb3f714bca22f7a2f2ccc8490b611c6ff$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-61 題】
The United Nations released a report last year revealing that the demand for sand, a vital component of modern life, has increased to around 50 billion metric tons per year, which is three times the amount used just two decades ago. The majority of sand is used in construction, including the production of concrete and asphalt used to build towns and cities, as well as land reclamation projects along coasts. Additionally, __58__.

However, this high demand for sand is causing environmental damage, as we are depleting our rivers and lakes to meet the demand. While sourcing sand from deserts may seem like a solution, desert sand is not suitable for most purposes due to its smooth texture. Therefore, __59__, such as ash from burning trash, shredded tires, waste plastic, and crushed concrete from torn-down buildings.

Dr. John Orr from Cambridge University has researched the use of plastic in concrete and found that up to 10% of the sand content in concrete can be replaced with plastic without affecting the final product's strength or durability. __60__. In India, where 15,000 metric tons of plastic are thrown away each day, repurposing this waste could save approximately 820 million metric tons of sand annually.

__61__, they cannot meet the predicted increase in demand in the future. Therefore, entirely new approaches are necessary, including designing buildings that require less concrete and refurbishing old structures rather than building new ones. Experts agree that a less resource-intensive lifestyle is necessary for a sustainable future for all.

Therefore, __59__, such as ash from burning trash, shredded tires, waste plastic, and crushed concrete from torn-down buildings.$r$, $r$["this approach is not only cost-effective but also removes unwanted plastic from circulation", "a number of experts predict there would be artificial sand in the future", "sand is used in the manufacturing of electronic devices, glass, and other products.", "while alternative materials can slow the consumption of sand", "researchers are exploring alternative materials to use in concrete"]$r$::jsonb, $r$["researchers are exploring alternative materials to use in concrete"]$r$::jsonb, $r$正確答案：(E)researchers are exploring alternative materials to use in concrete。$r$, $r${"paperNumber": 59, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "58-61"}$r$::jsonb, $r$07e82e5b76597ce41202fe78c85acded964431c913e217ed9676b2952465f841$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07e82e5b76597ce41202fe78c85acded964431c913e217ed9676b2952465f841$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-61 題】
The United Nations released a report last year revealing that the demand for sand, a vital component of modern life, has increased to around 50 billion metric tons per year, which is three times the amount used just two decades ago. The majority of sand is used in construction, including the production of concrete and asphalt used to build towns and cities, as well as land reclamation projects along coasts. Additionally, __58__.

However, this high demand for sand is causing environmental damage, as we are depleting our rivers and lakes to meet the demand. While sourcing sand from deserts may seem like a solution, desert sand is not suitable for most purposes due to its smooth texture. Therefore, __59__, such as ash from burning trash, shredded tires, waste plastic, and crushed concrete from torn-down buildings.

Dr. John Orr from Cambridge University has researched the use of plastic in concrete and found that up to 10% of the sand content in concrete can be replaced with plastic without affecting the final product's strength or durability. __60__. In India, where 15,000 metric tons of plastic are thrown away each day, repurposing this waste could save approximately 820 million metric tons of sand annually.

__61__, they cannot meet the predicted increase in demand in the future. Therefore, entirely new approaches are necessary, including designing buildings that require less concrete and refurbishing old structures rather than building new ones. Experts agree that a less resource-intensive lifestyle is necessary for a sustainable future for all.

__60__.$r$, $r$["this approach is not only cost-effective but also removes unwanted plastic from circulation", "a number of experts predict there would be artificial sand in the future", "sand is used in the manufacturing of electronic devices, glass, and other products.", "while alternative materials can slow the consumption of sand", "researchers are exploring alternative materials to use in concrete"]$r$::jsonb, $r$["this approach is not only cost-effective but also removes unwanted plastic from circulation"]$r$::jsonb, $r$正確答案：(A)this approach is not only cost-effective but also removes unwanted plastic from circulation。$r$, $r${"paperNumber": 60, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "58-61"}$r$::jsonb, $r$77d2fd45934c0688a9b0ede666c283b886508f69ec86ff007277d5559013c937$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$77d2fd45934c0688a9b0ede666c283b886508f69ec86ff007277d5559013c937$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-61 題】
The United Nations released a report last year revealing that the demand for sand, a vital component of modern life, has increased to around 50 billion metric tons per year, which is three times the amount used just two decades ago. The majority of sand is used in construction, including the production of concrete and asphalt used to build towns and cities, as well as land reclamation projects along coasts. Additionally, __58__.

However, this high demand for sand is causing environmental damage, as we are depleting our rivers and lakes to meet the demand. While sourcing sand from deserts may seem like a solution, desert sand is not suitable for most purposes due to its smooth texture. Therefore, __59__, such as ash from burning trash, shredded tires, waste plastic, and crushed concrete from torn-down buildings.

Dr. John Orr from Cambridge University has researched the use of plastic in concrete and found that up to 10% of the sand content in concrete can be replaced with plastic without affecting the final product's strength or durability. __60__. In India, where 15,000 metric tons of plastic are thrown away each day, repurposing this waste could save approximately 820 million metric tons of sand annually.

__61__, they cannot meet the predicted increase in demand in the future. Therefore, entirely new approaches are necessary, including designing buildings that require less concrete and refurbishing old structures rather than building new ones. Experts agree that a less resource-intensive lifestyle is necessary for a sustainable future for all.

__61__, they cannot meet the predicted increase in demand in the future.$r$, $r$["this approach is not only cost-effective but also removes unwanted plastic from circulation", "a number of experts predict there would be artificial sand in the future", "sand is used in the manufacturing of electronic devices, glass, and other products.", "while alternative materials can slow the consumption of sand", "researchers are exploring alternative materials to use in concrete"]$r$::jsonb, $r$["while alternative materials can slow the consumption of sand"]$r$::jsonb, $r$正確答案：(D)while alternative materials can slow the consumption of sand。$r$, $r${"paperNumber": 61, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "58-61"}$r$::jsonb, $r$8029d6684f70104db735009ef7e5109a23951d5be25fa7afc291b433649e5469$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8029d6684f70104db735009ef7e5109a23951d5be25fa7afc291b433649e5469$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 62-64 題】
The war between Ukraine and Russia is a complex and multifaceted conflict with roots in historical, political, economic, and cultural factors. The origins of the conflict can be traced back to the collapse of the Soviet Union in 1991, which led to the emergence of Ukraine as an independent state.

One of the main causes of the conflict is the question of Ukraine's orientation towards the West or Russia. While some Ukrainians favor closer ties with Europe and the West, others prefer a closer relationship with Russia. This divide has been amplified by geopolitical competition between Russia and the West, particularly the European Union and NATO, over influence in the region.

Another factor is the status of Ukraine's Russian-speaking minority. About one-third of Ukraine's population speaks Russian as their first language, and many of them live in the eastern regions of Ukraine, which are close to the Russian border. Russian officials have claimed to be protecting the rights of Russian-speaking Ukrainians, while Ukrainian officials accuse Russia of using this as a pretext to annex Crimea and support separatist movements in eastern Ukraine.

The annexation of Crimea by Russia in 2014 was a significant trigger for the current conflict. After a popular uprising overthrew Ukraine's pro-Russian President, Russia seized Crimea from Ukraine, citing the need to protect ethnic Russians living there. This move was viewed as a violation of Ukraine's territorial integrity by the international community

Following the annexation of Crimea, Russian-backed separatists in eastern Ukraine launched a rebellion against the Ukrainian government. The separatists took control of several cities in the Donetsk and Luhansk regions and declared independence as the Donetsk People's Republic and Luhansk People's Republic. The Ukrainian government launched a military operation to retake the territory, which escalated into a full-scale war.

The conflict has also been fueled by economic factors. Ukraine has long been heavily dependent on Russian gas imports, which has given Russia significant leverage over Ukraine's economy. In addition, Russia has used its energy exports to pressure Ukraine on political issues, such as its orientation towards the West.

In conclusion, the conflict between the two countries, having caused thousands of deaths and displacement of civilians, continues to be a major challenge for the international community.

What triggered the current conflict between Ukraine and Russia?$r$, $r$["The annexation of Crimea by Russia", "Ukraine's orientation towards the West", "Ukraine's economic dependence on Russia", "The status of Ukraine's Russian-speaking minority"]$r$::jsonb, $r$["The annexation of Crimea by Russia"]$r$::jsonb, $r$正確答案：(A)The annexation of Crimea by Russia。$r$, $r${"paperNumber": 62, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "62-64"}$r$::jsonb, $r$9fae129412ab4561f84a2afcac2bfff2536cda028b3de1c5e985a2c1e9253f33$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9fae129412ab4561f84a2afcac2bfff2536cda028b3de1c5e985a2c1e9253f33$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 62-64 題】
The war between Ukraine and Russia is a complex and multifaceted conflict with roots in historical, political, economic, and cultural factors. The origins of the conflict can be traced back to the collapse of the Soviet Union in 1991, which led to the emergence of Ukraine as an independent state.

One of the main causes of the conflict is the question of Ukraine's orientation towards the West or Russia. While some Ukrainians favor closer ties with Europe and the West, others prefer a closer relationship with Russia. This divide has been amplified by geopolitical competition between Russia and the West, particularly the European Union and NATO, over influence in the region.

Another factor is the status of Ukraine's Russian-speaking minority. About one-third of Ukraine's population speaks Russian as their first language, and many of them live in the eastern regions of Ukraine, which are close to the Russian border. Russian officials have claimed to be protecting the rights of Russian-speaking Ukrainians, while Ukrainian officials accuse Russia of using this as a pretext to annex Crimea and support separatist movements in eastern Ukraine.

The annexation of Crimea by Russia in 2014 was a significant trigger for the current conflict. After a popular uprising overthrew Ukraine's pro-Russian President, Russia seized Crimea from Ukraine, citing the need to protect ethnic Russians living there. This move was viewed as a violation of Ukraine's territorial integrity by the international community

Following the annexation of Crimea, Russian-backed separatists in eastern Ukraine launched a rebellion against the Ukrainian government. The separatists took control of several cities in the Donetsk and Luhansk regions and declared independence as the Donetsk People's Republic and Luhansk People's Republic. The Ukrainian government launched a military operation to retake the territory, which escalated into a full-scale war.

The conflict has also been fueled by economic factors. Ukraine has long been heavily dependent on Russian gas imports, which has given Russia significant leverage over Ukraine's economy. In addition, Russia has used its energy exports to pressure Ukraine on political issues, such as its orientation towards the West.

In conclusion, the conflict between the two countries, having caused thousands of deaths and displacement of civilians, continues to be a major challenge for the international community.

What has given Russia significant leverage over Ukraine's economy?$r$, $r$["Ukraine's political divisions", "Ukraine's relationship with the European Union", "Ukraine's dependence on Russian gas imports", "Ukraine's cultural factors"]$r$::jsonb, $r$["Ukraine's dependence on Russian gas imports"]$r$::jsonb, $r$正確答案：(C)Ukraine's dependence on Russian gas imports。$r$, $r${"paperNumber": 63, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "62-64"}$r$::jsonb, $r$de364499a848576c1946118642663deb58a28ca59ab2b6076b97337899f2795c$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de364499a848576c1946118642663deb58a28ca59ab2b6076b97337899f2795c$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 62-64 題】
The war between Ukraine and Russia is a complex and multifaceted conflict with roots in historical, political, economic, and cultural factors. The origins of the conflict can be traced back to the collapse of the Soviet Union in 1991, which led to the emergence of Ukraine as an independent state.

One of the main causes of the conflict is the question of Ukraine's orientation towards the West or Russia. While some Ukrainians favor closer ties with Europe and the West, others prefer a closer relationship with Russia. This divide has been amplified by geopolitical competition between Russia and the West, particularly the European Union and NATO, over influence in the region.

Another factor is the status of Ukraine's Russian-speaking minority. About one-third of Ukraine's population speaks Russian as their first language, and many of them live in the eastern regions of Ukraine, which are close to the Russian border. Russian officials have claimed to be protecting the rights of Russian-speaking Ukrainians, while Ukrainian officials accuse Russia of using this as a pretext to annex Crimea and support separatist movements in eastern Ukraine.

The annexation of Crimea by Russia in 2014 was a significant trigger for the current conflict. After a popular uprising overthrew Ukraine's pro-Russian President, Russia seized Crimea from Ukraine, citing the need to protect ethnic Russians living there. This move was viewed as a violation of Ukraine's territorial integrity by the international community

Following the annexation of Crimea, Russian-backed separatists in eastern Ukraine launched a rebellion against the Ukrainian government. The separatists took control of several cities in the Donetsk and Luhansk regions and declared independence as the Donetsk People's Republic and Luhansk People's Republic. The Ukrainian government launched a military operation to retake the territory, which escalated into a full-scale war.

The conflict has also been fueled by economic factors. Ukraine has long been heavily dependent on Russian gas imports, which has given Russia significant leverage over Ukraine's economy. In addition, Russia has used its energy exports to pressure Ukraine on political issues, such as its orientation towards the West.

In conclusion, the conflict between the two countries, having caused thousands of deaths and displacement of civilians, continues to be a major challenge for the international community.

According to the passage, which of the following answer is NOT the cause of the conflict between Ukraine and Russia?$r$, $r$["Ukraine's preference for Western partnerships", "The situation of the minority in Ukraine who speaks Russian as their first language", "An uprising against the government of Ukraine initiated by Russian-supported insurgents in eastern Ukraine.", "The corruption of the government led by Ukraine's pro-Russian President"]$r$::jsonb, $r$["The corruption of the government led by Ukraine's pro-Russian President"]$r$::jsonb, $r$正確答案：(D)The corruption of the government led by Ukraine's pro-Russian President。$r$, $r${"paperNumber": 64, "paper": "明倫高中 111 學年度第 2 學期期中考二年級英文科試題卷", "source": "minglun-111-2", "group": "62-64"}$r$::jsonb, $r$d337db93bd3b3d4b620b4ae19e2af42c6cd539320fd27738e066c19d7a7af26b$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d337db93bd3b3d4b620b4ae19e2af42c6cd539320fd27738e066c19d7a7af26b$r$);

-- Q65 (VI mixed 1, fill, 2 blanks, 2 pts, image)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-66 題】
The chart presented illustrates how the earth's surface cover has evolved over the past 10,000 years since the end of the last ice age. Of the 14.9 billion hectares of land on earth, only 71% of it is habitable, with the remaining 29% consisting of barren land such as deserts or covered by ice and glaciers. Therefore, the focus is on how habitable land is utilized. The bar chart indicates that 10,000 years ago, 57% of the world's habitable land was forested, which equated to 6 billion hectares, but today only 4 billion hectares remain, signifying a loss of one-third of the world's forest cover, an area double the size of the United States.

During the first half of the period, which was until 5,000 years ago when the global population was small, and the rate of growth was sluggish, only 10% of the world's forest was lost. The low global population at that time meant there was minimal demand to clear forests for land to grow food or wood for energy. However, this changed in 1700 when the global population had grown more than ten-fold, to 603 million, and more land was required for agriculture. Although this expansion affected other land uses, such as wild grasslands and shrubbery, more than half of the world's habitable land remained forested.

The 20th century marks a turning point for deforestation, with half of total forest loss happening between 8,000 BC and 1900 and the other half occurring in just the last century. This highlights two critical points: deforestation is not a new problem, and small populations in the past were capable of causing significant forest loss. Also, it indicates how much deforestation has accelerated in the last century due to the expansion of land for agriculture. Despite the increasing demand for land due to the growing population, urban land only accounts for 1% of the global habitable land, with most of humanity's environmental footprint resulting from agricultural practices.

1. According to the passage, what is the main reason for deforestation in the 20th century? Answer: ＿＿＿＿ of ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：(A) Expansion；(B) land for agriculture (agricultural land)。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["Expansion"]}, {"hint": "", "points": 1, "answers": ["land for agriculture", "agricultural land"]}], "images": ["/english-1112-g2-q65-deforestation-chart.png"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$73b83ce95e65082c8ea95262cbfe65ac34f85926e227c7bc95fc0875da8b0677$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$73b83ce95e65082c8ea95262cbfe65ac34f85926e227c7bc95fc0875da8b0677$r$);

-- Q66 (VI mixed 2, multiple, pick 2 of 9, 2 pts, image)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 65-66 題】
The chart presented illustrates how the earth's surface cover has evolved over the past 10,000 years since the end of the last ice age. Of the 14.9 billion hectares of land on earth, only 71% of it is habitable, with the remaining 29% consisting of barren land such as deserts or covered by ice and glaciers. Therefore, the focus is on how habitable land is utilized. The bar chart indicates that 10,000 years ago, 57% of the world's habitable land was forested, which equated to 6 billion hectares, but today only 4 billion hectares remain, signifying a loss of one-third of the world's forest cover, an area double the size of the United States.

During the first half of the period, which was until 5,000 years ago when the global population was small, and the rate of growth was sluggish, only 10% of the world's forest was lost. The low global population at that time meant there was minimal demand to clear forests for land to grow food or wood for energy. However, this changed in 1700 when the global population had grown more than ten-fold, to 603 million, and more land was required for agriculture. Although this expansion affected other land uses, such as wild grasslands and shrubbery, more than half of the world's habitable land remained forested.

The 20th century marks a turning point for deforestation, with half of total forest loss happening between 8,000 BC and 1900 and the other half occurring in just the last century. This highlights two critical points: deforestation is not a new problem, and small populations in the past were capable of causing significant forest loss. Also, it indicates how much deforestation has accelerated in the last century due to the expansion of land for agriculture. Despite the increasing demand for land due to the growing population, urban land only accounts for 1% of the global habitable land, with most of humanity's environmental footprint resulting from agricultural practices.

2. Which two statements are not the correct key points of the passage?$r$, $r$["The chart shows how the earth's surface cover has changed over the past 10,000 years.", "Only 71% of the earth's land is habitable, with the rest being forests.", "10,000 years ago, 57% of the world's habitable land was forested, but in 2018 only 4 billion hectares remain, signifying a loss of one-third of the world's forest cover.", "During the first half of the period, which was until 5,000 years ago, only 10% of the world's forest was lost.", "This changed in 1700 when the global population had grown to 603 million, and more land was required for agriculture.", "The 20th century marks a turning point for deforestation, with half of total forest loss happening between 8,000 BC and 1900 and the other half occurring in just the last century.", "Deforestation is a new problem, which has caused the extinction of many species.", "Deforestation has accelerated in the last century", "Urban land only accounts for 1% of the global habitable land, with most of humanity's environmental footprint resulting from agricultural practices."]$r$::jsonb, $r$["Only 71% of the earth's land is habitable, with the rest being forests.", "Deforestation is a new problem, which has caused the extinction of many species."]$r$::jsonb, $r$正確答案：(B)Only 71% of the earth's land is habitable, with the rest being forests.；(G)Deforestation is a new problem, which has caused the extinction of many species.。$r$, $r${"pickCount": 2, "images": ["/english-1112-g2-q65-deforestation-chart.png"], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$886a03379341e8555b73ec06f583a96c78b8ebcc8dd07badb66d28c8f920b19d$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$886a03379341e8555b73ec06f583a96c78b8ebcc8dd07badb66d28c8f920b19d$r$);

-- Q67 (VII Vocabulary 1, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The growing popularity of this smartphone advertisement could be a factor in its ＿＿＿＿ success since more and more young people are going to buy it.$r$, $r$[]$r$::jsonb, $r$["crucial"]$r$::jsonb, $r$正確答案：crucial。$r$, $r${"blanks": [{"hint": "c__l", "points": 1, "answers": ["crucial"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$c70f04c04ee66c15d3ab32837e305bd52bf40e5d451bd7093983833341d9c35f$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c70f04c04ee66c15d3ab32837e305bd52bf40e5d451bd7093983833341d9c35f$r$);

-- Q68 (VII Vocabulary 2, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When Sean saw a visually-impaired man falling over the cable, he ran over and came to his ＿＿＿＿ right away.$r$, $r$[]$r$::jsonb, $r$["assistance"]$r$::jsonb, $r$正確答案：assistance。$r$, $r${"blanks": [{"hint": "a__e", "points": 1, "answers": ["assistance"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$a253db4b960e06e65c39b1eff97f9b4054289a27691dce1f3ea078314fc0e90d$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a253db4b960e06e65c39b1eff97f9b4054289a27691dce1f3ea078314fc0e90d$r$);

-- Q69 (VII Vocabulary 3, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$A ＿＿＿＿ apology may include a sorry note and a way to make up for the wrongdoing.$r$, $r$[]$r$::jsonb, $r$["sincere"]$r$::jsonb, $r$正確答案：sincere。$r$, $r${"blanks": [{"hint": "s__e", "points": 1, "answers": ["sincere"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$7a9c0ae4cbaa21826658ae893b6213f1b0cedd89447638811482115589c123d7$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7a9c0ae4cbaa21826658ae893b6213f1b0cedd89447638811482115589c123d7$r$);

-- Q70 (VII Vocabulary 4, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The baseball fans ＿＿＿＿ their patriotism, waving flags and singing songs.$r$, $r$[]$r$::jsonb, $r$["indulged"]$r$::jsonb, $r$正確答案：indulged。$r$, $r${"blanks": [{"hint": "i__ged", "points": 1, "answers": ["indulged"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$6eb2989fa970ac154d65166de0ef4b32e57e9ec0cd02c513311b7df23c360f19$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6eb2989fa970ac154d65166de0ef4b32e57e9ec0cd02c513311b7df23c360f19$r$);

-- Q71 (VII Vocabulary 5, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Many campsites require ＿＿＿＿, especially during the summer holiday season.$r$, $r$[]$r$::jsonb, $r$["reservations"]$r$::jsonb, $r$正確答案：reservations。$r$, $r${"blanks": [{"hint": "r__ns", "points": 1, "answers": ["reservations"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$122ab7d4f52502d87446b2a65c8a310d77382edac9b13a19860fe3743593fda2$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$122ab7d4f52502d87446b2a65c8a310d77382edac9b13a19860fe3743593fda2$r$);

-- Q72 (VII Vocabulary 6, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Though the drug is known as a cure-all, it is not effective in treating this rare ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["disease"]$r$::jsonb, $r$正確答案：disease。$r$, $r${"blanks": [{"hint": "d__e", "points": 1, "answers": ["disease"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$e7ecc35a84619649d955e66174d3348a5773457f7fe6574c8c528a79af315c66$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e7ecc35a84619649d955e66174d3348a5773457f7fe6574c8c528a79af315c66$r$);

-- Q73 (VII Vocabulary 7, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ of your essay is good, but the final sentence is too long and complicated.$r$, $r$[]$r$::jsonb, $r$["conclusion"]$r$::jsonb, $r$正確答案：conclusion。$r$, $r${"blanks": [{"hint": "c__n", "points": 1, "answers": ["conclusion"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$be24b1aedb22648956e3c9de5f6540db6d52ddb62f5ce14952adecd47d2d156f$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$be24b1aedb22648956e3c9de5f6540db6d52ddb62f5ce14952adecd47d2d156f$r$);

-- Q74 (VII Vocabulary 8, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$It is no ＿＿＿＿ to say that The Glory is the hottest Korean drama on Netflix because it even caused a crash on the website.$r$, $r$[]$r$::jsonb, $r$["exaggeration"]$r$::jsonb, $r$正確答案：exaggeration。$r$, $r${"blanks": [{"hint": "e__n", "points": 1, "answers": ["exaggeration"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$a16b6f1dc61b0c46e19b2d92b0e2fba9169e526ec4915a82e48d2174e8de7b73$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a16b6f1dc61b0c46e19b2d92b0e2fba9169e526ec4915a82e48d2174e8de7b73$r$);

-- Q75 (VII Vocabulary 9, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The results of the blood test provided the doctors with ＿＿＿＿ of their diagnosis.$r$, $r$[]$r$::jsonb, $r$["confirmation"]$r$::jsonb, $r$正確答案：confirmation。$r$, $r${"blanks": [{"hint": "c__n", "points": 1, "answers": ["confirmation"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$1c5faaad317b32df192a1da9700a4c6aaf1014f0667bada5ed1d9cfd2516dfc2$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1c5faaad317b32df192a1da9700a4c6aaf1014f0667bada5ed1d9cfd2516dfc2$r$);

-- Q76 (VII Vocabulary 10, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When it comes to online shopping, there is an ＿＿＿＿ variety of goods for consumers to choose from.$r$, $r$[]$r$::jsonb, $r$["infinite"]$r$::jsonb, $r$正確答案：infinite。$r$, $r${"blanks": [{"hint": "i__e", "points": 1, "answers": ["infinite"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$cb6e2898c842f906c40a18ea39e2a4637fea348b5a96cf71afa632c5b3c24642$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb6e2898c842f906c40a18ea39e2a4637fea348b5a96cf71afa632c5b3c24642$r$);

-- Q77 (VII Vocabulary 11, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Stella was making a ＿＿＿＿ effort to appear calm in the office after she heard the news of her mother's death on the phone.$r$, $r$[]$r$::jsonb, $r$["tremendous"]$r$::jsonb, $r$正確答案：tremendous。$r$, $r${"blanks": [{"hint": "t__s", "points": 1, "answers": ["tremendous"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$fd40fece31c7b52396b216edde1fc11413c18b2fc42af44a397c3da21c1b0e13$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fd40fece31c7b52396b216edde1fc11413c18b2fc42af44a397c3da21c1b0e13$r$);

-- Q78 (VII Vocabulary 12, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Never take other people's belongings without their ＿＿＿＿, or you will be viewed as a thief.$r$, $r$[]$r$::jsonb, $r$["permission"]$r$::jsonb, $r$正確答案：permission。$r$, $r${"blanks": [{"hint": "p__n", "points": 1, "answers": ["permission"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$6d8f03cd71abcedc66e083b899cea70d885ebb4493025f5f935e1721c131306f$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6d8f03cd71abcedc66e083b899cea70d885ebb4493025f5f935e1721c131306f$r$);

-- Q79 (VII Vocabulary 13, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$I have applied for ten jobs, but I have had ten ＿＿＿＿ letters, which really makes me feel depressed.$r$, $r$[]$r$::jsonb, $r$["rejection"]$r$::jsonb, $r$正確答案：rejection。$r$, $r${"blanks": [{"hint": "r__n", "points": 1, "answers": ["rejection"]}], "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$cf2a6af7fd9f58782a37827c3b8e37d4b7910c3aa48bc3a49c5f54facd9d3e22$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf2a6af7fd9f58782a37827c3b8e37d4b7910c3aa48bc3a49c5f54facd9d3e22$r$);

-- Q80 (VIII Translation 1)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$在第一張相片裡是一座風景優美的國家公園。(In⋯)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$In the first picture is a national park with beautiful scenery.$r$, $r${"referenceAnswer": "In the first picture is a national park with beautiful scenery.", "maxPoints": 4, "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$d2b35108e6ccd2785480ca75f1520a80e6ec674bbbb292bae51a0b488cfb05e5$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2b35108e6ccd2785480ca75f1520a80e6ec674bbbb292bae51a0b488cfb05e5$r$);

-- Q81 (VIII Translation 2)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$雖然她很努力，但她還沒完成她當一位成功女演員的目標。(Hard⋯)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Hard as she works, she hasn't accomplished her goal to be a successful actress.$r$, $r${"referenceAnswer": "Hard as she works, she hasn't accomplished her goal to be a successful actress.", "maxPoints": 4, "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$84fcc56a50e7c246c3e4b1fd15e295ff1e0b1cc084a5a02efdcce0cc658e23eb$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$84fcc56a50e7c246c3e4b1fd15e295ff1e0b1cc084a5a02efdcce0cc658e23eb$r$);

-- Q82 (VIII Translation 3)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$我從來都沒有想過台灣會面對這樣的缺蛋危機。(Never⋯)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Never did I think that Taiwan would face such an egg shortage crisis.$r$, $r${"referenceAnswer": "Never did I think that Taiwan would face such an egg shortage crisis.", "maxPoints": 4, "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$f1468ba4c18f2e3a4bbd152fc613177a74344251ed0efdb580307aef9c849ce5$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f1468ba4c18f2e3a4bbd152fc613177a74344251ed0efdb580307aef9c849ce5$r$);

-- Q83 (VIII Translation 4)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Sanming B4 L1-L3；A11+ Mar.$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$每位災區的居民都在期盼救援的到來。(…looking…)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Every resident in the disaster area is looking forward to the arrival of rescue.$r$, $r${"referenceAnswer": "Every resident in the disaster area is looking forward to the arrival of rescue.", "maxPoints": 4, "paperNumber": "111-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$2fb54b1a5d55229a0a7dd0af7ed3edeafe934e3d34e16bfaadb3137927cc8687$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2fb54b1a5d55229a0a7dd0af7ed3edeafe934e3d34e16bfaadb3137927cc8687$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ef283cb8a9a86a6d11aa529be40b485492218b55583050658b3fedd15c73aa78$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dd30cf4156779bdffecd8dcc844db34d9a69f7a607ada720b132866883b9ede7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$38726606ae61eed999745f9016e96c5654ebf519a04a60f8fdf5dbf00be7257d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$209230ce88e174c93844233ace08a911558a9cc699522c5b12b1379cc473ecf0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a784497e56bc897c58bd0d11ed0db78b982b8a0e5686a3b7b2f259c66b6c17fa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae70c18dda1c63a3f26f78cd18fc90c091cb27cfe614bb5d70d8fa4d88cff3f1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da7cc29bd730a89f3e53284679a5252c6353a87d60a63e8ce1dd01a0ba7e3ece$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf865f43993bbf406ac0fda89739d32cbc7b3585f1872221de517ea594a1c905$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f4064ad70c9b772c84a83bec062c110d045d229d886eb466a379ff80a41e4888$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e366b2e5adc048ea305f020112467aaafea96824fbb4561142108aa34246273$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$348f5ad71f5ad2231da8798cb74d8d22b08944f4d6205ab21da168283a2a3b3e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$830b097224bef02c5616a6c74f5f287b67ce58cb4dfaa5cd28d079e9902801ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7203aaf7782dea17a91c35bf20f92c70b1d97bc9a2e466c58b69e0dfb7861e0e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6b194d730268bee36d1e9c02e432cca300033c9de1778579e1ccc6dd48c9fbc4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$92bf5df4076fff03d6a4416ae01661a4df8046af9855a86e2d2acf4911b719be$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ec7040f327f015c3a2a6ac7a37e9c560977e91016894c0133b85fda2dd9cbdb9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b64ed05217b6ee1b23784244e8ec27dece9a9256390723d995565c110a694c53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d23d6d8a87a3d731a0f1f86061da40ee5dc664cd7079adacbc3fdb37a114861$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$26b2a03df1f7eeec230149be74587fa50229fc3581f498a1eb04d6bedafffe79$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2fec5bcf6e6937ee13ab77dd7880ff1f41e526d723f0844c39d9a902ff1466f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$126f3434e7d36b369d09cb4205fa45f144bb60be248d188c851296fa296212a0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2e370a0be65b0d43ae181c3be8649722ffb41daa7951a1245d5cb0d0b5f42f01$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fd101e7c0f75cd6ae1e4a5bf6f215bd865aa14fc7f7da555f386c73e356b971c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$23f934f5988a11b447ac7cf9b545c4723cd30cd6b282d05bf9a2e6b916da8468$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3567a39aabaa49bbd419e8dc1b56803a77b7f8b1c9fdb8f84a1ba65cfca6b913$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a839561e9e979172a1c5094b46651373a94290f0eefa274dcb2e61cf1f8e098$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea13f23e9a24c3ff76b4e7dfd5c83293cd91d356523e7f1729fba931a024ecb4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a2877f4d8e4bc5f746c917e1d0001f06d0bc113b52daf02ea41d305dad16b2a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4dc632999e290c3d1d77854d795a484f4bf5fbb98e0248c0ff67347293ad2602$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$feb317dfbf2a9201b7641aaaada76a2cf2d0a8cddea7e38e99923fbf70e577a5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$031bf0dcf7c49543157a543c76b0887387cc0b2f9c0a81786e6aebce971b9e6d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$682072cb61ae3386a45585f8f1129d807c1d6887ca3bd5d6a11c9309b6759602$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$33b5c45217b7da7da4ac51616f269ca6a330ff9410e1015ae59052269b15858f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$54d60005ee15fae26e34030756c35d05d646d551859d4ba1a927ada620c59562$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a0327354e767c648c3111cd5255ffc64f89fdd4778e9fc96d74bae14564339f9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3ad435c6d4f48b5256c3859df9fe4b45f29c9fc745e28274ad5a713ee83736ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb2c12c315eef591cdd436ddeb96964bc53f081b5d6b10d11772fe76f9875074$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d48243987a264de3c3b6e7c945eeb416d4a2eea9f593e6cc4f8f39054426e0d5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fb26a6be5297561499d2ec69a52db364abd4504276b1cb76b3d4b5cc3b5cbc54$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6807590050d98e9611d95d802fa3f1f8416192329582e0899bb5a985f12fb7d2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0ea7b0f322ce1c8059314cb1ae836b8358c092c21607b0b1b0c9412f870d9cb6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b8b4378bd18834b5a47b61cc6092d1168fed6b501764dd6baba694bb47e3c79e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6e55087db37874d7182c7ea263d9660137dc8b229586d8da1125f8be9bcaf085$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0e10508f2c75b9204e3ddd4dfd2e219d6d16e29eee4d2819820b9a68b77bee59$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07635bae68bb9f825c3910365f0236a58f2a5e5f3a181397e55a7ccf357043ce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$451e8e6ac19248dbf24d613d83f88b4fa52b1898c59524eabb41370cca609839$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$500aaddbb602af5b249d56b1d946afbfb15981268c6f86f87f681035a27b9654$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$373f21e2890632a3edf926607f96e703f30b61435c50927d0be0cb657acdc204$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$955c54448c1d3890e033ec6a5b7d8ebf93f20bda7b02d565075474e5e26fe60c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10c77e51f8dd00c69a5b7a3d3747421625e40d295c91b2e0cd2036a5d165a073$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$930bf4bf594e28a13446dbed5d54075094e64b0a8ba718e1cd932ca612445c8c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d6b9316172da0e6c6ff1d7eb56bb80a5e7de591e2d2407eca17a3456457faf65$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e8da5112747747d198db4901c43a76ad77ac9a94cf6cf8ff0d3ba260cbfad1f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$959da9b6d970331a9123c40c9c76ae66080dbd432f1bd20fbde793f099e58d66$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5126b0bc0e8584d34a60450d524beff5a8979a30d61238117e4535a25ac3037a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4b944b0f5d75500a5afcf67b85fff49ed9bc1be9c6bb1d950d84044f4e7e24e0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$47da3e5d8ee785532e8a2f56a7d6f1a0f4de6e7ff3b9c7eca3e7d5b60bdeb3f4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$275cb89bc1df13e74163d5f7b00b6c3eb3f714bca22f7a2f2ccc8490b611c6ff$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07e82e5b76597ce41202fe78c85acded964431c913e217ed9676b2952465f841$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$77d2fd45934c0688a9b0ede666c283b886508f69ec86ff007277d5559013c937$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8029d6684f70104db735009ef7e5109a23951d5be25fa7afc291b433649e5469$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9fae129412ab4561f84a2afcac2bfff2536cda028b3de1c5e985a2c1e9253f33$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de364499a848576c1946118642663deb58a28ca59ab2b6076b97337899f2795c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d337db93bd3b3d4b620b4ae19e2af42c6cd539320fd27738e066c19d7a7af26b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$73b83ce95e65082c8ea95262cbfe65ac34f85926e227c7bc95fc0875da8b0677$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$886a03379341e8555b73ec06f583a96c78b8ebcc8dd07badb66d28c8f920b19d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c70f04c04ee66c15d3ab32837e305bd52bf40e5d451bd7093983833341d9c35f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a253db4b960e06e65c39b1eff97f9b4054289a27691dce1f3ea078314fc0e90d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7a9c0ae4cbaa21826658ae893b6213f1b0cedd89447638811482115589c123d7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6eb2989fa970ac154d65166de0ef4b32e57e9ec0cd02c513311b7df23c360f19$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$122ab7d4f52502d87446b2a65c8a310d77382edac9b13a19860fe3743593fda2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e7ecc35a84619649d955e66174d3348a5773457f7fe6574c8c528a79af315c66$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$be24b1aedb22648956e3c9de5f6540db6d52ddb62f5ce14952adecd47d2d156f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a16b6f1dc61b0c46e19b2d92b0e2fba9169e526ec4915a82e48d2174e8de7b73$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1c5faaad317b32df192a1da9700a4c6aaf1014f0667bada5ed1d9cfd2516dfc2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb6e2898c842f906c40a18ea39e2a4637fea348b5a96cf71afa632c5b3c24642$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fd40fece31c7b52396b216edde1fc11413c18b2fc42af44a397c3da21c1b0e13$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6d8f03cd71abcedc66e083b899cea70d885ebb4493025f5f935e1721c131306f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf2a6af7fd9f58782a37827c3b8e37d4b7910c3aa48bc3a49c5f54facd9d3e22$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2b35108e6ccd2785480ca75f1520a80e6ec674bbbb292bae51a0b488cfb05e5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$84fcc56a50e7c246c3e4b1fd15e295ff1e0b1cc084a5a02efdcce0cc658e23eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f1468ba4c18f2e3a4bbd152fc613177a74344251ed0efdb580307aef9c849ce5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$9de1c62d-7c1c-4c13-b1f0-949f7702aa5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:39845f40-1dc5-4ae5-9101-9a4f0b5600e4", "source": "minglun-111-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2fb54b1a5d55229a0a7dd0af7ed3edeafe934e3d34e16bfaadb3137927cc8687$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ef283cb8a9a86a6d11aa529be40b485492218b55583050658b3fedd15c73aa78$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dd30cf4156779bdffecd8dcc844db34d9a69f7a607ada720b132866883b9ede7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$38726606ae61eed999745f9016e96c5654ebf519a04a60f8fdf5dbf00be7257d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$209230ce88e174c93844233ace08a911558a9cc699522c5b12b1379cc473ecf0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a784497e56bc897c58bd0d11ed0db78b982b8a0e5686a3b7b2f259c66b6c17fa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae70c18dda1c63a3f26f78cd18fc90c091cb27cfe614bb5d70d8fa4d88cff3f1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da7cc29bd730a89f3e53284679a5252c6353a87d60a63e8ce1dd01a0ba7e3ece$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf865f43993bbf406ac0fda89739d32cbc7b3585f1872221de517ea594a1c905$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f4064ad70c9b772c84a83bec062c110d045d229d886eb466a379ff80a41e4888$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e366b2e5adc048ea305f020112467aaafea96824fbb4561142108aa34246273$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$348f5ad71f5ad2231da8798cb74d8d22b08944f4d6205ab21da168283a2a3b3e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$830b097224bef02c5616a6c74f5f287b67ce58cb4dfaa5cd28d079e9902801ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7203aaf7782dea17a91c35bf20f92c70b1d97bc9a2e466c58b69e0dfb7861e0e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6b194d730268bee36d1e9c02e432cca300033c9de1778579e1ccc6dd48c9fbc4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$92bf5df4076fff03d6a4416ae01661a4df8046af9855a86e2d2acf4911b719be$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ec7040f327f015c3a2a6ac7a37e9c560977e91016894c0133b85fda2dd9cbdb9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b64ed05217b6ee1b23784244e8ec27dece9a9256390723d995565c110a694c53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d23d6d8a87a3d731a0f1f86061da40ee5dc664cd7079adacbc3fdb37a114861$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$26b2a03df1f7eeec230149be74587fa50229fc3581f498a1eb04d6bedafffe79$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2fec5bcf6e6937ee13ab77dd7880ff1f41e526d723f0844c39d9a902ff1466f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$126f3434e7d36b369d09cb4205fa45f144bb60be248d188c851296fa296212a0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2e370a0be65b0d43ae181c3be8649722ffb41daa7951a1245d5cb0d0b5f42f01$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fd101e7c0f75cd6ae1e4a5bf6f215bd865aa14fc7f7da555f386c73e356b971c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$23f934f5988a11b447ac7cf9b545c4723cd30cd6b282d05bf9a2e6b916da8468$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3567a39aabaa49bbd419e8dc1b56803a77b7f8b1c9fdb8f84a1ba65cfca6b913$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a839561e9e979172a1c5094b46651373a94290f0eefa274dcb2e61cf1f8e098$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea13f23e9a24c3ff76b4e7dfd5c83293cd91d356523e7f1729fba931a024ecb4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a2877f4d8e4bc5f746c917e1d0001f06d0bc113b52daf02ea41d305dad16b2a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4dc632999e290c3d1d77854d795a484f4bf5fbb98e0248c0ff67347293ad2602$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$feb317dfbf2a9201b7641aaaada76a2cf2d0a8cddea7e38e99923fbf70e577a5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$031bf0dcf7c49543157a543c76b0887387cc0b2f9c0a81786e6aebce971b9e6d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$682072cb61ae3386a45585f8f1129d807c1d6887ca3bd5d6a11c9309b6759602$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$33b5c45217b7da7da4ac51616f269ca6a330ff9410e1015ae59052269b15858f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$54d60005ee15fae26e34030756c35d05d646d551859d4ba1a927ada620c59562$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a0327354e767c648c3111cd5255ffc64f89fdd4778e9fc96d74bae14564339f9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3ad435c6d4f48b5256c3859df9fe4b45f29c9fc745e28274ad5a713ee83736ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb2c12c315eef591cdd436ddeb96964bc53f081b5d6b10d11772fe76f9875074$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d48243987a264de3c3b6e7c945eeb416d4a2eea9f593e6cc4f8f39054426e0d5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fb26a6be5297561499d2ec69a52db364abd4504276b1cb76b3d4b5cc3b5cbc54$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6807590050d98e9611d95d802fa3f1f8416192329582e0899bb5a985f12fb7d2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0ea7b0f322ce1c8059314cb1ae836b8358c092c21607b0b1b0c9412f870d9cb6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b8b4378bd18834b5a47b61cc6092d1168fed6b501764dd6baba694bb47e3c79e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6e55087db37874d7182c7ea263d9660137dc8b229586d8da1125f8be9bcaf085$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0e10508f2c75b9204e3ddd4dfd2e219d6d16e29eee4d2819820b9a68b77bee59$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07635bae68bb9f825c3910365f0236a58f2a5e5f3a181397e55a7ccf357043ce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$451e8e6ac19248dbf24d613d83f88b4fa52b1898c59524eabb41370cca609839$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$500aaddbb602af5b249d56b1d946afbfb15981268c6f86f87f681035a27b9654$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$373f21e2890632a3edf926607f96e703f30b61435c50927d0be0cb657acdc204$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$955c54448c1d3890e033ec6a5b7d8ebf93f20bda7b02d565075474e5e26fe60c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10c77e51f8dd00c69a5b7a3d3747421625e40d295c91b2e0cd2036a5d165a073$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$930bf4bf594e28a13446dbed5d54075094e64b0a8ba718e1cd932ca612445c8c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d6b9316172da0e6c6ff1d7eb56bb80a5e7de591e2d2407eca17a3456457faf65$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e8da5112747747d198db4901c43a76ad77ac9a94cf6cf8ff0d3ba260cbfad1f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$959da9b6d970331a9123c40c9c76ae66080dbd432f1bd20fbde793f099e58d66$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5126b0bc0e8584d34a60450d524beff5a8979a30d61238117e4535a25ac3037a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4b944b0f5d75500a5afcf67b85fff49ed9bc1be9c6bb1d950d84044f4e7e24e0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$47da3e5d8ee785532e8a2f56a7d6f1a0f4de6e7ff3b9c7eca3e7d5b60bdeb3f4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$275cb89bc1df13e74163d5f7b00b6c3eb3f714bca22f7a2f2ccc8490b611c6ff$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07e82e5b76597ce41202fe78c85acded964431c913e217ed9676b2952465f841$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$77d2fd45934c0688a9b0ede666c283b886508f69ec86ff007277d5559013c937$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8029d6684f70104db735009ef7e5109a23951d5be25fa7afc291b433649e5469$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9fae129412ab4561f84a2afcac2bfff2536cda028b3de1c5e985a2c1e9253f33$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de364499a848576c1946118642663deb58a28ca59ab2b6076b97337899f2795c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d337db93bd3b3d4b620b4ae19e2af42c6cd539320fd27738e066c19d7a7af26b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$73b83ce95e65082c8ea95262cbfe65ac34f85926e227c7bc95fc0875da8b0677$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$886a03379341e8555b73ec06f583a96c78b8ebcc8dd07badb66d28c8f920b19d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c70f04c04ee66c15d3ab32837e305bd52bf40e5d451bd7093983833341d9c35f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a253db4b960e06e65c39b1eff97f9b4054289a27691dce1f3ea078314fc0e90d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7a9c0ae4cbaa21826658ae893b6213f1b0cedd89447638811482115589c123d7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6eb2989fa970ac154d65166de0ef4b32e57e9ec0cd02c513311b7df23c360f19$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$122ab7d4f52502d87446b2a65c8a310d77382edac9b13a19860fe3743593fda2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e7ecc35a84619649d955e66174d3348a5773457f7fe6574c8c528a79af315c66$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$be24b1aedb22648956e3c9de5f6540db6d52ddb62f5ce14952adecd47d2d156f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a16b6f1dc61b0c46e19b2d92b0e2fba9169e526ec4915a82e48d2174e8de7b73$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1c5faaad317b32df192a1da9700a4c6aaf1014f0667bada5ed1d9cfd2516dfc2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb6e2898c842f906c40a18ea39e2a4637fea348b5a96cf71afa632c5b3c24642$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fd40fece31c7b52396b216edde1fc11413c18b2fc42af44a397c3da21c1b0e13$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6d8f03cd71abcedc66e083b899cea70d885ebb4493025f5f935e1721c131306f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf2a6af7fd9f58782a37827c3b8e37d4b7910c3aa48bc3a49c5f54facd9d3e22$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2b35108e6ccd2785480ca75f1520a80e6ec674bbbb292bae51a0b488cfb05e5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$84fcc56a50e7c246c3e4b1fd15e295ff1e0b1cc084a5a02efdcce0cc658e23eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 82, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f1468ba4c18f2e3a4bbd152fc613177a74344251ed0efdb580307aef9c849ce5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第一次期中考 英文$r$, $r${"paperNumber": 83, "source": "minglun-111-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2fb54b1a5d55229a0a7dd0af7ed3edeafe934e3d34e16bfaadb3137927cc8687$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
