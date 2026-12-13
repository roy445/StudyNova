-- 明倫高中 113-2 第一次期中考 英文（高一，113 學年度第 2 學期，一段）：
-- 44 single-choice + 34 fill + 1 multiple + 2 translation questions,
-- auto-scored target_score 80 (translation 0 pts, maxPoints 4 each).
-- Source: Wei's own paper (臺北市立明倫高級中學 113學年度 第2學期
-- 第一次期中考 一年級英文科試題卷；考試範圍：龍騰版第二冊 U1-U3、
-- 4U 3月號雜誌選文五篇＋單字書 CH.11，【試題共 6 頁】，10 頁 PDF =
-- 6 頁試題 + 標準答案表 1 頁 + 空白 1 頁 + 答案卷 1 頁 + 空白 1 頁）。
-- 題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何
-- 題目；答案取自 PDF 第 7 頁標準答案表（Q1-60）與第 9 頁答案卷
-- （Q61-63、拼字 1-16、翻譯 1-2），已逐題核對：60 題單選答案字母皆
-- 對應其選項，16 題文意選填答案皆對應其題組選項銀行，Q62 C+E 對應
-- 五位受訪者。解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、
-- 不寫分析。
--
-- TITLE: hub name is "高一 下學期 第一次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The Derek Redmond cloze (Q11-18) is the paper's most prominent topic
-- and the SQL filename slug. School/year/scope live only in this header
-- comment and in question metadata (provenance), never in the title.
--
-- GRADE: 1 (高一）. Grade IS in the SQL: formal_scope.grade = 1 and
-- question_banks.grade = "1".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in
-- this SQL: formal_scope.semester = 2 (jsonb, no migration needed;
-- /exam-hubs/available already returns formalScope). Recorded also in
-- the transcription JSONs ("semester": "下學期") and transcription.md.
-- NOT in question_banks (that would need an endpoint change).
-- 段：第一次期中考 = 一段.
--
-- SCORE: 1 point per auto-scored question by default. Exceptions, all
-- per the paper and flagged: Q61 is 2 points (paper: 每格 1 分，2 格 —
-- followed per the 0165 Q66 precedent, 3% 每小題一分）; Q62 multiple is
-- 1 point (paper 1%); Q63 is 1 point (paper 1%). The paper's section
-- weights are I 10% + II 22% + III 16% + IV 8% + V 10% + VI 10% = 76%
-- (Part I 選擇題 72% + 混合非選題 4%) + Part II 24% = 100, but the
-- timed-attempt endpoint scores 1 pt per correct answer (Q61: 2);
-- target_score = 80 (the number of auto-scored points in this
-- migration, not the paper's 100). Nothing converts to any other scale,
-- no band / TOEIC / 學測 conversion, no fake content.
-- NOTE: the paper says Q61-63 「每格 1 分，全對才給分」 (all-or-nothing
-- per question). The online fill scorer grades each blank independently
-- (per-blank points), so a student with 1 of 2 blanks right on Q61
-- earns 1 of 2 points online, where the paper would give 0. Same
-- standing behaviour as 0164 Q61. Also the paper says spelling 「注意
-- 大小寫」 but the online fill scorer is case-insensitive (standing
-- format-doc behaviour). Both flagged here, not silently changed.
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure.
-- Nothing for Wei to upload.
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
--   Q1-10 Vocabulary: 10; Q11-32 Cloze: 22 (11-18 Derek Redmond 8,
--   19-25 in-flight meals 7, 26-32 The Birth-Mark 7); Q33-48 Passage
--   Completion 文意選填: 16 (33-36 eustress 4, 37-40 bystander effect 4,
--   41-44 IQ tests 4, 45-48 tartrazine 4) — INCLUDED as type "fill", 1
--   blank each, 1 pt each, with metadata.wordBank; Q49-52 Discourse
--   Structure: 4 (Aum Shinrikyo, FIVE options A-E); Q53-57 Reading
--   Comprehension: 5 (53-55 sleep patterns 3, 56-57 flying taxis 2);
--   Q58-63 Mix Questions (emotional blackmail): 6 (58-60 single 3, 61
--   fill 2 blanks 2 pts, 62 multiple pick-2 1 pt, 63 fill 1 pt);
--   Spelling 1-16 (online Q64-79): 16 fill, 1 pt each, paper letter
--   hints in blanks[].hint; Translation 1-2 (online Q80-81): 2, points 0,
--   maxPoints 4 each.
-- TOTAL in this SQL: 81 questions (44 single + 34 fill + 1 multiple + 2
-- translation), 1 hub, 1 bank. TOTAL paper questions: 81 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: all 60 single-choice letters read from the
-- paper's PDF p.7 standard answer table (re-read upright from the
-- rotated scan); Q61-63, spelling 1-16 and translation 1-2 read from the
-- PDF p.9 answer page (rotated, re-read upright); none guessed.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every 文意選填 answer exists
-- in its group option bank; Q62 C+E resolve to Cathy + Emily.
-- Semantic spot-checks pass: e.g. Q1 B (release), Q11 D (Born), Q16 D
-- (he started off strong, his ambition), Q26 C (had; uncovered), Q33 C
-- (tough), Q37 D (screams), Q45 D (surgery), Q50 E (5-option discourse),
-- Q53 A, Q56 B, Q60 C, Q62 C+E, Q63 turns up the heat.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q5 options (C)/(D) are
-- printed without a space — "(C)defeat" / "(D)incident"; transcribed as
-- defeat / incident. (2) Q16's blank number appears TWICE in one sentence
-- ("Despite __16__, despite __16__"); kept verbatim, one question.
-- (3) Q26's blank number appears TWICE in one sentence ("they __26__
-- nearly __26__ all of nature's secrets"); kept verbatim, one question.
-- (4) The Redmond passage says "an Indian British family" — kept verbatim.
-- (5) The in-flight passage says "food tasted in the high-altitude
-- environment" and "interesting to know" — kept verbatim. (6) The Birth-
-- Mark passage says "falls into sleep" — kept verbatim. (7) The bystander
-- passage says "Instead of waiting others to act" — kept verbatim.
-- (8) The tartrazine passage says "it reduces light scattering" (present
-- tense after past "applied") — kept verbatim. (9) The flying-taxi
-- passage writes "eVTOLs" -- with a double hyphen and names "Dr. Nadjim
-- Horri" — kept verbatim. (10) Q61's paper rule is all-or-nothing per
-- question, but the online scorer grades per blank (see SCORE note).
-- (11) Translation 1 key gives "(us)" as optional and "whether/if" as
-- alternatives; stored first-listed variant: "asked us whether".
-- Translation 2 key gives "as loud/loudly" and optional "(did)";
-- stored first-listed variant: "as loud as a baby" (no "(did)").
-- Alternates are recorded in transcription.md only.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$高一 下學期 第一次段考 專屬題庫$r$, $r$明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:92b10127-ddd5-4152-9366-ba995d3626a0$r$, $r$exam$r$, $r${"examHubId": "92b10127-ddd5-4152-9366-ba995d3626a0"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:92b10127-ddd5-4152-9366-ba995d3626a0$r$);

-- Exam hub (published, any school, grade 1, first midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$92b10127-ddd5-4152-9366-ba995d3626a0$r$::uuid, $r$高一 下學期 第一次段考$r$, $r$senior$r$, $r$$r$, 1, $r$第一次期中考$r$, 80, NULL, NULL, $r$published$r$, $r$高一 下學期 第一次段考：81 題（單選 44、多選 1、填空 34、翻譯 2），自動計分滿分 80 分，翻譯每題另計 4 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "第一次期中考", "semester": 2, "chapters": ["龍騰版第二冊 U1-U3", "4U 3月號雜誌選文五篇", "單字書 CH.11"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "multiple", "fill", "translation"], "difficulty": "normal", "timeLimitSeconds": 4860}$r$::jsonb, $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$92b10127-ddd5-4152-9366-ba995d3626a0$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The film studio is preparing to ______ the movie to cinemas worldwide, hoping for a successful box office run.$r$, $r$["expose", "release", "cancel", "pause"]$r$::jsonb, $r$["release"]$r$::jsonb, $r$正確答案：(B)release。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$1f6ef3bc49734f2318b369ddbd4c5df4c315fa671e384fba7c14ef6e2aebd4d5$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1f6ef3bc49734f2318b369ddbd4c5df4c315fa671e384fba7c14ef6e2aebd4d5$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Before we can process your request, we need you to give ______ information about your previous address, including the street number and apartment details.$r$, $r$["general", "specific", "memorable", "random"]$r$::jsonb, $r$["specific"]$r$::jsonb, $r$正確答案：(B)specific。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$0b1471067e2df03a255d84085146863411338bfeb1fc0e20bdc394c03f5d2872$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b1471067e2df03a255d84085146863411338bfeb1fc0e20bdc394c03f5d2872$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The administrator will ______ the accuracy of the student's grades by comparing them to the official records to make sure that mistakes will not happen.$r$, $r$["omit", "doubt", "confirm", "assume"]$r$::jsonb, $r$["confirm"]$r$::jsonb, $r$正確答案：(C)confirm。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$3afc39ed37610e6d143e5d7f089f0cd3054fd0eacc8dbb57aa6a3f586b425404$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3afc39ed37610e6d143e5d7f089f0cd3054fd0eacc8dbb57aa6a3f586b425404$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The chef's dishes are always delicious. No matter which meal you order, it tastes perfect every time. He has a very ______ level of quality.$r$, $r$["consistent", "varying", "plentiful", "continual"]$r$::jsonb, $r$["consistent"]$r$::jsonb, $r$正確答案：(A)consistent。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$8085c1bc1fe5b23caed8ffa1a13654c8900303662028d87a1612a1a082df3d9a$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8085c1bc1fe5b23caed8ffa1a13654c8900303662028d87a1612a1a082df3d9a$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The small fire in the kitchen, a minor cooking ______ at the restaurant, was quickly extinguished by staff.$r$, $r$["contrast", "benefit", "defeat", "incident"]$r$::jsonb, $r$["incident"]$r$::jsonb, $r$正確答案：(D)incident。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$f3a14bfea2fc4bc597ccb22f0c743a890b42eca38b3ecacf70364b1c1834a950$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f3a14bfea2fc4bc597ccb22f0c743a890b42eca38b3ecacf70364b1c1834a950$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The hiking boots, made with thick leather and strong stitching, are designed to be ______ and last for many years of rough use.$r$, $r$["durable", "temporary", "fragile", "manual"]$r$::jsonb, $r$["durable"]$r$::jsonb, $r$正確答案：(A)durable。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$d9e5a08dce2992f04f3cabc00665b67a1324230b4f5f5448758566824ac7ab53$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d9e5a08dce2992f04f3cabc00665b67a1324230b4f5f5448758566824ac7ab53$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The organization's central ______ is to offer clean water to remote villages, a goal they are actively working towards.$r$, $r$["problem", "promotion", "objective", "identification"]$r$::jsonb, $r$["objective"]$r$::jsonb, $r$正確答案：(C)objective。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$986c0e6dab725cc92841cfe55b34a11d96acbe64bd94c9568d570c6a844e457e$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$986c0e6dab725cc92841cfe55b34a11d96acbe64bd94c9568d570c6a844e457e$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The museum's goal is to ______ ancient artifacts so that future generations can learn about past civilizations.$r$, $r$["shrink", "preserve", "exchange", "replace"]$r$::jsonb, $r$["preserve"]$r$::jsonb, $r$正確答案：(B)preserve。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$6ef7daa1809274ebbeb8ed2b39d10eba12fe483250ebb58109b6ac25a80bfe80$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6ef7daa1809274ebbeb8ed2b39d10eba12fe483250ebb58109b6ac25a80bfe80$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A sudden, loud fire alarm is sounding throughout the building. This is a/an ______ situation that requires quick action.$r$, $r$["urgent", "ordinary", "routine", "systematic"]$r$::jsonb, $r$["urgent"]$r$::jsonb, $r$正確答案：(A)urgent。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$2bd24b43449d06ca35f8e4380bc7597f7c2d08a40c881c104bfdfc7f639eff7c$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2bd24b43449d06ca35f8e4380bc7597f7c2d08a40c881c104bfdfc7f639eff7c$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$To ensure your safety in case of turbulence, please ______ your seatbelt securely before the airplane begins its ascent$r$, $r$["loosen", "remove", "vanish", "fasten"]$r$::jsonb, $r$["fasten"]$r$::jsonb, $r$正確答案：(D)fasten。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$78d576a790beb58a6b780f984b33a6dc2a1d4352bff1fb19a374b993e4140264$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78d576a790beb58a6b780f984b33a6dc2a1d4352bff1fb19a374b993e4140264$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

__11__ in an Indian British family in England, Derek has been a talented sprinter since he was young.$r$, $r$["To be born", "Bearing", "Having born", "Born"]$r$::jsonb, $r$["Born"]$r$::jsonb, $r$正確答案：(D)Born。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$6c4940383ddb5dbb451b1cee4f13538ce5b4b3d037d821b22de3154ff43d68e2$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6c4940383ddb5dbb451b1cee4f13538ce5b4b3d037d821b22de3154ff43d68e2$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team.$r$, $r$["in spite of", "despite being", "despite that", "in spite of the fact that"]$r$::jsonb, $r$["in spite of the fact that"]$r$::jsonb, $r$正確答案：(D)in spite of the fact that。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$809917d6955afd25f1db76c2bfe16c58e57363b12041e32d210facca7d69061c$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$809917d6955afd25f1db76c2bfe16c58e57363b12041e32d210facca7d69061c$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

__13__, injuries consistently had an effect on his athletic career.$r$, $r$["Nevertheless", "As a result", "Moreover", "What's worse"]$r$::jsonb, $r$["Nevertheless"]$r$::jsonb, $r$正確答案：(A)Nevertheless。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$bbcd59634135cb134479b818638aae6b35cdcc82dcaae985afe3887a760e0bd3$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bbcd59634135cb134479b818638aae6b35cdcc82dcaae985afe3887a760e0bd3$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona.$r$, $r$["proving", "tearing", "undergoing", "remaining"]$r$::jsonb, $r$["undergoing"]$r$::jsonb, $r$正確答案：(C)undergoing。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$c5b24d2dc34576cd8cd099b2f8520d80d581fc9d92539d7f66682508e67ec900$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c5b24d2dc34576cd8cd099b2f8520d80d581fc9d92539d7f66682508e67ec900$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

Though __15__ his heart on winning the gold, Derek was played a cruel joke again.$r$, $r$["to be set", "setting", "having been set", "set"]$r$::jsonb, $r$["setting"]$r$::jsonb, $r$正確答案：(B)setting。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$40e465851b93bdb55803709e76a5e43b413ac991562035dfcd24768b2299ea5f$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$40e465851b93bdb55803709e76a5e43b413ac991562035dfcd24768b2299ea5f$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race.$r$, $r$["starting off strong, his ambition", "starting off strong, he was ambitious", "start off strong, he was ambitious", "he started off strong, his ambition"]$r$::jsonb, $r$["he started off strong, his ambition"]$r$::jsonb, $r$正確答案：(D)he started off strong, his ambition。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$b55f4407e63de2635ea0b3bd5046827ed5819fa0406aa0b01c6fa3a91b681b2b$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b55f4407e63de2635ea0b3bd5046827ed5819fa0406aa0b01c6fa3a91b681b2b$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him.$r$, $r$["finish", "have finished", "finishing", "to be finished"]$r$::jsonb, $r$["finishing"]$r$::jsonb, $r$正確答案：(C)finishing。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$76de91970b7423bcc91f4f41aea9213004d846b313a0b1b0cc1ea4a16277dc33$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$76de91970b7423bcc91f4f41aea9213004d846b313a0b1b0cc1ea4a16277dc33$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Derek Anthony Redmond became an inspiration by leaving a legendary moment in the history of Olympics. __11__ in an Indian British family in England, Derek has been a talented sprinter since he was young. In the 1991 World Championships, __12__ the American team was much favored to win the gold medal, he and the other three teammates surprisingly beat Americans in the 4x400 meters relay and claimed the championship on behalf of the British team. __13__, injuries consistently had an effect on his athletic career. In the Seoul 1988 Olympic Games, his Achilles tendon was broken 90 seconds after he took off the 400 meters race. After __14__ eight times of medical surgery on his knees and legs, he made an incredible comeback in the 1992 Olympics in Barcelona. Though __15__ his heart on winning the gold, Derek was played a cruel joke again. Despite __16__, despite __16__, he collapsed to the ground when he had finished two-thirds of the race. Refusing to receive any medical aid on the scene, Derek told his father, who had made his way past the security guards to reach his son, that __17__ the race was the only thing that mattered to him. Arm in arm with his father, Derek hopped to the finish line.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.

Though Derek was given a DNF (did not finish) record for the game, all the 65,000 spectators at the stadium observed a great athlete __18__ again and witnessed the heart of a champion shine with perseverance.$r$, $r$["falling and rising", "fall and rise", "to fall and rise", "fallen and risen"]$r$::jsonb, $r$["fall and rise"]$r$::jsonb, $r$正確答案：(B)fall and rise。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$0dac128e9d141932157a515b1f31304a46d4e676711662de8cb22488aa2c0d5d$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0dac128e9d141932157a515b1f31304a46d4e676711662de8cb22488aa2c0d5d$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
My family is planning the first trip abroad to Bangkok this summer. I've heard that food tasted in the high-altitude environment is not as yummy as __19__. My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.

But what is to blame for this lack of flavor when dining up in the air? It's the changes in our senses, interestingly to know. When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same. In addition, our ears are affected by the notoriously noisy plane engines. Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are. They just got dull, and food tastes bland __23__ how delicious they are. To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals. Most airlines choose the easier way, i.e., to add more flavoring to each meal to make it savory. That's why, __25__ normal food, flight meals are more oily, salty, and high in calories. Thank God I knew this before the trip, and thank God, from Taipei to Bangkok, it takes only 4 hours for the direct flight, which means I don't have to take too many in-flight meals.

I've heard that food tasted in the high-altitude environment is not as yummy as __19__.$r$, $r$["they are", "they used to be", "it is supposed to be", "it was before"]$r$::jsonb, $r$["it is supposed to be"]$r$::jsonb, $r$正確答案：(C)it is supposed to be。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$674ca00a9cbd4ee30eded8e0f62ada72934560e4723d6b32449328ca271c6ccc$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$674ca00a9cbd4ee30eded8e0f62ada72934560e4723d6b32449328ca271c6ccc$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
My family is planning the first trip abroad to Bangkok this summer. I've heard that food tasted in the high-altitude environment is not as yummy as __19__. My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.

But what is to blame for this lack of flavor when dining up in the air? It's the changes in our senses, interestingly to know. When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same. In addition, our ears are affected by the notoriously noisy plane engines. Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are. They just got dull, and food tastes bland __23__ how delicious they are. To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals. Most airlines choose the easier way, i.e., to add more flavoring to each meal to make it savory. That's why, __25__ normal food, flight meals are more oily, salty, and high in calories. Thank God I knew this before the trip, and thank God, from Taipei to Bangkok, it takes only 4 hours for the direct flight, which means I don't have to take too many in-flight meals.

My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.$r$, $r$["ordering", "ordered", "try", "having tried"]$r$::jsonb, $r$["ordering"]$r$::jsonb, $r$正確答案：(A)ordering。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$3a845b53cc5cf433255522ae8eed6e139be6c49e6a9b3cb3852e44563c4e4551$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3a845b53cc5cf433255522ae8eed6e139be6c49e6a9b3cb3852e44563c4e4551$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
My family is planning the first trip abroad to Bangkok this summer. I've heard that food tasted in the high-altitude environment is not as yummy as __19__. My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.

But what is to blame for this lack of flavor when dining up in the air? It's the changes in our senses, interestingly to know. When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same. In addition, our ears are affected by the notoriously noisy plane engines. Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are. They just got dull, and food tastes bland __23__ how delicious they are. To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals. Most airlines choose the easier way, i.e., to add more flavoring to each meal to make it savory. That's why, __25__ normal food, flight meals are more oily, salty, and high in calories. Thank God I knew this before the trip, and thank God, from Taipei to Bangkok, it takes only 4 hours for the direct flight, which means I don't have to take too many in-flight meals.

When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same.$r$, $r$["which", "where", "whose", "when"]$r$::jsonb, $r$["where"]$r$::jsonb, $r$正確答案：(B)where。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$0e763d0b461a465df3b404f24da13efd3f4a5db36e607536111addb3c50cefde$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0e763d0b461a465df3b404f24da13efd3f4a5db36e607536111addb3c50cefde$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
My family is planning the first trip abroad to Bangkok this summer. I've heard that food tasted in the high-altitude environment is not as yummy as __19__. My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.

But what is to blame for this lack of flavor when dining up in the air? It's the changes in our senses, interestingly to know. When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same. In addition, our ears are affected by the notoriously noisy plane engines. Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are. They just got dull, and food tastes bland __23__ how delicious they are. To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals. Most airlines choose the easier way, i.e., to add more flavoring to each meal to make it savory. That's why, __25__ normal food, flight meals are more oily, salty, and high in calories. Thank God I knew this before the trip, and thank God, from Taipei to Bangkok, it takes only 4 hours for the direct flight, which means I don't have to take too many in-flight meals.

Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are.$r$, $r$["accurate", "accuracy", "more accurate", "accurately"]$r$::jsonb, $r$["accurately"]$r$::jsonb, $r$正確答案：(D)accurately。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$bc8d8735e361ea35a557dc0e48fd6629fd9d29d76db2a1c5b0e4049dfe4a1e5d$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bc8d8735e361ea35a557dc0e48fd6629fd9d29d76db2a1c5b0e4049dfe4a1e5d$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
My family is planning the first trip abroad to Bangkok this summer. I've heard that food tasted in the high-altitude environment is not as yummy as __19__. My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.

But what is to blame for this lack of flavor when dining up in the air? It's the changes in our senses, interestingly to know. When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same. In addition, our ears are affected by the notoriously noisy plane engines. Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are. They just got dull, and food tastes bland __23__ how delicious they are. To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals. Most airlines choose the easier way, i.e., to add more flavoring to each meal to make it savory. That's why, __25__ normal food, flight meals are more oily, salty, and high in calories. Thank God I knew this before the trip, and thank God, from Taipei to Bangkok, it takes only 4 hours for the direct flight, which means I don't have to take too many in-flight meals.

They just got dull, and food tastes bland __23__ how delicious they are.$r$, $r$["regardless of", "in case of", "in comparison with", "needless to say"]$r$::jsonb, $r$["regardless of"]$r$::jsonb, $r$正確答案：(A)regardless of。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$4fe66afec15bd78d47ab7536f457d5526fb33294025d5c3a4956b580afe8916b$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4fe66afec15bd78d47ab7536f457d5526fb33294025d5c3a4956b580afe8916b$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
My family is planning the first trip abroad to Bangkok this summer. I've heard that food tasted in the high-altitude environment is not as yummy as __19__. My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.

But what is to blame for this lack of flavor when dining up in the air? It's the changes in our senses, interestingly to know. When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same. In addition, our ears are affected by the notoriously noisy plane engines. Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are. They just got dull, and food tastes bland __23__ how delicious they are. To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals. Most airlines choose the easier way, i.e., to add more flavoring to each meal to make it savory. That's why, __25__ normal food, flight meals are more oily, salty, and high in calories. Thank God I knew this before the trip, and thank God, from Taipei to Bangkok, it takes only 4 hours for the direct flight, which means I don't have to take too many in-flight meals.

To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals.$r$, $r$["for", "with", "to", "upon"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(B)with。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$ee3d2eb3d4669152884004cf88b63a936692891bb3b57fa40068037ea5737083$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ee3d2eb3d4669152884004cf88b63a936692891bb3b57fa40068037ea5737083$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
My family is planning the first trip abroad to Bangkok this summer. I've heard that food tasted in the high-altitude environment is not as yummy as __19__. My strong curiosity is therefore aroused since I am a foodie, and I'm looking forward to __20__ all the in-flight meals and drinks I can have.

But what is to blame for this lack of flavor when dining up in the air? It's the changes in our senses, interestingly to know. When we dine in an airplane cabin, __21__ the humidity and air pressure are lower than those on the ground, our tongue as well as the nose can't work the same. In addition, our ears are affected by the notoriously noisy plane engines. Simply put, these senses are not capable of performing as __22__ in the high altitude as they usually are. They just got dull, and food tastes bland __23__ how delicious they are. To cope with this phenomenon, thoughtful airlines like the British Airways provide their passengers __24__ nasal spray, which helps clear people's dry, stuffy noses before meals. Most airlines choose the easier way, i.e., to add more flavoring to each meal to make it savory. That's why, __25__ normal food, flight meals are more oily, salty, and high in calories. Thank God I knew this before the trip, and thank God, from Taipei to Bangkok, it takes only 4 hours for the direct flight, which means I don't have to take too many in-flight meals.

That's why, __25__ normal food, flight meals are more oily, salty, and high in calories.$r$, $r$["on condition that", "coming up with a solution of", "compared with", "without regard to"]$r$::jsonb, $r$["compared with"]$r$::jsonb, $r$正確答案：(C)compared with。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$131c67e54f1e37e8ce480d0bd2adf117e9b2f996fb521097b06a60db9b537299$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$131c67e54f1e37e8ce480d0bd2adf117e9b2f996fb521097b06a60db9b537299$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
"The Birth-Mark," a story by Nathaniel Hawthorne and set in the late 1700s, reflects a time when people held great interest and confidence in science. Many believed that they __26__ nearly __26__ all of nature's secrets. In the story, Aylmer, a scientist, marries Georgiana, who possesses a small, red, hand-shaped birthmark on her cheek. Aylmer becomes obsessed with removing this imperfection and even dreams of cutting it away. __27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it. They isolate themselves in Aylmer's laboratory, where he experiments tirelessly, driven by his strong will that Georgiana admires.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark. He demonstrates its power by restoring a diseased plant. Georgiana drinks the potion and falls into sleep, during which the birthmark __29__. However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__. Aylmer is left with deep sorrow, having got rid of the birthmark at the cost of his wife's life.

Aylmer's story also implies that real beauty is about accepting people as they are, with all their small differences. Trying to change everything can take away what makes something special. __31__, it erases the unique marks that tell a person's story. For another, it changes true beauty into something dead. We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.

Many believed that they __26__ nearly __26__ all of nature's secrets.$r$, $r$["have; uncovered", "have been; uncovering", "had; uncovered", "would have; uncovered"]$r$::jsonb, $r$["had; uncovered"]$r$::jsonb, $r$正確答案：(C)had; uncovered。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$104fbc02f43a3530d3caeca13ac22b4ee1b3fde109f7e0d3389e4df1fd5b2307$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$104fbc02f43a3530d3caeca13ac22b4ee1b3fde109f7e0d3389e4df1fd5b2307$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
"The Birth-Mark," a story by Nathaniel Hawthorne and set in the late 1700s, reflects a time when people held great interest and confidence in science. Many believed that they __26__ nearly __26__ all of nature's secrets. In the story, Aylmer, a scientist, marries Georgiana, who possesses a small, red, hand-shaped birthmark on her cheek. Aylmer becomes obsessed with removing this imperfection and even dreams of cutting it away. __27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it. They isolate themselves in Aylmer's laboratory, where he experiments tirelessly, driven by his strong will that Georgiana admires.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark. He demonstrates its power by restoring a diseased plant. Georgiana drinks the potion and falls into sleep, during which the birthmark __29__. However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__. Aylmer is left with deep sorrow, having got rid of the birthmark at the cost of his wife's life.

Aylmer's story also implies that real beauty is about accepting people as they are, with all their small differences. Trying to change everything can take away what makes something special. __31__, it erases the unique marks that tell a person's story. For another, it changes true beauty into something dead. We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.

__27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it.$r$, $r$["Hopes", "Hoping", "Hoped", "To hope"]$r$::jsonb, $r$["Hoping"]$r$::jsonb, $r$正確答案：(B)Hoping。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$146f544c9ad89b7bf999ad0ef57bccab0681f0450c470415796651e13bf0681e$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$146f544c9ad89b7bf999ad0ef57bccab0681f0450c470415796651e13bf0681e$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
"The Birth-Mark," a story by Nathaniel Hawthorne and set in the late 1700s, reflects a time when people held great interest and confidence in science. Many believed that they __26__ nearly __26__ all of nature's secrets. In the story, Aylmer, a scientist, marries Georgiana, who possesses a small, red, hand-shaped birthmark on her cheek. Aylmer becomes obsessed with removing this imperfection and even dreams of cutting it away. __27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it. They isolate themselves in Aylmer's laboratory, where he experiments tirelessly, driven by his strong will that Georgiana admires.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark. He demonstrates its power by restoring a diseased plant. Georgiana drinks the potion and falls into sleep, during which the birthmark __29__. However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__. Aylmer is left with deep sorrow, having got rid of the birthmark at the cost of his wife's life.

Aylmer's story also implies that real beauty is about accepting people as they are, with all their small differences. Trying to change everything can take away what makes something special. __31__, it erases the unique marks that tell a person's story. For another, it changes true beauty into something dead. We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark.$r$, $r$["that", "such", "what", "where"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(A)that。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$f1a0fc86cca5a8616ccdb2c57b84787a711f495dfd9520adcb6745c894789512$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f1a0fc86cca5a8616ccdb2c57b84787a711f495dfd9520adcb6745c894789512$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
"The Birth-Mark," a story by Nathaniel Hawthorne and set in the late 1700s, reflects a time when people held great interest and confidence in science. Many believed that they __26__ nearly __26__ all of nature's secrets. In the story, Aylmer, a scientist, marries Georgiana, who possesses a small, red, hand-shaped birthmark on her cheek. Aylmer becomes obsessed with removing this imperfection and even dreams of cutting it away. __27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it. They isolate themselves in Aylmer's laboratory, where he experiments tirelessly, driven by his strong will that Georgiana admires.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark. He demonstrates its power by restoring a diseased plant. Georgiana drinks the potion and falls into sleep, during which the birthmark __29__. However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__. Aylmer is left with deep sorrow, having got rid of the birthmark at the cost of his wife's life.

Aylmer's story also implies that real beauty is about accepting people as they are, with all their small differences. Trying to change everything can take away what makes something special. __31__, it erases the unique marks that tell a person's story. For another, it changes true beauty into something dead. We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.

Georgiana drinks the potion and falls into sleep, during which the birthmark __29__.$r$, $r$["remains", "departs", "faints", "fades"]$r$::jsonb, $r$["fades"]$r$::jsonb, $r$正確答案：(D)fades。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$528232ee0302e0dafcfdadfa586d31b470b715e057912025c698de6a33a6e9b2$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$528232ee0302e0dafcfdadfa586d31b470b715e057912025c698de6a33a6e9b2$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
"The Birth-Mark," a story by Nathaniel Hawthorne and set in the late 1700s, reflects a time when people held great interest and confidence in science. Many believed that they __26__ nearly __26__ all of nature's secrets. In the story, Aylmer, a scientist, marries Georgiana, who possesses a small, red, hand-shaped birthmark on her cheek. Aylmer becomes obsessed with removing this imperfection and even dreams of cutting it away. __27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it. They isolate themselves in Aylmer's laboratory, where he experiments tirelessly, driven by his strong will that Georgiana admires.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark. He demonstrates its power by restoring a diseased plant. Georgiana drinks the potion and falls into sleep, during which the birthmark __29__. However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__. Aylmer is left with deep sorrow, having got rid of the birthmark at the cost of his wife's life.

Aylmer's story also implies that real beauty is about accepting people as they are, with all their small differences. Trying to change everything can take away what makes something special. __31__, it erases the unique marks that tell a person's story. For another, it changes true beauty into something dead. We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.

However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__.$r$, $r$["flies into a rage", "slips away", "puts her life aside", "comes around"]$r$::jsonb, $r$["slips away"]$r$::jsonb, $r$正確答案：(B)slips away。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$390d865c6abf9c0c14188260409b99b1a4d8a6fdac4652d55cfc92dfe0cb63ce$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$390d865c6abf9c0c14188260409b99b1a4d8a6fdac4652d55cfc92dfe0cb63ce$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
"The Birth-Mark," a story by Nathaniel Hawthorne and set in the late 1700s, reflects a time when people held great interest and confidence in science. Many believed that they __26__ nearly __26__ all of nature's secrets. In the story, Aylmer, a scientist, marries Georgiana, who possesses a small, red, hand-shaped birthmark on her cheek. Aylmer becomes obsessed with removing this imperfection and even dreams of cutting it away. __27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it. They isolate themselves in Aylmer's laboratory, where he experiments tirelessly, driven by his strong will that Georgiana admires.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark. He demonstrates its power by restoring a diseased plant. Georgiana drinks the potion and falls into sleep, during which the birthmark __29__. However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__. Aylmer is left with deep sorrow, having got rid of the birthmark at the cost of his wife's life.

Aylmer's story also implies that real beauty is about accepting people as they are, with all their small differences. Trying to change everything can take away what makes something special. __31__, it erases the unique marks that tell a person's story. For another, it changes true beauty into something dead. We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.

__31__, it erases the unique marks that tell a person's story.$r$, $r$["For one thing", "From then on", "For the first time", "On the one hand"]$r$::jsonb, $r$["For one thing"]$r$::jsonb, $r$正確答案：(A)For one thing。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$12fabed4822a06e6d86e2a19af2745d8faff19e0a5aaee6ff9720501a240ee6d$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$12fabed4822a06e6d86e2a19af2745d8faff19e0a5aaee6ff9720501a240ee6d$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
"The Birth-Mark," a story by Nathaniel Hawthorne and set in the late 1700s, reflects a time when people held great interest and confidence in science. Many believed that they __26__ nearly __26__ all of nature's secrets. In the story, Aylmer, a scientist, marries Georgiana, who possesses a small, red, hand-shaped birthmark on her cheek. Aylmer becomes obsessed with removing this imperfection and even dreams of cutting it away. __27__ to comfort her troubled husband, Georgiana encourages him to use his scientific knowledge to remove it. They isolate themselves in Aylmer's laboratory, where he experiments tirelessly, driven by his strong will that Georgiana admires.

Despite initial failures, Aylmer creates a potion __28__ he believes will erase the birthmark. He demonstrates its power by restoring a diseased plant. Georgiana drinks the potion and falls into sleep, during which the birthmark __29__. However, as the mark disappears completely, Georgiana's health declines rapidly, and she eventually __30__. Aylmer is left with deep sorrow, having got rid of the birthmark at the cost of his wife's life.

Aylmer's story also implies that real beauty is about accepting people as they are, with all their small differences. Trying to change everything can take away what makes something special. __31__, it erases the unique marks that tell a person's story. For another, it changes true beauty into something dead. We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.

We should learn, instead, to see the stars in each other's skies, the unique patterns that make us __32__, just the way we are.$r$, $r$["shiver", "shivering", "shine", "shining"]$r$::jsonb, $r$["shine"]$r$::jsonb, $r$正確答案：(C)shine。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$05d0370666c2bf78ae12ddc8e69bb1af4dbc0ee3fe507ec003a06bf8ed3468ba$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$05d0370666c2bf78ae12ddc8e69bb1af4dbc0ee3fe507ec003a06bf8ed3468ba$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
Stress is a natural part of life, but how we face it can make a big difference. While stress is often seen as distress, which causes exhaustion and anxiety, there is also another type of stress called eustress. Eustress occurs when we take on challenges that are exciting yet __33__, such as trying out for a sports team or studying for an interesting test. Whether a situation causes distress or eustress __34__ our mindset, past experiences, and preparation. Embracing eustress can lead to increased motivation, better performance, and a sense of __35__, making us stronger and more confident. However, even with eustress, we sometimes try hard to find solutions. This is the time when "the shower effect" comes in. The warm water and the relaxed state make showering an ideal time for new thoughts to __36__ your head. Both eustress and the shower effect help us approach stress by making our brain more creative and focused.

Eustress occurs when we take on challenges that are exciting yet ＿＿＿＿, such as trying out for a sports team or studying for an interesting test.$r$, $r$[]$r$::jsonb, $r$["tough"]$r$::jsonb, $r$正確答案：tough。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["tough"]}], "wordBank": ["(A) accomplishment", "(B) pop into", "(C) tough", "(D) depends on"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$0bb636fa2b5b0e9e3c7868cb0dea0986f5a9b9591b6cbf744ffacbaa256d00f4$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0bb636fa2b5b0e9e3c7868cb0dea0986f5a9b9591b6cbf744ffacbaa256d00f4$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
Stress is a natural part of life, but how we face it can make a big difference. While stress is often seen as distress, which causes exhaustion and anxiety, there is also another type of stress called eustress. Eustress occurs when we take on challenges that are exciting yet __33__, such as trying out for a sports team or studying for an interesting test. Whether a situation causes distress or eustress __34__ our mindset, past experiences, and preparation. Embracing eustress can lead to increased motivation, better performance, and a sense of __35__, making us stronger and more confident. However, even with eustress, we sometimes try hard to find solutions. This is the time when "the shower effect" comes in. The warm water and the relaxed state make showering an ideal time for new thoughts to __36__ your head. Both eustress and the shower effect help us approach stress by making our brain more creative and focused.

Whether a situation causes distress or eustress ＿＿＿＿ our mindset, past experiences, and preparation.$r$, $r$[]$r$::jsonb, $r$["depends on"]$r$::jsonb, $r$正確答案：depends on。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["depends on"]}], "wordBank": ["(A) accomplishment", "(B) pop into", "(C) tough", "(D) depends on"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$05c34b8c276f5042eb2e8d6f65b7d900c98fdabde31942cb589977098fd1ba4a$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$05c34b8c276f5042eb2e8d6f65b7d900c98fdabde31942cb589977098fd1ba4a$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
Stress is a natural part of life, but how we face it can make a big difference. While stress is often seen as distress, which causes exhaustion and anxiety, there is also another type of stress called eustress. Eustress occurs when we take on challenges that are exciting yet __33__, such as trying out for a sports team or studying for an interesting test. Whether a situation causes distress or eustress __34__ our mindset, past experiences, and preparation. Embracing eustress can lead to increased motivation, better performance, and a sense of __35__, making us stronger and more confident. However, even with eustress, we sometimes try hard to find solutions. This is the time when "the shower effect" comes in. The warm water and the relaxed state make showering an ideal time for new thoughts to __36__ your head. Both eustress and the shower effect help us approach stress by making our brain more creative and focused.

Embracing eustress can lead to increased motivation, better performance, and a sense of ＿＿＿＿, making us stronger and more confident.$r$, $r$[]$r$::jsonb, $r$["accomplishment"]$r$::jsonb, $r$正確答案：accomplishment。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["accomplishment"]}], "wordBank": ["(A) accomplishment", "(B) pop into", "(C) tough", "(D) depends on"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$5f0f8242db5b07e77a5ceed4e079a5afd27c7b09e759abe740cc3c25906e74c3$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f0f8242db5b07e77a5ceed4e079a5afd27c7b09e759abe740cc3c25906e74c3$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
Stress is a natural part of life, but how we face it can make a big difference. While stress is often seen as distress, which causes exhaustion and anxiety, there is also another type of stress called eustress. Eustress occurs when we take on challenges that are exciting yet __33__, such as trying out for a sports team or studying for an interesting test. Whether a situation causes distress or eustress __34__ our mindset, past experiences, and preparation. Embracing eustress can lead to increased motivation, better performance, and a sense of __35__, making us stronger and more confident. However, even with eustress, we sometimes try hard to find solutions. This is the time when "the shower effect" comes in. The warm water and the relaxed state make showering an ideal time for new thoughts to __36__ your head. Both eustress and the shower effect help us approach stress by making our brain more creative and focused.

The warm water and the relaxed state make showering an ideal time for new thoughts to ＿＿＿＿ your head.$r$, $r$[]$r$::jsonb, $r$["pop into"]$r$::jsonb, $r$正確答案：pop into。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["pop into"]}], "wordBank": ["(A) accomplishment", "(B) pop into", "(C) tough", "(D) depends on"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$de6c679b9057b9912ace59659f39fa1556996bb679212f2c6d127402328ee071$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de6c679b9057b9912ace59659f39fa1556996bb679212f2c6d127402328ee071$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
In 1964, a woman was murdered outside her New York apartment while bystanders failed to help. Even with her __37__, no one contacted the police until nearly 30 minutes later. This tragic event led researchers Bibb Latané and John Darley to __38__ an experiment. Their experiment involved participants communicating through an intercom. When one person seemingly had a seizure, those alone in a room were more likely to help, whereas those in a group were less likely to __39__. This phenomenon, known as the bystander effect, occurs when people in a group feel less responsibility to act because they suppose others will. People also look at others to decide how to react. If no one reacts, they may think action is unnecessary, leading to collective inaction. To overcome the bystander effect, people must start by being __40__ of the effect. Instead of waiting others to act, take the lead and others will stand by you!

Even with her ＿＿＿＿, no one contacted the police until nearly 30 minutes later.$r$, $r$[]$r$::jsonb, $r$["screams"]$r$::jsonb, $r$正確答案：screams。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["screams"]}], "wordBank": ["(A) take action", "(B) carry out", "(C) conscious", "(D) screams"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$f111e5081d5bbf3100f1fdeeecedf63778038372b6b75980e87ab0f8458d84bc$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f111e5081d5bbf3100f1fdeeecedf63778038372b6b75980e87ab0f8458d84bc$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
In 1964, a woman was murdered outside her New York apartment while bystanders failed to help. Even with her __37__, no one contacted the police until nearly 30 minutes later. This tragic event led researchers Bibb Latané and John Darley to __38__ an experiment. Their experiment involved participants communicating through an intercom. When one person seemingly had a seizure, those alone in a room were more likely to help, whereas those in a group were less likely to __39__. This phenomenon, known as the bystander effect, occurs when people in a group feel less responsibility to act because they suppose others will. People also look at others to decide how to react. If no one reacts, they may think action is unnecessary, leading to collective inaction. To overcome the bystander effect, people must start by being __40__ of the effect. Instead of waiting others to act, take the lead and others will stand by you!

This tragic event led researchers Bibb Latané and John Darley to ＿＿＿＿ an experiment.$r$, $r$[]$r$::jsonb, $r$["carry out"]$r$::jsonb, $r$正確答案：carry out。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["carry out"]}], "wordBank": ["(A) take action", "(B) carry out", "(C) conscious", "(D) screams"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$003ed06c9b5faa41ff0fbf139c822a4f5aedf486568e36e0ecd5a39648eb08eb$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$003ed06c9b5faa41ff0fbf139c822a4f5aedf486568e36e0ecd5a39648eb08eb$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
In 1964, a woman was murdered outside her New York apartment while bystanders failed to help. Even with her __37__, no one contacted the police until nearly 30 minutes later. This tragic event led researchers Bibb Latané and John Darley to __38__ an experiment. Their experiment involved participants communicating through an intercom. When one person seemingly had a seizure, those alone in a room were more likely to help, whereas those in a group were less likely to __39__. This phenomenon, known as the bystander effect, occurs when people in a group feel less responsibility to act because they suppose others will. People also look at others to decide how to react. If no one reacts, they may think action is unnecessary, leading to collective inaction. To overcome the bystander effect, people must start by being __40__ of the effect. Instead of waiting others to act, take the lead and others will stand by you!

When one person seemingly had a seizure, those alone in a room were more likely to help, whereas those in a group were less likely to ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["take action"]$r$::jsonb, $r$正確答案：take action。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["take action"]}], "wordBank": ["(A) take action", "(B) carry out", "(C) conscious", "(D) screams"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$66eb1b1f161c7eb41832f1064618e354c4b1fe2d54ff4aa0164ec638ad4218ef$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$66eb1b1f161c7eb41832f1064618e354c4b1fe2d54ff4aa0164ec638ad4218ef$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
In 1964, a woman was murdered outside her New York apartment while bystanders failed to help. Even with her __37__, no one contacted the police until nearly 30 minutes later. This tragic event led researchers Bibb Latané and John Darley to __38__ an experiment. Their experiment involved participants communicating through an intercom. When one person seemingly had a seizure, those alone in a room were more likely to help, whereas those in a group were less likely to __39__. This phenomenon, known as the bystander effect, occurs when people in a group feel less responsibility to act because they suppose others will. People also look at others to decide how to react. If no one reacts, they may think action is unnecessary, leading to collective inaction. To overcome the bystander effect, people must start by being __40__ of the effect. Instead of waiting others to act, take the lead and others will stand by you!

To overcome the bystander effect, people must start by being ＿＿＿＿ of the effect.$r$, $r$[]$r$::jsonb, $r$["conscious"]$r$::jsonb, $r$正確答案：conscious。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["conscious"]}], "wordBank": ["(A) take action", "(B) carry out", "(C) conscious", "(D) screams"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$10db727423365827c10f5d1c3d297e48b58bf50729eccae3e175446e4daf673c$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$10db727423365827c10f5d1c3d297e48b58bf50729eccae3e175446e4daf673c$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
In the early 1900s, the French government required all children to attend school. Therefore, French psychologists Alfred Binet and Théodore Simon developed IQ tests to __41__ children who might need extra support in school. Their tests, known as the Binet-Simon Scale, included questions ranging from word differentiation to tracking a moving object with just one eye. They also introduced the idea of "mental age" by measuring __42__ based on the average abilities of children in different age groups. Although IQ tests can be helpful in some ways, they have their __43__ such as failing to measure creativity. No matter how many theories have been developed, there is no clear definition of general intelligence. __44__, IQ tests have been misused for political and racial reasons. Today, IQ tests are still widely used, but they cannot truly show a person's full potential.

Therefore, French psychologists Alfred Binet and Théodore Simon developed IQ tests to ＿＿＿＿ children who might need extra support in school.$r$, $r$[]$r$::jsonb, $r$["identify"]$r$::jsonb, $r$正確答案：identify。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["identify"]}], "wordBank": ["(A) intelligence", "(B) limitations", "(C) what's worse", "(D) identify"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$ca5b23e8e0ae980e3cf9c583a22cd107fcda9223ed4112be3c26097f8c286c6f$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca5b23e8e0ae980e3cf9c583a22cd107fcda9223ed4112be3c26097f8c286c6f$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
In the early 1900s, the French government required all children to attend school. Therefore, French psychologists Alfred Binet and Théodore Simon developed IQ tests to __41__ children who might need extra support in school. Their tests, known as the Binet-Simon Scale, included questions ranging from word differentiation to tracking a moving object with just one eye. They also introduced the idea of "mental age" by measuring __42__ based on the average abilities of children in different age groups. Although IQ tests can be helpful in some ways, they have their __43__ such as failing to measure creativity. No matter how many theories have been developed, there is no clear definition of general intelligence. __44__, IQ tests have been misused for political and racial reasons. Today, IQ tests are still widely used, but they cannot truly show a person's full potential.

They also introduced the idea of "mental age" by measuring ＿＿＿＿ based on the average abilities of children in different age groups.$r$, $r$[]$r$::jsonb, $r$["intelligence"]$r$::jsonb, $r$正確答案：intelligence。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["intelligence"]}], "wordBank": ["(A) intelligence", "(B) limitations", "(C) what's worse", "(D) identify"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$52e60d8b8aa5a76abffda2d7b96a2eeea44d87c56546f336b7117b61cae75a80$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$52e60d8b8aa5a76abffda2d7b96a2eeea44d87c56546f336b7117b61cae75a80$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
In the early 1900s, the French government required all children to attend school. Therefore, French psychologists Alfred Binet and Théodore Simon developed IQ tests to __41__ children who might need extra support in school. Their tests, known as the Binet-Simon Scale, included questions ranging from word differentiation to tracking a moving object with just one eye. They also introduced the idea of "mental age" by measuring __42__ based on the average abilities of children in different age groups. Although IQ tests can be helpful in some ways, they have their __43__ such as failing to measure creativity. No matter how many theories have been developed, there is no clear definition of general intelligence. __44__, IQ tests have been misused for political and racial reasons. Today, IQ tests are still widely used, but they cannot truly show a person's full potential.

Although IQ tests can be helpful in some ways, they have their ＿＿＿＿ such as failing to measure creativity.$r$, $r$[]$r$::jsonb, $r$["limitations"]$r$::jsonb, $r$正確答案：limitations。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["limitations"]}], "wordBank": ["(A) intelligence", "(B) limitations", "(C) what's worse", "(D) identify"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$8d2960505ce3130ca412023392b278ed1ae237a2bd66fb6d2201a0ce966457fb$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8d2960505ce3130ca412023392b278ed1ae237a2bd66fb6d2201a0ce966457fb$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
In the early 1900s, the French government required all children to attend school. Therefore, French psychologists Alfred Binet and Théodore Simon developed IQ tests to __41__ children who might need extra support in school. Their tests, known as the Binet-Simon Scale, included questions ranging from word differentiation to tracking a moving object with just one eye. They also introduced the idea of "mental age" by measuring __42__ based on the average abilities of children in different age groups. Although IQ tests can be helpful in some ways, they have their __43__ such as failing to measure creativity. No matter how many theories have been developed, there is no clear definition of general intelligence. __44__, IQ tests have been misused for political and racial reasons. Today, IQ tests are still widely used, but they cannot truly show a person's full potential.

＿＿＿＿, IQ tests have been misused for political and racial reasons.$r$, $r$[]$r$::jsonb, $r$["what's worse"]$r$::jsonb, $r$正確答案：what's worse。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["what's worse"]}], "wordBank": ["(A) intelligence", "(B) limitations", "(C) what's worse", "(D) identify"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$25bae2ac8e08ca17f2fa564cba42b6727845c8d87f48167528da0b6bd281742e$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$25bae2ac8e08ca17f2fa564cba42b6727845c8d87f48167528da0b6bd281742e$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists in the US have found that tartrazine, a common food coloring, can temporarily make mouse skin transparent. When scientists applied tartrazine to living mice, it reduces light scattering, allowing researchers to see organs, muscles, and blood vessels beneath the skin without __45__ or special imaging equipment. Generally speaking, skin is __46__ because molecules like fats and proteins bend light in different directions. Tartrazine changes this temporarily, and washing it off with water can make the skin become normal again. This non-invasive method could help __47__ injuries and diseases, detect skin cancer early, and simplify blood drawing. However, human skin is thicker than mouse skin, so more testing is needed to determine if possible __48__ of this technology would work on humans.

When scientists applied tartrazine to living mice, it reduces light scattering, allowing researchers to see organs, muscles, and blood vessels beneath the skin without ＿＿＿＿ or special imaging equipment.$r$, $r$[]$r$::jsonb, $r$["surgery"]$r$::jsonb, $r$正確答案：surgery。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["surgery"]}], "wordBank": ["(A) monitor", "(B) opaque", "(C) applications", "(D) surgery"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$6581f20669eee8d706e762b5a0e6062e07777c4919718547b7e1349a34f27ba6$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6581f20669eee8d706e762b5a0e6062e07777c4919718547b7e1349a34f27ba6$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists in the US have found that tartrazine, a common food coloring, can temporarily make mouse skin transparent. When scientists applied tartrazine to living mice, it reduces light scattering, allowing researchers to see organs, muscles, and blood vessels beneath the skin without __45__ or special imaging equipment. Generally speaking, skin is __46__ because molecules like fats and proteins bend light in different directions. Tartrazine changes this temporarily, and washing it off with water can make the skin become normal again. This non-invasive method could help __47__ injuries and diseases, detect skin cancer early, and simplify blood drawing. However, human skin is thicker than mouse skin, so more testing is needed to determine if possible __48__ of this technology would work on humans.

Generally speaking, skin is ＿＿＿＿ because molecules like fats and proteins bend light in different directions.$r$, $r$[]$r$::jsonb, $r$["opaque"]$r$::jsonb, $r$正確答案：opaque。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["opaque"]}], "wordBank": ["(A) monitor", "(B) opaque", "(C) applications", "(D) surgery"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$c7472fa7cfd42975b1dde2077960d2401c343a174cd89f63389b3883ad0eff43$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c7472fa7cfd42975b1dde2077960d2401c343a174cd89f63389b3883ad0eff43$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists in the US have found that tartrazine, a common food coloring, can temporarily make mouse skin transparent. When scientists applied tartrazine to living mice, it reduces light scattering, allowing researchers to see organs, muscles, and blood vessels beneath the skin without __45__ or special imaging equipment. Generally speaking, skin is __46__ because molecules like fats and proteins bend light in different directions. Tartrazine changes this temporarily, and washing it off with water can make the skin become normal again. This non-invasive method could help __47__ injuries and diseases, detect skin cancer early, and simplify blood drawing. However, human skin is thicker than mouse skin, so more testing is needed to determine if possible __48__ of this technology would work on humans.

This non-invasive method could help ＿＿＿＿ injuries and diseases, detect skin cancer early, and simplify blood drawing.$r$, $r$[]$r$::jsonb, $r$["monitor"]$r$::jsonb, $r$正確答案：monitor。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["monitor"]}], "wordBank": ["(A) monitor", "(B) opaque", "(C) applications", "(D) surgery"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$0d4ba9384c3b3f5ae0ca5e4dd63da601d636d8e602c08a7123666038667149fb$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0d4ba9384c3b3f5ae0ca5e4dd63da601d636d8e602c08a7123666038667149fb$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists in the US have found that tartrazine, a common food coloring, can temporarily make mouse skin transparent. When scientists applied tartrazine to living mice, it reduces light scattering, allowing researchers to see organs, muscles, and blood vessels beneath the skin without __45__ or special imaging equipment. Generally speaking, skin is __46__ because molecules like fats and proteins bend light in different directions. Tartrazine changes this temporarily, and washing it off with water can make the skin become normal again. This non-invasive method could help __47__ injuries and diseases, detect skin cancer early, and simplify blood drawing. However, human skin is thicker than mouse skin, so more testing is needed to determine if possible __48__ of this technology would work on humans.

However, human skin is thicker than mouse skin, so more testing is needed to determine if possible ＿＿＿＿ of this technology would work on humans.$r$, $r$[]$r$::jsonb, $r$["applications"]$r$::jsonb, $r$正確答案：applications。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["applications"]}], "wordBank": ["(A) monitor", "(B) opaque", "(C) applications", "(D) surgery"], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$7c1ce664a3050811758c823a662e9f23796781f26636d1230be566990cd1be92$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7c1ce664a3050811758c823a662e9f23796781f26636d1230be566990cd1be92$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
In 1995, Japan was shocked by a deadly subway attack. This was the work of Aum Shinrikyo, a religious group led by Asahara Shoko. __49__ He told people the world would end and only his followers would survive. The group grew quickly, with many believing his words. They even tried to win elections, but people became worried as the group became more extreme. __50__ The group's criminal deeds sowed the seeds of the tragedy that followed. After failing to win in elections, Asahara planned a bigger attack. On March 20, 1995, his followers put sarin gas on Tokyo subway trains. __51__ People fell sick, lost sight, and tried to escape. 14 people died, and thousands were hurt. The police found out it was Aum Shinrikyo and arrested Asahara and his followers. They were sentenced to death. __52__ As we remember this event, we hope it never happens again.

