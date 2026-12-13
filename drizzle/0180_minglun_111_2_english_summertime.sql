-- 明倫高中 111-2 第二次期中考 英文（高一，111 學年度第 2 學期，第二次期中考／二段）：
-- 43 single-choice + 45 fill + 1 translation questions, target_score 96.
-- Source: Wei's own paper (臺北市立明倫高級中學 111學年度 第2學期
-- 第二次期中考 一年級 英文 科試題卷，適用班級 101-115，考試範圍：龍騰版
-- B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書
-- Level III U6 至 U9，【試題共 5 頁】，共 8 頁 PDF：試題 5 頁 + 答案卷 1 頁
-- + 標準答案表 1 頁 + 空白 2 頁）。題目、選項與題組文章逐字轉錄自試卷原文，
-- 未改寫、未改述、未生成任何題目；答案取自本卷自己的答案卷（PDF p.7 標準答案表
-- 1-100 給 Q1-68；p.5 填寫式答案卷給 Q69-70、V 拼字 1-12、VI-A 1-6、VI-B 參考句）。
-- 解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高一 下學期 第二次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」).
-- The Summertime / African American English reading (Q64-70) is the paper's most
-- prominent topic and gives the SQL slug (summertime). School/year/scope live only
-- in this header comment and in question metadata (provenance), never in the title.
--
-- GRADE: 1 (高一， header 一年級 英文 科試題卷）. Grade IS in the SQL:
-- formal_scope.grade = 1 and question_banks.grade = "1".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in this SQL:
-- formal_scope.semester = 2 (jsonb, no migration needed; /exam-hubs/available
-- already returns formalScope). Recorded also in the transcription JSONs
-- ("semester": "下學期") and transcription.md. NOT in question_banks (that
-- would need an endpoint change).
-- 段：第二次期中考 = 二段.
--
-- SCORE: target 96. The paper EXPLICITLY assigns per-question points in section IV
-- （閱讀測驗及混合題 15%: 除第 69 題外 每題 2 分；第 69 題共 3 格 每格 1 分；
-- p.5 key sheet: 70 題 2 分）, so Q64-68 are 2 pts each and Q70 is 2 pts (1 pt per
-- blank). Q69 is 3 pts total: the paper counts (a) as ONE 格 (1 pt) even though it
-- has TWO physical blanks ("Have you not been late..."), so the (a) blanks split
-- 0.5 + 0.5 and (b)/(c) are 1 pt each — an interpretation, flagged here and in
-- transcription.md. All other auto-scored questions are 1 pt each. Translation Q89
-- (Part B) is points 0, maxPoints 4, AI-judged, not in target. Check: I 10 + II 28 +
-- III 25 + IV 15 + V 12 + VI-A 6 = 96 auto-scored points; + VI-B 4% = 100%.
--
-- IMAGES: none. This paper has no figure, chart, map or picture question.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 88 for Q89). now() is
-- constant inside one transaction,
-- so without the offset all 89 rows would tie and ORDER BY created_at (the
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
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   Q1-10 文意字彙與片語： 10 single; Q11-38 克漏字選擇： 28 single
--   (11-17 rain/plants 7, 18-24 Malala 7, 25-32 Walt Disney 8, 33-38 animals 6);
--   Q39-63 文意選填： 25 — INCLUDED as type "fill", 1 blank each, 1 pt each,
--   with metadata.wordBank (the group's printed option list: 39-43 siesta 5,
--   44-48 Gold Museum 5, 49-53 corpse flower 6, 54-58 Cornell notes 8,
--   59-63 desalination 6); Q64-70 閱讀測驗及混合題： 5 single (64-65 garlic,
--   66-68 Summertime/AAE) at 2 pts each + Q69 dialogue fill (4 blanks, 3 pts)
--   + Q70 phonetic fill (2 blanks f/n, 2 pts); Q71-82 文意字彙 (spelling,
--   paper-numbered 1-12): 12 — INCLUDED as type "fill", 1 blank each, 1 pt each,
--   letter hints in metadata.blanks[0].hint; Q83-88 引導式翻譯 (paper Part A 1-6):
--   6 — INCLUDED as type "fill", 1 blank each, 1 pt each (Q84 has two accepted
--   answers: "spring into action" OR "take immediate action"); Q89 整句式翻譯
--   (paper Part B 1): 1 — INCLUDED as type "translation", points 0, maxPoints 4.
-- TOTAL in this SQL: 89 questions (43 single + 45 fill + 1 translation),
-- 1 hub, 1 bank. TOTAL paper questions: 89 (all in SQL now; nothing held).
--
-- ANSWER-KEY COVERAGE: all 89 key entries read from the paper's own key
-- (PDF p.7 standard answer table for Q1-68; PDF p.5 filled answer sheet for
-- Q69-70, V, VI); none guessed EXCEPT the two 送分 answers below, which are
-- flagged as inferences and need Wei/parent confirmation.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every blank-filling answer code
-- exists in its group option bank; every spelling hint matches its answer;
-- Q69/Q70/VI-A blank answers match answers.json. Semantic spot-checks pass:
-- e.g. Q1 A (considerable), Q11 C (with), Q14 B (around the corner), Q20 B
-- (Carrying out), Q25 A (having entertained), Q28 C (first introduced), Q39 A
-- (labor), Q44 E (numerous), Q49 B (resembles), Q53 AB (suck), Q56 AD (restrict),
-- Q59 E (given), Q64 D, Q66 B, Q67 A, Q71 surgery, Q82 apologized, Q83 stomach.
-- TWO FREE POINTS (送分, key gives NO letter — stored with metadata.freePoint:
-- true, always awarded, result card shows 「此題送分」):
--   (1) Q31 single: stored answer B "paid off" — the ONLY idiomatic option
--       ("his efforts really paid off"); a semantic inference, NOT a key letter.
--   (2) Q42 fill (siesta bank): stored answer "implemented" — by bank elimination
--       (the only unused word in the 39-43 bank: 39 labor, 40 endured, 41 shifts,
--       43 numbered); NOT a key letter. Both need Wei/parent confirmation.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q31 stem prints the garbled
-- "In fact, in his many years of his efforts really __31__." (2) Q32 stem prints
-- "by moving on untiringly". (3) Siesta passage prints "In 2016. Span's prime
-- minister" and "It was believed that people from the countryside to cities during
-- the 20th century brought siesta there." (missing verb). (4) Gold Museum passage
-- prints "One of the most attractions" and "According to some documentary evidences".
-- (5) Corpse flower passage prints "in full bloom, Huge crowds gather" and
-- "will eventually __52__ to death, Next, the plant will start to __53__".
-- (6) Q52/Q53, Q56/Q57 and Q59/Q60 each share one printed sentence; blank-filling
-- stems are the full group passage with only the target marker replaced, so they
-- stay unique. (7) AAE passage prints "Some black people even use \"ain't\" rather
-- than \"don't or \"doesn't\"." (unbalanced quote) and "He don't do nothing,"
-- (double negative, intentional dialect example). (8) V item 9 stem prints "they are
-- morely likely to forgive you" ("morely"). (9) V key table (p.5) misprints item 10
-- as "11. absolutely" (two "11"s — the first cell should be 10). (10) Part B header
-- says "(4%)" on the question page but "(3%)" on the key page (6% + 4% = 10% total,
-- so 3% is a typo). (11) VI-B referenceAnswer keeps the key's "[what]" and "(to)"
-- alternates verbatim; the key's "/" segment marks are removed. (12) Spelling
-- letter-hint underscore counts follow the missing-letter count (renders show
-- proportional blanks). (13) PDF pp.6 and p.8 are blank scan pages.
--
-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$高一 下學期 第二次段考 專屬題庫$r$, $r$明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3$r$, $r$exam$r$, $r${"examHubId": "aa1c2662-f7c7-4fde-80a8-356c182cdcf3"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3$r$);

-- Exam hub (published, any school, grade 1, 第二次期中考）
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$aa1c2662-f7c7-4fde-80a8-356c182cdcf3$r$::uuid, $r$高一 下學期 第二次段考$r$, $r$senior$r$, $r$$r$, 1, $r$第二次期中考$r$, 96, NULL, NULL, $r$published$r$, $r$高一 下學期 第二次段考：89 題（43 題單選題＋45 題填充題＋1 題翻譯題），自動計分滿分 96 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "第二次期中考", "semester": 2, "chapters": ["龍騰版 B2 L4-L6・Review 2", "Live ABC 三月號 3月27日至3月31日・4月號", "單字書 Level III U6 至 U9"], "units": [], "vocabularyRange": ["Level III U6 至 U9"], "questionTypes": ["single", "fill", "translation"], "difficulty": "normal", "timeLimitSeconds": 5340}$r$::jsonb, $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$aa1c2662-f7c7-4fde-80a8-356c182cdcf3$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Typhoon Haiyan caused ______ damage to Philippine islands in 2013, some of which were almost ruined.$r$, $r$["considerable", "scarce", "vertical", "consumptive"]$r$::jsonb, $r$["considerable"]$r$::jsonb, $r$正確答案：(A)considerable。$r$, $r${"paperNumber": 1, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$eb34c091101807bed37d75e175c66a0720ef4fc5f1548bfca5d3e8807bf8aefc$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eb34c091101807bed37d75e175c66a0720ef4fc5f1548bfca5d3e8807bf8aefc$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$There has been a ______ increase in the number of divorcing couples recently, which might indicate that more and more couples fail in communicating well with each other.$r$, $r$["suspicious", "significant", "subordinate", "sufficient"]$r$::jsonb, $r$["significant"]$r$::jsonb, $r$正確答案：(B)significant。$r$, $r${"paperNumber": 2, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$185b7492d8db0587655645d97cbcf5c505efff6233d0123a524dc0ca014cfc2b$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$185b7492d8db0587655645d97cbcf5c505efff6233d0123a524dc0ca014cfc2b$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Last night a severe accident happened in the superhighway and luckily all of the people in these cars ______.$r$, $r$["survived", "deceased", "sustained", "assumed"]$r$::jsonb, $r$["survived"]$r$::jsonb, $r$正確答案：(A)survived。$r$, $r${"paperNumber": 3, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$3a7da9a9c441963bf73134ab8e906a7f50aa48499e1355f22d3912f37e41c175$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3a7da9a9c441963bf73134ab8e906a7f50aa48499e1355f22d3912f37e41c175$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Nowadays parents mostly hold a(n) ______ attitude toward children's marriage, which gives children more freedom in choosing their married couples.$r$, $r$["strict", "impractical", "liberal", "conservative"]$r$::jsonb, $r$["liberal"]$r$::jsonb, $r$正確答案：(C)liberal。$r$, $r${"paperNumber": 4, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$be9ff007cae6849be264b71be371fdb69f8ef829b6f44b2195d119ff5ff169fd$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$be9ff007cae6849be264b71be371fdb69f8ef829b6f44b2195d119ff5ff169fd$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The mechanic took the motor of the car ______ to see why it broke down.$r$, $r$["aloof", "aside", "apart", "abroad"]$r$::jsonb, $r$["apart"]$r$::jsonb, $r$正確答案：(C)apart。$r$, $r${"paperNumber": 5, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$debb7ba12f8bd81302aea90a93ec3df87fe9a1f1dbf07e97f50dac81149475ba$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$debb7ba12f8bd81302aea90a93ec3df87fe9a1f1dbf07e97f50dac81149475ba$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$To reduce the cost, many manufacturers hire ______ staff.$r$, $r$["permanent", "affordable", "casual", "temporary"]$r$::jsonb, $r$["temporary"]$r$::jsonb, $r$正確答案：(D)temporary。$r$, $r${"paperNumber": 6, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$222bb19ee394c1e6759cb94c9bb1a4600646404b6daab45af5ad2032a7a7e7ca$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$222bb19ee394c1e6759cb94c9bb1a4600646404b6daab45af5ad2032a7a7e7ca$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$If you want to lower your high blood sugar level, you have to ______ dessert temptation.$r$, $r$["consist", "resist", "insist", "persist"]$r$::jsonb, $r$["resist"]$r$::jsonb, $r$正確答案：(B)resist。$r$, $r${"paperNumber": 7, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$8efff435005c3f3d3698f73ec7abff0ac8956d3d07684f2221b4c7fc619ee95e$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8efff435005c3f3d3698f73ec7abff0ac8956d3d07684f2221b4c7fc619ee95e$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The super north-south highways in Taiwan have ______ numbers. For instance, we call the one from Keelung to Kaohsiung National Highway No.1.$r$, $r$["even", "singular", "prime", "odd"]$r$::jsonb, $r$["odd"]$r$::jsonb, $r$正確答案：(D)odd。$r$, $r${"paperNumber": 8, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$61508b8048956600b6f4b19df53e38162076f42e80ba2e686faf369d2eb77d4d$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$61508b8048956600b6f4b19df53e38162076f42e80ba2e686faf369d2eb77d4d$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Research ______ the use of faster-than-light space shuttle has been done by the scientist Harold White for many years.$r$, $r$["involving", "identifying", "affording", "attaching"]$r$::jsonb, $r$["involving"]$r$::jsonb, $r$正確答案：(A)involving。$r$, $r${"paperNumber": 9, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$72e87824fd7088132bfae8829dac62765d3433ceda0630ec4b9742cfcfb4a984$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$72e87824fd7088132bfae8829dac62765d3433ceda0630ec4b9742cfcfb4a984$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$At night, festival days during Double Tenth Day are ______ with fireworks displays exploding above.$r$, $r$["hopped on", "capped off", "made up", "heaped up"]$r$::jsonb, $r$["capped off"]$r$::jsonb, $r$正確答案：(B)capped off。$r$, $r${"paperNumber": 10, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2"}$r$::jsonb, $r$f46f57909f9d0d973dfc756676e455e1a67661cd2cfc90288f45905c16365916$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f46f57909f9d0d973dfc756676e455e1a67661cd2cfc90288f45905c16365916$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
How can we know the arrival of rain? The answer seems to observe the kind of clouds. But in fact, plants sometimes provide scientists __11__ more clues. In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it. But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature. Thus, when humidity rises in the natural environment, some plants' stronger odor comes. This tells us that a rain shower will be __14__. Actually, some plants are extremely sensitive to rain. For example, dandelion feels rain coming soon with its flowers __15__. In extremely dry natural environments, like deserts, "superbloom" sometimes shows up. In such an extremely dry environment, some plants suddenly bloom as a rain shower shows up. They even evolve into the species which sleep for many years __16__ rain comes. Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.

But in fact, plants sometimes provide scientists __11__ more clues.$r$, $r$["to", "in", "with", "for"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(C)with。$r$, $r${"paperNumber": 11, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "11-17"}$r$::jsonb, $r$f6646af281e7bba4fd239dd5fc5c4d4fcda092cf0cdcb66b34a663788abe4cba$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f6646af281e7bba4fd239dd5fc5c4d4fcda092cf0cdcb66b34a663788abe4cba$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
How can we know the arrival of rain? The answer seems to observe the kind of clouds. But in fact, plants sometimes provide scientists __11__ more clues. In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it. But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature. Thus, when humidity rises in the natural environment, some plants' stronger odor comes. This tells us that a rain shower will be __14__. Actually, some plants are extremely sensitive to rain. For example, dandelion feels rain coming soon with its flowers __15__. In extremely dry natural environments, like deserts, "superbloom" sometimes shows up. In such an extremely dry environment, some plants suddenly bloom as a rain shower shows up. They even evolve into the species which sleep for many years __16__ rain comes. Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.

In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it.$r$, $r$["take up", "fit in", "fill in", "put up"]$r$::jsonb, $r$["fit in"]$r$::jsonb, $r$正確答案：(B)fit in。$r$, $r${"paperNumber": 12, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "11-17"}$r$::jsonb, $r$b22cebb3b6200c55a98f9a94d02f5af44cac4016936b797368c586ead6f8a054$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b22cebb3b6200c55a98f9a94d02f5af44cac4016936b797368c586ead6f8a054$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
How can we know the arrival of rain? The answer seems to observe the kind of clouds. But in fact, plants sometimes provide scientists __11__ more clues. In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it. But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature. Thus, when humidity rises in the natural environment, some plants' stronger odor comes. This tells us that a rain shower will be __14__. Actually, some plants are extremely sensitive to rain. For example, dandelion feels rain coming soon with its flowers __15__. In extremely dry natural environments, like deserts, "superbloom" sometimes shows up. In such an extremely dry environment, some plants suddenly bloom as a rain shower shows up. They even evolve into the species which sleep for many years __16__ rain comes. Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.

But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature.$r$, $r$["where", "which", "that", "what"]$r$::jsonb, $r$["where"]$r$::jsonb, $r$正確答案：(A)where。$r$, $r${"paperNumber": 13, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "11-17"}$r$::jsonb, $r$1c62f6d5bc9d9677d32523a75459a92adbc827523eceac9af5a72a48ed05afc2$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1c62f6d5bc9d9677d32523a75459a92adbc827523eceac9af5a72a48ed05afc2$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
How can we know the arrival of rain? The answer seems to observe the kind of clouds. But in fact, plants sometimes provide scientists __11__ more clues. In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it. But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature. Thus, when humidity rises in the natural environment, some plants' stronger odor comes. This tells us that a rain shower will be __14__. Actually, some plants are extremely sensitive to rain. For example, dandelion feels rain coming soon with its flowers __15__. In extremely dry natural environments, like deserts, "superbloom" sometimes shows up. In such an extremely dry environment, some plants suddenly bloom as a rain shower shows up. They even evolve into the species which sleep for many years __16__ rain comes. Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.

This tells us that a rain shower will be __14__.$r$, $r$["around the clock", "around the corner", "on pins and needles", "under the weather"]$r$::jsonb, $r$["around the corner"]$r$::jsonb, $r$正確答案：(B)around the corner。$r$, $r${"paperNumber": 14, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "11-17"}$r$::jsonb, $r$1d7980c12ad057705e3594e56e28db7c645df9a6a016cdff894d5e33e2491a8a$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1d7980c12ad057705e3594e56e28db7c645df9a6a016cdff894d5e33e2491a8a$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
How can we know the arrival of rain? The answer seems to observe the kind of clouds. But in fact, plants sometimes provide scientists __11__ more clues. In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it. But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature. Thus, when humidity rises in the natural environment, some plants' stronger odor comes. This tells us that a rain shower will be __14__. Actually, some plants are extremely sensitive to rain. For example, dandelion feels rain coming soon with its flowers __15__. In extremely dry natural environments, like deserts, "superbloom" sometimes shows up. In such an extremely dry environment, some plants suddenly bloom as a rain shower shows up. They even evolve into the species which sleep for many years __16__ rain comes. Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.

For example, dandelion feels rain coming soon with its flowers __15__.$r$, $r$["closing", "being closed", "to close", "closed"]$r$::jsonb, $r$["closed"]$r$::jsonb, $r$正確答案：(D)closed。$r$, $r${"paperNumber": 15, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "11-17"}$r$::jsonb, $r$6bb62d1987e75ef633bf34674a1cccfb7447a41c2ee1f73e681037edfbdec1c1$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6bb62d1987e75ef633bf34674a1cccfb7447a41c2ee1f73e681037edfbdec1c1$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
How can we know the arrival of rain? The answer seems to observe the kind of clouds. But in fact, plants sometimes provide scientists __11__ more clues. In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it. But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature. Thus, when humidity rises in the natural environment, some plants' stronger odor comes. This tells us that a rain shower will be __14__. Actually, some plants are extremely sensitive to rain. For example, dandelion feels rain coming soon with its flowers __15__. In extremely dry natural environments, like deserts, "superbloom" sometimes shows up. In such an extremely dry environment, some plants suddenly bloom as a rain shower shows up. They even evolve into the species which sleep for many years __16__ rain comes. Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.

They even evolve into the species which sleep for many years __16__ rain comes.$r$, $r$["unless", "lest", "until", "as"]$r$::jsonb, $r$["until"]$r$::jsonb, $r$正確答案：(C)until。$r$, $r${"paperNumber": 16, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "11-17"}$r$::jsonb, $r$093f02cb91c00d7d73be0894fa7fb41c5271738fac616f5c41a4716016ad4c6d$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$093f02cb91c00d7d73be0894fa7fb41c5271738fac616f5c41a4716016ad4c6d$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
How can we know the arrival of rain? The answer seems to observe the kind of clouds. But in fact, plants sometimes provide scientists __11__ more clues. In human society, newcomers have to __12__ well with the group they join right now if they want to survive in it. But, plants have to look for the natural environments __13__ there is sufficient water if they want to survive in nature. Thus, when humidity rises in the natural environment, some plants' stronger odor comes. This tells us that a rain shower will be __14__. Actually, some plants are extremely sensitive to rain. For example, dandelion feels rain coming soon with its flowers __15__. In extremely dry natural environments, like deserts, "superbloom" sometimes shows up. In such an extremely dry environment, some plants suddenly bloom as a rain shower shows up. They even evolve into the species which sleep for many years __16__ rain comes. Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.

Thus, sometimes, __17__ meteorologists, botanists can tell us when rain comes.$r$, $r$["except for", "apart from", "rather than", "anything but"]$r$::jsonb, $r$["apart from"]$r$::jsonb, $r$正確答案：(B)apart from。$r$, $r${"paperNumber": 17, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "11-17"}$r$::jsonb, $r$d9d11c92e55aa06a9b2c351bb516d7955660963669b40cb450c07bd52c0f48b9$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d9d11c92e55aa06a9b2c351bb516d7955660963669b40cb450c07bd52c0f48b9$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-24 題】
Malala Yousafzai, a fifteen-year-old girl, started writing blogs for the BBC about life in a society under Taliban rule in 2009. She continued speaking out for equal rights for boys and girls __18__. With her story known all over the world, the Taliban threatened to kill her. On October 9, 2012, the tragedy really happened. A man shot her __19__ the head. __20__ their threat, the Taliban shocked the world. Luckily, she survived surgery at a local hospital. Even after several months, she still __21__ but made a full recovery at last. Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan. Soon, the Malala Fund was established to help empower girls around the globe __23__ education. She tried her best to fight against gender inequality __24__ wins global respect. In 2014, she was awarded the Nobel Peace Prize.

She continued speaking out for equal rights for boys and girls __18__.$r$, $r$["separately", "alike", "diversely", "relatively"]$r$::jsonb, $r$["alike"]$r$::jsonb, $r$正確答案：(B)alike。$r$, $r${"paperNumber": 18, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "18-24"}$r$::jsonb, $r$df9e70152ba05bb526c95d0fe42f54ce32b182dac5d3ee168436fea70c7b4d5f$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$df9e70152ba05bb526c95d0fe42f54ce32b182dac5d3ee168436fea70c7b4d5f$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-24 題】
Malala Yousafzai, a fifteen-year-old girl, started writing blogs for the BBC about life in a society under Taliban rule in 2009. She continued speaking out for equal rights for boys and girls __18__. With her story known all over the world, the Taliban threatened to kill her. On October 9, 2012, the tragedy really happened. A man shot her __19__ the head. __20__ their threat, the Taliban shocked the world. Luckily, she survived surgery at a local hospital. Even after several months, she still __21__ but made a full recovery at last. Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan. Soon, the Malala Fund was established to help empower girls around the globe __23__ education. She tried her best to fight against gender inequality __24__ wins global respect. In 2014, she was awarded the Nobel Peace Prize.

A man shot her __19__ the head.$r$, $r$["across", "on", "in", "with"]$r$::jsonb, $r$["in"]$r$::jsonb, $r$正確答案：(C)in。$r$, $r${"paperNumber": 19, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "18-24"}$r$::jsonb, $r$a5a9111562c3579eea86a483a44d63121198811770ece09201d1a4c77d1ab4b8$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a5a9111562c3579eea86a483a44d63121198811770ece09201d1a4c77d1ab4b8$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-24 題】
Malala Yousafzai, a fifteen-year-old girl, started writing blogs for the BBC about life in a society under Taliban rule in 2009. She continued speaking out for equal rights for boys and girls __18__. With her story known all over the world, the Taliban threatened to kill her. On October 9, 2012, the tragedy really happened. A man shot her __19__ the head. __20__ their threat, the Taliban shocked the world. Luckily, she survived surgery at a local hospital. Even after several months, she still __21__ but made a full recovery at last. Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan. Soon, the Malala Fund was established to help empower girls around the globe __23__ education. She tried her best to fight against gender inequality __24__ wins global respect. In 2014, she was awarded the Nobel Peace Prize.

__20__ their threat, the Taliban shocked the world.$r$, $r$["Carried out", "Carrying out", "To carry out", "Having been carried out"]$r$::jsonb, $r$["Carrying out"]$r$::jsonb, $r$正確答案：(B)Carrying out。$r$, $r${"paperNumber": 20, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "18-24"}$r$::jsonb, $r$38e7c8b738a2ee3e4548c4f51c940b3b43ec5a8d471abce87c8bca896989042f$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$38e7c8b738a2ee3e4548c4f51c940b3b43ec5a8d471abce87c8bca896989042f$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-24 題】
Malala Yousafzai, a fifteen-year-old girl, started writing blogs for the BBC about life in a society under Taliban rule in 2009. She continued speaking out for equal rights for boys and girls __18__. With her story known all over the world, the Taliban threatened to kill her. On October 9, 2012, the tragedy really happened. A man shot her __19__ the head. __20__ their threat, the Taliban shocked the world. Luckily, she survived surgery at a local hospital. Even after several months, she still __21__ but made a full recovery at last. Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan. Soon, the Malala Fund was established to help empower girls around the globe __23__ education. She tried her best to fight against gender inequality __24__ wins global respect. In 2014, she was awarded the Nobel Peace Prize.

Even after several months, she still __21__ but made a full recovery at last.$r$, $r$["had trouble to speak", "had trouble speaking", "couldn't but speak", "kept on speaking"]$r$::jsonb, $r$["had trouble speaking"]$r$::jsonb, $r$正確答案：(B)had trouble speaking。$r$, $r${"paperNumber": 21, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "18-24"}$r$::jsonb, $r$0e537eadb9f213dd064095c6e683e7e65216937d9a383b2b2ca64e939e90001d$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0e537eadb9f213dd064095c6e683e7e65216937d9a383b2b2ca64e939e90001d$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-24 題】
Malala Yousafzai, a fifteen-year-old girl, started writing blogs for the BBC about life in a society under Taliban rule in 2009. She continued speaking out for equal rights for boys and girls __18__. With her story known all over the world, the Taliban threatened to kill her. On October 9, 2012, the tragedy really happened. A man shot her __19__ the head. __20__ their threat, the Taliban shocked the world. Luckily, she survived surgery at a local hospital. Even after several months, she still __21__ but made a full recovery at last. Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan. Soon, the Malala Fund was established to help empower girls around the globe __23__ education. She tried her best to fight against gender inequality __24__ wins global respect. In 2014, she was awarded the Nobel Peace Prize.

Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan.$r$, $r$["calling for", "called for", "which was called for", "was called for"]$r$::jsonb, $r$["calling for"]$r$::jsonb, $r$正確答案：(A)calling for。$r$, $r${"paperNumber": 22, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "18-24"}$r$::jsonb, $r$4d7fdefdfac0083e82b00beef0a752667fd747a582306c5df6aa20b6b9835f98$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4d7fdefdfac0083e82b00beef0a752667fd747a582306c5df6aa20b6b9835f98$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-24 題】
Malala Yousafzai, a fifteen-year-old girl, started writing blogs for the BBC about life in a society under Taliban rule in 2009. She continued speaking out for equal rights for boys and girls __18__. With her story known all over the world, the Taliban threatened to kill her. On October 9, 2012, the tragedy really happened. A man shot her __19__ the head. __20__ their threat, the Taliban shocked the world. Luckily, she survived surgery at a local hospital. Even after several months, she still __21__ but made a full recovery at last. Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan. Soon, the Malala Fund was established to help empower girls around the globe __23__ education. She tried her best to fight against gender inequality __24__ wins global respect. In 2014, she was awarded the Nobel Peace Prize.

Soon, the Malala Fund was established to help empower girls around the globe __23__ education.$r$, $r$["with", "on", "through", "for"]$r$::jsonb, $r$["through"]$r$::jsonb, $r$正確答案：(C)through。$r$, $r${"paperNumber": 23, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "18-24"}$r$::jsonb, $r$5885f41630a9578ef5473a3228181c5e4a02dd1cbf307246a7bfc7b83aa35198$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5885f41630a9578ef5473a3228181c5e4a02dd1cbf307246a7bfc7b83aa35198$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-24 題】
Malala Yousafzai, a fifteen-year-old girl, started writing blogs for the BBC about life in a society under Taliban rule in 2009. She continued speaking out for equal rights for boys and girls __18__. With her story known all over the world, the Taliban threatened to kill her. On October 9, 2012, the tragedy really happened. A man shot her __19__ the head. __20__ their threat, the Taliban shocked the world. Luckily, she survived surgery at a local hospital. Even after several months, she still __21__ but made a full recovery at last. Many were inspired by her efforts, and over two million supporters worldwide signed a statement __22__ equal education in Pakistan. Soon, the Malala Fund was established to help empower girls around the globe __23__ education. She tried her best to fight against gender inequality __24__ wins global respect. In 2014, she was awarded the Nobel Peace Prize.

She tried her best to fight against gender inequality __24__ wins global respect.$r$, $r$["what", "that", ", which", "which"]$r$::jsonb, $r$[", which"]$r$::jsonb, $r$正確答案：(C), which。$r$, $r${"paperNumber": 24, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "18-24"}$r$::jsonb, $r$558924539446fd0b19a6fd3db97294e89276a7a19a308f3b41929a6d98a4751c$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$558924539446fd0b19a6fd3db97294e89276a7a19a308f3b41929a6d98a4751c$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971.$r$, $r$["having entertained", "entertained", "and entertaining", "entertaining"]$r$::jsonb, $r$["having entertained"]$r$::jsonb, $r$正確答案：(A)having entertained。$r$, $r${"paperNumber": 25, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32"}$r$::jsonb, $r$ef9e2ca2401564ebaf0093ac7262c885d83136e4fb45d2b80e4a0131451b09d3$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ef9e2ca2401564ebaf0093ac7262c885d83136e4fb45d2b80e4a0131451b09d3$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams.$r$, $r$["consistently", "consequently", "conversely", "consciously"]$r$::jsonb, $r$["consistently"]$r$::jsonb, $r$正確答案：(A)consistently。$r$, $r${"paperNumber": 26, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32"}$r$::jsonb, $r$f0f59f58b9ebd39aba899525a74492abc59e6993a6ed7b0a7d1348e21027b741$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f0f59f58b9ebd39aba899525a74492abc59e6993a6ed7b0a7d1348e21027b741$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

The message is __27__ in the song When You Wish Upon a Star.$r$, $r$["conveyed", "transported", "detached", "conspired"]$r$::jsonb, $r$["conveyed"]$r$::jsonb, $r$正確答案：(A)conveyed。$r$, $r${"paperNumber": 27, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32"}$r$::jsonb, $r$06ad63e30d9d91d120c95369a95dfd43c8acc5f2b495d6f7cf38c6da3f07986b$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$06ad63e30d9d91d120c95369a95dfd43c8acc5f2b495d6f7cf38c6da3f07986b$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme."$r$, $r$["was first introduced", "had first introduced", "first introduced", "first introducing"]$r$::jsonb, $r$["first introduced"]$r$::jsonb, $r$正確答案：(C)first introduced。$r$, $r${"paperNumber": 28, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32"}$r$::jsonb, $r$4e45cf420de3874d6f53ba403ea771fb71fb3c3c12c3e6bcc00801747df850cb$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e45cf420de3874d6f53ba403ea771fb71fb3c3c12c3e6bcc00801747df850cb$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

Walt Disney's road to success can also be __29__ as an excellent example of the same idea.$r$, $r$["thought", "seen", "placed", "served"]$r$::jsonb, $r$["seen"]$r$::jsonb, $r$正確答案：(B)seen。$r$, $r${"paperNumber": 29, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32"}$r$::jsonb, $r$2c32dddcdd3a5580401ae60bba78bee408a256524ec08722d60c571bd12925f1$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2c32dddcdd3a5580401ae60bba78bee408a256524ec08722d60c571bd12925f1$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

__30__ he faced a lot of failures, he still believed that someday he could succeed.$r$, $r$["While", "Therefore", "Despite", "Unless"]$r$::jsonb, $r$["While"]$r$::jsonb, $r$正確答案：(A)While。$r$, $r${"paperNumber": 30, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32"}$r$::jsonb, $r$c32b67797c81eaffcf6cd004993a41d6eed608fd8f4cc4506b888d2a5066834d$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c32b67797c81eaffcf6cd004993a41d6eed608fd8f4cc4506b888d2a5066834d$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

In fact, in his many years of his efforts really __31__.$r$, $r$["got off", "paid off", "took off", "set off"]$r$::jsonb, $r$["paid off"]$r$::jsonb, $r$正確答案：(B)paid off。此題送分。$r$, $r${"paperNumber": 31, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32", "freePoint": true}$r$::jsonb, $r$826e6fa947f3bde126d1d890fe34530de54f17c31e16e39df78afd34a5481710$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$826e6fa947f3bde126d1d890fe34530de54f17c31e16e39df78afd34a5481710$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 25-32 題】
The Walt Disney Company was built in 1923. It has been noted for giving joy to people around the world since the animated movie Snow White was shown in 1937. Walt Disney World Resort became another well-known company, __25__ billions of souls around the world with theme parks since 1971. Besides, the company __26__ brought the public a positive message: Never give up looking for your dreams. The message is __27__ in the song When You Wish Upon a Star. The song is played before the opening credits of most Disney movies and performed during parades at its theme park. The song, __28__ in the 1940 Disney movie Pinocchio, tells us: "If your heart is in your dreams, no request is too extreme." Namely, it means that nothing in the world can stop you from achieving your dreams, if you really want to make them come true. Walt Disney's road to success can also be __29__ as an excellent example of the same idea. __30__ he faced a lot of failures, he still believed that someday he could succeed. In fact, in his many years of his efforts really __31__. In fact, he laid the foundation for his success after creating a cheerful little character called Mickey Mouse. His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.

His success proved that people could __32__ to overcome all difficulties along the way by moving on untiringly.$r$, $r$["stick", "dedicate", "maintain", "manage"]$r$::jsonb, $r$["manage"]$r$::jsonb, $r$正確答案：(D)manage。$r$, $r${"paperNumber": 32, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "25-32"}$r$::jsonb, $r$00c8f6f61d14f4a3ec5f7890d04fed9a57cd9ac9180420182fe3fabd00f55be3$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$00c8f6f61d14f4a3ec5f7890d04fed9a57cd9ac9180420182fe3fabd00f55be3$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-38 題】
Animals feel emotions like humans. For example, whales are quite intelligent and can express __33__ if they face their partners' death. They even keep their dead partners company for a long time. In 2018, an orca mother was seen dragging her dead child around for weeks as she __34__ its death. Another example shows that whales can have __35__ for other species. Humpback whales have been observed fighting with orcas to protect seals. They keep the seals out of harm's way __36__ lifting them out of the water on their chests or backs. Elephants often stay by dead family members' bodies for a long time. They will __37__ protective behavior toward other animals because they also show their compassion like whales. They are even known to guard some other kinds of animals from predators in the wild. Animals' cooperation often __38__ more chances of survival.

For example, whales are quite intelligent and can express __33__ if they face their partners' death.$r$, $r$["pleasure", "grief", "merriment", "commitment"]$r$::jsonb, $r$["grief"]$r$::jsonb, $r$正確答案：(B)grief。$r$, $r${"paperNumber": 33, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "33-38"}$r$::jsonb, $r$142ff4f3208516e3feb426987588c6f0b3c450ae3e3f4bcfe7be19adc814e518$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$142ff4f3208516e3feb426987588c6f0b3c450ae3e3f4bcfe7be19adc814e518$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-38 題】
Animals feel emotions like humans. For example, whales are quite intelligent and can express __33__ if they face their partners' death. They even keep their dead partners company for a long time. In 2018, an orca mother was seen dragging her dead child around for weeks as she __34__ its death. Another example shows that whales can have __35__ for other species. Humpback whales have been observed fighting with orcas to protect seals. They keep the seals out of harm's way __36__ lifting them out of the water on their chests or backs. Elephants often stay by dead family members' bodies for a long time. They will __37__ protective behavior toward other animals because they also show their compassion like whales. They are even known to guard some other kinds of animals from predators in the wild. Animals' cooperation often __38__ more chances of survival.

In 2018, an orca mother was seen dragging her dead child around for weeks as she __34__ its death.$r$, $r$["mourned", "appreciated", "admired", "adorned"]$r$::jsonb, $r$["mourned"]$r$::jsonb, $r$正確答案：(A)mourned。$r$, $r${"paperNumber": 34, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "33-38"}$r$::jsonb, $r$dc19f0f6ec3bd250b21f14ea608f094b0567023170c09c0e93dfd811ffb78fd1$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dc19f0f6ec3bd250b21f14ea608f094b0567023170c09c0e93dfd811ffb78fd1$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-38 題】
Animals feel emotions like humans. For example, whales are quite intelligent and can express __33__ if they face their partners' death. They even keep their dead partners company for a long time. In 2018, an orca mother was seen dragging her dead child around for weeks as she __34__ its death. Another example shows that whales can have __35__ for other species. Humpback whales have been observed fighting with orcas to protect seals. They keep the seals out of harm's way __36__ lifting them out of the water on their chests or backs. Elephants often stay by dead family members' bodies for a long time. They will __37__ protective behavior toward other animals because they also show their compassion like whales. They are even known to guard some other kinds of animals from predators in the wild. Animals' cooperation often __38__ more chances of survival.

Another example shows that whales can have __35__ for other species.$r$, $r$["discrimination", "distraction", "indifference", "sympathy"]$r$::jsonb, $r$["sympathy"]$r$::jsonb, $r$正確答案：(D)sympathy。$r$, $r${"paperNumber": 35, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "33-38"}$r$::jsonb, $r$c4e609fb58d319b864b2fca86ab263550fffca6e215a7206233cd7bf6284c873$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c4e609fb58d319b864b2fca86ab263550fffca6e215a7206233cd7bf6284c873$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-38 題】
Animals feel emotions like humans. For example, whales are quite intelligent and can express __33__ if they face their partners' death. They even keep their dead partners company for a long time. In 2018, an orca mother was seen dragging her dead child around for weeks as she __34__ its death. Another example shows that whales can have __35__ for other species. Humpback whales have been observed fighting with orcas to protect seals. They keep the seals out of harm's way __36__ lifting them out of the water on their chests or backs. Elephants often stay by dead family members' bodies for a long time. They will __37__ protective behavior toward other animals because they also show their compassion like whales. They are even known to guard some other kinds of animals from predators in the wild. Animals' cooperation often __38__ more chances of survival.

They keep the seals out of harm's way __36__ lifting them out of the water on their chests or backs.$r$, $r$["with", "on", "to", "by"]$r$::jsonb, $r$["by"]$r$::jsonb, $r$正確答案：(D)by。$r$, $r${"paperNumber": 36, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "33-38"}$r$::jsonb, $r$f7fe2080c4416d0548cc2071e616c47a8587a95e7e6d1b6719a2016d04e2e006$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f7fe2080c4416d0548cc2071e616c47a8587a95e7e6d1b6719a2016d04e2e006$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-38 題】
Animals feel emotions like humans. For example, whales are quite intelligent and can express __33__ if they face their partners' death. They even keep their dead partners company for a long time. In 2018, an orca mother was seen dragging her dead child around for weeks as she __34__ its death. Another example shows that whales can have __35__ for other species. Humpback whales have been observed fighting with orcas to protect seals. They keep the seals out of harm's way __36__ lifting them out of the water on their chests or backs. Elephants often stay by dead family members' bodies for a long time. They will __37__ protective behavior toward other animals because they also show their compassion like whales. They are even known to guard some other kinds of animals from predators in the wild. Animals' cooperation often __38__ more chances of survival.

They will __37__ protective behavior toward other animals because they also show their compassion like whales.$r$, $r$["involve with", "engage in", "rule out", "concern about"]$r$::jsonb, $r$["engage in"]$r$::jsonb, $r$正確答案：(B)engage in。$r$, $r${"paperNumber": 37, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "33-38"}$r$::jsonb, $r$58613d4227fc656a30b72cbb986b15aef0713e694b407e65d0969031fac483ca$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$58613d4227fc656a30b72cbb986b15aef0713e694b407e65d0969031fac483ca$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-38 題】
Animals feel emotions like humans. For example, whales are quite intelligent and can express __33__ if they face their partners' death. They even keep their dead partners company for a long time. In 2018, an orca mother was seen dragging her dead child around for weeks as she __34__ its death. Another example shows that whales can have __35__ for other species. Humpback whales have been observed fighting with orcas to protect seals. They keep the seals out of harm's way __36__ lifting them out of the water on their chests or backs. Elephants often stay by dead family members' bodies for a long time. They will __37__ protective behavior toward other animals because they also show their compassion like whales. They are even known to guard some other kinds of animals from predators in the wild. Animals' cooperation often __38__ more chances of survival.

Animals' cooperation often __38__ more chances of survival.$r$, $r$["results from", "derives from", "results in", "comes about"]$r$::jsonb, $r$["results in"]$r$::jsonb, $r$正確答案：(C)results in。$r$, $r${"paperNumber": 38, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "33-38"}$r$::jsonb, $r$fffa36cf7a19865fee246d9e14ca0ed00663c9a535e0f7cb7f5db9d3c0e38b5c$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fffa36cf7a19865fee246d9e14ca0ed00663c9a535e0f7cb7f5db9d3c0e38b5c$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 39-43 題】
Spain is famous for its long midday break, when traditionally people drift off to sleep for a couple of hours before returning to work. It is called Spanish Siesta. It began as farmers started their work early, stopped for a large meal around noon, and lay down to wait out the worst of the day's heat. In the late afternoon, they came back to the fields and resume their ＿＿＿＿. When the sun set, they stopped their work. It was believed that people from the countryside to cities during the 20th century brought siesta there. Many people thought it __40__ because it was common for people to work two jobs to support their families during the Spanish Civil War. Some people needed time to get from one workplace to another between __41__. It followed that shops in Spain usually shut from two o'clock to four o'clock in the afternoon. In 2016. Span's prime minister attempted to get rid of the two-hour break so the standard business day could end at 6:00 p.m. but the plan was __42__. Still, if the trend toward skipping the afternoon siesta continues, this Spanish tradition's days could be __43__.$r$, $r$[]$r$::jsonb, $r$["labor"]$r$::jsonb, $r$正確答案：labor。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["labor"]}], "wordBank": ["(A) labor", "(B) shifts", "(C) endured", "(D) numbered", "(E) implemented"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$1f9fc6a5ad70d32bf57cbcb137ce789437b5dfdd146abe131796222319bd1226$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1f9fc6a5ad70d32bf57cbcb137ce789437b5dfdd146abe131796222319bd1226$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 39-43 題】
Spain is famous for its long midday break, when traditionally people drift off to sleep for a couple of hours before returning to work. It is called Spanish Siesta. It began as farmers started their work early, stopped for a large meal around noon, and lay down to wait out the worst of the day's heat. In the late afternoon, they came back to the fields and resume their __39__. When the sun set, they stopped their work. It was believed that people from the countryside to cities during the 20th century brought siesta there. Many people thought it ＿＿＿＿ because it was common for people to work two jobs to support their families during the Spanish Civil War. Some people needed time to get from one workplace to another between __41__. It followed that shops in Spain usually shut from two o'clock to four o'clock in the afternoon. In 2016. Span's prime minister attempted to get rid of the two-hour break so the standard business day could end at 6:00 p.m. but the plan was __42__. Still, if the trend toward skipping the afternoon siesta continues, this Spanish tradition's days could be __43__.$r$, $r$[]$r$::jsonb, $r$["endured"]$r$::jsonb, $r$正確答案：endured。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["endured"]}], "wordBank": ["(A) labor", "(B) shifts", "(C) endured", "(D) numbered", "(E) implemented"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$d1d60c30bf0839460ed9efeb81a0735a72e836d2e766602b22a4d52c575d9c4a$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d1d60c30bf0839460ed9efeb81a0735a72e836d2e766602b22a4d52c575d9c4a$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 39-43 題】
Spain is famous for its long midday break, when traditionally people drift off to sleep for a couple of hours before returning to work. It is called Spanish Siesta. It began as farmers started their work early, stopped for a large meal around noon, and lay down to wait out the worst of the day's heat. In the late afternoon, they came back to the fields and resume their __39__. When the sun set, they stopped their work. It was believed that people from the countryside to cities during the 20th century brought siesta there. Many people thought it __40__ because it was common for people to work two jobs to support their families during the Spanish Civil War. Some people needed time to get from one workplace to another between ＿＿＿＿. It followed that shops in Spain usually shut from two o'clock to four o'clock in the afternoon. In 2016. Span's prime minister attempted to get rid of the two-hour break so the standard business day could end at 6:00 p.m. but the plan was __42__. Still, if the trend toward skipping the afternoon siesta continues, this Spanish tradition's days could be __43__.$r$, $r$[]$r$::jsonb, $r$["shifts"]$r$::jsonb, $r$正確答案：shifts。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["shifts"]}], "wordBank": ["(A) labor", "(B) shifts", "(C) endured", "(D) numbered", "(E) implemented"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$4ac5dea146264453ae7e7047575345a44375a24dbc76d770f6afd6f05b389569$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ac5dea146264453ae7e7047575345a44375a24dbc76d770f6afd6f05b389569$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 39-43 題】
Spain is famous for its long midday break, when traditionally people drift off to sleep for a couple of hours before returning to work. It is called Spanish Siesta. It began as farmers started their work early, stopped for a large meal around noon, and lay down to wait out the worst of the day's heat. In the late afternoon, they came back to the fields and resume their __39__. When the sun set, they stopped their work. It was believed that people from the countryside to cities during the 20th century brought siesta there. Many people thought it __40__ because it was common for people to work two jobs to support their families during the Spanish Civil War. Some people needed time to get from one workplace to another between __41__. It followed that shops in Spain usually shut from two o'clock to four o'clock in the afternoon. In 2016. Span's prime minister attempted to get rid of the two-hour break so the standard business day could end at 6:00 p.m. but the plan was ＿＿＿＿. Still, if the trend toward skipping the afternoon siesta continues, this Spanish tradition's days could be __43__.$r$, $r$[]$r$::jsonb, $r$["implemented"]$r$::jsonb, $r$正確答案：implemented。此題送分。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["implemented"]}], "wordBank": ["(A) labor", "(B) shifts", "(C) endured", "(D) numbered", "(E) implemented"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考", "freePoint": true}$r$::jsonb, $r$4a70ffc4de0f17aed5ec13b516b10f7a81672edb86a945e89d08ed3efa7d464a$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4a70ffc4de0f17aed5ec13b516b10f7a81672edb86a945e89d08ed3efa7d464a$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 39-43 題】
Spain is famous for its long midday break, when traditionally people drift off to sleep for a couple of hours before returning to work. It is called Spanish Siesta. It began as farmers started their work early, stopped for a large meal around noon, and lay down to wait out the worst of the day's heat. In the late afternoon, they came back to the fields and resume their __39__. When the sun set, they stopped their work. It was believed that people from the countryside to cities during the 20th century brought siesta there. Many people thought it __40__ because it was common for people to work two jobs to support their families during the Spanish Civil War. Some people needed time to get from one workplace to another between __41__. It followed that shops in Spain usually shut from two o'clock to four o'clock in the afternoon. In 2016. Span's prime minister attempted to get rid of the two-hour break so the standard business day could end at 6:00 p.m. but the plan was __42__. Still, if the trend toward skipping the afternoon siesta continues, this Spanish tradition's days could be ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["numbered"]$r$::jsonb, $r$正確答案：numbered。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["numbered"]}], "wordBank": ["(A) labor", "(B) shifts", "(C) endured", "(D) numbered", "(E) implemented"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$a6ec3080b4e7570ce54780471dfe6ae486b8658cdb2d8b2e11171446ac56eccb$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a6ec3080b4e7570ce54780471dfe6ae486b8658cdb2d8b2e11171446ac56eccb$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Opened in 2004, the Gold Museum is a treasure trove of information of gold mining in Taiwan. The museum houses ＿＿＿＿ gold samples, with the most famous solid gold bar. It weighs about 220 kilograms. After enjoying it, many visitors will enter the Benshan Fifth Tunnel and experience what the conditions were like for the miners of gold. Inside the tunnel, they may find multimedia displays __45__ models of miners along with original mining equipment. In fact, the town surrounding the museum is rich in beautiful __46__. One of the most attractions is Golden Waterfall, whose water is colored gold because of the soil's mineral __47__. As more and more people flock to this town, many restaurants and snack bars appear. Meatballs, stinky tofu and Hakka sticky rice cakes and other countless treats are easily found in its narrow streets. Besides, visitors can take a short walk to Shengping Theater. According to some documentary evidences, __48__ during the 1930s, the movie theater remains popular today because it's an excellent example of an early 19th century theater.$r$, $r$[]$r$::jsonb, $r$["numerous"]$r$::jsonb, $r$正確答案：numerous。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["numerous"]}], "wordBank": ["(A) content", "(B) landscapes", "(C) featuring", "(D) constructed", "(E) numerous"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$aca4e0f0c7a2bbdbf88b97fcba06d7add56507b8ffdd2d76fc1f42edd94d3a0a$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aca4e0f0c7a2bbdbf88b97fcba06d7add56507b8ffdd2d76fc1f42edd94d3a0a$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Opened in 2004, the Gold Museum is a treasure trove of information of gold mining in Taiwan. The museum houses __44__ gold samples, with the most famous solid gold bar. It weighs about 220 kilograms. After enjoying it, many visitors will enter the Benshan Fifth Tunnel and experience what the conditions were like for the miners of gold. Inside the tunnel, they may find multimedia displays ＿＿＿＿ models of miners along with original mining equipment. In fact, the town surrounding the museum is rich in beautiful __46__. One of the most attractions is Golden Waterfall, whose water is colored gold because of the soil's mineral __47__. As more and more people flock to this town, many restaurants and snack bars appear. Meatballs, stinky tofu and Hakka sticky rice cakes and other countless treats are easily found in its narrow streets. Besides, visitors can take a short walk to Shengping Theater. According to some documentary evidences, __48__ during the 1930s, the movie theater remains popular today because it's an excellent example of an early 19th century theater.$r$, $r$[]$r$::jsonb, $r$["featuring"]$r$::jsonb, $r$正確答案：featuring。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["featuring"]}], "wordBank": ["(A) content", "(B) landscapes", "(C) featuring", "(D) constructed", "(E) numerous"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$c22f151e0c8278e4d450f9cca3ac42f93eb1e84cf91750295222e83e3ef85f9c$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c22f151e0c8278e4d450f9cca3ac42f93eb1e84cf91750295222e83e3ef85f9c$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Opened in 2004, the Gold Museum is a treasure trove of information of gold mining in Taiwan. The museum houses __44__ gold samples, with the most famous solid gold bar. It weighs about 220 kilograms. After enjoying it, many visitors will enter the Benshan Fifth Tunnel and experience what the conditions were like for the miners of gold. Inside the tunnel, they may find multimedia displays __45__ models of miners along with original mining equipment. In fact, the town surrounding the museum is rich in beautiful ＿＿＿＿. One of the most attractions is Golden Waterfall, whose water is colored gold because of the soil's mineral __47__. As more and more people flock to this town, many restaurants and snack bars appear. Meatballs, stinky tofu and Hakka sticky rice cakes and other countless treats are easily found in its narrow streets. Besides, visitors can take a short walk to Shengping Theater. According to some documentary evidences, __48__ during the 1930s, the movie theater remains popular today because it's an excellent example of an early 19th century theater.$r$, $r$[]$r$::jsonb, $r$["landscapes"]$r$::jsonb, $r$正確答案：landscapes。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["landscapes"]}], "wordBank": ["(A) content", "(B) landscapes", "(C) featuring", "(D) constructed", "(E) numerous"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$e9c761d388672745a58c180d7547150f5c2a1c732a333c16cd3f24532c727c9c$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e9c761d388672745a58c180d7547150f5c2a1c732a333c16cd3f24532c727c9c$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Opened in 2004, the Gold Museum is a treasure trove of information of gold mining in Taiwan. The museum houses __44__ gold samples, with the most famous solid gold bar. It weighs about 220 kilograms. After enjoying it, many visitors will enter the Benshan Fifth Tunnel and experience what the conditions were like for the miners of gold. Inside the tunnel, they may find multimedia displays __45__ models of miners along with original mining equipment. In fact, the town surrounding the museum is rich in beautiful __46__. One of the most attractions is Golden Waterfall, whose water is colored gold because of the soil's mineral ＿＿＿＿. As more and more people flock to this town, many restaurants and snack bars appear. Meatballs, stinky tofu and Hakka sticky rice cakes and other countless treats are easily found in its narrow streets. Besides, visitors can take a short walk to Shengping Theater. According to some documentary evidences, __48__ during the 1930s, the movie theater remains popular today because it's an excellent example of an early 19th century theater.$r$, $r$[]$r$::jsonb, $r$["content"]$r$::jsonb, $r$正確答案：content。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["content"]}], "wordBank": ["(A) content", "(B) landscapes", "(C) featuring", "(D) constructed", "(E) numerous"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$166be6633945a9284d30cf8ae9e2b0fb6c37465c760dc336a2026add9448f201$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$166be6633945a9284d30cf8ae9e2b0fb6c37465c760dc336a2026add9448f201$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Opened in 2004, the Gold Museum is a treasure trove of information of gold mining in Taiwan. The museum houses __44__ gold samples, with the most famous solid gold bar. It weighs about 220 kilograms. After enjoying it, many visitors will enter the Benshan Fifth Tunnel and experience what the conditions were like for the miners of gold. Inside the tunnel, they may find multimedia displays __45__ models of miners along with original mining equipment. In fact, the town surrounding the museum is rich in beautiful __46__. One of the most attractions is Golden Waterfall, whose water is colored gold because of the soil's mineral __47__. As more and more people flock to this town, many restaurants and snack bars appear. Meatballs, stinky tofu and Hakka sticky rice cakes and other countless treats are easily found in its narrow streets. Besides, visitors can take a short walk to Shengping Theater. According to some documentary evidences, ＿＿＿＿ during the 1930s, the movie theater remains popular today because it's an excellent example of an early 19th century theater.$r$, $r$[]$r$::jsonb, $r$["constructed"]$r$::jsonb, $r$正確答案：constructed。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["constructed"]}], "wordBank": ["(A) content", "(B) landscapes", "(C) featuring", "(D) constructed", "(E) numerous"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$b198311698c7616440f83b9126217d780151168973663e585b33fa4cd961d326$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b198311698c7616440f83b9126217d780151168973663e585b33fa4cd961d326$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
With one of the biggest blossoms in the world, it's no wonder the corpse flower takes up to 10 years to bloom. Its red spathe ＿＿＿＿ a large petal, and the plant can reach a height of three meters in full bloom, Huge crowds gather to watch the event, but not just because of the flower's beauty. But they have to endure its meat-like smell, which __50__ flies that pollinate it. Another slowest-blooming plant is Queen of the Andes. Producing its flowers takes up to 150 years. Another special flower species is Sheep-Eating Plant's flowers. Found in the deserts of Chile, this plant has long, sharp spines that __51__ small animals. If the animals are caught, they will eventually __52__ to death, Next, the plant will start to __53__ in nutrients from these dead bodies the plant needs to bloom, which happens just once every 15 to 20 years.$r$, $r$[]$r$::jsonb, $r$["resembles"]$r$::jsonb, $r$正確答案：resembles。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["resembles"]}], "wordBank": ["(A) attracts", "(B) resembles", "(C) trap", "(D) struck", "(E) starve", "(AB) suck"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$0c5c816bf085c146b51054d173de951a124532a7084c93e526c55cce3f824e10$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0c5c816bf085c146b51054d173de951a124532a7084c93e526c55cce3f824e10$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
With one of the biggest blossoms in the world, it's no wonder the corpse flower takes up to 10 years to bloom. Its red spathe __49__ a large petal, and the plant can reach a height of three meters in full bloom, Huge crowds gather to watch the event, but not just because of the flower's beauty. But they have to endure its meat-like smell, which ＿＿＿＿ flies that pollinate it. Another slowest-blooming plant is Queen of the Andes. Producing its flowers takes up to 150 years. Another special flower species is Sheep-Eating Plant's flowers. Found in the deserts of Chile, this plant has long, sharp spines that __51__ small animals. If the animals are caught, they will eventually __52__ to death, Next, the plant will start to __53__ in nutrients from these dead bodies the plant needs to bloom, which happens just once every 15 to 20 years.$r$, $r$[]$r$::jsonb, $r$["attracts"]$r$::jsonb, $r$正確答案：attracts。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["attracts"]}], "wordBank": ["(A) attracts", "(B) resembles", "(C) trap", "(D) struck", "(E) starve", "(AB) suck"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$584a08c992d75756f98667253eaaf20a50ea66eaf0fa91a9ca186c5927334d4a$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$584a08c992d75756f98667253eaaf20a50ea66eaf0fa91a9ca186c5927334d4a$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
With one of the biggest blossoms in the world, it's no wonder the corpse flower takes up to 10 years to bloom. Its red spathe __49__ a large petal, and the plant can reach a height of three meters in full bloom, Huge crowds gather to watch the event, but not just because of the flower's beauty. But they have to endure its meat-like smell, which __50__ flies that pollinate it. Another slowest-blooming plant is Queen of the Andes. Producing its flowers takes up to 150 years. Another special flower species is Sheep-Eating Plant's flowers. Found in the deserts of Chile, this plant has long, sharp spines that ＿＿＿＿ small animals. If the animals are caught, they will eventually __52__ to death, Next, the plant will start to __53__ in nutrients from these dead bodies the plant needs to bloom, which happens just once every 15 to 20 years.$r$, $r$[]$r$::jsonb, $r$["trap"]$r$::jsonb, $r$正確答案：trap。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["trap"]}], "wordBank": ["(A) attracts", "(B) resembles", "(C) trap", "(D) struck", "(E) starve", "(AB) suck"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$0d313898e8da5e5c57e5896f09676373c7e14ec3988d97b296effe5a5a6095e9$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0d313898e8da5e5c57e5896f09676373c7e14ec3988d97b296effe5a5a6095e9$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
With one of the biggest blossoms in the world, it's no wonder the corpse flower takes up to 10 years to bloom. Its red spathe __49__ a large petal, and the plant can reach a height of three meters in full bloom, Huge crowds gather to watch the event, but not just because of the flower's beauty. But they have to endure its meat-like smell, which __50__ flies that pollinate it. Another slowest-blooming plant is Queen of the Andes. Producing its flowers takes up to 150 years. Another special flower species is Sheep-Eating Plant's flowers. Found in the deserts of Chile, this plant has long, sharp spines that __51__ small animals. If the animals are caught, they will eventually ＿＿＿＿ to death, Next, the plant will start to __53__ in nutrients from these dead bodies the plant needs to bloom, which happens just once every 15 to 20 years.$r$, $r$[]$r$::jsonb, $r$["starve"]$r$::jsonb, $r$正確答案：starve。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["starve"]}], "wordBank": ["(A) attracts", "(B) resembles", "(C) trap", "(D) struck", "(E) starve", "(AB) suck"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$750a4d82b7c532931a001b0c88ad5c79b595c69787cd9325c7a1367b04d75711$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$750a4d82b7c532931a001b0c88ad5c79b595c69787cd9325c7a1367b04d75711$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
With one of the biggest blossoms in the world, it's no wonder the corpse flower takes up to 10 years to bloom. Its red spathe __49__ a large petal, and the plant can reach a height of three meters in full bloom, Huge crowds gather to watch the event, but not just because of the flower's beauty. But they have to endure its meat-like smell, which __50__ flies that pollinate it. Another slowest-blooming plant is Queen of the Andes. Producing its flowers takes up to 150 years. Another special flower species is Sheep-Eating Plant's flowers. Found in the deserts of Chile, this plant has long, sharp spines that __51__ small animals. If the animals are caught, they will eventually __52__ to death, Next, the plant will start to ＿＿＿＿ in nutrients from these dead bodies the plant needs to bloom, which happens just once every 15 to 20 years.$r$, $r$[]$r$::jsonb, $r$["suck"]$r$::jsonb, $r$正確答案：suck。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["suck"]}], "wordBank": ["(A) attracts", "(B) resembles", "(C) trap", "(D) struck", "(E) starve", "(AB) suck"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$b501b3e22f8002dac205e4949b114a0a4fead52f8d27020a27bbba79131c359c$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b501b3e22f8002dac205e4949b114a0a4fead52f8d27020a27bbba79131c359c$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-58 題】
The Cornell note-taking system typically requires breaking your page up into three parts: one for notes, another for cues, and ＿＿＿＿ for a summary. The Note Section, a kind of wide __55__ on the right side of the page, is where you can record important information during class. You also had better __56__ yourself to using short, easy-to-read phrases, symbols, and __57__ to convey noteworthy facts and fundamental ideas from the lesson. If it is difficult for you to describe certain things, these charts and drawings can also be added. Once you have completed all these three sections, what you have to do is review your notes on a weekly __58__.$r$, $r$[]$r$::jsonb, $r$["the other"]$r$::jsonb, $r$正確答案：the other。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["the other"]}], "wordBank": ["(A) still another", "(B) the other", "(C) columns", "(D) basis", "(E) abbreviations", "(AB) breaking", "(AC) dividing", "(AD) restrict"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$e3de950544c648a367385d8b44e3a285cc0e279b1fe79b88ce8c06f202d9d0ab$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e3de950544c648a367385d8b44e3a285cc0e279b1fe79b88ce8c06f202d9d0ab$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-58 題】
The Cornell note-taking system typically requires breaking your page up into three parts: one for notes, another for cues, and __54__ for a summary. The Note Section, a kind of wide ＿＿＿＿ on the right side of the page, is where you can record important information during class. You also had better __56__ yourself to using short, easy-to-read phrases, symbols, and __57__ to convey noteworthy facts and fundamental ideas from the lesson. If it is difficult for you to describe certain things, these charts and drawings can also be added. Once you have completed all these three sections, what you have to do is review your notes on a weekly __58__.$r$, $r$[]$r$::jsonb, $r$["columns"]$r$::jsonb, $r$正確答案：columns。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["columns"]}], "wordBank": ["(A) still another", "(B) the other", "(C) columns", "(D) basis", "(E) abbreviations", "(AB) breaking", "(AC) dividing", "(AD) restrict"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$e45f3a49e0e7c8301d2e1d6022cbfa42257e83eb3aef655a66298e15474b12fa$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e45f3a49e0e7c8301d2e1d6022cbfa42257e83eb3aef655a66298e15474b12fa$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-58 題】
The Cornell note-taking system typically requires breaking your page up into three parts: one for notes, another for cues, and __54__ for a summary. The Note Section, a kind of wide __55__ on the right side of the page, is where you can record important information during class. You also had better ＿＿＿＿ yourself to using short, easy-to-read phrases, symbols, and __57__ to convey noteworthy facts and fundamental ideas from the lesson. If it is difficult for you to describe certain things, these charts and drawings can also be added. Once you have completed all these three sections, what you have to do is review your notes on a weekly __58__.$r$, $r$[]$r$::jsonb, $r$["restrict"]$r$::jsonb, $r$正確答案：restrict。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["restrict"]}], "wordBank": ["(A) still another", "(B) the other", "(C) columns", "(D) basis", "(E) abbreviations", "(AB) breaking", "(AC) dividing", "(AD) restrict"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$42324ab96121a1b745ffd13cd6ab8d30b88168c6ce1bc04d38305c6b42d92562$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$42324ab96121a1b745ffd13cd6ab8d30b88168c6ce1bc04d38305c6b42d92562$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-58 題】
The Cornell note-taking system typically requires breaking your page up into three parts: one for notes, another for cues, and __54__ for a summary. The Note Section, a kind of wide __55__ on the right side of the page, is where you can record important information during class. You also had better __56__ yourself to using short, easy-to-read phrases, symbols, and ＿＿＿＿ to convey noteworthy facts and fundamental ideas from the lesson. If it is difficult for you to describe certain things, these charts and drawings can also be added. Once you have completed all these three sections, what you have to do is review your notes on a weekly __58__.$r$, $r$[]$r$::jsonb, $r$["abbreviations"]$r$::jsonb, $r$正確答案：abbreviations。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["abbreviations"]}], "wordBank": ["(A) still another", "(B) the other", "(C) columns", "(D) basis", "(E) abbreviations", "(AB) breaking", "(AC) dividing", "(AD) restrict"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$c29f45bb2b8e861fbeba9ebbea36c73a427c946e211fada43a4c380b7b97ba75$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c29f45bb2b8e861fbeba9ebbea36c73a427c946e211fada43a4c380b7b97ba75$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-58 題】
The Cornell note-taking system typically requires breaking your page up into three parts: one for notes, another for cues, and __54__ for a summary. The Note Section, a kind of wide __55__ on the right side of the page, is where you can record important information during class. You also had better __56__ yourself to using short, easy-to-read phrases, symbols, and __57__ to convey noteworthy facts and fundamental ideas from the lesson. If it is difficult for you to describe certain things, these charts and drawings can also be added. Once you have completed all these three sections, what you have to do is review your notes on a weekly ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["basis"]$r$::jsonb, $r$正確答案：basis。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["basis"]}], "wordBank": ["(A) still another", "(B) the other", "(C) columns", "(D) basis", "(E) abbreviations", "(AB) breaking", "(AC) dividing", "(AD) restrict"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$ec1318299425bd48d5d1cb5968b712c717762f51c85d18db2eaa89522fd4bd8a$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ec1318299425bd48d5d1cb5968b712c717762f51c85d18db2eaa89522fd4bd8a$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Desalination seems like an ideal solution to any water crisis. After all, ＿＿＿＿ the amount of water in the oceans, it essentially guarantees an endless supply of fresh water for __60__ to use. However, there are downsides to desalination that need to be addressed, especially as the process becomes more and more of a __61__. One of these is the energy cost. Luckily, these days, most plants use reverse osmosis, which requires much less energy. However, waste from both kinds of plants—in the form of large amounts of highly __62__ salt water—remains a big problem. Nowadays, scientists around the world are hard at work on finding __63__, environmentally friendly solutions.$r$, $r$[]$r$::jsonb, $r$["given"]$r$::jsonb, $r$正確答案：given。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["given"]}], "wordBank": ["(A) necessity", "(B) humanity", "(C) alternative", "(D) concentrated", "(E) given", "(AB) despite"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$621a65cf6d924f882fd58c963688367a8daa7b092c0944e4d90c18c7d03ed3ed$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$621a65cf6d924f882fd58c963688367a8daa7b092c0944e4d90c18c7d03ed3ed$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Desalination seems like an ideal solution to any water crisis. After all, __59__ the amount of water in the oceans, it essentially guarantees an endless supply of fresh water for ＿＿＿＿ to use. However, there are downsides to desalination that need to be addressed, especially as the process becomes more and more of a __61__. One of these is the energy cost. Luckily, these days, most plants use reverse osmosis, which requires much less energy. However, waste from both kinds of plants—in the form of large amounts of highly __62__ salt water—remains a big problem. Nowadays, scientists around the world are hard at work on finding __63__, environmentally friendly solutions.$r$, $r$[]$r$::jsonb, $r$["humanity"]$r$::jsonb, $r$正確答案：humanity。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["humanity"]}], "wordBank": ["(A) necessity", "(B) humanity", "(C) alternative", "(D) concentrated", "(E) given", "(AB) despite"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$f20957b72ea528c1f973bf1d53bd10dfbfbdfcb458754eb374cd248cab38fb19$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f20957b72ea528c1f973bf1d53bd10dfbfbdfcb458754eb374cd248cab38fb19$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Desalination seems like an ideal solution to any water crisis. After all, __59__ the amount of water in the oceans, it essentially guarantees an endless supply of fresh water for __60__ to use. However, there are downsides to desalination that need to be addressed, especially as the process becomes more and more of a ＿＿＿＿. One of these is the energy cost. Luckily, these days, most plants use reverse osmosis, which requires much less energy. However, waste from both kinds of plants—in the form of large amounts of highly __62__ salt water—remains a big problem. Nowadays, scientists around the world are hard at work on finding __63__, environmentally friendly solutions.$r$, $r$[]$r$::jsonb, $r$["necessity"]$r$::jsonb, $r$正確答案：necessity。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["necessity"]}], "wordBank": ["(A) necessity", "(B) humanity", "(C) alternative", "(D) concentrated", "(E) given", "(AB) despite"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$83ca54950159a102fadcc1d2a1f4e1375510d616a72c73c1543980668dc46f17$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$83ca54950159a102fadcc1d2a1f4e1375510d616a72c73c1543980668dc46f17$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Desalination seems like an ideal solution to any water crisis. After all, __59__ the amount of water in the oceans, it essentially guarantees an endless supply of fresh water for __60__ to use. However, there are downsides to desalination that need to be addressed, especially as the process becomes more and more of a __61__. One of these is the energy cost. Luckily, these days, most plants use reverse osmosis, which requires much less energy. However, waste from both kinds of plants—in the form of large amounts of highly ＿＿＿＿ salt water—remains a big problem. Nowadays, scientists around the world are hard at work on finding __63__, environmentally friendly solutions.$r$, $r$[]$r$::jsonb, $r$["concentrated"]$r$::jsonb, $r$正確答案：concentrated。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["concentrated"]}], "wordBank": ["(A) necessity", "(B) humanity", "(C) alternative", "(D) concentrated", "(E) given", "(AB) despite"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$81782724f23fbdfd887717ddff3468a5ae48fcf09ac4fcc91355038d8c33457c$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$81782724f23fbdfd887717ddff3468a5ae48fcf09ac4fcc91355038d8c33457c$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-63 題】
Desalination seems like an ideal solution to any water crisis. After all, __59__ the amount of water in the oceans, it essentially guarantees an endless supply of fresh water for __60__ to use. However, there are downsides to desalination that need to be addressed, especially as the process becomes more and more of a __61__. One of these is the energy cost. Luckily, these days, most plants use reverse osmosis, which requires much less energy. However, waste from both kinds of plants—in the form of large amounts of highly __62__ salt water—remains a big problem. Nowadays, scientists around the world are hard at work on finding ＿＿＿＿, environmentally friendly solutions.$r$, $r$[]$r$::jsonb, $r$["alternative"]$r$::jsonb, $r$正確答案：alternative。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["alternative"]}], "wordBank": ["(A) necessity", "(B) humanity", "(C) alternative", "(D) concentrated", "(E) given", "(AB) despite"], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$443ee95966103d77e94a8154dd9bd005141bedf51adfce16538b93bdfe4f3485$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$443ee95966103d77e94a8154dd9bd005141bedf51adfce16538b93bdfe4f3485$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-65 題】
As many people know, garlic is good for human bodies. But some people hate its smell while others find it delicious. It is due to its smell that some people hate it. But the smell is a natural defense against bugs and animals. The pungent smell comes from a kind of sticky substance when garlic cloves are crushed. Different eating habits cause people to eat it in different ways. Some eat it raw but some eat it after it has fermented and turned black. In fact, it is part of the lily family, which makes it a flower. There are over 450 varieties, and the flower is native to central Asia. Now, most of the garlic eaten in the world is still grown in Asia.

