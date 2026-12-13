-- 明倫高中 113-1 期末考 英文（三年級）：78 題（58 題單選、20 題填空），段考衝刺題庫。
-- Source: Wei's own paper (明倫高中 113 學年度第 1 學期期末考 三年級英文科
-- 試題卷，適用班級 301～315，考試範圍 Lungteng B5 L5-L6, IVY Nov. Dec.、
-- 學測單字 105-107，共 6 頁）。題目、選項與題組文章逐字轉錄自試卷原文，未改寫、
-- 未改述、未生成任何題目；答案取自試卷第 7 頁答案表（已逐題核對：78 題答案字母
-- 皆對應其選項，無不符）。解析僅為最簡事實：正確選項的字母與其選項原文，不做
-- 推論、不寫分析。
--
-- TITLE: hub name is "高三 上學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次). This replaces the earlier
-- "one meaningful English name" rule; the old title "Venice" is retired.
-- "Venice" is the paper's most prominent single topic: the 10-question cloze
-- passage (Q21-30) that opens section III. School/year/scope live only in this
-- header comment and in question metadata (provenance), never in the title.
--
-- SEMESTER: this paper is 第1學期 (上學期, first semester) per its header;
-- grade 3 per its header （三年級）. Stored as "semester": 1 in the hub's
-- formal_scope JSON (jsonb, no migration needed; /exam-hubs/available
-- already returns formalScope). 下學期 would be 2. Do NOT use
-- question_banks.semester (that would need an endpoint change).
--
-- SCORE: raw count only. 1 point per auto-scored question (single + fill),
-- target 78. The timed-attempt endpoint scores `points` per correct answer
-- (total 78).
-- The paper's own percentages (10% + 10% + 20% + 16% + 20% + 18% + 6%) do
-- not map to uniform integer points per question, so no percentage conversion
-- is attempted. Nothing converts to any other scale, no band / TOEIC / 學測
-- conversion, no fake content.
--
-- Q74 IMAGE: the paper's four lock drawings (pentagon folding lock, cable
-- lock, U-lock, folding M lock) are NOT in the repo. Q74 metadata.images
-- points at /english-venice-q74-locks.png (Wei uploads the file to public/;
-- the <img> hides silently until it exists). Q74's options are the image
-- labels ("A"/"B"/"C"/"D") because the paper prints no text options for it.
-- Q78 has NINE options (A/B/C/D/E/AB/AC/AD/AE) on the paper: the nine
-- Highlights statements themselves; the answer is the keyed statement (AD).
-- Q41-48 (Discourse Structure) share one 4-option set per passage on the
-- paper; the options array holds all four per question, answer is the keyed one.
--
-- CLOZE / GROUPED STEMS: the paper prints no separate question sentence for
-- cloze / passage-completion / discourse blanks — the blank sits in the
-- passage. Each such question's stem is the verbatim sentence containing its
-- blank (for discourse, the two verbatim sentences around the blank), so the
-- stem is distinct per question (fingerprints must be unique) and no wording
-- is invented. The full group passage is prefixed as 第 X-Y 題 like 0163/0164.
-- ONE DOCUMENTED EXCEPTION (Q24): blanks 23 and 24 share ONE printed sentence
-- ("...a phenomenon that typically __23__ during winter months when high tides,
-- strong winds, and large waves push large amounts of water into the city,
-- __24__ floods."), so the pure sentence rule would give Q23 and Q24 identical
-- stems and identical fingerprints. Q23 keeps the full sentence; Q24's stem is
-- the verbatim final clause of that same sentence ("when high tides, strong
-- winds, and large waves push large amounts of water into the city, __24__
-- floods.") — verbatim paper text, nothing invented, stems stay distinct.
--
-- BLANK-FILLING (Q49-68, type "fill", added 2026-12-12 per the
-- type-build coordinator's format doc): each question's stem is the verbatim
-- sentence containing its blank, taken from the group passage in
-- transcribed-other.json (passages match transcription.md section V verbatim);
-- the __NN__ marker is replaced with four U+FF3F full-width underscores.
-- hint is "" for all 20: the paper gives a shared option bank (A/AB/B/C/D/E)
-- per passage, no letter hints. answer = [key text] (the option-bank text for
-- the keyed letter, cross-checked against answers.json); options = [];
-- 1 pt each. No multi-blank stems on this paper, so no point-splitting.
-- Each fill carries metadata.wordBank (its group's printed option list,
-- display only; Wei 2026-12-12).
-- Q51 and Q66 share the answer word "straightforward" but have different
-- stems, so fingerprints stay unique.
-- WILEY "&amp;": the paper literally prints "John Wiley &amp; Sons, Inc." (an
-- HTML-escape artifact in the source document, verified at 300 dpi). The
-- passage is transcribed as "John Wiley & Sons, Inc." — the escape decoded,
-- no other change. The three reading passages end with the paper's own source
-- markers (11/12), (12/16), (12/30), transcribed verbatim as printed.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper question number - 1 (0-77 across all 78 questions).
-- now() is constant inside one transaction, so without the offset all 78 rows
-- would tie and ORDER BY created_at (the /exam-hubs/:id/questions endpoint)
-- could return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role='owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, pages 1-6 + key p7):
--   Q1-10 Vocabulary (學測）: 10; Q11-20 Vocabulary (Textbook): 10;
--   Q21-40 Cloze: 20 (21-30 Venice 10, 31-40 MLK 'I Have a Dream' 10);
--   Q41-48 Discourse: 8 (41-44 itch 4, 45-48 yo-yo 4); Q49-68 Blank
--   fillings: 20 (49-53 buffalo 5, 54-58 Notre Dame 5, 59-63 4 Rs 5,
--   64-68 Hara Hachi Bu 5); Q69-77 Reading Comprehension: 9 (69-71 Wiley 3,
--   72-74 SKUNKLOCK 3, 75-77 déjà vu 3); Q78 Mixed (Highlights): 1.
-- TOTAL in this SQL: 78 questions (58 single-choice + 20 fill), 1 hub, 1 bank.
-- Paper total is Q1-80: the other 2 are NOT here (see below).
--
-- ANSWER-KEY COVERAGE: all 78 letters read from the paper's page-7 answer
-- table; none guessed. Cross-check (this generator, fail-loud): every single
-- answer letter exists in that question's options; every fill key letter
-- matches its option-bank text in transcribed-other.json. Semantic
-- spot-checks pass: e.g.
-- Q21 D (However), Q28 C (Despite), Q33 A (crippled), Q39 D (live out),
-- Q74 C (U-lock, verified against the cropped lock image and the passage's
-- "U-lock part of the SKUNKLOCK"), Q78 AD (ecommerce trend).
-- LOW-CONFIDENCE ANSWERS: none.
-- STILL EXCLUDED FROM THIS SQL (transcribed in transcribed-other.json with
-- key answers): Q79-80 matching against the Highlights list (79 E agriculture
-- drones for Jason the farmer, 80 B global health spending for Anita, Elderly
-- Care Sciences graduate). No matching type was built, so they stay held;
-- Q49-68 blank-filling was added 2026-12-12 (see BLANK-FILLING above).

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$高三 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$3$r$, $r$senior$r$, $r$exam:02e9a026-c753-4d38-98dd-ecb50034cea8$r$, $r$exam$r$, $r${"examHubId": "02e9a026-c753-4d38-98dd-ecb50034cea8"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:02e9a026-c753-4d38-98dd-ecb50034cea8$r$);

-- Exam hub (published, any school, grade 3, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$02e9a026-c753-4d38-98dd-ecb50034cea8$r$::uuid, $r$高三 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 3, $r$期末考$r$, 78, NULL, NULL, $r$published$r$, $r$高三 上學期 第三次段考：78 題（58 題單選、20 題填空），每題 1 分，滿分 78 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 3, "semester": 1, "subject": "英文", "examNumber": "期末考", "chapters": ["Lungteng B5 L5-L6", "IVY Nov. Dec.", "學測單字 105-107"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 4680}$r$::jsonb, $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$02e9a026-c753-4d38-98dd-ecb50034cea8$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$You're bound to forget people's names ___ when you are aging.$r$, $r$["financially", "occasionally", "merely", "solidly"]$r$::jsonb, $r$["occasionally"]$r$::jsonb, $r$正確答案：(B)occasionally。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$a1b00e738b7fb2f1dc9b0a6f65a2d8636e1031eeed6b5509325fbf1277565e77$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a1b00e738b7fb2f1dc9b0a6f65a2d8636e1031eeed6b5509325fbf1277565e77$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The journalist ___ himself as a waiter in order to get into the celebrity party.$r$, $r$["eliminated", "reserved", "imposed", "disguised"]$r$::jsonb, $r$["disguised"]$r$::jsonb, $r$正確答案：(D)disguised。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$d391ffac4bd5ab638b7ab176c3878581c3169d2308a2dcdaa00ad2e98dad845f$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d391ffac4bd5ab638b7ab176c3878581c3169d2308a2dcdaa00ad2e98dad845f$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$His wages are ___ enough to keep body and soul together; that's why he is eager to find a part-time job.$r$, $r$["barely", "distinctly", "precisely", "innocently"]$r$::jsonb, $r$["barely"]$r$::jsonb, $r$正確答案：(A)barely。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$9ae55bd0a4b055634271d7a2cd076a83f5745636cc3b7e56b236523de8c4c1c1$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9ae55bd0a4b055634271d7a2cd076a83f5745636cc3b7e56b236523de8c4c1c1$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Fresh evidence has recently come to light which suggests that he didn't in fact ___ the murder.$r$, $r$["convince", "imply", "commit", "intensify"]$r$::jsonb, $r$["commit"]$r$::jsonb, $r$正確答案：(C)commit。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$532796a99d996d65bd505f6dcfac67389556af3d12aeef375aef15def0b2daed$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$532796a99d996d65bd505f6dcfac67389556af3d12aeef375aef15def0b2daed$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$He was willing to devote substantial time and effort to ___ possible solutions that could improve his life.$r$, $r$["pursue", "calculate", "tolerate", "neglect"]$r$::jsonb, $r$["pursue"]$r$::jsonb, $r$正確答案：(A)pursue。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$668ac8b97bda4fe603f8ee5c86937481ed8646e5916f12eae634683131953d92$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$668ac8b97bda4fe603f8ee5c86937481ed8646e5916f12eae634683131953d92$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The coach admired her ___ drive to push the team toward victory, even in difficult situations.$r$, $r$["liberal", "appealing", "aggressive", "generous"]$r$::jsonb, $r$["aggressive"]$r$::jsonb, $r$正確答案：(C)aggressive。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$426e4d1cf811cda938f846cebf79144fa611aad95bd6ac93148ebf3674d582f6$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$426e4d1cf811cda938f846cebf79144fa611aad95bd6ac93148ebf3674d582f6$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Scientists are still debating the ___ effects of a high-fat diet on long-term health.$r$, $r$["confirmed", "precise", "massive", "potential"]$r$::jsonb, $r$["potential"]$r$::jsonb, $r$正確答案：(D)potential。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$559a4fc48379aa2fca10e16d9b14e27ff9c4446baca658f5d2c9610cfad76e23$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$559a4fc48379aa2fca10e16d9b14e27ff9c4446baca658f5d2c9610cfad76e23$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The ___ appearance of the house gave the impression that no one lived there.$r$, $r$["chilly", "vacant", "evident", "flexible"]$r$::jsonb, $r$["vacant"]$r$::jsonb, $r$正確答案：(B)vacant。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$adafe252698f877b468b8e83b0aa5d556d23c10a10af3df5f0a7056bcc2e9381$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$adafe252698f877b468b8e83b0aa5d556d23c10a10af3df5f0a7056bcc2e9381$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$There's a ___ for submitting the assignment late, so it's best to meet the deadline.$r$, $r$["penalty", "technique", "situation", "principle"]$r$::jsonb, $r$["penalty"]$r$::jsonb, $r$正確答案：(A)penalty。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$b29f6520c331769cd6716ec36df045a94ee09330728c53b8d933c575c950bf54$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b29f6520c331769cd6716ec36df045a94ee09330728c53b8d933c575c950bf54$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Peter likes books with wide ___, which provide him with enough space to write notes.$r$, $r$["angles", "margins", "exceptions", "limitations"]$r$::jsonb, $r$["margins"]$r$::jsonb, $r$正確答案：(B)margins。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$7c198f23df000a75468619a534d5eb9b11e71123aa37c8e452a1221b97ab0bf1$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7c198f23df000a75468619a534d5eb9b11e71123aa37c8e452a1221b97ab0bf1$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The government should be playing a more ___ role in promoting human rights.$r$, $r$["hostile", "modest", "prominent", "panic"]$r$::jsonb, $r$["prominent"]$r$::jsonb, $r$正確答案：(C)prominent。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$900562e8f121a3e724be5f82fcb72f8d59b6460e8198bc27506a99b03683c84e$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$900562e8f121a3e724be5f82fcb72f8d59b6460e8198bc27506a99b03683c84e$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$This year's harvest is insufficient to ___ a growing population.$r$, $r$["sustain", "obtain", "entertain", "detain"]$r$::jsonb, $r$["sustain"]$r$::jsonb, $r$正確答案：(A)sustain。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$c8f670a2611a48eb23e70dc9bd2ddadcbb289292eb6d2530b57d05dfcf1577d9$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c8f670a2611a48eb23e70dc9bd2ddadcbb289292eb6d2530b57d05dfcf1577d9$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Society's attitudes towards women have ___ enormously over the last century.$r$, $r$["shifted", "swept", "curbed", "ceased"]$r$::jsonb, $r$["shifted"]$r$::jsonb, $r$正確答案：(A)shifted。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$be1f5afde8d9db16856f2702b78b91240da98368f9c9d51f9d89aa08ad3b5197$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$be1f5afde8d9db16856f2702b78b91240da98368f9c9d51f9d89aa08ad3b5197$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$These factors helped to ___ the town to the position of one of the most beautiful in the country.$r$, $r$["melt", "compose", "react", "elevate"]$r$::jsonb, $r$["elevate"]$r$::jsonb, $r$正確答案：(D)elevate。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$4e6e9de15a154ac013183ee425257cde9df883a3ac4f8f3187c89ebef6a58d7c$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e6e9de15a154ac013183ee425257cde9df883a3ac4f8f3187c89ebef6a58d7c$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$He has not yet discovered how to let go, or to be content and ___ after experiencing such a terrifying tragedy in his life.$r$, $r$["allergic", "tranquil", "competitive", "ethical"]$r$::jsonb, $r$["tranquil"]$r$::jsonb, $r$正確答案：(B)tranquil。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$48acc94d17713a3a3b983eb97251bb3e8ca0a3c59d6b62f6ecf84955ce1160a2$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$48acc94d17713a3a3b983eb97251bb3e8ca0a3c59d6b62f6ecf84955ce1160a2$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The professor's ___ speech on human rights moved the audience to tears.$r$, $r$["civil", "decisive", "racial", "eloquent"]$r$::jsonb, $r$["eloquent"]$r$::jsonb, $r$正確答案：(D)eloquent。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$3d2c5cb239afc04ba9c4a9881762968e9bbef78e7ebff76aa37ac7251acd2a11$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d2c5cb239afc04ba9c4a9881762968e9bbef78e7ebff76aa37ac7251acd2a11$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The ruler used fear and violence to ___ those who dared to speak against it.$r$, $r$["oppress", "rob", "march", "grant"]$r$::jsonb, $r$["oppress"]$r$::jsonb, $r$正確答案：(A)oppress。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$ad86d8eba0ee8a265a144c6f18d159e9dc1c00aafec0f3a67b45ec5c613cc689$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ad86d8eba0ee8a265a144c6f18d159e9dc1c00aafec0f3a67b45ec5c613cc689$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A ___ cycle of poverty and inequality often traps generations in despair.$r$, $r$["memorial", "shameful", "vicious", "rhetorical"]$r$::jsonb, $r$["vicious"]$r$::jsonb, $r$正確答案：(C)vicious。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$ebd58ba9f5f765e828646711ba2738962cf3d3ad7dba595bc1949b385e39690b$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ebd58ba9f5f765e828646711ba2738962cf3d3ad7dba595bc1949b385e39690b$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Providing people with education and opportunities helps restore their sense of ___.$r$, $r$["mobility", "captivity", "quantity", "dignity"]$r$::jsonb, $r$["dignity"]$r$::jsonb, $r$正確答案：(D)dignity。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$7e8bf0820d4fcf12124df4bd30428106c9825cbd504703dbeca68c4fa436c878$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e8bf0820d4fcf12124df4bd30428106c9825cbd504703dbeca68c4fa436c878$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Following your ___ is not always easy, but it is often the right thing to do.$r$, $r$["fatigue", "conscience", "symphony", "worrier"]$r$::jsonb, $r$["conscience"]$r$::jsonb, $r$正確答案：(B)conscience。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$a20efd4ee73be2f25063a3cc5c6df39486eb670957cf116c61ae9f8f410bc0d8$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a20efd4ee73be2f25063a3cc5c6df39486eb670957cf116c61ae9f8f410bc0d8$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

__21__, rising water levels and frequent flooding have raised serious concerns about the city's future.$r$, $r$["Therefore", "Besides", "In fact", "However"]$r$::jsonb, $r$["However"]$r$::jsonb, $r$正確答案：(D)However。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$46f0c5d941c498c1cd72007e4a0d7a53ed9ad09633269cd329eddffc83ea761c$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$46f0c5d941c498c1cd72007e4a0d7a53ed9ad09633269cd329eddffc83ea761c$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.$r$, $r$["as if", "while", "because of", "for"]$r$::jsonb, $r$["as if"]$r$::jsonb, $r$正確答案：(A)as if。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$5cac57679c3eb7a3baca495c6c51401f0c9e17f654cf097056ffbcf328574197$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5cac57679c3eb7a3baca495c6c51401f0c9e17f654cf097056ffbcf328574197$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods.$r$, $r$["pushes forward", "lays out", "takes place", "stocks up"]$r$::jsonb, $r$["takes place"]$r$::jsonb, $r$正確答案：(C)takes place。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$4a173a956cb63b061e5684faf1115db3516a374d8cad5ce2b6857c3ad643d083$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4a173a956cb63b061e5684faf1115db3516a374d8cad5ce2b6857c3ad643d083$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods.$r$, $r$["resulting from", "leading to", "referring to", "falling for"]$r$::jsonb, $r$["leading to"]$r$::jsonb, $r$正確答案：(B)leading to。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$3541fc85568f018d2e395382461523f603312b76d14c0170bc07bc0353d6480f$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3541fc85568f018d2e395382461523f603312b76d14c0170bc07bc0353d6480f$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

Venice was built on soft, marshy ground, making its foundation __25__.$r$, $r$["unstable", "extensive", "solid", "lively"]$r$::jsonb, $r$["unstable"]$r$::jsonb, $r$正確答案：(A)unstable。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$f31e6547d13a8961f721249864d01311d3b7a6a1af1110214b5b90df679c5f71$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f31e6547d13a8961f721249864d01311d3b7a6a1af1110214b5b90df679c5f71$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures.$r$, $r$["to remove", "removed", "remove", "removing"]$r$::jsonb, $r$["removing"]$r$::jsonb, $r$正確答案：(D)removing。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$68da125c9aaa9d36d0097219ea5cfe4fdd07bbce8d4653b045abeaba00f2309d$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$68da125c9aaa9d36d0097219ea5cfe4fdd07bbce8d4653b045abeaba00f2309d$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s.$r$, $r$["slow", "rapid", "suitable", "rigid"]$r$::jsonb, $r$["rapid"]$r$::jsonb, $r$正確答案：(B)rapid。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$67d75261b36d3a425b996b210e8499cce26ae3305cd3edfbc9629a9eafb9da31$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67d75261b36d3a425b996b210e8499cce26ae3305cd3edfbc9629a9eafb9da31$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

__28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters.$r$, $r$["For", "Owing to", "Despite", "In addition to"]$r$::jsonb, $r$["Despite"]$r$::jsonb, $r$正確答案：(C)Despite。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$d02b6fabe01bd9a6f0be0ed3192b5e3ca089a8d6ae58bc63d82de3146c8ab890$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d02b6fabe01bd9a6f0be0ed3192b5e3ca089a8d6ae58bc63d82de3146c8ab890$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

The number of floods has increased dramatically, from __29__ than 10 per year to over 60.$r$, $r$["fewer", "worse", "less", "farther"]$r$::jsonb, $r$["fewer"]$r$::jsonb, $r$正確答案：(A)fewer。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$7ab04742bfd9756d219bc511013559982c3643903bd5e3acab31a902e97ac70c$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7ab04742bfd9756d219bc511013559982c3643903bd5e3acab31a902e97ac70c$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Venice, a city built over a thousand years ago on the sea, stands out due to its unique beauty and history. Once a thriving center for trade, Venice's economy relied heavily on maritime commerce. Today, it continues to attract millions of tourists every year with its beautiful scenery. __21__, rising water levels and frequent flooding have raised serious concerns about the city's future. Some experts are even speaking __22__ it were a foregone conclusion that Venice will one day be permanently under water.

Flooding in Venice occurs due to two main natural factors. The first is acqua alta, or "high water," a phenomenon that typically __23__ during winter months when high tides, strong winds, and large waves push large amounts of water into the city, __24__ floods. The second factor is subsidence, the gradual sinking of the city's buildings. Venice was built on soft, marshy ground, making its foundation __25__. Additionally, the land is slowly sinking due to the movement of the Adriatic Plate beneath it.

Human activities have also exacerbated the problem. In the 1930s, industrial water extraction began, __26__ the groundwater that helped support Venice's structures. This caused a __27__ acceleration in subsidence, which continued until the practice was halted in the 1970s. __28__ the ban, the damage was already severe, and over the past century, Venice has sunk by approximately 25 centimeters. Furthermore, climate change has worsened the situation. Global warming has caused rising sea levels, and projections suggest Venice could experience a rise of up to 53 centimeters by 2100.

As a result of these combined natural and human-induced factors, flooding in Venice has become more frequent. The number of floods has increased dramatically, from __29__ than 10 per year to over 60. Scientists have warned that if trends continue, Venice may no longer exist by the 22nd century. The ongoing crisis in Venice __30__ a global reminder of the need to address climate change. The city's struggle emphasizes the urgent need for collective action to combat global warming and protect our planet for future generations.

The ongoing crisis in Venice __30__ a global reminder of the need to address climate change.$r$, $r$["contributes to", "makes up", "puts an end to", "serves as"]$r$::jsonb, $r$["serves as"]$r$::jsonb, $r$正確答案：(D)serves as。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "21-30"}$r$::jsonb, $r$4ed5db8754df903cf6d90c0338886585584f412cb55b512b52e28be522c091f5$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ed5db8754df903cf6d90c0338886585584f412cb55b512b52e28be522c091f5$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice.$r$, $r$["delivered", "that delivered", "delivering", ",who delivered"]$r$::jsonb, $r$["delivered"]$r$::jsonb, $r$正確答案：(A)delivered。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$431c24da666e4e09ff227b4442c6cdd589b47f71d07006dbdee8dcbba5cdd833$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$431c24da666e4e09ff227b4442c6cdd589b47f71d07006dbdee8dcbba5cdd833$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice.$r$, $r$["that", ",which", "what", ",where"]$r$::jsonb, $r$[",which"]$r$::jsonb, $r$正確答案：(B),which。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$398db2bcf0adf8f0db6163b3507ebe4671631239ffd026427ceb420503f568f3$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$398db2bcf0adf8f0db6163b3507ebe4671631239ffd026427ceb420503f568f3$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination.$r$, $r$["crippled", "stripped", "dripped", "seared"]$r$::jsonb, $r$["crippled"]$r$::jsonb, $r$正確答案：(A)crippled。$r$, $r${"paperNumber": 33, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$baa131d9f453b1d15c34d77ce416da505bbc4cd5efd3592d65028ad1f045e5a8$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$baa131d9f453b1d15c34d77ce416da505bbc4cd5efd3592d65028ad1f045e5a8$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land.$r$, $r$["made", "had", "found", "let"]$r$::jsonb, $r$["found"]$r$::jsonb, $r$正確答案：(C)found。$r$, $r${"paperNumber": 34, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$0464dcaa6c51fcd68f8d11bd6e3a1db57bc101ff28aa40c8b856e27893ad0f2e$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0464dcaa6c51fcd68f8d11bd6e3a1db57bc101ff28aa40c8b856e27893ad0f2e$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream.$r$, $r$["concerning", "even if", "although", "in spite of"]$r$::jsonb, $r$["in spite of"]$r$::jsonb, $r$正確答案：(D)in spite of。$r$, $r${"paperNumber": 35, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$864e1e9f3142fd7ee54298619e0b962c1c4ff912d17c3ce1a2f351ca2856b4be$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$864e1e9f3142fd7ee54298619e0b962c1c4ff912d17c3ce1a2f351ca2856b4be$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

It is a dream deeply __36__ in the American dream.$r$, $r$["rooting", "rooted", "to root", "been rooted"]$r$::jsonb, $r$["rooted"]$r$::jsonb, $r$正確答案：(B)rooted。$r$, $r${"paperNumber": 36, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$db7b03cf22866aff7ad32dd7aab56b1f0cfe8c60d7d3a60ead6e298408da738c$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$db7b03cf22866aff7ad32dd7aab56b1f0cfe8c60d7d3a60ead6e298408da738c$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin.$r$, $r$["rather than", "as well as", "but", "nor"]$r$::jsonb, $r$["rather than"]$r$::jsonb, $r$正確答案：(A)rather than。$r$, $r${"paperNumber": 37, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$3451b843bef6afe52e306fbde51f2c97b59d8d6654121031241368bbf59259d3$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3451b843bef6afe52e306fbde51f2c97b59d8d6654121031241368bbf59259d3$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice.$r$, $r$["heavy with", "transformed into", "set apart from", "in turn"]$r$::jsonb, $r$["transformed into"]$r$::jsonb, $r$正確答案：(B)transformed into。$r$, $r${"paperNumber": 38, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$1087a120225b333cbbbe6abb54d0816c62e836355b7567754c615989a4b8fc7b$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1087a120225b333cbbbe6abb54d0816c62e836355b7567754c615989a4b8fc7b$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal.$r$, $r$["stand up", "join hands with", "rise up", "live out"]$r$::jsonb, $r$["live out"]$r$::jsonb, $r$正確答案：(D)live out。$r$, $r${"paperNumber": 39, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$d1ec06b094176c36efef584934b498c663676c8a26929bce5abe69ee2ea182a2$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d1ec06b094176c36efef584934b498c663676c8a26929bce5abe69ee2ea182a2$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Martin Luther King, Jr. is widely regarded as an inspiring speaker. The "I Have a Dream" speech Martin Luther King, Jr. __31__ in 1963 acted as a powerful catalyst for the Civil Rights Movement, inspiring people of all races to work together toward equality and justice. In the speech, Martin Luther King, Jr. mentioned that about one century ago, a great American signed the Emancipation Proclamation __32__ symbolized a great beacon light of hope to millions of Negro slaves who had suffered from severe injustice. However, one hundred years later, the Negro still was not free. The life of the Negro was still seriously __33__ by the manacles of segregation and the chains of discrimination. Moreover, the Negro still languished in the corners of American society and __34__ himself in exile in his own land. Martin Luther King, Jr. also told the audience that __35__ the many difficulties they were facing, he still had a dream. It is a dream deeply __36__ in the American dream. He talked about his dream that his children would live in a nation where people would be judged by the content of their character __37__ by the color of their skin. He hoped that one day even the state of Mississippi would be __38__ an oasis of freedom and justice. He also hoped one day the US would __39__ the true meaning of its creed that all men are created equal. In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.

In the end, he concluded the speech __40__ the call for freedom to ring across every city and state, uniting people in a shared vision of equality and liberty.$r$, $r$["on", "as", "with", "for"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(C)with。$r$, $r${"paperNumber": 40, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "31-40"}$r$::jsonb, $r$682d0bd7f8c8acd8360841527ab1f4db2055a03fb0e2192b94a93e02b4167ccd$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$682d0bd7f8c8acd8360841527ab1f4db2055a03fb0e2192b94a93e02b4167ccd$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
Have you ever wondered why you itch and why scratching that itch feels so good? __41__ Along with that uncomfortable feeling, you also experience a strong urge to deal with that sensation by using your fingers to scratch it. Once you do that, you tend to feel a sweet sense of relief, at least temporarily. Let's take a look at the scientific reason for all this.

Scientists believe that the reason we feel itchy from time to time is due to special nerve endings within the skin called pruriceptors. __42__ When these receptors are activated, they send signals to the brain, which we experience in the form of an itch. More specifically, the skin feels irritated in some way, perhaps from a rough clothing tag or a bug crawling up your arm. The reason that our skin is capable of this, scientists believe, is because it serves as a kind of defense mechanism for our bodies. __43__ This, in turn, enables us to take action in the form of a scratch.

It is interesting to note that, as good as scratching feels, it doesn't actually relieve the itchy feeling. What really happens is that the scratch provides a slightly stronger sensation, one that is more noticeable than the itchiness. __44__ In a sense, the brain is prioritizing the scratch over the itch, at least until the sensation of the scratch fades away. If you look at it from this perspective, you'll see that scratching is simply one of your body's methods of protection.

Have you ever wondered why you itch and why scratching that itch feels so good? __41__ Along with that uncomfortable feeling, you also experience a strong urge to deal with that sensation by using your fingers to scratch it.$r$, $r$["These receptors are sensitive to stimuli such as pain, heat, and cold.", "It allows us to sense potential hazards, such as insects and parasites.", "You might get a tingling sensation behind your ear, on your leg, or on your back, for example.", "In fact, scratching introduces a minor amount of pain, which distracts our brains from noticing the itch."]$r$::jsonb, $r$["You might get a tingling sensation behind your ear, on your leg, or on your back, for example."]$r$::jsonb, $r$正確答案：(C)You might get a tingling sensation behind your ear, on your leg, or on your back, for example.。$r$, $r${"paperNumber": 41, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$0a3dd92ef536b6f5e23226ef9755705d019b9085eac8062a23bd1e88122f0428$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a3dd92ef536b6f5e23226ef9755705d019b9085eac8062a23bd1e88122f0428$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
Have you ever wondered why you itch and why scratching that itch feels so good? __41__ Along with that uncomfortable feeling, you also experience a strong urge to deal with that sensation by using your fingers to scratch it. Once you do that, you tend to feel a sweet sense of relief, at least temporarily. Let's take a look at the scientific reason for all this.

Scientists believe that the reason we feel itchy from time to time is due to special nerve endings within the skin called pruriceptors. __42__ When these receptors are activated, they send signals to the brain, which we experience in the form of an itch. More specifically, the skin feels irritated in some way, perhaps from a rough clothing tag or a bug crawling up your arm. The reason that our skin is capable of this, scientists believe, is because it serves as a kind of defense mechanism for our bodies. __43__ This, in turn, enables us to take action in the form of a scratch.

It is interesting to note that, as good as scratching feels, it doesn't actually relieve the itchy feeling. What really happens is that the scratch provides a slightly stronger sensation, one that is more noticeable than the itchiness. __44__ In a sense, the brain is prioritizing the scratch over the itch, at least until the sensation of the scratch fades away. If you look at it from this perspective, you'll see that scratching is simply one of your body's methods of protection.

Scientists believe that the reason we feel itchy from time to time is due to special nerve endings within the skin called pruriceptors. __42__ When these receptors are activated, they send signals to the brain, which we experience in the form of an itch.$r$, $r$["These receptors are sensitive to stimuli such as pain, heat, and cold.", "It allows us to sense potential hazards, such as insects and parasites.", "You might get a tingling sensation behind your ear, on your leg, or on your back, for example.", "In fact, scratching introduces a minor amount of pain, which distracts our brains from noticing the itch."]$r$::jsonb, $r$["These receptors are sensitive to stimuli such as pain, heat, and cold."]$r$::jsonb, $r$正確答案：(A)These receptors are sensitive to stimuli such as pain, heat, and cold.。$r$, $r${"paperNumber": 42, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$7e67c63960bcf690e6821abb97935547d5f087e7eb1d43ca1944246fcdf65277$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e67c63960bcf690e6821abb97935547d5f087e7eb1d43ca1944246fcdf65277$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
Have you ever wondered why you itch and why scratching that itch feels so good? __41__ Along with that uncomfortable feeling, you also experience a strong urge to deal with that sensation by using your fingers to scratch it. Once you do that, you tend to feel a sweet sense of relief, at least temporarily. Let's take a look at the scientific reason for all this.

Scientists believe that the reason we feel itchy from time to time is due to special nerve endings within the skin called pruriceptors. __42__ When these receptors are activated, they send signals to the brain, which we experience in the form of an itch. More specifically, the skin feels irritated in some way, perhaps from a rough clothing tag or a bug crawling up your arm. The reason that our skin is capable of this, scientists believe, is because it serves as a kind of defense mechanism for our bodies. __43__ This, in turn, enables us to take action in the form of a scratch.

It is interesting to note that, as good as scratching feels, it doesn't actually relieve the itchy feeling. What really happens is that the scratch provides a slightly stronger sensation, one that is more noticeable than the itchiness. __44__ In a sense, the brain is prioritizing the scratch over the itch, at least until the sensation of the scratch fades away. If you look at it from this perspective, you'll see that scratching is simply one of your body's methods of protection.

The reason that our skin is capable of this, scientists believe, is because it serves as a kind of defense mechanism for our bodies. __43__ This, in turn, enables us to take action in the form of a scratch.$r$, $r$["These receptors are sensitive to stimuli such as pain, heat, and cold.", "It allows us to sense potential hazards, such as insects and parasites.", "You might get a tingling sensation behind your ear, on your leg, or on your back, for example.", "In fact, scratching introduces a minor amount of pain, which distracts our brains from noticing the itch."]$r$::jsonb, $r$["It allows us to sense potential hazards, such as insects and parasites."]$r$::jsonb, $r$正確答案：(B)It allows us to sense potential hazards, such as insects and parasites.。$r$, $r${"paperNumber": 43, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$cf9baed180f04ac34bdffc01e6a1dd7b0c37860ef82415cffb8f37ad145923cd$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf9baed180f04ac34bdffc01e6a1dd7b0c37860ef82415cffb8f37ad145923cd$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
Have you ever wondered why you itch and why scratching that itch feels so good? __41__ Along with that uncomfortable feeling, you also experience a strong urge to deal with that sensation by using your fingers to scratch it. Once you do that, you tend to feel a sweet sense of relief, at least temporarily. Let's take a look at the scientific reason for all this.

Scientists believe that the reason we feel itchy from time to time is due to special nerve endings within the skin called pruriceptors. __42__ When these receptors are activated, they send signals to the brain, which we experience in the form of an itch. More specifically, the skin feels irritated in some way, perhaps from a rough clothing tag or a bug crawling up your arm. The reason that our skin is capable of this, scientists believe, is because it serves as a kind of defense mechanism for our bodies. __43__ This, in turn, enables us to take action in the form of a scratch.

It is interesting to note that, as good as scratching feels, it doesn't actually relieve the itchy feeling. What really happens is that the scratch provides a slightly stronger sensation, one that is more noticeable than the itchiness. __44__ In a sense, the brain is prioritizing the scratch over the itch, at least until the sensation of the scratch fades away. If you look at it from this perspective, you'll see that scratching is simply one of your body's methods of protection.

What really happens is that the scratch provides a slightly stronger sensation, one that is more noticeable than the itchiness. __44__ In a sense, the brain is prioritizing the scratch over the itch, at least until the sensation of the scratch fades away.$r$, $r$["These receptors are sensitive to stimuli such as pain, heat, and cold.", "It allows us to sense potential hazards, such as insects and parasites.", "You might get a tingling sensation behind your ear, on your leg, or on your back, for example.", "In fact, scratching introduces a minor amount of pain, which distracts our brains from noticing the itch."]$r$::jsonb, $r$["In fact, scratching introduces a minor amount of pain, which distracts our brains from noticing the itch."]$r$::jsonb, $r$正確答案：(D)In fact, scratching introduces a minor amount of pain, which distracts our brains from noticing the itch.。$r$, $r${"paperNumber": 44, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$67857ee75cbbe8cc504e12bea0f20a71b492a7a0e0f8b6e2999d8b002718e154$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67857ee75cbbe8cc504e12bea0f20a71b492a7a0e0f8b6e2999d8b002718e154$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Yo-yos come in a variety of shapes and sizes to cater to different players. Even the materials they're made of can differ. Understanding the nuances of yo-yo design will enable you to select the perfect model and master some fun tricks.

__45__ Plastic yo-yos are more suitable for beginners due to their lightweight and durable nature. Metal yo-yos made from aluminum or stainless steel, on the other hand, are preferred by advanced users for their ability to offer more precise control.

__46__ A traditional yo-yo is known as an "imperial." It's recognized by its rounded edges which make it easier to loop. Yet, the narrow string gap it's equipped with doesn't allow for a long spinning time. __47__ This design permits the execution of more complicated tricks by making it easier for the yo-yo to land on the string without slipping off.

There is a series of beginner-friendly tricks to choose from. The very first trick when one starts the yo-yo is called the "sleeper." It involves throwing the yo-yo down, flicking the wrist, and letting it spin in place. The next trick a novice can attempt is "walk the dog." __48__ Tug it slightly and the yo-yo will return to you. One trick a newbie should be careful with is "around the world." Throw the yo-yo forward and swing it in a circular motion. Failing to do so correctly can result in the yo-yo hitting you on the head.

Understanding the nuances of yo-yo design will enable you to select the perfect model and master some fun tricks. __45__ Plastic yo-yos are more suitable for beginners due to their lightweight and durable nature.$r$, $r$["The most common materials used in the production of modern yo-yos are plastic and metal.", "Start by throwing a sleeper and then gently rest the spinning yo-yo on the ground and push it forward.", "Shape dictates the types of tricks a yo-yo can be used for and it impacts the overall performance as well.", "In contrast, the \"butterfly\" shape features flared, wide rims that create a larger gap between the two halves of the yo-yo."]$r$::jsonb, $r$["The most common materials used in the production of modern yo-yos are plastic and metal."]$r$::jsonb, $r$正確答案：(A)The most common materials used in the production of modern yo-yos are plastic and metal.。$r$, $r${"paperNumber": 45, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$8da5ca34510be5030e3bfd5af054b236335e226fedf664081ab72c76e8fb57e5$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8da5ca34510be5030e3bfd5af054b236335e226fedf664081ab72c76e8fb57e5$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Yo-yos come in a variety of shapes and sizes to cater to different players. Even the materials they're made of can differ. Understanding the nuances of yo-yo design will enable you to select the perfect model and master some fun tricks.

__45__ Plastic yo-yos are more suitable for beginners due to their lightweight and durable nature. Metal yo-yos made from aluminum or stainless steel, on the other hand, are preferred by advanced users for their ability to offer more precise control.

__46__ A traditional yo-yo is known as an "imperial." It's recognized by its rounded edges which make it easier to loop. Yet, the narrow string gap it's equipped with doesn't allow for a long spinning time. __47__ This design permits the execution of more complicated tricks by making it easier for the yo-yo to land on the string without slipping off.

There is a series of beginner-friendly tricks to choose from. The very first trick when one starts the yo-yo is called the "sleeper." It involves throwing the yo-yo down, flicking the wrist, and letting it spin in place. The next trick a novice can attempt is "walk the dog." __48__ Tug it slightly and the yo-yo will return to you. One trick a newbie should be careful with is "around the world." Throw the yo-yo forward and swing it in a circular motion. Failing to do so correctly can result in the yo-yo hitting you on the head.

Metal yo-yos made from aluminum or stainless steel, on the other hand, are preferred by advanced users for their ability to offer more precise control. __46__ A traditional yo-yo is known as an "imperial."$r$, $r$["The most common materials used in the production of modern yo-yos are plastic and metal.", "Start by throwing a sleeper and then gently rest the spinning yo-yo on the ground and push it forward.", "Shape dictates the types of tricks a yo-yo can be used for and it impacts the overall performance as well.", "In contrast, the \"butterfly\" shape features flared, wide rims that create a larger gap between the two halves of the yo-yo."]$r$::jsonb, $r$["Shape dictates the types of tricks a yo-yo can be used for and it impacts the overall performance as well."]$r$::jsonb, $r$正確答案：(C)Shape dictates the types of tricks a yo-yo can be used for and it impacts the overall performance as well.。$r$, $r${"paperNumber": 46, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$e9261b27854b43f5e8770f73058e5aebcdd0cd29566e020b3bcdc2735b67face$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e9261b27854b43f5e8770f73058e5aebcdd0cd29566e020b3bcdc2735b67face$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Yo-yos come in a variety of shapes and sizes to cater to different players. Even the materials they're made of can differ. Understanding the nuances of yo-yo design will enable you to select the perfect model and master some fun tricks.

__45__ Plastic yo-yos are more suitable for beginners due to their lightweight and durable nature. Metal yo-yos made from aluminum or stainless steel, on the other hand, are preferred by advanced users for their ability to offer more precise control.

__46__ A traditional yo-yo is known as an "imperial." It's recognized by its rounded edges which make it easier to loop. Yet, the narrow string gap it's equipped with doesn't allow for a long spinning time. __47__ This design permits the execution of more complicated tricks by making it easier for the yo-yo to land on the string without slipping off.

There is a series of beginner-friendly tricks to choose from. The very first trick when one starts the yo-yo is called the "sleeper." It involves throwing the yo-yo down, flicking the wrist, and letting it spin in place. The next trick a novice can attempt is "walk the dog." __48__ Tug it slightly and the yo-yo will return to you. One trick a newbie should be careful with is "around the world." Throw the yo-yo forward and swing it in a circular motion. Failing to do so correctly can result in the yo-yo hitting you on the head.

Yet, the narrow string gap it's equipped with doesn't allow for a long spinning time. __47__ This design permits the execution of more complicated tricks by making it easier for the yo-yo to land on the string without slipping off.$r$, $r$["The most common materials used in the production of modern yo-yos are plastic and metal.", "Start by throwing a sleeper and then gently rest the spinning yo-yo on the ground and push it forward.", "Shape dictates the types of tricks a yo-yo can be used for and it impacts the overall performance as well.", "In contrast, the \"butterfly\" shape features flared, wide rims that create a larger gap between the two halves of the yo-yo."]$r$::jsonb, $r$["In contrast, the \"butterfly\" shape features flared, wide rims that create a larger gap between the two halves of the yo-yo."]$r$::jsonb, $r$正確答案：(D)In contrast, the "butterfly" shape features flared, wide rims that create a larger gap between the two halves of the yo-yo.。$r$, $r${"paperNumber": 47, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$24583788c64f739e592b7c7281eb00471d9883acb9473cbdd2140bdef1a8663b$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$24583788c64f739e592b7c7281eb00471d9883acb9473cbdd2140bdef1a8663b$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Yo-yos come in a variety of shapes and sizes to cater to different players. Even the materials they're made of can differ. Understanding the nuances of yo-yo design will enable you to select the perfect model and master some fun tricks.

__45__ Plastic yo-yos are more suitable for beginners due to their lightweight and durable nature. Metal yo-yos made from aluminum or stainless steel, on the other hand, are preferred by advanced users for their ability to offer more precise control.

__46__ A traditional yo-yo is known as an "imperial." It's recognized by its rounded edges which make it easier to loop. Yet, the narrow string gap it's equipped with doesn't allow for a long spinning time. __47__ This design permits the execution of more complicated tricks by making it easier for the yo-yo to land on the string without slipping off.

There is a series of beginner-friendly tricks to choose from. The very first trick when one starts the yo-yo is called the "sleeper." It involves throwing the yo-yo down, flicking the wrist, and letting it spin in place. The next trick a novice can attempt is "walk the dog." __48__ Tug it slightly and the yo-yo will return to you. One trick a newbie should be careful with is "around the world." Throw the yo-yo forward and swing it in a circular motion. Failing to do so correctly can result in the yo-yo hitting you on the head.

The next trick a novice can attempt is "walk the dog." __48__ Tug it slightly and the yo-yo will return to you.$r$, $r$["The most common materials used in the production of modern yo-yos are plastic and metal.", "Start by throwing a sleeper and then gently rest the spinning yo-yo on the ground and push it forward.", "Shape dictates the types of tricks a yo-yo can be used for and it impacts the overall performance as well.", "In contrast, the \"butterfly\" shape features flared, wide rims that create a larger gap between the two halves of the yo-yo."]$r$::jsonb, $r$["Start by throwing a sleeper and then gently rest the spinning yo-yo on the ground and push it forward."]$r$::jsonb, $r$正確答案：(B)Start by throwing a sleeper and then gently rest the spinning yo-yo on the ground and push it forward.。$r$, $r${"paperNumber": 48, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$5eb5e70307a88acf39d3af421a4b34c2cdad5bef5f8930a090fe12ab53e72fdf$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5eb5e70307a88acf39d3af421a4b34c2cdad5bef5f8930a090fe12ab53e72fdf$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When the sun went down, the buffalo ＿＿＿＿ to a new grazing spot to feed for the evening.$r$, $r$[]$r$::jsonb, $r$["proceeded"]$r$::jsonb, $r$正確答案：proceeded。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["proceeded"]}], "wordBank": ["(A) preferences", "(B) mimic", "(C) straightforward", "(D) excessive", "(E) proceeded", "(AB) accordance"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$89d0817658f4e1971350d7c835f9a345ff7763b88103ff08f1e59e91740561be$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$89d0817658f4e1971350d7c835f9a345ff7763b88103ff08f1e59e91740561be$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Prins noted that the locations for the evening grazing were selected in ＿＿＿＿ with the spots that the animals looked at the most.$r$, $r$[]$r$::jsonb, $r$["accordance"]$r$::jsonb, $r$正確答案：accordance。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["accordance"]}], "wordBank": ["(A) preferences", "(B) mimic", "(C) straightforward", "(D) excessive", "(E) proceeded", "(AB) accordance"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$77a80a3a4b7334ed5fa673aead4a3c4a6f27df72bfd8237f229745124d1561dd$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$77a80a3a4b7334ed5fa673aead4a3c4a6f27df72bfd8237f229745124d1561dd$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$As Prins explained, this democratic system was ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["straightforward"]$r$::jsonb, $r$正確答案：straightforward。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["straightforward"]}], "wordBank": ["(A) preferences", "(B) mimic", "(C) straightforward", "(D) excessive", "(E) proceeded", "(AB) accordance"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$2890b43277b1648e0b3dbcb443a2b10ad199dc0ea874d0742b77b439a2582cb8$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2890b43277b1648e0b3dbcb443a2b10ad199dc0ea874d0742b77b439a2582cb8$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Interestingly, other buffalo that agreed with the first would ＿＿＿＿ this behavior.$r$, $r$[]$r$::jsonb, $r$["mimic"]$r$::jsonb, $r$正確答案：mimic。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["mimic"]}], "wordBank": ["(A) preferences", "(B) mimic", "(C) straightforward", "(D) excessive", "(E) proceeded", "(AB) accordance"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$c721a2d1ba6c25849445c15d006cfa3754753659fc153044b8f98a9aac636014$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c721a2d1ba6c25849445c15d006cfa3754753659fc153044b8f98a9aac636014$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$On the other hand, buffalo with different opinions stood up and faced in other directions, showing their ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["preferences"]$r$::jsonb, $r$正確答案：preferences。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["preferences"]}], "wordBank": ["(A) preferences", "(B) mimic", "(C) straightforward", "(D) excessive", "(E) proceeded", "(AB) accordance"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4de954db83d018736f516fe5497dc359337819caf5aad5256f705bd4c5f7e7d1$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4de954db83d018736f516fe5497dc359337819caf5aad5256f705bd4c5f7e7d1$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$One striking feature of the Notre Dame cathedral in Paris is known as the "rose window." This is a(n) ＿＿＿＿ window that is divided by intricately arranged stonework.$r$, $r$[]$r$::jsonb, $r$["circular"]$r$::jsonb, $r$正確答案：circular。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["circular"]}], "wordBank": ["(A) association", "(B) similar", "(C) circular", "(D) illuminated", "(E) construction", "(AB) laid out"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$8e051b1f2134fb970b4072655434a0f8ef4dd5e1c89e11e96f1344d7b695433c$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8e051b1f2134fb970b4072655434a0f8ef4dd5e1c89e11e96f1344d7b695433c$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$As with other Medieval European cathedrals, Notre Dame is ＿＿＿＿ in the shape of a cross.$r$, $r$[]$r$::jsonb, $r$["laid out"]$r$::jsonb, $r$正確答案：laid out。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["laid out"]}], "wordBank": ["(A) association", "(B) similar", "(C) circular", "(D) illuminated", "(E) construction", "(AB) laid out"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$1a56804d9a49a97a2b5bf98358c9873cb5951eda750ac1a3eff162cb1b200602$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a56804d9a49a97a2b5bf98358c9873cb5951eda750ac1a3eff162cb1b200602$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Throughout the day, the windows are ＿＿＿＿ by natural light, which casts colorful light onto the walls and floor.$r$, $r$[]$r$::jsonb, $r$["illuminated"]$r$::jsonb, $r$正確答案：illuminated。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["illuminated"]}], "wordBank": ["(A) association", "(B) similar", "(C) circular", "(D) illuminated", "(E) construction", "(AB) laid out"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4142d275068441e683dcedda7e16f089dddab4d723c00b6d806357c8687c1632$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4142d275068441e683dcedda7e16f089dddab4d723c00b6d806357c8687c1632$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$It was a time when most artistic expression was ＿＿＿＿ to religious artwork and buildings.$r$, $r$[]$r$::jsonb, $r$["similar"]$r$::jsonb, $r$正確答案：similar。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["similar"]}], "wordBank": ["(A) association", "(B) similar", "(C) circular", "(D) illuminated", "(E) construction", "(AB) laid out"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4971ee462cdfede2fec1eee55e26f0d66d6e865b7300bcf25ad9591f0b946fa6$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4971ee462cdfede2fec1eee55e26f0d66d6e865b7300bcf25ad9591f0b946fa6$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Its presence in numerous cathedrals creates a strong ＿＿＿＿ between rose windows and Catholicism.$r$, $r$[]$r$::jsonb, $r$["association"]$r$::jsonb, $r$正確答案：association。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["association"]}], "wordBank": ["(A) association", "(B) similar", "(C) circular", "(D) illuminated", "(E) construction", "(AB) laid out"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4913996cf293a2e9f3eae889ad3dec288194f9c17dfc42e96555c4e7fd86ed7a$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4913996cf293a2e9f3eae889ad3dec288194f9c17dfc42e96555c4e7fd86ed7a$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Another R could be ＿＿＿＿ this list: repair.$r$, $r$[]$r$::jsonb, $r$["added to"]$r$::jsonb, $r$正確答案：added to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["added to"]}], "wordBank": ["(A) comply", "(B) added to", "(C) conduct", "(D) environmentally", "(E) labeled with", "(AB) break down"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$c8c47b3a8c636f24fc2a0644654e6c9cf3ec9798c1bbdc7a2f66a8b19037df0a$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c8c47b3a8c636f24fc2a0644654e6c9cf3ec9798c1bbdc7a2f66a8b19037df0a$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$This involves fixing items when they ＿＿＿＿, rather than simply throwing them away.$r$, $r$[]$r$::jsonb, $r$["break down"]$r$::jsonb, $r$正確答案：break down。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["break down"]}], "wordBank": ["(A) comply", "(B) added to", "(C) conduct", "(D) environmentally", "(E) labeled with", "(AB) break down"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$dfdfc0784f049c67d207e59bf6e6e744681ea15190cae6b6418d6666eac82abb$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dfdfc0784f049c67d207e59bf6e6e744681ea15190cae6b6418d6666eac82abb$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When it comes to such an ＿＿＿＿ friendly practice, various countries have begun to implement related policies.$r$, $r$[]$r$::jsonb, $r$["environmentally"]$r$::jsonb, $r$正確答案：environmentally。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["environmentally"]}], "wordBank": ["(A) comply", "(B) added to", "(C) conduct", "(D) environmentally", "(E) labeled with", "(AB) break down"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$820929e5cad9122e4b6c649fd6e24495214c8b1344e984d7743debc356f80009$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$820929e5cad9122e4b6c649fd6e24495214c8b1344e984d7743debc356f80009$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$This mandates that consumer electronic products sold in that European country must be ＿＿＿＿ a repairability score.$r$, $r$[]$r$::jsonb, $r$["labeled with"]$r$::jsonb, $r$正確答案：labeled with。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["labeled with"]}], "wordBank": ["(A) comply", "(B) added to", "(C) conduct", "(D) environmentally", "(E) labeled with", "(AB) break down"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4dd8ea8c656d098802bb060a307407bdf846b3487c121ef77ea366c946be6492$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4dd8ea8c656d098802bb060a307407bdf846b3487c121ef77ea366c946be6492$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$These rules state that products sold in the EU must ＿＿＿＿ with certain requirements.$r$, $r$[]$r$::jsonb, $r$["comply"]$r$::jsonb, $r$正確答案：comply。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["comply"]}], "wordBank": ["(A) comply", "(B) added to", "(C) conduct", "(D) environmentally", "(E) labeled with", "(AB) break down"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$e3678e8ade118e21e0e930ceb7811fd8122d64167cd491b9bcc43331f721fcb8$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e3678e8ade118e21e0e930ceb7811fd8122d64167cd491b9bcc43331f721fcb8$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$As a result, they may also ＿＿＿＿ indigestion and other uncomfortable issues, including sluggishness and a mental fog.$r$, $r$[]$r$::jsonb, $r$["suffer from"]$r$::jsonb, $r$正確答案：suffer from。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["suffer from"]}], "wordBank": ["(A) favor", "(B) thanks to", "(C) suffer from", "(D) straightforward", "(E) adjust to", "(AB) philosophy"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$b9456267ab25b94301d35c51f02c5979f97372deb695914fea81b98976c13fe0$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b9456267ab25b94301d35c51f02c5979f97372deb695914fea81b98976c13fe0$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$People looking to lose weight and feel better might want to do themselves a ＿＿＿＿ by trying the ancient Japanese custom of Hara Hachi Bu.$r$, $r$[]$r$::jsonb, $r$["favor"]$r$::jsonb, $r$正確答案：favor。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["favor"]}], "wordBank": ["(A) favor", "(B) thanks to", "(C) suffer from", "(D) straightforward", "(E) adjust to", "(AB) philosophy"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$38bcf82b66d144c5eb1f5a80c3361343d2cff2e2678f573017a3da0b8bb4072b$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$38bcf82b66d144c5eb1f5a80c3361343d2cff2e2678f573017a3da0b8bb4072b$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Actually, it is quite ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["straightforward"]$r$::jsonb, $r$正確答案：straightforward。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["straightforward"]}], "wordBank": ["(A) favor", "(B) thanks to", "(C) suffer from", "(D) straightforward", "(E) adjust to", "(AB) philosophy"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$169446df7c1e66c261334b4d0e40c1089b85405174c5cd8955b4331a683dd207$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$169446df7c1e66c261334b4d0e40c1089b85405174c5cd8955b4331a683dd207$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$It was inspired by Confucius and has been ingrained in Okinawan culture as a ＿＿＿＿ for hundreds of years.$r$, $r$[]$r$::jsonb, $r$["philosophy"]$r$::jsonb, $r$正確答案：philosophy。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["philosophy"]}], "wordBank": ["(A) favor", "(B) thanks to", "(C) suffer from", "(D) straightforward", "(E) adjust to", "(AB) philosophy"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$132832f8ff4c1b0f018817ac57b6fa131e9c84ddd8369a0b8ac65528bedd4aad$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$132832f8ff4c1b0f018817ac57b6fa131e9c84ddd8369a0b8ac65528bedd4aad$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Considering that Okinawa is one of the Blue Zones of the world where people live longer ＿＿＿＿ their healthy lifestyles, giving Hara Hachi Bu a try is probably a good idea.$r$, $r$[]$r$::jsonb, $r$["thanks to"]$r$::jsonb, $r$正確答案：thanks to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["thanks to"]}], "wordBank": ["(A) favor", "(B) thanks to", "(C) suffer from", "(D) straightforward", "(E) adjust to", "(AB) philosophy"], "paperNumber": "113-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$923f294fcb69d22a6cbb3c7bb79e419ceb2b238e0b3815eaf968a8066aededec$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$923f294fcb69d22a6cbb3c7bb79e419ceb2b238e0b3815eaf968a8066aededec$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 69-71 題】
John Wiley & Sons, Inc., which is commonly called Wiley, is a major US publishing company. The firm was founded in 1807, and it is considered one of the world's leading publishers, focusing on academic publishing and instructional materials. However, Wiley faced reputational challenges after acquiring Hindawi in 2021. Hindawi, a new subsidiary, was found to have engaged in questionable practices, particularly involving paper mills—organizations that produce and sell fake or manipulated manuscripts that resemble authentic, legitimate research. As a result, Wiley had to retract more than 11,000 papers that had been published by Hindawi during the previous two years. Wiley also decided to wind down Hindawi and discontinue 19 scientific journals.

