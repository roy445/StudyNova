-- 明倫高中 112-2 第一次期中考 英文（高二，112 學年度第 2 學期，一段）：
-- 45 single-choice + 37 fill + 0 multiple + 2 translation questions.
-- Source: Wei's own paper (臺北市立明倫高級中學 112學年度 第2學期 第一次期中考
-- 二年級英文科試題，適用班級 201-215；範圍：Book 4 Lesson 1-3 Review I、All+ March
-- Week 1-Week 3、單字書 Level 4 U7-11；【試題共 5 頁】+ 空白 1 頁 + 解答 1 頁 +
-- 空白 1 頁 = 8 頁 PDF）。題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、
-- 未生成任何題目。
--
-- GRADE / TITLE: formal_scope.grade = 2; TITLE: hub name is "高二 下學期 第一次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」).
-- The most prominent topic is the boat schools cloze (Q11-20, Bangladesh); the SQL slug
-- is boat-schools. School/year/scope live only in this header comment and in question
-- source_label / chapter fields; the public hub shows only the title.
-- formal_scope.grade = 2 and question_banks.grade = "2".
--
-- SEMESTER: semester 2 = 2 (formal_scope.semester = 2, jsonb). Recorded also in
-- transcription.md and the JSON "semester" fields ("下學期").
-- 段：第一次期中考 = 一段 (recorded in transcription.md and this header).
--
-- POINTS: Q1-63 1 pt each; Q64-67 Structure 2 pts each (the section is 8% for 4
-- questions, i.e. 2 pts each — the paper assigns no per-question % here, so this is
-- the section % divided evenly, flagged below); Q68 Reading 2 pts (section 2% for
-- 1 question); Q69/Q70 mixed 3 pts each (printed "3%" each); Q71-82 Part III
-- vocabulary 1 pt each (section 12% for 12 items); Q83-84 translation 0 pts auto
-- (maxPoints 4 each). target_score = 91.
-- timeLimitSeconds = 84 * 60 = 5040.
-- Q69 accepts three flaw words (Pride / Indifference / Self-love — key: "Whatever is
-- reasonable."); Q72 accepts relieve / release / reduce; Q74 accepts resistant /
-- reluctant. All alternates are from the key, stored in metadata.blanks[i].answers.
-- Q70's answer is a sentence ("The bulb might rot."); the online fill scorer is
-- case-insensitive exact match, so students must type that sentence — flagged below.
--
-- NUMBERING: the paper numbers Part III afresh (Vocabulary 1-12, Translation 1-2).
-- Online they are Q71-82 and Q83-84 so the bank stays Q1-Q84 continuous. The paper's
-- own numbers are recorded per question as paperLabel in transcribed-q71-84.json, in
-- answers.json (numbering_note), and in transcription.md.
--
-- TARGET_SCORE: 91 (auto-scored only; translations excluded). TIME LIMIT: 5040s
-- (84 questions x 60s). HUB_ID/BANK_ID are fresh uuid4s generated at build time;
-- the SQL is idempotent: hub/bank/question INSERTs use WHERE NOT EXISTS on the
-- fingerprint/scope, memberships ON CONFLICT DO NOTHING.
--
-- BANK createdBy: (SELECT id FROM users WHERE role = 'owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   第一部份 選擇題 73%: Q1-10 Vocabulary: 10; Q11-40 Cloze: 30 (11-20 boat schools 10,
--   21-30 Abu Simbel/Kaohsiung 10, 31-40 Les Miserables 10); Q41-63 Fill-in: 23
--   (41-48 Grasse 8, 49-54 spring equinox 6, 55-58 empanada 4, 59-63 Costa Rica 5)
--   — INCLUDED as type "fill", 1 blank each, 1 pt each, with metadata.wordBank from the
--   printed banks; Q64-67 Structure: 4 (octopuses, shared options A-D, 2 pts each);
--   Q68 Reading Comprehension: 1 (Narges Mohammadi, 2 pts).
--   第二部份 混合題 6%: Q69-70 (Narcissus flaw word 3 pts + planting-tips answer 3 pts)
--   — INCLUDED as type "fill" with the Narcissus story + planting tips as group passage.
--   第三部份 非選擇題 21%: Vocabulary 12 items (paper numbers 1-12) — INCLUDED as type
--   "fill" (fill-spelling), 1 pt each, letter hints in metadata.blanks[i].hint; Translation
--   2 items (paper numbers 1-2) — INCLUDED as type "translation", 0 pts, maxPoints 4 each,
--   referenceAnswer from the key ("/" segment marks joined into sentences).
-- TOTAL in this SQL: 84 questions (45 single + 37 fill + 0 multiple +
-- 2 translation), 1 hub, 1 bank. TOTAL paper questions: 84 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: ALL answers read from the paper's PDF p.7 解答
-- (明倫高中 112學年度第二學期高二英文第一次期中考解答); none guessed.
-- Cross-check (this generator, fail-loud): every single-choice answer letter exists in
-- that question's options; every blank-filling answer code exists in its group option
-- bank; every spelling word matches its letter hint. Semantic spot-checks pass: e.g.
-- Q1 C (moderate), Q11 D (access), Q12 B (apears to have), Q17 C (accomodate),
-- Q21 D (balance), Q27 C (decades-old), Q31 D (accused), Q41 C (stands out),
-- Q43 AC (owing to), Q48 AD (by), Q49 D (signals), Q55 B (consisting), Q59 A (packed),
-- Q64 C, Q65 A, Q66 D, Q67 B, Q68 C, Q69 Pride, Q70 The bulb might rot., Q71 identical,
-- Q72 relieve, Q74 resistant, Q82 productivity.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q12 option (B) is printed "apears to have"
-- (missing a p); the key answer is B. (2) Q17 option (C) is printed "accomodate"
-- (one m); the key answer is C. (3) Q44 stem says "that perfume be robbed on leather
-- gloves" (robbed, not rubbed); Q46 stem says "in southern eastern France". Both kept
-- verbatim. (4) Q64-67/Q68 points (2 pts each) are derived from the printed section %
-- (Structure 8% / 4 questions; Reading 2% / 1 question), not a per-question print.
-- (5) Q70's sentence answer is graded by exact (case-insensitive) match online.
-- (6) Spelling hint underscore counts are approximate in this paper (e.g. Q76 "c_____e"
-- for "clue"); answers taken from the key, hints stored as printed.
-- (7) The paper prints a small daffodil photo beside the Narcissus story (p.5, repeated
-- on the p.7 answer sheet). No question refers to it; cropped to
-- daffodil-narcissus.png in this work dir for Wei to upload to public/ if wanted.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$高二 下學期 第一次段考 專屬題庫$r$, $r$臺北市立明倫高級中學 112學年度 第2學期 第一次期中考 二年級英文科試題：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:a796007d-256d-4d46-b23a-2356ca802c3d$r$, $r$exam$r$, $r${"examHubId": "a796007d-256d-4d46-b23a-2356ca802c3d"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:a796007d-256d-4d46-b23a-2356ca802c3d$r$);

-- Exam hub (published, any school, grade 2, first midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$a796007d-256d-4d46-b23a-2356ca802c3d$r$::uuid, $r$高二 下學期 第一次段考$r$, $r$senior$r$, $r$$r$, 2, $r$第一次期中考$r$, 91, NULL, NULL, $r$published$r$, $r$高二 下學期 第一次段考：84 題（45 題單選題＋37 題填充題＋2 題翻譯），自動計分滿分 91 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "subject": "英文", "examNumber": "第一次期中考", "semester": 2, "chapters": ["Book 4 Lesson 1-3", "Review I", "All+ March Week 1-Week 3", "單字書 Level 4 U7-11"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 5040}$r$::jsonb, $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$a796007d-256d-4d46-b23a-2356ca802c3d$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A ______ amount of red wine is said to be good for health and help one to have a good night sleep.$r$, $r$["severe", "mere", "moderate", "distinct"]$r$::jsonb, $r$["moderate"]$r$::jsonb, $r$正確答案：(C)moderate。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$18bce771368be785448a1777d3f007debfd85e8e350232d812eb0882288c439f$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$18bce771368be785448a1777d3f007debfd85e8e350232d812eb0882288c439f$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$After the publication of the Harry Potter series, J. K. Rowling gained ______ worldwide and became a household name.$r$, $r$["satisfaction", "recognition", "restriction", "presentation"]$r$::jsonb, $r$["recognition"]$r$::jsonb, $r$正確答案：(B)recognition。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$0cfe777a65c9c352111b000ceaff042a322dffd259871cca01c30f0b4c9dd1cb$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0cfe777a65c9c352111b000ceaff042a322dffd259871cca01c30f0b4c9dd1cb$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Cartoons and animation have ______ attraction to both kids and young adults around the globe.$r$, $r$["precise", "primitive", "terrible", "universal"]$r$::jsonb, $r$["universal"]$r$::jsonb, $r$正確答案：(D)universal。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$c5d9906895b318d8dd0cce8c9360a85e09d083c119dc971cdc34454786f29c36$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c5d9906895b318d8dd0cce8c9360a85e09d083c119dc971cdc34454786f29c36$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Even though the new drug for the disease is still in its ______ stage, those who suffer from the disease are willing to take a try.$r$, $r$["experimental", "favorable", "visual", "realistic"]$r$::jsonb, $r$["experimental"]$r$::jsonb, $r$正確答案：(A)experimental。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$0534c9fd78ba9a675537190fad6875d2de98035bd129f516f77dc30fd4a1e605$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0534c9fd78ba9a675537190fad6875d2de98035bd129f516f77dc30fd4a1e605$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Hard as we humans try, we still can’t ______ when an earthquake may occur.$r$, $r$["devise", "neglect", "convey", "predict"]$r$::jsonb, $r$["predict"]$r$::jsonb, $r$正確答案：(D)predict。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$f437de0f5e3ae0be1bc294947a5998ca5f1c4aad6b2c89429ece29571695f442$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f437de0f5e3ae0be1bc294947a5998ca5f1c4aad6b2c89429ece29571695f442$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$He is a reserved person. ______, he tends to think carefully before he says anything openly.$r$, $r$["Namely", "Potentially", "Absolutely", "Subsequently"]$r$::jsonb, $r$["Namely"]$r$::jsonb, $r$正確答案：(A)Namely。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$32428fc698e2d596c3de1b221eec04dc87417aee20f8aeb27166d8cb1cad2260$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$32428fc698e2d596c3de1b221eec04dc87417aee20f8aeb27166d8cb1cad2260$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In order to create a sustainable neighborhood, it is crucial for all members to devote themselves and ______ in activities in the community.$r$, $r$["exhaust", "transform", "participate", "fulfill"]$r$::jsonb, $r$["participate"]$r$::jsonb, $r$正確答案：(C)participate。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a0ec147f25b1afce26004ddadf33a9686e3116a9b5c2eb88e6f22adab92f176c$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a0ec147f25b1afce26004ddadf33a9686e3116a9b5c2eb88e6f22adab92f176c$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In the meeting, the boss ______ his proposal as nonsense, which made him overwhelmed with anxiety and anger.$r$, $r$["complicated", "dismissed", "revised", "disputed"]$r$::jsonb, $r$["dismissed"]$r$::jsonb, $r$正確答案：(B)dismissed。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$69feb188c14e58da09639ab6acafa9559c31ca4673e3f58ea5dc0ba74de55a89$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$69feb188c14e58da09639ab6acafa9559c31ca4673e3f58ea5dc0ba74de55a89$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$When the army ______ from the battlefield, a lot of soldiers had been seriously wounded.$r$, $r$["promoted", "discouraged", "withdrew", "confessed"]$r$::jsonb, $r$["withdrew"]$r$::jsonb, $r$正確答案：(C)withdrew。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$b7b2fac9805ccf53dc613cd5ec0387dff70dd5e65e5644c431c0316798514407$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b7b2fac9805ccf53dc613cd5ec0387dff70dd5e65e5644c431c0316798514407$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$With great speed and ______, the intelligent girl solved the tough puzzle and won first place.$r$, $r$["dignity", "accuracy", "maturity", "dependence"]$r$::jsonb, $r$["accuracy"]$r$::jsonb, $r$正確答案：(B)accuracy。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$3253f5aed1392e99768b424652d594bcc0c3e985258e5043eb02302eb0b2cdb0$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3253f5aed1392e99768b424652d594bcc0c3e985258e5043eb02302eb0b2cdb0$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

As a result, children are often denied __11__ to proper schooling.$r$, $r$["finance", "nutrition", "justice", "access"]$r$::jsonb, $r$["access"]$r$::jsonb, $r$正確答案：(D)access。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$7a3ddf5cbf180b474ae6001223cb8aeaa8feb1e2cd7b19299258d08c3a5fb259$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7a3ddf5cbf180b474ae6001223cb8aeaa8feb1e2cd7b19299258d08c3a5fb259$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools!$r$, $r$["supposes to", "apears to have", "has been", "manages to"]$r$::jsonb, $r$["apears to have"]$r$::jsonb, $r$正確答案：(B)apears to have。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$1c4cf151b2c00b2004591f6ec3d80b6ade5ab60808627504ca6cf193ec4559bd$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1c4cf151b2c00b2004591f6ec3d80b6ade5ab60808627504ca6cf193ec4559bd$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

__13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.$r$, $r$["Launched", "Publishing", "To establish", "After found"]$r$::jsonb, $r$["Launched"]$r$::jsonb, $r$正確答案：(A)Launched。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$901ebc9a39fb78bf3ae2db7c5d4460f36ef5484e03324a2ba1d1ce13f17ebad3$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$901ebc9a39fb78bf3ae2db7c5d4460f36ef5484e03324a2ba1d1ce13f17ebad3$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

Launched in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.$r$, $r$["as a whole", "put simply", "up to", "subjected to"]$r$::jsonb, $r$["up to"]$r$::jsonb, $r$正確答案：(C)up to。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$994f20503d9dd9663524d7c3d568018e61f0bccdb93a3b743a8fc6f37e8721c0$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$994f20503d9dd9663524d7c3d568018e61f0bccdb93a3b743a8fc6f37e8721c0$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything.$r$, $r$["in order to", "in addition to", "aim to", "due to"]$r$::jsonb, $r$["in order to"]$r$::jsonb, $r$正確答案：(A)in order to。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$e5cc06b38e9eebbe679cbc076bc2f657e41497181199d87f229c288ca98daa97$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e5cc06b38e9eebbe679cbc076bc2f657e41497181199d87f229c288ca98daa97$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

__16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat.$r$, $r$["Moreover", "However", "Therefore", "What’s worse"]$r$::jsonb, $r$["Moreover"]$r$::jsonb, $r$正確答案：(A)Moreover。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$33ed2a83a6316ff2abd54c0ff6448e0b6ac480e19298084ec4eaf85afba8fb3c$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$33ed2a83a6316ff2abd54c0ff6448e0b6ac480e19298084ec4eaf85afba8fb3c$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

Each boat school can __17__ as many as thirty students, and each learning session lasts three hours.$r$, $r$["boast", "reject", "accomodate", "rescue"]$r$::jsonb, $r$["accomodate"]$r$::jsonb, $r$正確答案：(C)accomodate。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$3d4357d252d1113d09351f5994b416533d83e80d56fd38b92e81bf88cd7f7517$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d4357d252d1113d09351f5994b416533d83e80d56fd38b92e81bf88cd7f7517$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth.$r$, $r$["on", "off", "in", "with"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(D)with。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$6aacddfd9f4429a7dadf08c357895d56d7d99a92ceb7beff2ddec7e76dfe870a$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6aacddfd9f4429a7dadf08c357895d56d7d99a92ceb7beff2ddec7e76dfe870a$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

After school, students can study at night with low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth.$r$, $r$["possess", "project", "evolve", "upgrade"]$r$::jsonb, $r$["project"]$r$::jsonb, $r$正確答案：(B)project。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$c139c1a8f0635ae92c17d3035f5d4e659f2e4e36fbba8adc2cf0ab39a432c13a$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c139c1a8f0635ae92c17d3035f5d4e659f2e4e36fbba8adc2cf0ab39a432c13a$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Every year, during monsoon season, major floods in Bangladesh in South Asia cause schools to shut their doors for months at a time. As a result, children are often denied __11__ to proper schooling. Mohammed Rezwan, an innovative architect, __12__ come up with a promising solution: boat schools! __13__ in 2002 by Rezwan, the boat school program provides basic education __14__ the fourth grade for elementary school children in Bangladesh.

Inside, the boat school looks like a regular school. On top of the boat’s roof, solar panels are installed __15__ supply the power needed to run everything. __16__, primarily because of its weatherproof roof, it is difficult for heavy monsoon rains to damage the boat. Each boat school can __17__ as many as thirty students, and each learning session lasts three hours. After school, students can study at night __18__ low-cost solar lanterns, and they can view educational films the boat schools __19__ onto their sail cloth. As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.

As for adults, boat schools also offer on-board training in __20__ issues, including farming techniques and financial management.$r$, $r$["spiritual", "governmental", "practical", "human"]$r$::jsonb, $r$["practical"]$r$::jsonb, $r$正確答案：(C)practical。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "11-20"}$r$::jsonb, $r$7e5168ab13dc00d2600d331d8cca7683420a71d31eb7d65045561397853e04f8$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e5168ab13dc00d2600d331d8cca7683420a71d31eb7d65045561397853e04f8$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side.$r$, $r$["fantasy", "variation", "transition", "balance"]$r$::jsonb, $r$["balance"]$r$::jsonb, $r$正確答案：(D)balance。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$37030bef8f6136e92a457ae76f6f242c32f202eb868263b43affaf469e21caa7$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$37030bef8f6136e92a457ae76f6f242c32f202eb868263b43affaf469e21caa7$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile.$r$, $r$["which", "that", "where", "what"]$r$::jsonb, $r$["which"]$r$::jsonb, $r$正確答案：(A)which。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$f935dd633996af48d430ccba382dc34e4ec0a902117f3e69e97dc2a954a971a3$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f935dd633996af48d430ccba382dc34e4ec0a902117f3e69e97dc2a954a971a3$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, which would enable this North African country to control the __23__ flooding of the Nile.$r$, $r$["indigenous", "annual", "notorious", "exclusive"]$r$::jsonb, $r$["annual"]$r$::jsonb, $r$正確答案：(B)annual。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$af309e19ad3a0b2bc0852625a142418a4e43596a5962cdf1579fa073950f557c$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$af309e19ad3a0b2bc0852625a142418a4e43596a5962cdf1579fa073950f557c$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples.$r$, $r$["conquer", "identify", "endanger", "defy"]$r$::jsonb, $r$["endanger"]$r$::jsonb, $r$正確答案：(C)endanger。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$37814df39eaa13f59dd7149f1ca033b11f975f2eebddc87db5445ef048460e5d$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$37814df39eaa13f59dd7149f1ca033b11f975f2eebddc87db5445ef048460e5d$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.$r$, $r$["creeping", "pacing", "clarified", "transported"]$r$::jsonb, $r$["transported"]$r$::jsonb, $r$正確答案：(D)transported。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$1badee873e3f9f77f221f0d5a5255fe9de9c35f51baab27c0c28090f7c2e4fc4$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1badee873e3f9f77f221f0d5a5255fe9de9c35f51baab27c0c28090f7c2e4fc4$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

__26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished.$r$, $r$["Although", "Since", "Owing to", "Even if"]$r$::jsonb, $r$["Since"]$r$::jsonb, $r$正確答案：(B)Since。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$8c108943c3ea80c092d59b6af8461a5ece017cfe5e46ed9743d37fa4936a46b1$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c108943c3ea80c092d59b6af8461a5ece017cfe5e46ed9743d37fa4936a46b1$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

Since the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished.$r$, $r$["months-old", "centuries-old", "decades-old", "ten-year-old"]$r$::jsonb, $r$["decades-old"]$r$::jsonb, $r$正確答案：(C)decades-old。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$bb73481e4d73c7225868b754f0aeb5d6b36f639ab0c84a05ca3dbf0d4c1c0946$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bb73481e4d73c7225868b754f0aeb5d6b36f639ab0c84a05ca3dbf0d4c1c0946$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

In this way, local residents might lose many precious memories __28__ the station.$r$, $r$["associated with", "sensitive to", "independent of", "discouraged from"]$r$::jsonb, $r$["associated with"]$r$::jsonb, $r$正確答案：(A)associated with。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$745c8298521d56e282cc6e01f5addeb185b2a6a230fc872b820435ed17e5a27d$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$745c8298521d56e282cc6e01f5addeb185b2a6a230fc872b820435ed17e5a27d$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole.$r$, $r$["it was possible", "there was no denying", "it was no exaggeration to say", "experts recommended"]$r$::jsonb, $r$["experts recommended"]$r$::jsonb, $r$正確答案：(D)experts recommended。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$ff0a9f9f435f4e28b1b980eba9773e4331b457e2a212c9a5febf8952669427d0$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ff0a9f9f435f4e28b1b980eba9773e4331b457e2a212c9a5febf8952669427d0$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
When it comes to development and cultural preservation, we should be willing to put in thought and effort to strike a __21__ that allows the two to exist side by side. For instance, in 1959, the Egyptian government decided to build the Aswan High Dam, __22__ would enable this North African country to control the __23__ flooding of the Nile. However, they had to construct an artificial lake which might __24__ the preservation of Egypt’s precious Abu Simbel temples. After a UNESCO-led campaign, the sacred structures were cut into 16,000 huge blocks, __25__ to higher ground, and reassembled at the new site.

Also, Taiwan’s southern port city of Kaohsiung once faced a similar problem. __26__ the city was in need of a new underground metro and railway system to promote urban development, the __27__ station would need to be demolished. In this way, local residents might lose many precious memories __28__ the station. Unlike Abu Simbel cut into pieces, after meetings and discussions, __29__ that the structure be moved as a whole. It took 17 days to move the building to its new location. Both the station and fond memories of local people were successfully __30__. As we have learned from the above two examples, we don’t always have to clear out the old to make way for the new.

Both the station and fond memories of local people were successfully __30__.$r$, $r$["misled", "preserved", "banned", "reproduced"]$r$::jsonb, $r$["preserved"]$r$::jsonb, $r$正確答案：(B)preserved。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$b05665904f5dc1c59cd57e542f19a6d6100bbdefd4f4b85dde3c1620ebef9480$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b05665904f5dc1c59cd57e542f19a6d6100bbdefd4f4b85dde3c1620ebef9480$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years.$r$, $r$["concluded", "campaigned", "abused", "accused"]$r$::jsonb, $r$["accused"]$r$::jsonb, $r$正確答案：(D)accused。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$8ba52073337e73780e64c8893f027b20ea608f13d1e268dd122922e7340f3306$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8ba52073337e73780e64c8893f027b20ea608f13d1e268dd122922e7340f3306$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

Jean Valjean was accused of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years.$r$, $r$["that", "those", "this", "these"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(A)that。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$689d98ec694032e708aa73ab90f3251224a89804cfc6334488de6770fb5f6310$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$689d98ec694032e708aa73ab90f3251224a89804cfc6334488de6770fb5f6310$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

When he was __33__ freed from prison, he was a bitter man.$r$, $r$["substantially", "crucially", "ultimately", "delicately"]$r$::jsonb, $r$["ultimately"]$r$::jsonb, $r$正確答案：(C)ultimately。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$7b265e4e483ea1cebe76d57a28e38877cbb2188f93d43e6ce5ff7a7e880a8785$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7b265e4e483ea1cebe76d57a28e38877cbb2188f93d43e6ce5ff7a7e880a8785$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger.$r$, $r$["disguise", "suspicion", "perspective", "terror"]$r$::jsonb, $r$["suspicion"]$r$::jsonb, $r$正確答案：(B)suspicion。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$576ce983f589ede99584a1cfdb1a54f116c9e7c237200b90b319dd09f8110157$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$576ce983f589ede99584a1cfdb1a54f116c9e7c237200b90b319dd09f8110157$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

As soon as he entered the inn, the innkeeper looked at him with doubt and suspicion; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger.$r$, $r$["should send", "was sent", "send", "be sent"]$r$::jsonb, $r$["be sent"]$r$::jsonb, $r$正確答案：(D)be sent。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$d66a7c795d2fee24742daa4113087545bbb842eee28f2dd7fb289c30a7197cb7$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d66a7c795d2fee24742daa4113087545bbb842eee28f2dd7fb289c30a7197cb7$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him.$r$, $r$["as a result of", "in summary", "as a consequence", "all in all"]$r$::jsonb, $r$["as a consequence"]$r$::jsonb, $r$正確答案：(C)as a consequence。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$e9ddfd7ad6fbffc19384266a4ef85e224c3155b2ce8821f25d11112893856889$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e9ddfd7ad6fbffc19384266a4ef85e224c3155b2ce8821f25d11112893856889$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

Cold and starving, he was left __37__ in the dark.$r$, $r$["shivering", "confusing", "wandered", "dreamt"]$r$::jsonb, $r$["shivering"]$r$::jsonb, $r$正確答案：(A)shivering。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$350d89bcfb809ffe37e14a0e2ab2ff23421dd69e42e0a14370ef2acfcbc3a377$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$350d89bcfb809ffe37e14a0e2ab2ff23421dd69e42e0a14370ef2acfcbc3a377$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done.$r$, $r$["Once", "While", "When", "Even"]$r$::jsonb, $r$["While"]$r$::jsonb, $r$正確答案：(B)While。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$ebf51f0455656222eae4cf1f8cf7fdbd3953b7e1fce574c4621fe36e05c3b222$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ebf51f0455656222eae4cf1f8cf7fdbd3953b7e1fce574c4621fe36e05c3b222$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware.$r$, $r$["but", "so", "despite", "as"]$r$::jsonb, $r$["as"]$r$::jsonb, $r$正確答案：(D)as。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$ce60a7bad6c4d48f129aeadb684eea2db791b928195927c501411b3ec4b52b35$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ce60a7bad6c4d48f129aeadb684eea2db791b928195927c501411b3ec4b52b35$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
After reading “The Lady or the Tiger,” it dawned on me that when the legal system fails to function well, people in low social status may have no one to turn to for help. This reminds me of an episode in Les Miserables. Jean Valjean was __31__ of stealing a loaf of bread to feed his starving family and for __32__ petty crime he was in jail for nineteen years. When he was __33__ freed from prison, he was a bitter man. He walked for miles so as to find a place to stay. As soon as he entered the inn, the innkeeper looked at him with doubt and __34__; hence, the innkeeper commanded that a boy __35__ to the police station to inquire about the stranger. Not long before, the innkeeper learned Jean was an ex-convict so he refused to let him stay. Soon, everyone in town knew Jean was an ex-convict on parole; __36__, no one was willing to reach out to him. Cold and starving, he was left __37__ in the dark.

Fortunately, a bishop took pity on him. __38__ he knew about Jean’s true identity, he didn’t ask him to leave as most others had done. Rather, he invited him to stay and dine with him. That night, lucky enough __39__ Jean was, he couldn’t fall asleep and kept thinking about the precious silverware. At the thought of his miserable life, he rose and took the silverware away quietly. However, he didn’t get far, and by dawn, the police had taken him back to the bishop. __40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well. What a surprise!

__40__ to Jean’s expectation, the bishop leaned forward and said that Jean forgot to take the candlesticks as well.$r$, $r$["Opposite", "Similar", "Compared", "Object"]$r$::jsonb, $r$["Opposite"]$r$::jsonb, $r$正確答案：(A)Opposite。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$9a178e79dbd7ad48742ea252af2505411e2eba2e08af96b6b117197329a89a7b$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9a178e79dbd7ad48742ea252af2505411e2eba2e08af96b6b117197329a89a7b$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

Speaking of perfume production, Grasse ＿＿＿＿ in France above the rest of the world due to its fascinating history and rich environment.$r$, $r$[]$r$::jsonb, $r$["stands out"]$r$::jsonb, $r$正確答案：stands out。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["stands out"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$a3075159034094a83f18b44bab6064abc10434506317cabc3cbe1b48761232f8$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a3075159034094a83f18b44bab6064abc10434506317cabc3cbe1b48761232f8$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

＿＿＿＿, in the Middle Ages, Grasse was known for its high-quality leather-tanning products.$r$, $r$[]$r$::jsonb, $r$["originally"]$r$::jsonb, $r$正確答案：originally。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["originally"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$d49148d86710d54dab8223f07b00dacd5b5ef18c1dfddc502eb772f72c8aca29$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d49148d86710d54dab8223f07b00dacd5b5ef18c1dfddc502eb772f72c8aca29$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

＿＿＿＿ an awful smell on the leather left by the tanning process, one local tanner recommended that perfume be robbed on leather gloves in the 16th century.$r$, $r$[]$r$::jsonb, $r$["owing to"]$r$::jsonb, $r$正確答案：owing to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["owing to"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$860d8f8928291885ad995cbfc0498a0290de98df7ba91af4fb971bca6a1953fb$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$860d8f8928291885ad995cbfc0498a0290de98df7ba91af4fb971bca6a1953fb$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

Owing to an awful smell on the leather left by the tanning process, one local tanner ＿＿＿＿ that perfume be robbed on leather gloves in the 16th century.$r$, $r$[]$r$::jsonb, $r$["recommended"]$r$::jsonb, $r$正確答案：recommended。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["recommended"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$4c7a4bfe173c18f7e340eb4b929ff295612671aa06fa9bd971aebf897bb5f83c$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4c7a4bfe173c18f7e340eb4b929ff295612671aa06fa9bd971aebf897bb5f83c$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her ＿＿＿＿ the perfumed leather trend spread across Europe rapidly.$r$, $r$[]$r$::jsonb, $r$["preference"]$r$::jsonb, $r$正確答案：preference。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["preference"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$25c1903f783bb215b569e26ac2f5faba6f82359ea701b20912a847a24341973c$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$25c1903f783bb215b569e26ac2f5faba6f82359ea701b20912a847a24341973c$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

What’s more, ＿＿＿＿ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are ideal conditions for growing a wide variety of flowers used in making perfumes.$r$, $r$[]$r$::jsonb, $r$["situated"]$r$::jsonb, $r$正確答案：situated。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["situated"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$7818628ba8a6caaf5778a30f54f9202d837df3e05676597c65aaf04ec088000c$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7818628ba8a6caaf5778a30f54f9202d837df3e05676597c65aaf04ec088000c$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

What’s more, situated in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are ＿＿＿＿ conditions for growing a wide variety of flowers used in making perfumes.$r$, $r$[]$r$::jsonb, $r$["ideal"]$r$::jsonb, $r$正確答案：ideal。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["ideal"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$33e7b31ab2368cdb8a3ec06b16a0b0d5ee64c93264c0e931d53e0edb2f193f21$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$33e7b31ab2368cdb8a3ec06b16a0b0d5ee64c93264c0e931d53e0edb2f193f21$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-48 題】
Speaking of perfume production, Grasse __41__ in France above the rest of the world due to its fascinating history and rich environment. __42__, in the Middle Ages, Grasse was known for its high-quality leather-tanning products. __43__ an awful smell on the leather left by the tanning process, one local tanner __44__ that perfume be robbed on leather gloves in the 16th century. Later, the Queen of France received one pair of scented leather gloves as a royal gift and because of her __45__ the perfumed leather trend spread across Europe rapidly. What’s more, __46__ in southern eastern France, Grasse is blessed with an abundance of sunshine, a gentle climate, and fertile soil, which are __47__ conditions for growing a wide variety of flowers used in making perfumes. __48__ the 18th century, the town had become the world’s main producer of scents.

＿＿＿＿ the 18th century, the town had become the world’s main producer of scents.$r$, $r$[]$r$::jsonb, $r$["by"]$r$::jsonb, $r$正確答案：by。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["by"]}], "wordBank": ["(A) situated", "(B) recommended", "(C) stands out", "(D) preference", "(E) ideal", "(AB) originally", "(AC) owing to", "(AD) by"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "41-48"}$r$::jsonb, $r$8851902a5cd615cbf82f7c53bc21ac982290d92cfed5b882fa2bca9eb4dae646$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8851902a5cd615cbf82f7c53bc21ac982290d92cfed5b882fa2bca9eb4dae646$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
The transition from winter to spring __49__ the arrival of warmer weather. It’s a moment when the sun crosses the earth’s equator. __50__ the spring equinox, this moment falls on March 20 this year, and it’s celebrated at ancient sites around the world. One site worth __51__ is Mnajdra, an ancient temple complex in Malta. Another place to celebrate the spring equinox is Stonehenge. On this day, the sun casts its rays over the huge stone slabs, and __52__ take part in the ancient tradition of welcoming spring through music and dance. Yet, it is the temple of Chichen Itza in Mexico that has the __53__ effects of the spring equinox. In the afternoon, as the sun’s rays hit the temple’s exterior, they form triangles of light and shadow, __54__ the illusion of an enormous snake creeping down the stairs. Don’t let the spring equinox pass you by this year. Head to one of these ancient places and feel at one with nature.

The transition from winter to spring ＿＿＿＿ the arrival of warmer weather.$r$, $r$[]$r$::jsonb, $r$["signals"]$r$::jsonb, $r$正確答案：signals。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["signals"]}], "wordBank": ["(A) creating", "(B) visiting", "(C) locals", "(D) signals", "(E) incredible", "(AB) known as"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "49-54"}$r$::jsonb, $r$6f08ca1b3000e5055c967677fb428c67445b22746446914a00460b53adc72ef8$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6f08ca1b3000e5055c967677fb428c67445b22746446914a00460b53adc72ef8$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
The transition from winter to spring __49__ the arrival of warmer weather. It’s a moment when the sun crosses the earth’s equator. __50__ the spring equinox, this moment falls on March 20 this year, and it’s celebrated at ancient sites around the world. One site worth __51__ is Mnajdra, an ancient temple complex in Malta. Another place to celebrate the spring equinox is Stonehenge. On this day, the sun casts its rays over the huge stone slabs, and __52__ take part in the ancient tradition of welcoming spring through music and dance. Yet, it is the temple of Chichen Itza in Mexico that has the __53__ effects of the spring equinox. In the afternoon, as the sun’s rays hit the temple’s exterior, they form triangles of light and shadow, __54__ the illusion of an enormous snake creeping down the stairs. Don’t let the spring equinox pass you by this year. Head to one of these ancient places and feel at one with nature.

＿＿＿＿ the spring equinox, this moment falls on March 20 this year, and it’s celebrated at ancient sites around the world.$r$, $r$[]$r$::jsonb, $r$["known as"]$r$::jsonb, $r$正確答案：known as。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["known as"]}], "wordBank": ["(A) creating", "(B) visiting", "(C) locals", "(D) signals", "(E) incredible", "(AB) known as"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "49-54"}$r$::jsonb, $r$67efa0802ad597ce030f5cf965d34fd60283dcfcdd57c6f4bf4a8c9c67239fdf$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67efa0802ad597ce030f5cf965d34fd60283dcfcdd57c6f4bf4a8c9c67239fdf$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
The transition from winter to spring __49__ the arrival of warmer weather. It’s a moment when the sun crosses the earth’s equator. __50__ the spring equinox, this moment falls on March 20 this year, and it’s celebrated at ancient sites around the world. One site worth __51__ is Mnajdra, an ancient temple complex in Malta. Another place to celebrate the spring equinox is Stonehenge. On this day, the sun casts its rays over the huge stone slabs, and __52__ take part in the ancient tradition of welcoming spring through music and dance. Yet, it is the temple of Chichen Itza in Mexico that has the __53__ effects of the spring equinox. In the afternoon, as the sun’s rays hit the temple’s exterior, they form triangles of light and shadow, __54__ the illusion of an enormous snake creeping down the stairs. Don’t let the spring equinox pass you by this year. Head to one of these ancient places and feel at one with nature.

One site worth ＿＿＿＿ is Mnajdra, an ancient temple complex in Malta.$r$, $r$[]$r$::jsonb, $r$["visiting"]$r$::jsonb, $r$正確答案：visiting。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["visiting"]}], "wordBank": ["(A) creating", "(B) visiting", "(C) locals", "(D) signals", "(E) incredible", "(AB) known as"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "49-54"}$r$::jsonb, $r$ce48741b2a94672c44f16087ba0dcb7eadf0baa31991fc3a7ae3a94a4b674b76$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ce48741b2a94672c44f16087ba0dcb7eadf0baa31991fc3a7ae3a94a4b674b76$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
The transition from winter to spring __49__ the arrival of warmer weather. It’s a moment when the sun crosses the earth’s equator. __50__ the spring equinox, this moment falls on March 20 this year, and it’s celebrated at ancient sites around the world. One site worth __51__ is Mnajdra, an ancient temple complex in Malta. Another place to celebrate the spring equinox is Stonehenge. On this day, the sun casts its rays over the huge stone slabs, and __52__ take part in the ancient tradition of welcoming spring through music and dance. Yet, it is the temple of Chichen Itza in Mexico that has the __53__ effects of the spring equinox. In the afternoon, as the sun’s rays hit the temple’s exterior, they form triangles of light and shadow, __54__ the illusion of an enormous snake creeping down the stairs. Don’t let the spring equinox pass you by this year. Head to one of these ancient places and feel at one with nature.

On this day, the sun casts its rays over the huge stone slabs, and ＿＿＿＿ take part in the ancient tradition of welcoming spring through music and dance.$r$, $r$[]$r$::jsonb, $r$["locals"]$r$::jsonb, $r$正確答案：locals。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["locals"]}], "wordBank": ["(A) creating", "(B) visiting", "(C) locals", "(D) signals", "(E) incredible", "(AB) known as"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "49-54"}$r$::jsonb, $r$c6bb320ed956af94b6774a2e861ae87adc3102fb87cbcf4592592d995b3dda17$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c6bb320ed956af94b6774a2e861ae87adc3102fb87cbcf4592592d995b3dda17$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
The transition from winter to spring __49__ the arrival of warmer weather. It’s a moment when the sun crosses the earth’s equator. __50__ the spring equinox, this moment falls on March 20 this year, and it’s celebrated at ancient sites around the world. One site worth __51__ is Mnajdra, an ancient temple complex in Malta. Another place to celebrate the spring equinox is Stonehenge. On this day, the sun casts its rays over the huge stone slabs, and __52__ take part in the ancient tradition of welcoming spring through music and dance. Yet, it is the temple of Chichen Itza in Mexico that has the __53__ effects of the spring equinox. In the afternoon, as the sun’s rays hit the temple’s exterior, they form triangles of light and shadow, __54__ the illusion of an enormous snake creeping down the stairs. Don’t let the spring equinox pass you by this year. Head to one of these ancient places and feel at one with nature.

