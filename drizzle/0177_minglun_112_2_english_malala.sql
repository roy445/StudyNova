-- 明倫高中 112-2 第二次期中考 英文（高一，112 學年度第 2 學期，二段）：
-- 49 single-choice + 30 fill + 1 multiple + 2 translation questions.
-- Source: Wei's own paper (臺北市立明倫高級中學 112學年度 一年級 第二次期中考
-- 第二學期 英文科試題卷，範圍：課本 L4-L6、Review 2、Live 雜誌四月（全），共 5 頁
-- 試題 + 空白 1 頁 + 標準答案表 1 頁 + 空白 1 頁 = 8 頁 PDF）。題目、選項與題組
-- 文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目。
--
-- ANSWERS: Q1-Q64 from the PDF p.7 standard answer sheet (1年級(英文)標準答案表，
-- 112學年度 第2學期 第02次 期中考；已逐題核對：單選答案字母皆對應其選項，填充
-- 答案皆對應其題組選項銀行）。Q65-Q82 are NOT in the printed key — the sheet
-- leaves 65-100 blank and the PDF has no 解答卷. Their answers are determined from
-- the paper's own text and FLAGGED here + in transcription.md (Wei should confirm
-- against his teacher's key): Q65 B (Baguettes — para 4 "piled them like firewood"),
-- Q66 AD (A round shape / D blessing — both contradict the passage), Q67 "creation"
-- (para 3 "was created" → noun form), Q68 "customs" (last para "set of customs"),
-- Q69-Q80 spelling from the printed letter hints + sentence context (Q73 "independent"
-- does NOT match its printed hint "i_____y" — likely a hint print error; see
-- FLAGGED (5)), Q81/Q82 reference answers composed from the Chinese prompt + the
-- printed English frames (finds it difficult to understand / all she can do is study
-- hard; with her hands trembling / which gave her a great sense of achievement).
-- 解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高一 下學期 第二次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The most prominent topic is the Malala cloze (Q11-20, 10 questions); the SQL slug
-- is malala. School/year/scope live only in this header comment and in question
-- metadata (provenance), never in the title.
--
-- GRADE: 1 (高一， header 一年級英文科試題卷）. Grade IS in the SQL:
-- formal_scope.grade = 1 and question_banks.grade = "1".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in this SQL:
-- formal_scope.semester = 2 (jsonb, no migration needed; /exam-hubs/available
-- already returns formalScope). Recorded also in the transcription JSONs
-- ("semester": "下學期") and transcription.md. NOT in question_banks (that
-- would need an endpoint change). 段：第二次期中考 = 二段。
--
-- SCORE: 1 pt per auto-scored question (Q1-80); translations Q81-82 0 pts auto
-- (maxPoints 4 each, AI-graded). target_score = 80. NOTE: 0176's key page printed
-- 「65.-68 每題 2 分」 for its integrated section; THIS paper prints no per-question
-- % for Q65-68, so the default 1 pt each applies (task rule).
-- The paper's section weights (I 10% + II 30% + III 16% + IV 8% + V 8% + VI 8% =
-- 80% Part I; Part II 20%) are NOT converted to any other scale.
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure.
-- Nothing for Wei to upload.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 81 for Q82). now() is constant
-- inside one transaction, so without the offset all rows would tie and ORDER BY
-- created_at (the /exam-hubs/:id/questions endpoint) could return them out of
-- paper order.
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
--   Q1-10 Vocabulary: 10; Q11-40 Cloze: 30 (11-13 Malala 3, 14-20 I am Malala 7,
--   21-30 Walt Disney 10, 31-40 Wonder/Auggie 10); Q41-56 Blank-filling: 16
--   (41-44 Huaxin Street 4, 45-49 chronotype 5, 50-51 armadillo 2, 52-56 pizza 5)
--   — INCLUDED as type "fill", 1 blank each, 1 pt each, with metadata.wordBank
--   from the printed banks; Q57-60 Discourse Structure: 4 (El Dorado, FIVE options
--   A-E); Q61-64 Reading Comprehension: 4 (Narges Mohammadi); Q65-68 Integrated: 4
--   (baguette: Q65 single, Q66 multiple AD, Q67 fill "creation", Q68 fill
--   "customs"); Q69-80 Vocabulary spelling: 12 — INCLUDED as type "fill", 1 blank
--   each, 1 pt each, letter hints in metadata.blanks[i].hint; Q81-82 Translation: 2
--   — INCLUDED as type "translation", 0 pts, maxPoints 4 each, referenceAnswer
--   composed from the Chinese prompt + printed English frame (NOT from a key).
-- TOTAL in this SQL: 82 questions (49 single + 30 fill + 1 multiple +
-- 2 translation), 1 hub, 1 bank. TOTAL paper questions: 82 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: Q1-Q64 all read from the paper's PDF p.7 standard answer
-- sheet; none guessed. Cross-check (this generator, fail-loud): every single-choice
-- answer letter exists in that question's options; every blank-filling answer code
-- exists in its group option bank; every spelling word matches its letter hint
-- (except Q73 — see FLAGGED (5)). Semantic spot-checks pass: e.g. Q1 A (estimated),
-- Q11 D (Regarding), Q13 D (were awarded), Q14 C (X), Q16 D (not merely...but...),
-- Q23 C (introduced), Q29 B (Springing), Q31 C (stares), Q36 D (apologized),
-- Q42 AB (ethnic), Q45 AC (conversely), Q46 D (professionals), Q51 B (depends on),
-- Q53 AB (rages), Q56 AC (that), Q57 E, Q58 A, Q59 B, Q60 D (El Dorado discourse),
-- Q61 D, Q62 A, Q63 B, Q64 B, Q65 B, Q66 AD, Q67 creation, Q68 customs,
-- Q69 defending, Q70 educational, Q71 equality, Q72 adopt, Q74 currently,
-- Q75 required, Q76 parade, Q77 whisper, Q78 genuinely, Q79 approach,
-- Q80 continuous.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q65-Q82 answers are NOT in the printed
-- key (sheet leaves 65-100 blank); see ANSWERS above. (2) Q16 prints its correlative
-- pair as TWO blanks both numbered 16 ("__16__ ... __(16)__"); one question, one
-- answer (D not merely...but...). (3) Q14 option (C) is printed "X" (no word) —
-- transcribed as the option text "X". (4) Printed oddities kept verbatim: "girls'
-- right to attending school" (Q11/Q19 passage), "His good mood didn't ruin until
-- he overheard..." (Q35 passage), "Short distance as Huaxin Street is only from
-- central Taipei" (Q44 stem), "the constant __31__ never stopped and mean words kept
-- on" (Q31 stem), "Hayao Miyazaki' animated films" (Q73 stem, missing possessive s).
-- (5) Q73: printed hint is "i_____y" but the only sensible word is "independent"
-- (ends in t); the hint's final letter looks like a print error. Stored answer:
-- "independent"; hint stored as printed. (6) Q80 hint "C_____s" — underscores are
-- approximate in this paper (cf. 0176); answer "continuous". (7) Q68 has no printed
-- blank (students copy the word onto the answer sheet); a blank was appended to the
-- stem for the online fill input. (8) Q67's sentence says "an Australian baker" while
-- paragraph 3 says the baguette was created in Austria — printed verbatim.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$高一 下學期 第二次段考 專屬題庫$r$, $r$臺北市立明倫高級中學 112學年度 一年級 第二次期中考 第二學期 英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95$r$, $r$exam$r$, $r${"examHubId": "859fd075-dbfc-4c71-bcd4-c0e259b5cd95"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95$r$);

-- Exam hub (published, any school, grade 1, second midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$859fd075-dbfc-4c71-bcd4-c0e259b5cd95$r$::uuid, $r$高一 下學期 第二次段考$r$, $r$senior$r$, $r$$r$, 1, $r$第二次期中考$r$, 80, NULL, NULL, $r$published$r$, $r$高一 下學期 第二次段考：82 題（49 題單選題＋30 題填充題＋1 題多選題＋2 題翻譯），自動計分滿分 80 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "第二次期中考", "semester": 2, "chapters": ["課本 L4-L6", "Review 2", "Live雜誌四月（全）"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 4920}$r$::jsonb, $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$859fd075-dbfc-4c71-bcd4-c0e259b5cd95$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The medicare cost for the elderly this year is __________ to be one billion dollars.$r$, $r$["estimated", "enlarged", "recognized", "preferred"]$r$::jsonb, $r$["estimated"]$r$::jsonb, $r$正確答案：(A)estimated。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$f607e0fe8aba3f0a1b18372225a69746eed07993907f5bc4826c044faaf12445$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f607e0fe8aba3f0a1b18372225a69746eed07993907f5bc4826c044faaf12445$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Many facts __________ as a result of the investigation, so the cause of the case of food poisoning will soon be found out.$r$, $r$["inform", "replace", "emerge", "modify"]$r$::jsonb, $r$["emerge"]$r$::jsonb, $r$正確答案：(C)emerge。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6a6e8834b09a7acd76627430c7c0df35d6eda553334a3153e0725d4b8d3b460c$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a6e8834b09a7acd76627430c7c0df35d6eda553334a3153e0725d4b8d3b460c$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Since we have only a four-day holiday, we could drive all the way. __________, we could take the train or the bus.$r$, $r$["Respectively", "Alternatively", "Individually", "Densely"]$r$::jsonb, $r$["Alternatively"]$r$::jsonb, $r$正確答案：(B)Alternatively。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$041d1174b1eb98aad1c35f022349205924ef9ee74684fd34d693001200007f1f$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$041d1174b1eb98aad1c35f022349205924ef9ee74684fd34d693001200007f1f$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Everyone __________ at the news that the babysitter abused the poor little boy until he died.$r$, $r$["bred", "mourned", "referred", "raged"]$r$::jsonb, $r$["raged"]$r$::jsonb, $r$正確答案：(D)raged。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$926c03626cc5baa7b179d10779967904091bc225449a5bbbf480d10687a74aab$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$926c03626cc5baa7b179d10779967904091bc225449a5bbbf480d10687a74aab$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$I love the __________ skin of the roast chicken although it is usually oily.$r$, $r$["unfolded", "rigid", "crispy", "mild"]$r$::jsonb, $r$["crispy"]$r$::jsonb, $r$正確答案：(C)crispy。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6f82ed3dfbcf4c0452fd69e3be11302cf2313e39fe3d7259e4c1649c7635ec7a$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6f82ed3dfbcf4c0452fd69e3be11302cf2313e39fe3d7259e4c1649c7635ec7a$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The patient was connected to the __________, which is easier for the nurses to record his conditions.$r$, $r$["revolution", "monitor", "horror", "provision"]$r$::jsonb, $r$["monitor"]$r$::jsonb, $r$正確答案：(B)monitor。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$d2408b0c46c2b602bb95a300d6451a3801145d0f59a905593cd0be515c7eeb24$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2408b0c46c2b602bb95a300d6451a3801145d0f59a905593cd0be515c7eeb24$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The author is going to __________ his play for television, and he is also looking for the best director for his new masterpiece.$r$, $r$["adapt", "benefit", "generate", "notify"]$r$::jsonb, $r$["adapt"]$r$::jsonb, $r$正確答案：(A)adapt。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$b956fe07521665096f6e30038081f9f6ef6881e3fb267f5fc5db55f86bd7fd41$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b956fe07521665096f6e30038081f9f6ef6881e3fb267f5fc5db55f86bd7fd41$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$With so many __________ on the menu, it is a big headache for me to decide what I want to eat for dinner.$r$, $r$["powders", "themes", "options", "rewards"]$r$::jsonb, $r$["options"]$r$::jsonb, $r$正確答案：(C)options。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$992ece9f86eefaa08b18aebef4c33e8c885ac8fb2a5441bac28058dc9520cde2$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$992ece9f86eefaa08b18aebef4c33e8c885ac8fb2a5441bac28058dc9520cde2$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$To our surprise, the visiting team __________ the home team and many of their supporters were heartbroken seeing this unacceptable result.$r$, $r$["created", "rumored", "protected", "defeated"]$r$::jsonb, $r$["defeated"]$r$::jsonb, $r$正確答案：(D)defeated。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$8c0949421b245bec8e087a05da1e16e065558b71c51ef08c83c91619c6a828c6$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c0949421b245bec8e087a05da1e16e065558b71c51ef08c83c91619c6a828c6$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The story of King Arthur and the knights of the Round Table has been a well-known British __________.$r$, $r$["mission", "atmosphere", "legend", "routine"]$r$::jsonb, $r$["legend"]$r$::jsonb, $r$正確答案：(C)legend。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$05b0f384c754837d95623c4ce87e4fb1c5fc30bc4d214e7d7f07d3e41948182a$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$05b0f384c754837d95623c4ce87e4fb1c5fc30bc4d214e7d7f07d3e41948182a$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-13 題】
Malala Yousafzai is a Pakistani activist who spoke out publicly against the prohibition on the girls' right to attending school while a teenager. __11__ westernization as the destruction of Islamic laws, the Pakistani Taliban did not allow people to watch Western TV or listen to Western music. Malala gained global attention when she __12__ from an assassination attempt at the age of fifteen. In 2014, Yousafzai and Kailash Satyarthi __13__ the Nobel Prize for Peace in recognition of their efforts to fight for children's rights.

__11__ westernization as the destruction of Islamic laws, the Pakistani Taliban did not allow people to watch Western TV or listen to Western music.$r$, $r$["Regard", "To regard", "Being regarded", "Regarding"]$r$::jsonb, $r$["Regarding"]$r$::jsonb, $r$正確答案：(D)Regarding。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "11-13"}$r$::jsonb, $r$7e337a53c4542d632c1f8c038e4dd1f95012a054e11e66ca08cb0a2fdda03c3b$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e337a53c4542d632c1f8c038e4dd1f95012a054e11e66ca08cb0a2fdda03c3b$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-13 題】
Malala Yousafzai is a Pakistani activist who spoke out publicly against the prohibition on the girls' right to attending school while a teenager. __11__ westernization as the destruction of Islamic laws, the Pakistani Taliban did not allow people to watch Western TV or listen to Western music. Malala gained global attention when she __12__ from an assassination attempt at the age of fifteen. In 2014, Yousafzai and Kailash Satyarthi __13__ the Nobel Prize for Peace in recognition of their efforts to fight for children's rights.