The problem of maintaining scholarly integrity is not limited to Wiley's difficulties with Hindawi. The rise of advanced AI writing tools has made the creation of fake research papers easy, which is equally challenging for publishers to prevent. Numerous paper mills can rapidly generate fabricated manuscripts on various academic subjects, in a manner that allows them to slip through the peer review process of many scientific journals. According to one study, approximately 25% of published clinical trials are either problematic in some way or, much worse, entirely made up. These fake papers may even include serious topics such as the early diagnosis of diseases and effective medical treatments, possibly putting the public's health at risk.

To address these issues, Wiley is doing more than putting a stop to Hindawi. The company has joined an initiative called United2Act, which is designed to combat the spread of paper mills. In addition, Wiley has introduced new screening technology to try to spot the possible misuse of AI tools before scholarly papers are published. While more needs to be done on a larger scale, Wiley's actions are positive steps in the right direction. (11/12)

In which publication may readers come across this passage?$r$, $r$["The Role of Peer Review in Scholarly Communication Today", "Innovations in Academic Publishing: Obstacles and Solutions", "The Evolution of Publishing: A Journey Through the Ages", "Understanding the Impact of AI on Disease Treatments"]$r$::jsonb, $r$["Innovations in Academic Publishing: Obstacles and Solutions"]$r$::jsonb, $r$正確答案：(B)Innovations in Academic Publishing: Obstacles and Solutions。$r$, $r${"paperNumber": 69, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "69-71"}$r$::jsonb, $r$645d6fad6914a3e71bf85012ae04e47a6195c6377e2025303a75b8761b7e08dd$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$645d6fad6914a3e71bf85012ae04e47a6195c6377e2025303a75b8761b7e08dd$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 69-71 題】
John Wiley & Sons, Inc., which is commonly called Wiley, is a major US publishing company. The firm was founded in 1807, and it is considered one of the world's leading publishers, focusing on academic publishing and instructional materials. However, Wiley faced reputational challenges after acquiring Hindawi in 2021. Hindawi, a new subsidiary, was found to have engaged in questionable practices, particularly involving paper mills—organizations that produce and sell fake or manipulated manuscripts that resemble authentic, legitimate research. As a result, Wiley had to retract more than 11,000 papers that had been published by Hindawi during the previous two years. Wiley also decided to wind down Hindawi and discontinue 19 scientific journals.