What does the passage mainly talk about?$r$, $r$["The disadvantages of garlic", "The reason why garlic smells pungent.", "The place where garlic comes from", "The introduction to garlic."]$r$::jsonb, $r$["The introduction to garlic."]$r$::jsonb, $r$正確答案：(D)The introduction to garlic.。$r$, $r${"paperNumber": 64, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "64-65"}$r$::jsonb, $r$e2791c8365d0143d76cbcb66a63139c71697b817df5e7739c8d8041a78be1398$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e2791c8365d0143d76cbcb66a63139c71697b817df5e7739c8d8041a78be1398$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-65 題】
As many people know, garlic is good for human bodies. But some people hate its smell while others find it delicious. It is due to its smell that some people hate it. But the smell is a natural defense against bugs and animals. The pungent smell comes from a kind of sticky substance when garlic cloves are crushed. Different eating habits cause people to eat it in different ways. Some eat it raw but some eat it after it has fermented and turned black. In fact, it is part of the lily family, which makes it a flower. There are over 450 varieties, and the flower is native to central Asia. Now, most of the garlic eaten in the world is still grown in Asia.

Which of the following statements is NOT correct?$r$, $r$["Garlic is considered one of the lily family.", "Garlic flowers are not edible.", "There are many different species among the garlic family.", "Garlic helps people fight against some insects."]$r$::jsonb, $r$["Garlic flowers are not edible."]$r$::jsonb, $r$正確答案：(B)Garlic flowers are not edible.。$r$, $r${"paperNumber": 65, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "64-65"}$r$::jsonb, $r$1b430027002590344b7a817d0ccc2b6797203442341281cf9ce861510707182a$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1b430027002590344b7a817d0ccc2b6797203442341281cf9ce861510707182a$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 66-70 題】
Summertime, and the livin' is easy
Fish are jumpin' and the cotton is high
Oh, your daddy's rich and your ma is good-lookin'
So hush little baby, don't you cry
One of these mornings, you're goin' to rise up singin'
And you'll spread your wings and you'll take the sky
But 'til that mornin', there's a-nothin' can harm you
With daddy and mommy standin' by
One of these mornings, you're goin' to rise up singin'
And you'll spread your wings and you'll take the sky
But 'til that mornin', there's a-nothin' can harm you
With daddy and mommy standin' by
The above-mentioned aria (歌劇的詠嘆調) "Summertime" is the most famous piece in American composer Gershwin's opera, Porgy and Bess. Its libretto (歌詞) is written by oral English with some African American English features. Generally speaking, African American English is considered the set of English sociolects spoken by most black people in the United States and many in Canada. It is commonly considered a variation of standard American English. Most linguists argue that it is closely related to English spoken in the southern part of the U.S. Although some scholars think it is more like a sort of Creole language, a hybrid language (combining grammars, sentence structures and expressions of two different languages), mixed by West African language and English, most scholars think there are few signs of showing its origin of West African languages. In fact, not all black people in North America use it. Some black people even use standard English while working but use it among their colleagues after work. But, it is quite different from standard English in many ways. In African American English, "be" is often omitted. Thus, we sometimes hear a black person saying, "Mary interesting." In this sociolect, "be" is more often used to refer to some kind of habitual action, like "He be working Fridays" (He works frequently on Friday.) The negative "ain't", coming from old English, is often used to take place of these negatives, like "am not", "isn't", "aren't", "haven't" and "hasn't". Some black people even use "ain't" rather than "don't or "doesn't". Moreover, double-negative sentences are often employed in this sociolect, like "He don't do nothing," instead of "He doesn't do anything." The auxiliary verb "does" does not exist in African American English. They use "do" to replace "does". On the other hand, phonetically speaking, as the lyric of Summertime shows, the consonant /ŋ/ appearing in the last syllable (音節) of two-syllable or multi-syllable words will be replaced by /n/. In the middle or last syllables of a word with these two consonants /θ/ and /ð/, these two consonants will respectively change into /f/ and /d/. But the consonant /θ/ in the first syllable of a word remains unchanged while the consonant /ð/ in the first syllable of a word will be taken place by /d/. They will read "pen" as /pɪn/ instead of /pɛn/, like some dialects of English. All in all, there is a fixed rule dominating African American English, like other complicated languages.