Yet, it is the temple of Chichen Itza in Mexico that has the ＿＿＿＿ effects of the spring equinox.$r$, $r$[]$r$::jsonb, $r$["incredible"]$r$::jsonb, $r$正確答案：incredible。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["incredible"]}], "wordBank": ["(A) creating", "(B) visiting", "(C) locals", "(D) signals", "(E) incredible", "(AB) known as"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "49-54"}$r$::jsonb, $r$6f344d61f48cf68a9f6ecc7ccc86401198b3355ddbc7c049061137227826e8ff$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6f344d61f48cf68a9f6ecc7ccc86401198b3355ddbc7c049061137227826e8ff$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
The transition from winter to spring __49__ the arrival of warmer weather. It’s a moment when the sun crosses the earth’s equator. __50__ the spring equinox, this moment falls on March 20 this year, and it’s celebrated at ancient sites around the world. One site worth __51__ is Mnajdra, an ancient temple complex in Malta. Another place to celebrate the spring equinox is Stonehenge. On this day, the sun casts its rays over the huge stone slabs, and __52__ take part in the ancient tradition of welcoming spring through music and dance. Yet, it is the temple of Chichen Itza in Mexico that has the __53__ effects of the spring equinox. In the afternoon, as the sun’s rays hit the temple’s exterior, they form triangles of light and shadow, __54__ the illusion of an enormous snake creeping down the stairs. Don’t let the spring equinox pass you by this year. Head to one of these ancient places and feel at one with nature.