The problem of maintaining scholarly integrity is not limited to Wiley's difficulties with Hindawi. The rise of advanced AI writing tools has made the creation of fake research papers easy, which is equally challenging for publishers to prevent. Numerous paper mills can rapidly generate fabricated manuscripts on various academic subjects, in a manner that allows them to slip through the peer review process of many scientific journals. According to one study, approximately 25% of published clinical trials are either problematic in some way or, much worse, entirely made up. These fake papers may even include serious topics such as the early diagnosis of diseases and effective medical treatments, possibly putting the public's health at risk.

To address these issues, Wiley is doing more than putting a stop to Hindawi. The company has joined an initiative called United2Act, which is designed to combat the spread of paper mills. In addition, Wiley has introduced new screening technology to try to spot the possible misuse of AI tools before scholarly papers are published. While more needs to be done on a larger scale, Wiley's actions are positive steps in the right direction. (11/12)

Why did Wiley implement new screening technology?$r$, $r$["To increase the speed of publishing papers.", "To make the peer review process fully automatic.", "To detect potential misuse of AI tools in academic papers.", "To replace peer review with AI-driven evaluation methods."]$r$::jsonb, $r$["To detect potential misuse of AI tools in academic papers."]$r$::jsonb, $r$正確答案：(C)To detect potential misuse of AI tools in academic papers.。$r$, $r${"paperNumber": 70, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "69-71"}$r$::jsonb, $r$4ae2b43d55a30e3615d41b5f3113324b4b6a7420fca105282d748bb68536878b$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ae2b43d55a30e3615d41b5f3113324b4b6a7420fca105282d748bb68536878b$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 69-71 題】
John Wiley & Sons, Inc., which is commonly called Wiley, is a major US publishing company. The firm was founded in 1807, and it is considered one of the world's leading publishers, focusing on academic publishing and instructional materials. However, Wiley faced reputational challenges after acquiring Hindawi in 2021. Hindawi, a new subsidiary, was found to have engaged in questionable practices, particularly involving paper mills—organizations that produce and sell fake or manipulated manuscripts that resemble authentic, legitimate research. As a result, Wiley had to retract more than 11,000 papers that had been published by Hindawi during the previous two years. Wiley also decided to wind down Hindawi and discontinue 19 scientific journals.