Malala gained global attention when she __12__ from an assassination attempt at the age of fifteen.$r$, $r$["escaped", "survived", "threatened", "entertained"]$r$::jsonb, $r$["survived"]$r$::jsonb, $r$正確答案：(B)survived。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "11-13"}$r$::jsonb, $r$b568ad53745101b3ddd3bf180b909001ccb76b817b7dffac931c944470a889c4$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b568ad53745101b3ddd3bf180b909001ccb76b817b7dffac931c944470a889c4$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-13 題】
Malala Yousafzai is a Pakistani activist who spoke out publicly against the prohibition on the girls' right to attending school while a teenager. __11__ westernization as the destruction of Islamic laws, the Pakistani Taliban did not allow people to watch Western TV or listen to Western music. Malala gained global attention when she __12__ from an assassination attempt at the age of fifteen. In 2014, Yousafzai and Kailash Satyarthi __13__ the Nobel Prize for Peace in recognition of their efforts to fight for children's rights.

In 2014, Yousafzai and Kailash Satyarthi __13__ the Nobel Prize for Peace in recognition of their efforts to fight for children's rights.$r$, $r$["awarded", "being awarded", "were awarding", "were awarded"]$r$::jsonb, $r$["were awarded"]$r$::jsonb, $r$正確答案：(D)were awarded。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "11-13"}$r$::jsonb, $r$d953fefbaab9ef84221b5f41b26ad01fa51c441e6cdcc1caee787ec909a27553$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d953fefbaab9ef84221b5f41b26ad01fa51c441e6cdcc1caee787ec909a27553$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 14-20 題】
I am Malala Yousafzai. I was born in Mingora, Pakistan on July 12, 1997. Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have. I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley. The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.

I spoke out for girls' right to attending school, which made me a target. In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head. I woke up 10 days later in a hospital in Birmingham, England. The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery. All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.

The shooting event didn't keep me from what I wanted to do for young girls though. Now, I'm more __20__ to creating a world where all girls can learn and lead.

Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have.$r$, $r$["was", "who being", "X", "to be"]$r$::jsonb, $r$["X"]$r$::jsonb, $r$正確答案：(C)X。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "14-20"}$r$::jsonb, $r$99fbc56aed646454a603a9eb13d85e93873a487f298c17ee5df5f5025a4a968b$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$99fbc56aed646454a603a9eb13d85e93873a487f298c17ee5df5f5025a4a968b$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 14-20 題】
I am Malala Yousafzai. I was born in Mingora, Pakistan on July 12, 1997. Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have. I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley. The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.

I spoke out for girls' right to attending school, which made me a target. In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head. I woke up 10 days later in a hospital in Birmingham, England. The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery. All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.

The shooting event didn't keep me from what I wanted to do for young girls though. Now, I'm more __20__ to creating a world where all girls can learn and lead.

I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley.$r$, $r$["took control of", "took revenge on", "took advantage of", "took notice of"]$r$::jsonb, $r$["took control of"]$r$::jsonb, $r$正確答案：(A)took control of。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "14-20"}$r$::jsonb, $r$4cd269e2cd01abaa66d05d51ed3327192a2050268c082e595ed18cbefd0ec8a0$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4cd269e2cd01abaa66d05d51ed3327192a2050268c082e595ed18cbefd0ec8a0$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 14-20 題】
I am Malala Yousafzai. I was born in Mingora, Pakistan on July 12, 1997. Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have. I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley. The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.

I spoke out for girls' right to attending school, which made me a target. In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head. I woke up 10 days later in a hospital in Birmingham, England. The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery. All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.

The shooting event didn't keep me from what I wanted to do for young girls though. Now, I'm more __20__ to creating a world where all girls can learn and lead.

The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.$r$, $r$["neither...nor...", "either...or...", "would rather...than...", "not merely...but..."]$r$::jsonb, $r$["not merely...but..."]$r$::jsonb, $r$正確答案：(D)not merely...but...。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "14-20"}$r$::jsonb, $r$26ac420584873263e7cede5c88ecc9ab0ff35a9126d53621cd9b129a3d30ad1b$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$26ac420584873263e7cede5c88ecc9ab0ff35a9126d53621cd9b129a3d30ad1b$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 14-20 題】
I am Malala Yousafzai. I was born in Mingora, Pakistan on July 12, 1997. Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have. I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley. The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.

I spoke out for girls' right to attending school, which made me a target. In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head. I woke up 10 days later in a hospital in Birmingham, England. The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery. All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.

The shooting event didn't keep me from what I wanted to do for young girls though. Now, I'm more __20__ to creating a world where all girls can learn and lead.

In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head.$r$, $r$["what", ",where", "when", ",when"]$r$::jsonb, $r$[",when"]$r$::jsonb, $r$正確答案：(D),when。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "14-20"}$r$::jsonb, $r$a1c98816dfd69206748564a869e0e27d8c4fbb68c6d2132b2768f0385a172278$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a1c98816dfd69206748564a869e0e27d8c4fbb68c6d2132b2768f0385a172278$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 14-20 題】
I am Malala Yousafzai. I was born in Mingora, Pakistan on July 12, 1997. Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have. I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley. The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.

I spoke out for girls' right to attending school, which made me a target. In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head. I woke up 10 days later in a hospital in Birmingham, England. The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery. All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.

The shooting event didn't keep me from what I wanted to do for young girls though. Now, I'm more __20__ to creating a world where all girls can learn and lead.

The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery.$r$, $r$["that", "in which", "and that", "for what"]$r$::jsonb, $r$["and that"]$r$::jsonb, $r$正確答案：(C)and that。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "14-20"}$r$::jsonb, $r$863926862bfe9ba21b943bfb592ba8726304b121a3c247552d2031477082db38$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$863926862bfe9ba21b943bfb592ba8726304b121a3c247552d2031477082db38$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 14-20 題】
I am Malala Yousafzai. I was born in Mingora, Pakistan on July 12, 1997. Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have. I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley. The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.

I spoke out for girls' right to attending school, which made me a target. In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head. I woke up 10 days later in a hospital in Birmingham, England. The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery. All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.

The shooting event didn't keep me from what I wanted to do for young girls though. Now, I'm more __20__ to creating a world where all girls can learn and lead.

All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.$r$, $r$["ensuring", "which ensuring", "to be ensured", "which was ensured"]$r$::jsonb, $r$["ensuring"]$r$::jsonb, $r$正確答案：(A)ensuring。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "14-20"}$r$::jsonb, $r$38694ce21e24cb65e8f308901babdfc8c8c3edd60e891f90d195a630e1fe5f6c$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$38694ce21e24cb65e8f308901babdfc8c8c3edd60e891f90d195a630e1fe5f6c$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 14-20 題】
I am Malala Yousafzai. I was born in Mingora, Pakistan on July 12, 1997. Welcoming a baby girl is not always the cause of celebration in Pakistan, but my father, __14__ Ziauddin Yousafzai, was determined to give me every opportunity a boy would have. I loved school; however, everything changed overnight when the Pakistani Taliban __15__ our town in Swat Valley. The extremist group __16__ banned many things related to the Western culture __(16)__ forbade girls to go to school.

I spoke out for girls' right to attending school, which made me a target. In October, 2012 __17__ I was on my way home, two gunmen boarded the school truck and shot me on the left side of my head. I woke up 10 days later in a hospital in Birmingham, England. The doctors and nurses told me about the attack __18__ people around the world were praying for my recovery. All the attention I got from around the world successfully persuaded the Pakistani government to enact a new policy __19__ equal right to attending school for both boys and girls.

The shooting event didn't keep me from what I wanted to do for young girls though. Now, I'm more __20__ to creating a world where all girls can learn and lead.

Now, I'm more __20__ to creating a world where all girls can learn and lead.$r$, $r$["admirable", "dedicated", "accurate", "respectful"]$r$::jsonb, $r$["dedicated"]$r$::jsonb, $r$正確答案：(B)dedicated。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "14-20"}$r$::jsonb, $r$a6edd129e6a4a84e5d134b4db995971464808d12b9d8de2a66aa1fa75a90f931$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a6edd129e6a4a84e5d134b4db995971464808d12b9d8de2a66aa1fa75a90f931$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

__21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams.$r$, $r$["In addition to", "In spite of", "As a result of", "In contrast with"]$r$::jsonb, $r$["In addition to"]$r$::jsonb, $r$正確答案：(A)In addition to。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$eaa465c5830dc70845f7847a0e84645998890f384b10ed7d7718dfd570919dfd$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eaa465c5830dc70845f7847a0e84645998890f384b10ed7d7718dfd570919dfd$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio.$r$, $r$["conveyed", "explained", "informed", "established"]$r$::jsonb, $r$["conveyed"]$r$::jsonb, $r$正確答案：(A)conveyed。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$342d01f516d7c7b0349561afb065d1d27fa7608ec6274a12d51ac2e085823d83$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$342d01f516d7c7b0349561afb065d1d27fa7608ec6274a12d51ac2e085823d83$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

This positive message is conveyed in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio.$r$, $r$["had introduced", "introduce", "introduced", "was introduced"]$r$::jsonb, $r$["introduced"]$r$::jsonb, $r$正確答案：(C)introduced。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$d52b4f6aea4e68e5051d08664d269f7a6b584a01c2a9b01b5b56a5041ff83f8f$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d52b4f6aea4e68e5051d08664d269f7a6b584a01c2a9b01b5b56a5041ff83f8f$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

The song tells us that no dream is __24__ when our heart is in it.$r$, $r$["not honorable", "also rude", "proud enough", "too extreme"]$r$::jsonb, $r$["too extreme"]$r$::jsonb, $r$正確答案：(D)too extreme。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$17f948753b622543a11216713f9630d4b0c7291e34b3c8aeed2a19c1b8e5ce39$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$17f948753b622543a11216713f9630d4b0c7291e34b3c8aeed2a19c1b8e5ce39$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

__25__, go for the thing you really want.$r$, $r$["On the other hand", "In other words", "Believe it or not", "Needless to say"]$r$::jsonb, $r$["In other words"]$r$::jsonb, $r$正確答案：(B)In other words。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$ca9ad2d869ac93a0cf0253f66ae23f9b9077ed9ec7b8c7cf30aa6a8083fef817$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca9ad2d869ac93a0cf0253f66ae23f9b9077ed9ec7b8c7cf30aa6a8083fef817$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams.$r$, $r$["pretend", "prevent", "pursue", "provide"]$r$::jsonb, $r$["pursue"]$r$::jsonb, $r$正確答案：(C)pursue。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$ffa208aa43fa784329f6fcfaa198a90d12b46228924cdf319bebfc12714547a0$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ffa208aa43fa784329f6fcfaa198a90d12b46228924cdf319bebfc12714547a0$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

Although he had __27__ a lot of failures and lost almost everything, he never lost his faith.$r$, $r$["ended up", "cut off", "carried through", "met with"]$r$::jsonb, $r$["met with"]$r$::jsonb, $r$正確答案：(D)met with。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$ea9b9f7f8b047328a7afa32069cd8025d613ae9bf09819011d5cbbf5a138e85f$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea9b9f7f8b047328a7afa32069cd8025d613ae9bf09819011d5cbbf5a138e85f$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse.$r$, $r$["keep", "keeping", "kept", "having kept"]$r$::jsonb, $r$["keep"]$r$::jsonb, $r$正確答案：(A)keep。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$1f6229e01d349d1f34b08bc471ddbb7e4db9e689def8c5454fd3c89aa1dfb73a$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1f6229e01d349d1f34b08bc471ddbb7e4db9e689def8c5454fd3c89aa1dfb73a$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

__29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true.$r$, $r$["Spring", "Springing", "To spring", "Sprung"]$r$::jsonb, $r$["Springing"]$r$::jsonb, $r$正確答案：(B)Springing。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$5fd35ecdea21869fe6f07cbe1282beee88a240bf5280cf1d073ea89927ee8700$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5fd35ecdea21869fe6f07cbe1282beee88a240bf5280cf1d073ea89927ee8700$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
At the Walt Disney Company, we're all about making our dreams come true. Its animated movies, TV shows and theme parks have made billions of people happy. __21__ amusing people around the world, there is one important message the company keeps sharing: Never give up on your dreams. This positive message is __22__ in a popular song "When You Wish Upon a Star," first __23__ in the 1940 Disney movie Pinocchio. The song tells us that no dream is __24__ when our heart is in it. __25__, go for the thing you really want. The lyrics of the song are actually the autobiography of the founder, Walt Disney. They describe Disney's cheerful and successful road which serves a perfect example of the same idea and encourages us to __26__ our dreams. Although he had __27__ a lot of failures and lost almost everything, he never lost his faith. All he did was __28__ trying and finally he proved that his hard work paid off when he created the well-known character, Mickey Mouse. Moreover, other Disney characters, such as Mulan, the female warrior, and Judy, the bunny police officer, in recent films Mulan and Zootopia, deliver the similar inspirational concept. __29__ into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true. All in all, the Walt Disney Company makes us believe to keep dreaming big and work hard for it. Hence, let's shoot for the moon, and even if we miss, we'll land among the stars.

