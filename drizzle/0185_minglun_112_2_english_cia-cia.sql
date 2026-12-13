-- 明倫高中 112-2 第二次期中考 英文（高二，112 學年度第 2 學期，二段）：
-- 45 single-choice + 41 fill + 0 multiple + 1 translation questions.
-- Source: Wei's own paper (臺北市立明倫高級中學 112學年度 第2學期 第二次期中考
-- 2年級 英文科試題卷，適用班級 201-215；範圍：B4 L4-6、R2；雜誌 All+ 3號 U14/
-- 4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15；【共 5 頁】+ 空白 1 頁 +
-- 標準答案表 1 頁 + 空白 1 頁 + 答案卷 KEY 1 頁 + 空白 1 頁 = 10 頁 PDF）。題目、
-- 選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目。
--
-- GRADE / TITLE: formal_scope.grade = 2; TITLE: hub name is "高二 下學期 第二次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」).
-- The most prominent topic is the Cia-Cia language mixed section (Q62-66, with the
-- two Hangul tables); the SQL slug is cia-cia. School/year/scope live only in this
-- header comment and in question source_label / chapter fields; the public hub shows
-- only the title.
-- formal_scope.grade = 2 and question_banks.grade = "2".
--
-- SEMESTER: semester 2 = 2 (formal_scope.semester = 2, jsonb). Recorded also in
-- transcription.md and the JSON "semester" fields ("下學期").
-- 段：第二次期中考 = 二段 (recorded in transcription.md and this header).
--
-- POINTS: Q1-35 1 pt each; Q36-55 文意選填 1 pt each (incl. Q39/Q54 送分, 1 pt
-- each, always awarded — see below); Q56-59 篇章結構 2 pts each (section 8% /
-- 4 questions); Q60-61 閱讀測驗 2 pts each (section 4% / 2 questions); Q62-65
-- 混合題 2 pts each + Q66 Hangul 2 pts (section 10%: 8% + 2%); Q67-77 文意字彙
-- 1 pt each (section 11% / 11 items); Q78-86 Part A 引導式翻譯 1 pt each
-- (section 9% / 9 sub-blanks); Q87 Part B 整句式翻譯 0 pts auto (maxPoints 4).
-- The 2-pt assignments follow the printed section % divided evenly (the paper
-- assigns no per-question % in sections IV-VI); flagged below. target_score = 97.
-- timeLimitSeconds = 87 * 60 = 5220.
-- Q66 accepts two Hangul forms (은도께 / ㅇㅡㄴㄷㅗㄲㅔ — the key allows both);
-- Q78 (Part A item a) has TWO blanks for one answer phrase "his wings"
-- ("spread __________ a __________"), split 0.5/0.5; Q83 accepts "Potential as"
-- or "Potential though" (key: "Potential as/though").
--
-- NUMBERING: the paper numbers VII 文意字彙 afresh (1-11) and VIII 翻譯 afresh
-- (Part A 1-9, Part B 1). Online they are Q67-77 and Q78-87 so the bank stays
-- Q1-Q87 continuous. The paper's own numbers are recorded per question as
-- paperLabel in transcribed-q71-87.json, in answers.json (numbering_note), and
-- in transcription.md.
--
-- TARGET_SCORE: 97 (auto-scored only; Part B translation excluded). TIME LIMIT: 5220s
-- (87 questions x 60s). HUB_ID/BANK_ID are fresh uuid4s generated at build time;
-- the SQL is idempotent: hub/bank/question INSERTs use WHERE NOT EXISTS on the
-- fingerprint/scope, memberships ON CONFLICT DO NOTHING.
--
-- BANK createdBy: (SELECT id FROM users WHERE role = 'owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-10):
--   I. 文意字彙 10%: Q1-10: 10.
--   II. 克漏字 25%: Q11-35: 25 (11-18 dabbawalas 8, 19-25 flying fish 7,
--   26-35 Zhuzihu 10).
--   III. 文意選填 20%: Q36-55: 20 (36-40 vinyl 5, 41-45 social media 5,
--   46-50 frigate birds 5, 51-55 Green Man 5) — INCLUDED as type "fill", 1 blank
--   each, 1 pt each, with metadata.wordBank from the printed banks.
--   IV. 篇章結構 8%: Q56-59 tiramisu: 4 (shared options A-D, 2 pts each).
--   V. 閱讀測驗 4%: Q60-61 Göbekli Tepe / Stonehenge: 2 (2 pts each).
--   VI. 混合題 10%: Q62-66 Cia-Cia: 5 (Q62-65 single 2 pts each; Q66 Hangul
--   fill 2 pts — "寫出全對的答案 才給分"). The two Hangul tables (Table 1
--   phonetic alphabet, Table 2 word list) are transcribed as text in the Q62-66
--   group passage AND cropped to cia-cia-tables.png in this work dir for Wei to
--   upload to public/ (Q65-66 cannot be answered without them).
--   VII. 文意字彙 11%: 11 spelling items (paper numbers 1-11) — INCLUDED as type
--   "fill" (fill-spelling), 1 pt each, letter hints in metadata.blanks[i].hint.
--   VIII. 翻譯 Part A 引導式翻譯 9%: 9 sub-blanks (paper letters a-i) — INCLUDED
--   as type "fill" (fill-word), 1 pt each, English sentence + Chinese prompt in
--   the stem; Part B 整句式翻譯 3%: 1 item — INCLUDED as type "translation",
--   0 pts, maxPoints 4, referenceAnswer from the key ("/" segment marks joined
--   into one sentence).
-- TOTAL in this SQL: 87 questions (45 single + 41 fill + 0 multiple +
-- 1 translation), 1 hub, 1 bank. TOTAL paper questions: 87 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: Q1-Q65 from PDF p.7 標準答案表 (臺北市立明倫高中
-- 112學年度 第2學期 第02次 期中考 2年級（英文）標準答案表); Q66, VII 1-11,
-- VIII a-i and Part B from PDF p.9 答案卷 KEY (高二第二次期中考 答案卷 KEY).
-- No answer guessed. Cross-check (this generator, fail-loud): every single-choice
-- answer letter exists in that question's options; every blank-filling answer code
-- exists in its group option bank; every spelling word matches its letter hint.
-- Semantic spot-checks pass: e.g. Q1 B (adopted), Q11 D (Traced back to), Q12 B
-- (illiterate), Q19 A (marks), Q26 D (was it called), Q36 B (comeback), Q38 C
-- (account), Q41 D (expose), Q46 E (apart), Q51 C (carved), Q56 B, Q57 C, Q58 D,
-- Q59 A, Q60 A, Q61 C, Q62 B, Q63 A, Q64 C, Q65 D, Q66 은도께, Q67 elaborate,
-- Q72 starvation, Q78 his wings, Q83 Potential as, Q87 reference answer.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q39 and Q54 are marked 送分 in the
-- key table (no letter) — stored as freePoint fills (metadata.freePoint: true,
-- 1 pt, always awarded; the scorer awards the point whatever the student answers).
-- The displayed answers D "deliberate" (Q39) and B "version" (Q54) are determined
-- from the bank + passage, NOT from the key — and each has one other arguable fit
-- (Q39 "delicate placement"; Q54 "a reminder of the Green Man"), which is very
-- likely why the paper gives them away. Wei: please confirm the displayed answers.
-- (2) The frigate-birds passage is labelled "(b)" a second time (the privacy
-- passage is also "(b)"); the Green Man passage is "(d)" — the frigate passage
-- should be "(c)". Kept as printed. (3) The key page calls Part B "XV.整句式翻譯"
-- while the question paper calls it "Part B 翻譯 (整句式)" — kept as printed in
-- each place. (4) Q15/Q16 print their numbers with single underscores ("_15_",
-- "_16_") while every other cloze blank uses double underscores — kept verbatim.
-- (5) Printed oddities kept verbatim: "an Indonesia Island" (Cia-Cia passage),
-- "the smallest units of speech that makes one word different" (subject-verb),
-- "In 2011, In some scholars' efforts" (Zhuzihu passage), "located on a modern-day
-- Turkey" (Stonehenge passage), "suffere s_____n" (VII item 6 — the 'd' of
-- "suffered" is missing in print; the blank is for "starvation"), "(adventurous)"
-- printed after VII item 4's sentence (the answer word itself is printed there).
-- (6) The Cia-Cia passage prints an IPA vowel glyph as a horizontal dash ("/—/")
-- and the glottal stop as "/°/" — transcribed as printed; almost certainly /ɯ/
-- (= Hangul ㅡ) and /ʔ/. The bracketed IPA in the vowel-equivalence lines and some
-- Table 1 glyphs are hard to resolve in the scan; the cropped table image is the
-- authoritative reference. (7) Q56-59/Q60-61/Q62-66 points (2 pts each) are derived
-- from the printed section % divided evenly, not a per-question print. (8) The
-- paper's Part A item a prints TWO blanks with "a" between them ("spread ______
-- a ______") for the one answer phrase "his wings" — stored as two 0.5-pt blanks.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$高二 下學期 第二次段考 專屬題庫$r$, $r$臺北市立明倫高級中學 112學年度 第2學期 第二次期中考 2年級 英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:645cb157-9d1a-4d3c-b542-e68b338658ec$r$, $r$exam$r$, $r${"examHubId": "645cb157-9d1a-4d3c-b542-e68b338658ec"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:645cb157-9d1a-4d3c-b542-e68b338658ec$r$);

-- Exam hub (published, any school, grade 2, second midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$645cb157-9d1a-4d3c-b542-e68b338658ec$r$::uuid, $r$高二 下學期 第二次段考$r$, $r$senior$r$, $r$$r$, 2, $r$第二次期中考$r$, 97, NULL, NULL, $r$published$r$, $r$高二 下學期 第二次段考：87 題（45 題單選題＋41 題填充題＋1 題翻譯），自動計分滿分 97 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "subject": "英文", "examNumber": "第二次期中考", "semester": 2, "chapters": ["B4 L4-6", "R2", "All+ 3號 U14", "All+ 4月號 Unit 3 6 8 9 13", "單字書 Level 4 Unit 12-15"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 5220}$r$::jsonb, $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$645cb157-9d1a-4d3c-b542-e68b338658ec$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Verdi opera Macbeth was ______ from Shakespeare's Macbeth and the plots of both are almost identical.$r$, $r$["adopted", "adapted", "adept", "adverse"]$r$::jsonb, $r$["adapted"]$r$::jsonb, $r$正確答案：(B)adapted。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$0e1daea425da88a0c499beadccbfc1db870af85cf587956573046484d5e8842a$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0e1daea425da88a0c499beadccbfc1db870af85cf587956573046484d5e8842a$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$But for the existence of this recording, we could ______ believe the French soprano Mado Robin could hit high B above high C.$r$, $r$["scarcely", "spontaneously", "suspiciously", "sarcastically"]$r$::jsonb, $r$["scarcely"]$r$::jsonb, $r$正確答案：(A)scarcely。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$25aed63a79d3d5eb664226c404bbb599007bc4609183c59cc1c288b37e4dc060$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$25aed63a79d3d5eb664226c404bbb599007bc4609183c59cc1c288b37e4dc060$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$If we want to get an eight-people table in that restaurant during dining time, we have to make a ______ for it.$r$, $r$["preservation", "conservation", "reservation", "deservation"]$r$::jsonb, $r$["reservation"]$r$::jsonb, $r$正確答案：(C)reservation。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$98ffcbaffe95a78f464ce550d63dea02e39aed5639d528869ca9ddb2708ef2b8$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$98ffcbaffe95a78f464ce550d63dea02e39aed5639d528869ca9ddb2708ef2b8$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Unicorns are ______ animals, never existing in our real life.$r$, $r$["imaginative", "ingenious", "magnetic", "imaginary"]$r$::jsonb, $r$["imaginary"]$r$::jsonb, $r$正確答案：(D)imaginary。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$76c7b90a5b000e1f80471ac2bb70c670f9940bf330d961126a911340f29a5b6f$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$76c7b90a5b000e1f80471ac2bb70c670f9940bf330d961126a911340f29a5b6f$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Grus grus, a sort of cranes, in Siberia will fly south by ______ when temperature starts to drop sharply in autumn.$r$, $r$["intention", "instinct", "instruction", "impulsion"]$r$::jsonb, $r$["instinct"]$r$::jsonb, $r$正確答案：(B)instinct。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$8837f9bee4f0a43499700a40514409ed9f83bf31d7d9ddd9597d8f811319e903$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8837f9bee4f0a43499700a40514409ed9f83bf31d7d9ddd9597d8f811319e903$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Last night the police caught illegal ______ working in this building site and they would be sent back soon.$r$, $r$["emigrants", "immigrants", "immortals", "instructors"]$r$::jsonb, $r$["immigrants"]$r$::jsonb, $r$正確答案：(B)immigrants。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$fcf3789ae5d2caf1666724be92e32f794c2ae49e4794c2298122cd80797e36af$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fcf3789ae5d2caf1666724be92e32f794c2ae49e4794c2298122cd80797e36af$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Health care-associated ______ is often one of the reasons why old patients died in the hospital.$r$, $r$["deficiency", "infinity", "infection", "insulation"]$r$::jsonb, $r$["infection"]$r$::jsonb, $r$正確答案：(C)infection。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6b8219b23719dc53fda11efe76b377a1febec05cf6373b63ffc657d3417b3747$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6b8219b23719dc53fda11efe76b377a1febec05cf6373b63ffc657d3417b3747$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It is ______ of you to take care of my old parents after they are discharged from hospital.$r$, $r$["thoughtful", "thoughtless", "practical", "reasonable"]$r$::jsonb, $r$["thoughtful"]$r$::jsonb, $r$正確答案：(A)thoughtful。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$d9095c55f708ccb8b8501680dd64ceeb0289b35d4f2df66876e3cd939a5a84dc$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d9095c55f708ccb8b8501680dd64ceeb0289b35d4f2df66876e3cd939a5a84dc$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It was reported that her policy was ______ empty words and it was impossible to enforce it.$r$, $r$["nothing less than", "nothing more than", "no less than", "not more than"]$r$::jsonb, $r$["nothing more than"]$r$::jsonb, $r$正確答案：(B)nothing more than。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$f402421f6778b724a7df9db46f8f8d3e6d4d24a70dd1e2edf0ad99d32dab85b9$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f402421f6778b724a7df9db46f8f8d3e6d4d24a70dd1e2edf0ad99d32dab85b9$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In all of her novels, she focused on the ______ of women in the Chinese old society and families.$r$, $r$["representation", "comprehension", "replacement", "contempt"]$r$::jsonb, $r$["representation"]$r$::jsonb, $r$正確答案：(A)representation。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$9f3241d7d097acfae037d90d4008e07046021f61176c7aeed25274fe87b5007c$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f3241d7d097acfae037d90d4008e07046021f61176c7aeed25274fe87b5007c$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

__11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there.$r$, $r$["Dated back to", "Having been dated back to", "Tracing back to", "Traced back to"]$r$::jsonb, $r$["Traced back to"]$r$::jsonb, $r$正確答案：(D)Traced back to。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$2fd09cab5539ea73dbee22b1b2a89bc3c65fb1d06b6b3b322be016fb83cbbf2d$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2fd09cab5539ea73dbee22b1b2a89bc3c65fb1d06b6b3b322be016fb83cbbf2d$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

Much to many people's surprise, a very large percentage of them is __12__.$r$, $r$["illustrative", "illiterate", "illuminative", "illusive"]$r$::jsonb, $r$["illiterate"]$r$::jsonb, $r$正確答案：(B)illiterate。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$137b3f25a7999b630bc9dc00a89b4078eec58d51c39672923808048c74d4fe1a$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$137b3f25a7999b630bc9dc00a89b4078eec58d51c39672923808048c74d4fe1a$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors?$r$, $r$["manage", "succeed", "contribute", "commit"]$r$::jsonb, $r$["manage"]$r$::jsonb, $r$正確答案：(A)manage。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$2fc5b578d4b4b7195027acc1db6c277bc3ebb84dd45b6ebae208fc1f0643e0f6$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2fc5b578d4b4b7195027acc1db6c277bc3ebb84dd45b6ebae208fc1f0643e0f6$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes.$r$, $r$["them", "those", "which", "whom"]$r$::jsonb, $r$["whom"]$r$::jsonb, $r$正確答案：(D)whom。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$0fd7582459754b033b813795b6b05ea8a628b0d3f48185c6b41270abed032c8c$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0fd7582459754b033b813795b6b05ea8a628b0d3f48185c6b41270abed032c8c$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time.$r$, $r$["doesn't do", "hadn't done", "didn't do", "hasn't done"]$r$::jsonb, $r$["didn't do"]$r$::jsonb, $r$正確答案：(C)didn't do。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$0c183eb74162ae4ddcfd82cd196005f0feaace2f35b29bf0a4ee512485a7b089$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0c183eb74162ae4ddcfd82cd196005f0feaace2f35b29bf0a4ee512485a7b089$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes.$r$, $r$["transmit", "board", "bestow", "deliver"]$r$::jsonb, $r$["board"]$r$::jsonb, $r$正確答案：(B)board。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$60686be89d1065ba35fed2853f845ae0c4f945df332924d56e75a2642a3c421e$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$60686be89d1065ba35fed2853f845ae0c4f945df332924d56e75a2642a3c421e$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go.$r$, $r$["to which", "which", "what", "in which"]$r$::jsonb, $r$["to which"]$r$::jsonb, $r$正確答案：(A)to which。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$2409132961d61fda2012bbcbaee95991589b77526d9b81e3ceba4ae96fee2334$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2409132961d61fda2012bbcbaee95991589b77526d9b81e3ceba4ae96fee2334$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
The scholars at Harvard Business School admire the high efficiency of the Nutan Mumbai Tiffin Box Suppliers Association, which employs a lot of employees, called "dabbawalas". The word "dabbawalas" means " one who carries a box," if translated into English. __11__ in the late 1800s, this service the corporation in Mumbai offered began with hiring a group of workers who delivered hot lunches from homes to people at work, This successful service grew from there. Much to many people's surprise, a very large percentage of them is __12__. But how do they __13__ to carry lunch boxes from people's homes to their offices almost without any errors? The key to its success is that geographical areas are divided wisely and at least 25 dabbawalas are hired in each area, many of __14__ are required to collect roughly 30 tiffin boxes. Each of them does his part well. If each of them _15_ a good job, many tiffin boxes would not be delivered to their owners on time. Thus, each of them should keep track of his work, including the dabbawalas who _16_ their trains and travel with lunchboxes. When these lunchboxes are moved out of trains, they will be divided depending on the buildings or more specific locations __17__ they must go. In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.

In this case, the scholars at Harvard Business school feel surprised that the corporation achieves such a high level of efficiency through __18__ smart scheduling and teamwork.$r$, $r$["anything but", "all but", "nothing but", "anything else"]$r$::jsonb, $r$["nothing but"]$r$::jsonb, $r$正確答案：(C)nothing but。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "11-18"}$r$::jsonb, $r$a327e37ac5a1641a9a09f2cdc7b922f6a5fc7cbae06dee2ec86b8f4ff6345d9c$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a327e37ac5a1641a9a09f2cdc7b922f6a5fc7cbae06dee2ec86b8f4ff6345d9c$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Every March, Kuroshio Current carries flying fish to Orchid Island. The coming of flying fish __19__ the beginning of an annual special festival. At this time, Tao boat captains head to the beach __20__ wonderful costumes on. During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food. They often catch flying fish at night using light to attract them. (In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.) But Tao fishermen are restricted to capturing __23__ found in shallow waters. If so, various species around this tiny island can have the time __24__ to recover their numbers. From July onwards, catching flying fish is not permitted. Later on, they have flying fish dried in the sun. After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away. If not, anyone who consumes flying fish will get severely sick.