The problem of maintaining scholarly integrity is not limited to Wiley's difficulties with Hindawi. The rise of advanced AI writing tools has made the creation of fake research papers easy, which is equally challenging for publishers to prevent. Numerous paper mills can rapidly generate fabricated manuscripts on various academic subjects, in a manner that allows them to slip through the peer review process of many scientific journals. According to one study, approximately 25% of published clinical trials are either problematic in some way or, much worse, entirely made up. These fake papers may even include serious topics such as the early diagnosis of diseases and effective medical treatments, possibly putting the public's health at risk.

To address these issues, Wiley is doing more than putting a stop to Hindawi. The company has joined an initiative called United2Act, which is designed to combat the spread of paper mills. In addition, Wiley has introduced new screening technology to try to spot the possible misuse of AI tools before scholarly papers are published. While more needs to be done on a larger scale, Wiley's actions are positive steps in the right direction. (11/12)

Which of the following best shows the organization of this passage?$r$, $r$["Definition → Examples → Comparison", "Proposal → Arguments → Conclusion", "Introduction → Research → Result", "Problem → Analysis → Proposal"]$r$::jsonb, $r$["Problem → Analysis → Proposal"]$r$::jsonb, $r$正確答案：(D)Problem → Analysis → Proposal。$r$, $r${"paperNumber": 71, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "69-71"}$r$::jsonb, $r$beb6c2972bb8ac35df062fd2cf9676cf2fe58e00e063d3c21ef6a1f1ec878d87$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$beb6c2972bb8ac35df062fd2cf9676cf2fe58e00e063d3c21ef6a1f1ec878d87$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 72-74 題】
Bikes are convenient to use and fun to ride, but unfortunately, they tend to be targets for thieves. In fact, millions of bicycles are stolen each year, despite the fact that people secure them with locks. This is because conventional locks can be opened by thieves who are very determined, especially if they use specialized tools.