Springing into action with their wit and courage, they both eventually __30__ their disadvantages and hardship and make their dream come true.$r$, $r$["rescue", "achieve", "overcome", "fulfill"]$r$::jsonb, $r$["overcome"]$r$::jsonb, $r$正確答案：(C)overcome。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$c835de5e6450487940807e080202abbd0fce098bf53b538aea989152f05213b6$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c835de5e6450487940807e080202abbd0fce098bf53b538aea989152f05213b6$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on.$r$, $r$["weapons", "parades", "stares", "failures"]$r$::jsonb, $r$["stares"]$r$::jsonb, $r$正確答案：(C)stares。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$b69fab988b9a89756bc546b83b4617df855feb6731c39732ea85e869d284ee7f$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b69fab988b9a89756bc546b83b4617df855feb6731c39732ea85e869d284ee7f$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious.$r$, $r$["desperately", "purposely", "accurately", "painfully"]$r$::jsonb, $r$["purposely"]$r$::jsonb, $r$正確答案：(B)purposely。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$5f7b69ade4dbb3e11fabc85dc2efa954fa96349a1f8a21232661eac28e5b43de$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f7b69ade4dbb3e11fabc85dc2efa954fa96349a1f8a21232661eac28e5b43de$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him.$r$, $r$["over time", "then and there", "for a while", "around the corner"]$r$::jsonb, $r$["around the corner"]$r$::jsonb, $r$正確答案：(D)around the corner。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$c8d649b916cc16a19c9136fdb5529ecc8463244d22da76f094860cf1dc683e64$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c8d649b916cc16a19c9136fdb5529ecc8463244d22da76f094860cf1dc683e64$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

__34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him.$r$, $r$["To be worn", "Wearing", "Worn", "He wore"]$r$::jsonb, $r$["Wearing"]$r$::jsonb, $r$正確答案：(B)Wearing。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$d18cd8e2089e15b2e8d488522cf69ef9d9d2e900ae4033c20ed909d5ddc3b254$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d18cd8e2089e15b2e8d488522cf69ef9d9d2e900ae4033c20ed909d5ddc3b254$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

Auggie was then heartbroken and __35__ to his stomach.$r$, $r$["sick", "tired", "ill", "hurt"]$r$::jsonb, $r$["sick"]$r$::jsonb, $r$正確答案：(A)sick。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$9f0f8e42d2ac2f87589a74a4bb9335fa2c67bbd1b086ef86c24155670caaa4b6$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f0f8e42d2ac2f87589a74a4bb9335fa2c67bbd1b086ef86c24155670caaa4b6$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship.$r$, $r$["struggled", "proposed", "whispered", "apologized"]$r$::jsonb, $r$["apologized"]$r$::jsonb, $r$正確答案：(D)apologized。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$8aebe98445f9194d68d2a28f054ce1819da7b92a6e4061cf66c69b53f96fd14e$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8aebe98445f9194d68d2a28f054ce1819da7b92a6e4061cf66c69b53f96fd14e$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be.$r$, $r$["immediately", "absolutely", "gradually", "desperately"]$r$::jsonb, $r$["gradually"]$r$::jsonb, $r$正確答案：(C)gradually。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$19e228c38643d3f7b4f2bd03e3ee79fcd3a0ca8c31e4e30f9120e2581fb80d65$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$19e228c38643d3f7b4f2bd03e3ee79fcd3a0ca8c31e4e30f9120e2581fb80d65$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face.$r$, $r$["put effort into", "made fun of", "made peace with", "set his heart on"]$r$::jsonb, $r$["made fun of"]$r$::jsonb, $r$正確答案：(B)made fun of。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$657126f7861e1492022f0c2f0a0a2a6fdc6199acd971913c9a2ce902d9168ae5$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$657126f7861e1492022f0c2f0a0a2a6fdc6199acd971913c9a2ce902d9168ae5$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

Luckily, Jack and __39__ in Auggie's class stood up to help him.$r$, $r$["one", "the other", "another", "others"]$r$::jsonb, $r$["others"]$r$::jsonb, $r$正確答案：(D)others。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$2160e6f5aed0019f121c12d4fb99a4e5adffb9a38c58c9fda27ed8f6340dc7a8$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2160e6f5aed0019f121c12d4fb99a4e5adffb9a38c58c9fda27ed8f6340dc7a8$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
The beginning of school was a great challenge for Auggie. Because Auggie looked different from others, the constant __31__ never stopped and mean words kept on. Some school bullies like Julian even made jokes about him and __32__ avoided him, saying that what happened on his face could be infectious. Fortunately, he still had two close friends, Jack and Summer, who treated him normally.

When Halloween was __33__, Auggie was so glad that he could cover himself with a mask like other kids so that no one would recognize him. __34__ a scary mask of Bleeding Scream, he walked happily down the hallway at school and didn't care who saw him. His good mood didn't ruin until he overheard his best friend, Jack, telling Julian that they became friends only because of the principal's order. Auggie was then heartbroken and __35__ to his stomach. He was so disappointed that he didn't talk to Jack until Jack __36__ to him in order to save their friendship. Finally, they became even closer friends.

Over time, Auggie's classmate __37__ treated him better after they found how funny and smart Auggie could be. They began to realize that Auggie was actually ordinary and even proved that they were really friendly toward Auggie by taking action. During a camping trip, some mean kids from another school __38__ Auggie by shining a flashlight in Auggie's face. Luckily, Jack and __39__ in Auggie's class stood up to help him. After the incident, Auggie started to feel the change since most of the kids in the school treated him nicely. At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.

At the end of the semester, with smiles __40__ their faces, Auggie and his classmates took pictures together without worrying about his face in the photo.$r$, $r$["on", "were on", "to be on", "been on"]$r$::jsonb, $r$["on"]$r$::jsonb, $r$正確答案：(A)on。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "31-40"}$r$::jsonb, $r$e422b2e787e24aef4393369a73808b9c0b0753b1d26ca70e0b052a057b9ca5bf$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e422b2e787e24aef4393369a73808b9c0b0753b1d26ca70e0b052a057b9ca5bf$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Are there any distinct immigrant communities near where you live? In the Zhonghe District of New Taipei City __41__ an enclave unlike any other in Taiwan. Huaxin Street, or Myanmar Street, and the area around it have the largest Burmese community outside of Myanmar itself. Ever since the 1950s, __42__ Chinese have settled in Zhonghe District, and now around 40,000 Burmese Chinese people live there. Undoubtedly, Huaxin Street is renown for its delicious Burmese food. The fragrant aromas of curry chicken, spicy rice noodles, and Burmese milk tea fill the air and appeal to crowds of food enthusiasts and locals __43__. Short distance as Huaxin Street is only from central Taipei, it feels an entire world __44__. By exploring this area, you can feast on the flavors of Burma without the need to get on a plane.

In the Zhonghe District of New Taipei City ＿＿＿＿ an enclave unlike any other in Taiwan.$r$, $r$[]$r$::jsonb, $r$["sits"]$r$::jsonb, $r$正確答案：sits。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["sits"]}], "wordBank": ["(A) alike", "(B) away", "(C) alone", "(D) surrounds", "(E) sits", "(AB) ethnic"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "41-44"}$r$::jsonb, $r$5cd513fd635eccad03d54a0e8042308ccbc5b674d1843cb15f92a699374c7c15$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5cd513fd635eccad03d54a0e8042308ccbc5b674d1843cb15f92a699374c7c15$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Are there any distinct immigrant communities near where you live? In the Zhonghe District of New Taipei City __41__ an enclave unlike any other in Taiwan. Huaxin Street, or Myanmar Street, and the area around it have the largest Burmese community outside of Myanmar itself. Ever since the 1950s, __42__ Chinese have settled in Zhonghe District, and now around 40,000 Burmese Chinese people live there. Undoubtedly, Huaxin Street is renown for its delicious Burmese food. The fragrant aromas of curry chicken, spicy rice noodles, and Burmese milk tea fill the air and appeal to crowds of food enthusiasts and locals __43__. Short distance as Huaxin Street is only from central Taipei, it feels an entire world __44__. By exploring this area, you can feast on the flavors of Burma without the need to get on a plane.

Ever since the 1950s, ＿＿＿＿ Chinese have settled in Zhonghe District, and now around 40,000 Burmese Chinese people live there.$r$, $r$[]$r$::jsonb, $r$["ethnic"]$r$::jsonb, $r$正確答案：ethnic。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["ethnic"]}], "wordBank": ["(A) alike", "(B) away", "(C) alone", "(D) surrounds", "(E) sits", "(AB) ethnic"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "41-44"}$r$::jsonb, $r$b0177ea610ffb82169f8576b79fae9533169220c1c15535b51891c0480cb47a4$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b0177ea610ffb82169f8576b79fae9533169220c1c15535b51891c0480cb47a4$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Are there any distinct immigrant communities near where you live? In the Zhonghe District of New Taipei City __41__ an enclave unlike any other in Taiwan. Huaxin Street, or Myanmar Street, and the area around it have the largest Burmese community outside of Myanmar itself. Ever since the 1950s, __42__ Chinese have settled in Zhonghe District, and now around 40,000 Burmese Chinese people live there. Undoubtedly, Huaxin Street is renown for its delicious Burmese food. The fragrant aromas of curry chicken, spicy rice noodles, and Burmese milk tea fill the air and appeal to crowds of food enthusiasts and locals __43__. Short distance as Huaxin Street is only from central Taipei, it feels an entire world __44__. By exploring this area, you can feast on the flavors of Burma without the need to get on a plane.

The fragrant aromas of curry chicken, spicy rice noodles, and Burmese milk tea fill the air and appeal to crowds of food enthusiasts and locals ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["alike"]$r$::jsonb, $r$正確答案：alike。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["alike"]}], "wordBank": ["(A) alike", "(B) away", "(C) alone", "(D) surrounds", "(E) sits", "(AB) ethnic"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "41-44"}$r$::jsonb, $r$2572bd4a1faf25793476fa31d9d246bb17f1c74fe951184ee2ebc0ce1f7ede32$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2572bd4a1faf25793476fa31d9d246bb17f1c74fe951184ee2ebc0ce1f7ede32$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Are there any distinct immigrant communities near where you live? In the Zhonghe District of New Taipei City __41__ an enclave unlike any other in Taiwan. Huaxin Street, or Myanmar Street, and the area around it have the largest Burmese community outside of Myanmar itself. Ever since the 1950s, __42__ Chinese have settled in Zhonghe District, and now around 40,000 Burmese Chinese people live there. Undoubtedly, Huaxin Street is renown for its delicious Burmese food. The fragrant aromas of curry chicken, spicy rice noodles, and Burmese milk tea fill the air and appeal to crowds of food enthusiasts and locals __43__. Short distance as Huaxin Street is only from central Taipei, it feels an entire world __44__. By exploring this area, you can feast on the flavors of Burma without the need to get on a plane.

Short distance as Huaxin Street is only from central Taipei, it feels an entire world ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["away"]$r$::jsonb, $r$正確答案：away。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["away"]}], "wordBank": ["(A) alike", "(B) away", "(C) alone", "(D) surrounds", "(E) sits", "(AB) ethnic"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "41-44"}$r$::jsonb, $r$8c5709a96573e367af6bb16155e485b0f005a818057c793710c28ec555e7fb99$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c5709a96573e367af6bb16155e485b0f005a818057c793710c28ec555e7fb99$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-49 題】
Knowing your sleep pattern, or chronotype, helps you make the most of your waking hours. For example, if you are a morning person, it is wise to get all your important work done in the morning, when you are naturally most alert. __45__, if you are a night owl, you should leave your most important tasks for later in the day.

Today, sleep __46__ talk about four chronotype groups: lions, bears, wolves, and dolphins. Each of these chronotypes is named after the animal that best stands for the sleep pattern they describe. Lions, for example, wake up very early and are most energetic before noon. Bears __47__ wake up and go to bed with the sun. Wolves, on the other hand, wake up later and are most active during the evenings. And finally, dolphins find it hard to sleep on a regular __48__ at all as their active minds are keeping interrupting their rest.

Unfortunately, you can't really control your chronotype. It is __49__ determined by your genetics. It may change naturally over time, but it's usually not possible to bring about these changes intentionally.

＿＿＿＿, if you are a night owl, you should leave your most important tasks for later in the day.$r$, $r$[]$r$::jsonb, $r$["conversely"]$r$::jsonb, $r$正確答案：conversely。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["conversely"]}], "wordBank": ["(A) tend to", "(B) likely to", "(C) basis", "(D) professionals", "(E) largely", "(AB) impossibly", "(AC) conversely"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "45-49"}$r$::jsonb, $r$25fb4ded8c6d8ee863470147b9a121c551e456f55f9db62a840089e450745aad$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$25fb4ded8c6d8ee863470147b9a121c551e456f55f9db62a840089e450745aad$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-49 題】
Knowing your sleep pattern, or chronotype, helps you make the most of your waking hours. For example, if you are a morning person, it is wise to get all your important work done in the morning, when you are naturally most alert. __45__, if you are a night owl, you should leave your most important tasks for later in the day.

Today, sleep __46__ talk about four chronotype groups: lions, bears, wolves, and dolphins. Each of these chronotypes is named after the animal that best stands for the sleep pattern they describe. Lions, for example, wake up very early and are most energetic before noon. Bears __47__ wake up and go to bed with the sun. Wolves, on the other hand, wake up later and are most active during the evenings. And finally, dolphins find it hard to sleep on a regular __48__ at all as their active minds are keeping interrupting their rest.