In the afternoon, as the sun’s rays hit the temple’s exterior, they form triangles of light and shadow, ＿＿＿＿ the illusion of an enormous snake creeping down the stairs.$r$, $r$[]$r$::jsonb, $r$["creating"]$r$::jsonb, $r$正確答案：creating。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["creating"]}], "wordBank": ["(A) creating", "(B) visiting", "(C) locals", "(D) signals", "(E) incredible", "(AB) known as"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "49-54"}$r$::jsonb, $r$587873aabe80b5d096666702cd34bc8b05431833653c2e8a759b23bfe4d24f23$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$587873aabe80b5d096666702cd34bc8b05431833653c2e8a759b23bfe4d24f23$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
An empanada, a delicious deep-fried pastry, __55__ of dough wrapped around filling, can be made in any number of ways, and it’s popular in countries all around the world. Although empanadas are __56__ shaped like half-moons, some variations come in rectangular or torpedo shapes. The filling is most commonly a savory meat or vegetable, but fruit can also be used to make a sweet, __57__ dessert. In other words, you can put __58__ you want inside empanadas, and they aren’t hard to make. So, pick your favorite ingredients, and give it a go.

An empanada, a delicious deep-fried pastry, ＿＿＿＿ of dough wrapped around filling, can be made in any number of ways, and it’s popular in countries all around the world.$r$, $r$[]$r$::jsonb, $r$["consisting"]$r$::jsonb, $r$正確答案：consisting。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["consisting"]}], "wordBank": ["(A) indulgent", "(B) consisting", "(C) whatever", "(D) typically"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "55-58"}$r$::jsonb, $r$6ad77e4ec4e34a3cf8fc7cd730880d2148b08094159f6a568d3a0a27cf991bf5$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6ad77e4ec4e34a3cf8fc7cd730880d2148b08094159f6a568d3a0a27cf991bf5$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
An empanada, a delicious deep-fried pastry, __55__ of dough wrapped around filling, can be made in any number of ways, and it’s popular in countries all around the world. Although empanadas are __56__ shaped like half-moons, some variations come in rectangular or torpedo shapes. The filling is most commonly a savory meat or vegetable, but fruit can also be used to make a sweet, __57__ dessert. In other words, you can put __58__ you want inside empanadas, and they aren’t hard to make. So, pick your favorite ingredients, and give it a go.