The passage mainly refers to ______.$r$, $r$["the relationship between the aria Summertime and African American English.", "a brief account of African American English.", "how African American English appeared.", "the relationship between South American English and African American English."]$r$::jsonb, $r$["a brief account of African American English."]$r$::jsonb, $r$正確答案：(B)a brief account of African American English.。$r$, $r${"paperNumber": 66, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "66-70"}$r$::jsonb, $r$a732cfb7846aa9beb47467032050a03aeaa3a0fe72db8360d95ae22905fe3b4e$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a732cfb7846aa9beb47467032050a03aeaa3a0fe72db8360d95ae22905fe3b4e$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 66-70 題】
Summertime, and the livin' is easy
Fish are jumpin' and the cotton is high
Oh, your daddy's rich and your ma is good-lookin'
So hush little baby, don't you cry
One of these mornings, you're goin' to rise up singin'
And you'll spread your wings and you'll take the sky
But 'til that mornin', there's a-nothin' can harm you
With daddy and mommy standin' by
One of these mornings, you're goin' to rise up singin'
And you'll spread your wings and you'll take the sky
But 'til that mornin', there's a-nothin' can harm you
With daddy and mommy standin' by
The above-mentioned aria (歌劇的詠嘆調) "Summertime" is the most famous piece in American composer Gershwin's opera, Porgy and Bess. Its libretto (歌詞) is written by oral English with some African American English features. Generally speaking, African American English is considered the set of English sociolects spoken by most black people in the United States and many in Canada. It is commonly considered a variation of standard American English. Most linguists argue that it is closely related to English spoken in the southern part of the U.S. Although some scholars think it is more like a sort of Creole language, a hybrid language (combining grammars, sentence structures and expressions of two different languages), mixed by West African language and English, most scholars think there are few signs of showing its origin of West African languages. In fact, not all black people in North America use it. Some black people even use standard English while working but use it among their colleagues after work. But, it is quite different from standard English in many ways. In African American English, "be" is often omitted. Thus, we sometimes hear a black person saying, "Mary interesting." In this sociolect, "be" is more often used to refer to some kind of habitual action, like "He be working Fridays" (He works frequently on Friday.) The negative "ain't", coming from old English, is often used to take place of these negatives, like "am not", "isn't", "aren't", "haven't" and "hasn't". Some black people even use "ain't" rather than "don't or "doesn't". Moreover, double-negative sentences are often employed in this sociolect, like "He don't do nothing," instead of "He doesn't do anything." The auxiliary verb "does" does not exist in African American English. They use "do" to replace "does". On the other hand, phonetically speaking, as the lyric of Summertime shows, the consonant /ŋ/ appearing in the last syllable (音節) of two-syllable or multi-syllable words will be replaced by /n/. In the middle or last syllables of a word with these two consonants /θ/ and /ð/, these two consonants will respectively change into /f/ and /d/. But the consonant /θ/ in the first syllable of a word remains unchanged while the consonant /ð/ in the first syllable of a word will be taken place by /d/. They will read "pen" as /pɪn/ instead of /pɛn/, like some dialects of English. All in all, there is a fixed rule dominating African American English, like other complicated languages.