Unfortunately, you can't really control your chronotype. It is __49__ determined by your genetics. It may change naturally over time, but it's usually not possible to bring about these changes intentionally.

Today, sleep ＿＿＿＿ talk about four chronotype groups: lions, bears, wolves, and dolphins.$r$, $r$[]$r$::jsonb, $r$["professionals"]$r$::jsonb, $r$正確答案：professionals。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["professionals"]}], "wordBank": ["(A) tend to", "(B) likely to", "(C) basis", "(D) professionals", "(E) largely", "(AB) impossibly", "(AC) conversely"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "45-49"}$r$::jsonb, $r$78960030bbe80e230996960ff88b23e65a90b2aa7e1c254a7622c627752b8b53$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78960030bbe80e230996960ff88b23e65a90b2aa7e1c254a7622c627752b8b53$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-49 題】
Knowing your sleep pattern, or chronotype, helps you make the most of your waking hours. For example, if you are a morning person, it is wise to get all your important work done in the morning, when you are naturally most alert. __45__, if you are a night owl, you should leave your most important tasks for later in the day.

Today, sleep __46__ talk about four chronotype groups: lions, bears, wolves, and dolphins. Each of these chronotypes is named after the animal that best stands for the sleep pattern they describe. Lions, for example, wake up very early and are most energetic before noon. Bears __47__ wake up and go to bed with the sun. Wolves, on the other hand, wake up later and are most active during the evenings. And finally, dolphins find it hard to sleep on a regular __48__ at all as their active minds are keeping interrupting their rest.

Unfortunately, you can't really control your chronotype. It is __49__ determined by your genetics. It may change naturally over time, but it's usually not possible to bring about these changes intentionally.

Bears ＿＿＿＿ wake up and go to bed with the sun.$r$, $r$[]$r$::jsonb, $r$["tend to"]$r$::jsonb, $r$正確答案：tend to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["tend to"]}], "wordBank": ["(A) tend to", "(B) likely to", "(C) basis", "(D) professionals", "(E) largely", "(AB) impossibly", "(AC) conversely"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "45-49"}$r$::jsonb, $r$5926ebabdb9b656730922a9beeca84c8dd8836b35f86284d5f03c75592cd8192$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5926ebabdb9b656730922a9beeca84c8dd8836b35f86284d5f03c75592cd8192$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-49 題】
Knowing your sleep pattern, or chronotype, helps you make the most of your waking hours. For example, if you are a morning person, it is wise to get all your important work done in the morning, when you are naturally most alert. __45__, if you are a night owl, you should leave your most important tasks for later in the day.

Today, sleep __46__ talk about four chronotype groups: lions, bears, wolves, and dolphins. Each of these chronotypes is named after the animal that best stands for the sleep pattern they describe. Lions, for example, wake up very early and are most energetic before noon. Bears __47__ wake up and go to bed with the sun. Wolves, on the other hand, wake up later and are most active during the evenings. And finally, dolphins find it hard to sleep on a regular __48__ at all as their active minds are keeping interrupting their rest.

Unfortunately, you can't really control your chronotype. It is __49__ determined by your genetics. It may change naturally over time, but it's usually not possible to bring about these changes intentionally.

And finally, dolphins find it hard to sleep on a regular ＿＿＿＿ at all as their active minds are keeping interrupting their rest.$r$, $r$[]$r$::jsonb, $r$["basis"]$r$::jsonb, $r$正確答案：basis。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["basis"]}], "wordBank": ["(A) tend to", "(B) likely to", "(C) basis", "(D) professionals", "(E) largely", "(AB) impossibly", "(AC) conversely"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "45-49"}$r$::jsonb, $r$54d70db6cacc6c60b0aca25c91711c687ac068f290a4bf0fad8830a828f6812f$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$54d70db6cacc6c60b0aca25c91711c687ac068f290a4bf0fad8830a828f6812f$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-49 題】
Knowing your sleep pattern, or chronotype, helps you make the most of your waking hours. For example, if you are a morning person, it is wise to get all your important work done in the morning, when you are naturally most alert. __45__, if you are a night owl, you should leave your most important tasks for later in the day.

Today, sleep __46__ talk about four chronotype groups: lions, bears, wolves, and dolphins. Each of these chronotypes is named after the animal that best stands for the sleep pattern they describe. Lions, for example, wake up very early and are most energetic before noon. Bears __47__ wake up and go to bed with the sun. Wolves, on the other hand, wake up later and are most active during the evenings. And finally, dolphins find it hard to sleep on a regular __48__ at all as their active minds are keeping interrupting their rest.

Unfortunately, you can't really control your chronotype. It is __49__ determined by your genetics. It may change naturally over time, but it's usually not possible to bring about these changes intentionally.

Unfortunately, you can't really control your chronotype. It is ＿＿＿＿ determined by your genetics.$r$, $r$[]$r$::jsonb, $r$["largely"]$r$::jsonb, $r$正確答案：largely。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["largely"]}], "wordBank": ["(A) tend to", "(B) likely to", "(C) basis", "(D) professionals", "(E) largely", "(AB) impossibly", "(AC) conversely"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "45-49"}$r$::jsonb, $r$2b37e0ee68c8ad2754d398f415a35dc428825bb3657e83f4525285d16cc6f3d6$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2b37e0ee68c8ad2754d398f415a35dc428825bb3657e83f4525285d16cc6f3d6$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 50-51 題】
Armadillo is Spanish for "armored little one." As the name suggests, armadillos' bodies are covered in armor, a feature that makes them one of the most unique animals on the planet. Although all armadillos have armor, this differs __50__ species. Their shells are made up of separate bands, and how many of these they have __51__ what kind of armadillo they are. The three-banded armadillo has the most effective armor as it is the only species that can roll itself completely into a ball for protection. Other armadillos, not having this ability, opt to run away or dig to safety when they are faced with danger.

Although all armadillos have armor, this differs ＿＿＿＿ species.$r$, $r$[]$r$::jsonb, $r$["by"]$r$::jsonb, $r$正確答案：by。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["by"]}], "wordBank": ["(A) associated with", "(B) depends on", "(C) by", "(D) from"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "50-51"}$r$::jsonb, $r$022ff4674fb5439ad73d3b6df42480e8dd75313baeeae35533f2dff061586dcd$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$022ff4674fb5439ad73d3b6df42480e8dd75313baeeae35533f2dff061586dcd$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 50-51 題】
Armadillo is Spanish for "armored little one." As the name suggests, armadillos' bodies are covered in armor, a feature that makes them one of the most unique animals on the planet. Although all armadillos have armor, this differs __50__ species. Their shells are made up of separate bands, and how many of these they have __51__ what kind of armadillo they are. The three-banded armadillo has the most effective armor as it is the only species that can roll itself completely into a ball for protection. Other armadillos, not having this ability, opt to run away or dig to safety when they are faced with danger.

Their shells are made up of separate bands, and how many of these they have ＿＿＿＿ what kind of armadillo they are.$r$, $r$[]$r$::jsonb, $r$["depends on"]$r$::jsonb, $r$正確答案：depends on。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["depends on"]}], "wordBank": ["(A) associated with", "(B) depends on", "(C) by", "(D) from"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "50-51"}$r$::jsonb, $r$7879dcea5c5b0efb0734553ad5e478535959125efe94ce63f68cc4acb9916eef$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7879dcea5c5b0efb0734553ad5e478535959125efe94ce63f68cc4acb9916eef$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Pizza is a world-loved treat. In the United States alone, there were more than 80,000 pizzerias as of 2023. And, according to some __52__, the average American will consume a whopping 6,000 slices in their lifetime. Considering pizza's popularity, it isn't surprising that people have strong opinions on the subject. However, there is one debate that __53__ more than any other: New York or Chicago?

The differences between the New York and Chicago styles are as stated. New York-style pizza has a flat, thin base that's crispy on the edges. It's covered with a single layer of light tomato sauce, followed by a layer of cheese and other toppings. __54__, Chicago-style pizza—also known as deep-dish pizza—has a much thicker crust with edges that are up to three inches high. It has multiple layers of cheese, chunky tomato sauce, and other ingredients like Italian sausage.

People who favor New York-style pizza praise its convenience, pointing out that they can grab a slice and eat as they walk. To eat Chicago-style pizza, on the other hand, they need to be sitting down with a knife and fork. __55__, lovers of Chicago-style pizza claim their pizza is more filling. They say the deep-dish crust allows more flavors to be packed in and __56__ New York-style pizza is more of a snack than a full meal. So, which style is best and comes out on top?

And, according to some ＿＿＿＿, the average American will consume a whopping 6,000 slices in their lifetime.$r$, $r$[]$r$::jsonb, $r$["estimates"]$r$::jsonb, $r$正確答案：estimates。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["estimates"]}], "wordBank": ["(A) in contrast", "(B) in advance", "(C) in response", "(D) estimates", "(E) superstitions", "(AB) rages", "(AC) that"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$c691ce90e81a7bafe48c54c4e6c3e5086d4b4162abf41a265609a6f37f11b127$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c691ce90e81a7bafe48c54c4e6c3e5086d4b4162abf41a265609a6f37f11b127$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Pizza is a world-loved treat. In the United States alone, there were more than 80,000 pizzerias as of 2023. And, according to some __52__, the average American will consume a whopping 6,000 slices in their lifetime. Considering pizza's popularity, it isn't surprising that people have strong opinions on the subject. However, there is one debate that __53__ more than any other: New York or Chicago?

The differences between the New York and Chicago styles are as stated. New York-style pizza has a flat, thin base that's crispy on the edges. It's covered with a single layer of light tomato sauce, followed by a layer of cheese and other toppings. __54__, Chicago-style pizza—also known as deep-dish pizza—has a much thicker crust with edges that are up to three inches high. It has multiple layers of cheese, chunky tomato sauce, and other ingredients like Italian sausage.

People who favor New York-style pizza praise its convenience, pointing out that they can grab a slice and eat as they walk. To eat Chicago-style pizza, on the other hand, they need to be sitting down with a knife and fork. __55__, lovers of Chicago-style pizza claim their pizza is more filling. They say the deep-dish crust allows more flavors to be packed in and __56__ New York-style pizza is more of a snack than a full meal. So, which style is best and comes out on top?

However, there is one debate that ＿＿＿＿ more than any other: New York or Chicago?$r$, $r$[]$r$::jsonb, $r$["rages"]$r$::jsonb, $r$正確答案：rages。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["rages"]}], "wordBank": ["(A) in contrast", "(B) in advance", "(C) in response", "(D) estimates", "(E) superstitions", "(AB) rages", "(AC) that"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$0ce13d5524946503097994ca463aa593ec1241b0927b563f9856b6731d74d4f9$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0ce13d5524946503097994ca463aa593ec1241b0927b563f9856b6731d74d4f9$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Pizza is a world-loved treat. In the United States alone, there were more than 80,000 pizzerias as of 2023. And, according to some __52__, the average American will consume a whopping 6,000 slices in their lifetime. Considering pizza's popularity, it isn't surprising that people have strong opinions on the subject. However, there is one debate that __53__ more than any other: New York or Chicago?

The differences between the New York and Chicago styles are as stated. New York-style pizza has a flat, thin base that's crispy on the edges. It's covered with a single layer of light tomato sauce, followed by a layer of cheese and other toppings. __54__, Chicago-style pizza—also known as deep-dish pizza—has a much thicker crust with edges that are up to three inches high. It has multiple layers of cheese, chunky tomato sauce, and other ingredients like Italian sausage.

People who favor New York-style pizza praise its convenience, pointing out that they can grab a slice and eat as they walk. To eat Chicago-style pizza, on the other hand, they need to be sitting down with a knife and fork. __55__, lovers of Chicago-style pizza claim their pizza is more filling. They say the deep-dish crust allows more flavors to be packed in and __56__ New York-style pizza is more of a snack than a full meal. So, which style is best and comes out on top?

＿＿＿＿, Chicago-style pizza—also known as deep-dish pizza—has a much thicker crust with edges that are up to three inches high.$r$, $r$[]$r$::jsonb, $r$["in contrast"]$r$::jsonb, $r$正確答案：in contrast。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["in contrast"]}], "wordBank": ["(A) in contrast", "(B) in advance", "(C) in response", "(D) estimates", "(E) superstitions", "(AB) rages", "(AC) that"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$e049edfc9b6d84870e14028242b00608f416c6fc471a54245080990907443df0$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e049edfc9b6d84870e14028242b00608f416c6fc471a54245080990907443df0$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Pizza is a world-loved treat. In the United States alone, there were more than 80,000 pizzerias as of 2023. And, according to some __52__, the average American will consume a whopping 6,000 slices in their lifetime. Considering pizza's popularity, it isn't surprising that people have strong opinions on the subject. However, there is one debate that __53__ more than any other: New York or Chicago?

The differences between the New York and Chicago styles are as stated. New York-style pizza has a flat, thin base that's crispy on the edges. It's covered with a single layer of light tomato sauce, followed by a layer of cheese and other toppings. __54__, Chicago-style pizza—also known as deep-dish pizza—has a much thicker crust with edges that are up to three inches high. It has multiple layers of cheese, chunky tomato sauce, and other ingredients like Italian sausage.

People who favor New York-style pizza praise its convenience, pointing out that they can grab a slice and eat as they walk. To eat Chicago-style pizza, on the other hand, they need to be sitting down with a knife and fork. __55__, lovers of Chicago-style pizza claim their pizza is more filling. They say the deep-dish crust allows more flavors to be packed in and __56__ New York-style pizza is more of a snack than a full meal. So, which style is best and comes out on top?

＿＿＿＿, lovers of Chicago-style pizza claim their pizza is more filling.$r$, $r$[]$r$::jsonb, $r$["in response"]$r$::jsonb, $r$正確答案：in response。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["in response"]}], "wordBank": ["(A) in contrast", "(B) in advance", "(C) in response", "(D) estimates", "(E) superstitions", "(AB) rages", "(AC) that"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$a6dc39324bdb9be48240513f61ae9ce4eef35c2c767726a43c3e97b075d58d21$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a6dc39324bdb9be48240513f61ae9ce4eef35c2c767726a43c3e97b075d58d21$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 52-56 題】
Pizza is a world-loved treat. In the United States alone, there were more than 80,000 pizzerias as of 2023. And, according to some __52__, the average American will consume a whopping 6,000 slices in their lifetime. Considering pizza's popularity, it isn't surprising that people have strong opinions on the subject. However, there is one debate that __53__ more than any other: New York or Chicago?

The differences between the New York and Chicago styles are as stated. New York-style pizza has a flat, thin base that's crispy on the edges. It's covered with a single layer of light tomato sauce, followed by a layer of cheese and other toppings. __54__, Chicago-style pizza—also known as deep-dish pizza—has a much thicker crust with edges that are up to three inches high. It has multiple layers of cheese, chunky tomato sauce, and other ingredients like Italian sausage.

People who favor New York-style pizza praise its convenience, pointing out that they can grab a slice and eat as they walk. To eat Chicago-style pizza, on the other hand, they need to be sitting down with a knife and fork. __55__, lovers of Chicago-style pizza claim their pizza is more filling. They say the deep-dish crust allows more flavors to be packed in and __56__ New York-style pizza is more of a snack than a full meal. So, which style is best and comes out on top?

They say the deep-dish crust allows more flavors to be packed in and ＿＿＿＿ New York-style pizza is more of a snack than a full meal.$r$, $r$[]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：that。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["that"]}], "wordBank": ["(A) in contrast", "(B) in advance", "(C) in response", "(D) estimates", "(E) superstitions", "(AB) rages", "(AC) that"], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "52-56"}$r$::jsonb, $r$a849088a3de1fb3bdb9077441fb4274e1b0f58da60ecafa8c735c3714a0fc247$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a849088a3de1fb3bdb9077441fb4274e1b0f58da60ecafa8c735c3714a0fc247$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
El Dorado, a city claimed to be made entirely of gold, entails quite a few tales. The first tale of it emerged in the 16th century, when a Spanish conquistador Francisco de Orellana sailed out to find the city. __57__ Despite failing to find El Dorado, they became the first Europeans to travel the length of the Amazon River, which is what we now know as and was named by Orellana himself. Over the years, explorers seeking to find the city have never stopped. __58__ For example, one mission led by the German Conquistador Nikolaus Federmann ended in the deaths of almost his entire party. Another effort made by the Englishman Sir Walter Raleigh also resulted in a costly battle with the Spanish and his own execution.