To deter bike theft, one lock manufacturer has come up with a unique approach. Their product, which they call SKUNKLOCK, deters criminals from stealing by releasing a chemical that might cause them to vomit while trying to commit their crime. The noxious chemical is released only if the thief manages to break the bike lock. At that point, the pressurized gas inside the lock is sent out, which causes the criminal to feel a strong sensation of nausea. The manufacturers of SKUNKLOCK believe this will discourage a thief and lower the chances that a person's bike will be stolen. Meanwhile, the U-lock part of the SKUNKLOCK is made of very tough carbon steel, allowing it to withstand any attempt to break it by using direct force.

There are a few possible concerns about using this lock, which takes a very proactive approach to stopping bike theft. Some might worry about the safety of the awful-smelling chemical that is used in the SKUNKLOCK. However, the gas is certainly not lethal, and the manufacturer says it will not cause anyone permanent harm. Furthermore, since the chemical is sealed securely inside a hollow space in the lock, it can't be accidentally released unless someone uses an angle grinder to cut through the lock. But what about the bicycle after the chemical is released? Won't it smell terrible? Fortunately, the manufacturer offers an antidote that can apparently get rid of the foul smell. Keeping that in mind, perhaps the SKUNKLOCK is what people who want to avoid having their bikes stolen really need. (12/16)