The coming of flying fish __19__ the beginning of an annual special festival.$r$, $r$["marks", "argues", "conceives", "assumes"]$r$::jsonb, $r$["marks"]$r$::jsonb, $r$正確答案：(A)marks。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "19-25"}$r$::jsonb, $r$db34bf209e72dc190b60ae7002d3b0edf74e7ae474fdd80c8bd9c498189bc3ac$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$db34bf209e72dc190b60ae7002d3b0edf74e7ae474fdd80c8bd9c498189bc3ac$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Every March, Kuroshio Current carries flying fish to Orchid Island. The coming of flying fish __19__ the beginning of an annual special festival. At this time, Tao boat captains head to the beach __20__ wonderful costumes on. During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food. They often catch flying fish at night using light to attract them. (In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.) But Tao fishermen are restricted to capturing __23__ found in shallow waters. If so, various species around this tiny island can have the time __24__ to recover their numbers. From July onwards, catching flying fish is not permitted. Later on, they have flying fish dried in the sun. After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away. If not, anyone who consumes flying fish will get severely sick.

At this time, Tao boat captains head to the beach __20__ wonderful costumes on.$r$, $r$["in", "as", "with", "through"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(C)with。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "19-25"}$r$::jsonb, $r$ea02e84a7efb025d7e4e8a5046be527c034ea39bc3c477aa4c4151572006de6a$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea02e84a7efb025d7e4e8a5046be527c034ea39bc3c477aa4c4151572006de6a$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Every March, Kuroshio Current carries flying fish to Orchid Island. The coming of flying fish __19__ the beginning of an annual special festival. At this time, Tao boat captains head to the beach __20__ wonderful costumes on. During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food. They often catch flying fish at night using light to attract them. (In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.) But Tao fishermen are restricted to capturing __23__ found in shallow waters. If so, various species around this tiny island can have the time __24__ to recover their numbers. From July onwards, catching flying fish is not permitted. Later on, they have flying fish dried in the sun. After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away. If not, anyone who consumes flying fish will get severely sick.

During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food.$r$, $r$["comply with", "attract to", "appeal to", "expose to"]$r$::jsonb, $r$["appeal to"]$r$::jsonb, $r$正確答案：(C)appeal to。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "19-25"}$r$::jsonb, $r$8d8a229e6680c3eace9881ae5dc86dd0217c050968670f8ac96f511ca0a502dc$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8d8a229e6680c3eace9881ae5dc86dd0217c050968670f8ac96f511ca0a502dc$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Every March, Kuroshio Current carries flying fish to Orchid Island. The coming of flying fish __19__ the beginning of an annual special festival. At this time, Tao boat captains head to the beach __20__ wonderful costumes on. During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food. They often catch flying fish at night using light to attract them. (In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.) But Tao fishermen are restricted to capturing __23__ found in shallow waters. If so, various species around this tiny island can have the time __24__ to recover their numbers. From July onwards, catching flying fish is not permitted. Later on, they have flying fish dried in the sun. After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away. If not, anyone who consumes flying fish will get severely sick.

(In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.)$r$, $r$["on", "in", "by", "with"]$r$::jsonb, $r$["by"]$r$::jsonb, $r$正確答案：(C)by。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "19-25"}$r$::jsonb, $r$2773ab1839a6c76362ae261a10247c53f6999567efea659f690698a7cb496aa7$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2773ab1839a6c76362ae261a10247c53f6999567efea659f690698a7cb496aa7$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Every March, Kuroshio Current carries flying fish to Orchid Island. The coming of flying fish __19__ the beginning of an annual special festival. At this time, Tao boat captains head to the beach __20__ wonderful costumes on. During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food. They often catch flying fish at night using light to attract them. (In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.) But Tao fishermen are restricted to capturing __23__ found in shallow waters. If so, various species around this tiny island can have the time __24__ to recover their numbers. From July onwards, catching flying fish is not permitted. Later on, they have flying fish dried in the sun. After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away. If not, anyone who consumes flying fish will get severely sick.

But Tao fishermen are restricted to capturing __23__ found in shallow waters.$r$, $r$["that", "those", "ones", "one"]$r$::jsonb, $r$["those"]$r$::jsonb, $r$正確答案：(B)those。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "19-25"}$r$::jsonb, $r$05727dbf4f2eaf4e91fc9019ff41225b7f403ff44ab28255d7bf3a3ef04dc9df$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$05727dbf4f2eaf4e91fc9019ff41225b7f403ff44ab28255d7bf3a3ef04dc9df$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Every March, Kuroshio Current carries flying fish to Orchid Island. The coming of flying fish __19__ the beginning of an annual special festival. At this time, Tao boat captains head to the beach __20__ wonderful costumes on. During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food. They often catch flying fish at night using light to attract them. (In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.) But Tao fishermen are restricted to capturing __23__ found in shallow waters. If so, various species around this tiny island can have the time __24__ to recover their numbers. From July onwards, catching flying fish is not permitted. Later on, they have flying fish dried in the sun. After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away. If not, anyone who consumes flying fish will get severely sick.

If so, various species around this tiny island can have the time __24__ to recover their numbers.$r$, $r$["needed", "which needs", "is needed", "needing"]$r$::jsonb, $r$["needed"]$r$::jsonb, $r$正確答案：(A)needed。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "19-25"}$r$::jsonb, $r$bc45e80b03fa666b140d1d7277736f7bfe4c59e742e4886eb26a635b52eebc1e$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bc45e80b03fa666b140d1d7277736f7bfe4c59e742e4886eb26a635b52eebc1e$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Every March, Kuroshio Current carries flying fish to Orchid Island. The coming of flying fish __19__ the beginning of an annual special festival. At this time, Tao boat captains head to the beach __20__ wonderful costumes on. During these four months of the flying fish season, first they will pray and make sacrifices to __21__ flying fish spirits to bless their tribe and their abundance of food. They often catch flying fish at night using light to attract them. (In addition to Orchid Island, catching flying fish __22__ luring them with fire torches is also only found in Batan Island in the Philippines and in Japan.) But Tao fishermen are restricted to capturing __23__ found in shallow waters. If so, various species around this tiny island can have the time __24__ to recover their numbers. From July onwards, catching flying fish is not permitted. Later on, they have flying fish dried in the sun. After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away. If not, anyone who consumes flying fish will get severely sick.

After every Mid-Autumn Festival, even dried flying fish __25__ no longer be eaten and they should definitely be thrown away.$r$, $r$["may", "would", "must", "might"]$r$::jsonb, $r$["must"]$r$::jsonb, $r$正確答案：(C)must。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "19-25"}$r$::jsonb, $r$a29a7c0f1845b47c3bcf50746b436e4abc75c831e67cc4dc312314d919a9c61c$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a29a7c0f1845b47c3bcf50746b436e4abc75c831e67cc4dc312314d919a9c61c$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice.$r$, $r$["would be it called", "it would be called", "it was called", "was it called"]$r$::jsonb, $r$["was it called"]$r$::jsonb, $r$正確答案：(D)was it called。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$d25830a87a2c2681978c56d47ec652986288d4ec3c918b2a9e0cfd9297ae020e$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d25830a87a2c2681978c56d47ec652986288d4ec3c918b2a9e0cfd9297ae020e$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory.$r$, $r$["complete with", "exclusive of", "composed of", "comprised of"]$r$::jsonb, $r$["complete with"]$r$::jsonb, $r$正確答案：(A)complete with。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$776475494fc779e5021ced66587bda0f668fc67f9494116fe4004f45c51ea4cc$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$776475494fc779e5021ced66587bda0f668fc67f9494116fe4004f45c51ea4cc$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

__28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year.$r$, $r$["While", "Since", "However", "Thus"]$r$::jsonb, $r$["While"]$r$::jsonb, $r$正確答案：(A)While。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$ac98c60b26bdf361f3261223a020ec3ff976481c7481e998e7cbfe1e2e529849$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ac98c60b26bdf361f3261223a020ec3ff976481c7481e998e7cbfe1e2e529849$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

__29__, rice business in Zhuzihu started to decline.$r$, $r$["Consequently", "Continually", "Conversely", "Consistently"]$r$::jsonb, $r$["Consequently"]$r$::jsonb, $r$正確答案：(A)Consequently。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$430fc919b3acb8a9bdc0c87cb2cb27934f649499cc262d29b5387221c64291bd$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$430fc919b3acb8a9bdc0c87cb2cb27934f649499cc262d29b5387221c64291bd$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

__30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables.$r$, $r$["Surviving", "To survive", "Survived", "To surviving"]$r$::jsonb, $r$["To survive"]$r$::jsonb, $r$正確答案：(B)To survive。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$d9781d61cd93c7ea8e0065a59adbc2f522030fcb68b5bf93af334f0238857ded$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d9781d61cd93c7ea8e0065a59adbc2f522030fcb68b5bf93af334f0238857ded$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants.$r$, $r$["with", "to", "in", "for"]$r$::jsonb, $r$["for"]$r$::jsonb, $r$正確答案：(D)for。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$3435c21d0da6023eb6b0e7ec88f045f4bfbb8ea638e2c3dd4fd9f1f4b1eecb5c$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3435c21d0da6023eb6b0e7ec88f045f4bfbb8ea638e2c3dd4fd9f1f4b1eecb5c$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there.$r$, $r$["herded", "derived", "distributed", "dispersed"]$r$::jsonb, $r$["herded"]$r$::jsonb, $r$正確答案：(A)herded。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$ecfe0552bada7489547d2a061383f3653b77ff96a0e406244f426e5ddf4c98da$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ecfe0552bada7489547d2a061383f3653b77ff96a0e406244f426e5ddf4c98da$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money.$r$, $r$["and that", "and", "and then", "but"]$r$::jsonb, $r$["and"]$r$::jsonb, $r$正確答案：(B)and。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$ee0f8a637a8f43da8cc587ad0ca32db92150c167ce3cfb97af4d286fd1de2540$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ee0f8a637a8f43da8cc587ad0ca32db92150c167ce3cfb97af4d286fd1de2540$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

__34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago.$r$, $r$["Accordingly", "Decidedly", "Arguably", "Supposedly"]$r$::jsonb, $r$["Accordingly"]$r$::jsonb, $r$正確答案：(A)Accordingly。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$4d53fba7468d564a5f0a0c996bc3f5f8162c758b137d650a43ab7773c0143ce7$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4d53fba7468d564a5f0a0c996bc3f5f8162c758b137d650a43ab7773c0143ce7$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-35 題】
Zhuzihu (竹子湖), located in Yangmingshan, is home to Taiwan's Ponlai rice. Rice started to grow after the canal water system was built in the Chin Dynasty in this area. During the Japanese occupation of Taiwan, the Japanese government started to try to grow the rice coming from Japan in Taiwan. Not until the "Japanese rice" grew successfully in Zhuzihu __26__ Ponlai rice. After the success of the growth of Ponlai rice in this area, corresponding businesses started, __27__ hotels given for mountain-climbers and for people enjoying hot springs, vegetable research institutes and even a weather observatory. __28__ Ponlai rice grew successfully in Zhuzihu, this delicious rice could be harvested only once each year. Since 1940s, rice has been harvested twice or even three times each year in Central and South Taiwan. __29__, rice business in Zhuzihu started to decline. __30__ the decline of rice business there, Zhuzihu farmers started to grow some cold weather vegetables. Then, Zhuzihu became one of the most important centers where cold weather vegetables were provided __31__ Taipei inhabitants. Since many farmers were __32__ into some mountainous areas such as Li-Shan, cold weather vegetables have been grown there. Plus, since the superhighway was built, cold weather vegetables in Li-Shan have been transported to Taipei more easily. Some Zhuzihu farmers found that cold weather vegetables were not their key business __33__ Calla Lily, a very beautiful white flower, introduced from Japan in 1958, could help them earn money. Then, Calla Lily started to be seen almost everywhere in this area. In 2011, In some scholars' efforts to search for how Ponlai rice used to be grown in this area, the government started to take notice of the history of farmers growing Ponlai rice in this area. __34__, the authority concerned started to help us know how Ponlai rice was grown successfully there decades of years ago. Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.