Although empanadas are ＿＿＿＿ shaped like half-moons, some variations come in rectangular or torpedo shapes.$r$, $r$[]$r$::jsonb, $r$["typically"]$r$::jsonb, $r$正確答案：typically。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["typically"]}], "wordBank": ["(A) indulgent", "(B) consisting", "(C) whatever", "(D) typically"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "55-58"}$r$::jsonb, $r$322980bd61e985e0be591e9820e4e76292b40969f9d6d9c65bb1b5868072d8df$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$322980bd61e985e0be591e9820e4e76292b40969f9d6d9c65bb1b5868072d8df$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
An empanada, a delicious deep-fried pastry, __55__ of dough wrapped around filling, can be made in any number of ways, and it’s popular in countries all around the world. Although empanadas are __56__ shaped like half-moons, some variations come in rectangular or torpedo shapes. The filling is most commonly a savory meat or vegetable, but fruit can also be used to make a sweet, __57__ dessert. In other words, you can put __58__ you want inside empanadas, and they aren’t hard to make. So, pick your favorite ingredients, and give it a go.

The filling is most commonly a savory meat or vegetable, but fruit can also be used to make a sweet, ＿＿＿＿ dessert.$r$, $r$[]$r$::jsonb, $r$["indulgent"]$r$::jsonb, $r$正確答案：indulgent。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["indulgent"]}], "wordBank": ["(A) indulgent", "(B) consisting", "(C) whatever", "(D) typically"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "55-58"}$r$::jsonb, $r$17d6c82fb1eb10319896deb8dc498a61194b97a649c706ee3a9540cd273bb163$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$17d6c82fb1eb10319896deb8dc498a61194b97a649c706ee3a9540cd273bb163$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
An empanada, a delicious deep-fried pastry, __55__ of dough wrapped around filling, can be made in any number of ways, and it’s popular in countries all around the world. Although empanadas are __56__ shaped like half-moons, some variations come in rectangular or torpedo shapes. The filling is most commonly a savory meat or vegetable, but fruit can also be used to make a sweet, __57__ dessert. In other words, you can put __58__ you want inside empanadas, and they aren’t hard to make. So, pick your favorite ingredients, and give it a go.

In other words, you can put ＿＿＿＿ you want inside empanadas, and they aren’t hard to make.$r$, $r$[]$r$::jsonb, $r$["whatever"]$r$::jsonb, $r$正確答案：whatever。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["whatever"]}], "wordBank": ["(A) indulgent", "(B) consisting", "(C) whatever", "(D) typically"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "55-58"}$r$::jsonb, $r$4379ae97299bb82e7c5993d04bdea018fff7580eaa0ae5d39576bb085507b258$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4379ae97299bb82e7c5993d04bdea018fff7580eaa0ae5d39576bb085507b258$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Despite its relatively small size, a 200-mile-wide country, Costa Rica is a nature lover’s dream, home to an incredible 6 percent of Earth’s biodiversity __59__ into a mere 0.03 percent of our planet’s surface. For an unforgettable start, head for Manuel Antonio National Park, where you can spot __60__ kinds of monkeys, sloths, and brilliantly colored birds. __61__ fascinating spot is Arenal Volcano; there the surrounding national park offers over nine miles of trails along old lava flows, relaxing hot springs, and the __62__ 230-foot-high La Fortuna Waterfall. Next, move on to San José, the capital where about half the country’s population lives. The National Theater, a stunning building, was made possible by a high tax on coffee exports. If you want to see different sides of Costa Rican life, consider a rural stay. Many tour companies offer experiences that allow visitors to learn about local customs, food, music, and dance. __63__ of ancient Indigenous cultures can also be explored, such as perfect stone spheres crafted from AD 400 on and the weathered ruins of Guayabo National Monument.