What is the author's perspective on conventional locks?$r$, $r$["Conventional locks are the best solution for preventing bike theft.", "Conventional locks are completely useless for bike security and shouldn't be used at all.", "Conventional locks are more reliable than new security technologies like the SKUNKLOCK.", "Conventional locks tend to be ineffective, as skilled thieves can break them using specialized tools."]$r$::jsonb, $r$["Conventional locks tend to be ineffective, as skilled thieves can break them using specialized tools."]$r$::jsonb, $r$正確答案：(D)Conventional locks tend to be ineffective, as skilled thieves can break them using specialized tools.。$r$, $r${"paperNumber": 72, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "72-74"}$r$::jsonb, $r$fb5bd48b11389c2531f9dca8cbb9e5a45d04d4ec4a8f55af5cc42957f99c3ccc$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fb5bd48b11389c2531f9dca8cbb9e5a45d04d4ec4a8f55af5cc42957f99c3ccc$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 72-74 題】
Bikes are convenient to use and fun to ride, but unfortunately, they tend to be targets for thieves. In fact, millions of bicycles are stolen each year, despite the fact that people secure them with locks. This is because conventional locks can be opened by thieves who are very determined, especially if they use specialized tools.

To deter bike theft, one lock manufacturer has come up with a unique approach. Their product, which they call SKUNKLOCK, deters criminals from stealing by releasing a chemical that might cause them to vomit while trying to commit their crime. The noxious chemical is released only if the thief manages to break the bike lock. At that point, the pressurized gas inside the lock is sent out, which causes the criminal to feel a strong sensation of nausea. The manufacturers of SKUNKLOCK believe this will discourage a thief and lower the chances that a person's bike will be stolen. Meanwhile, the U-lock part of the SKUNKLOCK is made of very tough carbon steel, allowing it to withstand any attempt to break it by using direct force.

There are a few possible concerns about using this lock, which takes a very proactive approach to stopping bike theft. Some might worry about the safety of the awful-smelling chemical that is used in the SKUNKLOCK. However, the gas is certainly not lethal, and the manufacturer says it will not cause anyone permanent harm. Furthermore, since the chemical is sealed securely inside a hollow space in the lock, it can't be accidentally released unless someone uses an angle grinder to cut through the lock. But what about the bicycle after the chemical is released? Won't it smell terrible? Fortunately, the manufacturer offers an antidote that can apparently get rid of the foul smell. Keeping that in mind, perhaps the SKUNKLOCK is what people who want to avoid having their bikes stolen really need. (12/16)

Which of the following statements is true about the SKUNKLOCK?$r$, $r$["The chemical inside the lock is released accidentally if the lock is shaken.", "It emits a chemical that induces nausea when the lock is broken.", "The lock can be easily broken using conventional tools.", "It contains a lethal gas that can harm thieves."]$r$::jsonb, $r$["It emits a chemical that induces nausea when the lock is broken."]$r$::jsonb, $r$正確答案：(B)It emits a chemical that induces nausea when the lock is broken.。$r$, $r${"paperNumber": 73, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "72-74"}$r$::jsonb, $r$845d3a05a1204bcfadf4cc77d9eeaf3d421a000f9dd59ff7ca221e0594fcca4f$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$845d3a05a1204bcfadf4cc77d9eeaf3d421a000f9dd59ff7ca221e0594fcca4f$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 72-74 題】
Bikes are convenient to use and fun to ride, but unfortunately, they tend to be targets for thieves. In fact, millions of bicycles are stolen each year, despite the fact that people secure them with locks. This is because conventional locks can be opened by thieves who are very determined, especially if they use specialized tools.

To deter bike theft, one lock manufacturer has come up with a unique approach. Their product, which they call SKUNKLOCK, deters criminals from stealing by releasing a chemical that might cause them to vomit while trying to commit their crime. The noxious chemical is released only if the thief manages to break the bike lock. At that point, the pressurized gas inside the lock is sent out, which causes the criminal to feel a strong sensation of nausea. The manufacturers of SKUNKLOCK believe this will discourage a thief and lower the chances that a person's bike will be stolen. Meanwhile, the U-lock part of the SKUNKLOCK is made of very tough carbon steel, allowing it to withstand any attempt to break it by using direct force.

There are a few possible concerns about using this lock, which takes a very proactive approach to stopping bike theft. Some might worry about the safety of the awful-smelling chemical that is used in the SKUNKLOCK. However, the gas is certainly not lethal, and the manufacturer says it will not cause anyone permanent harm. Furthermore, since the chemical is sealed securely inside a hollow space in the lock, it can't be accidentally released unless someone uses an angle grinder to cut through the lock. But what about the bicycle after the chemical is released? Won't it smell terrible? Fortunately, the manufacturer offers an antidote that can apparently get rid of the foul smell. Keeping that in mind, perhaps the SKUNKLOCK is what people who want to avoid having their bikes stolen really need. (12/16)

Which of the following images is closest to the SKUNKLOCK described in the passage?$r$, $r$["A", "B", "C", "D"]$r$::jsonb, $r$["C"]$r$::jsonb, $r$正確答案：(C)C。$r$, $r${"paperNumber": 74, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "72-74", "images": [{"src": "/english-venice-q74-locks.png", "alt": "第 74 題圖：四種自行車鎖 (A) 五邊形摺疊鎖 (B) 鋼纜鎖 (C) U 型鎖 (D) M 形摺疊鎖"}]}$r$::jsonb, $r$928c795d43a26a0d5ce551782de296badc2d1f95c1d7000495e606d2e824b18a$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$928c795d43a26a0d5ce551782de296badc2d1f95c1d7000495e606d2e824b18a$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 75-77 題】
The human mind is significantly influenced by both internal and external processes. One of these is repetition, which leads to the well-known phenomenon of déjà vu. This is when new experiences feel strangely familiar. It can be quite unsettling at times.

Another equally intriguing phenomenon is jamais vu (French for "never seen"). Jamais vu occurs when familiar stimuli suddenly seem alien. The focus has recently shifted to research on this less well-known process. A pioneering study that earned an Ig Nobel Prize for Literature explored the exact mechanisms behind it. Researchers discovered that repetitive actions, such as repeatedly writing the same word, can trigger the peculiar experience to take place. Participants in the study reported experiencing a sense of strangeness, with the word they wrote consequently losing its meaning after about 33 repetitions. Even more notable is the fact that approximately 70% of participants encountered such disorientating feelings.

Jamais vu is thought to function as a cognitive reset mechanism by disrupting overly automatic or repetitive tasks. By doing so, cognitive flexibility is restored. Further data from the study suggests that jamais vu may be linked to a process known as satiation, in which repeated exposure to a stimulus diminishes its significance. Furthermore, jamais vu may even have connections to obsessive-compulsive disorder, where compulsive behaviors like repeatedly checking objects, can evoke similar feelings of unreality.

While less frequent and often more confusing than déjà vu, jamais vu also provides a profound understanding of how the human mind works. Clarification of its nature contributes to the understanding of cognitive processes and their broader implications for human beings. It's hoped by researchers that their findings will inspire additional exploration into this enigmatic mental experience. The potential for shedding light on both typical cognitive functions and clinical conditions certainly exists. (12/30)

According to the passage, what is the distinct feature of “déjà vu” and “jamais vu”?$r$, $r$["Déjà vu triggers repetitive behaviors, whereas jamais vu results in automatic actions.", "Déjà vu interferes with cognitive functions, while jamais vu improves memory retention.", "Déjà vu is associated with obsessive-compulsive tendencies, while jamais vu stems from cognitive flexibility.", "Déjà vu creates a sense of familiarity with unknown situations, while jamais vu gives an unfamiliar feeling to known situations."]$r$::jsonb, $r$["Déjà vu creates a sense of familiarity with unknown situations, while jamais vu gives an unfamiliar feeling to known situations."]$r$::jsonb, $r$正確答案：(D)Déjà vu creates a sense of familiarity with unknown situations, while jamais vu gives an unfamiliar feeling to known situations.。$r$, $r${"paperNumber": 75, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "75-77"}$r$::jsonb, $r$62cfb8b7dee45ddb235d3e7d84c0410d9224aac8bafc0856fc12c6ddb0057b23$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$62cfb8b7dee45ddb235d3e7d84c0410d9224aac8bafc0856fc12c6ddb0057b23$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 75-77 題】
The human mind is significantly influenced by both internal and external processes. One of these is repetition, which leads to the well-known phenomenon of déjà vu. This is when new experiences feel strangely familiar. It can be quite unsettling at times.