Also, Ponlai rice is considered __35__ the key crop that helped us know the possibility that some sorts of Temperate-climate crops, could be grown successfully in Taiwan.$r$, $r$["to be", "to have been", "to having been", "being"]$r$::jsonb, $r$["to have been"]$r$::jsonb, $r$正確答案：(B)to have been。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "26-35"}$r$::jsonb, $r$987cbe7fbf6e3e5c3b8f16386865a198609ce14d9292c17f6f12dd401816ff16$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$987cbe7fbf6e3e5c3b8f16386865a198609ce14d9292c17f6f12dd401816ff16$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 36-40 題】
Vinyl would have been out of market soon after the emergence of CDs in the 1980s. But recently it seemed to make a __36__. Beginning in 2007, sales of vinyl records saw a __37__ increase that has been followed by further increases every year since. One of the reasons which __38__ for this renewed popularity lies in vinyl playing better music although it could not escape from some noises. That is, the main factor behind the vinyl revival is the tactile experience of handling a physical record. From the sleeve (a cover to protect vinyl) __39__ placement of the needle in the groove, a record demands a level of engagement that digital formats can't match. Moreover, while digital files can reproduce sound with greater __40__ than vinyl, the sound of vinyl has such warmth and depth that many music lovers find it irresistible.

Vinyl would have been out of market soon after the emergence of CDs in the 1980s. But recently it seemed to make a ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["comeback"]$r$::jsonb, $r$正確答案：comeback。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["comeback"]}], "wordBank": ["(A) accuracy", "(B) comeback", "(C) account", "(D) deliberate", "(E) modest", "(AB) delicate"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "36-40"}$r$::jsonb, $r$0c702286873004982fb89ef57bbd63b13c4159591810945efc330e486dc5198c$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0c702286873004982fb89ef57bbd63b13c4159591810945efc330e486dc5198c$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 36-40 題】
Vinyl would have been out of market soon after the emergence of CDs in the 1980s. But recently it seemed to make a __36__. Beginning in 2007, sales of vinyl records saw a __37__ increase that has been followed by further increases every year since. One of the reasons which __38__ for this renewed popularity lies in vinyl playing better music although it could not escape from some noises. That is, the main factor behind the vinyl revival is the tactile experience of handling a physical record. From the sleeve (a cover to protect vinyl) __39__ placement of the needle in the groove, a record demands a level of engagement that digital formats can't match. Moreover, while digital files can reproduce sound with greater __40__ than vinyl, the sound of vinyl has such warmth and depth that many music lovers find it irresistible.

Beginning in 2007, sales of vinyl records saw a ＿＿＿＿ increase that has been followed by further increases every year since.$r$, $r$[]$r$::jsonb, $r$["modest"]$r$::jsonb, $r$正確答案：modest。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["modest"]}], "wordBank": ["(A) accuracy", "(B) comeback", "(C) account", "(D) deliberate", "(E) modest", "(AB) delicate"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "36-40"}$r$::jsonb, $r$c9826b1d9bbb57f63b2dd3305368ca36235e4ec3a5460a05e8d8bacf009ea821$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c9826b1d9bbb57f63b2dd3305368ca36235e4ec3a5460a05e8d8bacf009ea821$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 36-40 題】
Vinyl would have been out of market soon after the emergence of CDs in the 1980s. But recently it seemed to make a __36__. Beginning in 2007, sales of vinyl records saw a __37__ increase that has been followed by further increases every year since. One of the reasons which __38__ for this renewed popularity lies in vinyl playing better music although it could not escape from some noises. That is, the main factor behind the vinyl revival is the tactile experience of handling a physical record. From the sleeve (a cover to protect vinyl) __39__ placement of the needle in the groove, a record demands a level of engagement that digital formats can't match. Moreover, while digital files can reproduce sound with greater __40__ than vinyl, the sound of vinyl has such warmth and depth that many music lovers find it irresistible.

One of the reasons which ＿＿＿＿ for this renewed popularity lies in vinyl playing better music although it could not escape from some noises.$r$, $r$[]$r$::jsonb, $r$["account"]$r$::jsonb, $r$正確答案：account。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["account"]}], "wordBank": ["(A) accuracy", "(B) comeback", "(C) account", "(D) deliberate", "(E) modest", "(AB) delicate"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "36-40"}$r$::jsonb, $r$96f14dce1c48b9d55eb9c7e4927e575a93994c060bcaadd85859d51e6ebe1eaa$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$96f14dce1c48b9d55eb9c7e4927e575a93994c060bcaadd85859d51e6ebe1eaa$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 36-40 題】
Vinyl would have been out of market soon after the emergence of CDs in the 1980s. But recently it seemed to make a __36__. Beginning in 2007, sales of vinyl records saw a __37__ increase that has been followed by further increases every year since. One of the reasons which __38__ for this renewed popularity lies in vinyl playing better music although it could not escape from some noises. That is, the main factor behind the vinyl revival is the tactile experience of handling a physical record. From the sleeve (a cover to protect vinyl) __39__ placement of the needle in the groove, a record demands a level of engagement that digital formats can't match. Moreover, while digital files can reproduce sound with greater __40__ than vinyl, the sound of vinyl has such warmth and depth that many music lovers find it irresistible.

From the sleeve (a cover to protect vinyl) ＿＿＿＿ placement of the needle in the groove, a record demands a level of engagement that digital formats can't match.$r$, $r$[]$r$::jsonb, $r$["deliberate"]$r$::jsonb, $r$正確答案：deliberate。此題送分。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["deliberate"]}], "wordBank": ["(A) accuracy", "(B) comeback", "(C) account", "(D) deliberate", "(E) modest", "(AB) delicate"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "36-40", "freePoint": true}$r$::jsonb, $r$f0d9caea02c89b08fed624ac3264f8f0b38a1ebe730bbb6e492190cd0e203313$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f0d9caea02c89b08fed624ac3264f8f0b38a1ebe730bbb6e492190cd0e203313$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 36-40 題】
Vinyl would have been out of market soon after the emergence of CDs in the 1980s. But recently it seemed to make a __36__. Beginning in 2007, sales of vinyl records saw a __37__ increase that has been followed by further increases every year since. One of the reasons which __38__ for this renewed popularity lies in vinyl playing better music although it could not escape from some noises. That is, the main factor behind the vinyl revival is the tactile experience of handling a physical record. From the sleeve (a cover to protect vinyl) __39__ placement of the needle in the groove, a record demands a level of engagement that digital formats can't match. Moreover, while digital files can reproduce sound with greater __40__ than vinyl, the sound of vinyl has such warmth and depth that many music lovers find it irresistible.

Moreover, while digital files can reproduce sound with greater ＿＿＿＿ than vinyl, the sound of vinyl has such warmth and depth that many music lovers find it irresistible.$r$, $r$[]$r$::jsonb, $r$["accuracy"]$r$::jsonb, $r$正確答案：accuracy。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["accuracy"]}], "wordBank": ["(A) accuracy", "(B) comeback", "(C) account", "(D) deliberate", "(E) modest", "(AB) delicate"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "36-40"}$r$::jsonb, $r$fa0116a75c6dc391f0ef43d8969a6baf3ddae3149ba8c4a67ef9e5c6fd284c00$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fa0116a75c6dc391f0ef43d8969a6baf3ddae3149ba8c4a67ef9e5c6fd284c00$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Nowadays, most people often amuse themselves by sharing scores of photos on social media or by shopping to their hearts' content online. But, if you do so, you may endanger your privacy by spreading your private information and __41__ yourself to all sorts of severe risks. This is because most social media platforms require your personal information, which can thus fall into the wrong hands easily. In 2014, a __42__ quiz app called "This Is Your Digital Life" was released, and 270,000 people used their Facebook accounts to log in and take a test in this app. Sad to say, these participants were not aware of their personal information being leaked, the people running the survey had obtained __43__ not merely to their personal information but also to that of their friends. Thus, the data of up to 87 million Facebook users were in danger of being misused. If people want to avoid leaking their information, they can do the following things. First, avoid signing in third-party apps, games or other sites. Second, minimize the amount of information you share publicly. Third, regularly clear your data as you __44__ it and consider installing appropriate tracker blockers and ad blockers on your browser. Finally, only shop and complete __45__ on trusted and well-known websites.

Nowadays, most people often amuse themselves by sharing scores of photos on social media or by shopping to their hearts' content online. But, if you do so, you may endanger your privacy by spreading your private information and ＿＿＿＿ yourself to all sorts of severe risks.$r$, $r$[]$r$::jsonb, $r$["expose"]$r$::jsonb, $r$正確答案：expose。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["expose"]}], "wordBank": ["(A) access", "(B) transactions", "(C) personality", "(D) expose", "(E) browse", "(AB) introduce"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$c7f7fc2499fecb4c8d6653f2a5c3622c2804ecf07e23fea2eb3ad9cb69f6bfa6$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c7f7fc2499fecb4c8d6653f2a5c3622c2804ecf07e23fea2eb3ad9cb69f6bfa6$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Nowadays, most people often amuse themselves by sharing scores of photos on social media or by shopping to their hearts' content online. But, if you do so, you may endanger your privacy by spreading your private information and __41__ yourself to all sorts of severe risks. This is because most social media platforms require your personal information, which can thus fall into the wrong hands easily. In 2014, a __42__ quiz app called "This Is Your Digital Life" was released, and 270,000 people used their Facebook accounts to log in and take a test in this app. Sad to say, these participants were not aware of their personal information being leaked, the people running the survey had obtained __43__ not merely to their personal information but also to that of their friends. Thus, the data of up to 87 million Facebook users were in danger of being misused. If people want to avoid leaking their information, they can do the following things. First, avoid signing in third-party apps, games or other sites. Second, minimize the amount of information you share publicly. Third, regularly clear your data as you __44__ it and consider installing appropriate tracker blockers and ad blockers on your browser. Finally, only shop and complete __45__ on trusted and well-known websites.