Some native legends even claimed that El Dorado was not an actual place at all. El Dorado was a king so rich that he covered himself in powdered gold all day. __59__ In it, new chiefs of the Muisca people would throw gold and jewels into Lake Guatavita to mark the start of their rule. Surprisingly, it is the last story that may be close to the truth. Lake Guatavita is a real place in Colombia, and many Muisca people still live there today. __60__ Historians believe it depicts a ritual taking place on water—one that is shockingly similar to the stories of the Muisca ceremonies. We may never know the full truth behind the story of El Dorado. There is one thing for certain. There will always be people willing to risk everything for the promise of gold.

The first tale of it emerged in the 16th century, when a Spanish conquistador Francisco de Orellana sailed out to find the city. __57__ Despite failing to find El Dorado, they became the first Europeans to travel the length of the Amazon River, which is what we now know as and was named by Orellana himself.$r$, $r$["However, none of these attempts succeeded.", "Another story describes El Dorado as a ceremony.", "The Spanish called it El Dorado, which means \"the golden,\" after the riches it was said to possess.", "Besides, in the 1960s, a small golden raft, dating back hundreds of years, was discovered.", "He and his men ended up sailing down an unexpected river until they reached the Atlantic Ocean."]$r$::jsonb, $r$["He and his men ended up sailing down an unexpected river until they reached the Atlantic Ocean."]$r$::jsonb, $r$正確答案：(E)He and his men ended up sailing down an unexpected river until they reached the Atlantic Ocean.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$099ff84f068d2cde3a1e65552a4b8f15ddd048d99addf0d5bf505789c61ef959$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$099ff84f068d2cde3a1e65552a4b8f15ddd048d99addf0d5bf505789c61ef959$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
El Dorado, a city claimed to be made entirely of gold, entails quite a few tales. The first tale of it emerged in the 16th century, when a Spanish conquistador Francisco de Orellana sailed out to find the city. __57__ Despite failing to find El Dorado, they became the first Europeans to travel the length of the Amazon River, which is what we now know as and was named by Orellana himself. Over the years, explorers seeking to find the city have never stopped. __58__ For example, one mission led by the German Conquistador Nikolaus Federmann ended in the deaths of almost his entire party. Another effort made by the Englishman Sir Walter Raleigh also resulted in a costly battle with the Spanish and his own execution.

Some native legends even claimed that El Dorado was not an actual place at all. El Dorado was a king so rich that he covered himself in powdered gold all day. __59__ In it, new chiefs of the Muisca people would throw gold and jewels into Lake Guatavita to mark the start of their rule. Surprisingly, it is the last story that may be close to the truth. Lake Guatavita is a real place in Colombia, and many Muisca people still live there today. __60__ Historians believe it depicts a ritual taking place on water—one that is shockingly similar to the stories of the Muisca ceremonies. We may never know the full truth behind the story of El Dorado. There is one thing for certain. There will always be people willing to risk everything for the promise of gold.

Over the years, explorers seeking to find the city have never stopped. __58__ For example, one mission led by the German Conquistador Nikolaus Federmann ended in the deaths of almost his entire party.$r$, $r$["However, none of these attempts succeeded.", "Another story describes El Dorado as a ceremony.", "The Spanish called it El Dorado, which means \"the golden,\" after the riches it was said to possess.", "Besides, in the 1960s, a small golden raft, dating back hundreds of years, was discovered.", "He and his men ended up sailing down an unexpected river until they reached the Atlantic Ocean."]$r$::jsonb, $r$["However, none of these attempts succeeded."]$r$::jsonb, $r$正確答案：(A)However, none of these attempts succeeded.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$74f6bf4e89cc521688a5c82f18020ffd91c98a7595d3f5db2b7d3a882d10c775$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$74f6bf4e89cc521688a5c82f18020ffd91c98a7595d3f5db2b7d3a882d10c775$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
El Dorado, a city claimed to be made entirely of gold, entails quite a few tales. The first tale of it emerged in the 16th century, when a Spanish conquistador Francisco de Orellana sailed out to find the city. __57__ Despite failing to find El Dorado, they became the first Europeans to travel the length of the Amazon River, which is what we now know as and was named by Orellana himself. Over the years, explorers seeking to find the city have never stopped. __58__ For example, one mission led by the German Conquistador Nikolaus Federmann ended in the deaths of almost his entire party. Another effort made by the Englishman Sir Walter Raleigh also resulted in a costly battle with the Spanish and his own execution.

Some native legends even claimed that El Dorado was not an actual place at all. El Dorado was a king so rich that he covered himself in powdered gold all day. __59__ In it, new chiefs of the Muisca people would throw gold and jewels into Lake Guatavita to mark the start of their rule. Surprisingly, it is the last story that may be close to the truth. Lake Guatavita is a real place in Colombia, and many Muisca people still live there today. __60__ Historians believe it depicts a ritual taking place on water—one that is shockingly similar to the stories of the Muisca ceremonies. We may never know the full truth behind the story of El Dorado. There is one thing for certain. There will always be people willing to risk everything for the promise of gold.

El Dorado was a king so rich that he covered himself in powdered gold all day. __59__ In it, new chiefs of the Muisca people would throw gold and jewels into Lake Guatavita to mark the start of their rule.$r$, $r$["However, none of these attempts succeeded.", "Another story describes El Dorado as a ceremony.", "The Spanish called it El Dorado, which means \"the golden,\" after the riches it was said to possess.", "Besides, in the 1960s, a small golden raft, dating back hundreds of years, was discovered.", "He and his men ended up sailing down an unexpected river until they reached the Atlantic Ocean."]$r$::jsonb, $r$["Another story describes El Dorado as a ceremony."]$r$::jsonb, $r$正確答案：(B)Another story describes El Dorado as a ceremony.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$2ad384e696d1e31a147c446015148c3a62aa0bfe5d9b6fe7f015e0ffa5c9b66b$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ad384e696d1e31a147c446015148c3a62aa0bfe5d9b6fe7f015e0ffa5c9b66b$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
El Dorado, a city claimed to be made entirely of gold, entails quite a few tales. The first tale of it emerged in the 16th century, when a Spanish conquistador Francisco de Orellana sailed out to find the city. __57__ Despite failing to find El Dorado, they became the first Europeans to travel the length of the Amazon River, which is what we now know as and was named by Orellana himself. Over the years, explorers seeking to find the city have never stopped. __58__ For example, one mission led by the German Conquistador Nikolaus Federmann ended in the deaths of almost his entire party. Another effort made by the Englishman Sir Walter Raleigh also resulted in a costly battle with the Spanish and his own execution.

Some native legends even claimed that El Dorado was not an actual place at all. El Dorado was a king so rich that he covered himself in powdered gold all day. __59__ In it, new chiefs of the Muisca people would throw gold and jewels into Lake Guatavita to mark the start of their rule. Surprisingly, it is the last story that may be close to the truth. Lake Guatavita is a real place in Colombia, and many Muisca people still live there today. __60__ Historians believe it depicts a ritual taking place on water—one that is shockingly similar to the stories of the Muisca ceremonies. We may never know the full truth behind the story of El Dorado. There is one thing for certain. There will always be people willing to risk everything for the promise of gold.

Lake Guatavita is a real place in Colombia, and many Muisca people still live there today. __60__ Historians believe it depicts a ritual taking place on water—one that is shockingly similar to the stories of the Muisca ceremonies.$r$, $r$["However, none of these attempts succeeded.", "Another story describes El Dorado as a ceremony.", "The Spanish called it El Dorado, which means \"the golden,\" after the riches it was said to possess.", "Besides, in the 1960s, a small golden raft, dating back hundreds of years, was discovered.", "He and his men ended up sailing down an unexpected river until they reached the Atlantic Ocean."]$r$::jsonb, $r$["Besides, in the 1960s, a small golden raft, dating back hundreds of years, was discovered."]$r$::jsonb, $r$正確答案：(D)Besides, in the 1960s, a small golden raft, dating back hundreds of years, was discovered.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$44e1492b09694181d5c6f244aa054cca9e470434b5a4e8bffee305d50b8b1775$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$44e1492b09694181d5c6f244aa054cca9e470434b5a4e8bffee305d50b8b1775$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The Nobel Peace Prize 2023 was awarded to Iranian activist Narges Mohammadi for her fight against the oppression of women in Iran and her fight to promote human rights and freedom for all.

Born in Zanjan, Mohammadi attended the Imam Khomeini International University, where she received a degree in Physics. During her college years, Mohammadi distinguished herself as an advocate for equality and women's rights. After concluding her studies, she worked as an engineer but also wrote columns for various reform-minded newspapers.

In 2003 she became involved with the Defenders of Human Rights Center in Tehran, an organization founded by Nobel Peace Prize laureate Shirin Ebadi. In 2011 Ms. Mohammadi was arrested for the first time and sentenced to many years of imprisonment for her efforts to assist democratic activists and their families. After securing a bail in 2013, Mohammadi took part in a campaign against the use of the death penalty. She was again arrested in 2015 and was sentenced to additional years behind walls. While in prison she opposed the torture and sexual violence against political prisoners, particularly women.

Last year, after a young Kurdish woman, Mahsa Amini, was killed while in the custody of the Iranian morality police, she again took the lead and expressed support for the demonstrators and organized solidarity actions among her fellow people. "The prison authorities responded by imposing even stricter conditions. Ms. Mohammadi could not receive calls and visitors. The Nobel Committee said, "Narges Mohammadi's brave struggle has come with tremendous personal costs. The Iranian regime has arrested her 13 times, convicted her five times, and sentenced her to a total of 31 years in prison and 154 lashes. Mohammadi is still in prison.

What is the purpose of the passage?$r$, $r$["To tell the world why the Nobel Peace Prize is set up.", "To demonstrate inhuman treatment on children in Iran.", "To showcase how terrible the prisons in Iran are.", "To explain why Ms. Mohammadi won 2023 Nobel Peace Prize."]$r$::jsonb, $r$["To explain why Ms. Mohammadi won 2023 Nobel Peace Prize."]$r$::jsonb, $r$正確答案：(D)To explain why Ms. Mohammadi won 2023 Nobel Peace Prize.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$78a7a98a97b0b4b0b83cfdf759fbdc9203479108a9d3ddab00095a1471ea4ba4$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78a7a98a97b0b4b0b83cfdf759fbdc9203479108a9d3ddab00095a1471ea4ba4$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The Nobel Peace Prize 2023 was awarded to Iranian activist Narges Mohammadi for her fight against the oppression of women in Iran and her fight to promote human rights and freedom for all.