Despite its relatively small size, a 200-mile-wide country, Costa Rica is a nature lover’s dream, home to an incredible 6 percent of Earth’s biodiversity ＿＿＿＿ into a mere 0.03 percent of our planet’s surface.$r$, $r$[]$r$::jsonb, $r$["packed"]$r$::jsonb, $r$正確答案：packed。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["packed"]}], "wordBank": ["(A) packed", "(B) spectacular", "(C) multiple", "(D) remnants", "(E) another"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "59-63"}$r$::jsonb, $r$903279e37bf77f19959068bd23938978e6e68fbf8e7def8da40f5de9133f17f4$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$903279e37bf77f19959068bd23938978e6e68fbf8e7def8da40f5de9133f17f4$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Despite its relatively small size, a 200-mile-wide country, Costa Rica is a nature lover’s dream, home to an incredible 6 percent of Earth’s biodiversity __59__ into a mere 0.03 percent of our planet’s surface. For an unforgettable start, head for Manuel Antonio National Park, where you can spot __60__ kinds of monkeys, sloths, and brilliantly colored birds. __61__ fascinating spot is Arenal Volcano; there the surrounding national park offers over nine miles of trails along old lava flows, relaxing hot springs, and the __62__ 230-foot-high La Fortuna Waterfall. Next, move on to San José, the capital where about half the country’s population lives. The National Theater, a stunning building, was made possible by a high tax on coffee exports. If you want to see different sides of Costa Rican life, consider a rural stay. Many tour companies offer experiences that allow visitors to learn about local customs, food, music, and dance. __63__ of ancient Indigenous cultures can also be explored, such as perfect stone spheres crafted from AD 400 on and the weathered ruins of Guayabo National Monument.

For an unforgettable start, head for Manuel Antonio National Park, where you can spot ＿＿＿＿ kinds of monkeys, sloths, and brilliantly colored birds.$r$, $r$[]$r$::jsonb, $r$["multiple"]$r$::jsonb, $r$正確答案：multiple。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["multiple"]}], "wordBank": ["(A) packed", "(B) spectacular", "(C) multiple", "(D) remnants", "(E) another"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "59-63"}$r$::jsonb, $r$36872cfef1a9993880a4333331b8f30cf72b2659961e5c87cee8a2d979e97669$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$36872cfef1a9993880a4333331b8f30cf72b2659961e5c87cee8a2d979e97669$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Despite its relatively small size, a 200-mile-wide country, Costa Rica is a nature lover’s dream, home to an incredible 6 percent of Earth’s biodiversity __59__ into a mere 0.03 percent of our planet’s surface. For an unforgettable start, head for Manuel Antonio National Park, where you can spot __60__ kinds of monkeys, sloths, and brilliantly colored birds. __61__ fascinating spot is Arenal Volcano; there the surrounding national park offers over nine miles of trails along old lava flows, relaxing hot springs, and the __62__ 230-foot-high La Fortuna Waterfall. Next, move on to San José, the capital where about half the country’s population lives. The National Theater, a stunning building, was made possible by a high tax on coffee exports. If you want to see different sides of Costa Rican life, consider a rural stay. Many tour companies offer experiences that allow visitors to learn about local customs, food, music, and dance. __63__ of ancient Indigenous cultures can also be explored, such as perfect stone spheres crafted from AD 400 on and the weathered ruins of Guayabo National Monument.

＿＿＿＿ fascinating spot is Arenal Volcano; there the surrounding national park offers over nine miles of trails along old lava flows, relaxing hot springs, and the spectacular 230-foot-high La Fortuna Waterfall.$r$, $r$[]$r$::jsonb, $r$["another"]$r$::jsonb, $r$正確答案：another。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["another"]}], "wordBank": ["(A) packed", "(B) spectacular", "(C) multiple", "(D) remnants", "(E) another"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "59-63"}$r$::jsonb, $r$d745b824e4bfadfbf2c3cd0c606656e72c676c9fb24ab8f471623446e784a767$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d745b824e4bfadfbf2c3cd0c606656e72c676c9fb24ab8f471623446e784a767$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Despite its relatively small size, a 200-mile-wide country, Costa Rica is a nature lover’s dream, home to an incredible 6 percent of Earth’s biodiversity __59__ into a mere 0.03 percent of our planet’s surface. For an unforgettable start, head for Manuel Antonio National Park, where you can spot __60__ kinds of monkeys, sloths, and brilliantly colored birds. __61__ fascinating spot is Arenal Volcano; there the surrounding national park offers over nine miles of trails along old lava flows, relaxing hot springs, and the __62__ 230-foot-high La Fortuna Waterfall. Next, move on to San José, the capital where about half the country’s population lives. The National Theater, a stunning building, was made possible by a high tax on coffee exports. If you want to see different sides of Costa Rican life, consider a rural stay. Many tour companies offer experiences that allow visitors to learn about local customs, food, music, and dance. __63__ of ancient Indigenous cultures can also be explored, such as perfect stone spheres crafted from AD 400 on and the weathered ruins of Guayabo National Monument.

Another fascinating spot is Arenal Volcano; there the surrounding national park offers over nine miles of trails along old lava flows, relaxing hot springs, and the ＿＿＿＿ 230-foot-high La Fortuna Waterfall.$r$, $r$[]$r$::jsonb, $r$["spectacular"]$r$::jsonb, $r$正確答案：spectacular。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["spectacular"]}], "wordBank": ["(A) packed", "(B) spectacular", "(C) multiple", "(D) remnants", "(E) another"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "59-63"}$r$::jsonb, $r$542fbe44c663a356a07d893ee53a27eb8e8b3c4151213c882150a12da8c7c113$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$542fbe44c663a356a07d893ee53a27eb8e8b3c4151213c882150a12da8c7c113$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Despite its relatively small size, a 200-mile-wide country, Costa Rica is a nature lover’s dream, home to an incredible 6 percent of Earth’s biodiversity __59__ into a mere 0.03 percent of our planet’s surface. For an unforgettable start, head for Manuel Antonio National Park, where you can spot __60__ kinds of monkeys, sloths, and brilliantly colored birds. __61__ fascinating spot is Arenal Volcano; there the surrounding national park offers over nine miles of trails along old lava flows, relaxing hot springs, and the __62__ 230-foot-high La Fortuna Waterfall. Next, move on to San José, the capital where about half the country’s population lives. The National Theater, a stunning building, was made possible by a high tax on coffee exports. If you want to see different sides of Costa Rican life, consider a rural stay. Many tour companies offer experiences that allow visitors to learn about local customs, food, music, and dance. __63__ of ancient Indigenous cultures can also be explored, such as perfect stone spheres crafted from AD 400 on and the weathered ruins of Guayabo National Monument.

＿＿＿＿ of ancient Indigenous cultures can also be explored, such as perfect stone spheres crafted from AD 400 on and the weathered ruins of Guayabo National Monument.$r$, $r$[]$r$::jsonb, $r$["remnants"]$r$::jsonb, $r$正確答案：remnants。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["remnants"]}], "wordBank": ["(A) packed", "(B) spectacular", "(C) multiple", "(D) remnants", "(E) another"], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "59-63"}$r$::jsonb, $r$da90fbbf57f1af4b243cf311d96757ef04760c58194976e31eacfa4533a8aa39$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$da90fbbf57f1af4b243cf311d96757ef04760c58194976e31eacfa4533a8aa39$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-67 題】
You probably don’t spend much time thinking about octopuses, but they are __64__. Everyone knows they have eight tentacles. Yet, did you know that they have three hearts—one to pump their blue (yes, blue) blood around their bodies and two for directing blood to the gills to collect oxygen? Moreover, they also have a large, donut-shaped central brain located between their eyes and eight smaller independent “brains”—one in each tentacle. Unsurprisingly, __65__, octopuses are highly intelligent. For example, veined octopuses have been documented using coconut shells for protection, while blanket octopuses are known to rip the tentacles of jellyfish and use them as weapons. Octopuses in captivity, meanwhile, have learned how to complete puzzles and open jars to earn food rewards.

Furthermore, octopuses are masters of disguise and escape. For one, they’re able to change not only the color but also the texture of their skin. This allows them to __66__, from rocks to other animals. For another, they’re extremely flexible and use this capability to squeeze into safe hiding spaces or escape dangerous situations. Even at rest, octopuses do something a bit surprising— __67__. Their limbs twitch, they breathe more rapidly, and colors flash across their skin. Scientists aren’t sure why octopuses dream. Some suggest it might help them improve their camouflage techniques, and others think it could enable them to review and learn from past experiences.

You probably don’t spend much time thinking about octopuses, but they are __64__.$r$, $r$["given their complex nervous systems", "they dream in their sleep", "truly both weird and wonderful", "instantly camouflage themselves as almost anything"]$r$::jsonb, $r$["truly both weird and wonderful"]$r$::jsonb, $r$正確答案：(C)truly both weird and wonderful。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "64-67"}$r$::jsonb, $r$d6c273bc0bcccd7766308d43d6663e5fe30c301fe9e680545a3147a7870f8643$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d6c273bc0bcccd7766308d43d6663e5fe30c301fe9e680545a3147a7870f8643$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-67 題】
You probably don’t spend much time thinking about octopuses, but they are __64__. Everyone knows they have eight tentacles. Yet, did you know that they have three hearts—one to pump their blue (yes, blue) blood around their bodies and two for directing blood to the gills to collect oxygen? Moreover, they also have a large, donut-shaped central brain located between their eyes and eight smaller independent “brains”—one in each tentacle. Unsurprisingly, __65__, octopuses are highly intelligent. For example, veined octopuses have been documented using coconut shells for protection, while blanket octopuses are known to rip the tentacles of jellyfish and use them as weapons. Octopuses in captivity, meanwhile, have learned how to complete puzzles and open jars to earn food rewards.

Furthermore, octopuses are masters of disguise and escape. For one, they’re able to change not only the color but also the texture of their skin. This allows them to __66__, from rocks to other animals. For another, they’re extremely flexible and use this capability to squeeze into safe hiding spaces or escape dangerous situations. Even at rest, octopuses do something a bit surprising— __67__. Their limbs twitch, they breathe more rapidly, and colors flash across their skin. Scientists aren’t sure why octopuses dream. Some suggest it might help them improve their camouflage techniques, and others think it could enable them to review and learn from past experiences.

Unsurprisingly, __65__, octopuses are highly intelligent.$r$, $r$["given their complex nervous systems", "they dream in their sleep", "truly both weird and wonderful", "instantly camouflage themselves as almost anything"]$r$::jsonb, $r$["given their complex nervous systems"]$r$::jsonb, $r$正確答案：(A)given their complex nervous systems。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "64-67"}$r$::jsonb, $r$d18cb6ba50138a8d35be6ac740ecfaddc5d2a5abbf1ba2a23b5c5b346158e758$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d18cb6ba50138a8d35be6ac740ecfaddc5d2a5abbf1ba2a23b5c5b346158e758$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-67 題】
You probably don’t spend much time thinking about octopuses, but they are __64__. Everyone knows they have eight tentacles. Yet, did you know that they have three hearts—one to pump their blue (yes, blue) blood around their bodies and two for directing blood to the gills to collect oxygen? Moreover, they also have a large, donut-shaped central brain located between their eyes and eight smaller independent “brains”—one in each tentacle. Unsurprisingly, __65__, octopuses are highly intelligent. For example, veined octopuses have been documented using coconut shells for protection, while blanket octopuses are known to rip the tentacles of jellyfish and use them as weapons. Octopuses in captivity, meanwhile, have learned how to complete puzzles and open jars to earn food rewards.