In 2014, a ＿＿＿＿ quiz app called "This Is Your Digital Life" was released, and 270,000 people used their Facebook accounts to log in and take a test in this app.$r$, $r$[]$r$::jsonb, $r$["personality"]$r$::jsonb, $r$正確答案：personality。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["personality"]}], "wordBank": ["(A) access", "(B) transactions", "(C) personality", "(D) expose", "(E) browse", "(AB) introduce"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$e8c56150bed8476c928e0fcc77f81741845bf3b2ca5ff14e576543d98310797f$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8c56150bed8476c928e0fcc77f81741845bf3b2ca5ff14e576543d98310797f$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Nowadays, most people often amuse themselves by sharing scores of photos on social media or by shopping to their hearts' content online. But, if you do so, you may endanger your privacy by spreading your private information and __41__ yourself to all sorts of severe risks. This is because most social media platforms require your personal information, which can thus fall into the wrong hands easily. In 2014, a __42__ quiz app called "This Is Your Digital Life" was released, and 270,000 people used their Facebook accounts to log in and take a test in this app. Sad to say, these participants were not aware of their personal information being leaked, the people running the survey had obtained __43__ not merely to their personal information but also to that of their friends. Thus, the data of up to 87 million Facebook users were in danger of being misused. If people want to avoid leaking their information, they can do the following things. First, avoid signing in third-party apps, games or other sites. Second, minimize the amount of information you share publicly. Third, regularly clear your data as you __44__ it and consider installing appropriate tracker blockers and ad blockers on your browser. Finally, only shop and complete __45__ on trusted and well-known websites.

Sad to say, these participants were not aware of their personal information being leaked, the people running the survey had obtained ＿＿＿＿ not merely to their personal information but also to that of their friends.$r$, $r$[]$r$::jsonb, $r$["access"]$r$::jsonb, $r$正確答案：access。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["access"]}], "wordBank": ["(A) access", "(B) transactions", "(C) personality", "(D) expose", "(E) browse", "(AB) introduce"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$3b397cc963d10c100a59c3bdae6a62452e9b6d6ddd5b981172cb1940bf06edbe$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3b397cc963d10c100a59c3bdae6a62452e9b6d6ddd5b981172cb1940bf06edbe$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Nowadays, most people often amuse themselves by sharing scores of photos on social media or by shopping to their hearts' content online. But, if you do so, you may endanger your privacy by spreading your private information and __41__ yourself to all sorts of severe risks. This is because most social media platforms require your personal information, which can thus fall into the wrong hands easily. In 2014, a __42__ quiz app called "This Is Your Digital Life" was released, and 270,000 people used their Facebook accounts to log in and take a test in this app. Sad to say, these participants were not aware of their personal information being leaked, the people running the survey had obtained __43__ not merely to their personal information but also to that of their friends. Thus, the data of up to 87 million Facebook users were in danger of being misused. If people want to avoid leaking their information, they can do the following things. First, avoid signing in third-party apps, games or other sites. Second, minimize the amount of information you share publicly. Third, regularly clear your data as you __44__ it and consider installing appropriate tracker blockers and ad blockers on your browser. Finally, only shop and complete __45__ on trusted and well-known websites.

Third, regularly clear your data as you ＿＿＿＿ it and consider installing appropriate tracker blockers and ad blockers on your browser.$r$, $r$[]$r$::jsonb, $r$["browse"]$r$::jsonb, $r$正確答案：browse。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["browse"]}], "wordBank": ["(A) access", "(B) transactions", "(C) personality", "(D) expose", "(E) browse", "(AB) introduce"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$bcac30713137e9c4df55d676d19cdd15d228da52b783ed0bdea694944ea82bd0$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bcac30713137e9c4df55d676d19cdd15d228da52b783ed0bdea694944ea82bd0$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Nowadays, most people often amuse themselves by sharing scores of photos on social media or by shopping to their hearts' content online. But, if you do so, you may endanger your privacy by spreading your private information and __41__ yourself to all sorts of severe risks. This is because most social media platforms require your personal information, which can thus fall into the wrong hands easily. In 2014, a __42__ quiz app called "This Is Your Digital Life" was released, and 270,000 people used their Facebook accounts to log in and take a test in this app. Sad to say, these participants were not aware of their personal information being leaked, the people running the survey had obtained __43__ not merely to their personal information but also to that of their friends. Thus, the data of up to 87 million Facebook users were in danger of being misused. If people want to avoid leaking their information, they can do the following things. First, avoid signing in third-party apps, games or other sites. Second, minimize the amount of information you share publicly. Third, regularly clear your data as you __44__ it and consider installing appropriate tracker blockers and ad blockers on your browser. Finally, only shop and complete __45__ on trusted and well-known websites.

Finally, only shop and complete ＿＿＿＿ on trusted and well-known websites.$r$, $r$[]$r$::jsonb, $r$["transactions"]$r$::jsonb, $r$正確答案：transactions。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["transactions"]}], "wordBank": ["(A) access", "(B) transactions", "(C) personality", "(D) expose", "(E) browse", "(AB) introduce"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$79a85b5141196935a7d97b633ba0c8422d9f75fe440ba5595e837ba87411267d$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$79a85b5141196935a7d97b633ba0c8422d9f75fe440ba5595e837ba87411267d$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
With their elegant silhouettes, frigate birds are a fascinating kind of seabird found in tropical regions. They have long, pointed wings and a deeply forked tail that set them __46__ from other seabirds. However, their most iconic feature is their bright red throat pouch, which males inflate to attract mates during the __47__ season. After the season, their nesting habits come into play. Their young birds have long relied on parents for several months before learning to __48__ for itself. Once fully grown, frigate birds can travel vast distances. They can even be found across the tropical waters of two Americas. Another amazing __49__ of them is their astonishing flying ability. Masters of the sky they are capable of __50__ for hours without even flapping their wings. Instead, they rely on thermal air currents to stay in the air, which allows them to preserve their energy as they hunt for food.

With their elegant silhouettes, frigate birds are a fascinating kind of seabird found in tropical regions. They have long, pointed wings and a deeply forked tail that set them ＿＿＿＿ from other seabirds.$r$, $r$[]$r$::jsonb, $r$["apart"]$r$::jsonb, $r$正確答案：apart。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["apart"]}], "wordBank": ["(A) soaring", "(B) breeding", "(C) fend", "(D) attribute", "(E) apart", "(AB) aside"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$9ce0230c355f7df5ceed715576ea6eb2cc12a07f7e30f5cdedf58b00c5bbae33$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9ce0230c355f7df5ceed715576ea6eb2cc12a07f7e30f5cdedf58b00c5bbae33$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
With their elegant silhouettes, frigate birds are a fascinating kind of seabird found in tropical regions. They have long, pointed wings and a deeply forked tail that set them __46__ from other seabirds. However, their most iconic feature is their bright red throat pouch, which males inflate to attract mates during the __47__ season. After the season, their nesting habits come into play. Their young birds have long relied on parents for several months before learning to __48__ for itself. Once fully grown, frigate birds can travel vast distances. They can even be found across the tropical waters of two Americas. Another amazing __49__ of them is their astonishing flying ability. Masters of the sky they are capable of __50__ for hours without even flapping their wings. Instead, they rely on thermal air currents to stay in the air, which allows them to preserve their energy as they hunt for food.

However, their most iconic feature is their bright red throat pouch, which males inflate to attract mates during the ＿＿＿＿ season.$r$, $r$[]$r$::jsonb, $r$["breeding"]$r$::jsonb, $r$正確答案：breeding。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["breeding"]}], "wordBank": ["(A) soaring", "(B) breeding", "(C) fend", "(D) attribute", "(E) apart", "(AB) aside"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$746173c4b2f66e721a82cdb7fb4b413596f8b46616de0fe6671dd824b82fb7e3$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$746173c4b2f66e721a82cdb7fb4b413596f8b46616de0fe6671dd824b82fb7e3$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
With their elegant silhouettes, frigate birds are a fascinating kind of seabird found in tropical regions. They have long, pointed wings and a deeply forked tail that set them __46__ from other seabirds. However, their most iconic feature is their bright red throat pouch, which males inflate to attract mates during the __47__ season. After the season, their nesting habits come into play. Their young birds have long relied on parents for several months before learning to __48__ for itself. Once fully grown, frigate birds can travel vast distances. They can even be found across the tropical waters of two Americas. Another amazing __49__ of them is their astonishing flying ability. Masters of the sky they are capable of __50__ for hours without even flapping their wings. Instead, they rely on thermal air currents to stay in the air, which allows them to preserve their energy as they hunt for food.

Their young birds have long relied on parents for several months before learning to ＿＿＿＿ for itself.$r$, $r$[]$r$::jsonb, $r$["fend"]$r$::jsonb, $r$正確答案：fend。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["fend"]}], "wordBank": ["(A) soaring", "(B) breeding", "(C) fend", "(D) attribute", "(E) apart", "(AB) aside"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$8a38171fa92b47f312237967cf52cc8219bd5f7650a5e8bd36c9503129b33198$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8a38171fa92b47f312237967cf52cc8219bd5f7650a5e8bd36c9503129b33198$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
With their elegant silhouettes, frigate birds are a fascinating kind of seabird found in tropical regions. They have long, pointed wings and a deeply forked tail that set them __46__ from other seabirds. However, their most iconic feature is their bright red throat pouch, which males inflate to attract mates during the __47__ season. After the season, their nesting habits come into play. Their young birds have long relied on parents for several months before learning to __48__ for itself. Once fully grown, frigate birds can travel vast distances. They can even be found across the tropical waters of two Americas. Another amazing __49__ of them is their astonishing flying ability. Masters of the sky they are capable of __50__ for hours without even flapping their wings. Instead, they rely on thermal air currents to stay in the air, which allows them to preserve their energy as they hunt for food.

Another amazing ＿＿＿＿ of them is their astonishing flying ability.$r$, $r$[]$r$::jsonb, $r$["attribute"]$r$::jsonb, $r$正確答案：attribute。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["attribute"]}], "wordBank": ["(A) soaring", "(B) breeding", "(C) fend", "(D) attribute", "(E) apart", "(AB) aside"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$9f7d6e9c861bd1d26b6937a88fe6f3020591c7a2fea4b99a5fbd7571e7126eee$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f7d6e9c861bd1d26b6937a88fe6f3020591c7a2fea4b99a5fbd7571e7126eee$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
With their elegant silhouettes, frigate birds are a fascinating kind of seabird found in tropical regions. They have long, pointed wings and a deeply forked tail that set them __46__ from other seabirds. However, their most iconic feature is their bright red throat pouch, which males inflate to attract mates during the __47__ season. After the season, their nesting habits come into play. Their young birds have long relied on parents for several months before learning to __48__ for itself. Once fully grown, frigate birds can travel vast distances. They can even be found across the tropical waters of two Americas. Another amazing __49__ of them is their astonishing flying ability. Masters of the sky they are capable of __50__ for hours without even flapping their wings. Instead, they rely on thermal air currents to stay in the air, which allows them to preserve their energy as they hunt for food.

Masters of the sky they are capable of ＿＿＿＿ for hours without even flapping their wings.$r$, $r$[]$r$::jsonb, $r$["soaring"]$r$::jsonb, $r$正確答案：soaring。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["soaring"]}], "wordBank": ["(A) soaring", "(B) breeding", "(C) fend", "(D) attribute", "(E) apart", "(AB) aside"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$5bb6c782c7dfb2a635f5be55054c998f6e46bba74bc254bb0cb9fb3c90185190$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5bb6c782c7dfb2a635f5be55054c998f6e46bba74bc254bb0cb9fb3c90185190$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-55 題】
After winter, nature experiences a renewal, and spring fills the world with blooming flowers and baby animals. For some this also means the return of the Green Man. Its symbol, __51__ into wood or stone, has been around for centuries. It is typically portrayed as either a man's face made of leaves or a man's face staring through foliage, with plants growing from its mouth. Although the __52__ source of its symbol isn't clear, most believe that it comes from Celtic myths. Before Christianity, it was used in pagan religions to represent the cycles of nature. It was also used by Christians to represent the belief that Jesus Christ would be __53__ from the dead. Besides its association with religious concept, it was also connected to literature. In the poem "Sir Gawain and the Green Knight," Sir Gawain comes face-to-face with a green knight. In relatively recent years, some have even put forward the idea that the character Robin Hood is himself __54__ of the Green Man, as they both represent a kind of wild freedom. A folklore scholar, Lady Raglan, connected its figure to the England tradition of Jack in the Green. To this day, many towns and villages across England have Jack in the Green festivals on May Day. Whether the Green Man or its similar icon, Jack, in England, it has served as a comforting __55__ that there will always be brighter days and new opportunities in the future.

After winter, nature experiences a renewal, and spring fills the world with blooming flowers and baby animals. For some this also means the return of the Green Man. Its symbol, ＿＿＿＿ into wood or stone, has been around for centuries.$r$, $r$[]$r$::jsonb, $r$["carved"]$r$::jsonb, $r$正確答案：carved。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["carved"]}], "wordBank": ["(A) reminder", "(B) version", "(C) carved", "(D) resurrected", "(E) precise", "(AB) subtle"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "51-55"}$r$::jsonb, $r$0e23b6bb364bdef637d690246eb6919a00ff313a3d4490e73ccd7b8fa75f8e35$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0e23b6bb364bdef637d690246eb6919a00ff313a3d4490e73ccd7b8fa75f8e35$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-55 題】
After winter, nature experiences a renewal, and spring fills the world with blooming flowers and baby animals. For some this also means the return of the Green Man. Its symbol, __51__ into wood or stone, has been around for centuries. It is typically portrayed as either a man's face made of leaves or a man's face staring through foliage, with plants growing from its mouth. Although the __52__ source of its symbol isn't clear, most believe that it comes from Celtic myths. Before Christianity, it was used in pagan religions to represent the cycles of nature. It was also used by Christians to represent the belief that Jesus Christ would be __53__ from the dead. Besides its association with religious concept, it was also connected to literature. In the poem "Sir Gawain and the Green Knight," Sir Gawain comes face-to-face with a green knight. In relatively recent years, some have even put forward the idea that the character Robin Hood is himself __54__ of the Green Man, as they both represent a kind of wild freedom. A folklore scholar, Lady Raglan, connected its figure to the England tradition of Jack in the Green. To this day, many towns and villages across England have Jack in the Green festivals on May Day. Whether the Green Man or its similar icon, Jack, in England, it has served as a comforting __55__ that there will always be brighter days and new opportunities in the future.

Although the ＿＿＿＿ source of its symbol isn't clear, most believe that it comes from Celtic myths.$r$, $r$[]$r$::jsonb, $r$["precise"]$r$::jsonb, $r$正確答案：precise。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["precise"]}], "wordBank": ["(A) reminder", "(B) version", "(C) carved", "(D) resurrected", "(E) precise", "(AB) subtle"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "51-55"}$r$::jsonb, $r$cffb6d9ad1ad6e69e9736bf0d2538a1155c1af446f45cc28c6d4b48f90636c23$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cffb6d9ad1ad6e69e9736bf0d2538a1155c1af446f45cc28c6d4b48f90636c23$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-55 題】
After winter, nature experiences a renewal, and spring fills the world with blooming flowers and baby animals. For some this also means the return of the Green Man. Its symbol, __51__ into wood or stone, has been around for centuries. It is typically portrayed as either a man's face made of leaves or a man's face staring through foliage, with plants growing from its mouth. Although the __52__ source of its symbol isn't clear, most believe that it comes from Celtic myths. Before Christianity, it was used in pagan religions to represent the cycles of nature. It was also used by Christians to represent the belief that Jesus Christ would be __53__ from the dead. Besides its association with religious concept, it was also connected to literature. In the poem "Sir Gawain and the Green Knight," Sir Gawain comes face-to-face with a green knight. In relatively recent years, some have even put forward the idea that the character Robin Hood is himself __54__ of the Green Man, as they both represent a kind of wild freedom. A folklore scholar, Lady Raglan, connected its figure to the England tradition of Jack in the Green. To this day, many towns and villages across England have Jack in the Green festivals on May Day. Whether the Green Man or its similar icon, Jack, in England, it has served as a comforting __55__ that there will always be brighter days and new opportunities in the future.

It was also used by Christians to represent the belief that Jesus Christ would be ＿＿＿＿ from the dead.$r$, $r$[]$r$::jsonb, $r$["resurrected"]$r$::jsonb, $r$正確答案：resurrected。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["resurrected"]}], "wordBank": ["(A) reminder", "(B) version", "(C) carved", "(D) resurrected", "(E) precise", "(AB) subtle"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "51-55"}$r$::jsonb, $r$9cf16266220c0609f1111761823e623785082c462119656a60c4122ece95a96c$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9cf16266220c0609f1111761823e623785082c462119656a60c4122ece95a96c$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-55 題】
After winter, nature experiences a renewal, and spring fills the world with blooming flowers and baby animals. For some this also means the return of the Green Man. Its symbol, __51__ into wood or stone, has been around for centuries. It is typically portrayed as either a man's face made of leaves or a man's face staring through foliage, with plants growing from its mouth. Although the __52__ source of its symbol isn't clear, most believe that it comes from Celtic myths. Before Christianity, it was used in pagan religions to represent the cycles of nature. It was also used by Christians to represent the belief that Jesus Christ would be __53__ from the dead. Besides its association with religious concept, it was also connected to literature. In the poem "Sir Gawain and the Green Knight," Sir Gawain comes face-to-face with a green knight. In relatively recent years, some have even put forward the idea that the character Robin Hood is himself __54__ of the Green Man, as they both represent a kind of wild freedom. A folklore scholar, Lady Raglan, connected its figure to the England tradition of Jack in the Green. To this day, many towns and villages across England have Jack in the Green festivals on May Day. Whether the Green Man or its similar icon, Jack, in England, it has served as a comforting __55__ that there will always be brighter days and new opportunities in the future.

In relatively recent years, some have even put forward the idea that the character Robin Hood is himself ＿＿＿＿ of the Green Man, as they both represent a kind of wild freedom.$r$, $r$[]$r$::jsonb, $r$["version"]$r$::jsonb, $r$正確答案：version。此題送分。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["version"]}], "wordBank": ["(A) reminder", "(B) version", "(C) carved", "(D) resurrected", "(E) precise", "(AB) subtle"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "51-55", "freePoint": true}$r$::jsonb, $r$244532f2ab7606a499c587cb4b569234462f796579a3ac6ec6b87b7c242c0799$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$244532f2ab7606a499c587cb4b569234462f796579a3ac6ec6b87b7c242c0799$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-55 題】
After winter, nature experiences a renewal, and spring fills the world with blooming flowers and baby animals. For some this also means the return of the Green Man. Its symbol, __51__ into wood or stone, has been around for centuries. It is typically portrayed as either a man's face made of leaves or a man's face staring through foliage, with plants growing from its mouth. Although the __52__ source of its symbol isn't clear, most believe that it comes from Celtic myths. Before Christianity, it was used in pagan religions to represent the cycles of nature. It was also used by Christians to represent the belief that Jesus Christ would be __53__ from the dead. Besides its association with religious concept, it was also connected to literature. In the poem "Sir Gawain and the Green Knight," Sir Gawain comes face-to-face with a green knight. In relatively recent years, some have even put forward the idea that the character Robin Hood is himself __54__ of the Green Man, as they both represent a kind of wild freedom. A folklore scholar, Lady Raglan, connected its figure to the England tradition of Jack in the Green. To this day, many towns and villages across England have Jack in the Green festivals on May Day. Whether the Green Man or its similar icon, Jack, in England, it has served as a comforting __55__ that there will always be brighter days and new opportunities in the future.

Whether the Green Man or its similar icon, Jack, in England, it has served as a comforting ＿＿＿＿ that there will always be brighter days and new opportunities in the future.$r$, $r$[]$r$::jsonb, $r$["reminder"]$r$::jsonb, $r$正確答案：reminder。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["reminder"]}], "wordBank": ["(A) reminder", "(B) version", "(C) carved", "(D) resurrected", "(E) precise", "(AB) subtle"], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "51-55"}$r$::jsonb, $r$10f4120bbc1270f69c1ba07b42697163e199625da81dacf0307f8e3d82141390$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$10f4120bbc1270f69c1ba07b42697163e199625da81dacf0307f8e3d82141390$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-59 題】
The origins of tiramisu are uncertain, but it's most widely believed to come from the city of Treviso in the north of Italy. __56__ This is a reference to the dessert's high coffee content, which gives those who eat it a burst of energy. Since its invention in the 1960s, it has gone on to take the world by storm, becoming available not only in restaurants but also supermarkets, cafés, and bakeries worldwide. __57__ In 2017, the dessert was even given its own international holiday, with March 21 being declared World Tiramisu Day. Furthermore, it hasn't just been enjoyed on Earth. In 2013, Italian astronaut Lucia Parmitano requested a tiramisu for his birthday that he could eat while on a mission to the International Space Station. __58__ Lucia Parmitano took it to space and this set the record for the tiramisu eaten at the highest altitude while others have striven to set other records, though, including the world's longest tiramisu, which reached 273.5 meters long. __59__