According to the passage, which of the following sentences could be categorized among one of Creole languages?$r$, $r$["Mountain people, mountain sea.", "Mother goed to church.", "They could spoke standard English.", "O, she dothe teach the torches to burn bright!"]$r$::jsonb, $r$["Mountain people, mountain sea."]$r$::jsonb, $r$正確答案：(A)Mountain people, mountain sea.。$r$, $r${"paperNumber": 67, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "66-70"}$r$::jsonb, $r$765041f5e5a22c34f6ad13d537bba3c37d3fed142a7aa8459d5afa76a617e4a8$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$765041f5e5a22c34f6ad13d537bba3c37d3fed142a7aa8459d5afa76a617e4a8$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 66-70 題】
Summertime, and the livin' is easy
Fish are jumpin' and the cotton is high
Oh, your daddy's rich and your ma is good-lookin'
So hush little baby, don't you cry
One of these mornings, you're goin' to rise up singin'
And you'll spread your wings and you'll take the sky
But 'til that mornin', there's a-nothin' can harm you
With daddy and mommy standin' by
One of these mornings, you're goin' to rise up singin'
And you'll spread your wings and you'll take the sky
But 'til that mornin', there's a-nothin' can harm you
With daddy and mommy standin' by
The above-mentioned aria (歌劇的詠嘆調) "Summertime" is the most famous piece in American composer Gershwin's opera, Porgy and Bess. Its libretto (歌詞) is written by oral English with some African American English features. Generally speaking, African American English is considered the set of English sociolects spoken by most black people in the United States and many in Canada. It is commonly considered a variation of standard American English. Most linguists argue that it is closely related to English spoken in the southern part of the U.S. Although some scholars think it is more like a sort of Creole language, a hybrid language (combining grammars, sentence structures and expressions of two different languages), mixed by West African language and English, most scholars think there are few signs of showing its origin of West African languages. In fact, not all black people in North America use it. Some black people even use standard English while working but use it among their colleagues after work. But, it is quite different from standard English in many ways. In African American English, "be" is often omitted. Thus, we sometimes hear a black person saying, "Mary interesting." In this sociolect, "be" is more often used to refer to some kind of habitual action, like "He be working Fridays" (He works frequently on Friday.) The negative "ain't", coming from old English, is often used to take place of these negatives, like "am not", "isn't", "aren't", "haven't" and "hasn't". Some black people even use "ain't" rather than "don't or "doesn't". Moreover, double-negative sentences are often employed in this sociolect, like "He don't do nothing," instead of "He doesn't do anything." The auxiliary verb "does" does not exist in African American English. They use "do" to replace "does". On the other hand, phonetically speaking, as the lyric of Summertime shows, the consonant /ŋ/ appearing in the last syllable (音節) of two-syllable or multi-syllable words will be replaced by /n/. In the middle or last syllables of a word with these two consonants /θ/ and /ð/, these two consonants will respectively change into /f/ and /d/. But the consonant /θ/ in the first syllable of a word remains unchanged while the consonant /ð/ in the first syllable of a word will be taken place by /d/. They will read "pen" as /pɪn/ instead of /pɛn/, like some dialects of English. All in all, there is a fixed rule dominating African American English, like other complicated languages.