Born in Zanjan, Mohammadi attended the Imam Khomeini International University, where she received a degree in Physics. During her college years, Mohammadi distinguished herself as an advocate for equality and women's rights. After concluding her studies, she worked as an engineer but also wrote columns for various reform-minded newspapers.

In 2003 she became involved with the Defenders of Human Rights Center in Tehran, an organization founded by Nobel Peace Prize laureate Shirin Ebadi. In 2011 Ms. Mohammadi was arrested for the first time and sentenced to many years of imprisonment for her efforts to assist democratic activists and their families. After securing a bail in 2013, Mohammadi took part in a campaign against the use of the death penalty. She was again arrested in 2015 and was sentenced to additional years behind walls. While in prison she opposed the torture and sexual violence against political prisoners, particularly women.

Last year, after a young Kurdish woman, Mahsa Amini, was killed while in the custody of the Iranian morality police, she again took the lead and expressed support for the demonstrators and organized solidarity actions among her fellow people. "The prison authorities responded by imposing even stricter conditions. Ms. Mohammadi could not receive calls and visitors. The Nobel Committee said, "Narges Mohammadi's brave struggle has come with tremendous personal costs. The Iranian regime has arrested her 13 times, convicted her five times, and sentenced her to a total of 31 years in prison and 154 lashes. Mohammadi is still in prison.

The Nobel Peace Prize 2023 was awarded to Narges Mohammadi because __________.$r$, $r$["she ran a risk of her life to battle against unfair situations for the oppressed Iranian women", "she tried to overthrow the current government and create a more democratic country", "she was arrested and put into jail several times for unreasonable reasons", "she led a demonstration because of a young lady's death"]$r$::jsonb, $r$["she ran a risk of her life to battle against unfair situations for the oppressed Iranian women"]$r$::jsonb, $r$正確答案：(A)she ran a risk of her life to battle against unfair situations for the oppressed Iranian women。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$281fbf2cdf85871e39bd452eaf568e26b8e30d80d801213a8b8ce74bc9e98f42$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$281fbf2cdf85871e39bd452eaf568e26b8e30d80d801213a8b8ce74bc9e98f42$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The Nobel Peace Prize 2023 was awarded to Iranian activist Narges Mohammadi for her fight against the oppression of women in Iran and her fight to promote human rights and freedom for all.

Born in Zanjan, Mohammadi attended the Imam Khomeini International University, where she received a degree in Physics. During her college years, Mohammadi distinguished herself as an advocate for equality and women's rights. After concluding her studies, she worked as an engineer but also wrote columns for various reform-minded newspapers.

In 2003 she became involved with the Defenders of Human Rights Center in Tehran, an organization founded by Nobel Peace Prize laureate Shirin Ebadi. In 2011 Ms. Mohammadi was arrested for the first time and sentenced to many years of imprisonment for her efforts to assist democratic activists and their families. After securing a bail in 2013, Mohammadi took part in a campaign against the use of the death penalty. She was again arrested in 2015 and was sentenced to additional years behind walls. While in prison she opposed the torture and sexual violence against political prisoners, particularly women.

Last year, after a young Kurdish woman, Mahsa Amini, was killed while in the custody of the Iranian morality police, she again took the lead and expressed support for the demonstrators and organized solidarity actions among her fellow people. "The prison authorities responded by imposing even stricter conditions. Ms. Mohammadi could not receive calls and visitors. The Nobel Committee said, "Narges Mohammadi's brave struggle has come with tremendous personal costs. The Iranian regime has arrested her 13 times, convicted her five times, and sentenced her to a total of 31 years in prison and 154 lashes. Mohammadi is still in prison.

Which of the following word can best describe Narges Mohammadi's personality?$r$, $r$["Inflexible.", "Unyielding.", "Productive.", "Thoughtful."]$r$::jsonb, $r$["Unyielding."]$r$::jsonb, $r$正確答案：(B)Unyielding.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$fea3becc0315b78a52619c840c479e66fc498a666bc139a769b142b5565578a0$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fea3becc0315b78a52619c840c479e66fc498a666bc139a769b142b5565578a0$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The Nobel Peace Prize 2023 was awarded to Iranian activist Narges Mohammadi for her fight against the oppression of women in Iran and her fight to promote human rights and freedom for all.

Born in Zanjan, Mohammadi attended the Imam Khomeini International University, where she received a degree in Physics. During her college years, Mohammadi distinguished herself as an advocate for equality and women's rights. After concluding her studies, she worked as an engineer but also wrote columns for various reform-minded newspapers.

In 2003 she became involved with the Defenders of Human Rights Center in Tehran, an organization founded by Nobel Peace Prize laureate Shirin Ebadi. In 2011 Ms. Mohammadi was arrested for the first time and sentenced to many years of imprisonment for her efforts to assist democratic activists and their families. After securing a bail in 2013, Mohammadi took part in a campaign against the use of the death penalty. She was again arrested in 2015 and was sentenced to additional years behind walls. While in prison she opposed the torture and sexual violence against political prisoners, particularly women.

Last year, after a young Kurdish woman, Mahsa Amini, was killed while in the custody of the Iranian morality police, she again took the lead and expressed support for the demonstrators and organized solidarity actions among her fellow people. "The prison authorities responded by imposing even stricter conditions. Ms. Mohammadi could not receive calls and visitors. The Nobel Committee said, "Narges Mohammadi's brave struggle has come with tremendous personal costs. The Iranian regime has arrested her 13 times, convicted her five times, and sentenced her to a total of 31 years in prison and 154 lashes. Mohammadi is still in prison.

What can we learn from Ms. Narges Mohammadi?$r$, $r$["More advanced knowledge in physics.", "The courage to stand up against unreasonable treatment.", "The responsibility of being a demonstration leader.", "How to create a headline with a shocking piece of news."]$r$::jsonb, $r$["The courage to stand up against unreasonable treatment."]$r$::jsonb, $r$正確答案：(B)The courage to stand up against unreasonable treatment.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$272db0f65fc2a09849b51d40e4f7313369cf5d5cca1174b55e3c844e9a5ced45$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$272db0f65fc2a09849b51d40e4f7313369cf5d5cca1174b55e3c844e9a5ced45$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-68 題】
There is nothing quite so French as a baguette—a long, thin stick of bread that's found in every French bakery in the world. But this traditional food isn't just a snack; the baguette is an important part of French culture. In fact, France even has an official competition to determine the best baguette. The winner supplies baguettes to the president for a year!

The word baguette means "stick," which refers to the bread's shape. To be considered a true baguette, the bread must be crispy on the outside and soft on the inside. It must also be prepared with only four ingredients: wheat flour, water, yeast, and salt. Last, a standard baguette should be about 65 centimeters long.

According to one legend, the baguette was created in Austria by a baker who introduced the steam oven to France in 1839. This baking method made it possible to bake bread with a crispy crust and light center. Another account says that Napoleon Bonaparte asked narrow bread for his soldiers. Unlike round, hard-to-carry breads, stick-shaped bread would slide easily into the soldiers' uniforms.

Baguettes grew in popularity in France throughout the nineteenth century. Early baguettes were much larger than those of today. Measuring around two meters long, these baguettes were carried by delivery women, who piled them like firewood on their backs. When served, these huge baguettes were commonly laid along the dinner table, as they were too long to fit the table's width!

While the bread dates back to the 1800s, the term baguette wasn't regularly used until the 1920s, when a new law prevented bakers from working before 4:00 a.m. Following the law's introduction, bakers started making bread with a long, thin shape so that it would bake faster and be ready in time for breakfast. Baguette began to be used to refer to this fast-baking bread.

Baguette eating comes with its own set of customs. For example, it's considered unlucky to place a baguette upside down on a table. And baguettes are usually broken apart by hand during meals, not sliced with a knife. However you enjoy them, just remember that you're not just eating bread, you're eating a symbol of France!

In the fourth paragraph, what does the word "them" refer to?$r$, $r$["Delivery women.", "Baguettes.", "Firewood.", "Bakers."]$r$::jsonb, $r$["Baguettes."]$r$::jsonb, $r$正確答案：(B)Baguettes.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$75fe083e16a597b243ec14165592ad134eb98a10b74c81318867fab283f24344$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$75fe083e16a597b243ec14165592ad134eb98a10b74c81318867fab283f24344$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 65-68 題】
There is nothing quite so French as a baguette—a long, thin stick of bread that's found in every French bakery in the world. But this traditional food isn't just a snack; the baguette is an important part of French culture. In fact, France even has an official competition to determine the best baguette. The winner supplies baguettes to the president for a year!

The word baguette means "stick," which refers to the bread's shape. To be considered a true baguette, the bread must be crispy on the outside and soft on the inside. It must also be prepared with only four ingredients: wheat flour, water, yeast, and salt. Last, a standard baguette should be about 65 centimeters long.

According to one legend, the baguette was created in Austria by a baker who introduced the steam oven to France in 1839. This baking method made it possible to bake bread with a crispy crust and light center. Another account says that Napoleon Bonaparte asked narrow bread for his soldiers. Unlike round, hard-to-carry breads, stick-shaped bread would slide easily into the soldiers' uniforms.

Baguettes grew in popularity in France throughout the nineteenth century. Early baguettes were much larger than those of today. Measuring around two meters long, these baguettes were carried by delivery women, who piled them like firewood on their backs. When served, these huge baguettes were commonly laid along the dinner table, as they were too long to fit the table's width!

While the bread dates back to the 1800s, the term baguette wasn't regularly used until the 1920s, when a new law prevented bakers from working before 4:00 a.m. Following the law's introduction, bakers started making bread with a long, thin shape so that it would bake faster and be ready in time for breakfast. Baguette began to be used to refer to this fast-baking bread.

Baguette eating comes with its own set of customs. For example, it's considered unlucky to place a baguette upside down on a table. And baguettes are usually broken apart by hand during meals, not sliced with a knife. However you enjoy them, just remember that you're not just eating bread, you're eating a symbol of France!