The origins of tiramisu are uncertain, but it's most widely believed to come from the city of Treviso in the north of Italy. __56__$r$, $r$["However, regardless of its humble beginnings in Treviso, it has evolved into a global dessert favorite.", "Indeed, its name is derived from a phrase in the Treviso dialect that roughly translates as \"pick me up.\"", "In fact, its popularity has resulted in some unique international variations, from matcha tiramisu in Japan to mango tiramisu in India.", "This treat was provided by chef David Scabin, who created a dehydrated version."]$r$::jsonb, $r$["Indeed, its name is derived from a phrase in the Treviso dialect that roughly translates as \"pick me up.\""]$r$::jsonb, $r$正確答案：(B)Indeed, its name is derived from a phrase in the Treviso dialect that roughly translates as "pick me up."。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "56-59"}$r$::jsonb, $r$16048da00c9f7d0bb39be61522de507bf460be102560da0286a9aedb6885aac5$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$16048da00c9f7d0bb39be61522de507bf460be102560da0286a9aedb6885aac5$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-59 題】
The origins of tiramisu are uncertain, but it's most widely believed to come from the city of Treviso in the north of Italy. __56__ This is a reference to the dessert's high coffee content, which gives those who eat it a burst of energy. Since its invention in the 1960s, it has gone on to take the world by storm, becoming available not only in restaurants but also supermarkets, cafés, and bakeries worldwide. __57__ In 2017, the dessert was even given its own international holiday, with March 21 being declared World Tiramisu Day. Furthermore, it hasn't just been enjoyed on Earth. In 2013, Italian astronaut Lucia Parmitano requested a tiramisu for his birthday that he could eat while on a mission to the International Space Station. __58__ Lucia Parmitano took it to space and this set the record for the tiramisu eaten at the highest altitude while others have striven to set other records, though, including the world's longest tiramisu, which reached 273.5 meters long. __59__

Since its invention in the 1960s, it has gone on to take the world by storm, becoming available not only in restaurants but also supermarkets, cafés, and bakeries worldwide. __57__$r$, $r$["However, regardless of its humble beginnings in Treviso, it has evolved into a global dessert favorite.", "Indeed, its name is derived from a phrase in the Treviso dialect that roughly translates as \"pick me up.\"", "In fact, its popularity has resulted in some unique international variations, from matcha tiramisu in Japan to mango tiramisu in India.", "This treat was provided by chef David Scabin, who created a dehydrated version."]$r$::jsonb, $r$["In fact, its popularity has resulted in some unique international variations, from matcha tiramisu in Japan to mango tiramisu in India."]$r$::jsonb, $r$正確答案：(C)In fact, its popularity has resulted in some unique international variations, from matcha tiramisu in Japan to mango tiramisu in India.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "56-59"}$r$::jsonb, $r$c6c45ed109fc220734395dbcab66ef237afc8842618ecdacfa63bc9b9ad9f855$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c6c45ed109fc220734395dbcab66ef237afc8842618ecdacfa63bc9b9ad9f855$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-59 題】
The origins of tiramisu are uncertain, but it's most widely believed to come from the city of Treviso in the north of Italy. __56__ This is a reference to the dessert's high coffee content, which gives those who eat it a burst of energy. Since its invention in the 1960s, it has gone on to take the world by storm, becoming available not only in restaurants but also supermarkets, cafés, and bakeries worldwide. __57__ In 2017, the dessert was even given its own international holiday, with March 21 being declared World Tiramisu Day. Furthermore, it hasn't just been enjoyed on Earth. In 2013, Italian astronaut Lucia Parmitano requested a tiramisu for his birthday that he could eat while on a mission to the International Space Station. __58__ Lucia Parmitano took it to space and this set the record for the tiramisu eaten at the highest altitude while others have striven to set other records, though, including the world's longest tiramisu, which reached 273.5 meters long. __59__

In 2013, Italian astronaut Lucia Parmitano requested a tiramisu for his birthday that he could eat while on a mission to the International Space Station. __58__$r$, $r$["However, regardless of its humble beginnings in Treviso, it has evolved into a global dessert favorite.", "Indeed, its name is derived from a phrase in the Treviso dialect that roughly translates as \"pick me up.\"", "In fact, its popularity has resulted in some unique international variations, from matcha tiramisu in Japan to mango tiramisu in India.", "This treat was provided by chef David Scabin, who created a dehydrated version."]$r$::jsonb, $r$["This treat was provided by chef David Scabin, who created a dehydrated version."]$r$::jsonb, $r$正確答案：(D)This treat was provided by chef David Scabin, who created a dehydrated version.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "56-59"}$r$::jsonb, $r$3ad2ac56389ab484ae880be7ba7bc5805c083a97729fda6f4bfb0682039c3e8a$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3ad2ac56389ab484ae880be7ba7bc5805c083a97729fda6f4bfb0682039c3e8a$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-59 題】
The origins of tiramisu are uncertain, but it's most widely believed to come from the city of Treviso in the north of Italy. __56__ This is a reference to the dessert's high coffee content, which gives those who eat it a burst of energy. Since its invention in the 1960s, it has gone on to take the world by storm, becoming available not only in restaurants but also supermarkets, cafés, and bakeries worldwide. __57__ In 2017, the dessert was even given its own international holiday, with March 21 being declared World Tiramisu Day. Furthermore, it hasn't just been enjoyed on Earth. In 2013, Italian astronaut Lucia Parmitano requested a tiramisu for his birthday that he could eat while on a mission to the International Space Station. __58__ Lucia Parmitano took it to space and this set the record for the tiramisu eaten at the highest altitude while others have striven to set other records, though, including the world's longest tiramisu, which reached 273.5 meters long. __59__

Lucia Parmitano took it to space and this set the record for the tiramisu eaten at the highest altitude while others have striven to set other records, though, including the world's longest tiramisu, which reached 273.5 meters long. __59__$r$, $r$["However, regardless of its humble beginnings in Treviso, it has evolved into a global dessert favorite.", "Indeed, its name is derived from a phrase in the Treviso dialect that roughly translates as \"pick me up.\"", "In fact, its popularity has resulted in some unique international variations, from matcha tiramisu in Japan to mango tiramisu in India.", "This treat was provided by chef David Scabin, who created a dehydrated version."]$r$::jsonb, $r$["However, regardless of its humble beginnings in Treviso, it has evolved into a global dessert favorite."]$r$::jsonb, $r$正確答案：(A)However, regardless of its humble beginnings in Treviso, it has evolved into a global dessert favorite.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "56-59"}$r$::jsonb, $r$b6db8f741922d574df234c500b1ead1dffb9477c0966136386d3629775cc62cf$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b6db8f741922d574df234c500b1ead1dffb9477c0966136386d3629775cc62cf$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 60-61 題】
Göbekli Tepe and Stonehenge are both ancient structures known for their impressive sizes and sophisticated construction techniques. Göbekli Tepe, the older of the two sites, is located on a modern-day Turkey. Built from around 9500-8000 BC, it consists of huge stone pillars arranged in a number of circles. Many of these pillars are decorated with images of humans and animals. But what makes it even more of a wonder is the fact that it was built before people had metal building tools. Many archeologists believe ancient hunter-gatherer group once came together there for important ceremonies and religious rituals—making it the world's oldest temple. It challenges our views about early human societies as it suggests that complex social structures and large, highly organized communal activities existed much earlier than previously believed. To date, only 5 percent of it has been excavated, so it may still have many secrets to reveal.

When it comes to Stonehenge, people associate it with a mysterious ancient structure. It provides an interesting view into the lives of people from the distant past. It was constructed much later, around 3000 BC and is somewhat smaller in scale. Today, only part of the original structure remains, but the ruins clearly show that it was composed of an inner and outer ring of stones. There were about 160 stones in total, many of which were 4 meters tall and 2 meters wide. Some of them were brought from over 480 kilometers away and must have taken substantial effort to transport. Archaeologists take the view that it was built for important ceremonial or religious reasons. Part of the evidence for this is that the stones in Stonehenge appear to align with the sunrise on the longest day of the year and the sunset on the shortest.

Which of the following statements about Göbekli Tepe is NOT true?$r$, $r$["Only five percent of its ruins have been left.", "It was constructed for the purpose of ancient people having a strong belief in gods.", "A lot of circular pillars make up its construction.", "People infer that some public activities existed earlier than they thought."]$r$::jsonb, $r$["Only five percent of its ruins have been left."]$r$::jsonb, $r$正確答案：(A)Only five percent of its ruins have been left.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "60-61"}$r$::jsonb, $r$0f166bac8f607b5eef38e7928d5d215e4a8c2150f39590a2553bf13956248819$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0f166bac8f607b5eef38e7928d5d215e4a8c2150f39590a2553bf13956248819$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 60-61 題】
Göbekli Tepe and Stonehenge are both ancient structures known for their impressive sizes and sophisticated construction techniques. Göbekli Tepe, the older of the two sites, is located on a modern-day Turkey. Built from around 9500-8000 BC, it consists of huge stone pillars arranged in a number of circles. Many of these pillars are decorated with images of humans and animals. But what makes it even more of a wonder is the fact that it was built before people had metal building tools. Many archeologists believe ancient hunter-gatherer group once came together there for important ceremonies and religious rituals—making it the world's oldest temple. It challenges our views about early human societies as it suggests that complex social structures and large, highly organized communal activities existed much earlier than previously believed. To date, only 5 percent of it has been excavated, so it may still have many secrets to reveal.

When it comes to Stonehenge, people associate it with a mysterious ancient structure. It provides an interesting view into the lives of people from the distant past. It was constructed much later, around 3000 BC and is somewhat smaller in scale. Today, only part of the original structure remains, but the ruins clearly show that it was composed of an inner and outer ring of stones. There were about 160 stones in total, many of which were 4 meters tall and 2 meters wide. Some of them were brought from over 480 kilometers away and must have taken substantial effort to transport. Archaeologists take the view that it was built for important ceremonial or religious reasons. Part of the evidence for this is that the stones in Stonehenge appear to align with the sunrise on the longest day of the year and the sunset on the shortest.

Stonehenge was __________.$r$, $r$["composed of a lot of stones hauled from the area very much close to its site", "made up of a lot of stones transported by using ancient people's innovative techniques.", "positioned in line with the sunrise during the longest day of the year.", "destroyed on a very smaller scale."]$r$::jsonb, $r$["positioned in line with the sunrise during the longest day of the year."]$r$::jsonb, $r$正確答案：(C)positioned in line with the sunrise during the longest day of the year.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "60-61"}$r$::jsonb, $r$0a22473af84e94351793cf2c49156c0ab4299cc1d8dffc0bafe821fa5b58a68c$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a22473af84e94351793cf2c49156c0ab4299cc1d8dffc0bafe821fa5b58a68c$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 62-66 題】
The Cia-Cia language, spoken by around 79,000 people in the Bau-Bau area of an Indonesia Island, Buton, employed Latin writing system for a long time. But there are no corresponding Latin phonetic alphabets given for the sounds 'pha' or 'ta' of Cia-Cia. Therefore, in 2009, the Korean alphabet, Hangul, was adopted by the Bau-Bau city government to help Cia-Cia speakers to transcribe their language. Due to the similarities of phonemes (the smallest units of speech that makes one word different from the other one) between two languages, the city government even tried to use Hangul in school. But there are no two totally identical languages in phonetic features in the world. The Cia-Cia vowels /i, e, o/ are equivalent to the Korean vowels /으/ ([ɯ]), /에/ ([e]), /오/ ([o]). But in the Cia-Cia language, the two Korean vowels /으/ ([ɯ]) and /어/ ([ə]) don't exist. The Cia-Cia vowel /u/ shares the similar phonetic features with the Korean one 우 ([u]). Compared with the Korean vowel /아/ ([a]), the Cia-Cia vowel /a/ is pronounced in the same oral cavity, but different tongue position. Besides, there are no double consonants in Korean. For Korean speakers, the vowel /—/ (/으/) ([ɯ]) should be added between these two consonants of loan words from other languages. (However, the vowel /—/ should be added to the front of the double consonants if their first consonant in the first syllable of a word is pronounced as /m/, /n/ or /ŋ/.) For example, when Korean speakers pronounced the English loan word "stress", they would pronounce it as '스트레스' [sitiresi] but double consonants exist in the Cia-Cia language. Hence, the problem lies in whether /—/ or /으/ ([ɯ]) should be inserted between double consonants in the Cia-Cia language. For example, in the Cia-Cia language the word pronounced as /mbu-le/ ("go home") should be transcribed as "음불레" ([im-bulle]) if Cia-Cia speakers transcribe it in Hangul like Korean speakers. In this case, '—' should be added to the front of the double consonants /m/ and /b/, based on Hangul. Moreover, if the initial sound of a word is a vowel in Hangul, the voiceless /°/ should be added to the front of this vowel. If so, this "new" phonetic transcription helps Cia-Cia speakers record how to pronounce their language but the pronunciation of some Cia-Cia words are likely to change as they are passed on from its old speakers to its young ones.

There are two tables showing us the corresponding transcription of Cia-Cia consonants and vowels in Hangul (Korean phonetic alphabet) and some examples of Cia-Cia words corresponding to Hangul. Try to answer the following questions (65 and 66) according to these two following tables.

Table 1 The Cia-Cia Hangul Phonetic Alphabet Corresponding to Hangul One
Consonants: /g/ ㄱ, /k/ ㅋ, /n/ ㄴ, /d/ ㄷ, /ɗ/ ㅌ, /t/ ㄸ, /r/ ㄹ, /l/ ㅀ, /m/ ㅁ, /b/ ㅂ, /β/ ㅃ, /ɓ/ ㅍ, /p/ ㅄ, /s/ ㅅ, /ʔ/ ㅇ, /ŋ/ ㅇ, /dʒ/ ㅈ, /tʃ/ ㅉ, /h/ ㅎ, /ɣ/ ㅋ
Vowels: /a/ ㅏ, /e/ ㅐ, /o/ ㅗ, /u/ ㅜ, /i/ ㅣ, (null) ㅡ

Table 2 Some Cia-Cia Words Corresponding to Hangul
/mbu-le/ [음불레] go home; /sopu/ [소 뿌] hug; /nanasi/ [나나시] pineapple; /uka/ [우까] also; /dise/, /ise/ [디세], [이세] one; /esi/ [에시] ice; /ŋko-io/ [은꼬오] squat; /ndo-ke/ (66) monkey

This passage refers mainly to __________.$r$, $r$["the acoustic relationship between the Cia-Cia language and Korean.", "the Cia-Cia language speakers borrowing from Korean writing transcription in recording their pronunciation.", "the analysis of the differences between Cia-Cia vowels and Korean ones.", "the comparison between Cia-Cia double consonants and Korean ones."]$r$::jsonb, $r$["the Cia-Cia language speakers borrowing from Korean writing transcription in recording their pronunciation."]$r$::jsonb, $r$正確答案：(B)the Cia-Cia language speakers borrowing from Korean writing transcription in recording their pronunciation.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "62-66"}$r$::jsonb, $r$90fc9a0d47c262bd1912dad6d89277c8ecfe1d88b52dfbdbb8959178d379c7cf$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$90fc9a0d47c262bd1912dad6d89277c8ecfe1d88b52dfbdbb8959178d379c7cf$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 62-66 題】
The Cia-Cia language, spoken by around 79,000 people in the Bau-Bau area of an Indonesia Island, Buton, employed Latin writing system for a long time. But there are no corresponding Latin phonetic alphabets given for the sounds 'pha' or 'ta' of Cia-Cia. Therefore, in 2009, the Korean alphabet, Hangul, was adopted by the Bau-Bau city government to help Cia-Cia speakers to transcribe their language. Due to the similarities of phonemes (the smallest units of speech that makes one word different from the other one) between two languages, the city government even tried to use Hangul in school. But there are no two totally identical languages in phonetic features in the world. The Cia-Cia vowels /i, e, o/ are equivalent to the Korean vowels /으/ ([ɯ]), /에/ ([e]), /오/ ([o]). But in the Cia-Cia language, the two Korean vowels /으/ ([ɯ]) and /어/ ([ə]) don't exist. The Cia-Cia vowel /u/ shares the similar phonetic features with the Korean one 우 ([u]). Compared with the Korean vowel /아/ ([a]), the Cia-Cia vowel /a/ is pronounced in the same oral cavity, but different tongue position. Besides, there are no double consonants in Korean. For Korean speakers, the vowel /—/ (/으/) ([ɯ]) should be added between these two consonants of loan words from other languages. (However, the vowel /—/ should be added to the front of the double consonants if their first consonant in the first syllable of a word is pronounced as /m/, /n/ or /ŋ/.) For example, when Korean speakers pronounced the English loan word "stress", they would pronounce it as '스트레스' [sitiresi] but double consonants exist in the Cia-Cia language. Hence, the problem lies in whether /—/ or /으/ ([ɯ]) should be inserted between double consonants in the Cia-Cia language. For example, in the Cia-Cia language the word pronounced as /mbu-le/ ("go home") should be transcribed as "음불레" ([im-bulle]) if Cia-Cia speakers transcribe it in Hangul like Korean speakers. In this case, '—' should be added to the front of the double consonants /m/ and /b/, based on Hangul. Moreover, if the initial sound of a word is a vowel in Hangul, the voiceless /°/ should be added to the front of this vowel. If so, this "new" phonetic transcription helps Cia-Cia speakers record how to pronounce their language but the pronunciation of some Cia-Cia words are likely to change as they are passed on from its old speakers to its young ones.