__49__ He told people the world would end and only his followers would survive.$r$, $r$["This gas is very dangerous and stops people from breathing.", "This attack left a deep pain on Japan.", "He started the group in 1984, mixing old religious ideas and saying he was a prophet.", "To understand how the tragedy happened, it is necessary to learn more about the tragic event.", "Despite public concerns, Asahara Shoko's followers continued to carry out small attacks and harm those who disagreed with them."]$r$::jsonb, $r$["He started the group in 1984, mixing old religious ideas and saying he was a prophet."]$r$::jsonb, $r$正確答案：(C)He started the group in 1984, mixing old religious ideas and saying he was a prophet.。$r$, $r${"paperNumber": 49, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$8f9175329d44fcace3bc5f00d05027bb1539d572dcc9eb1c4446e562684ab2aa$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8f9175329d44fcace3bc5f00d05027bb1539d572dcc9eb1c4446e562684ab2aa$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
In 1995, Japan was shocked by a deadly subway attack. This was the work of Aum Shinrikyo, a religious group led by Asahara Shoko. __49__ He told people the world would end and only his followers would survive. The group grew quickly, with many believing his words. They even tried to win elections, but people became worried as the group became more extreme. __50__ The group's criminal deeds sowed the seeds of the tragedy that followed. After failing to win in elections, Asahara planned a bigger attack. On March 20, 1995, his followers put sarin gas on Tokyo subway trains. __51__ People fell sick, lost sight, and tried to escape. 14 people died, and thousands were hurt. The police found out it was Aum Shinrikyo and arrested Asahara and his followers. They were sentenced to death. __52__ As we remember this event, we hope it never happens again.

__50__ The group's criminal deeds sowed the seeds of the tragedy that followed.$r$, $r$["This gas is very dangerous and stops people from breathing.", "This attack left a deep pain on Japan.", "He started the group in 1984, mixing old religious ideas and saying he was a prophet.", "To understand how the tragedy happened, it is necessary to learn more about the tragic event.", "Despite public concerns, Asahara Shoko's followers continued to carry out small attacks and harm those who disagreed with them."]$r$::jsonb, $r$["Despite public concerns, Asahara Shoko's followers continued to carry out small attacks and harm those who disagreed with them."]$r$::jsonb, $r$正確答案：(E)Despite public concerns, Asahara Shoko's followers continued to carry out small attacks and harm those who disagreed with them.。$r$, $r${"paperNumber": 50, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$adc0b18a0fcd990e1e16b7da672eda5adbab6983f3e9c86b4b4e55270e4d3868$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$adc0b18a0fcd990e1e16b7da672eda5adbab6983f3e9c86b4b4e55270e4d3868$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
In 1995, Japan was shocked by a deadly subway attack. This was the work of Aum Shinrikyo, a religious group led by Asahara Shoko. __49__ He told people the world would end and only his followers would survive. The group grew quickly, with many believing his words. They even tried to win elections, but people became worried as the group became more extreme. __50__ The group's criminal deeds sowed the seeds of the tragedy that followed. After failing to win in elections, Asahara planned a bigger attack. On March 20, 1995, his followers put sarin gas on Tokyo subway trains. __51__ People fell sick, lost sight, and tried to escape. 14 people died, and thousands were hurt. The police found out it was Aum Shinrikyo and arrested Asahara and his followers. They were sentenced to death. __52__ As we remember this event, we hope it never happens again.

__51__ People fell sick, lost sight, and tried to escape. 14 people died, and thousands were hurt.$r$, $r$["This gas is very dangerous and stops people from breathing.", "This attack left a deep pain on Japan.", "He started the group in 1984, mixing old religious ideas and saying he was a prophet.", "To understand how the tragedy happened, it is necessary to learn more about the tragic event.", "Despite public concerns, Asahara Shoko's followers continued to carry out small attacks and harm those who disagreed with them."]$r$::jsonb, $r$["This gas is very dangerous and stops people from breathing."]$r$::jsonb, $r$正確答案：(A)This gas is very dangerous and stops people from breathing.。$r$, $r${"paperNumber": 51, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$75458a47fca5871258bd5fc883f6b879305d6c68d9b72a9d96a90143c9d172c5$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$75458a47fca5871258bd5fc883f6b879305d6c68d9b72a9d96a90143c9d172c5$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
In 1995, Japan was shocked by a deadly subway attack. This was the work of Aum Shinrikyo, a religious group led by Asahara Shoko. __49__ He told people the world would end and only his followers would survive. The group grew quickly, with many believing his words. They even tried to win elections, but people became worried as the group became more extreme. __50__ The group's criminal deeds sowed the seeds of the tragedy that followed. After failing to win in elections, Asahara planned a bigger attack. On March 20, 1995, his followers put sarin gas on Tokyo subway trains. __51__ People fell sick, lost sight, and tried to escape. 14 people died, and thousands were hurt. The police found out it was Aum Shinrikyo and arrested Asahara and his followers. They were sentenced to death. __52__ As we remember this event, we hope it never happens again.

__52__ As we remember this event, we hope it never happens again.$r$, $r$["This gas is very dangerous and stops people from breathing.", "This attack left a deep pain on Japan.", "He started the group in 1984, mixing old religious ideas and saying he was a prophet.", "To understand how the tragedy happened, it is necessary to learn more about the tragic event.", "Despite public concerns, Asahara Shoko's followers continued to carry out small attacks and harm those who disagreed with them."]$r$::jsonb, $r$["To understand how the tragedy happened, it is necessary to learn more about the tragic event."]$r$::jsonb, $r$正確答案：(D)To understand how the tragedy happened, it is necessary to learn more about the tragic event.。$r$, $r${"paperNumber": 52, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$43dbb999233194b9e5094df5f8e359d576ac20dea86b42c485252f6a59ad54d6$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$43dbb999233194b9e5094df5f8e359d576ac20dea86b42c485252f6a59ad54d6$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-55 題】
Did you know that people around the world have different sleep patterns? Researchers from the University of Michigan studied global sleep patterns using a smartphone app called Entrain. They looked at how different factors, like culture, light exposure, and natural body clocks, affect the time people go to bed and wake up. The study found that people's bedtime is often influenced by social pressures, like work or school schedules, but their wake time is more controlled by their body's internal clock.

The study collected data from thousands of people in over 100 countries. It found that sleep duration varies from country to country. For example, people in Singapore and Japan get the least sleep, averaging around 7 hours and 24 minutes per night. In contrast, people in the Netherlands get the most sleep, averaging 8 hours and 12 minutes. The research also showed that middle-aged men tend to get less sleep than women, and that people who spend more time in natural sunlight sleep more and go to bed earlier.

Sleep is an essential part of human life. It helps our body rest, repair, and prepare for the next day. Although sleep is important for our health, many people do not get enough of it. For example, teenagers need about 8 to 10 hours of sleep each night on average. However, many high school students do not get enough sleep due to busy schedules, homework, and the use of electronic devices late at night. This can lead to something called "sleep debt," which happens when we get less sleep than we need. Sleep debt can make us feel tired, cause poor concentration, and lead to serious health problems like heart disease and obesity.

Sleep debt can be paid back, but it takes time. Adding extra sleep each night and following your body's natural sleep patterns without using alarms can help you recover. To reduce sleep debt, it's important to have a regular sleep schedule, limit screen time before bed, and create a comfortable sleeping environment. By understanding the importance of sleep and managing sleep debt, you can improve your health and daily performance.

What is the passage mainly about?$r$, $r$["Global sleep pattern and sleep debt", "Sleeping habits and sleep disorders", "Time management and work schedule", "Health care and sleeping environment"]$r$::jsonb, $r$["Global sleep pattern and sleep debt"]$r$::jsonb, $r$正確答案：(A)Global sleep pattern and sleep debt。$r$, $r${"paperNumber": 53, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "53-55"}$r$::jsonb, $r$c58293179a3dac8b20bc09a0675c938c958729d4e82c9bd1bf02eec86880018e$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c58293179a3dac8b20bc09a0675c938c958729d4e82c9bd1bf02eec86880018e$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-55 題】
Did you know that people around the world have different sleep patterns? Researchers from the University of Michigan studied global sleep patterns using a smartphone app called Entrain. They looked at how different factors, like culture, light exposure, and natural body clocks, affect the time people go to bed and wake up. The study found that people's bedtime is often influenced by social pressures, like work or school schedules, but their wake time is more controlled by their body's internal clock.

The study collected data from thousands of people in over 100 countries. It found that sleep duration varies from country to country. For example, people in Singapore and Japan get the least sleep, averaging around 7 hours and 24 minutes per night. In contrast, people in the Netherlands get the most sleep, averaging 8 hours and 12 minutes. The research also showed that middle-aged men tend to get less sleep than women, and that people who spend more time in natural sunlight sleep more and go to bed earlier.

Sleep is an essential part of human life. It helps our body rest, repair, and prepare for the next day. Although sleep is important for our health, many people do not get enough of it. For example, teenagers need about 8 to 10 hours of sleep each night on average. However, many high school students do not get enough sleep due to busy schedules, homework, and the use of electronic devices late at night. This can lead to something called "sleep debt," which happens when we get less sleep than we need. Sleep debt can make us feel tired, cause poor concentration, and lead to serious health problems like heart disease and obesity.

Sleep debt can be paid back, but it takes time. Adding extra sleep each night and following your body's natural sleep patterns without using alarms can help you recover. To reduce sleep debt, it's important to have a regular sleep schedule, limit screen time before bed, and create a comfortable sleeping environment. By understanding the importance of sleep and managing sleep debt, you can improve your health and daily performance.

According to the study, what influences people's bedtime the most?$r$, $r$["Their body's internal clock.", "Their diet and exercise habits.", "The amount of sunlight they get.", "Social pressures like work and school."]$r$::jsonb, $r$["Social pressures like work and school."]$r$::jsonb, $r$正確答案：(D)Social pressures like work and school.。$r$, $r${"paperNumber": 54, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "53-55"}$r$::jsonb, $r$83d9a629ac8a231da9e287a6416330ca75a174aad955cedce9dd1834213c2666$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$83d9a629ac8a231da9e287a6416330ca75a174aad955cedce9dd1834213c2666$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-55 題】
Did you know that people around the world have different sleep patterns? Researchers from the University of Michigan studied global sleep patterns using a smartphone app called Entrain. They looked at how different factors, like culture, light exposure, and natural body clocks, affect the time people go to bed and wake up. The study found that people's bedtime is often influenced by social pressures, like work or school schedules, but their wake time is more controlled by their body's internal clock.

The study collected data from thousands of people in over 100 countries. It found that sleep duration varies from country to country. For example, people in Singapore and Japan get the least sleep, averaging around 7 hours and 24 minutes per night. In contrast, people in the Netherlands get the most sleep, averaging 8 hours and 12 minutes. The research also showed that middle-aged men tend to get less sleep than women, and that people who spend more time in natural sunlight sleep more and go to bed earlier.

Sleep is an essential part of human life. It helps our body rest, repair, and prepare for the next day. Although sleep is important for our health, many people do not get enough of it. For example, teenagers need about 8 to 10 hours of sleep each night on average. However, many high school students do not get enough sleep due to busy schedules, homework, and the use of electronic devices late at night. This can lead to something called "sleep debt," which happens when we get less sleep than we need. Sleep debt can make us feel tired, cause poor concentration, and lead to serious health problems like heart disease and obesity.

Sleep debt can be paid back, but it takes time. Adding extra sleep each night and following your body's natural sleep patterns without using alarms can help you recover. To reduce sleep debt, it's important to have a regular sleep schedule, limit screen time before bed, and create a comfortable sleeping environment. By understanding the importance of sleep and managing sleep debt, you can improve your health and daily performance.

What do the researchers suggest to recover from sleep debt?$r$, $r$["Taking a walk every day and having a long nap once a week.", "Using an alarm clock to go to bed early and wake up very late.", "Sleeping more every night and maintaining natural sleep patterns.", "Getting more sunlight and working out regularly in the daytime."]$r$::jsonb, $r$["Sleeping more every night and maintaining natural sleep patterns."]$r$::jsonb, $r$正確答案：(C)Sleeping more every night and maintaining natural sleep patterns.。$r$, $r${"paperNumber": 55, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "53-55"}$r$::jsonb, $r$15dfacda9e14f59c7ad9fee1f61a55e0a34673b5ade3a7af3b3278e3f1400b47$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$15dfacda9e14f59c7ad9fee1f61a55e0a34673b5ade3a7af3b3278e3f1400b47$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-57 題】
The UK government aims to launch its first flying taxi by 2026, with regular operations expected by 2028, according to the Future of Flight action plan. This plan, developed with the aerospace industry, envisions a future with autonomous drones and flying taxis, with the first pilotless model predicted to take off by 2030.

Flying taxis belong to a family of vehicles called "eVTOLs" -- which stand for electric vertical take-off and landing aircraft. Gradually, they may replace expensive helicopter rides, offering faster travel between cities, such as a 26-minute journey from Liverpool to Leeds. However, even with the potential benefits, experts highlight several challenges to making flying taxis a reality. For example, where would flying taxis take off and land? There has not been enough investment in infrastructure in the UK so far, including building places for them to take off and land.

Getting flying taxis into the air would require confidence from the public to adopt this new technology. Security screening and certification processes are also key concerns. The convenience would have to be demonstrated to the wider public through technological advances in security screening. While the technology exists, the industry must ensure public confidence in the safety of these vehicles. Dr. Nadjim Horri from the University of Leicester believes that while regulation is catching up, widespread adoption will depend on proving the convenience and safety of flying taxis.

Andrea Wu, CEO of Urban Air Port, describes the 2028 timeline as ambitious, citing the need for more investment in infrastructure. However, she agrees that setting goals is necessary to drive progress. Eventually, achieving autonomous flying taxis by 2030 will require new regulations, significant technological advancements, and public trust.

What is the main idea of the passage?$r$, $r$["Flying taxis will replace expensive helicopter rides by 2030.", "Flying taxis are planned to be introduced by 2026 in the UK.", "Flying taxis need greater public recognition of their potential benefits.", "Flying taxis are faster and more efficient transportation in the UK."]$r$::jsonb, $r$["Flying taxis are planned to be introduced by 2026 in the UK."]$r$::jsonb, $r$正確答案：(B)Flying taxis are planned to be introduced by 2026 in the UK.。$r$, $r${"paperNumber": 56, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "56-57"}$r$::jsonb, $r$db207f3a4661814676e446febcea8078dcea2f25c9bf1ea7ae6e8f1bbd2cb6e0$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$db207f3a4661814676e446febcea8078dcea2f25c9bf1ea7ae6e8f1bbd2cb6e0$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-57 題】
The UK government aims to launch its first flying taxi by 2026, with regular operations expected by 2028, according to the Future of Flight action plan. This plan, developed with the aerospace industry, envisions a future with autonomous drones and flying taxis, with the first pilotless model predicted to take off by 2030.

Flying taxis belong to a family of vehicles called "eVTOLs" -- which stand for electric vertical take-off and landing aircraft. Gradually, they may replace expensive helicopter rides, offering faster travel between cities, such as a 26-minute journey from Liverpool to Leeds. However, even with the potential benefits, experts highlight several challenges to making flying taxis a reality. For example, where would flying taxis take off and land? There has not been enough investment in infrastructure in the UK so far, including building places for them to take off and land.

Getting flying taxis into the air would require confidence from the public to adopt this new technology. Security screening and certification processes are also key concerns. The convenience would have to be demonstrated to the wider public through technological advances in security screening. While the technology exists, the industry must ensure public confidence in the safety of these vehicles. Dr. Nadjim Horri from the University of Leicester believes that while regulation is catching up, widespread adoption will depend on proving the convenience and safety of flying taxis.

Andrea Wu, CEO of Urban Air Port, describes the 2028 timeline as ambitious, citing the need for more investment in infrastructure. However, she agrees that setting goals is necessary to drive progress. Eventually, achieving autonomous flying taxis by 2030 will require new regulations, significant technological advancements, and public trust.

Why does Andrea Wu describe the 2028 timeline as ambitious?$r$, $r$["The new technology for flying taxis does not exist yet.", "The public is not interested in using flying taxis at all.", "There is insufficient infrastructure for takeoff and landing.", "Flying taxis might be affected by weather conditions in the UK."]$r$::jsonb, $r$["There is insufficient infrastructure for takeoff and landing."]$r$::jsonb, $r$正確答案：(C)There is insufficient infrastructure for takeoff and landing.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "56-57"}$r$::jsonb, $r$97274876f69b33457ae13582872922494bc7041a72bac8b310bfe489415f8bff$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$97274876f69b33457ae13582872922494bc7041a72bac8b310bfe489415f8bff$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-63 題】
Emotional blackmail happens when someone uses fear, pressure, and shame to control another person. It often occurs in close relationships, like between partners, family members, or friends. The blackmailer makes a request and, if refused, turns up the heat until they get what they want. Over time, the victim may give in to avoid conflict. Emotional blackmailers may harm themselves, make threats, or make others feel bad. Some do it on purpose, while others don't realize their actions are harmful. How do you feel about emotional blackmail?

A. Alice
Emotional blackmail is harmful. It makes people feel bad and powerless. No one should control others through fear or by making them feel bad. However, if this happens, we should set clear limits and say "no" firmly.

B. Brian
Some people don't even know they're doing it! Maybe they learned it from their parents. But even if it's not on purpose, it's still wrong. People need healthier ways to express themselves instead of using shame or fear.

C. Cathy
If someone is suffering, isn't it normal to ask for help? I don't think it's always blackmail. Sometimes, people don't know how to express emotions properly and end up making others feel bad.

D. David
Is emotional blackmail always bad? For instance, parents might say, "If you do that again, I won't support you." If it's to protect their kids, is it really wrong? In some cases, I think it's the right choice to teach or protect someone.

E. Emily
It's not easy to walk away. Some people are stuck in relationships where blackmail happens daily. If they leave, they might lose their home or family, which is why getting help from someone who understands is important.

What field of study does the topic discussed in the passage most likely belong to?$r$, $r$["The study of mental health.", "The study of raising children.", "The study of brain science.", "The study of criminal justice."]$r$::jsonb, $r$["The study of mental health."]$r$::jsonb, $r$正確答案：(A)The study of mental health.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "58-63"}$r$::jsonb, $r$b330e588c3c43d7babb298ec198537d5ab5e124810f1e778f5ee1985a14f3fb7$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b330e588c3c43d7babb298ec198537d5ab5e124810f1e778f5ee1985a14f3fb7$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-63 題】
Emotional blackmail happens when someone uses fear, pressure, and shame to control another person. It often occurs in close relationships, like between partners, family members, or friends. The blackmailer makes a request and, if refused, turns up the heat until they get what they want. Over time, the victim may give in to avoid conflict. Emotional blackmailers may harm themselves, make threats, or make others feel bad. Some do it on purpose, while others don't realize their actions are harmful. How do you feel about emotional blackmail?

A. Alice
Emotional blackmail is harmful. It makes people feel bad and powerless. No one should control others through fear or by making them feel bad. However, if this happens, we should set clear limits and say "no" firmly.

B. Brian
Some people don't even know they're doing it! Maybe they learned it from their parents. But even if it's not on purpose, it's still wrong. People need healthier ways to express themselves instead of using shame or fear.

C. Cathy
If someone is suffering, isn't it normal to ask for help? I don't think it's always blackmail. Sometimes, people don't know how to express emotions properly and end up making others feel bad.

D. David
Is emotional blackmail always bad? For instance, parents might say, "If you do that again, I won't support you." If it's to protect their kids, is it really wrong? In some cases, I think it's the right choice to teach or protect someone.

E. Emily
It's not easy to walk away. Some people are stuck in relationships where blackmail happens daily. If they leave, they might lose their home or family, which is why getting help from someone who understands is important.

Which of the following is true about emotional blackmail?$r$, $r$["It is a method to teach people right from wrong.", "People who use it usually know they are doing something wrong.", "It almost always happens between people in romantic relationships.", "It is a way to pressure someone by using their feelings against themselves."]$r$::jsonb, $r$["It is a way to pressure someone by using their feelings against themselves."]$r$::jsonb, $r$正確答案：(D)It is a way to pressure someone by using their feelings against themselves.。$r$, $r${"paperNumber": 59, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "58-63"}$r$::jsonb, $r$39db6151579fb15f5a4a216ad3f32ce5ba0afc9cf0d236fd6dab4242bde5026c$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$39db6151579fb15f5a4a216ad3f32ce5ba0afc9cf0d236fd6dab4242bde5026c$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-63 題】
Emotional blackmail happens when someone uses fear, pressure, and shame to control another person. It often occurs in close relationships, like between partners, family members, or friends. The blackmailer makes a request and, if refused, turns up the heat until they get what they want. Over time, the victim may give in to avoid conflict. Emotional blackmailers may harm themselves, make threats, or make others feel bad. Some do it on purpose, while others don't realize their actions are harmful. How do you feel about emotional blackmail?

A. Alice
Emotional blackmail is harmful. It makes people feel bad and powerless. No one should control others through fear or by making them feel bad. However, if this happens, we should set clear limits and say "no" firmly.

B. Brian
Some people don't even know they're doing it! Maybe they learned it from their parents. But even if it's not on purpose, it's still wrong. People need healthier ways to express themselves instead of using shame or fear.

C. Cathy
If someone is suffering, isn't it normal to ask for help? I don't think it's always blackmail. Sometimes, people don't know how to express emotions properly and end up making others feel bad.

D. David
Is emotional blackmail always bad? For instance, parents might say, "If you do that again, I won't support you." If it's to protect their kids, is it really wrong? In some cases, I think it's the right choice to teach or protect someone.

E. Emily
It's not easy to walk away. Some people are stuck in relationships where blackmail happens daily. If they leave, they might lose their home or family, which is why getting help from someone who understands is important.

What does the bold word "it" in the first paragraph refer to?$r$, $r$["Making requests of others.", "Forming close relationships.", "Using emotional blackmail.", "Agreeing to something to avoid conflict."]$r$::jsonb, $r$["Using emotional blackmail."]$r$::jsonb, $r$正確答案：(C)Using emotional blackmail.。$r$, $r${"paperNumber": 60, "paper": "明倫高中 113 學年度第 2 學期第一次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "58-63"}$r$::jsonb, $r$b16c29540fb1c54964adc60f8b26a4f3819bcec59b8e07100d84a91c536d9eda$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b16c29540fb1c54964adc60f8b26a4f3819bcec59b8e07100d84a91c536d9eda$r$);

-- Q61 (fill, 2 blanks, 2 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 58-63 題】
Emotional blackmail happens when someone uses fear, pressure, and shame to control another person. It often occurs in close relationships, like between partners, family members, or friends. The blackmailer makes a request and, if refused, turns up the heat until they get what they want. Over time, the victim may give in to avoid conflict. Emotional blackmailers may harm themselves, make threats, or make others feel bad. Some do it on purpose, while others don't realize their actions are harmful. How do you feel about emotional blackmail?

A. Alice
Emotional blackmail is harmful. It makes people feel bad and powerless. No one should control others through fear or by making them feel bad. However, if this happens, we should set clear limits and say "no" firmly.

B. Brian
Some people don't even know they're doing it! Maybe they learned it from their parents. But even if it's not on purpose, it's still wrong. People need healthier ways to express themselves instead of using shame or fear.

C. Cathy
If someone is suffering, isn't it normal to ask for help? I don't think it's always blackmail. Sometimes, people don't know how to express emotions properly and end up making others feel bad.

D. David
Is emotional blackmail always bad? For instance, parents might say, "If you do that again, I won't support you." If it's to protect their kids, is it really wrong? In some cases, I think it's the right choice to teach or protect someone.

E. Emily
It's not easy to walk away. Some people are stuck in relationships where blackmail happens daily. If they leave, they might lose their home or family, which is why getting help from someone who understands is important.

The blackmailer would ＿＿＿＿ something, and if the other person refuses, they would keep pushing until they get their way. Emotional blackmailers might hurt themselves, make the other person feel ＿＿＿＿ or simply feel bad, or cause emotional pain to others.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：(1) request；(2) threatened。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["request"]}, {"hint": "", "points": 1, "answers": ["threatened"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$3cb2f031bbe496f9a9f401ae5b74e50f7bd11d466730ff838262aafcffbb4afa$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3cb2f031bbe496f9a9f401ae5b74e50f7bd11d466730ff838262aafcffbb4afa$r$);

-- Q62 (multiple, pick 2)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 58-63 題】
Emotional blackmail happens when someone uses fear, pressure, and shame to control another person. It often occurs in close relationships, like between partners, family members, or friends. The blackmailer makes a request and, if refused, turns up the heat until they get what they want. Over time, the victim may give in to avoid conflict. Emotional blackmailers may harm themselves, make threats, or make others feel bad. Some do it on purpose, while others don't realize their actions are harmful. How do you feel about emotional blackmail?

A. Alice
Emotional blackmail is harmful. It makes people feel bad and powerless. No one should control others through fear or by making them feel bad. However, if this happens, we should set clear limits and say "no" firmly.

B. Brian
Some people don't even know they're doing it! Maybe they learned it from their parents. But even if it's not on purpose, it's still wrong. People need healthier ways to express themselves instead of using shame or fear.

C. Cathy
If someone is suffering, isn't it normal to ask for help? I don't think it's always blackmail. Sometimes, people don't know how to express emotions properly and end up making others feel bad.

D. David
Is emotional blackmail always bad? For instance, parents might say, "If you do that again, I won't support you." If it's to protect their kids, is it really wrong? In some cases, I think it's the right choice to teach or protect someone.

E. Emily
It's not easy to walk away. Some people are stuck in relationships where blackmail happens daily. If they leave, they might lose their home or family, which is why getting help from someone who understands is important.

From responses (A) to (E) in the above discussion, which 2 people do not say if emotional blackmail is good or bad?$r$, $r$["Alice", "Brian", "Cathy", "David", "Emily"]$r$::jsonb, $r$["Cathy", "Emily"]$r$::jsonb, $r$正確答案：(C)Cathy、(E)Emily。$r$, $r${"pickCount": 2, "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$5980bee8c1e36ef04d4c4f83995d3e133522fe8783e0af11706e94c9401f9154$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5980bee8c1e36ef04d4c4f83995d3e133522fe8783e0af11706e94c9401f9154$r$);

-- Q63 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 58-63 題】
Emotional blackmail happens when someone uses fear, pressure, and shame to control another person. It often occurs in close relationships, like between partners, family members, or friends. The blackmailer makes a request and, if refused, turns up the heat until they get what they want. Over time, the victim may give in to avoid conflict. Emotional blackmailers may harm themselves, make threats, or make others feel bad. Some do it on purpose, while others don't realize their actions are harmful. How do you feel about emotional blackmail?

A. Alice
Emotional blackmail is harmful. It makes people feel bad and powerless. No one should control others through fear or by making them feel bad. However, if this happens, we should set clear limits and say "no" firmly.

B. Brian
Some people don't even know they're doing it! Maybe they learned it from their parents. But even if it's not on purpose, it's still wrong. People need healthier ways to express themselves instead of using shame or fear.

C. Cathy
If someone is suffering, isn't it normal to ask for help? I don't think it's always blackmail. Sometimes, people don't know how to express emotions properly and end up making others feel bad.

D. David
Is emotional blackmail always bad? For instance, parents might say, "If you do that again, I won't support you." If it's to protect their kids, is it really wrong? In some cases, I think it's the right choice to teach or protect someone.

E. Emily
It's not easy to walk away. Some people are stuck in relationships where blackmail happens daily. If they leave, they might lose their home or family, which is why getting help from someone who understands is important.

Besides emotional blackmail, which phrase in the passage also means "puts pressure on a person or situation in order to get what someone wants"? ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["turns up the heat"]$r$::jsonb, $r$正確答案：turns up the heat。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["turns up the heat"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$e7207bbab82a30a3666a9cd6af2064d0cacad9b9e2d189f55baa09280f4a732a$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e7207bbab82a30a3666a9cd6af2064d0cacad9b9e2d189f55baa09280f4a732a$r$);

-- Q64 (Spelling 1, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Laying a green Kuai Kuai, an iconic corn snack, next to a printer or a machine to wish it ＿＿＿＿ normally is an interesting office culture in Taiwan.$r$, $r$[]$r$::jsonb, $r$["function"]$r$::jsonb, $r$正確答案：function。$r$, $r${"blanks": [{"hint": "f__n", "points": 1, "answers": ["function"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$74821397e445d11cba61240eb0f76999f490c150b37fecfe49001e5891554a36$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$74821397e445d11cba61240eb0f76999f490c150b37fecfe49001e5891554a36$r$);

-- Q65 (Spelling 2, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When the man admitted his wrongdoing and apologized to those involved, his wife and children looked at him in ＿＿＿＿ for his honesty and courage.$r$, $r$[]$r$::jsonb, $r$["admiration"]$r$::jsonb, $r$正確答案：admiration。$r$, $r${"blanks": [{"hint": "a__n", "points": 1, "answers": ["admiration"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$172afa2a11b1230d4a771a5d863b36d70da11aca0f9bc4229610353ff6b04519$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$172afa2a11b1230d4a771a5d863b36d70da11aca0f9bc4229610353ff6b04519$r$);

-- Q66 (Spelling 3, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Andrew was ＿＿＿＿ to keep a balance between study and part-time work when he studied for a master's degree in Paris.$r$, $r$[]$r$::jsonb, $r$["struggling"]$r$::jsonb, $r$正確答案：struggling。$r$, $r${"blanks": [{"hint": "s__ling", "points": 1, "answers": ["struggling"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$f9367ed6149fa20ebd392c4366a344245089d206f09c6ebdb336341f72aba634$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f9367ed6149fa20ebd392c4366a344245089d206f09c6ebdb336341f72aba634$r$);

-- Q67 (Spelling 4, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The celebrity couple made a bombshell ＿＿＿＿ that they had been divorced, which was shocking but still earned support and understanding from their fans.$r$, $r$[]$r$::jsonb, $r$["announcement"]$r$::jsonb, $r$正確答案：announcement。$r$, $r${"blanks": [{"hint": "a__t", "points": 1, "answers": ["announcement"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$d20d4182ee81808ae69d0075db22176dd0978249bf14b0d3fe5f076fae3bfe9f$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d20d4182ee81808ae69d0075db22176dd0978249bf14b0d3fe5f076fae3bfe9f$r$);

-- Q68 (Spelling 5, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Working as delivery persons, or couriers, requires a high level of physical ＿＿＿＿, because they often need to load and deliver tons of packages in a day.$r$, $r$[]$r$::jsonb, $r$["strength"]$r$::jsonb, $r$正確答案：strength。$r$, $r${"blanks": [{"hint": "s__h", "points": 1, "answers": ["strength"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$59582cd2af950fb6babc55f9482df0785a11e4b163e3cd5043a37b4bc6040254$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$59582cd2af950fb6babc55f9482df0785a11e4b163e3cd5043a37b4bc6040254$r$);

-- Q69 (Spelling 6, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Elaine, a good friend of mine, is a Taurus and thus very ＿＿＿＿ stable. I've never seen her lose her temper or patience, not even once.$r$, $r$[]$r$::jsonb, $r$["emotionally"]$r$::jsonb, $r$正確答案：emotionally。$r$, $r${"blanks": [{"hint": "e__lly", "points": 1, "answers": ["emotionally"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$1ef843156972cc5c060068af52151f81527f034dd42a5645cf830c5a4c83be41$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1ef843156972cc5c060068af52151f81527f034dd42a5645cf830c5a4c83be41$r$);

-- Q70 (Spelling 7, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$People in Kiev, Ukraine worked and lived as usual the day before Feb. 24, 2022, for there was no ＿＿＿＿ that Russia would officially attack them the following day.$r$, $r$[]$r$::jsonb, $r$["indication"]$r$::jsonb, $r$正確答案：indication。$r$, $r${"blanks": [{"hint": "i__n", "points": 1, "answers": ["indication"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$86f18c2ef5495c70a3180f2911666f73c23936e6ba8232287e20b91a481e649e$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$86f18c2ef5495c70a3180f2911666f73c23936e6ba8232287e20b91a481e649e$r$);

-- Q71 (Spelling 8, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Cellphones are the most common ＿＿＿＿ that can direct most people's attention away from work and study.$r$, $r$[]$r$::jsonb, $r$["distraction"]$r$::jsonb, $r$正確答案：distraction。$r$, $r${"blanks": [{"hint": "d__n", "points": 1, "answers": ["distraction"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$6b8ce533cc5ffdfde12d319e3fe1f70c2c2f1b5d7c6e73da431b7b7993593d4e$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6b8ce533cc5ffdfde12d319e3fe1f70c2c2f1b5d7c6e73da431b7b7993593d4e$r$);

-- Q72 (Spelling 9, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Rose is ＿＿＿＿ to her work as an artist. She's never late for any work, seldom makes complaints, and always does her best in every stage performance.$r$, $r$[]$r$::jsonb, $r$["dedicated"]$r$::jsonb, $r$正確答案：dedicated。$r$, $r${"blanks": [{"hint": "d__ted", "points": 1, "answers": ["dedicated"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$82e677d007183726592cd1197f17638aa50bd6894c0f749293284c107596d527$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$82e677d007183726592cd1197f17638aa50bd6894c0f749293284c107596d527$r$);

-- Q73 (Spelling 10, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Media literacy is not just an ability to ＿＿＿＿ facts from misinformation, but also includes how you use, reflect and take action toward messages gained on social media.$r$, $r$[]$r$::jsonb, $r$["distinguish"]$r$::jsonb, $r$正確答案：distinguish。$r$, $r${"blanks": [{"hint": "d__h", "points": 1, "answers": ["distinguish"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$f901a652a3b7c7e5cc2e4b077a3625671fc3178b815111a56144bc5138f30eba$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f901a652a3b7c7e5cc2e4b077a3625671fc3178b815111a56144bc5138f30eba$r$);

-- Q74 (Spelling 11, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$He finally ＿＿＿＿ to murdering his wife after the police found more evidence and broke through his defenses.$r$, $r$[]$r$::jsonb, $r$["confessed"]$r$::jsonb, $r$正確答案：confessed。$r$, $r${"blanks": [{"hint": "c__sed", "points": 1, "answers": ["confessed"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$7783672e98b22e5355049a95a217898f6ba48f77b907f50da6c5a8aba9e8367d$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7783672e98b22e5355049a95a217898f6ba48f77b907f50da6c5a8aba9e8367d$r$);

-- Q75 (Spelling 12, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ child insisted on wearing only his favorite T-shirt, even though his parents had warned him that it was freezing cold outside.$r$, $r$[]$r$::jsonb, $r$["stubborn"]$r$::jsonb, $r$正確答案：stubborn。$r$, $r${"blanks": [{"hint": "s__n", "points": 1, "answers": ["stubborn"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$6a2f56d5c921dc74020293a4e8e5d6e3f2b6630e68263ae6df8b6d3ce5c9ee36$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a2f56d5c921dc74020293a4e8e5d6e3f2b6630e68263ae6df8b6d3ce5c9ee36$r$);

-- Q76 (Spelling 13, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Recent celebrity deaths have reminded us that life is short. We shall live a life of no ＿＿＿＿ by staying true to ourselves and pursuing our dreams today.$r$, $r$[]$r$::jsonb, $r$["regrets"]$r$::jsonb, $r$正確答案：regrets。$r$, $r${"blanks": [{"hint": "r__ts", "points": 1, "answers": ["regrets"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$80cfd4055a515a7c8f721599e3458c1ba0ba89a8da8a15e3d0eee34fc8605ccc$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$80cfd4055a515a7c8f721599e3458c1ba0ba89a8da8a15e3d0eee34fc8605ccc$r$);

-- Q77 (Spelling 14, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The teacher gave a detailed ＿＿＿＿ of the assignment and made sure that every student was clear about what to do.$r$, $r$[]$r$::jsonb, $r$["explanation"]$r$::jsonb, $r$正確答案：explanation。$r$, $r${"blanks": [{"hint": "e__n", "points": 1, "answers": ["explanation"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$9b2a7084a3287aed61c4764d30342b4bf3b4efdb3fdd59827e5d188d096bf29b$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b2a7084a3287aed61c4764d30342b4bf3b4efdb3fdd59827e5d188d096bf29b$r$);

-- Q78 (Spelling 15, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$It ＿＿＿＿ me when my teammates don't listen to my ideas in group projects. They are often quick to complain but slow to do any real work.$r$, $r$[]$r$::jsonb, $r$["frustrates"]$r$::jsonb, $r$正確答案：frustrates。$r$, $r${"blanks": [{"hint": "f__es", "points": 1, "answers": ["frustrates"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$5571cd0cb09a40d6a5debc1ba1f05605a19fb30dc8cee6951424066326bf97dd$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5571cd0cb09a40d6a5debc1ba1f05605a19fb30dc8cee6951424066326bf97dd$r$);

-- Q79 (Spelling 16, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$After losing two games in a row, the team was ＿＿＿＿ for a win or they would be out. So they practiced extra hard and focused on improving their teamwork.$r$, $r$[]$r$::jsonb, $r$["desperate"]$r$::jsonb, $r$正確答案：desperate。$r$, $r${"blanks": [{"hint": "d__e", "points": 1, "answers": ["desperate"]}], "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$beec0a2d892e1bafe2f330cea84d21f9b5e231d5d2508b98789214a247da12ad$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$beec0a2d892e1bafe2f330cea84d21f9b5e231d5d2508b98789214a247da12ad$r$);

-- Q80 (Translation 1)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$昨天老師問我們是否已對這個問題想出一個解方。(請注意時態）$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Yesterday the teacher asked us whether we had come up with a solution to this problem.$r$, $r${"referenceAnswer": "Yesterday the teacher asked us whether we had come up with a solution to this problem.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$3504d91b2aaba348de1dfe71e1be7546bc4cb5d96163979b8e0c3d5cf394f0ab$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3504d91b2aaba348de1dfe71e1be7546bc4cb5d96163979b8e0c3d5cf394f0ab$r$);

-- Q81 (Translation 2)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$看到他的手機被公車輾過，那個青少年哭得跟嬰兒一樣大聲。(Seeing...., S + V...as....as....)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Seeing his cellphone run over by a bus, the teenager cried as loud as a baby.$r$, $r${"referenceAnswer": "Seeing his cellphone run over by a bus, the teenager cried as loud as a baby.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高一 下學期 第一次段考"}$r$::jsonb, $r$672d4a28d80b30d2c7c909c4e109970ec8d5a2ebb45371558be650ddb3b8b26b$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$672d4a28d80b30d2c7c909c4e109970ec8d5a2ebb45371558be650ddb3b8b26b$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1f6ef3bc49734f2318b369ddbd4c5df4c315fa671e384fba7c14ef6e2aebd4d5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b1471067e2df03a255d84085146863411338bfeb1fc0e20bdc394c03f5d2872$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3afc39ed37610e6d143e5d7f089f0cd3054fd0eacc8dbb57aa6a3f586b425404$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8085c1bc1fe5b23caed8ffa1a13654c8900303662028d87a1612a1a082df3d9a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f3a14bfea2fc4bc597ccb22f0c743a890b42eca38b3ecacf70364b1c1834a950$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d9e5a08dce2992f04f3cabc00665b67a1324230b4f5f5448758566824ac7ab53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$986c0e6dab725cc92841cfe55b34a11d96acbe64bd94c9568d570c6a844e457e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6ef7daa1809274ebbeb8ed2b39d10eba12fe483250ebb58109b6ac25a80bfe80$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2bd24b43449d06ca35f8e4380bc7597f7c2d08a40c881c104bfdfc7f639eff7c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78d576a790beb58a6b780f984b33a6dc2a1d4352bff1fb19a374b993e4140264$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6c4940383ddb5dbb451b1cee4f13538ce5b4b3d037d821b22de3154ff43d68e2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$809917d6955afd25f1db76c2bfe16c58e57363b12041e32d210facca7d69061c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bbcd59634135cb134479b818638aae6b35cdcc82dcaae985afe3887a760e0bd3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c5b24d2dc34576cd8cd099b2f8520d80d581fc9d92539d7f66682508e67ec900$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$40e465851b93bdb55803709e76a5e43b413ac991562035dfcd24768b2299ea5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b55f4407e63de2635ea0b3bd5046827ed5819fa0406aa0b01c6fa3a91b681b2b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$76de91970b7423bcc91f4f41aea9213004d846b313a0b1b0cc1ea4a16277dc33$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0dac128e9d141932157a515b1f31304a46d4e676711662de8cb22488aa2c0d5d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$674ca00a9cbd4ee30eded8e0f62ada72934560e4723d6b32449328ca271c6ccc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3a845b53cc5cf433255522ae8eed6e139be6c49e6a9b3cb3852e44563c4e4551$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0e763d0b461a465df3b404f24da13efd3f4a5db36e607536111addb3c50cefde$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bc8d8735e361ea35a557dc0e48fd6629fd9d29d76db2a1c5b0e4049dfe4a1e5d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4fe66afec15bd78d47ab7536f457d5526fb33294025d5c3a4956b580afe8916b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ee3d2eb3d4669152884004cf88b63a936692891bb3b57fa40068037ea5737083$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$131c67e54f1e37e8ce480d0bd2adf117e9b2f996fb521097b06a60db9b537299$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$104fbc02f43a3530d3caeca13ac22b4ee1b3fde109f7e0d3389e4df1fd5b2307$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$146f544c9ad89b7bf999ad0ef57bccab0681f0450c470415796651e13bf0681e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f1a0fc86cca5a8616ccdb2c57b84787a711f495dfd9520adcb6745c894789512$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$528232ee0302e0dafcfdadfa586d31b470b715e057912025c698de6a33a6e9b2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$390d865c6abf9c0c14188260409b99b1a4d8a6fdac4652d55cfc92dfe0cb63ce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$12fabed4822a06e6d86e2a19af2745d8faff19e0a5aaee6ff9720501a240ee6d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$05d0370666c2bf78ae12ddc8e69bb1af4dbc0ee3fe507ec003a06bf8ed3468ba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0bb636fa2b5b0e9e3c7868cb0dea0986f5a9b9591b6cbf744ffacbaa256d00f4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$05c34b8c276f5042eb2e8d6f65b7d900c98fdabde31942cb589977098fd1ba4a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f0f8242db5b07e77a5ceed4e079a5afd27c7b09e759abe740cc3c25906e74c3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de6c679b9057b9912ace59659f39fa1556996bb679212f2c6d127402328ee071$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f111e5081d5bbf3100f1fdeeecedf63778038372b6b75980e87ab0f8458d84bc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$003ed06c9b5faa41ff0fbf139c822a4f5aedf486568e36e0ecd5a39648eb08eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$66eb1b1f161c7eb41832f1064618e354c4b1fe2d54ff4aa0164ec638ad4218ef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10db727423365827c10f5d1c3d297e48b58bf50729eccae3e175446e4daf673c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca5b23e8e0ae980e3cf9c583a22cd107fcda9223ed4112be3c26097f8c286c6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$52e60d8b8aa5a76abffda2d7b96a2eeea44d87c56546f336b7117b61cae75a80$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8d2960505ce3130ca412023392b278ed1ae237a2bd66fb6d2201a0ce966457fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$25bae2ac8e08ca17f2fa564cba42b6727845c8d87f48167528da0b6bd281742e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6581f20669eee8d706e762b5a0e6062e07777c4919718547b7e1349a34f27ba6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c7472fa7cfd42975b1dde2077960d2401c343a174cd89f63389b3883ad0eff43$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0d4ba9384c3b3f5ae0ca5e4dd63da601d636d8e602c08a7123666038667149fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7c1ce664a3050811758c823a662e9f23796781f26636d1230be566990cd1be92$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8f9175329d44fcace3bc5f00d05027bb1539d572dcc9eb1c4446e562684ab2aa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$adc0b18a0fcd990e1e16b7da672eda5adbab6983f3e9c86b4b4e55270e4d3868$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$75458a47fca5871258bd5fc883f6b879305d6c68d9b72a9d96a90143c9d172c5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$43dbb999233194b9e5094df5f8e359d576ac20dea86b42c485252f6a59ad54d6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c58293179a3dac8b20bc09a0675c938c958729d4e82c9bd1bf02eec86880018e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$83d9a629ac8a231da9e287a6416330ca75a174aad955cedce9dd1834213c2666$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$15dfacda9e14f59c7ad9fee1f61a55e0a34673b5ade3a7af3b3278e3f1400b47$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$db207f3a4661814676e446febcea8078dcea2f25c9bf1ea7ae6e8f1bbd2cb6e0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$97274876f69b33457ae13582872922494bc7041a72bac8b310bfe489415f8bff$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b330e588c3c43d7babb298ec198537d5ab5e124810f1e778f5ee1985a14f3fb7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$39db6151579fb15f5a4a216ad3f32ce5ba0afc9cf0d236fd6dab4242bde5026c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b16c29540fb1c54964adc60f8b26a4f3819bcec59b8e07100d84a91c536d9eda$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3cb2f031bbe496f9a9f401ae5b74e50f7bd11d466730ff838262aafcffbb4afa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5980bee8c1e36ef04d4c4f83995d3e133522fe8783e0af11706e94c9401f9154$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e7207bbab82a30a3666a9cd6af2064d0cacad9b9e2d189f55baa09280f4a732a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$74821397e445d11cba61240eb0f76999f490c150b37fecfe49001e5891554a36$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$172afa2a11b1230d4a771a5d863b36d70da11aca0f9bc4229610353ff6b04519$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f9367ed6149fa20ebd392c4366a344245089d206f09c6ebdb336341f72aba634$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d20d4182ee81808ae69d0075db22176dd0978249bf14b0d3fe5f076fae3bfe9f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$59582cd2af950fb6babc55f9482df0785a11e4b163e3cd5043a37b4bc6040254$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1ef843156972cc5c060068af52151f81527f034dd42a5645cf830c5a4c83be41$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$86f18c2ef5495c70a3180f2911666f73c23936e6ba8232287e20b91a481e649e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6b8ce533cc5ffdfde12d319e3fe1f70c2c2f1b5d7c6e73da431b7b7993593d4e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$82e677d007183726592cd1197f17638aa50bd6894c0f749293284c107596d527$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f901a652a3b7c7e5cc2e4b077a3625671fc3178b815111a56144bc5138f30eba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7783672e98b22e5355049a95a217898f6ba48f77b907f50da6c5a8aba9e8367d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a2f56d5c921dc74020293a4e8e5d6e3f2b6630e68263ae6df8b6d3ce5c9ee36$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$80cfd4055a515a7c8f721599e3458c1ba0ba89a8da8a15e3d0eee34fc8605ccc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b2a7084a3287aed61c4764d30342b4bf3b4efdb3fdd59827e5d188d096bf29b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5571cd0cb09a40d6a5debc1ba1f05605a19fb30dc8cee6951424066326bf97dd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$beec0a2d892e1bafe2f330cea84d21f9b5e231d5d2508b98789214a247da12ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3504d91b2aaba348de1dfe71e1be7546bc4cb5d96163979b8e0c3d5cf394f0ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$5b9cb94f-eff2-4a9d-b472-d92a8513ed94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:92b10127-ddd5-4152-9366-ba995d3626a0", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$672d4a28d80b30d2c7c909c4e109970ec8d5a2ebb45371558be650ddb3b8b26b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1f6ef3bc49734f2318b369ddbd4c5df4c315fa671e384fba7c14ef6e2aebd4d5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b1471067e2df03a255d84085146863411338bfeb1fc0e20bdc394c03f5d2872$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3afc39ed37610e6d143e5d7f089f0cd3054fd0eacc8dbb57aa6a3f586b425404$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8085c1bc1fe5b23caed8ffa1a13654c8900303662028d87a1612a1a082df3d9a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f3a14bfea2fc4bc597ccb22f0c743a890b42eca38b3ecacf70364b1c1834a950$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d9e5a08dce2992f04f3cabc00665b67a1324230b4f5f5448758566824ac7ab53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$986c0e6dab725cc92841cfe55b34a11d96acbe64bd94c9568d570c6a844e457e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6ef7daa1809274ebbeb8ed2b39d10eba12fe483250ebb58109b6ac25a80bfe80$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2bd24b43449d06ca35f8e4380bc7597f7c2d08a40c881c104bfdfc7f639eff7c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78d576a790beb58a6b780f984b33a6dc2a1d4352bff1fb19a374b993e4140264$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6c4940383ddb5dbb451b1cee4f13538ce5b4b3d037d821b22de3154ff43d68e2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$809917d6955afd25f1db76c2bfe16c58e57363b12041e32d210facca7d69061c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bbcd59634135cb134479b818638aae6b35cdcc82dcaae985afe3887a760e0bd3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c5b24d2dc34576cd8cd099b2f8520d80d581fc9d92539d7f66682508e67ec900$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$40e465851b93bdb55803709e76a5e43b413ac991562035dfcd24768b2299ea5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b55f4407e63de2635ea0b3bd5046827ed5819fa0406aa0b01c6fa3a91b681b2b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$76de91970b7423bcc91f4f41aea9213004d846b313a0b1b0cc1ea4a16277dc33$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0dac128e9d141932157a515b1f31304a46d4e676711662de8cb22488aa2c0d5d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$674ca00a9cbd4ee30eded8e0f62ada72934560e4723d6b32449328ca271c6ccc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3a845b53cc5cf433255522ae8eed6e139be6c49e6a9b3cb3852e44563c4e4551$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0e763d0b461a465df3b404f24da13efd3f4a5db36e607536111addb3c50cefde$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bc8d8735e361ea35a557dc0e48fd6629fd9d29d76db2a1c5b0e4049dfe4a1e5d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4fe66afec15bd78d47ab7536f457d5526fb33294025d5c3a4956b580afe8916b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ee3d2eb3d4669152884004cf88b63a936692891bb3b57fa40068037ea5737083$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$131c67e54f1e37e8ce480d0bd2adf117e9b2f996fb521097b06a60db9b537299$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$104fbc02f43a3530d3caeca13ac22b4ee1b3fde109f7e0d3389e4df1fd5b2307$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$146f544c9ad89b7bf999ad0ef57bccab0681f0450c470415796651e13bf0681e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f1a0fc86cca5a8616ccdb2c57b84787a711f495dfd9520adcb6745c894789512$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$528232ee0302e0dafcfdadfa586d31b470b715e057912025c698de6a33a6e9b2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$390d865c6abf9c0c14188260409b99b1a4d8a6fdac4652d55cfc92dfe0cb63ce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$12fabed4822a06e6d86e2a19af2745d8faff19e0a5aaee6ff9720501a240ee6d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$05d0370666c2bf78ae12ddc8e69bb1af4dbc0ee3fe507ec003a06bf8ed3468ba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0bb636fa2b5b0e9e3c7868cb0dea0986f5a9b9591b6cbf744ffacbaa256d00f4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$05c34b8c276f5042eb2e8d6f65b7d900c98fdabde31942cb589977098fd1ba4a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f0f8242db5b07e77a5ceed4e079a5afd27c7b09e759abe740cc3c25906e74c3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de6c679b9057b9912ace59659f39fa1556996bb679212f2c6d127402328ee071$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f111e5081d5bbf3100f1fdeeecedf63778038372b6b75980e87ab0f8458d84bc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$003ed06c9b5faa41ff0fbf139c822a4f5aedf486568e36e0ecd5a39648eb08eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$66eb1b1f161c7eb41832f1064618e354c4b1fe2d54ff4aa0164ec638ad4218ef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10db727423365827c10f5d1c3d297e48b58bf50729eccae3e175446e4daf673c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca5b23e8e0ae980e3cf9c583a22cd107fcda9223ed4112be3c26097f8c286c6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$52e60d8b8aa5a76abffda2d7b96a2eeea44d87c56546f336b7117b61cae75a80$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8d2960505ce3130ca412023392b278ed1ae237a2bd66fb6d2201a0ce966457fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$25bae2ac8e08ca17f2fa564cba42b6727845c8d87f48167528da0b6bd281742e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6581f20669eee8d706e762b5a0e6062e07777c4919718547b7e1349a34f27ba6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c7472fa7cfd42975b1dde2077960d2401c343a174cd89f63389b3883ad0eff43$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0d4ba9384c3b3f5ae0ca5e4dd63da601d636d8e602c08a7123666038667149fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7c1ce664a3050811758c823a662e9f23796781f26636d1230be566990cd1be92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8f9175329d44fcace3bc5f00d05027bb1539d572dcc9eb1c4446e562684ab2aa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$adc0b18a0fcd990e1e16b7da672eda5adbab6983f3e9c86b4b4e55270e4d3868$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$75458a47fca5871258bd5fc883f6b879305d6c68d9b72a9d96a90143c9d172c5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$43dbb999233194b9e5094df5f8e359d576ac20dea86b42c485252f6a59ad54d6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c58293179a3dac8b20bc09a0675c938c958729d4e82c9bd1bf02eec86880018e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$83d9a629ac8a231da9e287a6416330ca75a174aad955cedce9dd1834213c2666$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$15dfacda9e14f59c7ad9fee1f61a55e0a34673b5ade3a7af3b3278e3f1400b47$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$db207f3a4661814676e446febcea8078dcea2f25c9bf1ea7ae6e8f1bbd2cb6e0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$97274876f69b33457ae13582872922494bc7041a72bac8b310bfe489415f8bff$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b330e588c3c43d7babb298ec198537d5ab5e124810f1e778f5ee1985a14f3fb7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$39db6151579fb15f5a4a216ad3f32ce5ba0afc9cf0d236fd6dab4242bde5026c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b16c29540fb1c54964adc60f8b26a4f3819bcec59b8e07100d84a91c536d9eda$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3cb2f031bbe496f9a9f401ae5b74e50f7bd11d466730ff838262aafcffbb4afa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5980bee8c1e36ef04d4c4f83995d3e133522fe8783e0af11706e94c9401f9154$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e7207bbab82a30a3666a9cd6af2064d0cacad9b9e2d189f55baa09280f4a732a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$74821397e445d11cba61240eb0f76999f490c150b37fecfe49001e5891554a36$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$172afa2a11b1230d4a771a5d863b36d70da11aca0f9bc4229610353ff6b04519$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f9367ed6149fa20ebd392c4366a344245089d206f09c6ebdb336341f72aba634$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d20d4182ee81808ae69d0075db22176dd0978249bf14b0d3fe5f076fae3bfe9f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$59582cd2af950fb6babc55f9482df0785a11e4b163e3cd5043a37b4bc6040254$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1ef843156972cc5c060068af52151f81527f034dd42a5645cf830c5a4c83be41$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$86f18c2ef5495c70a3180f2911666f73c23936e6ba8232287e20b91a481e649e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6b8ce533cc5ffdfde12d319e3fe1f70c2c2f1b5d7c6e73da431b7b7993593d4e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$82e677d007183726592cd1197f17638aa50bd6894c0f749293284c107596d527$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f901a652a3b7c7e5cc2e4b077a3625671fc3178b815111a56144bc5138f30eba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7783672e98b22e5355049a95a217898f6ba48f77b907f50da6c5a8aba9e8367d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a2f56d5c921dc74020293a4e8e5d6e3f2b6630e68263ae6df8b6d3ce5c9ee36$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$80cfd4055a515a7c8f721599e3458c1ba0ba89a8da8a15e3d0eee34fc8605ccc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b2a7084a3287aed61c4764d30342b4bf3b4efdb3fdd59827e5d188d096bf29b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5571cd0cb09a40d6a5debc1ba1f05605a19fb30dc8cee6951424066326bf97dd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$beec0a2d892e1bafe2f330cea84d21f9b5e231d5d2508b98789214a247da12ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3504d91b2aaba348de1dfe71e1be7546bc4cb5d96163979b8e0c3d5cf394f0ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第一次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$672d4a28d80b30d2c7c909c4e109970ec8d5a2ebb45371558be650ddb3b8b26b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