Another equally intriguing phenomenon is jamais vu (French for "never seen"). Jamais vu occurs when familiar stimuli suddenly seem alien. The focus has recently shifted to research on this less well-known process. A pioneering study that earned an Ig Nobel Prize for Literature explored the exact mechanisms behind it. Researchers discovered that repetitive actions, such as repeatedly writing the same word, can trigger the peculiar experience to take place. Participants in the study reported experiencing a sense of strangeness, with the word they wrote consequently losing its meaning after about 33 repetitions. Even more notable is the fact that approximately 70% of participants encountered such disorientating feelings.

Jamais vu is thought to function as a cognitive reset mechanism by disrupting overly automatic or repetitive tasks. By doing so, cognitive flexibility is restored. Further data from the study suggests that jamais vu may be linked to a process known as satiation, in which repeated exposure to a stimulus diminishes its significance. Furthermore, jamais vu may even have connections to obsessive-compulsive disorder, where compulsive behaviors like repeatedly checking objects, can evoke similar feelings of unreality.

While less frequent and often more confusing than déjà vu, jamais vu also provides a profound understanding of how the human mind works. Clarification of its nature contributes to the understanding of cognitive processes and their broader implications for human beings. It's hoped by researchers that their findings will inspire additional exploration into this enigmatic mental experience. The potential for shedding light on both typical cognitive functions and clinical conditions certainly exists. (12/30)

Which of the following dialogues is an example of “jamais vu”?$r$, $r$["Ted: I walked into that store, and it felt like I had been there before.\nSam: Sounds like déjà vu.", "Ted: I've written the word “apple” so many times that it doesn't even look like a word anymore.\nSam: Yeah, that's strange! It's like it lost its meaning.", "Ted: I saw an old photo and recognized someone I've never met.\nSam: How bizarre!", "Ted: I had a dream about this exact situation last night.\nSam: That's such a weird coincidence!"]$r$::jsonb, $r$["Ted: I've written the word “apple” so many times that it doesn't even look like a word anymore.\nSam: Yeah, that's strange! It's like it lost its meaning."]$r$::jsonb, $r$正確答案：(B)Ted: I've written the word “apple” so many times that it doesn't even look like a word anymore.
Sam: Yeah, that's strange! It's like it lost its meaning.。$r$, $r${"paperNumber": 76, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "75-77"}$r$::jsonb, $r$66f3b95f012ef3550c77a8c834fc6f4bf99cd26a2f1727b8376e08e734c9ff58$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$66f3b95f012ef3550c77a8c834fc6f4bf99cd26a2f1727b8376e08e734c9ff58$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 75-77 題】
The human mind is significantly influenced by both internal and external processes. One of these is repetition, which leads to the well-known phenomenon of déjà vu. This is when new experiences feel strangely familiar. It can be quite unsettling at times.

Another equally intriguing phenomenon is jamais vu (French for "never seen"). Jamais vu occurs when familiar stimuli suddenly seem alien. The focus has recently shifted to research on this less well-known process. A pioneering study that earned an Ig Nobel Prize for Literature explored the exact mechanisms behind it. Researchers discovered that repetitive actions, such as repeatedly writing the same word, can trigger the peculiar experience to take place. Participants in the study reported experiencing a sense of strangeness, with the word they wrote consequently losing its meaning after about 33 repetitions. Even more notable is the fact that approximately 70% of participants encountered such disorientating feelings.

Jamais vu is thought to function as a cognitive reset mechanism by disrupting overly automatic or repetitive tasks. By doing so, cognitive flexibility is restored. Further data from the study suggests that jamais vu may be linked to a process known as satiation, in which repeated exposure to a stimulus diminishes its significance. Furthermore, jamais vu may even have connections to obsessive-compulsive disorder, where compulsive behaviors like repeatedly checking objects, can evoke similar feelings of unreality.

While less frequent and often more confusing than déjà vu, jamais vu also provides a profound understanding of how the human mind works. Clarification of its nature contributes to the understanding of cognitive processes and their broader implications for human beings. It's hoped by researchers that their findings will inspire additional exploration into this enigmatic mental experience. The potential for shedding light on both typical cognitive functions and clinical conditions certainly exists. (12/30)

What does “shed light on” in the last paragraph mean?$r$, $r$["Simplify something without providing details.", "Hide or obscure something.", "Create confusion about something.", "Clarify or explain something."]$r$::jsonb, $r$["Clarify or explain something."]$r$::jsonb, $r$正確答案：(D)Clarify or explain something.。$r$, $r${"paperNumber": 77, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "75-77"}$r$::jsonb, $r$4b303536e85b6416a500e66e534bb7b9b3a364e4611a32f0a921ea139fa318aa$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4b303536e85b6416a500e66e534bb7b9b3a364e4611a32f0a921ea139fa318aa$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$Lungteng B5 L5-L6、IVY Nov. Dec.、學測單字 105-107$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 78-80 題】
Highlights: The Most Important Future Statistics
A. The artificial intelligence market in the healthcare industry is projected to reach $39.99 billion by 2026.
B. By 2030, global health spending is projected to reach $18.3 trillion.
C. In 2020, there were 3.6 million electric vehicles on the road, and the number of electric cars is projected to increase to 145 million by 2030.
D. By 2030, VR technology could generate annual revenue of $160 billion.
E. It is predicted that by 2030, agriculture drones will be able to generate $2.7 billion in revenue.
AB. By 2024, the total revenue of the wearable technology market is expected to reach $54 billion.
AC. The global 3D printing market is projected to reach $34.8 billion by 2024.
AD. By 2040, 95% of all purchases will be made through ecommerce.
AE. By 2025, the global robotics market is predicted to reach $215.0 billion.