There are two tables showing us the corresponding transcription of Cia-Cia consonants and vowels in Hangul (Korean phonetic alphabet) and some examples of Cia-Cia words corresponding to Hangul. Try to answer the following questions (65 and 66) according to these two following tables.

Table 1 The Cia-Cia Hangul Phonetic Alphabet Corresponding to Hangul One
Consonants: /g/ ㄱ, /k/ ㅋ, /n/ ㄴ, /d/ ㄷ, /ɗ/ ㅌ, /t/ ㄸ, /r/ ㄹ, /l/ ㅀ, /m/ ㅁ, /b/ ㅂ, /β/ ㅃ, /ɓ/ ㅍ, /p/ ㅄ, /s/ ㅅ, /ʔ/ ㅇ, /ŋ/ ㅇ, /dʒ/ ㅈ, /tʃ/ ㅉ, /h/ ㅎ, /ɣ/ ㅋ
Vowels: /a/ ㅏ, /e/ ㅐ, /o/ ㅗ, /u/ ㅜ, /i/ ㅣ, (null) ㅡ

Table 2 Some Cia-Cia Words Corresponding to Hangul
/mbu-le/ [음불레] go home; /sopu/ [소 뿌] hug; /nanasi/ [나나시] pineapple; /uka/ [우까] also; /dise/, /ise/ [디세], [이세] one; /esi/ [에시] ice; /ŋko-io/ [은꼬오] squat; /ndo-ke/ (66) monkey

Cia-Cia speakers gave up transcribing their language in Latin phonetic alphabet because of __________.$r$, $r$["lacking some corresponding Latin phonetic alphabet for some Cia-Cia sounds", "Hangul being user-friendly for Cia-Cia speakers", "one of its city governments adopting Hangul.", "some subtle differences of some Latin vowels from those of Cia-Cia ones."]$r$::jsonb, $r$["lacking some corresponding Latin phonetic alphabet for some Cia-Cia sounds"]$r$::jsonb, $r$正確答案：(A)lacking some corresponding Latin phonetic alphabet for some Cia-Cia sounds。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "62-66"}$r$::jsonb, $r$00f72f36a207c5fc6e8d736fbf4152b29806d5dca41f3d34b2495091400149ad$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$00f72f36a207c5fc6e8d736fbf4152b29806d5dca41f3d34b2495091400149ad$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 62-66 題】
The Cia-Cia language, spoken by around 79,000 people in the Bau-Bau area of an Indonesia Island, Buton, employed Latin writing system for a long time. But there are no corresponding Latin phonetic alphabets given for the sounds 'pha' or 'ta' of Cia-Cia. Therefore, in 2009, the Korean alphabet, Hangul, was adopted by the Bau-Bau city government to help Cia-Cia speakers to transcribe their language. Due to the similarities of phonemes (the smallest units of speech that makes one word different from the other one) between two languages, the city government even tried to use Hangul in school. But there are no two totally identical languages in phonetic features in the world. The Cia-Cia vowels /i, e, o/ are equivalent to the Korean vowels /으/ ([ɯ]), /에/ ([e]), /오/ ([o]). But in the Cia-Cia language, the two Korean vowels /으/ ([ɯ]) and /어/ ([ə]) don't exist. The Cia-Cia vowel /u/ shares the similar phonetic features with the Korean one 우 ([u]). Compared with the Korean vowel /아/ ([a]), the Cia-Cia vowel /a/ is pronounced in the same oral cavity, but different tongue position. Besides, there are no double consonants in Korean. For Korean speakers, the vowel /—/ (/으/) ([ɯ]) should be added between these two consonants of loan words from other languages. (However, the vowel /—/ should be added to the front of the double consonants if their first consonant in the first syllable of a word is pronounced as /m/, /n/ or /ŋ/.) For example, when Korean speakers pronounced the English loan word "stress", they would pronounce it as '스트레스' [sitiresi] but double consonants exist in the Cia-Cia language. Hence, the problem lies in whether /—/ or /으/ ([ɯ]) should be inserted between double consonants in the Cia-Cia language. For example, in the Cia-Cia language the word pronounced as /mbu-le/ ("go home") should be transcribed as "음불레" ([im-bulle]) if Cia-Cia speakers transcribe it in Hangul like Korean speakers. In this case, '—' should be added to the front of the double consonants /m/ and /b/, based on Hangul. Moreover, if the initial sound of a word is a vowel in Hangul, the voiceless /°/ should be added to the front of this vowel. If so, this "new" phonetic transcription helps Cia-Cia speakers record how to pronounce their language but the pronunciation of some Cia-Cia words are likely to change as they are passed on from its old speakers to its young ones.

There are two tables showing us the corresponding transcription of Cia-Cia consonants and vowels in Hangul (Korean phonetic alphabet) and some examples of Cia-Cia words corresponding to Hangul. Try to answer the following questions (65 and 66) according to these two following tables.

Table 1 The Cia-Cia Hangul Phonetic Alphabet Corresponding to Hangul One
Consonants: /g/ ㄱ, /k/ ㅋ, /n/ ㄴ, /d/ ㄷ, /ɗ/ ㅌ, /t/ ㄸ, /r/ ㄹ, /l/ ㅀ, /m/ ㅁ, /b/ ㅂ, /β/ ㅃ, /ɓ/ ㅍ, /p/ ㅄ, /s/ ㅅ, /ʔ/ ㅇ, /ŋ/ ㅇ, /dʒ/ ㅈ, /tʃ/ ㅉ, /h/ ㅎ, /ɣ/ ㅋ
Vowels: /a/ ㅏ, /e/ ㅐ, /o/ ㅗ, /u/ ㅜ, /i/ ㅣ, (null) ㅡ

Table 2 Some Cia-Cia Words Corresponding to Hangul
/mbu-le/ [음불레] go home; /sopu/ [소 뿌] hug; /nanasi/ [나나시] pineapple; /uka/ [우까] also; /dise/, /ise/ [디세], [이세] one; /esi/ [에시] ice; /ŋko-io/ [은꼬오] squat; /ndo-ke/ (66) monkey

Which of the following statements is NOT true?$r$, $r$["Linguists found a lot of double consonants in Cia-Cia language.", "The vowel /e/ exists both in the Cia-Cia language and Korean.", "Like the Cia-Cia language, double consonants appear in Korean.", "Double consonants exist alone in some loan words in Korean."]$r$::jsonb, $r$["Like the Cia-Cia language, double consonants appear in Korean."]$r$::jsonb, $r$正確答案：(C)Like the Cia-Cia language, double consonants appear in Korean.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "62-66"}$r$::jsonb, $r$2ccf737d74810b541597ecc97666a2e213f768a9431a19e90d321290bcb67dd2$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ccf737d74810b541597ecc97666a2e213f768a9431a19e90d321290bcb67dd2$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 62-66 題】
The Cia-Cia language, spoken by around 79,000 people in the Bau-Bau area of an Indonesia Island, Buton, employed Latin writing system for a long time. But there are no corresponding Latin phonetic alphabets given for the sounds 'pha' or 'ta' of Cia-Cia. Therefore, in 2009, the Korean alphabet, Hangul, was adopted by the Bau-Bau city government to help Cia-Cia speakers to transcribe their language. Due to the similarities of phonemes (the smallest units of speech that makes one word different from the other one) between two languages, the city government even tried to use Hangul in school. But there are no two totally identical languages in phonetic features in the world. The Cia-Cia vowels /i, e, o/ are equivalent to the Korean vowels /으/ ([ɯ]), /에/ ([e]), /오/ ([o]). But in the Cia-Cia language, the two Korean vowels /으/ ([ɯ]) and /어/ ([ə]) don't exist. The Cia-Cia vowel /u/ shares the similar phonetic features with the Korean one 우 ([u]). Compared with the Korean vowel /아/ ([a]), the Cia-Cia vowel /a/ is pronounced in the same oral cavity, but different tongue position. Besides, there are no double consonants in Korean. For Korean speakers, the vowel /—/ (/으/) ([ɯ]) should be added between these two consonants of loan words from other languages. (However, the vowel /—/ should be added to the front of the double consonants if their first consonant in the first syllable of a word is pronounced as /m/, /n/ or /ŋ/.) For example, when Korean speakers pronounced the English loan word "stress", they would pronounce it as '스트레스' [sitiresi] but double consonants exist in the Cia-Cia language. Hence, the problem lies in whether /—/ or /으/ ([ɯ]) should be inserted between double consonants in the Cia-Cia language. For example, in the Cia-Cia language the word pronounced as /mbu-le/ ("go home") should be transcribed as "음불레" ([im-bulle]) if Cia-Cia speakers transcribe it in Hangul like Korean speakers. In this case, '—' should be added to the front of the double consonants /m/ and /b/, based on Hangul. Moreover, if the initial sound of a word is a vowel in Hangul, the voiceless /°/ should be added to the front of this vowel. If so, this "new" phonetic transcription helps Cia-Cia speakers record how to pronounce their language but the pronunciation of some Cia-Cia words are likely to change as they are passed on from its old speakers to its young ones.

There are two tables showing us the corresponding transcription of Cia-Cia consonants and vowels in Hangul (Korean phonetic alphabet) and some examples of Cia-Cia words corresponding to Hangul. Try to answer the following questions (65 and 66) according to these two following tables.

Table 1 The Cia-Cia Hangul Phonetic Alphabet Corresponding to Hangul One
Consonants: /g/ ㄱ, /k/ ㅋ, /n/ ㄴ, /d/ ㄷ, /ɗ/ ㅌ, /t/ ㄸ, /r/ ㄹ, /l/ ㅀ, /m/ ㅁ, /b/ ㅂ, /β/ ㅃ, /ɓ/ ㅍ, /p/ ㅄ, /s/ ㅅ, /ʔ/ ㅇ, /ŋ/ ㅇ, /dʒ/ ㅈ, /tʃ/ ㅉ, /h/ ㅎ, /ɣ/ ㅋ
Vowels: /a/ ㅏ, /e/ ㅐ, /o/ ㅗ, /u/ ㅜ, /i/ ㅣ, (null) ㅡ

Table 2 Some Cia-Cia Words Corresponding to Hangul
/mbu-le/ [음불레] go home; /sopu/ [소 뿌] hug; /nanasi/ [나나시] pineapple; /uka/ [우까] also; /dise/, /ise/ [디세], [이세] one; /esi/ [에시] ice; /ŋko-io/ [은꼬오] squat; /ndo-ke/ (66) monkey

