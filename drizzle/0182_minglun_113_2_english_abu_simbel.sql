-- 明倫高中 113-2 第一次期中考 英文（高二，113 學年度第 2 學期，一段）：
-- 48 single-choice + 30 fill + 1 multiple + 2 translation questions,
-- auto-scored target_score 84 (translation 0 pts, maxPoints 4 each).
-- Source: Wei's own paper (臺北市立明倫高級中學 113學年度 二年級第一
-- 次期中考英文科試題卷 第2學期；範圍：龍騰版課本 L1-L3、Review 1、
-- All+雜誌二月（全），8 頁 PDF = 5 頁試題 + 答案卷（空白）1 頁 + 空白
-- 1 頁 + 解答卷 1 頁）。
-- 題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何
-- 題目；答案取自 PDF 第 7 頁解答卷（Q1-67、字彙 68-79、翻譯 80-81），
-- 已逐題核對：48 題單選答案字母皆對應其選項，16 題文意選填答案皆
-- 對應其題組選項銀行，Q67 多選答案 A、B、C 皆對應其選項。
-- 解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高二 下學期 第一次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The Abu Simbel cloze (Q11-20) is the paper's most prominent topic and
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
-- 段：第一次期中考 = 一段.
--
-- SCORE: 1 point per auto-scored question by default. Exceptions, all
-- per the paper and flagged: Q65 is 3 points (paper: (3%), one per
-- box (a)(b)(c)); Q66 is 2 points (paper: (2%)); Q67 is 3 points
-- (paper: (3%), pick 3 of 5). The paper's section weights are Part I
-- 80% = I 10% + II 30% + III 16% + IV 8% + V 8% + VI 8% (65: 3 + 66:
-- 2 + 67: 3) and Part II 20% = A 12% + B 8% = 100, but the
-- timed-attempt endpoint scores per correct answer (Q65: 3, Q66: 2,
-- Q67: 3); target_score = 84 (the number of auto-scored points in
-- this migration, not the paper's 100). Nothing converts to any other
-- scale, no band / TOEIC / 學測 conversion, no fake content.
-- NOTE: the paper prints no all-or-nothing rule for Q65-67. The online
-- fill scorer grades each blank independently (per-blank points). The
-- paper says spelling 「選項大小寫不分」 only for section III; Part II
-- spelling has no case note, but the online fill scorer is
-- case-insensitive (standing format-doc behaviour). Both flagged here,
-- not silently changed.
--
-- IMAGES: Q65 needs the paper's three-bicycle figure (left to right:
-- penny-farthing, Drais running machine, safety bicycle, each with an
-- answer box (a)/(b)/(c) at its lower left). The crop is in this work
-- dir as english-1132-first-q65-bicycles.png; Wei uploads it to
-- public/ and Q65 metadata.images points at
-- /english-1132-first-q65-bicycles.png (the <img> hides silently until
-- it exists, same pattern as 0164 Q53). Q65's blanks are (a)(b)(c) in
-- the figure's left-to-right order; key: (a) 2 (b) 1 (c) 3. No other
-- question needs an image.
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
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   Q1-10 Vocabulary: 10; Q11-40 Cloze: 30 (11-20 Abu Simbel 10, 21-28
--   king trial 8, 29-40 boat schools 12); Q41-56 Blank-filling Test
--   文意選填: 16 (41-44 glasses 4, 45-48 vigilantism 4, 49-56 moose
--   and reindeer 8) — INCLUDED as type "fill", 1 blank each, 1 pt
--   each, with metadata.wordBank ([A] 6-option bank incl. AB; [B]
--   5-option bank; [C] 10-option bank incl. two-letter codes); Q57-60
--   Discourse Structure: 4 (curry, FIVE options A-E); Q61-64 Reading
--   Comprehension: 4 (Timbuktu); Q65-67 Integrated Questions
--   (bicycle): 3 (65 order fill 3 blanks 3 pts, 66 fill 1 blank 2 pts,
--   67 multiple pick-3 3 pts); Vocabulary 68-79 (Part II A): 12 fill,
--   1 pt each, paper letter hints in blanks[].hint; Translation 80-81
--   (Part II B): 2, points 0, maxPoints 4 each.
-- TOTAL in this SQL: 81 questions (48 single + 30 fill + 1 multiple +
-- 2 translation), 1 hub, 1 bank. TOTAL paper questions: 81 (all in
-- SQL now). The paper numbers Part II 68-81, continuing Part I, so
-- online numbering is the same 1-81.
--
-- ANSWER-KEY COVERAGE: all 67 Part I answers plus spelling 68-79 and
-- translation 80-81 read from the paper's PDF p.7 key page (rotated,
-- re-read upright); none guessed. Cross-check (this generator,
-- fail-loud): every single-choice answer letter exists in that
-- question's options; every 文意選填 answer exists in its group option
-- bank (incl. two-letter codes); Q65's answers are a permutation of
-- 1/2/3; Q67's three answers exist in its options.
-- Semantic spot-checks pass: e.g. Q1 D (extent), Q11 C (were), Q14 D
-- (To achieve), Q21 D (Instead), Q27 A (meaning lay behind the
-- signal), Q29 B (denied), Q38 C (it), Q41 A (storage), Q42 AB
-- (shield), Q49 AD (share), Q53 AC (predict), Q57 D, Q61 B, Q62 D,
-- Q65 (a) 2 (b) 1 (c) 3, Q66 greater stability, Q67 A + B + C.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Three sentence pairs
-- share ONE sentence between two questions — Q17/Q18, Q21/Q22,
-- Q38/Q39. Each question's stem is the verbatim sentence(s) around
-- its own blank (the first of each pair also prefixes the preceding
-- sentence, so the two stems differ and fingerprints stay unique;
-- same pattern as 0174 Q35/Q36). (2) Q28's stem ends "open it...."
-- (four dots as printed). (3) Q63's stem is printed "Which of
-- following is NOT true" (no "the") — kept verbatim. (4) Q66's key
-- answer is TWO words, "greater stability" — kept verbatim. (5)
-- Spelling 78's key answer is capitalised "Ultimately" (sentence-
-- initial) — stored as printed; the online scorer is
-- case-insensitive. (6) The key page's section labels differ slightly
-- from the exam pages (e.g. key says "II. 綜合測驗" for the cloze,
-- "III. 文意選填" for the blank-filling test, "IV. 篇章結構", "V.
-- 閱讀測驗", "VI. 混合題" for the integrated questions) — the exam
-- pages' section titles are used in this SQL's header. (7) Q67
-- option (E) is false because the passage calls the pedal bicycle,
-- not Drais's running machine, "the boneshaker". (8) Translation 80
-- key gives "surely/definitely/certainly/for sure/for certain" and
-- "ask/request/demand"; stored first-listed: "If the boss knew how
-- serious the problem is, he would surely ask that every employee
-- work overtime to fix it without considering if they are willing
-- to." Translation 81 key gives "reasonable/plausible",
-- "doesn't/won't", "when/if", "happens/occurs/applies", "the/his"
-- employers, "Therefore/Thus/Hence/As a result", "see/look at/view";
-- stored first-listed: "As reasonable as the demand sounds, it
-- doesn't work when the same situation happens to the employers.
-- Therefore, it is important to see things from a different
-- perspective." Alternates are recorded in transcription.md.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$高二 下學期 第一次段考 專屬題庫$r$, $r$明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2$r$, $r$exam$r$, $r${"examHubId": "d851f297-8fba-4ca2-bd09-3cecf2721ca2"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2$r$);

-- Exam hub (published, any school, grade 2, first midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$d851f297-8fba-4ca2-bd09-3cecf2721ca2$r$::uuid, $r$高二 下學期 第一次段考$r$, $r$senior$r$, $r$$r$, 2, $r$第一次期中考$r$, 84, NULL, NULL, $r$published$r$, $r$高二 下學期 第一次段考：81 題（單選 48、填空 30、多選 1、翻譯 2），自動計分滿分 84 分，翻譯每題另計 4 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "subject": "英文", "examNumber": "第一次期中考", "semester": 2, "chapters": ["龍騰版課本 L1-L3", "Review 1", "All+雜誌二月（全）"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 4860}$r$::jsonb, $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$d851f297-8fba-4ca2-bd09-3cecf2721ca2$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Benjamin has a great passion for jazz music to the ______ that he can spend more than half his salary visiting live music bars and buying rare vinyl records.$r$, $r$["venue", "version", "genre", "extent"]$r$::jsonb, $r$["extent"]$r$::jsonb, $r$正確答案：(D)extent。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$396bbe2feed8ecbea66fdecc721d9313c21803de511cbba9af7b15f4678523e8$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$396bbe2feed8ecbea66fdecc721d9313c21803de511cbba9af7b15f4678523e8$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Britain's ______ past has witnessed its influential role in dominating the trade of labor force and spreading the English language.$r$, $r$["imperial", "societal", "nutritious", "affordable"]$r$::jsonb, $r$["imperial"]$r$::jsonb, $r$正確答案：(A)imperial。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$7824fa34e95c2e20c437836138ce7aa621d2ef2b1ec9012b670cf62637624111$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7824fa34e95c2e20c437836138ce7aa621d2ef2b1ec9012b670cf62637624111$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The revenue the tech company earned over the past few weeks has ______ the quarterly average of 2.5 million dollars, demonstrating the success of the new product.$r$, $r$["soaked", "exceeded", "declared", "sniffed"]$r$::jsonb, $r$["exceeded"]$r$::jsonb, $r$正確答案：(B)exceeded。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$209e0ab512d6a6dbf89151ec071ab659965fe08d4f4edc97f1561093fb076fab$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$209e0ab512d6a6dbf89151ec071ab659965fe08d4f4edc97f1561093fb076fab$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Nancy enjoys meeting new people ______ exploring different cultures while traveling in a foreign country.$r$, $r$["in advance of", "in comparison to", "as well as", "regardless of"]$r$::jsonb, $r$["as well as"]$r$::jsonb, $r$正確答案：(C)as well as。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$bdab03820772083fd6faffe424cdf3107cd7a53dbadeea59388f7995f0ca0e02$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bdab03820772083fd6faffe424cdf3107cd7a53dbadeea59388f7995f0ca0e02$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Surprisingly, the car engine remained ______ after the drunken driver crashed it into the iron gate of an apartment building.$r$, $r$["intact", "seasonal", "tangled", "mandatory"]$r$::jsonb, $r$["intact"]$r$::jsonb, $r$正確答案：(A)intact。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$67d2be1c7502d5f99e7a2cc4495550f755e3af1e3de8fe0d08240fa94a547952$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67d2be1c7502d5f99e7a2cc4495550f755e3af1e3de8fe0d08240fa94a547952$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The baseball players were welcomed with a warm and passionate ______ at the airport after they won the first ever championship.$r$, $r$["community", "reception", "authority", "appliance"]$r$::jsonb, $r$["reception"]$r$::jsonb, $r$正確答案：(B)reception。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$d912efdf60b4e832dda3f533696d149c47117ba7a3ac19ac2916c768cc98ec9d$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d912efdf60b4e832dda3f533696d149c47117ba7a3ac19ac2916c768cc98ec9d$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The family members of the victim felt so furious that they ______ to punish the bullies by publicizing their personal information online.$r$, $r$["took it upon themselves", "put food on the table", "did more harm than good", "made both ends meet"]$r$::jsonb, $r$["took it upon themselves"]$r$::jsonb, $r$正確答案：(A)took it upon themselves。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$4977be9a1af2da763d685ebaa85b1a6e0bc27fb3419966336af5b511d93562c7$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4977be9a1af2da763d685ebaa85b1a6e0bc27fb3419966336af5b511d93562c7$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Tons of industrial waste in the ocean is ______ into smaller, invisible units called microplastics, which will endanger marine life.$r$, $r$["sought out", "drawn in", "scared off", "broken down"]$r$::jsonb, $r$["broken down"]$r$::jsonb, $r$正確答案：(D)broken down。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$db11ae460edda90550c22d424e321a980ef723fc308c44fb98ff773de6a349cd$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$db11ae460edda90550c22d424e321a980ef723fc308c44fb98ff773de6a349cd$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$London is a ______ city that attracts millions of visitors to explore its diverse cultures.$r$, $r$["universal", "interior", "dynamic", "indigenous"]$r$::jsonb, $r$["dynamic"]$r$::jsonb, $r$正確答案：(C)dynamic。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$949546252f19efa71564620f8bc7f3f88af28ee339629950ea196151e2a8ec20$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$949546252f19efa71564620f8bc7f3f88af28ee339629950ea196151e2a8ec20$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Salina and her husband went to a weekend ______ to escape the hustling work life as an engineer and lawyer respectively.$r$, $r$["drill", "cruise", "suite", "grant"]$r$::jsonb, $r$["cruise"]$r$::jsonb, $r$正確答案：(B)cruise。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$91e4951313e96c75cdf373c401d51146343178fd6f33b53312a622b3cde31382$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$91e4951313e96c75cdf373c401d51146343178fd6f33b53312a622b3cde31382$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new.$r$, $r$["is", "has been", "were", "being"]$r$::jsonb, $r$["were"]$r$::jsonb, $r$正確答案：(C)were。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$e9aa8081e1953e59496a51ffc70865618a36b24d04ce3453267d3bf8c12bb8cb$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e9aa8081e1953e59496a51ffc70865618a36b24d04ce3453267d3bf8c12bb8cb$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.$r$, $r$["by means of", "based on", "as a result of", "at the cost of"]$r$::jsonb, $r$["at the cost of"]$r$::jsonb, $r$正確答案：(D)at the cost of。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$f9f948db6e4c9d9ec75710be9d626f4792e9e5668553da21688fdf88a8aed05c$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f9f948db6e4c9d9ec75710be9d626f4792e9e5668553da21688fdf88a8aed05c$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

__(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground.$r$, $r$["Despite", "Thanks to", "Instead of", "As"]$r$::jsonb, $r$["Despite"]$r$::jsonb, $r$正確答案：(A)Despite。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$e4aeabce93fac3a95ab757e50dd72401c90f8d952c2e585de51cf284a606d3f6$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e4aeabce93fac3a95ab757e50dd72401c90f8d952c2e585de51cf284a606d3f6$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

__(14)__ this, the sacred structures were carefully cut into 16,000 blocks.$r$, $r$["Having achieved", "Achieved", "Achieving", "To achieve"]$r$::jsonb, $r$["To achieve"]$r$::jsonb, $r$正確答案：(D)To achieve。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$0eb262afbf1dc42ea8d5c23e5bac8cbdfb1e8de012fe1b0b728b28eb8750237d$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0eb262afbf1dc42ea8d5c23e5bac8cbdfb1e8de012fe1b0b728b28eb8750237d$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water.$r$, $r$["closer to", "further back from", "at the edge of", "further along"]$r$::jsonb, $r$["further back from"]$r$::jsonb, $r$正確答案：(B)further back from。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$444e2900e13b3c687db4f52a62fc0430b8c0d0dad8f59159c8e30fe7710a2d23$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$444e2900e13b3c687db4f52a62fc0430b8c0d0dad8f59159c8e30fe7710a2d23$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures.$r$, $r$["preserved", "spared", "reserved", "relieved"]$r$::jsonb, $r$["spared"]$r$::jsonb, $r$正確答案：(B)spared。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$5b377053a9f0edd435ba4ade43020762da5847b95097f8c42e4b3128edc406fe$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5b377053a9f0edd435ba4ade43020762da5847b95097f8c42e4b3128edc406fe$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.$r$, $r$["In contrast", "Similarly", "On the other hand", "All in all"]$r$::jsonb, $r$["Similarly"]$r$::jsonb, $r$正確答案：(B)Similarly。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$cdd2fb0b88c6e88a46e43719e9260d066c7642752fedbf789297f51f4ca5f778$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cdd2fb0b88c6e88a46e43719e9260d066c7642752fedbf789297f51f4ca5f778$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

__(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.$r$, $r$["preserving", "preserved", "that preserved", "to preserve"]$r$::jsonb, $r$["preserving"]$r$::jsonb, $r$正確答案：(A)preserving。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$da24febccac33873e7cc8713688137ea9751c1babd2225b669e832c3365306ea$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$da24febccac33873e7cc8713688137ea9751c1babd2225b669e832c3365306ea$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__.$r$, $r$["struck", "remained", "developed", "continued"]$r$::jsonb, $r$["struck"]$r$::jsonb, $r$正確答案：(A)struck。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$07ddd5303cf3cfb8128991dbd3827f2fdda78885dc1a355c995e69884efabc6d$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07ddd5303cf3cfb8128991dbd3827f2fdda78885dc1a355c995e69884efabc6d$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Respecting the past is just as important as embracing the future. Therefore, if our view of progress __(11)__ more flexible, we might not be so quick to discard the old in favor of the new. While development is essential, it should not come __(12)__ destroying irreplaceable ancient treasures.

In 1959, the Aswan High Dam endangered Egypt's Abu Simbel temples. __(13)__ its many historic sites, the country could not afford to lose this cultural treasure, prompting a UNESCO-led relocation to higher ground. __(14)__ this, the sacred structures were carefully cut into 16,000 blocks. These were then moved and reassembled at a site situated 65 meters higher up and 180 meters __(15)__ the water. In the end, the temples were saved from being drowned, and Egypt was __(16)__ the loss of these historic treasures. __(17)__, in the early 2000s, Kaohsiung relocated its historic railway station on wooden tracks to make way for a metro system, successfully __(18)__ both the structure and local memories.

These two examples demonstrate that a balance which allows development and cultural preservation to exist side by side can be __(19)__. Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.

Whether preserving our heritage while making progress is possible __(20)__ the amount of thought and effort we are willing to invest in the process.$r$, $r$["depending on", "depend on", "depended on", "depends on"]$r$::jsonb, $r$["depends on"]$r$::jsonb, $r$正確答案：(D)depends on。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "11-20"}$r$::jsonb, $r$b05c3b22ff5aef7095f8b26229426ae9d5bec8c0c66b65c0ba988effb57d77ee$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b05c3b22ff5aef7095f8b26229426ae9d5bec8c0c66b65c0ba988effb57d77ee$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman.$r$, $r$["Accordingly", "Similarly", "Otherwise", "Instead"]$r$::jsonb, $r$["Instead"]$r$::jsonb, $r$正確答案：(D)Instead。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$fafbce57e1b22dbd62362932deea29ca6815b7401b045c8f6a15ad447ac4af47$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fafbce57e1b22dbd62362932deea29ca6815b7401b045c8f6a15ad447ac4af47$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

__(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman.$r$, $r$["be put", "should put", "was put", "put"]$r$::jsonb, $r$["be put"]$r$::jsonb, $r$正確答案：(A)be put。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$2af5ff07b1290f541e463778dfa45837436eb4fb2b2b9f990ff48187c232caa5$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2af5ff07b1290f541e463778dfa45837436eb4fb2b2b9f990ff48187c232caa5$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

One day, they were seen __(23)__, and the furious king jailed the young man for trial.$r$, $r$["embrace", "embracing", "embraced", "when embraced"]$r$::jsonb, $r$["embracing"]$r$::jsonb, $r$正確答案：(B)embracing。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$c13f09744dcd3c25f6db935ec71610ffea27fecc98a1be1bc13d8985054bd74e$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c13f09744dcd3c25f6db935ec71610ffea27fecc98a1be1bc13d8985054bd74e$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched.$r$, $r$["terrified", "terrifying", "to terrify", "having terrified"]$r$::jsonb, $r$["terrified"]$r$::jsonb, $r$正確答案：(A)terrified。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$0d09e5ab16a6909b9cafbe6e64efc98b8cfbec98ce6943060b0fcb6e7b82b4a1$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0d09e5ab16a6909b9cafbe6e64efc98b8cfbec98ce6943060b0fcb6e7b82b4a1$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

He looked to the princess for help, his eyes silently __(25)__ for a clue.$r$, $r$["asked", "to ask", "asking", "ask"]$r$::jsonb, $r$["asking"]$r$::jsonb, $r$正確答案：(C)asking。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$d8ec2cee99ae30b132501fef33584d479b17f330f33fcd2b0338d0234992fef3$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d8ec2cee99ae30b132501fef33584d479b17f330f33fcd2b0338d0234992fef3$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

The princess was torn. She couldn't __(26)__ the thought of him marrying another woman.$r$, $r$["risk", "bear", "insist", "hide"]$r$::jsonb, $r$["bear"]$r$::jsonb, $r$正確答案：(B)bear。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$a4c8e5de08b00adde26fb1ea3a361d3a6a1014e4c9b88d557d0ce5d7e6cb6a5b$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a4c8e5de08b00adde26fb1ea3a361d3a6a1014e4c9b88d557d0ce5d7e6cb6a5b$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

No one knew what __(27)__.$r$, $r$["meaning lay behind the signal", "did the signal mean", "kind of clue was it", "was the gesture signified"]$r$::jsonb, $r$["meaning lay behind the signal"]$r$::jsonb, $r$正確答案：(A)meaning lay behind the signal。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$aff63aa59b36572f76be7adf95ef4b282facace45fa2b364b343df24a0fdca99$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aff63aa59b36572f76be7adf95ef4b282facace45fa2b364b343df24a0fdca99$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-28 題】
Once upon a time, there lived a king who ruled his land with an iron fist. Whenever a man was accused of a crime, the king never relied on evidence to determine guilt or innocence. __(21)__, he believed that the gods decided the accused's fate and insisted that he __(22)__ on public trial, with two doors—one hiding a tiger, the other a woman. If guilty, the accused would face the tiger; if innocent, he would marry the woman.

The king adored his daughter but was unaware of her secret lover from a lower class. One day, they were seen __(23)__, and the furious king jailed the young man for trial. On the day of the trial, __(24)__ at the thought of death, the young man nervously paced in the amphitheater as the entire kingdom watched. He looked to the princess for help, his eyes silently __(25)__ for a clue. The princess was torn. She couldn't __(26)__ the thought of him marrying another woman. After a moment of deep conflict, she gave him a subtle signal with her hand, a sign that only he would understand. No one knew what __(27)__. After seeing this gesture, the young man slowly approached one of the doors. All the onlookers waited __(28)__ as he leaned forward to open it....

All the onlookers waited __(28)__ as he leaned forward to open it....$r$, $r$["with bated breath", "all in all", "at a time", "as a whole"]$r$::jsonb, $r$["with bated breath"]$r$::jsonb, $r$正確答案：(A)with bated breath。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "21-28"}$r$::jsonb, $r$4125b557f27b04443f244cb3c1134a20845af13b5cdf8f7c897565a29cb8dee5$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4125b557f27b04443f244cb3c1134a20845af13b5cdf8f7c897565a29cb8dee5$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

As a result, many children are often __(29)__ access to proper schooling.$r$, $r$["granted", "denied", "received", "accepted"]$r$::jsonb, $r$["denied"]$r$::jsonb, $r$正確答案：(B)denied。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$b330c4ef5d977ae9d5cc708554901bbd24e85ae7188690470ea2460ac7abe4c6$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b330c4ef5d977ae9d5cc708554901bbd24e85ae7188690470ea2460ac7abe4c6$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

__(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools!$r$, $r$["Suddenly", "Directly", "Fortunately", "Additionally"]$r$::jsonb, $r$["Fortunately"]$r$::jsonb, $r$正確答案：(C)Fortunately。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$025d00fe95d5fdbe89741ef33be466df8c44000271bff6ff191bb534bb2b3b0d$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$025d00fe95d5fdbe89741ef33be466df8c44000271bff6ff191bb534bb2b3b0d$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

The design of the boats is based on __(31)__ of traditional local wooden boats called noka.$r$, $r$["what", "this", "those", "that"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(D)that。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$ab473d57f9f756f5c06f1af6ae61fb44ed743aa466f6b77721bf41e8ca7ab360$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ab473d57f9f756f5c06f1af6ae61fb44ed743aa466f6b77721bf41e8ca7ab360$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

Inside each boat, __(32)__, are tables, chairs, and internet-connected computers.$r$, $r$["small as it may be", "as big as possible", "despite being huge", "though it is"]$r$::jsonb, $r$["small as it may be"]$r$::jsonb, $r$正確答案：(A)small as it may be。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$0b66e2f3fcbd917085e1d9a8710917d20eb2b0566f9f8505c20104daae8f055f$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b66e2f3fcbd917085e1d9a8710917d20eb2b0566f9f8505c20104daae8f055f$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

On top of the boat is a weatherproof roof __(33)__ by arched metal beams.$r$, $r$["held up", "hold up", "which held up", "holding up"]$r$::jsonb, $r$["held up"]$r$::jsonb, $r$正確答案：(A)held up。$r$, $r${"paperNumber": 33, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$b5a704ab5b1bcb117f819c44db58e8bce6d0aaba1382e297d1fe0bd0d91a7456$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b5a704ab5b1bcb117f819c44db58e8bce6d0aaba1382e297d1fe0bd0d91a7456$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom.$r$, $r$["for", "is", "are", "being"]$r$::jsonb, $r$["are"]$r$::jsonb, $r$正確答案：(C)are。$r$, $r${"paperNumber": 34, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$def3ccc0421ea99c011ba97173360f9529250f77820b10c08557792a3a0c18e3$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$def3ccc0421ea99c011ba97173360f9529250f77820b10c08557792a3a0c18e3$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects.$r$, $r$["in terms of", "aside from", "in spite of", "none but"]$r$::jsonb, $r$["aside from"]$r$::jsonb, $r$正確答案：(B)aside from。$r$, $r${"paperNumber": 35, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$bccb5e6043f4bf8541a6582960898e94e80c9b668950cbd383ac1ff468ff7fa2$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bccb5e6043f4bf8541a6582960898e94e80c9b668950cbd383ac1ff468ff7fa2$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.$r$, $r$["another", "other", "the other", "all of the"]$r$::jsonb, $r$["another"]$r$::jsonb, $r$正確答案：(A)another。$r$, $r${"paperNumber": 36, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$11872746560f65054b97e4b0bc02ea47fa4385892c9cf9a13b4aac06be3f1544$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$11872746560f65054b97e4b0bc02ea47fa4385892c9cf9a13b4aac06be3f1544$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times.$r$, $r$["will be found", "may find", "be found", "are found"]$r$::jsonb, $r$["be found"]$r$::jsonb, $r$正確答案：(C)be found。$r$, $r${"paperNumber": 37, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$ca5bcf0eb07718c235f24a5e661b5384899e381a3301807d3697bce208dbd2b0$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca5bcf0eb07718c235f24a5e661b5384899e381a3301807d3697bce208dbd2b0$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income.$r$, $r$["whatever", "that", "it", "this"]$r$::jsonb, $r$["it"]$r$::jsonb, $r$正確答案：(C)it。$r$, $r${"paperNumber": 38, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$bda22ac29cf5ca06becf4991b04577033532e109240cf82591b04dd26a040756$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bda22ac29cf5ca06becf4991b04577033532e109240cf82591b04dd26a040756$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income.$r$, $r$["which", "that", "while", "so as to"]$r$::jsonb, $r$["so as to"]$r$::jsonb, $r$正確答案：(D)so as to。$r$, $r${"paperNumber": 39, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$71f27db66692df9603a301c1fe1e619b08b3670e5dc501c72929008636cf7fb8$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$71f27db66692df9603a301c1fe1e619b08b3670e5dc501c72929008636cf7fb8$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 29-40 題】
In Bangladesh, where severe monsoons flood one-third of the country each year, thousands of schools close for months. As a result, many children are often __(29)__ access to proper schooling. __(30)__, an innovative architect named Mohammed Rezwan has come up with an appropriate and bright solution: boat schools! The design of the boats is based on __(31)__ of traditional local wooden boats called noka. Inside each boat, __(32)__, are tables, chairs, and internet-connected computers. On top of the boat is a weatherproof roof __(33)__ by arched metal beams. Each boat school can accommodate as many as thirty students and provide basic education.

Every morning, waiting at the dock near their muddy village __(34)__ the students, prepared to board the floating classroom. They learn environmental topics such as biodiversity and water pollution, __(35)__ traditional subjects. Each session lasts three hours, after which the boat drops students off at their village and picks up __(36)__ thirty students.

It is crucial that solutions __(37)__ to ensure access to education during these challenging times. Floating classrooms benefit both children and adults by providing training in nutrition, health, human rights, and farming techniques. Such training makes __(38)__ possible for the villagers to increase productivity __(39)__ ensure sufficient food and year-round income. The boat school concept has now been adopted by other countries __(40)__ flooding. By equipping communities with essential skills, floating schools help create a more resilient and self-sufficient future.

The boat school concept has now been adopted by other countries __(40)__ flooding.$r$, $r$["in need of", "at risk of", "based on", "by means of"]$r$::jsonb, $r$["at risk of"]$r$::jsonb, $r$正確答案：(B)at risk of。$r$, $r${"paperNumber": 40, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "29-40"}$r$::jsonb, $r$f5b8b4a9d228b5f7563faeade10a395f53aef5c36a546f30a3e3cb90b277fb29$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f5b8b4a9d228b5f7563faeade10a395f53aef5c36a546f30a3e3cb90b277fb29$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Glasses as we know them today have gone through lots of changes. The glasses we have today include temples that hook over our ears. This modern form of glasses was likely invented around 1727 by a British optician named Edward Scarlett. Modern glasses also typically have hinges that allow the temples to be folded for __41__.

Of course, a number of other technological developments have been made since Scarlett's time. As a result, some modern glasses both improve our eyesight and offer other benefits. For instance, safety glasses __42__ scientists' eyes from dangerous chemicals, while sunglasses provide protection from harmful UV rays. Many glasses nowadays also have blue-light filters, __43__ are useful for people who spend lots of time looking at computer screens.

Meanwhile, as glasses became increasingly common, they gradually came to be seen as fashionable. Not surprisingly, famous people played a big part in this transition. As early as the 1960s and '70s, rock singers like John Lennon and Elton John helped make glasses seem cool. More recently, younger celebrities like Emma Watson and Lady Gaga have also sported stylish glasses as fashion __44__.

In short, glasses and our view of them continue to evolve. So, what might the future of eyewear be? With time—and a good pair of glasses—we will surely see.

Modern glasses also typically have hinges that allow the temples to be folded for ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["storage"]$r$::jsonb, $r$正確答案：storage。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["storage"]}], "wordBank": ["(A) storage", "(B) disclosure", "(C) which", "(D) statement", "(E) where", "(AB) shield"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$95d5d4f32140367e64742a0428430528f1edd836ffe256cd5cf44f4a597fb0ad$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$95d5d4f32140367e64742a0428430528f1edd836ffe256cd5cf44f4a597fb0ad$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Glasses as we know them today have gone through lots of changes. The glasses we have today include temples that hook over our ears. This modern form of glasses was likely invented around 1727 by a British optician named Edward Scarlett. Modern glasses also typically have hinges that allow the temples to be folded for __41__.

Of course, a number of other technological developments have been made since Scarlett's time. As a result, some modern glasses both improve our eyesight and offer other benefits. For instance, safety glasses __42__ scientists' eyes from dangerous chemicals, while sunglasses provide protection from harmful UV rays. Many glasses nowadays also have blue-light filters, __43__ are useful for people who spend lots of time looking at computer screens.

Meanwhile, as glasses became increasingly common, they gradually came to be seen as fashionable. Not surprisingly, famous people played a big part in this transition. As early as the 1960s and '70s, rock singers like John Lennon and Elton John helped make glasses seem cool. More recently, younger celebrities like Emma Watson and Lady Gaga have also sported stylish glasses as fashion __44__.

In short, glasses and our view of them continue to evolve. So, what might the future of eyewear be? With time—and a good pair of glasses—we will surely see.

For instance, safety glasses ＿＿＿＿ scientists' eyes from dangerous chemicals, while sunglasses provide protection from harmful UV rays.$r$, $r$[]$r$::jsonb, $r$["shield"]$r$::jsonb, $r$正確答案：shield。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["shield"]}], "wordBank": ["(A) storage", "(B) disclosure", "(C) which", "(D) statement", "(E) where", "(AB) shield"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$02567600ee041e29596169ae486802ed1889949ecf497c9517a56f5dbeecb37b$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$02567600ee041e29596169ae486802ed1889949ecf497c9517a56f5dbeecb37b$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Glasses as we know them today have gone through lots of changes. The glasses we have today include temples that hook over our ears. This modern form of glasses was likely invented around 1727 by a British optician named Edward Scarlett. Modern glasses also typically have hinges that allow the temples to be folded for __41__.

Of course, a number of other technological developments have been made since Scarlett's time. As a result, some modern glasses both improve our eyesight and offer other benefits. For instance, safety glasses __42__ scientists' eyes from dangerous chemicals, while sunglasses provide protection from harmful UV rays. Many glasses nowadays also have blue-light filters, __43__ are useful for people who spend lots of time looking at computer screens.

Meanwhile, as glasses became increasingly common, they gradually came to be seen as fashionable. Not surprisingly, famous people played a big part in this transition. As early as the 1960s and '70s, rock singers like John Lennon and Elton John helped make glasses seem cool. More recently, younger celebrities like Emma Watson and Lady Gaga have also sported stylish glasses as fashion __44__.

In short, glasses and our view of them continue to evolve. So, what might the future of eyewear be? With time—and a good pair of glasses—we will surely see.

Many glasses nowadays also have blue-light filters, ＿＿＿＿ are useful for people who spend lots of time looking at computer screens.$r$, $r$[]$r$::jsonb, $r$["which"]$r$::jsonb, $r$正確答案：which。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["which"]}], "wordBank": ["(A) storage", "(B) disclosure", "(C) which", "(D) statement", "(E) where", "(AB) shield"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$4e391fee5ecbd16424c7caadea4d9f7535b8396236428cf9fc650c0eab191ef0$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e391fee5ecbd16424c7caadea4d9f7535b8396236428cf9fc650c0eab191ef0$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Glasses as we know them today have gone through lots of changes. The glasses we have today include temples that hook over our ears. This modern form of glasses was likely invented around 1727 by a British optician named Edward Scarlett. Modern glasses also typically have hinges that allow the temples to be folded for __41__.

Of course, a number of other technological developments have been made since Scarlett's time. As a result, some modern glasses both improve our eyesight and offer other benefits. For instance, safety glasses __42__ scientists' eyes from dangerous chemicals, while sunglasses provide protection from harmful UV rays. Many glasses nowadays also have blue-light filters, __43__ are useful for people who spend lots of time looking at computer screens.

Meanwhile, as glasses became increasingly common, they gradually came to be seen as fashionable. Not surprisingly, famous people played a big part in this transition. As early as the 1960s and '70s, rock singers like John Lennon and Elton John helped make glasses seem cool. More recently, younger celebrities like Emma Watson and Lady Gaga have also sported stylish glasses as fashion __44__.

In short, glasses and our view of them continue to evolve. So, what might the future of eyewear be? With time—and a good pair of glasses—we will surely see.

More recently, younger celebrities like Emma Watson and Lady Gaga have also sported stylish glasses as fashion ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["statement"]$r$::jsonb, $r$正確答案：statement。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["statement"]}], "wordBank": ["(A) storage", "(B) disclosure", "(C) which", "(D) statement", "(E) where", "(AB) shield"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$b07be15f90a623a1b9475524a6f4047e3e372927f9dbd198dd93b0cca219aba6$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b07be15f90a623a1b9475524a6f4047e3e372927f9dbd198dd93b0cca219aba6$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Have you ever heard about a situation so unjust that you wanted to take matters into your own hands? Assuming responsibility to punish someone you believe has done something bad is called vigilantism, and it happens online all the time. It's especially common on social media platforms, where vigilantes might expose private information, send hateful messages, or try to destroy someone's __45__. While these actions may aim to right a wrong, they can cause serious harm.

A major problem with Internet vigilantism is that it can target innocent people when vigilantes jump to conclusions before getting all the facts. For example, in 2013, a group of Internet users falsely blamed two young men for being __46__ in the Boston Marathon bombing. Their personal details were shared, and people attacked them online even though neither had anything to do with the attack.

Another issue is that the punishment often doesn't fit the crime. Relatively small mistakes, like making an offensive joke or comment, can give rise to huge __47__. Because Internet vigilantes aren't restrained in how they respond, people can wind up losing their jobs or receiving thousands of death threats. This can destroy someone's life over an issue that could have been addressed in a better way.

From a moral __48__, Internet vigilantism raises many questions. Is it right to ruin someone's life without knowing the whole truth? Even if the person has done something wrong, is it fair to humiliate them publicly? It should also be noted that Internet vigilantes can get themselves into legal trouble. In some cases, releasing people's names or addresses—also known as doxing—or threatening them online is against the law.

All in all, while Internet vigilantism may seem like a quick way to seek justice, it often does more harm than good. It's important to think twice before joining an online mob making accusations.

It's especially common on social media platforms, where vigilantes might expose private information, send hateful messages, or try to destroy someone's ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["reputation"]$r$::jsonb, $r$正確答案：reputation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["reputation"]}], "wordBank": ["(A) consequences", "(B) involved", "(C) reputation", "(D) endangered", "(E) perspective"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$8ead59c195f73435719494899dcbee5b7f5fbe28b0c7e9d8da80af7320b8d202$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8ead59c195f73435719494899dcbee5b7f5fbe28b0c7e9d8da80af7320b8d202$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Have you ever heard about a situation so unjust that you wanted to take matters into your own hands? Assuming responsibility to punish someone you believe has done something bad is called vigilantism, and it happens online all the time. It's especially common on social media platforms, where vigilantes might expose private information, send hateful messages, or try to destroy someone's __45__. While these actions may aim to right a wrong, they can cause serious harm.

A major problem with Internet vigilantism is that it can target innocent people when vigilantes jump to conclusions before getting all the facts. For example, in 2013, a group of Internet users falsely blamed two young men for being __46__ in the Boston Marathon bombing. Their personal details were shared, and people attacked them online even though neither had anything to do with the attack.

Another issue is that the punishment often doesn't fit the crime. Relatively small mistakes, like making an offensive joke or comment, can give rise to huge __47__. Because Internet vigilantes aren't restrained in how they respond, people can wind up losing their jobs or receiving thousands of death threats. This can destroy someone's life over an issue that could have been addressed in a better way.

From a moral __48__, Internet vigilantism raises many questions. Is it right to ruin someone's life without knowing the whole truth? Even if the person has done something wrong, is it fair to humiliate them publicly? It should also be noted that Internet vigilantes can get themselves into legal trouble. In some cases, releasing people's names or addresses—also known as doxing—or threatening them online is against the law.

All in all, while Internet vigilantism may seem like a quick way to seek justice, it often does more harm than good. It's important to think twice before joining an online mob making accusations.

For example, in 2013, a group of Internet users falsely blamed two young men for being ＿＿＿＿ in the Boston Marathon bombing.$r$, $r$[]$r$::jsonb, $r$["involved"]$r$::jsonb, $r$正確答案：involved。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["involved"]}], "wordBank": ["(A) consequences", "(B) involved", "(C) reputation", "(D) endangered", "(E) perspective"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$bbb2c51f6b02d1bdde304ff7d3152daa917b62b191d4b96bbae3aea622a81fb8$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bbb2c51f6b02d1bdde304ff7d3152daa917b62b191d4b96bbae3aea622a81fb8$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Have you ever heard about a situation so unjust that you wanted to take matters into your own hands? Assuming responsibility to punish someone you believe has done something bad is called vigilantism, and it happens online all the time. It's especially common on social media platforms, where vigilantes might expose private information, send hateful messages, or try to destroy someone's __45__. While these actions may aim to right a wrong, they can cause serious harm.

A major problem with Internet vigilantism is that it can target innocent people when vigilantes jump to conclusions before getting all the facts. For example, in 2013, a group of Internet users falsely blamed two young men for being __46__ in the Boston Marathon bombing. Their personal details were shared, and people attacked them online even though neither had anything to do with the attack.

Another issue is that the punishment often doesn't fit the crime. Relatively small mistakes, like making an offensive joke or comment, can give rise to huge __47__. Because Internet vigilantes aren't restrained in how they respond, people can wind up losing their jobs or receiving thousands of death threats. This can destroy someone's life over an issue that could have been addressed in a better way.

From a moral __48__, Internet vigilantism raises many questions. Is it right to ruin someone's life without knowing the whole truth? Even if the person has done something wrong, is it fair to humiliate them publicly? It should also be noted that Internet vigilantes can get themselves into legal trouble. In some cases, releasing people's names or addresses—also known as doxing—or threatening them online is against the law.

All in all, while Internet vigilantism may seem like a quick way to seek justice, it often does more harm than good. It's important to think twice before joining an online mob making accusations.

Relatively small mistakes, like making an offensive joke or comment, can give rise to huge ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["consequences"]$r$::jsonb, $r$正確答案：consequences。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["consequences"]}], "wordBank": ["(A) consequences", "(B) involved", "(C) reputation", "(D) endangered", "(E) perspective"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$152e9d315fe4e0195554a950f437a0a96fcf9a443e175b9126974884b7149e10$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$152e9d315fe4e0195554a950f437a0a96fcf9a443e175b9126974884b7149e10$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Have you ever heard about a situation so unjust that you wanted to take matters into your own hands? Assuming responsibility to punish someone you believe has done something bad is called vigilantism, and it happens online all the time. It's especially common on social media platforms, where vigilantes might expose private information, send hateful messages, or try to destroy someone's __45__. While these actions may aim to right a wrong, they can cause serious harm.

A major problem with Internet vigilantism is that it can target innocent people when vigilantes jump to conclusions before getting all the facts. For example, in 2013, a group of Internet users falsely blamed two young men for being __46__ in the Boston Marathon bombing. Their personal details were shared, and people attacked them online even though neither had anything to do with the attack.

Another issue is that the punishment often doesn't fit the crime. Relatively small mistakes, like making an offensive joke or comment, can give rise to huge __47__. Because Internet vigilantes aren't restrained in how they respond, people can wind up losing their jobs or receiving thousands of death threats. This can destroy someone's life over an issue that could have been addressed in a better way.

From a moral __48__, Internet vigilantism raises many questions. Is it right to ruin someone's life without knowing the whole truth? Even if the person has done something wrong, is it fair to humiliate them publicly? It should also be noted that Internet vigilantes can get themselves into legal trouble. In some cases, releasing people's names or addresses—also known as doxing—or threatening them online is against the law.

All in all, while Internet vigilantism may seem like a quick way to seek justice, it often does more harm than good. It's important to think twice before joining an online mob making accusations.

From a moral ＿＿＿＿, Internet vigilantism raises many questions.$r$, $r$[]$r$::jsonb, $r$["perspective"]$r$::jsonb, $r$正確答案：perspective。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["perspective"]}], "wordBank": ["(A) consequences", "(B) involved", "(C) reputation", "(D) endangered", "(E) perspective"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$3c481cb85b036fd22137ed5de9c7d4e8b7ca3225ba369cec0901e52c0cde47b0$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3c481cb85b036fd22137ed5de9c7d4e8b7ca3225ba369cec0901e52c0cde47b0$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

As symbols of the northern wilds, both have earned their place in the cultures of the people who ＿＿＿＿ their icy homes.$r$, $r$[]$r$::jsonb, $r$["share"]$r$::jsonb, $r$正確答案：share。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["share"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$52cab3fe850982e5aae0a76e3617aeac95e28d0e8d8bceabb5fd5957b17871f7$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$52cab3fe850982e5aae0a76e3617aeac95e28d0e8d8bceabb5fd5957b17871f7$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

The species ＿＿＿＿ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms.$r$, $r$[]$r$::jsonb, $r$["includes"]$r$::jsonb, $r$正確答案：includes。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["includes"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$759e9c20971d5036d8064ad05a5da1063be2cebc5ec0c9942112f926e7e54904$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$759e9c20971d5036d8064ad05a5da1063be2cebc5ec0c9942112f926e7e54904$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

Their range covers the cooler regions of North America and Eurasia, where they ＿＿＿＿ in forests, lakes, and marshes.$r$, $r$[]$r$::jsonb, $r$["thrive"]$r$::jsonb, $r$正確答案：thrive。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["thrive"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$a899012f5edf6810ad28256b64eadd4aacd66b0272980415526adb5b310106c6$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a899012f5edf6810ad28256b64eadd4aacd66b0272980415526adb5b310106c6$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["rivals"]$r$::jsonb, $r$正確答案：rivals。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["rivals"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$312736f8522b777b7b82cb49ebd24764054410b28a53ab3d7f8fe5d0b8f7e818$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$312736f8522b777b7b82cb49ebd24764054410b28a53ab3d7f8fe5d0b8f7e818$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to ＿＿＿＿ a baby's sex.$r$, $r$[]$r$::jsonb, $r$["predict"]$r$::jsonb, $r$正確答案：predict。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["predict"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$a39eb5591473cda8492ba90df28b0cb67ade893d4fc371e465c377f88170d091$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a39eb5591473cda8492ba90df28b0cb67ade893d4fc371e465c377f88170d091$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

Reindeer are remarkable animals well-adapted to the ＿＿＿＿ and extreme Arctic climates they inhabit.$r$, $r$[]$r$::jsonb, $r$["harsh"]$r$::jsonb, $r$正確答案：harsh。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["harsh"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$580678e2757bee66754f8da22c79abd908a6f72385f58ee371923efca0ef8f0d$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$580678e2757bee66754f8da22c79abd908a6f72385f58ee371923efca0ef8f0d$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

Forest reindeer stay in or near forests year-round, ＿＿＿＿ tundra reindeer graze open land in summer and migrate to forests in winter.$r$, $r$[]$r$::jsonb, $r$["whereas"]$r$::jsonb, $r$正確答案：whereas。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["whereas"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$bd3206c59bc6852864bcb8470ab86f11750b047f5aefde94f54b9eed96a03e29$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bd3206c59bc6852864bcb8470ab86f11750b047f5aefde94f54b9eed96a03e29$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-56 題】
Majestic and tough, moose and reindeer are two fascinating members of the deer family. As symbols of the northern wilds, both have earned their place in the cultures of the people who __49__ their icy homes.

The mighty moose, known as the elk in Europe, is the largest member of the deer family. The species __50__ several subspecies, with the biggest standing two meters tall at the shoulder and weighing an impressive 600 kilograms. Their range covers the cooler regions of North America and Eurasia, where they __51__ in forests, lakes, and marshes. Moose are generally solitary, though they seek company during the September mating season, when bulls display antlers up to 1.8 meters across to intimidate __52__. Only males grow antlers, but both sexes have a dewlap—a furry flap of skin that hangs from the throat. Males coat it in mud soaked with urine to attract mates.

For northern Native American tribes, the moose symbolizes wisdom, strength, and bravery. Many tribes have unique legends featuring these creatures, and some even use moose bones to __53__ a baby's sex.

Reindeer are remarkable animals well-adapted to the __54__ and extreme Arctic climates they inhabit. The largest wild population is in North America, where they are called caribou, but they also roam Eurasia.

Categorized into forest- and tundra-dwelling subspecies, reindeer can weigh over 250 kilograms and stand 1.2 meters tall at the shoulder. Forest reindeer stay in or near forests year-round, __55__ tundra reindeer graze open land in summer and migrate to forests in winter. Unlike forest reindeer, tundra reindeer form enormous herds of thousands during the October mating season. Both subspecies have cloven hooves and thick coats that turn white in winter and brown in summer.

For thousands of years, reindeer have been __56__ to Indigenous peoples of the Arctic. Groups such as the Inuits of North America and the Samis of Scandinavia and Russia traditionally followed their migration, relying on them for transportation, clothing, and food.

For thousands of years, reindeer have been ＿＿＿＿ to Indigenous peoples of the Arctic.$r$, $r$[]$r$::jsonb, $r$["vital"]$r$::jsonb, $r$正確答案：vital。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["vital"]}], "wordBank": ["(A) thrive", "(B) vital", "(C) includes", "(D) harsh", "(E) rivals", "(AB) whereas", "(AC) predict", "(AD) share", "(AE) therefore", "(BC) extends"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$f478c0024e3cd1c4eaeda6113929304cca9030486301f8fd5e27c9ac27b982d1$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f478c0024e3cd1c4eaeda6113929304cca9030486301f8fd5e27c9ac27b982d1$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Curry is one of the world's most beloved dishes, combining a unique blend of spices, vegetables, and sometimes meat or fish to create a hearty and flavorful meal. But curry isn't just rich in taste—it also has a deep history. The dish is believed to have originated over three thousand years ago in the northwestern region of the Indian subcontinent. __57__

In India, curries vary by region. North Indian curries tend to be rich and creamy, often incorporating butter, yogurt, or cream. In contrast, South Indian curries are typically spicier and feature ingredients like coconut, tamarind, and curry leaves. While Japan is often associated with sushi, curry is also a staple of Japanese cuisine, with billions of plates consumed each year. The dish was introduced to Japan in the 19th century by British traders. __58__ Japanese curry is milder and slightly sweeter than Indian curries, commonly made with potatoes, carrots, onions, and either pork or chicken.

In the UK, chicken tikka masala is one of the country's most beloved dishes. __59__ While its exact origins are debated, some believe it was created in Glasgow by a Pakistani chef who modified the dish after a customer complained that his chicken was too dry.

__60__ It is often made with spices like turmeric, cumin, and coriander, which are known for their medicinal properties. Turmeric, for example, contains curcumin, a compound that helps reduce inflammation and promote heart health. Many curries also feature garlic and ginger, both of which support the immune system. Additionally, the vegetables in curry provide essential vitamins and fiber, making it a nutritious and well-balanced meal.

With so many varieties to explore, it's no wonder curry remains a global favorite. Whether you prefer it mild or fiery, curry is the ultimate comfort food.

The dish is believed to have originated over three thousand years ago in the northwestern region of the Indian subcontinent. __57__ In India, curries vary by region.$r$, $r$["Curry is a versatile dish that can be customized with a wide range of ingredients, from bold spices to fresh vegetables, making it a perfect comfort food for any season.", "Beyond its delicious taste, curry also offers numerous health benefits.", "This British adaptation of curry features marinated chicken cooked in a creamy, tomato based sauce.", "Over time, it spread across the globe, with many countries embracing and adapting it to their own culinary traditions.", "The Japanese navy, recognizing curry as a nutritious meal for British sailors, decided to incorporate it into their own diet."]$r$::jsonb, $r$["Over time, it spread across the globe, with many countries embracing and adapting it to their own culinary traditions."]$r$::jsonb, $r$正確答案：(D)Over time, it spread across the globe, with many countries embracing and adapting it to their own culinary traditions.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$32bb623191e8ec7a6014402ea9171c773d6815d8e9b4b7a87fed8d4330937413$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$32bb623191e8ec7a6014402ea9171c773d6815d8e9b4b7a87fed8d4330937413$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Curry is one of the world's most beloved dishes, combining a unique blend of spices, vegetables, and sometimes meat or fish to create a hearty and flavorful meal. But curry isn't just rich in taste—it also has a deep history. The dish is believed to have originated over three thousand years ago in the northwestern region of the Indian subcontinent. __57__

In India, curries vary by region. North Indian curries tend to be rich and creamy, often incorporating butter, yogurt, or cream. In contrast, South Indian curries are typically spicier and feature ingredients like coconut, tamarind, and curry leaves. While Japan is often associated with sushi, curry is also a staple of Japanese cuisine, with billions of plates consumed each year. The dish was introduced to Japan in the 19th century by British traders. __58__ Japanese curry is milder and slightly sweeter than Indian curries, commonly made with potatoes, carrots, onions, and either pork or chicken.

In the UK, chicken tikka masala is one of the country's most beloved dishes. __59__ While its exact origins are debated, some believe it was created in Glasgow by a Pakistani chef who modified the dish after a customer complained that his chicken was too dry.

__60__ It is often made with spices like turmeric, cumin, and coriander, which are known for their medicinal properties. Turmeric, for example, contains curcumin, a compound that helps reduce inflammation and promote heart health. Many curries also feature garlic and ginger, both of which support the immune system. Additionally, the vegetables in curry provide essential vitamins and fiber, making it a nutritious and well-balanced meal.

With so many varieties to explore, it's no wonder curry remains a global favorite. Whether you prefer it mild or fiery, curry is the ultimate comfort food.

The dish was introduced to Japan in the 19th century by British traders. __58__ Japanese curry is milder and slightly sweeter than Indian curries, commonly made with potatoes, carrots, onions, and either pork or chicken.$r$, $r$["Curry is a versatile dish that can be customized with a wide range of ingredients, from bold spices to fresh vegetables, making it a perfect comfort food for any season.", "Beyond its delicious taste, curry also offers numerous health benefits.", "This British adaptation of curry features marinated chicken cooked in a creamy, tomato based sauce.", "Over time, it spread across the globe, with many countries embracing and adapting it to their own culinary traditions.", "The Japanese navy, recognizing curry as a nutritious meal for British sailors, decided to incorporate it into their own diet."]$r$::jsonb, $r$["The Japanese navy, recognizing curry as a nutritious meal for British sailors, decided to incorporate it into their own diet."]$r$::jsonb, $r$正確答案：(E)The Japanese navy, recognizing curry as a nutritious meal for British sailors, decided to incorporate it into their own diet.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$503553e970239dc39262109161f7d5fdb2a8f0e86d94e8f035e0b1b2b4033114$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$503553e970239dc39262109161f7d5fdb2a8f0e86d94e8f035e0b1b2b4033114$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Curry is one of the world's most beloved dishes, combining a unique blend of spices, vegetables, and sometimes meat or fish to create a hearty and flavorful meal. But curry isn't just rich in taste—it also has a deep history. The dish is believed to have originated over three thousand years ago in the northwestern region of the Indian subcontinent. __57__

In India, curries vary by region. North Indian curries tend to be rich and creamy, often incorporating butter, yogurt, or cream. In contrast, South Indian curries are typically spicier and feature ingredients like coconut, tamarind, and curry leaves. While Japan is often associated with sushi, curry is also a staple of Japanese cuisine, with billions of plates consumed each year. The dish was introduced to Japan in the 19th century by British traders. __58__ Japanese curry is milder and slightly sweeter than Indian curries, commonly made with potatoes, carrots, onions, and either pork or chicken.

In the UK, chicken tikka masala is one of the country's most beloved dishes. __59__ While its exact origins are debated, some believe it was created in Glasgow by a Pakistani chef who modified the dish after a customer complained that his chicken was too dry.

__60__ It is often made with spices like turmeric, cumin, and coriander, which are known for their medicinal properties. Turmeric, for example, contains curcumin, a compound that helps reduce inflammation and promote heart health. Many curries also feature garlic and ginger, both of which support the immune system. Additionally, the vegetables in curry provide essential vitamins and fiber, making it a nutritious and well-balanced meal.

With so many varieties to explore, it's no wonder curry remains a global favorite. Whether you prefer it mild or fiery, curry is the ultimate comfort food.

In the UK, chicken tikka masala is one of the country's most beloved dishes. __59__ While its exact origins are debated, some believe it was created in Glasgow by a Pakistani chef who modified the dish after a customer complained that his chicken was too dry.$r$, $r$["Curry is a versatile dish that can be customized with a wide range of ingredients, from bold spices to fresh vegetables, making it a perfect comfort food for any season.", "Beyond its delicious taste, curry also offers numerous health benefits.", "This British adaptation of curry features marinated chicken cooked in a creamy, tomato based sauce.", "Over time, it spread across the globe, with many countries embracing and adapting it to their own culinary traditions.", "The Japanese navy, recognizing curry as a nutritious meal for British sailors, decided to incorporate it into their own diet."]$r$::jsonb, $r$["This British adaptation of curry features marinated chicken cooked in a creamy, tomato based sauce."]$r$::jsonb, $r$正確答案：(C)This British adaptation of curry features marinated chicken cooked in a creamy, tomato based sauce.。$r$, $r${"paperNumber": 59, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$098926c608f76658bdde3e868d0d5f4ca399a5fd5a12abe6c35558be4f310709$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$098926c608f76658bdde3e868d0d5f4ca399a5fd5a12abe6c35558be4f310709$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
Curry is one of the world's most beloved dishes, combining a unique blend of spices, vegetables, and sometimes meat or fish to create a hearty and flavorful meal. But curry isn't just rich in taste—it also has a deep history. The dish is believed to have originated over three thousand years ago in the northwestern region of the Indian subcontinent. __57__

In India, curries vary by region. North Indian curries tend to be rich and creamy, often incorporating butter, yogurt, or cream. In contrast, South Indian curries are typically spicier and feature ingredients like coconut, tamarind, and curry leaves. While Japan is often associated with sushi, curry is also a staple of Japanese cuisine, with billions of plates consumed each year. The dish was introduced to Japan in the 19th century by British traders. __58__ Japanese curry is milder and slightly sweeter than Indian curries, commonly made with potatoes, carrots, onions, and either pork or chicken.

In the UK, chicken tikka masala is one of the country's most beloved dishes. __59__ While its exact origins are debated, some believe it was created in Glasgow by a Pakistani chef who modified the dish after a customer complained that his chicken was too dry.

__60__ It is often made with spices like turmeric, cumin, and coriander, which are known for their medicinal properties. Turmeric, for example, contains curcumin, a compound that helps reduce inflammation and promote heart health. Many curries also feature garlic and ginger, both of which support the immune system. Additionally, the vegetables in curry provide essential vitamins and fiber, making it a nutritious and well-balanced meal.

With so many varieties to explore, it's no wonder curry remains a global favorite. Whether you prefer it mild or fiery, curry is the ultimate comfort food.

While its exact origins are debated, some believe it was created in Glasgow by a Pakistani chef who modified the dish after a customer complained that his chicken was too dry. __60__ It is often made with spices like turmeric, cumin, and coriander, which are known for their medicinal properties.$r$, $r$["Curry is a versatile dish that can be customized with a wide range of ingredients, from bold spices to fresh vegetables, making it a perfect comfort food for any season.", "Beyond its delicious taste, curry also offers numerous health benefits.", "This British adaptation of curry features marinated chicken cooked in a creamy, tomato based sauce.", "Over time, it spread across the globe, with many countries embracing and adapting it to their own culinary traditions.", "The Japanese navy, recognizing curry as a nutritious meal for British sailors, decided to incorporate it into their own diet."]$r$::jsonb, $r$["Beyond its delicious taste, curry also offers numerous health benefits."]$r$::jsonb, $r$正確答案：(B)Beyond its delicious taste, curry also offers numerous health benefits.。$r$, $r${"paperNumber": 60, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "57-60"}$r$::jsonb, $r$3e15aee0f5714302d9b48e472041b75ff9d03a0083ec637c4836fbefabb52b42$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3e15aee0f5714302d9b48e472041b75ff9d03a0083ec637c4836fbefabb52b42$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Timbuktu, a legendary city at the gateway to the Sahara Desert, has long symbolized a distant, almost mythical place. Historically, it was a bustling hub where Arab and African merchants gathered to trade salt, gold, cattle, and grain. Even today, caravans continue to cross the desert, bringing rock salt from the northern Sahara, as their ancestors did for centuries.

During its peak in the 16th century, Timbuktu was home to 100,000 people and played a vital role in spreading Islam throughout Africa. It was an intellectual center, housing at least 700,000 manuscripts on subjects such as art, science, and medicine, along with beautifully calligraphed copies of the Qur'an. These texts reflect the depth of African scholarship and the city's rich cultural history.

However, Timbuktu's heritage suffered greatly during the 2012–2013 conflict. Armed groups destroyed significant cultural sites, and at least 4,000 manuscripts from the Ahmed Baba Institute were lost—either burned or stolen. Over 10,000 remained in critical condition. In a remarkable effort to protect their history, Timbuktu's people smuggled over 300,000 manuscripts to Bamako, Mali's capital, while others were hidden in walls or buried. Although they escaped immediate destruction, these invaluable texts now face challenges in long-term preservation.

To safeguard Timbuktu's cultural legacy, UNESCO has worked with local communities on conservation projects. They have helped restore fourteen mausoleums, as well as the Djingareyber and Sidi Yaha mosques, which were deliberately destroyed. The reconstruction was more than a physical task; it was a symbol of reconciliation and community healing. Traditional building methods were used, guided by historical photos and input from elders. Local artisans employed materials like alhor stone, rice stalks, and banco, a mix of clay and straw, ensuring authenticity.

The destruction of Timbuktu's heritage underscored the role of culture in modern conflicts. Extremist groups have targeted religious and historical sites not only in Mali but also in Iraq and Syria. In such cases, restoring heritage is not just a cultural necessity—it is a security and social cohesion issue.

Today, Timbuktu's monuments remain living heritage, central to religious rituals and community life. However, preservation presents challenges: how should heritage evolve while maintaining authenticity? Who is responsible for protecting it? These questions go beyond simply listing sites as World Heritage and require ongoing efforts to support local resilience and traditional practices.

What is the main idea of this passage?$r$, $r$["Extremist groups have long been posing serious threats to the preservation of cultural heritage in Timbuktu.", "Timbuktu is home to precious cultural heritage, both UNESCO and local people strive to preserve.", "The manuscripts from the Ahmed Baba Institute play an important role in spreading Islam in Africa.", "The construction work in Timbuktu will never be complete without using a variety of materials."]$r$::jsonb, $r$["Timbuktu is home to precious cultural heritage, both UNESCO and local people strive to preserve."]$r$::jsonb, $r$正確答案：(B)Timbuktu is home to precious cultural heritage, both UNESCO and local people strive to preserve.。$r$, $r${"paperNumber": 61, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$e03e335bfd65b32a0b38d4681caa4a6007ac9c59de3726665e5891763dba1411$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e03e335bfd65b32a0b38d4681caa4a6007ac9c59de3726665e5891763dba1411$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Timbuktu, a legendary city at the gateway to the Sahara Desert, has long symbolized a distant, almost mythical place. Historically, it was a bustling hub where Arab and African merchants gathered to trade salt, gold, cattle, and grain. Even today, caravans continue to cross the desert, bringing rock salt from the northern Sahara, as their ancestors did for centuries.

During its peak in the 16th century, Timbuktu was home to 100,000 people and played a vital role in spreading Islam throughout Africa. It was an intellectual center, housing at least 700,000 manuscripts on subjects such as art, science, and medicine, along with beautifully calligraphed copies of the Qur'an. These texts reflect the depth of African scholarship and the city's rich cultural history.

However, Timbuktu's heritage suffered greatly during the 2012–2013 conflict. Armed groups destroyed significant cultural sites, and at least 4,000 manuscripts from the Ahmed Baba Institute were lost—either burned or stolen. Over 10,000 remained in critical condition. In a remarkable effort to protect their history, Timbuktu's people smuggled over 300,000 manuscripts to Bamako, Mali's capital, while others were hidden in walls or buried. Although they escaped immediate destruction, these invaluable texts now face challenges in long-term preservation.

To safeguard Timbuktu's cultural legacy, UNESCO has worked with local communities on conservation projects. They have helped restore fourteen mausoleums, as well as the Djingareyber and Sidi Yaha mosques, which were deliberately destroyed. The reconstruction was more than a physical task; it was a symbol of reconciliation and community healing. Traditional building methods were used, guided by historical photos and input from elders. Local artisans employed materials like alhor stone, rice stalks, and banco, a mix of clay and straw, ensuring authenticity.

The destruction of Timbuktu's heritage underscored the role of culture in modern conflicts. Extremist groups have targeted religious and historical sites not only in Mali but also in Iraq and Syria. In such cases, restoring heritage is not just a cultural necessity—it is a security and social cohesion issue.

Today, Timbuktu's monuments remain living heritage, central to religious rituals and community life. However, preservation presents challenges: how should heritage evolve while maintaining authenticity? Who is responsible for protecting it? These questions go beyond simply listing sites as World Heritage and require ongoing efforts to support local resilience and traditional practices.

Which of the following does the pronoun they in paragraph 3 refer to?$r$, $r$["Timbuktu's residents", "Armed groups", "Cultural sites", "Manuscripts"]$r$::jsonb, $r$["Manuscripts"]$r$::jsonb, $r$正確答案：(D)Manuscripts。$r$, $r${"paperNumber": 62, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$8e864a34890e810aaaed3f03ce6fa915bfe0b84c075d48d2d0ca9f2a5ef9b3dc$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8e864a34890e810aaaed3f03ce6fa915bfe0b84c075d48d2d0ca9f2a5ef9b3dc$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Timbuktu, a legendary city at the gateway to the Sahara Desert, has long symbolized a distant, almost mythical place. Historically, it was a bustling hub where Arab and African merchants gathered to trade salt, gold, cattle, and grain. Even today, caravans continue to cross the desert, bringing rock salt from the northern Sahara, as their ancestors did for centuries.

During its peak in the 16th century, Timbuktu was home to 100,000 people and played a vital role in spreading Islam throughout Africa. It was an intellectual center, housing at least 700,000 manuscripts on subjects such as art, science, and medicine, along with beautifully calligraphed copies of the Qur'an. These texts reflect the depth of African scholarship and the city's rich cultural history.

However, Timbuktu's heritage suffered greatly during the 2012–2013 conflict. Armed groups destroyed significant cultural sites, and at least 4,000 manuscripts from the Ahmed Baba Institute were lost—either burned or stolen. Over 10,000 remained in critical condition. In a remarkable effort to protect their history, Timbuktu's people smuggled over 300,000 manuscripts to Bamako, Mali's capital, while others were hidden in walls or buried. Although they escaped immediate destruction, these invaluable texts now face challenges in long-term preservation.

To safeguard Timbuktu's cultural legacy, UNESCO has worked with local communities on conservation projects. They have helped restore fourteen mausoleums, as well as the Djingareyber and Sidi Yaha mosques, which were deliberately destroyed. The reconstruction was more than a physical task; it was a symbol of reconciliation and community healing. Traditional building methods were used, guided by historical photos and input from elders. Local artisans employed materials like alhor stone, rice stalks, and banco, a mix of clay and straw, ensuring authenticity.

The destruction of Timbuktu's heritage underscored the role of culture in modern conflicts. Extremist groups have targeted religious and historical sites not only in Mali but also in Iraq and Syria. In such cases, restoring heritage is not just a cultural necessity—it is a security and social cohesion issue.

Today, Timbuktu's monuments remain living heritage, central to religious rituals and community life. However, preservation presents challenges: how should heritage evolve while maintaining authenticity? Who is responsible for protecting it? These questions go beyond simply listing sites as World Heritage and require ongoing efforts to support local resilience and traditional practices.

Which of following is NOT true according to the passage?$r$, $r$["The restoration of the damaged cultural sites represents communal unity.", "The manuscripts housed in Timbuktu do not contain religious texts.", "Timbuktu used to be where people came to sell and buy commodities.", "Many heritage sites in Mali, Iraq and Syria were destroyed by extremist groups."]$r$::jsonb, $r$["The manuscripts housed in Timbuktu do not contain religious texts."]$r$::jsonb, $r$正確答案：(B)The manuscripts housed in Timbuktu do not contain religious texts.。$r$, $r${"paperNumber": 63, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$31248d10497032ffa2f91628c2f50c590c40d0770418d57a83e982bf517dfae2$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31248d10497032ffa2f91628c2f50c590c40d0770418d57a83e982bf517dfae2$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
Timbuktu, a legendary city at the gateway to the Sahara Desert, has long symbolized a distant, almost mythical place. Historically, it was a bustling hub where Arab and African merchants gathered to trade salt, gold, cattle, and grain. Even today, caravans continue to cross the desert, bringing rock salt from the northern Sahara, as their ancestors did for centuries.

During its peak in the 16th century, Timbuktu was home to 100,000 people and played a vital role in spreading Islam throughout Africa. It was an intellectual center, housing at least 700,000 manuscripts on subjects such as art, science, and medicine, along with beautifully calligraphed copies of the Qur'an. These texts reflect the depth of African scholarship and the city's rich cultural history.

However, Timbuktu's heritage suffered greatly during the 2012–2013 conflict. Armed groups destroyed significant cultural sites, and at least 4,000 manuscripts from the Ahmed Baba Institute were lost—either burned or stolen. Over 10,000 remained in critical condition. In a remarkable effort to protect their history, Timbuktu's people smuggled over 300,000 manuscripts to Bamako, Mali's capital, while others were hidden in walls or buried. Although they escaped immediate destruction, these invaluable texts now face challenges in long-term preservation.

To safeguard Timbuktu's cultural legacy, UNESCO has worked with local communities on conservation projects. They have helped restore fourteen mausoleums, as well as the Djingareyber and Sidi Yaha mosques, which were deliberately destroyed. The reconstruction was more than a physical task; it was a symbol of reconciliation and community healing. Traditional building methods were used, guided by historical photos and input from elders. Local artisans employed materials like alhor stone, rice stalks, and banco, a mix of clay and straw, ensuring authenticity.

The destruction of Timbuktu's heritage underscored the role of culture in modern conflicts. Extremist groups have targeted religious and historical sites not only in Mali but also in Iraq and Syria. In such cases, restoring heritage is not just a cultural necessity—it is a security and social cohesion issue.

Today, Timbuktu's monuments remain living heritage, central to religious rituals and community life. However, preservation presents challenges: how should heritage evolve while maintaining authenticity? Who is responsible for protecting it? These questions go beyond simply listing sites as World Heritage and require ongoing efforts to support local resilience and traditional practices.

Which of the following statements reflects the author's attitude?$r$, $r$["The preservation of Timbuktu's monuments is still faced with challenges.", "Restoring religious and cultural sites in Timbuktu requires multinational efforts.", "Fixing the damaged manuscripts has helped the spread of Islam to other countries.", "The teamwork between UNESCO and the local people will surely make Timbuktu stand forever."]$r$::jsonb, $r$["The preservation of Timbuktu's monuments is still faced with challenges."]$r$::jsonb, $r$正確答案：(A)The preservation of Timbuktu's monuments is still faced with challenges.。$r$, $r${"paperNumber": 64, "paper": "明倫高中 113 學年度第 2 學期二年級第一次期中考英文科試題卷", "source": "minglun-113-2", "group": "61-64"}$r$::jsonb, $r$b2ef0a306730b5ee162e200a399cae0660f1bdcb963a3171375405bdc48860c9$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b2ef0a306730b5ee162e200a399cae0660f1bdcb963a3171375405bdc48860c9$r$);

-- Q65 (fill, 3 blanks (a)(b)(c), 3 pts, image)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 3, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-67 題】
For an invention that appears relatively simple, the bicycle has a surprisingly complex history. In fact, it's not even clear exactly when the first bike was created. While some credit Leonardo da Vinci with coming up with the earliest design in 1493, many scholars now think that drawing was a fake and instead trace the origin of the bicycle back to 19th-century Germany.

It was there that Baron Karl von Drais built his two-wheeled running machine in 1817 as an alternative to traveling by horse. The wooden device required riders to push off the ground with their feet to gain speed and offered no way to steer or stop. It could, however, go quite fast, covering 13 kilometers in less than an hour during its trial run. Around 50 years later, what many consider to be the first modern bicycle was born. This version was propelled by pedals, which, unlike those of today's models, were connected directly to the front wheel. With its wheels fashioned from wood and metal, the design came to be known as "the boneshaker" because it provided an exceptionally rough experience when ridden over the cobblestone streets that were common at the time.

The next step in the bicycle's evolution came in the 1870s with the introduction of the penny-farthing. This name was inspired by the size difference between the wheels, which was compared to the size variation of the bike's two namesake British coins. The huge front wheel meant the rider could travel a longer distance with each turn of the pedals, but it also made the machine difficult and dangerous to use.

Invented by John Kemp Starley in 1885, the safety bicycle quickly replaced the penny-farthing. With the back wheel connected to the pedals by a chain, the model was more efficient and could therefore have two smaller wheels of equal size. The greater stability of this arrangement helped usher in the golden age of cycling.

Since 1885, further innovations have largely been based on the safety bike's basic design. With each improvement, bicycles have gotten faster, lighter, and easier to use. It's no wonder, then, that a growing number of people are embracing them as both a mode of transportation and a form of fun. The versatile bike is the vehicle of our past, present, and future!

Write down 1, 2, or 3 in the boxes below to indicate the correct order in which the bicycles were invented. (a) ＿＿＿＿ (b) ＿＿＿＿ (c) ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["2", "1", "3"]$r$::jsonb, $r$正確答案：(a) 2；(b) 1；(c) 3。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["2"]}, {"hint": "", "points": 1, "answers": ["1"]}, {"hint": "", "points": 1, "answers": ["3"]}], "images": ["/english-1132-first-q65-bicycles.png"], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$681a8a246f0b7582ea929552edb761b955e3fd1e76a66a84846122d9ad43f10c$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$681a8a246f0b7582ea929552edb761b955e3fd1e76a66a84846122d9ad43f10c$r$);

-- Q66 (fill, 2 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-67 題】
For an invention that appears relatively simple, the bicycle has a surprisingly complex history. In fact, it's not even clear exactly when the first bike was created. While some credit Leonardo da Vinci with coming up with the earliest design in 1493, many scholars now think that drawing was a fake and instead trace the origin of the bicycle back to 19th-century Germany.

It was there that Baron Karl von Drais built his two-wheeled running machine in 1817 as an alternative to traveling by horse. The wooden device required riders to push off the ground with their feet to gain speed and offered no way to steer or stop. It could, however, go quite fast, covering 13 kilometers in less than an hour during its trial run. Around 50 years later, what many consider to be the first modern bicycle was born. This version was propelled by pedals, which, unlike those of today's models, were connected directly to the front wheel. With its wheels fashioned from wood and metal, the design came to be known as "the boneshaker" because it provided an exceptionally rough experience when ridden over the cobblestone streets that were common at the time.

The next step in the bicycle's evolution came in the 1870s with the introduction of the penny-farthing. This name was inspired by the size difference between the wheels, which was compared to the size variation of the bike's two namesake British coins. The huge front wheel meant the rider could travel a longer distance with each turn of the pedals, but it also made the machine difficult and dangerous to use.

Invented by John Kemp Starley in 1885, the safety bicycle quickly replaced the penny-farthing. With the back wheel connected to the pedals by a chain, the model was more efficient and could therefore have two smaller wheels of equal size. The greater stability of this arrangement helped usher in the golden age of cycling.

Since 1885, further innovations have largely been based on the safety bike's basic design. With each improvement, bicycles have gotten faster, lighter, and easier to use. It's no wonder, then, that a growing number of people are embracing them as both a mode of transportation and a form of fun. The versatile bike is the vehicle of our past, present, and future!

John Kemp Starley's safety bicycle quickly replaced the penny-farthing because its equally-sized wheels provided ＿＿＿＿, preventing cyclists from falling over and keeping them safe.$r$, $r$[]$r$::jsonb, $r$["greater stability"]$r$::jsonb, $r$正確答案：greater stability。$r$, $r${"blanks": [{"hint": "", "points": 2, "answers": ["greater stability"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$f16dabeb71362d8ce3d05a86b7ec67e58d458004662514264b9d004b4d830920$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f16dabeb71362d8ce3d05a86b7ec67e58d458004662514264b9d004b4d830920$r$);

-- Q67 (multiple, pick 3 of 5, 3 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 3, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 65-67 題】
For an invention that appears relatively simple, the bicycle has a surprisingly complex history. In fact, it's not even clear exactly when the first bike was created. While some credit Leonardo da Vinci with coming up with the earliest design in 1493, many scholars now think that drawing was a fake and instead trace the origin of the bicycle back to 19th-century Germany.

It was there that Baron Karl von Drais built his two-wheeled running machine in 1817 as an alternative to traveling by horse. The wooden device required riders to push off the ground with their feet to gain speed and offered no way to steer or stop. It could, however, go quite fast, covering 13 kilometers in less than an hour during its trial run. Around 50 years later, what many consider to be the first modern bicycle was born. This version was propelled by pedals, which, unlike those of today's models, were connected directly to the front wheel. With its wheels fashioned from wood and metal, the design came to be known as "the boneshaker" because it provided an exceptionally rough experience when ridden over the cobblestone streets that were common at the time.

The next step in the bicycle's evolution came in the 1870s with the introduction of the penny-farthing. This name was inspired by the size difference between the wheels, which was compared to the size variation of the bike's two namesake British coins. The huge front wheel meant the rider could travel a longer distance with each turn of the pedals, but it also made the machine difficult and dangerous to use.

Invented by John Kemp Starley in 1885, the safety bicycle quickly replaced the penny-farthing. With the back wheel connected to the pedals by a chain, the model was more efficient and could therefore have two smaller wheels of equal size. The greater stability of this arrangement helped usher in the golden age of cycling.

Since 1885, further innovations have largely been based on the safety bike's basic design. With each improvement, bicycles have gotten faster, lighter, and easier to use. It's no wonder, then, that a growing number of people are embracing them as both a mode of transportation and a form of fun. The versatile bike is the vehicle of our past, present, and future!

According to the passage, which of the following statements are true? There may be more than one answer.$r$, $r$["The penny and the farthing were British coins of different sizes.", "Some people nowadays consider biking a form of recreational activity.", "Modern bicycles are most similar to the one created by John Kemp Starley.", "It has been confirmed that Leonardo da Vinci is the inventor of the bicycle.", "Karl von Drais's invention was called \"the boneshaker\" because it cannot be steered."]$r$::jsonb, $r$["The penny and the farthing were British coins of different sizes.", "Some people nowadays consider biking a form of recreational activity.", "Modern bicycles are most similar to the one created by John Kemp Starley."]$r$::jsonb, $r$正確答案：(A)The penny and the farthing were British coins of different sizes.；(B)Some people nowadays consider biking a form of recreational activity.；(C)Modern bicycles are most similar to the one created by John Kemp Starley.。$r$, $r${"pickCount": 3, "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$0821e6cab36e997fa0741f6289960990390df566122d5d671d7f86acea201c6f$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0821e6cab36e997fa0741f6289960990390df566122d5d671d7f86acea201c6f$r$);

-- Q68 (Vocabulary 68, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$New research suggests that loneliness and social ＿＿＿＿ can increase the risk of early death by 50 percent. Thus, people who feel alone and disconnected may have a higher chance of dying sooner.$r$, $r$[]$r$::jsonb, $r$["isolation"]$r$::jsonb, $r$正確答案：isolation。$r$, $r${"blanks": [{"hint": "i___n", "points": 1, "answers": ["isolation"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$52d645efbe30841d3cd50a964d70fbd79e8f6e33e35a4ab8b6374dd906de3bcf$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$52d645efbe30841d3cd50a964d70fbd79e8f6e33e35a4ab8b6374dd906de3bcf$r$);

-- Q69 (Vocabulary 69, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The twin brothers wore ＿＿＿＿ outfits to avoid being recognized individually.$r$, $r$[]$r$::jsonb, $r$["identical"]$r$::jsonb, $r$正確答案：identical。$r$, $r${"blanks": [{"hint": "i___l", "points": 1, "answers": ["identical"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$fd16f3e9d56bed8613f10c8f0b529de494a2c3d12429916a1a0f9475d61f5fa6$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fd16f3e9d56bed8613f10c8f0b529de494a2c3d12429916a1a0f9475d61f5fa6$r$);

-- Q70 (Vocabulary 70, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The study found that the disease ＿＿＿＿ affects older adults, which means it can impact all ages, but most cases are in people aged 60 and above.$r$, $r$[]$r$::jsonb, $r$["primarily"]$r$::jsonb, $r$正確答案：primarily。$r$, $r${"blanks": [{"hint": "p___ily", "points": 1, "answers": ["primarily"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$17bcc4ad0ed0f95b5597ad64739fa1d0b6503667f10392b299710c6495e1d220$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$17bcc4ad0ed0f95b5597ad64739fa1d0b6503667f10392b299710c6495e1d220$r$);

-- Q71 (Vocabulary 71, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The movie was ＿＿＿＿ onto a big outdoor screen for the audience. The bright and clear images enabled everyone, even those far away, to see the scenes.$r$, $r$[]$r$::jsonb, $r$["projected"]$r$::jsonb, $r$正確答案：projected。$r$, $r${"blanks": [{"hint": "p___ted", "points": 1, "answers": ["projected"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$57c6734ecd78d748afee0be49bf4866ac1d85c9529d0e6e08ae9dd42343fe972$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$57c6734ecd78d748afee0be49bf4866ac1d85c9529d0e6e08ae9dd42343fe972$r$);

-- Q72 (Vocabulary 72, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$After years of living abroad, she finally gained permanent ＿＿＿＿ in the country, meaning she was officially allowed to stay there forever.$r$, $r$[]$r$::jsonb, $r$["residence"]$r$::jsonb, $r$正確答案：residence。$r$, $r${"blanks": [{"hint": "r___e", "points": 1, "answers": ["residence"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$b9aace0cb560c18204f6babb90382dc8a954e5beeb4fdf4b5ff84de03dd2758b$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b9aace0cb560c18204f6babb90382dc8a954e5beeb4fdf4b5ff84de03dd2758b$r$);

-- Q73 (Vocabulary 73, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The young filmmaker, recognized as a ＿＿＿＿ talent in the industry, won an international award for her groundbreaking documentary.$r$, $r$[]$r$::jsonb, $r$["promising"]$r$::jsonb, $r$正確答案：promising。$r$, $r${"blanks": [{"hint": "p___g", "points": 1, "answers": ["promising"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$6de653462ca183fed1a5874391c2f41a103304ff6fc0acab49c036a06ca6a5eb$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6de653462ca183fed1a5874391c2f41a103304ff6fc0acab49c036a06ca6a5eb$r$);

-- Q74 (Vocabulary 74, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The two candidates presented ＿＿＿＿ views on healthcare reform during the debate. Their opinions were so different that they completely disagreed with each other.$r$, $r$[]$r$::jsonb, $r$["opposite"]$r$::jsonb, $r$正確答案：opposite。$r$, $r${"blanks": [{"hint": "o___e", "points": 1, "answers": ["opposite"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$00a65721a587b08ac4b44b38ef3c1c83795399ff4d5bff152827ce5cdd28eed8$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$00a65721a587b08ac4b44b38ef3c1c83795399ff4d5bff152827ce5cdd28eed8$r$);

-- Q75 (Vocabulary 75, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Rising inflation has put many families under ＿＿＿＿ stress, making it harder for them to manage their money as prices go up.$r$, $r$[]$r$::jsonb, $r$["financial"]$r$::jsonb, $r$正確答案：financial。$r$, $r${"blanks": [{"hint": "f___l", "points": 1, "answers": ["financial"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$feb2285f75d6e97a9489b7b4be71b0773c9086610a19828525cb1af4299bc54b$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$feb2285f75d6e97a9489b7b4be71b0773c9086610a19828525cb1af4299bc54b$r$);

-- Q76 (Vocabulary 76, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Public health officials emphasized the importance of good ＿＿＿＿ to prevent infections, as keeping clean is essential to stopping the spread of illness.$r$, $r$[]$r$::jsonb, $r$["hygiene"]$r$::jsonb, $r$正確答案：hygiene。$r$, $r${"blanks": [{"hint": "h___e", "points": 1, "answers": ["hygiene"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$1e269bc4d770cb6ba29968e45c6aec5c3a70b4dac8a155e695bf507360289705$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1e269bc4d770cb6ba29968e45c6aec5c3a70b4dac8a155e695bf507360289705$r$);

-- Q77 (Vocabulary 77, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The country's beautiful ＿＿＿＿ landscape, with mountains, rivers, forests, and beaches, attracts many tourists each year.$r$, $r$[]$r$::jsonb, $r$["geographical"]$r$::jsonb, $r$正確答案：geographical。$r$, $r${"blanks": [{"hint": "g___l", "points": 1, "answers": ["geographical"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$3779b301d770fac6e648593b63be57d7f9f4ff04013db3cc691ca2049e52f41f$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3779b301d770fac6e648593b63be57d7f9f4ff04013db3cc691ca2049e52f41f$r$);

-- Q78 (Vocabulary 78, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$＿＿＿＿, the peace talks between the two nations failed to reach a lasting agreement. In the end, both sides could not agree on a long-term solution.$r$, $r$[]$r$::jsonb, $r$["Ultimately"]$r$::jsonb, $r$正確答案：Ultimately。$r$, $r${"blanks": [{"hint": "U___ely", "points": 1, "answers": ["Ultimately"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$1266710ed807750538c1e5714b08d31126ce3607bec7cb44c77e8fb3c076f4fe$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1266710ed807750538c1e5714b08d31126ce3607bec7cb44c77e8fb3c076f4fe$r$);

-- Q79 (Vocabulary 79, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Students are ＿＿＿＿ about the upcoming university entrance exams because of new grading rules. They are worried about how these changes will affect their scores and future chances.$r$, $r$[]$r$::jsonb, $r$["anxious"]$r$::jsonb, $r$正確答案：anxious。$r$, $r${"blanks": [{"hint": "a___s", "points": 1, "answers": ["anxious"]}], "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$a0bd44ec52c012b6681a69305e10adb03f461e3709b2be2e14ac7a34ef1a231f$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a0bd44ec52c012b6681a69305e10adb03f461e3709b2be2e14ac7a34ef1a231f$r$);

-- Q80 (Translation 1)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$如果老闆知道這個問題有多嚴重，他一定會要求每個員工加班來修正它，不會考慮他們是否願意。(4%) (If...knew...)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$If the boss knew how serious the problem is, he would surely ask that every employee work overtime to fix it without considering if they are willing to.$r$, $r${"referenceAnswer": "If the boss knew how serious the problem is, he would surely ask that every employee work overtime to fix it without considering if they are willing to.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$00449832176719ddf510fea7dafe23b393d9b43e389a963490e1bb13996297a3$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$00449832176719ddf510fea7dafe23b393d9b43e389a963490e1bb13996297a3$r$);

-- Q81 (Translation 2)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L1-L3；Review 1；All+雜誌二月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$雖然這個要求聽起來合理，但同樣的情況發生在員工身上就行不通。所以，從不同觀點來看待事情是重要的。(As...as the demand...) (4%)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$As reasonable as the demand sounds, it doesn't work when the same situation happens to the employers. Therefore, it is important to see things from a different perspective.$r$, $r${"referenceAnswer": "As reasonable as the demand sounds, it doesn't work when the same situation happens to the employers. Therefore, it is important to see things from a different perspective.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高二 下學期 第一次段考"}$r$::jsonb, $r$a8ec58f009cdbaa17a1a4519f81661e6432755ab9f5da6207abf7e6a5f4ffbd3$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a8ec58f009cdbaa17a1a4519f81661e6432755ab9f5da6207abf7e6a5f4ffbd3$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$396bbe2feed8ecbea66fdecc721d9313c21803de511cbba9af7b15f4678523e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7824fa34e95c2e20c437836138ce7aa621d2ef2b1ec9012b670cf62637624111$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$209e0ab512d6a6dbf89151ec071ab659965fe08d4f4edc97f1561093fb076fab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bdab03820772083fd6faffe424cdf3107cd7a53dbadeea59388f7995f0ca0e02$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67d2be1c7502d5f99e7a2cc4495550f755e3af1e3de8fe0d08240fa94a547952$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d912efdf60b4e832dda3f533696d149c47117ba7a3ac19ac2916c768cc98ec9d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4977be9a1af2da763d685ebaa85b1a6e0bc27fb3419966336af5b511d93562c7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$db11ae460edda90550c22d424e321a980ef723fc308c44fb98ff773de6a349cd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$949546252f19efa71564620f8bc7f3f88af28ee339629950ea196151e2a8ec20$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$91e4951313e96c75cdf373c401d51146343178fd6f33b53312a622b3cde31382$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e9aa8081e1953e59496a51ffc70865618a36b24d04ce3453267d3bf8c12bb8cb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f9f948db6e4c9d9ec75710be9d626f4792e9e5668553da21688fdf88a8aed05c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e4aeabce93fac3a95ab757e50dd72401c90f8d952c2e585de51cf284a606d3f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0eb262afbf1dc42ea8d5c23e5bac8cbdfb1e8de012fe1b0b728b28eb8750237d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$444e2900e13b3c687db4f52a62fc0430b8c0d0dad8f59159c8e30fe7710a2d23$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5b377053a9f0edd435ba4ade43020762da5847b95097f8c42e4b3128edc406fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cdd2fb0b88c6e88a46e43719e9260d066c7642752fedbf789297f51f4ca5f778$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da24febccac33873e7cc8713688137ea9751c1babd2225b669e832c3365306ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07ddd5303cf3cfb8128991dbd3827f2fdda78885dc1a355c995e69884efabc6d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b05c3b22ff5aef7095f8b26229426ae9d5bec8c0c66b65c0ba988effb57d77ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fafbce57e1b22dbd62362932deea29ca6815b7401b045c8f6a15ad447ac4af47$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2af5ff07b1290f541e463778dfa45837436eb4fb2b2b9f990ff48187c232caa5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c13f09744dcd3c25f6db935ec71610ffea27fecc98a1be1bc13d8985054bd74e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0d09e5ab16a6909b9cafbe6e64efc98b8cfbec98ce6943060b0fcb6e7b82b4a1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d8ec2cee99ae30b132501fef33584d479b17f330f33fcd2b0338d0234992fef3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a4c8e5de08b00adde26fb1ea3a361d3a6a1014e4c9b88d557d0ce5d7e6cb6a5b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aff63aa59b36572f76be7adf95ef4b282facace45fa2b364b343df24a0fdca99$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4125b557f27b04443f244cb3c1134a20845af13b5cdf8f7c897565a29cb8dee5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b330c4ef5d977ae9d5cc708554901bbd24e85ae7188690470ea2460ac7abe4c6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$025d00fe95d5fdbe89741ef33be466df8c44000271bff6ff191bb534bb2b3b0d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ab473d57f9f756f5c06f1af6ae61fb44ed743aa466f6b77721bf41e8ca7ab360$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b66e2f3fcbd917085e1d9a8710917d20eb2b0566f9f8505c20104daae8f055f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b5a704ab5b1bcb117f819c44db58e8bce6d0aaba1382e297d1fe0bd0d91a7456$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$def3ccc0421ea99c011ba97173360f9529250f77820b10c08557792a3a0c18e3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bccb5e6043f4bf8541a6582960898e94e80c9b668950cbd383ac1ff468ff7fa2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$11872746560f65054b97e4b0bc02ea47fa4385892c9cf9a13b4aac06be3f1544$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca5bcf0eb07718c235f24a5e661b5384899e381a3301807d3697bce208dbd2b0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bda22ac29cf5ca06becf4991b04577033532e109240cf82591b04dd26a040756$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$71f27db66692df9603a301c1fe1e619b08b3670e5dc501c72929008636cf7fb8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f5b8b4a9d228b5f7563faeade10a395f53aef5c36a546f30a3e3cb90b277fb29$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$95d5d4f32140367e64742a0428430528f1edd836ffe256cd5cf44f4a597fb0ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$02567600ee041e29596169ae486802ed1889949ecf497c9517a56f5dbeecb37b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e391fee5ecbd16424c7caadea4d9f7535b8396236428cf9fc650c0eab191ef0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b07be15f90a623a1b9475524a6f4047e3e372927f9dbd198dd93b0cca219aba6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8ead59c195f73435719494899dcbee5b7f5fbe28b0c7e9d8da80af7320b8d202$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bbb2c51f6b02d1bdde304ff7d3152daa917b62b191d4b96bbae3aea622a81fb8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$152e9d315fe4e0195554a950f437a0a96fcf9a443e175b9126974884b7149e10$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c481cb85b036fd22137ed5de9c7d4e8b7ca3225ba369cec0901e52c0cde47b0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$52cab3fe850982e5aae0a76e3617aeac95e28d0e8d8bceabb5fd5957b17871f7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$759e9c20971d5036d8064ad05a5da1063be2cebc5ec0c9942112f926e7e54904$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a899012f5edf6810ad28256b64eadd4aacd66b0272980415526adb5b310106c6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$312736f8522b777b7b82cb49ebd24764054410b28a53ab3d7f8fe5d0b8f7e818$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a39eb5591473cda8492ba90df28b0cb67ade893d4fc371e465c377f88170d091$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$580678e2757bee66754f8da22c79abd908a6f72385f58ee371923efca0ef8f0d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bd3206c59bc6852864bcb8470ab86f11750b047f5aefde94f54b9eed96a03e29$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f478c0024e3cd1c4eaeda6113929304cca9030486301f8fd5e27c9ac27b982d1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$32bb623191e8ec7a6014402ea9171c773d6815d8e9b4b7a87fed8d4330937413$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$503553e970239dc39262109161f7d5fdb2a8f0e86d94e8f035e0b1b2b4033114$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$098926c608f76658bdde3e868d0d5f4ca399a5fd5a12abe6c35558be4f310709$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3e15aee0f5714302d9b48e472041b75ff9d03a0083ec637c4836fbefabb52b42$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e03e335bfd65b32a0b38d4681caa4a6007ac9c59de3726665e5891763dba1411$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8e864a34890e810aaaed3f03ce6fa915bfe0b84c075d48d2d0ca9f2a5ef9b3dc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31248d10497032ffa2f91628c2f50c590c40d0770418d57a83e982bf517dfae2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b2ef0a306730b5ee162e200a399cae0660f1bdcb963a3171375405bdc48860c9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$681a8a246f0b7582ea929552edb761b955e3fd1e76a66a84846122d9ad43f10c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f16dabeb71362d8ce3d05a86b7ec67e58d458004662514264b9d004b4d830920$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0821e6cab36e997fa0741f6289960990390df566122d5d671d7f86acea201c6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$52d645efbe30841d3cd50a964d70fbd79e8f6e33e35a4ab8b6374dd906de3bcf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fd16f3e9d56bed8613f10c8f0b529de494a2c3d12429916a1a0f9475d61f5fa6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$17bcc4ad0ed0f95b5597ad64739fa1d0b6503667f10392b299710c6495e1d220$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$57c6734ecd78d748afee0be49bf4866ac1d85c9529d0e6e08ae9dd42343fe972$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b9aace0cb560c18204f6babb90382dc8a954e5beeb4fdf4b5ff84de03dd2758b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6de653462ca183fed1a5874391c2f41a103304ff6fc0acab49c036a06ca6a5eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$00a65721a587b08ac4b44b38ef3c1c83795399ff4d5bff152827ce5cdd28eed8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$feb2285f75d6e97a9489b7b4be71b0773c9086610a19828525cb1af4299bc54b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1e269bc4d770cb6ba29968e45c6aec5c3a70b4dac8a155e695bf507360289705$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3779b301d770fac6e648593b63be57d7f9f4ff04013db3cc691ca2049e52f41f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1266710ed807750538c1e5714b08d31126ce3607bec7cb44c77e8fb3c076f4fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a0bd44ec52c012b6681a69305e10adb03f461e3709b2be2e14ac7a34ef1a231f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$00449832176719ddf510fea7dafe23b393d9b43e389a963490e1bb13996297a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$87ee327d-cf54-46f8-835e-0dde267b452b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:d851f297-8fba-4ca2-bd09-3cecf2721ca2", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a8ec58f009cdbaa17a1a4519f81661e6432755ab9f5da6207abf7e6a5f4ffbd3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$396bbe2feed8ecbea66fdecc721d9313c21803de511cbba9af7b15f4678523e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7824fa34e95c2e20c437836138ce7aa621d2ef2b1ec9012b670cf62637624111$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$209e0ab512d6a6dbf89151ec071ab659965fe08d4f4edc97f1561093fb076fab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bdab03820772083fd6faffe424cdf3107cd7a53dbadeea59388f7995f0ca0e02$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67d2be1c7502d5f99e7a2cc4495550f755e3af1e3de8fe0d08240fa94a547952$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d912efdf60b4e832dda3f533696d149c47117ba7a3ac19ac2916c768cc98ec9d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4977be9a1af2da763d685ebaa85b1a6e0bc27fb3419966336af5b511d93562c7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$db11ae460edda90550c22d424e321a980ef723fc308c44fb98ff773de6a349cd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$949546252f19efa71564620f8bc7f3f88af28ee339629950ea196151e2a8ec20$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$91e4951313e96c75cdf373c401d51146343178fd6f33b53312a622b3cde31382$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e9aa8081e1953e59496a51ffc70865618a36b24d04ce3453267d3bf8c12bb8cb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f9f948db6e4c9d9ec75710be9d626f4792e9e5668553da21688fdf88a8aed05c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e4aeabce93fac3a95ab757e50dd72401c90f8d952c2e585de51cf284a606d3f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0eb262afbf1dc42ea8d5c23e5bac8cbdfb1e8de012fe1b0b728b28eb8750237d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$444e2900e13b3c687db4f52a62fc0430b8c0d0dad8f59159c8e30fe7710a2d23$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5b377053a9f0edd435ba4ade43020762da5847b95097f8c42e4b3128edc406fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cdd2fb0b88c6e88a46e43719e9260d066c7642752fedbf789297f51f4ca5f778$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da24febccac33873e7cc8713688137ea9751c1babd2225b669e832c3365306ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07ddd5303cf3cfb8128991dbd3827f2fdda78885dc1a355c995e69884efabc6d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b05c3b22ff5aef7095f8b26229426ae9d5bec8c0c66b65c0ba988effb57d77ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fafbce57e1b22dbd62362932deea29ca6815b7401b045c8f6a15ad447ac4af47$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2af5ff07b1290f541e463778dfa45837436eb4fb2b2b9f990ff48187c232caa5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c13f09744dcd3c25f6db935ec71610ffea27fecc98a1be1bc13d8985054bd74e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0d09e5ab16a6909b9cafbe6e64efc98b8cfbec98ce6943060b0fcb6e7b82b4a1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d8ec2cee99ae30b132501fef33584d479b17f330f33fcd2b0338d0234992fef3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a4c8e5de08b00adde26fb1ea3a361d3a6a1014e4c9b88d557d0ce5d7e6cb6a5b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aff63aa59b36572f76be7adf95ef4b282facace45fa2b364b343df24a0fdca99$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4125b557f27b04443f244cb3c1134a20845af13b5cdf8f7c897565a29cb8dee5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b330c4ef5d977ae9d5cc708554901bbd24e85ae7188690470ea2460ac7abe4c6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$025d00fe95d5fdbe89741ef33be466df8c44000271bff6ff191bb534bb2b3b0d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ab473d57f9f756f5c06f1af6ae61fb44ed743aa466f6b77721bf41e8ca7ab360$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b66e2f3fcbd917085e1d9a8710917d20eb2b0566f9f8505c20104daae8f055f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b5a704ab5b1bcb117f819c44db58e8bce6d0aaba1382e297d1fe0bd0d91a7456$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$def3ccc0421ea99c011ba97173360f9529250f77820b10c08557792a3a0c18e3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bccb5e6043f4bf8541a6582960898e94e80c9b668950cbd383ac1ff468ff7fa2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$11872746560f65054b97e4b0bc02ea47fa4385892c9cf9a13b4aac06be3f1544$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca5bcf0eb07718c235f24a5e661b5384899e381a3301807d3697bce208dbd2b0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bda22ac29cf5ca06becf4991b04577033532e109240cf82591b04dd26a040756$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$71f27db66692df9603a301c1fe1e619b08b3670e5dc501c72929008636cf7fb8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f5b8b4a9d228b5f7563faeade10a395f53aef5c36a546f30a3e3cb90b277fb29$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$95d5d4f32140367e64742a0428430528f1edd836ffe256cd5cf44f4a597fb0ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$02567600ee041e29596169ae486802ed1889949ecf497c9517a56f5dbeecb37b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e391fee5ecbd16424c7caadea4d9f7535b8396236428cf9fc650c0eab191ef0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b07be15f90a623a1b9475524a6f4047e3e372927f9dbd198dd93b0cca219aba6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8ead59c195f73435719494899dcbee5b7f5fbe28b0c7e9d8da80af7320b8d202$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bbb2c51f6b02d1bdde304ff7d3152daa917b62b191d4b96bbae3aea622a81fb8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$152e9d315fe4e0195554a950f437a0a96fcf9a443e175b9126974884b7149e10$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c481cb85b036fd22137ed5de9c7d4e8b7ca3225ba369cec0901e52c0cde47b0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$52cab3fe850982e5aae0a76e3617aeac95e28d0e8d8bceabb5fd5957b17871f7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$759e9c20971d5036d8064ad05a5da1063be2cebc5ec0c9942112f926e7e54904$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a899012f5edf6810ad28256b64eadd4aacd66b0272980415526adb5b310106c6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$312736f8522b777b7b82cb49ebd24764054410b28a53ab3d7f8fe5d0b8f7e818$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a39eb5591473cda8492ba90df28b0cb67ade893d4fc371e465c377f88170d091$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$580678e2757bee66754f8da22c79abd908a6f72385f58ee371923efca0ef8f0d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bd3206c59bc6852864bcb8470ab86f11750b047f5aefde94f54b9eed96a03e29$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f478c0024e3cd1c4eaeda6113929304cca9030486301f8fd5e27c9ac27b982d1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$32bb623191e8ec7a6014402ea9171c773d6815d8e9b4b7a87fed8d4330937413$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$503553e970239dc39262109161f7d5fdb2a8f0e86d94e8f035e0b1b2b4033114$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$098926c608f76658bdde3e868d0d5f4ca399a5fd5a12abe6c35558be4f310709$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3e15aee0f5714302d9b48e472041b75ff9d03a0083ec637c4836fbefabb52b42$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e03e335bfd65b32a0b38d4681caa4a6007ac9c59de3726665e5891763dba1411$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8e864a34890e810aaaed3f03ce6fa915bfe0b84c075d48d2d0ca9f2a5ef9b3dc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31248d10497032ffa2f91628c2f50c590c40d0770418d57a83e982bf517dfae2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b2ef0a306730b5ee162e200a399cae0660f1bdcb963a3171375405bdc48860c9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$681a8a246f0b7582ea929552edb761b955e3fd1e76a66a84846122d9ad43f10c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f16dabeb71362d8ce3d05a86b7ec67e58d458004662514264b9d004b4d830920$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0821e6cab36e997fa0741f6289960990390df566122d5d671d7f86acea201c6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$52d645efbe30841d3cd50a964d70fbd79e8f6e33e35a4ab8b6374dd906de3bcf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fd16f3e9d56bed8613f10c8f0b529de494a2c3d12429916a1a0f9475d61f5fa6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$17bcc4ad0ed0f95b5597ad64739fa1d0b6503667f10392b299710c6495e1d220$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$57c6734ecd78d748afee0be49bf4866ac1d85c9529d0e6e08ae9dd42343fe972$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b9aace0cb560c18204f6babb90382dc8a954e5beeb4fdf4b5ff84de03dd2758b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6de653462ca183fed1a5874391c2f41a103304ff6fc0acab49c036a06ca6a5eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$00a65721a587b08ac4b44b38ef3c1c83795399ff4d5bff152827ce5cdd28eed8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$feb2285f75d6e97a9489b7b4be71b0773c9086610a19828525cb1af4299bc54b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1e269bc4d770cb6ba29968e45c6aec5c3a70b4dac8a155e695bf507360289705$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3779b301d770fac6e648593b63be57d7f9f4ff04013db3cc691ca2049e52f41f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1266710ed807750538c1e5714b08d31126ce3607bec7cb44c77e8fb3c076f4fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a0bd44ec52c012b6681a69305e10adb03f461e3709b2be2e14ac7a34ef1a231f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$00449832176719ddf510fea7dafe23b393d9b43e389a963490e1bb13996297a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a8ec58f009cdbaa17a1a4519f81661e6432755ab9f5da6207abf7e6a5f4ffbd3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