Furthermore, octopuses are masters of disguise and escape. For one, they’re able to change not only the color but also the texture of their skin. This allows them to __66__, from rocks to other animals. For another, they’re extremely flexible and use this capability to squeeze into safe hiding spaces or escape dangerous situations. Even at rest, octopuses do something a bit surprising— __67__. Their limbs twitch, they breathe more rapidly, and colors flash across their skin. Scientists aren’t sure why octopuses dream. Some suggest it might help them improve their camouflage techniques, and others think it could enable them to review and learn from past experiences.

This allows them to __66__, from rocks to other animals.$r$, $r$["given their complex nervous systems", "they dream in their sleep", "truly both weird and wonderful", "instantly camouflage themselves as almost anything"]$r$::jsonb, $r$["instantly camouflage themselves as almost anything"]$r$::jsonb, $r$正確答案：(D)instantly camouflage themselves as almost anything。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "64-67"}$r$::jsonb, $r$523073b7f2125f9b137cabacd0d93b2b9a0ff7ae593dafa345c6a2d84015237e$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$523073b7f2125f9b137cabacd0d93b2b9a0ff7ae593dafa345c6a2d84015237e$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-67 題】
You probably don’t spend much time thinking about octopuses, but they are __64__. Everyone knows they have eight tentacles. Yet, did you know that they have three hearts—one to pump their blue (yes, blue) blood around their bodies and two for directing blood to the gills to collect oxygen? Moreover, they also have a large, donut-shaped central brain located between their eyes and eight smaller independent “brains”—one in each tentacle. Unsurprisingly, __65__, octopuses are highly intelligent. For example, veined octopuses have been documented using coconut shells for protection, while blanket octopuses are known to rip the tentacles of jellyfish and use them as weapons. Octopuses in captivity, meanwhile, have learned how to complete puzzles and open jars to earn food rewards.

Furthermore, octopuses are masters of disguise and escape. For one, they’re able to change not only the color but also the texture of their skin. This allows them to __66__, from rocks to other animals. For another, they’re extremely flexible and use this capability to squeeze into safe hiding spaces or escape dangerous situations. Even at rest, octopuses do something a bit surprising— __67__. Their limbs twitch, they breathe more rapidly, and colors flash across their skin. Scientists aren’t sure why octopuses dream. Some suggest it might help them improve their camouflage techniques, and others think it could enable them to review and learn from past experiences.

Even at rest, octopuses do something a bit surprising— __67__.$r$, $r$["given their complex nervous systems", "they dream in their sleep", "truly both weird and wonderful", "instantly camouflage themselves as almost anything"]$r$::jsonb, $r$["they dream in their sleep"]$r$::jsonb, $r$正確答案：(B)they dream in their sleep。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "64-67"}$r$::jsonb, $r$66cf6d2b8289871f2b13289f21603bded0ed11531bcf0a9e9ca1a6823ad6805a$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$66cf6d2b8289871f2b13289f21603bded0ed11531bcf0a9e9ca1a6823ad6805a$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 68-68 題】
Mohammadi began her human rights activism 32 years ago while attending Qazvin International University, where she earned a degree in physics, cofounded a political student group, and wrote articles in support of women’s rights for the student newspaper. What’s more, there she met her husband, a pro-reform journalist named Taghi Rahmani. After graduating from university, she began her own career in journalism; however, by simply writing openly about women’s rights and human rights in Iran, she effectively became both a critic and target of Iran’s fundamentalist, authoritarian government. While courageous, Mohammadi’s activism came at a huge personal cost. After being jailed briefly several times, she received her first lengthy prison term in 2011. But despite the harsh conditions, her spirit remained unbroken, and after her release in 2012, she continued to speak out. Not surprisingly, this led to further persecution from Iran’s authorities, and Mohammadi has been jailed repeatedly in the years since, with her most recent sentence beginning in 2021. It was for this extraordinary courage and relentless commitment to justice that Mohammadi was awarded the Nobel Peace Prize.

Based on the passage, which of the following statements is Not true?$r$, $r$["In university, she not only majored in physics but wrote for women’s rights.", "She suffered from persecution from Iran’s authorities because of being outspoken.", "In 2012 came her first lengthy sentence to prison.", "She was awarded the Nobel Peace Prize for her courage and dedication to justice."]$r$::jsonb, $r$["In 2012 came her first lengthy sentence to prison."]$r$::jsonb, $r$正確答案：(C)In 2012 came her first lengthy sentence to prison.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "68-68"}$r$::jsonb, $r$8bb4f060a903ba8bf322ae7182ef34232b30f558fb92ffed532852f269eccf94$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8bb4f060a903ba8bf322ae7182ef34232b30f558fb92ffed532852f269eccf94$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 3, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 69-70 題】
When spring comes, William Wordsworth’s famous lines occur to me, “I wandered lonely as a cloud.../ When all at once I saw a crowd,/ A host, of golden daffodils.” This reminds me that the season is not just about cherry blossoms but about all kinds of flowers and possibilities.

The Story of Narcissus

In Greek mythology, Narcissus was known for his beauty. He loved himself more than he did others, and this flaw led to his downfall. According to legend, Narcissus was very handsome, but he rejected all suitors, including the nymph Echo. Narcissus’s indifference brought forth the vengeance of the gods. He was made to fall in love with his own reflection in the waters of a spring; as a result, he either pined away or killed himself. The flower that bears his name sprang up where he died. The story of Narcissus may have derived from the ancient Greek superstition that it was unlucky or even fatal to see one’s own reflection.

Planting Narcissus

Narcissus bulbs are ideally planted during the months of September, October and November.

➢ Make a hole about three times deeper than the bulb size to protect it from winter frost spells.

➢ Double-check that soil drains well and that water won’t stagnate around the bulb, which might rot.

➢ If the soil is tightly packed, feel free to add a handful of sand at the bottom of the hole.

➢ Bury narcissus bulbs with the pointed tip facing up.

➢ Plant them by the dozen in the same spot to create clustered spots of color!

➢ You can plant some in the sun, some in the shade, some in part sun. They will bloom in turn, giving you flowers for longer!

Space each bulb about 2 inches (5 cm) from the next and create the clustered spots by planting 8 to 10 bulbs in this tight configuration.

Excerpt from: https://kids.britannica.com/students/article/Narcissus/603705 https://www.nature-and-garden.com/gardening/narcissus-daffodil.html

After reading the story of Narcissus, please use a word to describe the flaw/mistake leading to his downfall. (3%)