According to the passage, choose two statements that are NOT true about a baguette.$r$, $r$["The meaning of the word \"baguette\" refers to its round shape.", "A good baguette should be with soft texture but crispy crust.", "Compared to a round one, it can save more time to bake a stick-shape bread.", "It is considered a blessing to lay a baguette upside down on a table."]$r$::jsonb, $r$["The meaning of the word \"baguette\" refers to its round shape.", "It is considered a blessing to lay a baguette upside down on a table."]$r$::jsonb, $r$正確答案：(A)The meaning of the word "baguette" refers to its round shape.、(D)It is considered a blessing to lay a baguette upside down on a table.。$r$, $r${"pickCount": 2, "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$fdbf8a38d3ff4918aba059b50507284f871709d5897302e63e507a4fa722a662$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fdbf8a38d3ff4918aba059b50507284f871709d5897302e63e507a4fa722a662$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-68 題】
There is nothing quite so French as a baguette—a long, thin stick of bread that's found in every French bakery in the world. But this traditional food isn't just a snack; the baguette is an important part of French culture. In fact, France even has an official competition to determine the best baguette. The winner supplies baguettes to the president for a year!

The word baguette means "stick," which refers to the bread's shape. To be considered a true baguette, the bread must be crispy on the outside and soft on the inside. It must also be prepared with only four ingredients: wheat flour, water, yeast, and salt. Last, a standard baguette should be about 65 centimeters long.

According to one legend, the baguette was created in Austria by a baker who introduced the steam oven to France in 1839. This baking method made it possible to bake bread with a crispy crust and light center. Another account says that Napoleon Bonaparte asked narrow bread for his soldiers. Unlike round, hard-to-carry breads, stick-shaped bread would slide easily into the soldiers' uniforms.

Baguettes grew in popularity in France throughout the nineteenth century. Early baguettes were much larger than those of today. Measuring around two meters long, these baguettes were carried by delivery women, who piled them like firewood on their backs. When served, these huge baguettes were commonly laid along the dinner table, as they were too long to fit the table's width!

While the bread dates back to the 1800s, the term baguette wasn't regularly used until the 1920s, when a new law prevented bakers from working before 4:00 a.m. Following the law's introduction, bakers started making bread with a long, thin shape so that it would bake faster and be ready in time for breakfast. Baguette began to be used to refer to this fast-baking bread.

Baguette eating comes with its own set of customs. For example, it's considered unlucky to place a baguette upside down on a table. And baguettes are usually broken apart by hand during meals, not sliced with a knife. However you enjoy them, just remember that you're not just eating bread, you're eating a symbol of France!

Choose a word from paragraph 3 that best fits in the following sentence. Write the correct form of the word in the space provided.

It was said that the ＿＿＿＿ of the baguette was an Australian baker, the first person to bring the steam oven to France in 1839.$r$, $r$[]$r$::jsonb, $r$["creation"]$r$::jsonb, $r$正確答案：creation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["creation"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$d738e774d05ca72962acbf5bcd7f753e2deee6c73c4ee9850658f2700bc040c4$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d738e774d05ca72962acbf5bcd7f753e2deee6c73c4ee9850658f2700bc040c4$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-68 題】
There is nothing quite so French as a baguette—a long, thin stick of bread that's found in every French bakery in the world. But this traditional food isn't just a snack; the baguette is an important part of French culture. In fact, France even has an official competition to determine the best baguette. The winner supplies baguettes to the president for a year!

The word baguette means "stick," which refers to the bread's shape. To be considered a true baguette, the bread must be crispy on the outside and soft on the inside. It must also be prepared with only four ingredients: wheat flour, water, yeast, and salt. Last, a standard baguette should be about 65 centimeters long.

According to one legend, the baguette was created in Austria by a baker who introduced the steam oven to France in 1839. This baking method made it possible to bake bread with a crispy crust and light center. Another account says that Napoleon Bonaparte asked narrow bread for his soldiers. Unlike round, hard-to-carry breads, stick-shaped bread would slide easily into the soldiers' uniforms.

Baguettes grew in popularity in France throughout the nineteenth century. Early baguettes were much larger than those of today. Measuring around two meters long, these baguettes were carried by delivery women, who piled them like firewood on their backs. When served, these huge baguettes were commonly laid along the dinner table, as they were too long to fit the table's width!

While the bread dates back to the 1800s, the term baguette wasn't regularly used until the 1920s, when a new law prevented bakers from working before 4:00 a.m. Following the law's introduction, bakers started making bread with a long, thin shape so that it would bake faster and be ready in time for breakfast. Baguette began to be used to refer to this fast-baking bread.

Baguette eating comes with its own set of customs. For example, it's considered unlucky to place a baguette upside down on a table. And baguettes are usually broken apart by hand during meals, not sliced with a knife. However you enjoy them, just remember that you're not just eating bread, you're eating a symbol of France!

Which word in the last paragraph means "a way of behaving or a belief that has been established for a long time"? Please copy the exact word from the passage.

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["customs"]$r$::jsonb, $r$正確答案：customs。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["customs"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$d2a9b32ed6e47d5cef888ebc31c328f738a9f99b2198db1d70f18160c1537807$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2a9b32ed6e47d5cef888ebc31c328f738a9f99b2198db1d70f18160c1537807$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Our government has been considering purchasing the state-of-art fighter jets from the US in hopes of ＿＿＿＿ the border frequently invaded by China.$r$, $r$[]$r$::jsonb, $r$["defending"]$r$::jsonb, $r$正確答案：defending。$r$, $r${"blanks": [{"hint": "d_____ding", "points": 1, "answers": ["defending"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$4ecc5cda47accf8237ccf39aa9e19acd2f69f4277ac6263982e055bcabf259d9$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ecc5cda47accf8237ccf39aa9e19acd2f69f4277ac6263982e055bcabf259d9$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The TV channel run by the non-government organization is very ＿＿＿＿ for young kids to know more about Taiwan's complicated history.$r$, $r$[]$r$::jsonb, $r$["educational"]$r$::jsonb, $r$正確答案：educational。$r$, $r${"blanks": [{"hint": "e_____l", "points": 1, "answers": ["educational"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$ca1b636e74debbc67b1044c940e1887ba7889483b18e4cf6d57ee993b35e8b07$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca1b636e74debbc67b1044c940e1887ba7889483b18e4cf6d57ee993b35e8b07$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The politician advocating for gender ＿＿＿＿ has helped get a new law passed that makes sure both men and women enjoy the same pay at the workplace.$r$, $r$[]$r$::jsonb, $r$["equality"]$r$::jsonb, $r$正確答案：equality。$r$, $r${"blanks": [{"hint": "e_____y", "points": 1, "answers": ["equality"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$21faebc5261b0b7ac37a67a6e72501d27f483fc40bbed2e35aaf39d12dbdd61b$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$21faebc5261b0b7ac37a67a6e72501d27f483fc40bbed2e35aaf39d12dbdd61b$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Not being able to have kids after many years of trying, the young couple decided to ＿＿＿＿ a baby girl from the orphanage.$r$, $r$[]$r$::jsonb, $r$["adopt"]$r$::jsonb, $r$正確答案：adopt。$r$, $r${"blanks": [{"hint": "a_____t", "points": 1, "answers": ["adopt"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a46489e96473785045ca7c833286e08c40b28e9a23549e9dac7c37fe9c56c695$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a46489e96473785045ca7c833286e08c40b28e9a23549e9dac7c37fe9c56c695$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ female leads in Hayao Miyazaki' animated films try to capture the brave and tough sides of Japanese women in reality.$r$, $r$[]$r$::jsonb, $r$["independent"]$r$::jsonb, $r$正確答案：independent。$r$, $r${"blanks": [{"hint": "i_____y", "points": 1, "answers": ["independent"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$fc9ed65615516122bc483179eabc64cd044f68ba0466f20d836df44d91fbf0a3$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fc9ed65615516122bc483179eabc64cd044f68ba0466f20d836df44d91fbf0a3$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The Central Weather Bureau ＿＿＿＿ issued warnings for dangerous aftermaths that would follow after a magnitude 7.2 earthquake hit the east coast of Taiwan.$r$, $r$[]$r$::jsonb, $r$["currently"]$r$::jsonb, $r$正確答案：currently。$r$, $r${"blanks": [{"hint": "c_____tly", "points": 1, "answers": ["currently"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$b1016b47a63233d7e565b29fe4d219667b0bc7146b7b3c0d5043d06a4155c8c1$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b1016b47a63233d7e565b29fe4d219667b0bc7146b7b3c0d5043d06a4155c8c1$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$People are ＿＿＿＿ to wear masks when they are taking public transportation to ease the spread of the highly contagious disease.$r$, $r$[]$r$::jsonb, $r$["required"]$r$::jsonb, $r$正確答案：required。$r$, $r${"blanks": [{"hint": "r_____ted", "points": 1, "answers": ["required"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$b8794bd7c65dd5d34f11ff600fc6b554a5ec98220c6e20698f355879eb5d7ef7$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b8794bd7c65dd5d34f11ff600fc6b554a5ec98220c6e20698f355879eb5d7ef7$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$All the children yelled excitedly when they saw their favorite Disney characters greeting them during the night ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["parade"]$r$::jsonb, $r$正確答案：parade。$r$, $r${"blanks": [{"hint": "p_____e", "points": 1, "answers": ["parade"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$ce573ae4013d3d41db22af9e0d9bc1e8d83314eb4b129aa2ddbaa9cc481e3c47$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ce573ae4013d3d41db22af9e0d9bc1e8d83314eb4b129aa2ddbaa9cc481e3c47$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$My grandma leaned over to ＿＿＿＿ the password to the bank teller so that no one else could hear that.$r$, $r$[]$r$::jsonb, $r$["whisper"]$r$::jsonb, $r$正確答案：whisper。$r$, $r${"blanks": [{"hint": "w_____r", "points": 1, "answers": ["whisper"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$25c5e46032c1fe72cb079c71d053ace9c500676cc919fd818e796981bc4561de$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$25c5e46032c1fe72cb079c71d053ace9c500676cc919fd818e796981bc4561de$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$If you ＿＿＿＿ say sorry and clearly express how you felt, I believe your girlfriend will forgive you for shouting at her in front of a crowd.$r$, $r$[]$r$::jsonb, $r$["genuinely"]$r$::jsonb, $r$正確答案：genuinely。$r$, $r${"blanks": [{"hint": "g_____ely", "points": 1, "answers": ["genuinely"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a839b630553c8a818cda7062640e4c43715d2fe19f7ae725168d461fe3ae4f74$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a839b630553c8a818cda7062640e4c43715d2fe19f7ae725168d461fe3ae4f74$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$With the ＿＿＿＿ of the presidential election, we can see the candidates spread untruthful facts and exchange hurtful remarks in order to win the election.$r$, $r$[]$r$::jsonb, $r$["approach"]$r$::jsonb, $r$正確答案：approach。$r$, $r${"blanks": [{"hint": "a_____h", "points": 1, "answers": ["approach"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$2109d8e754ce8b40483e4b89b121028c7e66ef5c793b1aba4ad90bebbf6ffad6$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2109d8e754ce8b40483e4b89b121028c7e66ef5c793b1aba4ad90bebbf6ffad6$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$＿＿＿＿ use of cigarettes will increase the possibility of acute heart attack. People who are over the age of fifty are advised to quit it right away.$r$, $r$[]$r$::jsonb, $r$["continuous"]$r$::jsonb, $r$正確答案：continuous。$r$, $r${"blanks": [{"hint": "C_____s", "points": 1, "answers": ["continuous"]}], "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$5474e4cd71b2a89ef69794f5d057089c2478955cce4cb520c0478df11a4e23e8$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5474e4cd71b2a89ef69794f5d057089c2478955cce4cb520c0478df11a4e23e8$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$要弄懂數學概念對 Jane 來說很困難，所以她數學不好。為了不要被當掉，她唯一能做的就是努力念書。

Jane __(81-1)__ (2%) math concepts, so she is not good at math. Not to fail the course, __(81-2)__ (2%).$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$finds it difficult to understand / all she can do is study hard$r$, $r${"referenceAnswer": "finds it difficult to understand / all she can do is study hard", "maxPoints": 4, "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$8cc16823f0f6b9004b4caf3ee7b235a8751a9baee79075527df3fbcc092526c3$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8cc16823f0f6b9004b4caf3ee7b235a8751a9baee79075527df3fbcc092526c3$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L4-L6；Review 2；Live雜誌四月（全）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$公佈成績當天，Jane 雙手顫抖地(tremble)打開她的成績報告。(請用 with+ O.+OC 句型作答）讓她驚喜的是，她考了 80 分，這帶給她很大的成就感。

On the day the results were announced, she opened her exam report __(82-1)__ (2%). To her surprise, she had scored 80 points on the exam __(82-2)__ (2%).$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$with her hands trembling / which gave her a great sense of achievement$r$, $r${"referenceAnswer": "with her hands trembling / which gave her a great sense of achievement", "maxPoints": 4, "paperNumber": "112-2", "paper": "高一 下學期 第二次段考", "source": "minglun-112-2"}$r$::jsonb, $r$bc3be1f90cb171821503da903f98d79faa704442d063469f3afcb2034573ce47$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bc3be1f90cb171821503da903f98d79faa704442d063469f3afcb2034573ce47$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f607e0fe8aba3f0a1b18372225a69746eed07993907f5bc4826c044faaf12445$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a6e8834b09a7acd76627430c7c0df35d6eda553334a3153e0725d4b8d3b460c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$041d1174b1eb98aad1c35f022349205924ef9ee74684fd34d693001200007f1f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$926c03626cc5baa7b179d10779967904091bc225449a5bbbf480d10687a74aab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6f82ed3dfbcf4c0452fd69e3be11302cf2313e39fe3d7259e4c1649c7635ec7a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2408b0c46c2b602bb95a300d6451a3801145d0f59a905593cd0be515c7eeb24$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b956fe07521665096f6e30038081f9f6ef6881e3fb267f5fc5db55f86bd7fd41$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$992ece9f86eefaa08b18aebef4c33e8c885ac8fb2a5441bac28058dc9520cde2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c0949421b245bec8e087a05da1e16e065558b71c51ef08c83c91619c6a828c6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$05b0f384c754837d95623c4ce87e4fb1c5fc30bc4d214e7d7f07d3e41948182a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e337a53c4542d632c1f8c038e4dd1f95012a054e11e66ca08cb0a2fdda03c3b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b568ad53745101b3ddd3bf180b909001ccb76b817b7dffac931c944470a889c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d953fefbaab9ef84221b5f41b26ad01fa51c441e6cdcc1caee787ec909a27553$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99fbc56aed646454a603a9eb13d85e93873a487f298c17ee5df5f5025a4a968b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4cd269e2cd01abaa66d05d51ed3327192a2050268c082e595ed18cbefd0ec8a0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$26ac420584873263e7cede5c88ecc9ab0ff35a9126d53621cd9b129a3d30ad1b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a1c98816dfd69206748564a869e0e27d8c4fbb68c6d2132b2768f0385a172278$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$863926862bfe9ba21b943bfb592ba8726304b121a3c247552d2031477082db38$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$38694ce21e24cb65e8f308901babdfc8c8c3edd60e891f90d195a630e1fe5f6c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a6edd129e6a4a84e5d134b4db995971464808d12b9d8de2a66aa1fa75a90f931$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eaa465c5830dc70845f7847a0e84645998890f384b10ed7d7718dfd570919dfd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$342d01f516d7c7b0349561afb065d1d27fa7608ec6274a12d51ac2e085823d83$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d52b4f6aea4e68e5051d08664d269f7a6b584a01c2a9b01b5b56a5041ff83f8f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$17f948753b622543a11216713f9630d4b0c7291e34b3c8aeed2a19c1b8e5ce39$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca9ad2d869ac93a0cf0253f66ae23f9b9077ed9ec7b8c7cf30aa6a8083fef817$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ffa208aa43fa784329f6fcfaa198a90d12b46228924cdf319bebfc12714547a0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea9b9f7f8b047328a7afa32069cd8025d613ae9bf09819011d5cbbf5a138e85f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1f6229e01d349d1f34b08bc471ddbb7e4db9e689def8c5454fd3c89aa1dfb73a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5fd35ecdea21869fe6f07cbe1282beee88a240bf5280cf1d073ea89927ee8700$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c835de5e6450487940807e080202abbd0fce098bf53b538aea989152f05213b6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b69fab988b9a89756bc546b83b4617df855feb6731c39732ea85e869d284ee7f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f7b69ade4dbb3e11fabc85dc2efa954fa96349a1f8a21232661eac28e5b43de$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c8d649b916cc16a19c9136fdb5529ecc8463244d22da76f094860cf1dc683e64$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d18cd8e2089e15b2e8d488522cf69ef9d9d2e900ae4033c20ed909d5ddc3b254$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f0f8e42d2ac2f87589a74a4bb9335fa2c67bbd1b086ef86c24155670caaa4b6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8aebe98445f9194d68d2a28f054ce1819da7b92a6e4061cf66c69b53f96fd14e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$19e228c38643d3f7b4f2bd03e3ee79fcd3a0ca8c31e4e30f9120e2581fb80d65$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$657126f7861e1492022f0c2f0a0a2a6fdc6199acd971913c9a2ce902d9168ae5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2160e6f5aed0019f121c12d4fb99a4e5adffb9a38c58c9fda27ed8f6340dc7a8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e422b2e787e24aef4393369a73808b9c0b0753b1d26ca70e0b052a057b9ca5bf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5cd513fd635eccad03d54a0e8042308ccbc5b674d1843cb15f92a699374c7c15$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b0177ea610ffb82169f8576b79fae9533169220c1c15535b51891c0480cb47a4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2572bd4a1faf25793476fa31d9d246bb17f1c74fe951184ee2ebc0ce1f7ede32$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c5709a96573e367af6bb16155e485b0f005a818057c793710c28ec555e7fb99$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$25fb4ded8c6d8ee863470147b9a121c551e456f55f9db62a840089e450745aad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78960030bbe80e230996960ff88b23e65a90b2aa7e1c254a7622c627752b8b53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5926ebabdb9b656730922a9beeca84c8dd8836b35f86284d5f03c75592cd8192$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$54d70db6cacc6c60b0aca25c91711c687ac068f290a4bf0fad8830a828f6812f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2b37e0ee68c8ad2754d398f415a35dc428825bb3657e83f4525285d16cc6f3d6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$022ff4674fb5439ad73d3b6df42480e8dd75313baeeae35533f2dff061586dcd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7879dcea5c5b0efb0734553ad5e478535959125efe94ce63f68cc4acb9916eef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c691ce90e81a7bafe48c54c4e6c3e5086d4b4162abf41a265609a6f37f11b127$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0ce13d5524946503097994ca463aa593ec1241b0927b563f9856b6731d74d4f9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e049edfc9b6d84870e14028242b00608f416c6fc471a54245080990907443df0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a6dc39324bdb9be48240513f61ae9ce4eef35c2c767726a43c3e97b075d58d21$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a849088a3de1fb3bdb9077441fb4274e1b0f58da60ecafa8c735c3714a0fc247$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$099ff84f068d2cde3a1e65552a4b8f15ddd048d99addf0d5bf505789c61ef959$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$74f6bf4e89cc521688a5c82f18020ffd91c98a7595d3f5db2b7d3a882d10c775$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ad384e696d1e31a147c446015148c3a62aa0bfe5d9b6fe7f015e0ffa5c9b66b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$44e1492b09694181d5c6f244aa054cca9e470434b5a4e8bffee305d50b8b1775$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78a7a98a97b0b4b0b83cfdf759fbdc9203479108a9d3ddab00095a1471ea4ba4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$281fbf2cdf85871e39bd452eaf568e26b8e30d80d801213a8b8ce74bc9e98f42$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fea3becc0315b78a52619c840c479e66fc498a666bc139a769b142b5565578a0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$272db0f65fc2a09849b51d40e4f7313369cf5d5cca1174b55e3c844e9a5ced45$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$75fe083e16a597b243ec14165592ad134eb98a10b74c81318867fab283f24344$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fdbf8a38d3ff4918aba059b50507284f871709d5897302e63e507a4fa722a662$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d738e774d05ca72962acbf5bcd7f753e2deee6c73c4ee9850658f2700bc040c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2a9b32ed6e47d5cef888ebc31c328f738a9f99b2198db1d70f18160c1537807$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ecc5cda47accf8237ccf39aa9e19acd2f69f4277ac6263982e055bcabf259d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca1b636e74debbc67b1044c940e1887ba7889483b18e4cf6d57ee993b35e8b07$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$21faebc5261b0b7ac37a67a6e72501d27f483fc40bbed2e35aaf39d12dbdd61b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a46489e96473785045ca7c833286e08c40b28e9a23549e9dac7c37fe9c56c695$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fc9ed65615516122bc483179eabc64cd044f68ba0466f20d836df44d91fbf0a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b1016b47a63233d7e565b29fe4d219667b0bc7146b7b3c0d5043d06a4155c8c1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b8794bd7c65dd5d34f11ff600fc6b554a5ec98220c6e20698f355879eb5d7ef7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ce573ae4013d3d41db22af9e0d9bc1e8d83314eb4b129aa2ddbaa9cc481e3c47$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$25c5e46032c1fe72cb079c71d053ace9c500676cc919fd818e796981bc4561de$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a839b630553c8a818cda7062640e4c43715d2fe19f7ae725168d461fe3ae4f74$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2109d8e754ce8b40483e4b89b121028c7e66ef5c793b1aba4ad90bebbf6ffad6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5474e4cd71b2a89ef69794f5d057089c2478955cce4cb520c0478df11a4e23e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8cc16823f0f6b9004b4caf3ee7b235a8751a9baee79075527df3fbcc092526c3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$f6c7134b-c5a5-409c-8cf5-ba8863af0a44$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:859fd075-dbfc-4c71-bcd4-c0e259b5cd95", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bc3be1f90cb171821503da903f98d79faa704442d063469f3afcb2034573ce47$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f607e0fe8aba3f0a1b18372225a69746eed07993907f5bc4826c044faaf12445$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a6e8834b09a7acd76627430c7c0df35d6eda553334a3153e0725d4b8d3b460c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$041d1174b1eb98aad1c35f022349205924ef9ee74684fd34d693001200007f1f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$926c03626cc5baa7b179d10779967904091bc225449a5bbbf480d10687a74aab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6f82ed3dfbcf4c0452fd69e3be11302cf2313e39fe3d7259e4c1649c7635ec7a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2408b0c46c2b602bb95a300d6451a3801145d0f59a905593cd0be515c7eeb24$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b956fe07521665096f6e30038081f9f6ef6881e3fb267f5fc5db55f86bd7fd41$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$992ece9f86eefaa08b18aebef4c33e8c885ac8fb2a5441bac28058dc9520cde2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c0949421b245bec8e087a05da1e16e065558b71c51ef08c83c91619c6a828c6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$05b0f384c754837d95623c4ce87e4fb1c5fc30bc4d214e7d7f07d3e41948182a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e337a53c4542d632c1f8c038e4dd1f95012a054e11e66ca08cb0a2fdda03c3b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b568ad53745101b3ddd3bf180b909001ccb76b817b7dffac931c944470a889c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d953fefbaab9ef84221b5f41b26ad01fa51c441e6cdcc1caee787ec909a27553$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99fbc56aed646454a603a9eb13d85e93873a487f298c17ee5df5f5025a4a968b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4cd269e2cd01abaa66d05d51ed3327192a2050268c082e595ed18cbefd0ec8a0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$26ac420584873263e7cede5c88ecc9ab0ff35a9126d53621cd9b129a3d30ad1b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a1c98816dfd69206748564a869e0e27d8c4fbb68c6d2132b2768f0385a172278$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$863926862bfe9ba21b943bfb592ba8726304b121a3c247552d2031477082db38$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$38694ce21e24cb65e8f308901babdfc8c8c3edd60e891f90d195a630e1fe5f6c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a6edd129e6a4a84e5d134b4db995971464808d12b9d8de2a66aa1fa75a90f931$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eaa465c5830dc70845f7847a0e84645998890f384b10ed7d7718dfd570919dfd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$342d01f516d7c7b0349561afb065d1d27fa7608ec6274a12d51ac2e085823d83$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d52b4f6aea4e68e5051d08664d269f7a6b584a01c2a9b01b5b56a5041ff83f8f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$17f948753b622543a11216713f9630d4b0c7291e34b3c8aeed2a19c1b8e5ce39$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca9ad2d869ac93a0cf0253f66ae23f9b9077ed9ec7b8c7cf30aa6a8083fef817$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ffa208aa43fa784329f6fcfaa198a90d12b46228924cdf319bebfc12714547a0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea9b9f7f8b047328a7afa32069cd8025d613ae9bf09819011d5cbbf5a138e85f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1f6229e01d349d1f34b08bc471ddbb7e4db9e689def8c5454fd3c89aa1dfb73a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5fd35ecdea21869fe6f07cbe1282beee88a240bf5280cf1d073ea89927ee8700$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c835de5e6450487940807e080202abbd0fce098bf53b538aea989152f05213b6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b69fab988b9a89756bc546b83b4617df855feb6731c39732ea85e869d284ee7f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f7b69ade4dbb3e11fabc85dc2efa954fa96349a1f8a21232661eac28e5b43de$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c8d649b916cc16a19c9136fdb5529ecc8463244d22da76f094860cf1dc683e64$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d18cd8e2089e15b2e8d488522cf69ef9d9d2e900ae4033c20ed909d5ddc3b254$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f0f8e42d2ac2f87589a74a4bb9335fa2c67bbd1b086ef86c24155670caaa4b6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8aebe98445f9194d68d2a28f054ce1819da7b92a6e4061cf66c69b53f96fd14e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$19e228c38643d3f7b4f2bd03e3ee79fcd3a0ca8c31e4e30f9120e2581fb80d65$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$657126f7861e1492022f0c2f0a0a2a6fdc6199acd971913c9a2ce902d9168ae5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2160e6f5aed0019f121c12d4fb99a4e5adffb9a38c58c9fda27ed8f6340dc7a8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e422b2e787e24aef4393369a73808b9c0b0753b1d26ca70e0b052a057b9ca5bf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5cd513fd635eccad03d54a0e8042308ccbc5b674d1843cb15f92a699374c7c15$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b0177ea610ffb82169f8576b79fae9533169220c1c15535b51891c0480cb47a4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2572bd4a1faf25793476fa31d9d246bb17f1c74fe951184ee2ebc0ce1f7ede32$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c5709a96573e367af6bb16155e485b0f005a818057c793710c28ec555e7fb99$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$25fb4ded8c6d8ee863470147b9a121c551e456f55f9db62a840089e450745aad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78960030bbe80e230996960ff88b23e65a90b2aa7e1c254a7622c627752b8b53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5926ebabdb9b656730922a9beeca84c8dd8836b35f86284d5f03c75592cd8192$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$54d70db6cacc6c60b0aca25c91711c687ac068f290a4bf0fad8830a828f6812f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2b37e0ee68c8ad2754d398f415a35dc428825bb3657e83f4525285d16cc6f3d6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$022ff4674fb5439ad73d3b6df42480e8dd75313baeeae35533f2dff061586dcd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7879dcea5c5b0efb0734553ad5e478535959125efe94ce63f68cc4acb9916eef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c691ce90e81a7bafe48c54c4e6c3e5086d4b4162abf41a265609a6f37f11b127$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0ce13d5524946503097994ca463aa593ec1241b0927b563f9856b6731d74d4f9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e049edfc9b6d84870e14028242b00608f416c6fc471a54245080990907443df0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a6dc39324bdb9be48240513f61ae9ce4eef35c2c767726a43c3e97b075d58d21$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a849088a3de1fb3bdb9077441fb4274e1b0f58da60ecafa8c735c3714a0fc247$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$099ff84f068d2cde3a1e65552a4b8f15ddd048d99addf0d5bf505789c61ef959$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$74f6bf4e89cc521688a5c82f18020ffd91c98a7595d3f5db2b7d3a882d10c775$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ad384e696d1e31a147c446015148c3a62aa0bfe5d9b6fe7f015e0ffa5c9b66b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$44e1492b09694181d5c6f244aa054cca9e470434b5a4e8bffee305d50b8b1775$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78a7a98a97b0b4b0b83cfdf759fbdc9203479108a9d3ddab00095a1471ea4ba4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$281fbf2cdf85871e39bd452eaf568e26b8e30d80d801213a8b8ce74bc9e98f42$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fea3becc0315b78a52619c840c479e66fc498a666bc139a769b142b5565578a0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$272db0f65fc2a09849b51d40e4f7313369cf5d5cca1174b55e3c844e9a5ced45$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$75fe083e16a597b243ec14165592ad134eb98a10b74c81318867fab283f24344$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fdbf8a38d3ff4918aba059b50507284f871709d5897302e63e507a4fa722a662$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d738e774d05ca72962acbf5bcd7f753e2deee6c73c4ee9850658f2700bc040c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2a9b32ed6e47d5cef888ebc31c328f738a9f99b2198db1d70f18160c1537807$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ecc5cda47accf8237ccf39aa9e19acd2f69f4277ac6263982e055bcabf259d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca1b636e74debbc67b1044c940e1887ba7889483b18e4cf6d57ee993b35e8b07$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$21faebc5261b0b7ac37a67a6e72501d27f483fc40bbed2e35aaf39d12dbdd61b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a46489e96473785045ca7c833286e08c40b28e9a23549e9dac7c37fe9c56c695$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fc9ed65615516122bc483179eabc64cd044f68ba0466f20d836df44d91fbf0a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b1016b47a63233d7e565b29fe4d219667b0bc7146b7b3c0d5043d06a4155c8c1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b8794bd7c65dd5d34f11ff600fc6b554a5ec98220c6e20698f355879eb5d7ef7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ce573ae4013d3d41db22af9e0d9bc1e8d83314eb4b129aa2ddbaa9cc481e3c47$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$25c5e46032c1fe72cb079c71d053ace9c500676cc919fd818e796981bc4561de$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a839b630553c8a818cda7062640e4c43715d2fe19f7ae725168d461fe3ae4f74$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2109d8e754ce8b40483e4b89b121028c7e66ef5c793b1aba4ad90bebbf6ffad6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5474e4cd71b2a89ef69794f5d057089c2478955cce4cb520c0478df11a4e23e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8cc16823f0f6b9004b4caf3ee7b235a8751a9baee79075527df3fbcc092526c3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第二次期中考 英文$r$, $r${"paperNumber": 82, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bc3be1f90cb171821503da903f98d79faa704442d063469f3afcb2034573ce47$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