Which one of the above statements is about a trend instead of direct profits of businesses in the future?$r$, $r$["The artificial intelligence market in the healthcare industry is projected to reach $39.99 billion by 2026.", "By 2024, the total revenue of the wearable technology market is expected to reach $54 billion.", "The global 3D printing market is projected to reach $34.8 billion by 2024.", "By 2040, 95% of all purchases will be made through ecommerce.", "By 2025, the global robotics market is predicted to reach $215.0 billion.", "By 2030, global health spending is projected to reach $18.3 trillion.", "In 2020, there were 3.6 million electric vehicles on the road, and the number of electric cars is projected to increase to 145 million by 2030.", "By 2030, VR technology could generate annual revenue of $160 billion.", "It is predicted that by 2030, agriculture drones will be able to generate $2.7 billion in revenue."]$r$::jsonb, $r$["By 2040, 95% of all purchases will be made through ecommerce."]$r$::jsonb, $r$正確答案：(AD)By 2040, 95% of all purchases will be made through ecommerce.。$r$, $r${"paperNumber": 78, "paper": "明倫高中 113 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-113-1", "group": "78-80"}$r$::jsonb, $r$1ca6256b1f73f65f3b7e27d3db0aaa9317b20c49c1ea05f46e843154860db887$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1ca6256b1f73f65f3b7e27d3db0aaa9317b20c49c1ea05f46e843154860db887$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a1b00e738b7fb2f1dc9b0a6f65a2d8636e1031eeed6b5509325fbf1277565e77$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d391ffac4bd5ab638b7ab176c3878581c3169d2308a2dcdaa00ad2e98dad845f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9ae55bd0a4b055634271d7a2cd076a83f5745636cc3b7e56b236523de8c4c1c1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$532796a99d996d65bd505f6dcfac67389556af3d12aeef375aef15def0b2daed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$668ac8b97bda4fe603f8ee5c86937481ed8646e5916f12eae634683131953d92$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$426e4d1cf811cda938f846cebf79144fa611aad95bd6ac93148ebf3674d582f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$559a4fc48379aa2fca10e16d9b14e27ff9c4446baca658f5d2c9610cfad76e23$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$adafe252698f877b468b8e83b0aa5d556d23c10a10af3df5f0a7056bcc2e9381$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b29f6520c331769cd6716ec36df045a94ee09330728c53b8d933c575c950bf54$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7c198f23df000a75468619a534d5eb9b11e71123aa37c8e452a1221b97ab0bf1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$900562e8f121a3e724be5f82fcb72f8d59b6460e8198bc27506a99b03683c84e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c8f670a2611a48eb23e70dc9bd2ddadcbb289292eb6d2530b57d05dfcf1577d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$be1f5afde8d9db16856f2702b78b91240da98368f9c9d51f9d89aa08ad3b5197$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e6e9de15a154ac013183ee425257cde9df883a3ac4f8f3187c89ebef6a58d7c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$48acc94d17713a3a3b983eb97251bb3e8ca0a3c59d6b62f6ecf84955ce1160a2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d2c5cb239afc04ba9c4a9881762968e9bbef78e7ebff76aa37ac7251acd2a11$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ad86d8eba0ee8a265a144c6f18d159e9dc1c00aafec0f3a67b45ec5c613cc689$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ebd58ba9f5f765e828646711ba2738962cf3d3ad7dba595bc1949b385e39690b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e8bf0820d4fcf12124df4bd30428106c9825cbd504703dbeca68c4fa436c878$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a20efd4ee73be2f25063a3cc5c6df39486eb670957cf116c61ae9f8f410bc0d8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$46f0c5d941c498c1cd72007e4a0d7a53ed9ad09633269cd329eddffc83ea761c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5cac57679c3eb7a3baca495c6c51401f0c9e17f654cf097056ffbcf328574197$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4a173a956cb63b061e5684faf1115db3516a374d8cad5ce2b6857c3ad643d083$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3541fc85568f018d2e395382461523f603312b76d14c0170bc07bc0353d6480f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f31e6547d13a8961f721249864d01311d3b7a6a1af1110214b5b90df679c5f71$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$68da125c9aaa9d36d0097219ea5cfe4fdd07bbce8d4653b045abeaba00f2309d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67d75261b36d3a425b996b210e8499cce26ae3305cd3edfbc9629a9eafb9da31$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d02b6fabe01bd9a6f0be0ed3192b5e3ca089a8d6ae58bc63d82de3146c8ab890$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7ab04742bfd9756d219bc511013559982c3643903bd5e3acab31a902e97ac70c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ed5db8754df903cf6d90c0338886585584f412cb55b512b52e28be522c091f5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$431c24da666e4e09ff227b4442c6cdd589b47f71d07006dbdee8dcbba5cdd833$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$398db2bcf0adf8f0db6163b3507ebe4671631239ffd026427ceb420503f568f3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$baa131d9f453b1d15c34d77ce416da505bbc4cd5efd3592d65028ad1f045e5a8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0464dcaa6c51fcd68f8d11bd6e3a1db57bc101ff28aa40c8b856e27893ad0f2e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$864e1e9f3142fd7ee54298619e0b962c1c4ff912d17c3ce1a2f351ca2856b4be$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$db7b03cf22866aff7ad32dd7aab56b1f0cfe8c60d7d3a60ead6e298408da738c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3451b843bef6afe52e306fbde51f2c97b59d8d6654121031241368bbf59259d3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1087a120225b333cbbbe6abb54d0816c62e836355b7567754c615989a4b8fc7b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d1ec06b094176c36efef584934b498c663676c8a26929bce5abe69ee2ea182a2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$682d0bd7f8c8acd8360841527ab1f4db2055a03fb0e2192b94a93e02b4167ccd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a3dd92ef536b6f5e23226ef9755705d019b9085eac8062a23bd1e88122f0428$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e67c63960bcf690e6821abb97935547d5f087e7eb1d43ca1944246fcdf65277$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf9baed180f04ac34bdffc01e6a1dd7b0c37860ef82415cffb8f37ad145923cd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67857ee75cbbe8cc504e12bea0f20a71b492a7a0e0f8b6e2999d8b002718e154$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8da5ca34510be5030e3bfd5af054b236335e226fedf664081ab72c76e8fb57e5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e9261b27854b43f5e8770f73058e5aebcdd0cd29566e020b3bcdc2735b67face$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$24583788c64f739e592b7c7281eb00471d9883acb9473cbdd2140bdef1a8663b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5eb5e70307a88acf39d3af421a4b34c2cdad5bef5f8930a090fe12ab53e72fdf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$89d0817658f4e1971350d7c835f9a345ff7763b88103ff08f1e59e91740561be$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$77a80a3a4b7334ed5fa673aead4a3c4a6f27df72bfd8237f229745124d1561dd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2890b43277b1648e0b3dbcb443a2b10ad199dc0ea874d0742b77b439a2582cb8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c721a2d1ba6c25849445c15d006cfa3754753659fc153044b8f98a9aac636014$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4de954db83d018736f516fe5497dc359337819caf5aad5256f705bd4c5f7e7d1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8e051b1f2134fb970b4072655434a0f8ef4dd5e1c89e11e96f1344d7b695433c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a56804d9a49a97a2b5bf98358c9873cb5951eda750ac1a3eff162cb1b200602$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4142d275068441e683dcedda7e16f089dddab4d723c00b6d806357c8687c1632$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4971ee462cdfede2fec1eee55e26f0d66d6e865b7300bcf25ad9591f0b946fa6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4913996cf293a2e9f3eae889ad3dec288194f9c17dfc42e96555c4e7fd86ed7a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c8c47b3a8c636f24fc2a0644654e6c9cf3ec9798c1bbdc7a2f66a8b19037df0a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dfdfc0784f049c67d207e59bf6e6e744681ea15190cae6b6418d6666eac82abb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$820929e5cad9122e4b6c649fd6e24495214c8b1344e984d7743debc356f80009$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4dd8ea8c656d098802bb060a307407bdf846b3487c121ef77ea366c946be6492$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e3678e8ade118e21e0e930ceb7811fd8122d64167cd491b9bcc43331f721fcb8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b9456267ab25b94301d35c51f02c5979f97372deb695914fea81b98976c13fe0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$38bcf82b66d144c5eb1f5a80c3361343d2cff2e2678f573017a3da0b8bb4072b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$169446df7c1e66c261334b4d0e40c1089b85405174c5cd8955b4331a683dd207$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$132832f8ff4c1b0f018817ac57b6fa131e9c84ddd8369a0b8ac65528bedd4aad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$923f294fcb69d22a6cbb3c7bb79e419ceb2b238e0b3815eaf968a8066aededec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$645d6fad6914a3e71bf85012ae04e47a6195c6377e2025303a75b8761b7e08dd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ae2b43d55a30e3615d41b5f3113324b4b6a7420fca105282d748bb68536878b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$beb6c2972bb8ac35df062fd2cf9676cf2fe58e00e063d3c21ef6a1f1ec878d87$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fb5bd48b11389c2531f9dca8cbb9e5a45d04d4ec4a8f55af5cc42957f99c3ccc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$845d3a05a1204bcfadf4cc77d9eeaf3d421a000f9dd59ff7ca221e0594fcca4f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$928c795d43a26a0d5ce551782de296badc2d1f95c1d7000495e606d2e824b18a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$62cfb8b7dee45ddb235d3e7d84c0410d9224aac8bafc0856fc12c6ddb0057b23$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$66f3b95f012ef3550c77a8c834fc6f4bf99cd26a2f1727b8376e08e734c9ff58$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4b303536e85b6416a500e66e534bb7b9b3a364e4611a32f0a921ea139fa318aa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdf4dc4d-68b4-4962-87db-1b4470663fe7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:02e9a026-c753-4d38-98dd-ecb50034cea8", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1ca6256b1f73f65f3b7e27d3db0aaa9317b20c49c1ea05f46e843154860db887$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a1b00e738b7fb2f1dc9b0a6f65a2d8636e1031eeed6b5509325fbf1277565e77$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d391ffac4bd5ab638b7ab176c3878581c3169d2308a2dcdaa00ad2e98dad845f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9ae55bd0a4b055634271d7a2cd076a83f5745636cc3b7e56b236523de8c4c1c1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$532796a99d996d65bd505f6dcfac67389556af3d12aeef375aef15def0b2daed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$668ac8b97bda4fe603f8ee5c86937481ed8646e5916f12eae634683131953d92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$426e4d1cf811cda938f846cebf79144fa611aad95bd6ac93148ebf3674d582f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$559a4fc48379aa2fca10e16d9b14e27ff9c4446baca658f5d2c9610cfad76e23$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$adafe252698f877b468b8e83b0aa5d556d23c10a10af3df5f0a7056bcc2e9381$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b29f6520c331769cd6716ec36df045a94ee09330728c53b8d933c575c950bf54$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7c198f23df000a75468619a534d5eb9b11e71123aa37c8e452a1221b97ab0bf1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$900562e8f121a3e724be5f82fcb72f8d59b6460e8198bc27506a99b03683c84e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c8f670a2611a48eb23e70dc9bd2ddadcbb289292eb6d2530b57d05dfcf1577d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$be1f5afde8d9db16856f2702b78b91240da98368f9c9d51f9d89aa08ad3b5197$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e6e9de15a154ac013183ee425257cde9df883a3ac4f8f3187c89ebef6a58d7c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$48acc94d17713a3a3b983eb97251bb3e8ca0a3c59d6b62f6ecf84955ce1160a2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d2c5cb239afc04ba9c4a9881762968e9bbef78e7ebff76aa37ac7251acd2a11$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ad86d8eba0ee8a265a144c6f18d159e9dc1c00aafec0f3a67b45ec5c613cc689$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ebd58ba9f5f765e828646711ba2738962cf3d3ad7dba595bc1949b385e39690b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e8bf0820d4fcf12124df4bd30428106c9825cbd504703dbeca68c4fa436c878$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a20efd4ee73be2f25063a3cc5c6df39486eb670957cf116c61ae9f8f410bc0d8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$46f0c5d941c498c1cd72007e4a0d7a53ed9ad09633269cd329eddffc83ea761c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5cac57679c3eb7a3baca495c6c51401f0c9e17f654cf097056ffbcf328574197$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4a173a956cb63b061e5684faf1115db3516a374d8cad5ce2b6857c3ad643d083$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3541fc85568f018d2e395382461523f603312b76d14c0170bc07bc0353d6480f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f31e6547d13a8961f721249864d01311d3b7a6a1af1110214b5b90df679c5f71$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$68da125c9aaa9d36d0097219ea5cfe4fdd07bbce8d4653b045abeaba00f2309d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67d75261b36d3a425b996b210e8499cce26ae3305cd3edfbc9629a9eafb9da31$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d02b6fabe01bd9a6f0be0ed3192b5e3ca089a8d6ae58bc63d82de3146c8ab890$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7ab04742bfd9756d219bc511013559982c3643903bd5e3acab31a902e97ac70c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ed5db8754df903cf6d90c0338886585584f412cb55b512b52e28be522c091f5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$431c24da666e4e09ff227b4442c6cdd589b47f71d07006dbdee8dcbba5cdd833$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$398db2bcf0adf8f0db6163b3507ebe4671631239ffd026427ceb420503f568f3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$baa131d9f453b1d15c34d77ce416da505bbc4cd5efd3592d65028ad1f045e5a8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0464dcaa6c51fcd68f8d11bd6e3a1db57bc101ff28aa40c8b856e27893ad0f2e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$864e1e9f3142fd7ee54298619e0b962c1c4ff912d17c3ce1a2f351ca2856b4be$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$db7b03cf22866aff7ad32dd7aab56b1f0cfe8c60d7d3a60ead6e298408da738c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3451b843bef6afe52e306fbde51f2c97b59d8d6654121031241368bbf59259d3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1087a120225b333cbbbe6abb54d0816c62e836355b7567754c615989a4b8fc7b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d1ec06b094176c36efef584934b498c663676c8a26929bce5abe69ee2ea182a2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$682d0bd7f8c8acd8360841527ab1f4db2055a03fb0e2192b94a93e02b4167ccd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a3dd92ef536b6f5e23226ef9755705d019b9085eac8062a23bd1e88122f0428$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e67c63960bcf690e6821abb97935547d5f087e7eb1d43ca1944246fcdf65277$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf9baed180f04ac34bdffc01e6a1dd7b0c37860ef82415cffb8f37ad145923cd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67857ee75cbbe8cc504e12bea0f20a71b492a7a0e0f8b6e2999d8b002718e154$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8da5ca34510be5030e3bfd5af054b236335e226fedf664081ab72c76e8fb57e5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e9261b27854b43f5e8770f73058e5aebcdd0cd29566e020b3bcdc2735b67face$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$24583788c64f739e592b7c7281eb00471d9883acb9473cbdd2140bdef1a8663b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5eb5e70307a88acf39d3af421a4b34c2cdad5bef5f8930a090fe12ab53e72fdf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$89d0817658f4e1971350d7c835f9a345ff7763b88103ff08f1e59e91740561be$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$77a80a3a4b7334ed5fa673aead4a3c4a6f27df72bfd8237f229745124d1561dd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2890b43277b1648e0b3dbcb443a2b10ad199dc0ea874d0742b77b439a2582cb8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c721a2d1ba6c25849445c15d006cfa3754753659fc153044b8f98a9aac636014$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4de954db83d018736f516fe5497dc359337819caf5aad5256f705bd4c5f7e7d1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8e051b1f2134fb970b4072655434a0f8ef4dd5e1c89e11e96f1344d7b695433c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a56804d9a49a97a2b5bf98358c9873cb5951eda750ac1a3eff162cb1b200602$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4142d275068441e683dcedda7e16f089dddab4d723c00b6d806357c8687c1632$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4971ee462cdfede2fec1eee55e26f0d66d6e865b7300bcf25ad9591f0b946fa6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4913996cf293a2e9f3eae889ad3dec288194f9c17dfc42e96555c4e7fd86ed7a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c8c47b3a8c636f24fc2a0644654e6c9cf3ec9798c1bbdc7a2f66a8b19037df0a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dfdfc0784f049c67d207e59bf6e6e744681ea15190cae6b6418d6666eac82abb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$820929e5cad9122e4b6c649fd6e24495214c8b1344e984d7743debc356f80009$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4dd8ea8c656d098802bb060a307407bdf846b3487c121ef77ea366c946be6492$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e3678e8ade118e21e0e930ceb7811fd8122d64167cd491b9bcc43331f721fcb8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b9456267ab25b94301d35c51f02c5979f97372deb695914fea81b98976c13fe0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$38bcf82b66d144c5eb1f5a80c3361343d2cff2e2678f573017a3da0b8bb4072b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$169446df7c1e66c261334b4d0e40c1089b85405174c5cd8955b4331a683dd207$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$132832f8ff4c1b0f018817ac57b6fa131e9c84ddd8369a0b8ac65528bedd4aad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 68, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$923f294fcb69d22a6cbb3c7bb79e419ceb2b238e0b3815eaf968a8066aededec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 69, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$645d6fad6914a3e71bf85012ae04e47a6195c6377e2025303a75b8761b7e08dd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 70, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ae2b43d55a30e3615d41b5f3113324b4b6a7420fca105282d748bb68536878b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 71, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$beb6c2972bb8ac35df062fd2cf9676cf2fe58e00e063d3c21ef6a1f1ec878d87$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 72, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fb5bd48b11389c2531f9dca8cbb9e5a45d04d4ec4a8f55af5cc42957f99c3ccc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 73, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$845d3a05a1204bcfadf4cc77d9eeaf3d421a000f9dd59ff7ca221e0594fcca4f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 74, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$928c795d43a26a0d5ce551782de296badc2d1f95c1d7000495e606d2e824b18a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 75, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$62cfb8b7dee45ddb235d3e7d84c0410d9224aac8bafc0856fc12c6ddb0057b23$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 76, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$66f3b95f012ef3550c77a8c834fc6f4bf99cd26a2f1727b8376e08e734c9ff58$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 77, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4b303536e85b6416a500e66e534bb7b9b3a364e4611a32f0a921ea139fa318aa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 78, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1ca6256b1f73f65f3b7e27d3db0aaa9317b20c49c1ea05f46e843154860db887$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