Narcissus Flaw: ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["Pride", "Indifference", "Self-love"]$r$::jsonb, $r$正確答案：Pride / Indifference / Self-love。$r$, $r${"blanks": [{"hint": "", "points": 3, "answers": ["Pride", "Indifference", "Self-love"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "69-70"}$r$::jsonb, $r$d985439a90fa133d585a74167c42f574f8bd6c347ef9a6d1672066ce130c9406$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d985439a90fa133d585a74167c42f574f8bd6c347ef9a6d1672066ce130c9406$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 3, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 69-70 題】
When spring comes, William Wordsworth’s famous lines occur to me, “I wandered lonely as a cloud.../ When all at once I saw a crowd,/ A host, of golden daffodils.” This reminds me that the season is not just about cherry blossoms but about all kinds of flowers and possibilities.

The Story of Narcissus

In Greek mythology, Narcissus was known for his beauty. He loved himself more than he did others, and this flaw led to his downfall. According to legend, Narcissus was very handsome, but he rejected all suitors, including the nymph Echo. Narcissus’s indifference brought forth the vengeance of the gods. He was made to fall in love with his own reflection in the waters of a spring; as a result, he either pined away or killed himself. The flower that bears his name sprang up where he died. The story of Narcissus may have derived from the ancient Greek superstition that it was unlucky or even fatal to see one’s own reflection.

Planting Narcissus

Narcissus bulbs are ideally planted during the months of September, October and November.

➢ Make a hole about three times deeper than the bulb size to protect it from winter frost spells.

➢ Double-check that soil drains well and that water won’t stagnate around the bulb, which might rot.

➢ If the soil is tightly packed, feel free to add a handful of sand at the bottom of the hole.

➢ Bury narcissus bulbs with the pointed tip facing up.

➢ Plant them by the dozen in the same spot to create clustered spots of color!

➢ You can plant some in the sun, some in the shade, some in part sun. They will bloom in turn, giving you flowers for longer!

Space each bulb about 2 inches (5 cm) from the next and create the clustered spots by planting 8 to 10 bulbs in this tight configuration.

Excerpt from: https://kids.britannica.com/students/article/Narcissus/603705 https://www.nature-and-garden.com/gardening/narcissus-daffodil.html

Based on the tips on planting Narcissus, please answer the following question. (3%)

If the water in the soil becomes stagnant, what may happen? ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["The bulb might rot."]$r$::jsonb, $r$正確答案：The bulb might rot.。$r$, $r${"blanks": [{"hint": "", "points": 3, "answers": ["The bulb might rot."]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2", "group": "69-70"}$r$::jsonb, $r$cdce2be15d9423908cc535248acbc792d7d567934effc0f37884a4c89c0fec04$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cdce2be15d9423908cc535248acbc792d7d567934effc0f37884a4c89c0fec04$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Because of living in a war zone, I had lost my father by birth. Yet, according to my grandfather, my face is ＿＿＿＿ to my dad’s when he was my age.$r$, $r$[]$r$::jsonb, $r$["identical"]$r$::jsonb, $r$正確答案：identical。$r$, $r${"blanks": [{"hint": "i_____l", "points": 1, "answers": ["identical"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$aae4677f73c1631aede485d89f830e6c488bff098c45c8c13cb4d3200ab19133$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aae4677f73c1631aede485d89f830e6c488bff098c45c8c13cb4d3200ab19133$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Exercising is a great way to ＿＿＿＿ the stress from work and fast-paced life styles.$r$, $r$[]$r$::jsonb, $r$["relieve", "release", "reduce"]$r$::jsonb, $r$正確答案：relieve / release / reduce。$r$, $r${"blanks": [{"hint": "r_____e", "points": 1, "answers": ["relieve", "release", "reduce"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$8ea64b57ba642b5c67eff61acce6c818811ac5e75a12848e4633a67f1fb9f09b$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8ea64b57ba642b5c67eff61acce6c818811ac5e75a12848e4633a67f1fb9f09b$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Her ＿＿＿＿ in life is to help as many as possible; hopefully, everyone can live in a better world.$r$, $r$[]$r$::jsonb, $r$["mission"]$r$::jsonb, $r$正確答案：mission。$r$, $r${"blanks": [{"hint": "m_____n", "points": 1, "answers": ["mission"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a3e43047ef0203b03398aff936c2027bd1514f99f2ab2f4c18bf408a47ec991f$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a3e43047ef0203b03398aff936c2027bd1514f99f2ab2f4c18bf408a47ec991f$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Those who are always ＿＿＿＿ to change may become stubborn and hard to make friends with.$r$, $r$[]$r$::jsonb, $r$["resistant", "reluctant"]$r$::jsonb, $r$正確答案：resistant / reluctant。$r$, $r${"blanks": [{"hint": "r_____t", "points": 1, "answers": ["resistant", "reluctant"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$f518229aeb7d62e8d881ed62e28773afcceaefb588875a28ac8f6b8141e5a411$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f518229aeb7d62e8d881ed62e28773afcceaefb588875a28ac8f6b8141e5a411$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In order to let us be familiar with the world map, our ＿＿＿＿ teacher makes use of multimedia resources and hope to help us learn better.$r$, $r$[]$r$::jsonb, $r$["geography"]$r$::jsonb, $r$正確答案：geography。$r$, $r${"blanks": [{"hint": "g_____y", "points": 1, "answers": ["geography"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6381b99968e8e1521299226509af40b94bf9d19952b1c6b23be287dffaa99085$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6381b99968e8e1521299226509af40b94bf9d19952b1c6b23be287dffaa99085$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$No one knows what happened to the person who died last night. Even the police search the crime scene repeatedly and they don’t have ＿＿＿＿ to the case.$r$, $r$[]$r$::jsonb, $r$["clue"]$r$::jsonb, $r$正確答案：clue。$r$, $r${"blanks": [{"hint": "c_____e", "points": 1, "answers": ["clue"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6eeed921c5aac1ffa312ffae431d4ad000e905ca9819d15c31a822eb267d7bd3$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6eeed921c5aac1ffa312ffae431d4ad000e905ca9819d15c31a822eb267d7bd3$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$People in Gaza suffer from hunger and war. More children are about to die because there is no ＿＿＿＿ food for them.$r$, $r$[]$r$::jsonb, $r$["sufficient"]$r$::jsonb, $r$正確答案：sufficient。$r$, $r${"blanks": [{"hint": "s_____t", "points": 1, "answers": ["sufficient"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$63514c4a7cfe6b93e7d0e76b8797e60468ef6a54a10f017e6f6d69755404ba98$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$63514c4a7cfe6b93e7d0e76b8797e60468ef6a54a10f017e6f6d69755404ba98$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The exhibits in the museum offer a ＿＿＿＿ of what life may look like three decades later.$r$, $r$[]$r$::jsonb, $r$["glimpse"]$r$::jsonb, $r$正確答案：glimpse。$r$, $r${"blanks": [{"hint": "g_____e", "points": 1, "answers": ["glimpse"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$270f0e5858980e9a00885dd1db9655a95aae574d6fa0395688325b4c0ff154a3$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$270f0e5858980e9a00885dd1db9655a95aae574d6fa0395688325b4c0ff154a3$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The explosion in town might not be an ＿＿＿＿ event. This could be part of a terrorist attack. What’s worse is yet to come.$r$, $r$[]$r$::jsonb, $r$["isolated"]$r$::jsonb, $r$正確答案：isolated。$r$, $r${"blanks": [{"hint": "i_____ted", "points": 1, "answers": ["isolated"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$515d97cc0020f8508490301ed0b7281ca3dea5bfec16ed2e229d71418a0431c4$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$515d97cc0020f8508490301ed0b7281ca3dea5bfec16ed2e229d71418a0431c4$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The Palace Museum houses several ＿＿＿＿ artworks left behind from ancient China.$r$, $r$[]$r$::jsonb, $r$["priceless"]$r$::jsonb, $r$正確答案：priceless。$r$, $r${"blanks": [{"hint": "p_____s", "points": 1, "answers": ["priceless"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$5d6ad630f522c229c3f294aef88fe8a46dd94adbca8fcad33ce36b36b5a11a33$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5d6ad630f522c229c3f294aef88fe8a46dd94adbca8fcad33ce36b36b5a11a33$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ragged posters on the empty streets bear ＿＿＿＿ to the once-thriving past of this area.$r$, $r$[]$r$::jsonb, $r$["witness"]$r$::jsonb, $r$正確答案：witness。$r$, $r${"blanks": [{"hint": "w_____s", "points": 1, "answers": ["witness"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$ab14aa7460b0a381d4eb8aafda22311a7368360b077ee61eef21a765a877bb47$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ab14aa7460b0a381d4eb8aafda22311a7368360b077ee61eef21a765a877bb47$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$With businessmen hoping to make more money and increase ＿＿＿＿, few of us ever think of the spiral effect due to overexploiting the earth.$r$, $r$[]$r$::jsonb, $r$["productivity"]$r$::jsonb, $r$正確答案：productivity。$r$, $r${"blanks": [{"hint": "p_____y", "points": 1, "answers": ["productivity"]}], "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a319fce72b3549994b505ecbd67fa5ce0f43fb2cfb0684b3f51b16da74e06a9b$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a319fce72b3549994b505ecbd67fa5ce0f43fb2cfb0684b3f51b16da74e06a9b$r$);

-- Q83
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$如果 Johnny 沒有認真看待父親的建議，他可能無法成功克服財務危機。(請使用與現在事實相反的假設） 5%

________________________________________________________________________$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$If Johnny didn't take his father's advice seriously, he might not succeed in rising above the financial crisis.$r$, $r${"referenceAnswer": "If Johnny didn't take his father's advice seriously, he might not succeed in rising above the financial crisis.", "maxPoints": 4, "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$447705b847c5b1ddf1efabb2bb89a1a6a5141d5448136d24aa6aee27679e1881$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$447705b847c5b1ddf1efabb2bb89a1a6a5141d5448136d24aa6aee27679e1881$r$);

-- Q84
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Book 4 Lesson 1-3 Review I；All+ March Week 1-Week 3；單字書 Level 4 U7-11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$這是必要的，我們得採取行動保護文化遺產並為未來世代創造更好的明天。(It is...) 4%

________________________________________________________________________$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$It is necessary that we take action to preserve our cultural heritage and create a better future for the generation to come.$r$, $r${"referenceAnswer": "It is necessary that we take action to preserve our cultural heritage and create a better future for the generation to come.", "maxPoints": 4, "paperNumber": "112-2", "paper": "高二 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a2633875099253ae9ce2d217760acaf990d832db750797927a209a4a2035c1f6$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a2633875099253ae9ce2d217760acaf990d832db750797927a209a4a2035c1f6$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$18bce771368be785448a1777d3f007debfd85e8e350232d812eb0882288c439f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0cfe777a65c9c352111b000ceaff042a322dffd259871cca01c30f0b4c9dd1cb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c5d9906895b318d8dd0cce8c9360a85e09d083c119dc971cdc34454786f29c36$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0534c9fd78ba9a675537190fad6875d2de98035bd129f516f77dc30fd4a1e605$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f437de0f5e3ae0be1bc294947a5998ca5f1c4aad6b2c89429ece29571695f442$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$32428fc698e2d596c3de1b221eec04dc87417aee20f8aeb27166d8cb1cad2260$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a0ec147f25b1afce26004ddadf33a9686e3116a9b5c2eb88e6f22adab92f176c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$69feb188c14e58da09639ab6acafa9559c31ca4673e3f58ea5dc0ba74de55a89$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b7b2fac9805ccf53dc613cd5ec0387dff70dd5e65e5644c431c0316798514407$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3253f5aed1392e99768b424652d594bcc0c3e985258e5043eb02302eb0b2cdb0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7a3ddf5cbf180b474ae6001223cb8aeaa8feb1e2cd7b19299258d08c3a5fb259$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1c4cf151b2c00b2004591f6ec3d80b6ade5ab60808627504ca6cf193ec4559bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$901ebc9a39fb78bf3ae2db7c5d4460f36ef5484e03324a2ba1d1ce13f17ebad3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$994f20503d9dd9663524d7c3d568018e61f0bccdb93a3b743a8fc6f37e8721c0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e5cc06b38e9eebbe679cbc076bc2f657e41497181199d87f229c288ca98daa97$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$33ed2a83a6316ff2abd54c0ff6448e0b6ac480e19298084ec4eaf85afba8fb3c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d4357d252d1113d09351f5994b416533d83e80d56fd38b92e81bf88cd7f7517$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6aacddfd9f4429a7dadf08c357895d56d7d99a92ceb7beff2ddec7e76dfe870a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c139c1a8f0635ae92c17d3035f5d4e659f2e4e36fbba8adc2cf0ab39a432c13a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e5168ab13dc00d2600d331d8cca7683420a71d31eb7d65045561397853e04f8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$37030bef8f6136e92a457ae76f6f242c32f202eb868263b43affaf469e21caa7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f935dd633996af48d430ccba382dc34e4ec0a902117f3e69e97dc2a954a971a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$af309e19ad3a0b2bc0852625a142418a4e43596a5962cdf1579fa073950f557c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$37814df39eaa13f59dd7149f1ca033b11f975f2eebddc87db5445ef048460e5d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1badee873e3f9f77f221f0d5a5255fe9de9c35f51baab27c0c28090f7c2e4fc4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c108943c3ea80c092d59b6af8461a5ece017cfe5e46ed9743d37fa4936a46b1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bb73481e4d73c7225868b754f0aeb5d6b36f639ab0c84a05ca3dbf0d4c1c0946$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$745c8298521d56e282cc6e01f5addeb185b2a6a230fc872b820435ed17e5a27d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ff0a9f9f435f4e28b1b980eba9773e4331b457e2a212c9a5febf8952669427d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b05665904f5dc1c59cd57e542f19a6d6100bbdefd4f4b85dde3c1620ebef9480$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8ba52073337e73780e64c8893f027b20ea608f13d1e268dd122922e7340f3306$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$689d98ec694032e708aa73ab90f3251224a89804cfc6334488de6770fb5f6310$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7b265e4e483ea1cebe76d57a28e38877cbb2188f93d43e6ce5ff7a7e880a8785$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$576ce983f589ede99584a1cfdb1a54f116c9e7c237200b90b319dd09f8110157$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d66a7c795d2fee24742daa4113087545bbb842eee28f2dd7fb289c30a7197cb7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e9ddfd7ad6fbffc19384266a4ef85e224c3155b2ce8821f25d11112893856889$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$350d89bcfb809ffe37e14a0e2ab2ff23421dd69e42e0a14370ef2acfcbc3a377$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ebf51f0455656222eae4cf1f8cf7fdbd3953b7e1fce574c4621fe36e05c3b222$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ce60a7bad6c4d48f129aeadb684eea2db791b928195927c501411b3ec4b52b35$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9a178e79dbd7ad48742ea252af2505411e2eba2e08af96b6b117197329a89a7b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a3075159034094a83f18b44bab6064abc10434506317cabc3cbe1b48761232f8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d49148d86710d54dab8223f07b00dacd5b5ef18c1dfddc502eb772f72c8aca29$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$860d8f8928291885ad995cbfc0498a0290de98df7ba91af4fb971bca6a1953fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4c7a4bfe173c18f7e340eb4b929ff295612671aa06fa9bd971aebf897bb5f83c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$25c1903f783bb215b569e26ac2f5faba6f82359ea701b20912a847a24341973c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7818628ba8a6caaf5778a30f54f9202d837df3e05676597c65aaf04ec088000c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$33e7b31ab2368cdb8a3ec06b16a0b0d5ee64c93264c0e931d53e0edb2f193f21$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8851902a5cd615cbf82f7c53bc21ac982290d92cfed5b882fa2bca9eb4dae646$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6f08ca1b3000e5055c967677fb428c67445b22746446914a00460b53adc72ef8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67efa0802ad597ce030f5cf965d34fd60283dcfcdd57c6f4bf4a8c9c67239fdf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ce48741b2a94672c44f16087ba0dcb7eadf0baa31991fc3a7ae3a94a4b674b76$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c6bb320ed956af94b6774a2e861ae87adc3102fb87cbcf4592592d995b3dda17$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6f344d61f48cf68a9f6ecc7ccc86401198b3355ddbc7c049061137227826e8ff$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$587873aabe80b5d096666702cd34bc8b05431833653c2e8a759b23bfe4d24f23$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6ad77e4ec4e34a3cf8fc7cd730880d2148b08094159f6a568d3a0a27cf991bf5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$322980bd61e985e0be591e9820e4e76292b40969f9d6d9c65bb1b5868072d8df$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$17d6c82fb1eb10319896deb8dc498a61194b97a649c706ee3a9540cd273bb163$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4379ae97299bb82e7c5993d04bdea018fff7580eaa0ae5d39576bb085507b258$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$903279e37bf77f19959068bd23938978e6e68fbf8e7def8da40f5de9133f17f4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$36872cfef1a9993880a4333331b8f30cf72b2659961e5c87cee8a2d979e97669$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d745b824e4bfadfbf2c3cd0c606656e72c676c9fb24ab8f471623446e784a767$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$542fbe44c663a356a07d893ee53a27eb8e8b3c4151213c882150a12da8c7c113$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da90fbbf57f1af4b243cf311d96757ef04760c58194976e31eacfa4533a8aa39$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d6c273bc0bcccd7766308d43d6663e5fe30c301fe9e680545a3147a7870f8643$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d18cb6ba50138a8d35be6ac740ecfaddc5d2a5abbf1ba2a23b5c5b346158e758$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$523073b7f2125f9b137cabacd0d93b2b9a0ff7ae593dafa345c6a2d84015237e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$66cf6d2b8289871f2b13289f21603bded0ed11531bcf0a9e9ca1a6823ad6805a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8bb4f060a903ba8bf322ae7182ef34232b30f558fb92ffed532852f269eccf94$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d985439a90fa133d585a74167c42f574f8bd6c347ef9a6d1672066ce130c9406$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cdce2be15d9423908cc535248acbc792d7d567934effc0f37884a4c89c0fec04$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aae4677f73c1631aede485d89f830e6c488bff098c45c8c13cb4d3200ab19133$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8ea64b57ba642b5c67eff61acce6c818811ac5e75a12848e4633a67f1fb9f09b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a3e43047ef0203b03398aff936c2027bd1514f99f2ab2f4c18bf408a47ec991f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f518229aeb7d62e8d881ed62e28773afcceaefb588875a28ac8f6b8141e5a411$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6381b99968e8e1521299226509af40b94bf9d19952b1c6b23be287dffaa99085$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6eeed921c5aac1ffa312ffae431d4ad000e905ca9819d15c31a822eb267d7bd3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$63514c4a7cfe6b93e7d0e76b8797e60468ef6a54a10f017e6f6d69755404ba98$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$270f0e5858980e9a00885dd1db9655a95aae574d6fa0395688325b4c0ff154a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$515d97cc0020f8508490301ed0b7281ca3dea5bfec16ed2e229d71418a0431c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5d6ad630f522c229c3f294aef88fe8a46dd94adbca8fcad33ce36b36b5a11a33$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ab14aa7460b0a381d4eb8aafda22311a7368360b077ee61eef21a765a877bb47$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a319fce72b3549994b505ecbd67fa5ce0f43fb2cfb0684b3f51b16da74e06a9b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$447705b847c5b1ddf1efabb2bb89a1a6a5141d5448136d24aa6aee27679e1881$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f7af8d0e-caac-4bf8-84cd-c1de42a914ce$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a796007d-256d-4d46-b23a-2356ca802c3d", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a2633875099253ae9ce2d217760acaf990d832db750797927a209a4a2035c1f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$18bce771368be785448a1777d3f007debfd85e8e350232d812eb0882288c439f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0cfe777a65c9c352111b000ceaff042a322dffd259871cca01c30f0b4c9dd1cb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c5d9906895b318d8dd0cce8c9360a85e09d083c119dc971cdc34454786f29c36$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0534c9fd78ba9a675537190fad6875d2de98035bd129f516f77dc30fd4a1e605$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f437de0f5e3ae0be1bc294947a5998ca5f1c4aad6b2c89429ece29571695f442$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$32428fc698e2d596c3de1b221eec04dc87417aee20f8aeb27166d8cb1cad2260$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a0ec147f25b1afce26004ddadf33a9686e3116a9b5c2eb88e6f22adab92f176c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$69feb188c14e58da09639ab6acafa9559c31ca4673e3f58ea5dc0ba74de55a89$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b7b2fac9805ccf53dc613cd5ec0387dff70dd5e65e5644c431c0316798514407$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3253f5aed1392e99768b424652d594bcc0c3e985258e5043eb02302eb0b2cdb0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7a3ddf5cbf180b474ae6001223cb8aeaa8feb1e2cd7b19299258d08c3a5fb259$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1c4cf151b2c00b2004591f6ec3d80b6ade5ab60808627504ca6cf193ec4559bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$901ebc9a39fb78bf3ae2db7c5d4460f36ef5484e03324a2ba1d1ce13f17ebad3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$994f20503d9dd9663524d7c3d568018e61f0bccdb93a3b743a8fc6f37e8721c0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e5cc06b38e9eebbe679cbc076bc2f657e41497181199d87f229c288ca98daa97$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$33ed2a83a6316ff2abd54c0ff6448e0b6ac480e19298084ec4eaf85afba8fb3c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d4357d252d1113d09351f5994b416533d83e80d56fd38b92e81bf88cd7f7517$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6aacddfd9f4429a7dadf08c357895d56d7d99a92ceb7beff2ddec7e76dfe870a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c139c1a8f0635ae92c17d3035f5d4e659f2e4e36fbba8adc2cf0ab39a432c13a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e5168ab13dc00d2600d331d8cca7683420a71d31eb7d65045561397853e04f8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$37030bef8f6136e92a457ae76f6f242c32f202eb868263b43affaf469e21caa7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f935dd633996af48d430ccba382dc34e4ec0a902117f3e69e97dc2a954a971a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$af309e19ad3a0b2bc0852625a142418a4e43596a5962cdf1579fa073950f557c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$37814df39eaa13f59dd7149f1ca033b11f975f2eebddc87db5445ef048460e5d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1badee873e3f9f77f221f0d5a5255fe9de9c35f51baab27c0c28090f7c2e4fc4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c108943c3ea80c092d59b6af8461a5ece017cfe5e46ed9743d37fa4936a46b1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bb73481e4d73c7225868b754f0aeb5d6b36f639ab0c84a05ca3dbf0d4c1c0946$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$745c8298521d56e282cc6e01f5addeb185b2a6a230fc872b820435ed17e5a27d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ff0a9f9f435f4e28b1b980eba9773e4331b457e2a212c9a5febf8952669427d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b05665904f5dc1c59cd57e542f19a6d6100bbdefd4f4b85dde3c1620ebef9480$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8ba52073337e73780e64c8893f027b20ea608f13d1e268dd122922e7340f3306$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$689d98ec694032e708aa73ab90f3251224a89804cfc6334488de6770fb5f6310$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7b265e4e483ea1cebe76d57a28e38877cbb2188f93d43e6ce5ff7a7e880a8785$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$576ce983f589ede99584a1cfdb1a54f116c9e7c237200b90b319dd09f8110157$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d66a7c795d2fee24742daa4113087545bbb842eee28f2dd7fb289c30a7197cb7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e9ddfd7ad6fbffc19384266a4ef85e224c3155b2ce8821f25d11112893856889$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$350d89bcfb809ffe37e14a0e2ab2ff23421dd69e42e0a14370ef2acfcbc3a377$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ebf51f0455656222eae4cf1f8cf7fdbd3953b7e1fce574c4621fe36e05c3b222$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ce60a7bad6c4d48f129aeadb684eea2db791b928195927c501411b3ec4b52b35$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9a178e79dbd7ad48742ea252af2505411e2eba2e08af96b6b117197329a89a7b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a3075159034094a83f18b44bab6064abc10434506317cabc3cbe1b48761232f8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d49148d86710d54dab8223f07b00dacd5b5ef18c1dfddc502eb772f72c8aca29$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$860d8f8928291885ad995cbfc0498a0290de98df7ba91af4fb971bca6a1953fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4c7a4bfe173c18f7e340eb4b929ff295612671aa06fa9bd971aebf897bb5f83c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$25c1903f783bb215b569e26ac2f5faba6f82359ea701b20912a847a24341973c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7818628ba8a6caaf5778a30f54f9202d837df3e05676597c65aaf04ec088000c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$33e7b31ab2368cdb8a3ec06b16a0b0d5ee64c93264c0e931d53e0edb2f193f21$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8851902a5cd615cbf82f7c53bc21ac982290d92cfed5b882fa2bca9eb4dae646$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6f08ca1b3000e5055c967677fb428c67445b22746446914a00460b53adc72ef8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67efa0802ad597ce030f5cf965d34fd60283dcfcdd57c6f4bf4a8c9c67239fdf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ce48741b2a94672c44f16087ba0dcb7eadf0baa31991fc3a7ae3a94a4b674b76$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c6bb320ed956af94b6774a2e861ae87adc3102fb87cbcf4592592d995b3dda17$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6f344d61f48cf68a9f6ecc7ccc86401198b3355ddbc7c049061137227826e8ff$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$587873aabe80b5d096666702cd34bc8b05431833653c2e8a759b23bfe4d24f23$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6ad77e4ec4e34a3cf8fc7cd730880d2148b08094159f6a568d3a0a27cf991bf5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$322980bd61e985e0be591e9820e4e76292b40969f9d6d9c65bb1b5868072d8df$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$17d6c82fb1eb10319896deb8dc498a61194b97a649c706ee3a9540cd273bb163$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4379ae97299bb82e7c5993d04bdea018fff7580eaa0ae5d39576bb085507b258$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$903279e37bf77f19959068bd23938978e6e68fbf8e7def8da40f5de9133f17f4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$36872cfef1a9993880a4333331b8f30cf72b2659961e5c87cee8a2d979e97669$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d745b824e4bfadfbf2c3cd0c606656e72c676c9fb24ab8f471623446e784a767$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$542fbe44c663a356a07d893ee53a27eb8e8b3c4151213c882150a12da8c7c113$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da90fbbf57f1af4b243cf311d96757ef04760c58194976e31eacfa4533a8aa39$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d6c273bc0bcccd7766308d43d6663e5fe30c301fe9e680545a3147a7870f8643$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d18cb6ba50138a8d35be6ac740ecfaddc5d2a5abbf1ba2a23b5c5b346158e758$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$523073b7f2125f9b137cabacd0d93b2b9a0ff7ae593dafa345c6a2d84015237e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$66cf6d2b8289871f2b13289f21603bded0ed11531bcf0a9e9ca1a6823ad6805a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8bb4f060a903ba8bf322ae7182ef34232b30f558fb92ffed532852f269eccf94$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d985439a90fa133d585a74167c42f574f8bd6c347ef9a6d1672066ce130c9406$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cdce2be15d9423908cc535248acbc792d7d567934effc0f37884a4c89c0fec04$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aae4677f73c1631aede485d89f830e6c488bff098c45c8c13cb4d3200ab19133$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8ea64b57ba642b5c67eff61acce6c818811ac5e75a12848e4633a67f1fb9f09b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a3e43047ef0203b03398aff936c2027bd1514f99f2ab2f4c18bf408a47ec991f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f518229aeb7d62e8d881ed62e28773afcceaefb588875a28ac8f6b8141e5a411$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6381b99968e8e1521299226509af40b94bf9d19952b1c6b23be287dffaa99085$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6eeed921c5aac1ffa312ffae431d4ad000e905ca9819d15c31a822eb267d7bd3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$63514c4a7cfe6b93e7d0e76b8797e60468ef6a54a10f017e6f6d69755404ba98$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$270f0e5858980e9a00885dd1db9655a95aae574d6fa0395688325b4c0ff154a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$515d97cc0020f8508490301ed0b7281ca3dea5bfec16ed2e229d71418a0431c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5d6ad630f522c229c3f294aef88fe8a46dd94adbca8fcad33ce36b36b5a11a33$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ab14aa7460b0a381d4eb8aafda22311a7368360b077ee61eef21a765a877bb47$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 82, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a319fce72b3549994b505ecbd67fa5ce0f43fb2cfb0684b3f51b16da74e06a9b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 83, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$447705b847c5b1ddf1efabb2bb89a1a6a5141d5448136d24aa6aee27679e1881$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 84, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a2633875099253ae9ce2d217760acaf990d832db750797927a209a4a2035c1f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