According to these two tables and the passage above, which of the following statements is NOT true?$r$, $r$["If the first sound of a Korean word is /s/, there is no need to add /°/ in front of /s/.", "The sound /°/ should be added to the front of the first sound of a word in Korean if it is a vowel.", "Though the Cia-Cia language and Korean share the identical writing system, not all of the words of the two languages have the same phonetic features.", "Cia-Cia speakers retain all original phonetic features of all words in their language if they use Hangul to transcribe their language."]$r$::jsonb, $r$["Cia-Cia speakers retain all original phonetic features of all words in their language if they use Hangul to transcribe their language."]$r$::jsonb, $r$正確答案：(D)Cia-Cia speakers retain all original phonetic features of all words in their language if they use Hangul to transcribe their language.。$r$, $r${"paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "62-66"}$r$::jsonb, $r$b6173a77d63c2fd5a9830b31a48622174d87b5ce6e6776575ff26e04d67cd5fd$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b6173a77d63c2fd5a9830b31a48622174d87b5ce6e6776575ff26e04d67cd5fd$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 62-66 題】
The Cia-Cia language, spoken by around 79,000 people in the Bau-Bau area of an Indonesia Island, Buton, employed Latin writing system for a long time. But there are no corresponding Latin phonetic alphabets given for the sounds 'pha' or 'ta' of Cia-Cia. Therefore, in 2009, the Korean alphabet, Hangul, was adopted by the Bau-Bau city government to help Cia-Cia speakers to transcribe their language. Due to the similarities of phonemes (the smallest units of speech that makes one word different from the other one) between two languages, the city government even tried to use Hangul in school. But there are no two totally identical languages in phonetic features in the world. The Cia-Cia vowels /i, e, o/ are equivalent to the Korean vowels /으/ ([ɯ]), /에/ ([e]), /오/ ([o]). But in the Cia-Cia language, the two Korean vowels /으/ ([ɯ]) and /어/ ([ə]) don't exist. The Cia-Cia vowel /u/ shares the similar phonetic features with the Korean one 우 ([u]). Compared with the Korean vowel /아/ ([a]), the Cia-Cia vowel /a/ is pronounced in the same oral cavity, but different tongue position. Besides, there are no double consonants in Korean. For Korean speakers, the vowel /—/ (/으/) ([ɯ]) should be added between these two consonants of loan words from other languages. (However, the vowel /—/ should be added to the front of the double consonants if their first consonant in the first syllable of a word is pronounced as /m/, /n/ or /ŋ/.) For example, when Korean speakers pronounced the English loan word "stress", they would pronounce it as '스트레스' [sitiresi] but double consonants exist in the Cia-Cia language. Hence, the problem lies in whether /—/ or /으/ ([ɯ]) should be inserted between double consonants in the Cia-Cia language. For example, in the Cia-Cia language the word pronounced as /mbu-le/ ("go home") should be transcribed as "음불레" ([im-bulle]) if Cia-Cia speakers transcribe it in Hangul like Korean speakers. In this case, '—' should be added to the front of the double consonants /m/ and /b/, based on Hangul. Moreover, if the initial sound of a word is a vowel in Hangul, the voiceless /°/ should be added to the front of this vowel. If so, this "new" phonetic transcription helps Cia-Cia speakers record how to pronounce their language but the pronunciation of some Cia-Cia words are likely to change as they are passed on from its old speakers to its young ones.

There are two tables showing us the corresponding transcription of Cia-Cia consonants and vowels in Hangul (Korean phonetic alphabet) and some examples of Cia-Cia words corresponding to Hangul. Try to answer the following questions (65 and 66) according to these two following tables.

Table 1 The Cia-Cia Hangul Phonetic Alphabet Corresponding to Hangul One
Consonants: /g/ ㄱ, /k/ ㅋ, /n/ ㄴ, /d/ ㄷ, /ɗ/ ㅌ, /t/ ㄸ, /r/ ㄹ, /l/ ㅀ, /m/ ㅁ, /b/ ㅂ, /β/ ㅃ, /ɓ/ ㅍ, /p/ ㅄ, /s/ ㅅ, /ʔ/ ㅇ, /ŋ/ ㅇ, /dʒ/ ㅈ, /tʃ/ ㅉ, /h/ ㅎ, /ɣ/ ㅋ
Vowels: /a/ ㅏ, /e/ ㅐ, /o/ ㅗ, /u/ ㅜ, /i/ ㅣ, (null) ㅡ

Table 2 Some Cia-Cia Words Corresponding to Hangul
/mbu-le/ [음불레] go home; /sopu/ [소 뿌] hug; /nanasi/ [나나시] pineapple; /uka/ [우까] also; /dise/, /ise/ [디세], [이세] one; /esi/ [에시] ice; /ŋko-io/ [은꼬오] squat; /ndo-ke/ (66) monkey

Try to write down the corresponding Hangul of the Cia-Cia word in the blank (66) of the Table 2 as follows: / ＿＿＿＿ /$r$, $r$[]$r$::jsonb, $r$["은도께", "ㅇㅡㄴㄷㅗㄲㅔ"]$r$::jsonb, $r$正確答案：은도께 / ㅇㅡㄴㄷㅗㄲㅔ。$r$, $r${"blanks": [{"hint": "(66)", "points": 2, "answers": ["은도께", "ㅇㅡㄴㄷㅗㄲㅔ"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2", "group": "62-66"}$r$::jsonb, $r$449f4b2ab1df1982307c094ded44f22a35e3598db052fd7000cc18816c396513$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$449f4b2ab1df1982307c094ded44f22a35e3598db052fd7000cc18816c396513$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The CEO of this major company made ＿＿＿＿ preparations for his wedding ceremony, hoping that his wife-to-be had a wonderful one.$r$, $r$[]$r$::jsonb, $r$["elaborate"]$r$::jsonb, $r$正確答案：elaborate。$r$, $r${"blanks": [{"hint": "el_____e", "points": 1, "answers": ["elaborate"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$e07b1b7c9e5a8bfdc611407f1e8365522a7640923de5568022842d4deec32359$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e07b1b7c9e5a8bfdc611407f1e8365522a7640923de5568022842d4deec32359$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The agent of the camera promised to give one more year of ＿＿＿＿ for their latest one and the buyers of their products will get the service of two years of no-charge maintenance.$r$, $r$[]$r$::jsonb, $r$["guarantee"]$r$::jsonb, $r$正確答案：guarantee。$r$, $r${"blanks": [{"hint": "g_____e", "points": 1, "answers": ["guarantee"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$3076f3299ed6e11a9e5863eac3f80731f8baf46bee63bf1ac32f48f1a36c9d65$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3076f3299ed6e11a9e5863eac3f80731f8baf46bee63bf1ac32f48f1a36c9d65$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ of this community came from different provinces of Chinese Mainland and there are some restaurants some of them run serving various kinds of cuisine.$r$, $r$[]$r$::jsonb, $r$["immigrants"]$r$::jsonb, $r$正確答案：immigrants。$r$, $r${"blanks": [{"hint": "i_____ts", "points": 1, "answers": ["immigrants"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$bb5eec1560b80df541665deb401c39a97f3268c7b442cd3fd60185a76d476d5a$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bb5eec1560b80df541665deb401c39a97f3268c7b442cd3fd60185a76d476d5a$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$During the age of discovery, some ＿＿＿＿ heroes made an exploration of "new" continents and those Europeans explorers discovered two American continents. (adventurous)$r$, $r$[]$r$::jsonb, $r$["adventurous"]$r$::jsonb, $r$正確答案：adventurous。$r$, $r${"blanks": [{"hint": "ad_____s", "points": 1, "answers": ["adventurous"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$e77f6ace0bb4d65a9350a69b4260739aa3d31f9857fff25490dba530cabbb307$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e77f6ace0bb4d65a9350a69b4260739aa3d31f9857fff25490dba530cabbb307$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In the movies where the leading actors show their martial skills, they are often the heroes with so ＿＿＿＿ a heart.$r$, $r$[]$r$::jsonb, $r$["compassionate"]$r$::jsonb, $r$正確答案：compassionate。$r$, $r${"blanks": [{"hint": "c_____e", "points": 1, "answers": ["compassionate"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$fdff0a8a124c01123f20cfa028555491b319f4b39cc97be85848607adadec784$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fdff0a8a124c01123f20cfa028555491b319f4b39cc97be85848607adadec784$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Brahmaputra River flooded Bangladesh in 1974 and many people there suffere ＿＿＿＿ due to severe shortage of food.$r$, $r$[]$r$::jsonb, $r$["starvation"]$r$::jsonb, $r$正確答案：starvation。$r$, $r${"blanks": [{"hint": "s_____n", "points": 1, "answers": ["starvation"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$402008095df16e07e35ebd35038efd75937d23f2a8cfba0f4433eeaac44836cc$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$402008095df16e07e35ebd35038efd75937d23f2a8cfba0f4433eeaac44836cc$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In Taiwan, some young men are ＿＿＿＿ to continue serving in the army after finishing in the mandatory military service.$r$, $r$[]$r$::jsonb, $r$["recruited"]$r$::jsonb, $r$正確答案：recruited。$r$, $r${"blanks": [{"hint": "r_____ted", "points": 1, "answers": ["recruited"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$5b274ac8421589088444d1a3945d1e0997e07411259e39082ce2aecd05e357ea$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5b274ac8421589088444d1a3945d1e0997e07411259e39082ce2aecd05e357ea$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In many countries, people who ＿＿＿＿ heroin will be sentenced to death.$r$, $r$[]$r$::jsonb, $r$["smuggle"]$r$::jsonb, $r$正確答案：smuggle。$r$, $r${"blanks": [{"hint": "sm_____e", "points": 1, "answers": ["smuggle"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$4db6f16373e875c419c262d85ea11c3d197aa84bd5f07fdfe900907dc4743e00$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4db6f16373e875c419c262d85ea11c3d197aa84bd5f07fdfe900907dc4743e00$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$He found his key lost and tried to ＿＿＿＿ his steps, searching for it.$r$, $r$[]$r$::jsonb, $r$["retrace"]$r$::jsonb, $r$正確答案：retrace。$r$, $r${"blanks": [{"hint": "r_____e", "points": 1, "answers": ["retrace"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$beeb04aec77d2616098799ffcfb5ddfd15362964bb7063316b52ea2809ca8f04$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$beeb04aec77d2616098799ffcfb5ddfd15362964bb7063316b52ea2809ca8f04$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$A change of marketing ＿＿＿＿ was needed after two consecutive seasons of slow sale of his products.$r$, $r$[]$r$::jsonb, $r$["tactic"]$r$::jsonb, $r$正確答案：tactic。$r$, $r${"blanks": [{"hint": "ta_____c", "points": 1, "answers": ["tactic"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$ca1e56c92e864e55c21610ae8cdcc54a62d56c6d5f51771004d77466e9c48eb9$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca1e56c92e864e55c21610ae8cdcc54a62d56c6d5f51771004d77466e9c48eb9$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The authority concerned came up with a new ＿＿＿＿ for trash, especially for disused plastic products, which will be recycled by some companies.$r$, $r$[]$r$::jsonb, $r$["scheme"]$r$::jsonb, $r$正確答案：scheme。$r$, $r${"blanks": [{"hint": "s_____e", "points": 1, "answers": ["scheme"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$1baeb1c7a8c6545e73e77b7537ef9fcd30da9d9669550b11628c64b0cb50b913$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1baeb1c7a8c6545e73e77b7537ef9fcd30da9d9669550b11628c64b0cb50b913$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Our boss announced that in our company a rookie would carry on a new plan and we thought this promising young man would spread ＿＿＿＿ a ＿＿＿＿.
我們老闆宣布公司裡一位新人將要執行一個新計畫 我們認為這位有前途的年輕人將大展身手$r$, $r$[]$r$::jsonb, $r$["his", "wings"]$r$::jsonb, $r$正確答案：his / wings。$r$, $r${"blanks": [{"hint": "a", "points": 0.5, "answers": ["his"]}, {"hint": "a", "points": 0.5, "answers": ["wings"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$047881b9401b3d27257093b08359f69e82a6357a6d50fc95150d6e2ccbbc4d20$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$047881b9401b3d27257093b08359f69e82a6357a6d50fc95150d6e2ccbbc4d20$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$This young man was originally thought to work in this major corporation ＿＿＿＿ wings
這位年輕人原本被認為為靠父母的庇護進入這家大企業$r$, $r$[]$r$::jsonb, $r$["under his parents'"]$r$::jsonb, $r$正確答案：under his parents'。$r$, $r${"blanks": [{"hint": "b", "points": 1, "answers": ["under his parents'"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$2dcac380d78df2eba4933d7c2784730db3f8309999a88b66fa4ab44f048f72fd$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2dcac380d78df2eba4933d7c2784730db3f8309999a88b66fa4ab44f048f72fd$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$His coworkers changed their impressions on him from ＿＿＿＿ due to his excellent command in English and his high EQ.
他的同事由於他傑出的英文能力及高 EQ 微頭徹尾對其改變印象$r$, $r$[]$r$::jsonb, $r$["top to bottom"]$r$::jsonb, $r$正確答案：top to bottom。$r$, $r${"blanks": [{"hint": "c", "points": 1, "answers": ["top to bottom"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a6963d1b4bdf22f187757d97750c99697b454fd82246b4ec91acf3758be011e6$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a6963d1b4bdf22f187757d97750c99697b454fd82246b4ec91acf3758be011e6$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$He told his colleagues that all of them were ＿＿＿＿ in achieving their goals.
他告訴同事 所有的人在達成目標上 都在同一條船上$r$, $r$[]$r$::jsonb, $r$["in the same boat"]$r$::jsonb, $r$正確答案：in the same boat。$r$, $r${"blanks": [{"hint": "d", "points": 1, "answers": ["in the same boat"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$7bfd408de5f7e2d3dfe3e1efa734ceaae9152357e2207d929fc9f2314da196c3$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7bfd408de5f7e2d3dfe3e1efa734ceaae9152357e2207d929fc9f2314da196c3$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$At the same time more profits would ＿＿＿＿ with the result of this task.
同時 更多的利益會隨著此次任務的結果 伴隨而來$r$, $r$[]$r$::jsonb, $r$["come"]$r$::jsonb, $r$正確答案：come。$r$, $r${"blanks": [{"hint": "e", "points": 1, "answers": ["come"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6de6a0a26144ea4e846f04cced02167a7391965aa23344c48e9f986f56e3f311$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6de6a0a26144ea4e846f04cced02167a7391965aa23344c48e9f986f56e3f311$r$);

-- Q83
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$＿＿＿＿ he was, he still needed the teamwork with others in this difficult task.
雖然他很有潛力 他在此次困難的任務中 仍然需要和其他人的團隊精神$r$, $r$[]$r$::jsonb, $r$["Potential as", "Potential though"]$r$::jsonb, $r$正確答案：Potential as / Potential though。$r$, $r${"blanks": [{"hint": "f", "points": 1, "answers": ["Potential as", "Potential though"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$79b0c5be503825853d353501d71a6067436daa5d7161e76fbe27a249d119fe57$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$79b0c5be503825853d353501d71a6067436daa5d7161e76fbe27a249d119fe57$r$);

-- Q84
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Thus, the guy who was originally a fish ＿＿＿＿ started to have a promising future.
因此 這個原本在陌生環境中不得其所的人開始有遠大的未來$r$, $r$[]$r$::jsonb, $r$["out of water"]$r$::jsonb, $r$正確答案：out of water。$r$, $r${"blanks": [{"hint": "g", "points": 1, "answers": ["out of water"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$f5ae2c87aa8dc9ccede859e8466ebb235e8add35680b15f76e5e38c7e77168fd$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f5ae2c87aa8dc9ccede859e8466ebb235e8add35680b15f76e5e38c7e77168fd$r$);

-- Q85
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$As soon as he found his coworkers cooperative, he ＿＿＿＿.
一看到同事合作 他才鬆了一口氣$r$, $r$[]$r$::jsonb, $r$["breathed a sigh of relief"]$r$::jsonb, $r$正確答案：breathed a sigh of relief。$r$, $r${"blanks": [{"hint": "h", "points": 1, "answers": ["breathed a sigh of relief"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$9e9ba80f47291f85e9635dd529669eb86b9c0297fc5283581ec87e33fc4d7361$r$, now() + (84 * interval '1 second'), now() + (84 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9e9ba80f47291f85e9635dd529669eb86b9c0297fc5283581ec87e33fc4d7361$r$);

-- Q86
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$He once ＿＿＿＿ many foreign friends and that's why he mastered English.
他曾收留[接待]很多外國朋友 這就是他精通英文的理由$r$, $r$[]$r$::jsonb, $r$["took in"]$r$::jsonb, $r$正確答案：took in。$r$, $r${"blanks": [{"hint": "i", "points": 1, "answers": ["took in"]}], "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$0dd23de429ea613c8fc322fe0b54247bd81555de29f0bba26c77ac98a343f140$r$, now() + (85 * interval '1 second'), now() + (85 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0dd23de429ea613c8fc322fe0b54247bd81555de29f0bba26c77ac98a343f140$r$);

-- Q87
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$B4 L4-6、R2；雜誌 All+ 3號 U14/4月號 Unit 3 6 8 9 13；單字書 Level 4 Unit 12-15$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$假定昨天他過馬路時沒有戴耳機聽音樂，以致於音樂蓋過車聲，他就不會被車撞到。 3%

_____________________________________________________________________$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$If yesterday he hadn't worn an earphone to listen to music so that music drowned out the noise from cars when he crossed the street, he would not have been hit by a car.$r$, $r${"referenceAnswer": "If yesterday he hadn't worn an earphone to listen to music so that music drowned out the noise from cars when he crossed the street, he would not have been hit by a car.", "maxPoints": 4, "paperNumber": "112-2", "paper": "高二 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$2a3e736441ce674897211f8a6d85ba818b9bde9522545014b36934f6c276a124$r$, now() + (86 * interval '1 second'), now() + (86 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2a3e736441ce674897211f8a6d85ba818b9bde9522545014b36934f6c276a124$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0e1daea425da88a0c499beadccbfc1db870af85cf587956573046484d5e8842a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$25aed63a79d3d5eb664226c404bbb599007bc4609183c59cc1c288b37e4dc060$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$98ffcbaffe95a78f464ce550d63dea02e39aed5639d528869ca9ddb2708ef2b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$76c7b90a5b000e1f80471ac2bb70c670f9940bf330d961126a911340f29a5b6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8837f9bee4f0a43499700a40514409ed9f83bf31d7d9ddd9597d8f811319e903$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fcf3789ae5d2caf1666724be92e32f794c2ae49e4794c2298122cd80797e36af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6b8219b23719dc53fda11efe76b377a1febec05cf6373b63ffc657d3417b3747$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d9095c55f708ccb8b8501680dd64ceeb0289b35d4f2df66876e3cd939a5a84dc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f402421f6778b724a7df9db46f8f8d3e6d4d24a70dd1e2edf0ad99d32dab85b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f3241d7d097acfae037d90d4008e07046021f61176c7aeed25274fe87b5007c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2fd09cab5539ea73dbee22b1b2a89bc3c65fb1d06b6b3b322be016fb83cbbf2d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$137b3f25a7999b630bc9dc00a89b4078eec58d51c39672923808048c74d4fe1a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2fc5b578d4b4b7195027acc1db6c277bc3ebb84dd45b6ebae208fc1f0643e0f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0fd7582459754b033b813795b6b05ea8a628b0d3f48185c6b41270abed032c8c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0c183eb74162ae4ddcfd82cd196005f0feaace2f35b29bf0a4ee512485a7b089$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$60686be89d1065ba35fed2853f845ae0c4f945df332924d56e75a2642a3c421e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2409132961d61fda2012bbcbaee95991589b77526d9b81e3ceba4ae96fee2334$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a327e37ac5a1641a9a09f2cdc7b922f6a5fc7cbae06dee2ec86b8f4ff6345d9c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$db34bf209e72dc190b60ae7002d3b0edf74e7ae474fdd80c8bd9c498189bc3ac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea02e84a7efb025d7e4e8a5046be527c034ea39bc3c477aa4c4151572006de6a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8d8a229e6680c3eace9881ae5dc86dd0217c050968670f8ac96f511ca0a502dc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2773ab1839a6c76362ae261a10247c53f6999567efea659f690698a7cb496aa7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$05727dbf4f2eaf4e91fc9019ff41225b7f403ff44ab28255d7bf3a3ef04dc9df$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bc45e80b03fa666b140d1d7277736f7bfe4c59e742e4886eb26a635b52eebc1e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a29a7c0f1845b47c3bcf50746b436e4abc75c831e67cc4dc312314d919a9c61c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d25830a87a2c2681978c56d47ec652986288d4ec3c918b2a9e0cfd9297ae020e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$776475494fc779e5021ced66587bda0f668fc67f9494116fe4004f45c51ea4cc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ac98c60b26bdf361f3261223a020ec3ff976481c7481e998e7cbfe1e2e529849$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$430fc919b3acb8a9bdc0c87cb2cb27934f649499cc262d29b5387221c64291bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d9781d61cd93c7ea8e0065a59adbc2f522030fcb68b5bf93af334f0238857ded$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3435c21d0da6023eb6b0e7ec88f045f4bfbb8ea638e2c3dd4fd9f1f4b1eecb5c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ecfe0552bada7489547d2a061383f3653b77ff96a0e406244f426e5ddf4c98da$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ee0f8a637a8f43da8cc587ad0ca32db92150c167ce3cfb97af4d286fd1de2540$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4d53fba7468d564a5f0a0c996bc3f5f8162c758b137d650a43ab7773c0143ce7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$987cbe7fbf6e3e5c3b8f16386865a198609ce14d9292c17f6f12dd401816ff16$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0c702286873004982fb89ef57bbd63b13c4159591810945efc330e486dc5198c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c9826b1d9bbb57f63b2dd3305368ca36235e4ec3a5460a05e8d8bacf009ea821$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$96f14dce1c48b9d55eb9c7e4927e575a93994c060bcaadd85859d51e6ebe1eaa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f0d9caea02c89b08fed624ac3264f8f0b38a1ebe730bbb6e492190cd0e203313$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fa0116a75c6dc391f0ef43d8969a6baf3ddae3149ba8c4a67ef9e5c6fd284c00$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c7f7fc2499fecb4c8d6653f2a5c3622c2804ecf07e23fea2eb3ad9cb69f6bfa6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8c56150bed8476c928e0fcc77f81741845bf3b2ca5ff14e576543d98310797f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3b397cc963d10c100a59c3bdae6a62452e9b6d6ddd5b981172cb1940bf06edbe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bcac30713137e9c4df55d676d19cdd15d228da52b783ed0bdea694944ea82bd0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$79a85b5141196935a7d97b633ba0c8422d9f75fe440ba5595e837ba87411267d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9ce0230c355f7df5ceed715576ea6eb2cc12a07f7e30f5cdedf58b00c5bbae33$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$746173c4b2f66e721a82cdb7fb4b413596f8b46616de0fe6671dd824b82fb7e3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8a38171fa92b47f312237967cf52cc8219bd5f7650a5e8bd36c9503129b33198$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f7d6e9c861bd1d26b6937a88fe6f3020591c7a2fea4b99a5fbd7571e7126eee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5bb6c782c7dfb2a635f5be55054c998f6e46bba74bc254bb0cb9fb3c90185190$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0e23b6bb364bdef637d690246eb6919a00ff313a3d4490e73ccd7b8fa75f8e35$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cffb6d9ad1ad6e69e9736bf0d2538a1155c1af446f45cc28c6d4b48f90636c23$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9cf16266220c0609f1111761823e623785082c462119656a60c4122ece95a96c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$244532f2ab7606a499c587cb4b569234462f796579a3ac6ec6b87b7c242c0799$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10f4120bbc1270f69c1ba07b42697163e199625da81dacf0307f8e3d82141390$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$16048da00c9f7d0bb39be61522de507bf460be102560da0286a9aedb6885aac5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c6c45ed109fc220734395dbcab66ef237afc8842618ecdacfa63bc9b9ad9f855$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3ad2ac56389ab484ae880be7ba7bc5805c083a97729fda6f4bfb0682039c3e8a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b6db8f741922d574df234c500b1ead1dffb9477c0966136386d3629775cc62cf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0f166bac8f607b5eef38e7928d5d215e4a8c2150f39590a2553bf13956248819$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a22473af84e94351793cf2c49156c0ab4299cc1d8dffc0bafe821fa5b58a68c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$90fc9a0d47c262bd1912dad6d89277c8ecfe1d88b52dfbdbb8959178d379c7cf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$00f72f36a207c5fc6e8d736fbf4152b29806d5dca41f3d34b2495091400149ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ccf737d74810b541597ecc97666a2e213f768a9431a19e90d321290bcb67dd2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b6173a77d63c2fd5a9830b31a48622174d87b5ce6e6776575ff26e04d67cd5fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$449f4b2ab1df1982307c094ded44f22a35e3598db052fd7000cc18816c396513$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e07b1b7c9e5a8bfdc611407f1e8365522a7640923de5568022842d4deec32359$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3076f3299ed6e11a9e5863eac3f80731f8baf46bee63bf1ac32f48f1a36c9d65$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bb5eec1560b80df541665deb401c39a97f3268c7b442cd3fd60185a76d476d5a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e77f6ace0bb4d65a9350a69b4260739aa3d31f9857fff25490dba530cabbb307$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fdff0a8a124c01123f20cfa028555491b319f4b39cc97be85848607adadec784$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$402008095df16e07e35ebd35038efd75937d23f2a8cfba0f4433eeaac44836cc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5b274ac8421589088444d1a3945d1e0997e07411259e39082ce2aecd05e357ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4db6f16373e875c419c262d85ea11c3d197aa84bd5f07fdfe900907dc4743e00$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$beeb04aec77d2616098799ffcfb5ddfd15362964bb7063316b52ea2809ca8f04$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca1e56c92e864e55c21610ae8cdcc54a62d56c6d5f51771004d77466e9c48eb9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1baeb1c7a8c6545e73e77b7537ef9fcd30da9d9669550b11628c64b0cb50b913$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$047881b9401b3d27257093b08359f69e82a6357a6d50fc95150d6e2ccbbc4d20$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2dcac380d78df2eba4933d7c2784730db3f8309999a88b66fa4ab44f048f72fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a6963d1b4bdf22f187757d97750c99697b454fd82246b4ec91acf3758be011e6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7bfd408de5f7e2d3dfe3e1efa734ceaae9152357e2207d929fc9f2314da196c3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6de6a0a26144ea4e846f04cced02167a7391965aa23344c48e9f986f56e3f311$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$79b0c5be503825853d353501d71a6067436daa5d7161e76fbe27a249d119fe57$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f5ae2c87aa8dc9ccede859e8466ebb235e8add35680b15f76e5e38c7e77168fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e9ba80f47291f85e9635dd529669eb86b9c0297fc5283581ec87e33fc4d7361$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0dd23de429ea613c8fc322fe0b54247bd81555de29f0bba26c77ac98a343f140$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$a5e33e1c-7d6a-4fd0-aef4-518845644086$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:645cb157-9d1a-4d3c-b542-e68b338658ec", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2a3e736441ce674897211f8a6d85ba818b9bde9522545014b36934f6c276a124$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0e1daea425da88a0c499beadccbfc1db870af85cf587956573046484d5e8842a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$25aed63a79d3d5eb664226c404bbb599007bc4609183c59cc1c288b37e4dc060$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$98ffcbaffe95a78f464ce550d63dea02e39aed5639d528869ca9ddb2708ef2b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$76c7b90a5b000e1f80471ac2bb70c670f9940bf330d961126a911340f29a5b6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8837f9bee4f0a43499700a40514409ed9f83bf31d7d9ddd9597d8f811319e903$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fcf3789ae5d2caf1666724be92e32f794c2ae49e4794c2298122cd80797e36af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6b8219b23719dc53fda11efe76b377a1febec05cf6373b63ffc657d3417b3747$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d9095c55f708ccb8b8501680dd64ceeb0289b35d4f2df66876e3cd939a5a84dc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f402421f6778b724a7df9db46f8f8d3e6d4d24a70dd1e2edf0ad99d32dab85b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f3241d7d097acfae037d90d4008e07046021f61176c7aeed25274fe87b5007c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2fd09cab5539ea73dbee22b1b2a89bc3c65fb1d06b6b3b322be016fb83cbbf2d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$137b3f25a7999b630bc9dc00a89b4078eec58d51c39672923808048c74d4fe1a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2fc5b578d4b4b7195027acc1db6c277bc3ebb84dd45b6ebae208fc1f0643e0f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0fd7582459754b033b813795b6b05ea8a628b0d3f48185c6b41270abed032c8c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0c183eb74162ae4ddcfd82cd196005f0feaace2f35b29bf0a4ee512485a7b089$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$60686be89d1065ba35fed2853f845ae0c4f945df332924d56e75a2642a3c421e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2409132961d61fda2012bbcbaee95991589b77526d9b81e3ceba4ae96fee2334$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a327e37ac5a1641a9a09f2cdc7b922f6a5fc7cbae06dee2ec86b8f4ff6345d9c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$db34bf209e72dc190b60ae7002d3b0edf74e7ae474fdd80c8bd9c498189bc3ac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea02e84a7efb025d7e4e8a5046be527c034ea39bc3c477aa4c4151572006de6a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8d8a229e6680c3eace9881ae5dc86dd0217c050968670f8ac96f511ca0a502dc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2773ab1839a6c76362ae261a10247c53f6999567efea659f690698a7cb496aa7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$05727dbf4f2eaf4e91fc9019ff41225b7f403ff44ab28255d7bf3a3ef04dc9df$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bc45e80b03fa666b140d1d7277736f7bfe4c59e742e4886eb26a635b52eebc1e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a29a7c0f1845b47c3bcf50746b436e4abc75c831e67cc4dc312314d919a9c61c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d25830a87a2c2681978c56d47ec652986288d4ec3c918b2a9e0cfd9297ae020e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$776475494fc779e5021ced66587bda0f668fc67f9494116fe4004f45c51ea4cc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ac98c60b26bdf361f3261223a020ec3ff976481c7481e998e7cbfe1e2e529849$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$430fc919b3acb8a9bdc0c87cb2cb27934f649499cc262d29b5387221c64291bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d9781d61cd93c7ea8e0065a59adbc2f522030fcb68b5bf93af334f0238857ded$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3435c21d0da6023eb6b0e7ec88f045f4bfbb8ea638e2c3dd4fd9f1f4b1eecb5c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ecfe0552bada7489547d2a061383f3653b77ff96a0e406244f426e5ddf4c98da$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ee0f8a637a8f43da8cc587ad0ca32db92150c167ce3cfb97af4d286fd1de2540$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4d53fba7468d564a5f0a0c996bc3f5f8162c758b137d650a43ab7773c0143ce7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$987cbe7fbf6e3e5c3b8f16386865a198609ce14d9292c17f6f12dd401816ff16$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0c702286873004982fb89ef57bbd63b13c4159591810945efc330e486dc5198c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c9826b1d9bbb57f63b2dd3305368ca36235e4ec3a5460a05e8d8bacf009ea821$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$96f14dce1c48b9d55eb9c7e4927e575a93994c060bcaadd85859d51e6ebe1eaa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f0d9caea02c89b08fed624ac3264f8f0b38a1ebe730bbb6e492190cd0e203313$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fa0116a75c6dc391f0ef43d8969a6baf3ddae3149ba8c4a67ef9e5c6fd284c00$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c7f7fc2499fecb4c8d6653f2a5c3622c2804ecf07e23fea2eb3ad9cb69f6bfa6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8c56150bed8476c928e0fcc77f81741845bf3b2ca5ff14e576543d98310797f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3b397cc963d10c100a59c3bdae6a62452e9b6d6ddd5b981172cb1940bf06edbe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bcac30713137e9c4df55d676d19cdd15d228da52b783ed0bdea694944ea82bd0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$79a85b5141196935a7d97b633ba0c8422d9f75fe440ba5595e837ba87411267d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9ce0230c355f7df5ceed715576ea6eb2cc12a07f7e30f5cdedf58b00c5bbae33$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$746173c4b2f66e721a82cdb7fb4b413596f8b46616de0fe6671dd824b82fb7e3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8a38171fa92b47f312237967cf52cc8219bd5f7650a5e8bd36c9503129b33198$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f7d6e9c861bd1d26b6937a88fe6f3020591c7a2fea4b99a5fbd7571e7126eee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5bb6c782c7dfb2a635f5be55054c998f6e46bba74bc254bb0cb9fb3c90185190$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0e23b6bb364bdef637d690246eb6919a00ff313a3d4490e73ccd7b8fa75f8e35$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cffb6d9ad1ad6e69e9736bf0d2538a1155c1af446f45cc28c6d4b48f90636c23$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9cf16266220c0609f1111761823e623785082c462119656a60c4122ece95a96c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$244532f2ab7606a499c587cb4b569234462f796579a3ac6ec6b87b7c242c0799$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10f4120bbc1270f69c1ba07b42697163e199625da81dacf0307f8e3d82141390$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$16048da00c9f7d0bb39be61522de507bf460be102560da0286a9aedb6885aac5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c6c45ed109fc220734395dbcab66ef237afc8842618ecdacfa63bc9b9ad9f855$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3ad2ac56389ab484ae880be7ba7bc5805c083a97729fda6f4bfb0682039c3e8a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b6db8f741922d574df234c500b1ead1dffb9477c0966136386d3629775cc62cf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0f166bac8f607b5eef38e7928d5d215e4a8c2150f39590a2553bf13956248819$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a22473af84e94351793cf2c49156c0ab4299cc1d8dffc0bafe821fa5b58a68c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$90fc9a0d47c262bd1912dad6d89277c8ecfe1d88b52dfbdbb8959178d379c7cf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$00f72f36a207c5fc6e8d736fbf4152b29806d5dca41f3d34b2495091400149ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ccf737d74810b541597ecc97666a2e213f768a9431a19e90d321290bcb67dd2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b6173a77d63c2fd5a9830b31a48622174d87b5ce6e6776575ff26e04d67cd5fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$449f4b2ab1df1982307c094ded44f22a35e3598db052fd7000cc18816c396513$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e07b1b7c9e5a8bfdc611407f1e8365522a7640923de5568022842d4deec32359$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3076f3299ed6e11a9e5863eac3f80731f8baf46bee63bf1ac32f48f1a36c9d65$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bb5eec1560b80df541665deb401c39a97f3268c7b442cd3fd60185a76d476d5a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e77f6ace0bb4d65a9350a69b4260739aa3d31f9857fff25490dba530cabbb307$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fdff0a8a124c01123f20cfa028555491b319f4b39cc97be85848607adadec784$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$402008095df16e07e35ebd35038efd75937d23f2a8cfba0f4433eeaac44836cc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5b274ac8421589088444d1a3945d1e0997e07411259e39082ce2aecd05e357ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4db6f16373e875c419c262d85ea11c3d197aa84bd5f07fdfe900907dc4743e00$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$beeb04aec77d2616098799ffcfb5ddfd15362964bb7063316b52ea2809ca8f04$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca1e56c92e864e55c21610ae8cdcc54a62d56c6d5f51771004d77466e9c48eb9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1baeb1c7a8c6545e73e77b7537ef9fcd30da9d9669550b11628c64b0cb50b913$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$047881b9401b3d27257093b08359f69e82a6357a6d50fc95150d6e2ccbbc4d20$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2dcac380d78df2eba4933d7c2784730db3f8309999a88b66fa4ab44f048f72fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a6963d1b4bdf22f187757d97750c99697b454fd82246b4ec91acf3758be011e6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7bfd408de5f7e2d3dfe3e1efa734ceaae9152357e2207d929fc9f2314da196c3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 82, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6de6a0a26144ea4e846f04cced02167a7391965aa23344c48e9f986f56e3f311$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 83, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$79b0c5be503825853d353501d71a6067436daa5d7161e76fbe27a249d119fe57$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 84, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f5ae2c87aa8dc9ccede859e8466ebb235e8add35680b15f76e5e38c7e77168fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 85, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e9ba80f47291f85e9635dd529669eb86b9c0297fc5283581ec87e33fc4d7361$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 86, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0dd23de429ea613c8fc322fe0b54247bd81555de29f0bba26c77ac98a343f140$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 87, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2a3e736441ce674897211f8a6d85ba818b9bde9522545014b36934f6c276a124$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