Which of the following statements is true?$r$, $r$["African American English is used by all American black people.", "African American English undoubtedly originates from a certain West African language.", "African American English has its own complicated rule.", "African American English is a true Creole language."]$r$::jsonb, $r$["African American English has its own complicated rule."]$r$::jsonb, $r$正確答案：(C)African American English has its own complicated rule.。$r$, $r${"paperNumber": 68, "paper": "明倫高中 111 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-111-2-mid2", "group": "66-70"}$r$::jsonb, $r$f52062f25e24244ac7aaf57a3d43e34e9cf5fe7868cfcf6f4a0a8cb8c2fef226$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f52062f25e24244ac7aaf57a3d43e34e9cf5fe7868cfcf6f4a0a8cb8c2fef226$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 3, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The following is a dialogue between a boy Willy (a black boy) and his teacher Tom (a white adult). Try to complete this dialogue. (共 a, b, c 三格；一格 1 分）
Tom: Why are you late for school today?
Willy: I ain't just late for school, today. I ain't been late for school before.
Tom: ＿＿＿＿ you ＿＿＿＿ late for school before?
How dare you say so!
How about yesterday? How about the day before yesterday?
Willy: I have to eat breakfast before going to school every morning.
I bought my breakfast before I arrived school yesterday and the day before yesterday.
Tom: I find you are always absent from your first class every day.
That's why you get bad grades all the time, don't you?
Willy: No, I don't think so. I did badly on exam because I ain't good at math.
But actually I be studying math Sundays every week.
Tom: Do you ＿＿＿＿ study your math on Sunday every week? Only on Sunday?
Willy: Yes.
Tom: Why do you study your math only ONE day every week?
Willy: I can't get no joy from studying math.
Tom: You can't get ＿＿＿＿ joy from studying math because you seldom solve math problems.
Try to solve math problems every day. Then, you will find out joy from it.
Willy: I'll try to do it. Suppose I am in a good mood!$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：69-a1 Have；69-a2 not been；69-b frequently；69-c any。$r$, $r${"blanks": [{"answers": ["Have"], "hint": "69-a1", "points": 0.5}, {"answers": ["not been"], "hint": "69-a2", "points": 0.5}, {"answers": ["frequently"], "hint": "69-b", "points": 1}, {"answers": ["any"], "hint": "69-c", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$c061fc93e2519fd43c52ccaa55221b2866555b7fa88ee74edd07098338ac1791$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c061fc93e2519fd43c52ccaa55221b2866555b7fa88ee74edd07098338ac1791$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In the aria Summertime, when a black singer sings the word "nothin'", she will pronounce /'nʌ＿＿＿＿ɪ＿＿＿＿/ (complete its phonetic transcription 音標）$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：70-1 f；70-2 n。$r$, $r${"blanks": [{"answers": ["f"], "hint": "70-1", "points": 1}, {"answers": ["n"], "hint": "70-2", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$b29d563053474c1ebd4221f0f3c3697fcbed4b0303091de1ee1f7550545cf8cc$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b29d563053474c1ebd4221f0f3c3697fcbed4b0303091de1ee1f7550545cf8cc$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Korean young people are said to love to undergo plastic ＿＿＿＿ when they are eager to have beautiful faces.$r$, $r$[]$r$::jsonb, $r$["surgery"]$r$::jsonb, $r$正確答案：surgery。$r$, $r${"blanks": [{"hint": "s_____y", "points": 1, "answers": ["surgery"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$2c890b9653872a33e2acdb382c84807a3ff492f0189aa87ac1bedaf606cc1990$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2c890b9653872a33e2acdb382c84807a3ff492f0189aa87ac1bedaf606cc1990$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$We are ＿＿＿＿ to use our smart phones during class for fear that we might be distracted from attention to learning courses.$r$, $r$[]$r$::jsonb, $r$["forbidden"]$r$::jsonb, $r$正確答案：forbidden。$r$, $r${"blanks": [{"hint": "f______n", "points": 1, "answers": ["forbidden"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$e873ecc4fd6c468b6957c71ceb019ffde419f48243271a4e2aa53099d2247730$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e873ecc4fd6c468b6957c71ceb019ffde419f48243271a4e2aa53099d2247730$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Doctors are considered a ＿＿＿＿ profession in many countries, especially in East Asia. That's why it is very extremely difficult for high school students to get accepted to medical college there.$r$, $r$[]$r$::jsonb, $r$["honorable"]$r$::jsonb, $r$正確答案：honorable。$r$, $r${"blanks": [{"hint": "h_______e", "points": 1, "answers": ["honorable"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$9f5da819c545f868ea383bf965dadb4e05d7f9d0629dcc2c8be2252300d7a878$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f5da819c545f868ea383bf965dadb4e05d7f9d0629dcc2c8be2252300d7a878$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Aircraft captains have to ＿＿＿＿ that all passengers are placed in safe conditions during their flights.$r$, $r$[]$r$::jsonb, $r$["ensure"]$r$::jsonb, $r$正確答案：ensure。$r$, $r${"blanks": [{"hint": "e____e", "points": 1, "answers": ["ensure"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$e8757238bd92f2da20d72531e18bbfbce8a0fc62481aff467582094f3608ddc5$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8757238bd92f2da20d72531e18bbfbce8a0fc62481aff467582094f3608ddc5$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$＿＿＿＿ weather events frequently occur as global climate changes and human beings have to do something to stop the damage it brings.$r$, $r$[]$r$::jsonb, $r$["Extreme"]$r$::jsonb, $r$正確答案：Extreme。$r$, $r${"blanks": [{"hint": "E_____e", "points": 1, "answers": ["Extreme"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$7e6ae7c9ddf356a000a0c75a6d765d45dcdb777b1f618483146002b5e04571b1$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e6ae7c9ddf356a000a0c75a6d765d45dcdb777b1f618483146002b5e04571b1$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The employees made a ＿＿＿＿ that their boss had to give them a raise after sales of their products were up.$r$, $r$[]$r$::jsonb, $r$["request"]$r$::jsonb, $r$正確答案：request。$r$, $r${"blanks": [{"hint": "r_____t", "points": 1, "answers": ["request"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$ad11bfd5fe13b9de0f251de29f142e2eec41080f0dd37d21b4f024b9eabe6d7b$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ad11bfd5fe13b9de0f251de29f142e2eec41080f0dd37d21b4f024b9eabe6d7b$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Sadly, spraining his ankle ten meters before the finish line put him at a ＿＿＿＿ and he lost the running race.$r$, $r$[]$r$::jsonb, $r$["disadvantage"]$r$::jsonb, $r$正確答案：disadvantage。$r$, $r${"blanks": [{"hint": "d__________e", "points": 1, "answers": ["disadvantage"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$ef0bf37bc43d899a7f920d7131b2fa5e7d14b1e61b239bb85793f963b7a08d0f$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ef0bf37bc43d899a7f920d7131b2fa5e7d14b1e61b239bb85793f963b7a08d0f$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Her parents' ＿＿＿＿ toward her changed after their mutual communication.$r$, $r$[]$r$::jsonb, $r$["attitude"]$r$::jsonb, $r$正確答案：attitude。$r$, $r${"blanks": [{"hint": "at_____e", "points": 1, "answers": ["attitude"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$cb294a12ddab3d144003bc4d1d9e219b39a46d8ae1fdada24c99a7c724e45785$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb294a12ddab3d144003bc4d1d9e219b39a46d8ae1fdada24c99a7c724e45785$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$If you ＿＿＿＿ say sorry to your parents for your wrongdoing, they are morely likely to forgive you.$r$, $r$[]$r$::jsonb, $r$["genuinely"]$r$::jsonb, $r$正確答案：genuinely。$r$, $r${"blanks": [{"hint": "g_____ely", "points": 1, "answers": ["genuinely"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$f3893f415b34308f549cad420c8eca7e750c1d58b9ee717b3b73f5e5d03f390a$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f3893f415b34308f549cad420c8eca7e750c1d58b9ee717b3b73f5e5d03f390a$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The cakes the bakery next to our home are ＿＿＿＿ delicious and many people line up in front of it every day.$r$, $r$[]$r$::jsonb, $r$["absolutely"]$r$::jsonb, $r$正確答案：absolutely。$r$, $r${"blanks": [{"hint": "a______ely", "points": 1, "answers": ["absolutely"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$6d893049df0fb46cc1eaa4715b4f4814b4f65abe11ecf0087f797377767774bd$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6d893049df0fb46cc1eaa4715b4f4814b4f65abe11ecf0087f797377767774bd$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$She ＿＿＿＿ ignored her kids' crying and waited for her husband to take care of them.$r$, $r$[]$r$::jsonb, $r$["purposely"]$r$::jsonb, $r$正確答案：purposely。$r$, $r${"blanks": [{"hint": "p_____ely", "points": 1, "answers": ["purposely"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$30eb5fbdda6688da260cf05c4e34899fc36ec3023587abf6bfcb5835fd6e5792$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$30eb5fbdda6688da260cf05c4e34899fc36ec3023587abf6bfcb5835fd6e5792$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The government ＿＿＿＿ to citizens for road repair in the downtown area due to the inconvenience it brought citizens.$r$, $r$[]$r$::jsonb, $r$["apologized"]$r$::jsonb, $r$正確答案：apologized。$r$, $r${"blanks": [{"hint": "a______zed", "points": 1, "answers": ["apologized"]}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$84e7ac6059c4a19724f6861a919448760ebb01efda0af44f4c94e402a6a0ca86$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$84e7ac6059c4a19724f6861a919448760ebb01efda0af44f4c94e402a6a0ca86$r$);

-- Q83
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$一聽說醫院在產房抱錯他的兒子與他人之子，他就很難過
On hearing that the hospital mistook his son for someone else's son at the delivery room, he was sick to his ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：83-1 stomach。$r$, $r${"blanks": [{"answers": ["stomach"], "hint": "83-1", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$8675ab77214c716006be17e928500cecce7b154e9a1ea1b137604f8d7ff4ea15$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8675ab77214c716006be17e928500cecce7b154e9a1ea1b137604f8d7ff4ea15$r$);

-- Q84
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$他決定要立即行動，找尋他的親生子
He decided to ＿＿＿＿ and look for his birth son.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：84-1 spring into action。$r$, $r${"blanks": [{"answers": ["spring into action", "take immediate action"], "hint": "84-1", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$70357442eb4246bfd0ca144a19893c6cf30b03f900a4985f5a0370e29407dc94$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$70357442eb4246bfd0ca144a19893c6cf30b03f900a4985f5a0370e29407dc94$r$);

-- Q85
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$雖然醫院當局很認真看待問題，他決定要控告醫院
Although the hospital authority ＿＿＿＿ the problem seriously, he still decided to sue it.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：85-1 took。$r$, $r${"blanks": [{"answers": ["took"], "hint": "85-1", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$7e0750967602381a33af74065b8dc8372163bbb44707bb2b0a440eb122725309$r$, now() + (84 * interval '1 second'), now() + (84 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e0750967602381a33af74065b8dc8372163bbb44707bb2b0a440eb122725309$r$);

-- Q86
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$他發現他的親生子遭遇到他想像不到的問題：因家貧而無法就學
He found that his birth son met ＿＿＿＿ the problem he couldn't imagine: being not allowed to attend school because of poverty.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：86-1 with。$r$, $r${"blanks": [{"answers": ["with"], "hint": "86-1", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$a170874b76a99e732e0ddb23b7424ea070f15fbb1d3823f0059157aefb72bbd2$r$, now() + (85 * interval '1 second'), now() + (85 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a170874b76a99e732e0ddb23b7424ea070f15fbb1d3823f0059157aefb72bbd2$r$);

-- Q87
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$他一直很懊悔兒子出生時，沒注意到很多的細節
He always felt regretful that he did not ＿＿＿＿ many details as his son was born.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：87-1 take notice of。$r$, $r${"blanks": [{"answers": ["take notice of"], "hint": "87-1", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$84aaf1918874655eb928cfd856c23d69966d32c991db8abbaa711accfae8439f$r$, now() + (86 * interval '1 second'), now() + (86 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$84aaf1918874655eb928cfd856c23d69966d32c991db8abbaa711accfae8439f$r$);

-- Q88
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$稍後，他發現養子也被傷害到且永遠不可能和他們夫妻和好
Later on, he found that his adopted son was also hurt and never ＿＿＿＿ with his couple.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：88-1 made peace。$r$, $r${"blanks": [{"answers": ["made peace"], "hint": "88-1", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$27a69b1ccd04a507f491f2c13c82bb3235ddfb40fb891bf7f956995935e0467d$r$, now() + (87 * interval '1 second'), now() + (87 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$27a69b1ccd04a507f491f2c13c82bb3235ddfb40fb891bf7f956995935e0467d$r$);

-- Q89
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版 B2 L4-L6・Review 2；Live ABC 三月號 3月27日至3月31日・4月號；單字書 Level III U6 至 U9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$他盡了一切的嘗試去贏回兒子的心卻枉然，因此現在他能夠做的只有平靜地等待兒子回心轉意 (have a change of heart)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$He made every attempt to win his son's heart but in vain, and thus now all [what] he could do is (to) wait calmly for his son to have a change of heart.$r$, $r${"referenceAnswer": "He made every attempt to win his son's heart but in vain, and thus now all [what] he could do is (to) wait calmly for his son to have a change of heart.", "maxPoints": 4, "paperNumber": "111-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$14f53a98a90d6233f75ac7926a6f460946170a5dcacb37093d63fe591e927082$r$, now() + (88 * interval '1 second'), now() + (88 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$14f53a98a90d6233f75ac7926a6f460946170a5dcacb37093d63fe591e927082$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eb34c091101807bed37d75e175c66a0720ef4fc5f1548bfca5d3e8807bf8aefc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$185b7492d8db0587655645d97cbcf5c505efff6233d0123a524dc0ca014cfc2b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3a7da9a9c441963bf73134ab8e906a7f50aa48499e1355f22d3912f37e41c175$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$be9ff007cae6849be264b71be371fdb69f8ef829b6f44b2195d119ff5ff169fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$debb7ba12f8bd81302aea90a93ec3df87fe9a1f1dbf07e97f50dac81149475ba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$222bb19ee394c1e6759cb94c9bb1a4600646404b6daab45af5ad2032a7a7e7ca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8efff435005c3f3d3698f73ec7abff0ac8956d3d07684f2221b4c7fc619ee95e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$61508b8048956600b6f4b19df53e38162076f42e80ba2e686faf369d2eb77d4d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$72e87824fd7088132bfae8829dac62765d3433ceda0630ec4b9742cfcfb4a984$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f46f57909f9d0d973dfc756676e455e1a67661cd2cfc90288f45905c16365916$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f6646af281e7bba4fd239dd5fc5c4d4fcda092cf0cdcb66b34a663788abe4cba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b22cebb3b6200c55a98f9a94d02f5af44cac4016936b797368c586ead6f8a054$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1c62f6d5bc9d9677d32523a75459a92adbc827523eceac9af5a72a48ed05afc2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1d7980c12ad057705e3594e56e28db7c645df9a6a016cdff894d5e33e2491a8a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6bb62d1987e75ef633bf34674a1cccfb7447a41c2ee1f73e681037edfbdec1c1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$093f02cb91c00d7d73be0894fa7fb41c5271738fac616f5c41a4716016ad4c6d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d9d11c92e55aa06a9b2c351bb516d7955660963669b40cb450c07bd52c0f48b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$df9e70152ba05bb526c95d0fe42f54ce32b182dac5d3ee168436fea70c7b4d5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a5a9111562c3579eea86a483a44d63121198811770ece09201d1a4c77d1ab4b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$38e7c8b738a2ee3e4548c4f51c940b3b43ec5a8d471abce87c8bca896989042f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0e537eadb9f213dd064095c6e683e7e65216937d9a383b2b2ca64e939e90001d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4d7fdefdfac0083e82b00beef0a752667fd747a582306c5df6aa20b6b9835f98$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5885f41630a9578ef5473a3228181c5e4a02dd1cbf307246a7bfc7b83aa35198$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$558924539446fd0b19a6fd3db97294e89276a7a19a308f3b41929a6d98a4751c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ef9e2ca2401564ebaf0093ac7262c885d83136e4fb45d2b80e4a0131451b09d3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f0f59f58b9ebd39aba899525a74492abc59e6993a6ed7b0a7d1348e21027b741$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$06ad63e30d9d91d120c95369a95dfd43c8acc5f2b495d6f7cf38c6da3f07986b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e45cf420de3874d6f53ba403ea771fb71fb3c3c12c3e6bcc00801747df850cb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2c32dddcdd3a5580401ae60bba78bee408a256524ec08722d60c571bd12925f1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c32b67797c81eaffcf6cd004993a41d6eed608fd8f4cc4506b888d2a5066834d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$826e6fa947f3bde126d1d890fe34530de54f17c31e16e39df78afd34a5481710$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$00c8f6f61d14f4a3ec5f7890d04fed9a57cd9ac9180420182fe3fabd00f55be3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$142ff4f3208516e3feb426987588c6f0b3c450ae3e3f4bcfe7be19adc814e518$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dc19f0f6ec3bd250b21f14ea608f094b0567023170c09c0e93dfd811ffb78fd1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c4e609fb58d319b864b2fca86ab263550fffca6e215a7206233cd7bf6284c873$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f7fe2080c4416d0548cc2071e616c47a8587a95e7e6d1b6719a2016d04e2e006$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$58613d4227fc656a30b72cbb986b15aef0713e694b407e65d0969031fac483ca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fffa36cf7a19865fee246d9e14ca0ed00663c9a535e0f7cb7f5db9d3c0e38b5c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1f9fc6a5ad70d32bf57cbcb137ce789437b5dfdd146abe131796222319bd1226$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d1d60c30bf0839460ed9efeb81a0735a72e836d2e766602b22a4d52c575d9c4a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ac5dea146264453ae7e7047575345a44375a24dbc76d770f6afd6f05b389569$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4a70ffc4de0f17aed5ec13b516b10f7a81672edb86a945e89d08ed3efa7d464a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a6ec3080b4e7570ce54780471dfe6ae486b8658cdb2d8b2e11171446ac56eccb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aca4e0f0c7a2bbdbf88b97fcba06d7add56507b8ffdd2d76fc1f42edd94d3a0a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c22f151e0c8278e4d450f9cca3ac42f93eb1e84cf91750295222e83e3ef85f9c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e9c761d388672745a58c180d7547150f5c2a1c732a333c16cd3f24532c727c9c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$166be6633945a9284d30cf8ae9e2b0fb6c37465c760dc336a2026add9448f201$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b198311698c7616440f83b9126217d780151168973663e585b33fa4cd961d326$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0c5c816bf085c146b51054d173de951a124532a7084c93e526c55cce3f824e10$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$584a08c992d75756f98667253eaaf20a50ea66eaf0fa91a9ca186c5927334d4a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0d313898e8da5e5c57e5896f09676373c7e14ec3988d97b296effe5a5a6095e9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$750a4d82b7c532931a001b0c88ad5c79b595c69787cd9325c7a1367b04d75711$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b501b3e22f8002dac205e4949b114a0a4fead52f8d27020a27bbba79131c359c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e3de950544c648a367385d8b44e3a285cc0e279b1fe79b88ce8c06f202d9d0ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e45f3a49e0e7c8301d2e1d6022cbfa42257e83eb3aef655a66298e15474b12fa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42324ab96121a1b745ffd13cd6ab8d30b88168c6ce1bc04d38305c6b42d92562$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c29f45bb2b8e861fbeba9ebbea36c73a427c946e211fada43a4c380b7b97ba75$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ec1318299425bd48d5d1cb5968b712c717762f51c85d18db2eaa89522fd4bd8a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$621a65cf6d924f882fd58c963688367a8daa7b092c0944e4d90c18c7d03ed3ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f20957b72ea528c1f973bf1d53bd10dfbfbdfcb458754eb374cd248cab38fb19$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$83ca54950159a102fadcc1d2a1f4e1375510d616a72c73c1543980668dc46f17$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$81782724f23fbdfd887717ddff3468a5ae48fcf09ac4fcc91355038d8c33457c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$443ee95966103d77e94a8154dd9bd005141bedf51adfce16538b93bdfe4f3485$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e2791c8365d0143d76cbcb66a63139c71697b817df5e7739c8d8041a78be1398$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1b430027002590344b7a817d0ccc2b6797203442341281cf9ce861510707182a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a732cfb7846aa9beb47467032050a03aeaa3a0fe72db8360d95ae22905fe3b4e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$765041f5e5a22c34f6ad13d537bba3c37d3fed142a7aa8459d5afa76a617e4a8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f52062f25e24244ac7aaf57a3d43e34e9cf5fe7868cfcf6f4a0a8cb8c2fef226$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c061fc93e2519fd43c52ccaa55221b2866555b7fa88ee74edd07098338ac1791$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b29d563053474c1ebd4221f0f3c3697fcbed4b0303091de1ee1f7550545cf8cc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2c890b9653872a33e2acdb382c84807a3ff492f0189aa87ac1bedaf606cc1990$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e873ecc4fd6c468b6957c71ceb019ffde419f48243271a4e2aa53099d2247730$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f5da819c545f868ea383bf965dadb4e05d7f9d0629dcc2c8be2252300d7a878$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8757238bd92f2da20d72531e18bbfbce8a0fc62481aff467582094f3608ddc5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e6ae7c9ddf356a000a0c75a6d765d45dcdb777b1f618483146002b5e04571b1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ad11bfd5fe13b9de0f251de29f142e2eec41080f0dd37d21b4f024b9eabe6d7b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ef0bf37bc43d899a7f920d7131b2fa5e7d14b1e61b239bb85793f963b7a08d0f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb294a12ddab3d144003bc4d1d9e219b39a46d8ae1fdada24c99a7c724e45785$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f3893f415b34308f549cad420c8eca7e750c1d58b9ee717b3b73f5e5d03f390a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6d893049df0fb46cc1eaa4715b4f4814b4f65abe11ecf0087f797377767774bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$30eb5fbdda6688da260cf05c4e34899fc36ec3023587abf6bfcb5835fd6e5792$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$84e7ac6059c4a19724f6861a919448760ebb01efda0af44f4c94e402a6a0ca86$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8675ab77214c716006be17e928500cecce7b154e9a1ea1b137604f8d7ff4ea15$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$70357442eb4246bfd0ca144a19893c6cf30b03f900a4985f5a0370e29407dc94$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e0750967602381a33af74065b8dc8372163bbb44707bb2b0a440eb122725309$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a170874b76a99e732e0ddb23b7424ea070f15fbb1d3823f0059157aefb72bbd2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$84aaf1918874655eb928cfd856c23d69966d32c991db8abbaa711accfae8439f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$27a69b1ccd04a507f491f2c13c82bb3235ddfb40fb891bf7f956995935e0467d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fd9e280-cae4-4b54-b63e-28945aade319$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:aa1c2662-f7c7-4fde-80a8-356c182cdcf3", "source": "minglun-111-2-mid2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$14f53a98a90d6233f75ac7926a6f460946170a5dcacb37093d63fe591e927082$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eb34c091101807bed37d75e175c66a0720ef4fc5f1548bfca5d3e8807bf8aefc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$185b7492d8db0587655645d97cbcf5c505efff6233d0123a524dc0ca014cfc2b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3a7da9a9c441963bf73134ab8e906a7f50aa48499e1355f22d3912f37e41c175$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$be9ff007cae6849be264b71be371fdb69f8ef829b6f44b2195d119ff5ff169fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$debb7ba12f8bd81302aea90a93ec3df87fe9a1f1dbf07e97f50dac81149475ba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$222bb19ee394c1e6759cb94c9bb1a4600646404b6daab45af5ad2032a7a7e7ca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8efff435005c3f3d3698f73ec7abff0ac8956d3d07684f2221b4c7fc619ee95e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$61508b8048956600b6f4b19df53e38162076f42e80ba2e686faf369d2eb77d4d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$72e87824fd7088132bfae8829dac62765d3433ceda0630ec4b9742cfcfb4a984$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f46f57909f9d0d973dfc756676e455e1a67661cd2cfc90288f45905c16365916$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f6646af281e7bba4fd239dd5fc5c4d4fcda092cf0cdcb66b34a663788abe4cba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b22cebb3b6200c55a98f9a94d02f5af44cac4016936b797368c586ead6f8a054$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1c62f6d5bc9d9677d32523a75459a92adbc827523eceac9af5a72a48ed05afc2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1d7980c12ad057705e3594e56e28db7c645df9a6a016cdff894d5e33e2491a8a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6bb62d1987e75ef633bf34674a1cccfb7447a41c2ee1f73e681037edfbdec1c1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$093f02cb91c00d7d73be0894fa7fb41c5271738fac616f5c41a4716016ad4c6d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d9d11c92e55aa06a9b2c351bb516d7955660963669b40cb450c07bd52c0f48b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$df9e70152ba05bb526c95d0fe42f54ce32b182dac5d3ee168436fea70c7b4d5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a5a9111562c3579eea86a483a44d63121198811770ece09201d1a4c77d1ab4b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$38e7c8b738a2ee3e4548c4f51c940b3b43ec5a8d471abce87c8bca896989042f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0e537eadb9f213dd064095c6e683e7e65216937d9a383b2b2ca64e939e90001d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4d7fdefdfac0083e82b00beef0a752667fd747a582306c5df6aa20b6b9835f98$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5885f41630a9578ef5473a3228181c5e4a02dd1cbf307246a7bfc7b83aa35198$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$558924539446fd0b19a6fd3db97294e89276a7a19a308f3b41929a6d98a4751c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ef9e2ca2401564ebaf0093ac7262c885d83136e4fb45d2b80e4a0131451b09d3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f0f59f58b9ebd39aba899525a74492abc59e6993a6ed7b0a7d1348e21027b741$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$06ad63e30d9d91d120c95369a95dfd43c8acc5f2b495d6f7cf38c6da3f07986b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e45cf420de3874d6f53ba403ea771fb71fb3c3c12c3e6bcc00801747df850cb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2c32dddcdd3a5580401ae60bba78bee408a256524ec08722d60c571bd12925f1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c32b67797c81eaffcf6cd004993a41d6eed608fd8f4cc4506b888d2a5066834d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$826e6fa947f3bde126d1d890fe34530de54f17c31e16e39df78afd34a5481710$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$00c8f6f61d14f4a3ec5f7890d04fed9a57cd9ac9180420182fe3fabd00f55be3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$142ff4f3208516e3feb426987588c6f0b3c450ae3e3f4bcfe7be19adc814e518$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dc19f0f6ec3bd250b21f14ea608f094b0567023170c09c0e93dfd811ffb78fd1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c4e609fb58d319b864b2fca86ab263550fffca6e215a7206233cd7bf6284c873$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f7fe2080c4416d0548cc2071e616c47a8587a95e7e6d1b6719a2016d04e2e006$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$58613d4227fc656a30b72cbb986b15aef0713e694b407e65d0969031fac483ca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fffa36cf7a19865fee246d9e14ca0ed00663c9a535e0f7cb7f5db9d3c0e38b5c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1f9fc6a5ad70d32bf57cbcb137ce789437b5dfdd146abe131796222319bd1226$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d1d60c30bf0839460ed9efeb81a0735a72e836d2e766602b22a4d52c575d9c4a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ac5dea146264453ae7e7047575345a44375a24dbc76d770f6afd6f05b389569$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4a70ffc4de0f17aed5ec13b516b10f7a81672edb86a945e89d08ed3efa7d464a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a6ec3080b4e7570ce54780471dfe6ae486b8658cdb2d8b2e11171446ac56eccb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aca4e0f0c7a2bbdbf88b97fcba06d7add56507b8ffdd2d76fc1f42edd94d3a0a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c22f151e0c8278e4d450f9cca3ac42f93eb1e84cf91750295222e83e3ef85f9c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e9c761d388672745a58c180d7547150f5c2a1c732a333c16cd3f24532c727c9c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$166be6633945a9284d30cf8ae9e2b0fb6c37465c760dc336a2026add9448f201$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b198311698c7616440f83b9126217d780151168973663e585b33fa4cd961d326$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0c5c816bf085c146b51054d173de951a124532a7084c93e526c55cce3f824e10$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$584a08c992d75756f98667253eaaf20a50ea66eaf0fa91a9ca186c5927334d4a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0d313898e8da5e5c57e5896f09676373c7e14ec3988d97b296effe5a5a6095e9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$750a4d82b7c532931a001b0c88ad5c79b595c69787cd9325c7a1367b04d75711$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b501b3e22f8002dac205e4949b114a0a4fead52f8d27020a27bbba79131c359c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e3de950544c648a367385d8b44e3a285cc0e279b1fe79b88ce8c06f202d9d0ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e45f3a49e0e7c8301d2e1d6022cbfa42257e83eb3aef655a66298e15474b12fa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42324ab96121a1b745ffd13cd6ab8d30b88168c6ce1bc04d38305c6b42d92562$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c29f45bb2b8e861fbeba9ebbea36c73a427c946e211fada43a4c380b7b97ba75$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ec1318299425bd48d5d1cb5968b712c717762f51c85d18db2eaa89522fd4bd8a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$621a65cf6d924f882fd58c963688367a8daa7b092c0944e4d90c18c7d03ed3ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f20957b72ea528c1f973bf1d53bd10dfbfbdfcb458754eb374cd248cab38fb19$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$83ca54950159a102fadcc1d2a1f4e1375510d616a72c73c1543980668dc46f17$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$81782724f23fbdfd887717ddff3468a5ae48fcf09ac4fcc91355038d8c33457c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$443ee95966103d77e94a8154dd9bd005141bedf51adfce16538b93bdfe4f3485$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e2791c8365d0143d76cbcb66a63139c71697b817df5e7739c8d8041a78be1398$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1b430027002590344b7a817d0ccc2b6797203442341281cf9ce861510707182a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a732cfb7846aa9beb47467032050a03aeaa3a0fe72db8360d95ae22905fe3b4e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$765041f5e5a22c34f6ad13d537bba3c37d3fed142a7aa8459d5afa76a617e4a8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f52062f25e24244ac7aaf57a3d43e34e9cf5fe7868cfcf6f4a0a8cb8c2fef226$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c061fc93e2519fd43c52ccaa55221b2866555b7fa88ee74edd07098338ac1791$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b29d563053474c1ebd4221f0f3c3697fcbed4b0303091de1ee1f7550545cf8cc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2c890b9653872a33e2acdb382c84807a3ff492f0189aa87ac1bedaf606cc1990$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e873ecc4fd6c468b6957c71ceb019ffde419f48243271a4e2aa53099d2247730$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f5da819c545f868ea383bf965dadb4e05d7f9d0629dcc2c8be2252300d7a878$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8757238bd92f2da20d72531e18bbfbce8a0fc62481aff467582094f3608ddc5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e6ae7c9ddf356a000a0c75a6d765d45dcdb777b1f618483146002b5e04571b1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ad11bfd5fe13b9de0f251de29f142e2eec41080f0dd37d21b4f024b9eabe6d7b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ef0bf37bc43d899a7f920d7131b2fa5e7d14b1e61b239bb85793f963b7a08d0f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb294a12ddab3d144003bc4d1d9e219b39a46d8ae1fdada24c99a7c724e45785$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f3893f415b34308f549cad420c8eca7e750c1d58b9ee717b3b73f5e5d03f390a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6d893049df0fb46cc1eaa4715b4f4814b4f65abe11ecf0087f797377767774bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$30eb5fbdda6688da260cf05c4e34899fc36ec3023587abf6bfcb5835fd6e5792$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 82, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$84e7ac6059c4a19724f6861a919448760ebb01efda0af44f4c94e402a6a0ca86$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 83, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8675ab77214c716006be17e928500cecce7b154e9a1ea1b137604f8d7ff4ea15$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 84, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$70357442eb4246bfd0ca144a19893c6cf30b03f900a4985f5a0370e29407dc94$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 85, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e0750967602381a33af74065b8dc8372163bbb44707bb2b0a440eb122725309$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 86, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a170874b76a99e732e0ddb23b7424ea070f15fbb1d3823f0059157aefb72bbd2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 87, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$84aaf1918874655eb928cfd856c23d69966d32c991db8abbaa711accfae8439f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 88, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$27a69b1ccd04a507f491f2c13c82bb3235ddfb40fb891bf7f956995935e0467d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 第二次期中考 英文$r$, $r${"paperNumber": 89, "source": "minglun-111-2-mid2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$14f53a98a90d6233f75ac7926a6f460946170a5dcacb37093d63fe591e927082$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
