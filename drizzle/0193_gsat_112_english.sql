-- SCORE RANGES (級距）: NO 級距/級分 conversion table exists in any of the supplied PDFs for this year (paper + key + scoring guide all checked); none is stored and none is invented. Wei will provide 級距 details separately.
-- 112 學年度學科能力測驗 英文考科（112 學測英文）：
-- 53 questions (single 46, multiple 1, fill 3, translation 2, essay 1),
-- auto-scored target_score 72 (translation 8 pts judged separately by AI on meaning; essay 20 pts NOT scored — rubric shown for self-review).
-- Source: Wei's files 112-79f8f0a5.pdf (paper), 112-89b0cc3c.pdf (MC key), 112.pdf (non-MC scoring guide).
-- Official CEEC paper, provided for practice (Wei 2026-12-13). Questions, options and passages transcribed verbatim; answers only from the supplied keys.
-- TITLE: hub name is "{year} 學測英文" (by year, NOT by grade — GSAT is not grade-scoped).
-- GRADE: 0 (not grade-scoped). exam_hubs.grade is NOT NULL, so 0 is the sentinel for 'no grade':
--   the question-bank grade flow (hubGradeMatchesOrUngraded) only matches grades 1-3, so a grade-0 hub never
--   appears in a grade view; the dedicated /gsat page lists GSAT hubs by year instead. Single-hub access
--   (/exam-hubs/:id, timed exam) uses grade=null and is unaffected, so any logged-in student can take any year.
-- SCHOOL: school_name is empty (any school). educationLevel senior, subject 英文 (isWeisPaperHub gate).
-- TIMING: 100 minutes (formalScope.timeLimitSeconds 6000). No deduction for wrong answers.
-- ESSAY: type "essay", points 0 — the timed scorer never auto-scores it and it is excluded from the
--   auto total; the result shows the student's text with the scoring-guide rubric for self-review.
--   No grading scheme is invented: the rubric is quoted from the scoring guide only.
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint, memberships ON CONFLICT DO NOTHING,
--   question_sources guarded on (question_id, source_type). Safe to rerun; second run changes nothing.
-- TIMING: each question's created_at is now() + (N * interval '1 second') with N = paper order (0-based),
--   so ORDER BY created_at returns paper order.
-- FLAG: The paper prints “18th century” with “th” as a superscript; transcribed here as “18th century”.
-- FLAG: The options in the paper are four circled locations (A-D) on a world map, not text; the map is described in the stem and saved as gsat-112-q44-map.jpg in ~/workspace/gsat-import/images/.
-- FLAG: The scoring guide's 滿分參考答案 table lists two full-mark columns for 47-48 (47: taste / health; 48: health / taste): both orders are full-mark, so each blank accepts either word. The sentence's natural reading (47 taste, 48 health) is listed first.
-- FLAG: The scoring guide's 滿分參考答案 table lists two full-mark columns for 47-48 (47: taste / health; 48: health / taste): both orders are full-mark, so each blank accepts either word. The sentence's natural reading (47 taste, 48 health) is listed first.
-- FLAG: The options in the paper are the eight chatroom speakers (A)-(H); the full discussion text is in the stem, so the options here are the speaker labels only.
-- FLAG: The essay is labelled 二、英文作文 in the paper, not a numbered question; paperNumber 3 is a placeholder for ordering.
-- FLAG: The 112 essay uses FOUR emoji pictures, not two; they are saved in ~/workspace/gsat-import/images/ as gsat-112-essay-1.jpg to gsat-112-essay-4.jpg (1: happy grinning face; 2: angry face; 3: laughing face with tears; 4: smiling face with heart-shaped eyes). The extraction order in the PDF was not 1-2-3-4, so each file was matched to its number by viewing the image.

-- Dedicated question bank for the hub (inserted BEFORE the hub).
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$112 學測英文 專屬題庫$r$, $r$112 學年度學科能力測驗英文考科：官方歷屆試題（選擇題 62 分、混合題 10 分、非選擇題 28 分）。$r$, $r$英文$r$, $r$0$r$, $r$senior$r$, $r$exam:a790a20b-10af-582d-8473-08d7036360ae$r$, $r$exam$r$, $r${"examHubId":"a790a20b-10af-582d-8473-08d7036360ae","kind":"gsat","year":112}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:a790a20b-10af-582d-8473-08d7036360ae$r$);

-- Exam hub (published, any school, not grade-scoped, GSAT).
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$a790a20b-10af-582d-8473-08d7036360ae$r$::uuid, $r$112 學測英文$r$, $r$senior$r$, $r$$r$, 0, $r$學測$r$, 72, NULL, NULL, $r$published$r$, $r$112 學測英文：53 題（單選 46、多選 1、填空 3、翻譯 2、作文 1），限時 100 分鐘，自動計分滿分 72 分，翻譯每題另計 4 分，作文 20 分不計分，請對照評分原則自評。答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel":"senior","schoolName":"","grade":0,"subject":"英文","examNumber":"學測","kind":"gsat","year":112,"chapters":[],"units":[],"vocabularyRange":[],"questionTypes":["essay","fill","multiple","single","translation"],"difficulty":"normal","timeLimitSeconds":6000}$r$::jsonb, $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$a790a20b-10af-582d-8473-08d7036360ae$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The bus driver often complains about chewing gum found under passenger seats because it is ______ and very hard to remove.$r$, $r$["sticky","greasy","clumsy","mighty"]$r$::jsonb, $r$["sticky"]$r$::jsonb, $r$正確答案：(A)sticky。$r$, $r${"paperNumber":1,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$ff2646bc0dbc4b2b5715f810d58339392e402d9df945dcd27550275f01923553$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ff2646bc0dbc4b2b5715f810d58339392e402d9df945dcd27550275f01923553$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Jesse is a talented model. He can easily adopt an elegant ______ for a camera shoot.$r$, $r$["clap","toss","pose","snap"]$r$::jsonb, $r$["pose"]$r$::jsonb, $r$正確答案：(C)pose。$r$, $r${"paperNumber":2,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$f99a674f1544f967eed6444024e438279c4fd7c2aafc9aecb20954bc338979d1$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f99a674f1544f967eed6444024e438279c4fd7c2aafc9aecb20954bc338979d1$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In order to draw her family tree, Mary tried to trace her ______ back to their arrival in North America.$r$, $r$["siblings","commuters","ancestors","instructors"]$r$::jsonb, $r$["ancestors"]$r$::jsonb, $r$正確答案：(C)ancestors。$r$, $r${"paperNumber":3,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$b38b3209882692086dedb09b48f555ff8ddd5c1eda2f43e51f00be04188b8656$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b38b3209882692086dedb09b48f555ff8ddd5c1eda2f43e51f00be04188b8656$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Upon the super typhoon warning, Nancy rushed to the supermarket—only to find the shelves almost ______ and the stock nearly gone.$r$, $r$["blank","bare","hollow","queer"]$r$::jsonb, $r$["bare"]$r$::jsonb, $r$正確答案：(B)bare。$r$, $r${"paperNumber":4,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$5fd76972c994bfbf4935dbe2aadc9773d4476543b54054fa02d7b0d85cf0450c$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5fd76972c994bfbf4935dbe2aadc9773d4476543b54054fa02d7b0d85cf0450c$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Even though Jack said “Sorry!” to me in person, I did not feel any ______ in his apology.$r$, $r$["liability","generosity","integrity","sincerity"]$r$::jsonb, $r$["sincerity"]$r$::jsonb, $r$正確答案：(D)sincerity。$r$, $r${"paperNumber":5,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$43d0ee6fcb789de6a077453acd834fb3ce0416d965655f38387dfdcf6356f0b0$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$43d0ee6fcb789de6a077453acd834fb3ce0416d965655f38387dfdcf6356f0b0$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$My grandfather has astonishing powers of ______. He can still vividly describe his first day at school as a child.$r$, $r$["resolve","fraction","privilege","recall"]$r$::jsonb, $r$["recall"]$r$::jsonb, $r$正確答案：(D)recall。$r$, $r${"paperNumber":6,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$ca8429daea5ea45afdd86abd27201de6ca0a3987d8b16dacd6b6fbac5f27003c$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca8429daea5ea45afdd86abd27201de6ca0a3987d8b16dacd6b6fbac5f27003c$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Recent research has found lots of evidence to ______ the drug company’s claims about its “miracle” tablets for curing cancer.$r$, $r$["provoke","counter","expose","convert"]$r$::jsonb, $r$["counter"]$r$::jsonb, $r$正確答案：(B)counter。$r$, $r${"paperNumber":7,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$8f8b055af90d9c931dfd944240f502c8572b6cf610ccfbdfab3853ca1b8fe401$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8f8b055af90d9c931dfd944240f502c8572b6cf610ccfbdfab3853ca1b8fe401$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Corrupt officials and misguided policies have ______ the country’s economy and burdened its people with enormous foreign debts.$r$, $r$["crippled","accelerated","rendered","ventured"]$r$::jsonb, $r$["crippled"]$r$::jsonb, $r$正確答案：(A)crippled。$r$, $r${"paperNumber":8,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$d973f6e1dd6e6e69427386b84960d68abb0daef330005b967d64b0ef333114f2$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d973f6e1dd6e6e69427386b84960d68abb0daef330005b967d64b0ef333114f2$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$As a record number of fans showed up for the baseball final, the highways around the stadium were ______ with traffic all day.$r$, $r$["choked","disturbed","enclosed","injected"]$r$::jsonb, $r$["choked"]$r$::jsonb, $r$正確答案：(A)choked。$r$, $r${"paperNumber":9,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$b2a01003c8c0f966437f74f2fcfb5ac8db7ebd34905c6ac85b52be6be8ea3e5f$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b2a01003c8c0f966437f74f2fcfb5ac8db7ebd34905c6ac85b52be6be8ea3e5f$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Studies show that the ______ unbiased media are in fact often deeply influenced by political ideology.$r$, $r$["undoubtedly","roughly","understandably","supposedly"]$r$::jsonb, $r$["supposedly"]$r$::jsonb, $r$正確答案：(D)supposedly。$r$, $r${"paperNumber":10,"paper":"112 學測英文","source":"gsat-112","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$c0faea0946e63532d29acf627ef99f642775ef94ddc1be3e1f33c86307f346a4$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c0faea0946e63532d29acf627ef99f642775ef94ddc1be3e1f33c86307f346a4$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
In certain forests, when you look up you will see a network of cracks formed by gaps between the outermost edges of tree branches. It looks like a precisely engineered jigsaw puzzle, each branch growing just perfectly so it almost, 11, touches the neighboring tree. This beautiful phenomenon is called crown shyness.

Scientists have been discussing crown shyness since the 1920s, proposing 12 explanations for the phenomenon. Some researchers point out that as trees often grow close together, treetops can easily collide and break when swayed by the wind. In order to protect their branches from breakage, trees maintain “shyness gaps”—spaces large enough to prevent them from touching their neighbors.

Other scientists suggest that plants, like animals, 13 resources—nutrients, water, space, and light. In forested areas with thick tree crowns, there is intense struggle for these resources. Gaps in the treetops resulting from crown shyness may allow trees to increase their 14 light and enhance photosynthesis. Additionally, by having branches that do not touch those of their neighbors, trees may be able to limit the spread of leaf-eating insects, and potentially also the transmission of diseases from tree to tree. 15 decades of investigation, there is no consensus on exactly what causes the beautiful and mysterious phenomenon of crown shyness.

It looks like a precisely engineered jigsaw puzzle, each branch growing just perfectly so it almost, 11, touches the neighboring tree.$r$, $r$["in no time","by all means","but not quite","and pretty much"]$r$::jsonb, $r$["but not quite"]$r$::jsonb, $r$正確答案：(C)but not quite。$r$, $r${"paperNumber":11,"paper":"112 學測英文","source":"gsat-112","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$494710330f0015e81bb07ab08e113a160afe2598c935f3f35ac7e7b64a0eedb3$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$494710330f0015e81bb07ab08e113a160afe2598c935f3f35ac7e7b64a0eedb3$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
In certain forests, when you look up you will see a network of cracks formed by gaps between the outermost edges of tree branches. It looks like a precisely engineered jigsaw puzzle, each branch growing just perfectly so it almost, 11, touches the neighboring tree. This beautiful phenomenon is called crown shyness.

Scientists have been discussing crown shyness since the 1920s, proposing 12 explanations for the phenomenon. Some researchers point out that as trees often grow close together, treetops can easily collide and break when swayed by the wind. In order to protect their branches from breakage, trees maintain “shyness gaps”—spaces large enough to prevent them from touching their neighbors.

Other scientists suggest that plants, like animals, 13 resources—nutrients, water, space, and light. In forested areas with thick tree crowns, there is intense struggle for these resources. Gaps in the treetops resulting from crown shyness may allow trees to increase their 14 light and enhance photosynthesis. Additionally, by having branches that do not touch those of their neighbors, trees may be able to limit the spread of leaf-eating insects, and potentially also the transmission of diseases from tree to tree. 15 decades of investigation, there is no consensus on exactly what causes the beautiful and mysterious phenomenon of crown shyness.

Scientists have been discussing crown shyness since the 1920s, proposing 12 explanations for the phenomenon.$r$, $r$["universal","productive","conventional","multiple"]$r$::jsonb, $r$["multiple"]$r$::jsonb, $r$正確答案：(D)multiple。$r$, $r${"paperNumber":12,"paper":"112 學測英文","source":"gsat-112","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$261e839e3f98ed8cb2b77c71b889694741ac005b09ef709066ae907cbd92a2e9$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$261e839e3f98ed8cb2b77c71b889694741ac005b09ef709066ae907cbd92a2e9$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
In certain forests, when you look up you will see a network of cracks formed by gaps between the outermost edges of tree branches. It looks like a precisely engineered jigsaw puzzle, each branch growing just perfectly so it almost, 11, touches the neighboring tree. This beautiful phenomenon is called crown shyness.

Scientists have been discussing crown shyness since the 1920s, proposing 12 explanations for the phenomenon. Some researchers point out that as trees often grow close together, treetops can easily collide and break when swayed by the wind. In order to protect their branches from breakage, trees maintain “shyness gaps”—spaces large enough to prevent them from touching their neighbors.

Other scientists suggest that plants, like animals, 13 resources—nutrients, water, space, and light. In forested areas with thick tree crowns, there is intense struggle for these resources. Gaps in the treetops resulting from crown shyness may allow trees to increase their 14 light and enhance photosynthesis. Additionally, by having branches that do not touch those of their neighbors, trees may be able to limit the spread of leaf-eating insects, and potentially also the transmission of diseases from tree to tree. 15 decades of investigation, there is no consensus on exactly what causes the beautiful and mysterious phenomenon of crown shyness.

Other scientists suggest that plants, like animals, 13 resources—nutrients, water, space, and light.$r$, $r$["get over","compete for","give way to","make up for"]$r$::jsonb, $r$["compete for"]$r$::jsonb, $r$正確答案：(B)compete for。$r$, $r${"paperNumber":13,"paper":"112 學測英文","source":"gsat-112","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$87065b294ee1b311f050d266b4d42567e1151f10250d23bafbeeac0ec3974e84$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$87065b294ee1b311f050d266b4d42567e1151f10250d23bafbeeac0ec3974e84$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
In certain forests, when you look up you will see a network of cracks formed by gaps between the outermost edges of tree branches. It looks like a precisely engineered jigsaw puzzle, each branch growing just perfectly so it almost, 11, touches the neighboring tree. This beautiful phenomenon is called crown shyness.

Scientists have been discussing crown shyness since the 1920s, proposing 12 explanations for the phenomenon. Some researchers point out that as trees often grow close together, treetops can easily collide and break when swayed by the wind. In order to protect their branches from breakage, trees maintain “shyness gaps”—spaces large enough to prevent them from touching their neighbors.

Other scientists suggest that plants, like animals, 13 resources—nutrients, water, space, and light. In forested areas with thick tree crowns, there is intense struggle for these resources. Gaps in the treetops resulting from crown shyness may allow trees to increase their 14 light and enhance photosynthesis. Additionally, by having branches that do not touch those of their neighbors, trees may be able to limit the spread of leaf-eating insects, and potentially also the transmission of diseases from tree to tree. 15 decades of investigation, there is no consensus on exactly what causes the beautiful and mysterious phenomenon of crown shyness.

Gaps in the treetops resulting from crown shyness may allow trees to increase their 14 light and enhance photosynthesis.$r$, $r$["reliance on","exposure to","sensitivity to","reflection on"]$r$::jsonb, $r$["exposure to"]$r$::jsonb, $r$正確答案：(B)exposure to。$r$, $r${"paperNumber":14,"paper":"112 學測英文","source":"gsat-112","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$841804e96dfb2818a03150f25b0ac019fee8aa45cf38db83195c08f60acf5e31$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$841804e96dfb2818a03150f25b0ac019fee8aa45cf38db83195c08f60acf5e31$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
In certain forests, when you look up you will see a network of cracks formed by gaps between the outermost edges of tree branches. It looks like a precisely engineered jigsaw puzzle, each branch growing just perfectly so it almost, 11, touches the neighboring tree. This beautiful phenomenon is called crown shyness.

Scientists have been discussing crown shyness since the 1920s, proposing 12 explanations for the phenomenon. Some researchers point out that as trees often grow close together, treetops can easily collide and break when swayed by the wind. In order to protect their branches from breakage, trees maintain “shyness gaps”—spaces large enough to prevent them from touching their neighbors.

Other scientists suggest that plants, like animals, 13 resources—nutrients, water, space, and light. In forested areas with thick tree crowns, there is intense struggle for these resources. Gaps in the treetops resulting from crown shyness may allow trees to increase their 14 light and enhance photosynthesis. Additionally, by having branches that do not touch those of their neighbors, trees may be able to limit the spread of leaf-eating insects, and potentially also the transmission of diseases from tree to tree. 15 decades of investigation, there is no consensus on exactly what causes the beautiful and mysterious phenomenon of crown shyness.

15 decades of investigation, there is no consensus on exactly what causes the beautiful and mysterious phenomenon of crown shyness.$r$, $r$["For","Besides","Despite","Concerning"]$r$::jsonb, $r$["Despite"]$r$::jsonb, $r$正確答案：(C)Despite。$r$, $r${"paperNumber":15,"paper":"112 學測英文","source":"gsat-112","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$e8f007ef39d9e9cf9a9bbbe8b6014f0eea9543f58b3096e7510b8ba234515d8e$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8f007ef39d9e9cf9a9bbbe8b6014f0eea9543f58b3096e7510b8ba234515d8e$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Gravity has been at the top of the science agenda since the start of Mars missions. In the earlier days of space travel, scientists tried to overcome the force of gravity so that a rocket could shoot 16 Earth’s pull in order to land humans on the moon. Today, they are more interested in how reduced gravity affects the astronauts’ 17 condition.

Our bodies have evolved to exist within Earth’s gravity (1 g), not in the weightlessness of space (0 g) or the microgravity of Mars (0.3 g). When on Earth, we have more fluids in our lower body because they are pulled down by Earth’s gravity. However, with the absence of gravity in the outer space, our body fluids 18, shifting toward the upper body and the head. As a result, the astronauts have swollen, puffy faces, very much resembling that of the round-headed Charlie Brown in the famous comic strip. This “Charlie Brown effect” will be more 19 when the astronauts go on their Mars missions, which will take about three years to complete, much longer than missions to the moon. Moreover, the effect is often 20 space motion sickness, headaches, and nausea. Such a syndrome is considered the top health risk for the astronauts, and scientists are still trying to figure out how it may be prevented.

In the earlier days of space travel, scientists tried to overcome the force of gravity so that a rocket could shoot 16 Earth’s pull in order to land humans on the moon.$r$, $r$["back to","free of","long before","straight on"]$r$::jsonb, $r$["free of"]$r$::jsonb, $r$正確答案：(B)free of。$r$, $r${"paperNumber":16,"paper":"112 學測英文","source":"gsat-112","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$0fba2dce86127374035a41bf3407c9b0759fa99a878302f47457301a31a1b39c$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0fba2dce86127374035a41bf3407c9b0759fa99a878302f47457301a31a1b39c$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Gravity has been at the top of the science agenda since the start of Mars missions. In the earlier days of space travel, scientists tried to overcome the force of gravity so that a rocket could shoot 16 Earth’s pull in order to land humans on the moon. Today, they are more interested in how reduced gravity affects the astronauts’ 17 condition.

Our bodies have evolved to exist within Earth’s gravity (1 g), not in the weightlessness of space (0 g) or the microgravity of Mars (0.3 g). When on Earth, we have more fluids in our lower body because they are pulled down by Earth’s gravity. However, with the absence of gravity in the outer space, our body fluids 18, shifting toward the upper body and the head. As a result, the astronauts have swollen, puffy faces, very much resembling that of the round-headed Charlie Brown in the famous comic strip. This “Charlie Brown effect” will be more 19 when the astronauts go on their Mars missions, which will take about three years to complete, much longer than missions to the moon. Moreover, the effect is often 20 space motion sickness, headaches, and nausea. Such a syndrome is considered the top health risk for the astronauts, and scientists are still trying to figure out how it may be prevented.

Today, they are more interested in how reduced gravity affects the astronauts’ 17 condition.$r$, $r$["physical","perceptual","mental","external"]$r$::jsonb, $r$["physical"]$r$::jsonb, $r$正確答案：(A)physical。$r$, $r${"paperNumber":17,"paper":"112 學測英文","source":"gsat-112","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$64ee95aa36f40f861a2a7217a6c82747e4b07b1d01f05a3d9baea5e1f6fe8be5$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$64ee95aa36f40f861a2a7217a6c82747e4b07b1d01f05a3d9baea5e1f6fe8be5$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Gravity has been at the top of the science agenda since the start of Mars missions. In the earlier days of space travel, scientists tried to overcome the force of gravity so that a rocket could shoot 16 Earth’s pull in order to land humans on the moon. Today, they are more interested in how reduced gravity affects the astronauts’ 17 condition.

Our bodies have evolved to exist within Earth’s gravity (1 g), not in the weightlessness of space (0 g) or the microgravity of Mars (0.3 g). When on Earth, we have more fluids in our lower body because they are pulled down by Earth’s gravity. However, with the absence of gravity in the outer space, our body fluids 18, shifting toward the upper body and the head. As a result, the astronauts have swollen, puffy faces, very much resembling that of the round-headed Charlie Brown in the famous comic strip. This “Charlie Brown effect” will be more 19 when the astronauts go on their Mars missions, which will take about three years to complete, much longer than missions to the moon. Moreover, the effect is often 20 space motion sickness, headaches, and nausea. Such a syndrome is considered the top health risk for the astronauts, and scientists are still trying to figure out how it may be prevented.

However, with the absence of gravity in the outer space, our body fluids 18, shifting toward the upper body and the head.$r$, $r$["redistribute","redistributed","redistributing","being redistributed"]$r$::jsonb, $r$["redistribute"]$r$::jsonb, $r$正確答案：(A)redistribute。$r$, $r${"paperNumber":18,"paper":"112 學測英文","source":"gsat-112","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$4905ebb23f5f657c7d56ff6b46b09eecb813fcc4c73c111693e7c5443e894597$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4905ebb23f5f657c7d56ff6b46b09eecb813fcc4c73c111693e7c5443e894597$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Gravity has been at the top of the science agenda since the start of Mars missions. In the earlier days of space travel, scientists tried to overcome the force of gravity so that a rocket could shoot 16 Earth’s pull in order to land humans on the moon. Today, they are more interested in how reduced gravity affects the astronauts’ 17 condition.

Our bodies have evolved to exist within Earth’s gravity (1 g), not in the weightlessness of space (0 g) or the microgravity of Mars (0.3 g). When on Earth, we have more fluids in our lower body because they are pulled down by Earth’s gravity. However, with the absence of gravity in the outer space, our body fluids 18, shifting toward the upper body and the head. As a result, the astronauts have swollen, puffy faces, very much resembling that of the round-headed Charlie Brown in the famous comic strip. This “Charlie Brown effect” will be more 19 when the astronauts go on their Mars missions, which will take about three years to complete, much longer than missions to the moon. Moreover, the effect is often 20 space motion sickness, headaches, and nausea. Such a syndrome is considered the top health risk for the astronauts, and scientists are still trying to figure out how it may be prevented.

This “Charlie Brown effect” will be more 19 when the astronauts go on their Mars missions, which will take about three years to complete, much longer than missions to the moon.$r$, $r$["contagious","unusual","severe","aggressive"]$r$::jsonb, $r$["severe"]$r$::jsonb, $r$正確答案：(C)severe。$r$, $r${"paperNumber":19,"paper":"112 學測英文","source":"gsat-112","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$a7c8f6f870ab9d5f2ab1aef4a30fbf803bbe50e92d5f5cb3f38f3e9d3b66e8a8$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a7c8f6f870ab9d5f2ab1aef4a30fbf803bbe50e92d5f5cb3f38f3e9d3b66e8a8$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Gravity has been at the top of the science agenda since the start of Mars missions. In the earlier days of space travel, scientists tried to overcome the force of gravity so that a rocket could shoot 16 Earth’s pull in order to land humans on the moon. Today, they are more interested in how reduced gravity affects the astronauts’ 17 condition.

Our bodies have evolved to exist within Earth’s gravity (1 g), not in the weightlessness of space (0 g) or the microgravity of Mars (0.3 g). When on Earth, we have more fluids in our lower body because they are pulled down by Earth’s gravity. However, with the absence of gravity in the outer space, our body fluids 18, shifting toward the upper body and the head. As a result, the astronauts have swollen, puffy faces, very much resembling that of the round-headed Charlie Brown in the famous comic strip. This “Charlie Brown effect” will be more 19 when the astronauts go on their Mars missions, which will take about three years to complete, much longer than missions to the moon. Moreover, the effect is often 20 space motion sickness, headaches, and nausea. Such a syndrome is considered the top health risk for the astronauts, and scientists are still trying to figure out how it may be prevented.

Moreover, the effect is often 20 space motion sickness, headaches, and nausea.$r$, $r$["varied with","brought about","transferred from","accompanied by"]$r$::jsonb, $r$["accompanied by"]$r$::jsonb, $r$正確答案：(D)accompanied by。$r$, $r${"paperNumber":20,"paper":"112 學測英文","source":"gsat-112","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$bb8f84d4de080ef2f5bdbf0078bb0328dee97481d250574a28a4c8f19588c9ca$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bb8f84d4de080ef2f5bdbf0078bb0328dee97481d250574a28a4c8f19588c9ca$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

Yet, is water always the healthiest drink we can 21?$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["reach for"]$r$::jsonb, $r$正確答案：(J)reach for。$r$, $r${"paperNumber":21,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$9d38145a5fb4f237263979f491c29d56b3384173b8231d166903e09f81ee147e$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9d38145a5fb4f237263979f491c29d56b3384173b8231d166903e09f81ee147e$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["active"]$r$::jsonb, $r$正確答案：(B)active。$r$, $r${"paperNumber":22,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$0227dce5fefcfb1b86c80fa5591f4cf4bea0585711a94857336bf4fc52e8a23a$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0227dce5fefcfb1b86c80fa5591f4cf4bea0585711a94857336bf4fc52e8a23a$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

To 23 things out, the body will get rid of water by producing urine.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["even"]$r$::jsonb, $r$正確答案：(G)even。$r$, $r${"paperNumber":23,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$0c21e944140903c1e7e09aa95858dbcd80a89440dedfbcddd80084e4fa2add27$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0c21e944140903c1e7e09aa95858dbcd80a89440dedfbcddd80084e4fa2add27$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

For this reason, milk can actually be more 24 than drinking water.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["effective"]$r$::jsonb, $r$正確答案：(F)effective。$r$, $r${"paperNumber":24,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$902b92e34ecedc77ce9da6bc09db8759745429d71e0302713e4052127806e636$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$902b92e34ecedc77ce9da6bc09db8759745429d71e0302713e4052127806e636$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["absorption"]$r$::jsonb, $r$正確答案：(A)absorption。$r$, $r${"paperNumber":25,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$57ffc275630c5a7faca5392b13cf8c3a1f8b6d6dd7cc2cf988d8b98f0aa8a56f$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$57ffc275630c5a7faca5392b13cf8c3a1f8b6d6dd7cc2cf988d8b98f0aa8a56f$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["status"]$r$::jsonb, $r$正確答案：(H)status。$r$, $r${"paperNumber":26,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$eee11334a912788f833cb38a2a4d5c07d480ee6dcfccad59e282f6c60f1ba12c$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eee11334a912788f833cb38a2a4d5c07d480ee6dcfccad59e282f6c60f1ba12c$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["option"]$r$::jsonb, $r$正確答案：(E)option。$r$, $r${"paperNumber":27,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$2e8c0f012631fd7e98e234993056e24fd7a809375ea2a8b4d6b8c39f1b4366b7$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2e8c0f012631fd7e98e234993056e24fd7a809375ea2a8b4d6b8c39f1b4366b7$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["alert"]$r$::jsonb, $r$正確答案：(C)alert。$r$, $r${"paperNumber":28,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$8bbe52a279406030e9632de730dea4a8926aae4baab4d1f2da9bb14053383912$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8bbe52a279406030e9632de730dea4a8926aae4baab4d1f2da9bb14053383912$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["pass through"]$r$::jsonb, $r$正確答案：(I)pass through。$r$, $r${"paperNumber":29,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$1a747ed41d7d99a04c9e1d35f38c64b2453f99ec9c3745a3642239df4323bf03$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a747ed41d7d99a04c9e1d35f38c64b2453f99ec9c3745a3642239df4323bf03$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Water makes up more than half of our body weight. To sustain this amount of fluid in our bodies, plain water is considered our best choice, for it contains no sugar and no calories. Yet, is water always the healthiest drink we can 21? Well, it depends on who and where we are, and what we’re doing.

Obviously, a physically 22 person with an outdoor job under the sun will need to drink more fluid than a desk-bound person who lives and works in an air-conditioned place. But there’s more to it than that. When a person sweats, he loses water and salt, so he needs to replace both. Replacing lost fluid with just plain water means the body has too much water and not enough salt. To 23 things out, the body will get rid of water by producing urine. For this reason, milk can actually be more 24 than drinking water. Milk naturally contains salt and lactose, a sugar which the human body needs in small amounts to help stimulate water 25. Coconut water, which contains salt and carbohydrates, is also more functional than water at restoring and maintaining a normal fluid 26 after exercise.

For the average person, however, water remains a very good 27 for keeping hydrated—if you know how to drink it. The secret is: Never wait until the body is telling you you’re thirsty, since there must already have been significant changes in your body for it to eventually 28 your consciousness. At that point, it might be well past the best moment to take in fluid. Also, drinking a lot of liquid in one go can cause more water to 29 the body quickly and come out as urine. To 30 this, you need to drink water throughout the day to maintain your hydration levels.

To 30 this, you need to drink water throughout the day to maintain your hydration levels.$r$, $r$["absorption","active","alert","combat","option","effective","even","status","pass through","reach for"]$r$::jsonb, $r$["combat"]$r$::jsonb, $r$正確答案：(D)combat。$r$, $r${"paperNumber":30,"paper":"112 學測英文","source":"gsat-112","group":"21-30","section":"文意選填"}$r$::jsonb, $r$78db270f98b12de0402fd65b8dfe349b818593863e13f4fc479e5252e8b40a7a$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78db270f98b12de0402fd65b8dfe349b818593863e13f4fc479e5252e8b40a7a$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Have you ever thought of “coloring” the names of the days of the week? When you listen to someone speaking, do you see a rainbow of colors? Or perhaps Mozart’s music tastes like an apple pie to you? If so, it is very likely that you have synesthesia.

Synesthesia is a condition in which people’s senses intermix. In some cases, people with synesthesia may experience colors when they hear, read, or even think of letters and numbers. In others, words can trigger a real sensation of taste on their tongue.

31 In the early 1990s, however, scientists noticed that synesthetic colors do not change over time. When asked what color is evoked by a letter or number, synesthetic people would persistently give the same answer even if tested months or years apart. 32 The most compelling support, however, comes from brain scans, which show that color processing areas in the brain light up when these people listen to certain words.

Is synesthesia genetically inherited or acquired after birth? Scientists agree that synesthesia has a genetic basis, because it frequently runs in families. But an actual synesthesia gene (or genes) has not been identified yet. 33 For example, the flavors people with taste-word synesthesia experience are usually childhood flavors, such as chocolate or strawberries. Also, people with color-music synesthesia more often than not have had early musical training.

Once thought to be extremely rare, synesthesia is now found to affect about one to four percent of the population. 34 As is often observed, most of us tend to associate lower notes with darker colors and higher notes with brighter colors. Researchers further point out that in most people synesthesia is active only during the first months of their infancy, while this ability remains forever in certain individuals.

In others, words can trigger a real sensation of taste on their tongue.

[31] In the early 1990s, however, scientists noticed that synesthetic colors do not change over time.$r$, $r$["This consistency serves as a proof that synesthesia is real.","Meanwhile, environmental influences seem to shape a person’s synesthesia.","People with synesthesia used to be accused of making their experiences up.","Some studies even show that people may all be synesthetic to some degree."]$r$::jsonb, $r$["People with synesthesia used to be accused of making their experiences up."]$r$::jsonb, $r$正確答案：(C)People with synesthesia used to be accused of making their experiences up。$r$, $r${"paperNumber":31,"paper":"112 學測英文","source":"gsat-112","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$3c61db0d912dd76a9149c3cecf5afa38fd7d6489cc4d42ea206ba9d0598e9e70$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3c61db0d912dd76a9149c3cecf5afa38fd7d6489cc4d42ea206ba9d0598e9e70$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Have you ever thought of “coloring” the names of the days of the week? When you listen to someone speaking, do you see a rainbow of colors? Or perhaps Mozart’s music tastes like an apple pie to you? If so, it is very likely that you have synesthesia.

Synesthesia is a condition in which people’s senses intermix. In some cases, people with synesthesia may experience colors when they hear, read, or even think of letters and numbers. In others, words can trigger a real sensation of taste on their tongue.

31 In the early 1990s, however, scientists noticed that synesthetic colors do not change over time. When asked what color is evoked by a letter or number, synesthetic people would persistently give the same answer even if tested months or years apart. 32 The most compelling support, however, comes from brain scans, which show that color processing areas in the brain light up when these people listen to certain words.

Is synesthesia genetically inherited or acquired after birth? Scientists agree that synesthesia has a genetic basis, because it frequently runs in families. But an actual synesthesia gene (or genes) has not been identified yet. 33 For example, the flavors people with taste-word synesthesia experience are usually childhood flavors, such as chocolate or strawberries. Also, people with color-music synesthesia more often than not have had early musical training.

Once thought to be extremely rare, synesthesia is now found to affect about one to four percent of the population. 34 As is often observed, most of us tend to associate lower notes with darker colors and higher notes with brighter colors. Researchers further point out that in most people synesthesia is active only during the first months of their infancy, while this ability remains forever in certain individuals.

When asked what color is evoked by a letter or number, synesthetic people would persistently give the same answer even if tested months or years apart. [32] The most compelling support, however, comes from brain scans, which show that color processing areas in the brain light up when these people listen to certain words.$r$, $r$["This consistency serves as a proof that synesthesia is real.","Meanwhile, environmental influences seem to shape a person’s synesthesia.","People with synesthesia used to be accused of making their experiences up.","Some studies even show that people may all be synesthetic to some degree."]$r$::jsonb, $r$["This consistency serves as a proof that synesthesia is real."]$r$::jsonb, $r$正確答案：(A)This consistency serves as a proof that synesthesia is real。$r$, $r${"paperNumber":32,"paper":"112 學測英文","source":"gsat-112","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$9f71448a6d953cd0854e83aeacea1c71f88c3ee9adf93d663aaf9f2273077ac0$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f71448a6d953cd0854e83aeacea1c71f88c3ee9adf93d663aaf9f2273077ac0$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Have you ever thought of “coloring” the names of the days of the week? When you listen to someone speaking, do you see a rainbow of colors? Or perhaps Mozart’s music tastes like an apple pie to you? If so, it is very likely that you have synesthesia.

Synesthesia is a condition in which people’s senses intermix. In some cases, people with synesthesia may experience colors when they hear, read, or even think of letters and numbers. In others, words can trigger a real sensation of taste on their tongue.

31 In the early 1990s, however, scientists noticed that synesthetic colors do not change over time. When asked what color is evoked by a letter or number, synesthetic people would persistently give the same answer even if tested months or years apart. 32 The most compelling support, however, comes from brain scans, which show that color processing areas in the brain light up when these people listen to certain words.

Is synesthesia genetically inherited or acquired after birth? Scientists agree that synesthesia has a genetic basis, because it frequently runs in families. But an actual synesthesia gene (or genes) has not been identified yet. 33 For example, the flavors people with taste-word synesthesia experience are usually childhood flavors, such as chocolate or strawberries. Also, people with color-music synesthesia more often than not have had early musical training.

Once thought to be extremely rare, synesthesia is now found to affect about one to four percent of the population. 34 As is often observed, most of us tend to associate lower notes with darker colors and higher notes with brighter colors. Researchers further point out that in most people synesthesia is active only during the first months of their infancy, while this ability remains forever in certain individuals.

But an actual synesthesia gene (or genes) has not been identified yet. [33] For example, the flavors people with taste-word synesthesia experience are usually childhood flavors, such as chocolate or strawberries.$r$, $r$["This consistency serves as a proof that synesthesia is real.","Meanwhile, environmental influences seem to shape a person’s synesthesia.","People with synesthesia used to be accused of making their experiences up.","Some studies even show that people may all be synesthetic to some degree."]$r$::jsonb, $r$["Meanwhile, environmental influences seem to shape a person’s synesthesia."]$r$::jsonb, $r$正確答案：(B)Meanwhile, environmental influences seem to shape a person’s synesthesia。$r$, $r${"paperNumber":33,"paper":"112 學測英文","source":"gsat-112","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$243243fcb607ce7fd0c37898ca1267404aac148a1e793483a3f9397e1703859a$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$243243fcb607ce7fd0c37898ca1267404aac148a1e793483a3f9397e1703859a$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Have you ever thought of “coloring” the names of the days of the week? When you listen to someone speaking, do you see a rainbow of colors? Or perhaps Mozart’s music tastes like an apple pie to you? If so, it is very likely that you have synesthesia.

Synesthesia is a condition in which people’s senses intermix. In some cases, people with synesthesia may experience colors when they hear, read, or even think of letters and numbers. In others, words can trigger a real sensation of taste on their tongue.

31 In the early 1990s, however, scientists noticed that synesthetic colors do not change over time. When asked what color is evoked by a letter or number, synesthetic people would persistently give the same answer even if tested months or years apart. 32 The most compelling support, however, comes from brain scans, which show that color processing areas in the brain light up when these people listen to certain words.

Is synesthesia genetically inherited or acquired after birth? Scientists agree that synesthesia has a genetic basis, because it frequently runs in families. But an actual synesthesia gene (or genes) has not been identified yet. 33 For example, the flavors people with taste-word synesthesia experience are usually childhood flavors, such as chocolate or strawberries. Also, people with color-music synesthesia more often than not have had early musical training.

Once thought to be extremely rare, synesthesia is now found to affect about one to four percent of the population. 34 As is often observed, most of us tend to associate lower notes with darker colors and higher notes with brighter colors. Researchers further point out that in most people synesthesia is active only during the first months of their infancy, while this ability remains forever in certain individuals.

Once thought to be extremely rare, synesthesia is now found to affect about one to four percent of the population. [34] As is often observed, most of us tend to associate lower notes with darker colors and higher notes with brighter colors.$r$, $r$["This consistency serves as a proof that synesthesia is real.","Meanwhile, environmental influences seem to shape a person’s synesthesia.","People with synesthesia used to be accused of making their experiences up.","Some studies even show that people may all be synesthetic to some degree."]$r$::jsonb, $r$["Some studies even show that people may all be synesthetic to some degree."]$r$::jsonb, $r$正確答案：(D)Some studies even show that people may all be synesthetic to some degree。$r$, $r${"paperNumber":34,"paper":"112 學測英文","source":"gsat-112","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$3f3cee05248b03cde982e4311fb1c64e705189775d223af6cb7d6526e637216c$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3f3cee05248b03cde982e4311fb1c64e705189775d223af6cb7d6526e637216c$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When did people first experience the joy of the hula hoop? Although the term did not emerge until the 18th century, toy hoops twirled around the waist, limbs, or neck can be traced back to ancient times. As early as 1000 BC, Egyptian children played with hoop toys of dried grapevine. They threw, jumped, and slung them around their bodies as we do today. They also struck them with sticks to roll them down the road. Hoop rolling was also popular in ancient Greece. Their hoops, often made of metal, were not merely toys for Greek children but served as exercise devices as well.

In the 14th century, hoops were popular as a form of recreation in Great Britain. The craze for hoops even resulted in dislocated backs and heart attacks, according to medical records. The term “hula,” however, did not enter the English language until the 1700s, when British sailors first witnessed hula dancing in the Hawaiian Islands. Though no hoops were used, the movements of the ritual dances looked very similar to those in hooping. Thus “hula” and “hoop” came together, resulting in the term “hula hooping.”

Hoops spun their way through the cultures of pre-colonial America as well. Often considered as representing the circle of life, hoops featured prominently in the ritual dances of Native Americans. Dancers used small reed hoops as symbolic representations of animals such as eagles or snakes. With very rapid movements, they used the hoops to construct the symbolic forms around their bodies.

The hula hoop gained international popularity in the late 1950s, when a plastic version was successfully marketed by California’s Wham-O toy company. Twenty-five million plastic hoops were sold in less than four months. The hula hoop “fad” is still going strong today.

What question does the passage answer?$r$, $r$["How was the word “hula-hooping” derived?","Why did Wham-O start making hula hoops?","Where did Hawaiian hula dancing come from?","What was the favorite toy of ancient Egyptian kids?"]$r$::jsonb, $r$["How was the word “hula-hooping” derived?"]$r$::jsonb, $r$正確答案：(A)How was the word “hula-hooping” derived?。$r$, $r${"paperNumber":35,"paper":"112 學測英文","source":"gsat-112","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$8d3f0517e5a1cef8efb4bd60354c75126425de8e234cbdae31e5fe8845c8c8cb$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8d3f0517e5a1cef8efb4bd60354c75126425de8e234cbdae31e5fe8845c8c8cb$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When did people first experience the joy of the hula hoop? Although the term did not emerge until the 18th century, toy hoops twirled around the waist, limbs, or neck can be traced back to ancient times. As early as 1000 BC, Egyptian children played with hoop toys of dried grapevine. They threw, jumped, and slung them around their bodies as we do today. They also struck them with sticks to roll them down the road. Hoop rolling was also popular in ancient Greece. Their hoops, often made of metal, were not merely toys for Greek children but served as exercise devices as well.

In the 14th century, hoops were popular as a form of recreation in Great Britain. The craze for hoops even resulted in dislocated backs and heart attacks, according to medical records. The term “hula,” however, did not enter the English language until the 1700s, when British sailors first witnessed hula dancing in the Hawaiian Islands. Though no hoops were used, the movements of the ritual dances looked very similar to those in hooping. Thus “hula” and “hoop” came together, resulting in the term “hula hooping.”

Hoops spun their way through the cultures of pre-colonial America as well. Often considered as representing the circle of life, hoops featured prominently in the ritual dances of Native Americans. Dancers used small reed hoops as symbolic representations of animals such as eagles or snakes. With very rapid movements, they used the hoops to construct the symbolic forms around their bodies.

The hula hoop gained international popularity in the late 1950s, when a plastic version was successfully marketed by California’s Wham-O toy company. Twenty-five million plastic hoops were sold in less than four months. The hula hoop “fad” is still going strong today.

Which of the following statements is true about use of the hoop in history?$r$, $r$["The British used it for medical purposes.","Native Americans used it to train animals.","Ancient Greeks used it as a tool for workout.","Hawaiian dancers used it to represent the circle of life."]$r$::jsonb, $r$["Ancient Greeks used it as a tool for workout."]$r$::jsonb, $r$正確答案：(C)Ancient Greeks used it as a tool for workout。$r$, $r${"paperNumber":36,"paper":"112 學測英文","source":"gsat-112","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$7abec53330b418bd3c9b5bd5b7aef65f504cfb943f1889b70ad628a1f18ea793$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7abec53330b418bd3c9b5bd5b7aef65f504cfb943f1889b70ad628a1f18ea793$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When did people first experience the joy of the hula hoop? Although the term did not emerge until the 18th century, toy hoops twirled around the waist, limbs, or neck can be traced back to ancient times. As early as 1000 BC, Egyptian children played with hoop toys of dried grapevine. They threw, jumped, and slung them around their bodies as we do today. They also struck them with sticks to roll them down the road. Hoop rolling was also popular in ancient Greece. Their hoops, often made of metal, were not merely toys for Greek children but served as exercise devices as well.

In the 14th century, hoops were popular as a form of recreation in Great Britain. The craze for hoops even resulted in dislocated backs and heart attacks, according to medical records. The term “hula,” however, did not enter the English language until the 1700s, when British sailors first witnessed hula dancing in the Hawaiian Islands. Though no hoops were used, the movements of the ritual dances looked very similar to those in hooping. Thus “hula” and “hoop” came together, resulting in the term “hula hooping.”

Hoops spun their way through the cultures of pre-colonial America as well. Often considered as representing the circle of life, hoops featured prominently in the ritual dances of Native Americans. Dancers used small reed hoops as symbolic representations of animals such as eagles or snakes. With very rapid movements, they used the hoops to construct the symbolic forms around their bodies.

The hula hoop gained international popularity in the late 1950s, when a plastic version was successfully marketed by California’s Wham-O toy company. Twenty-five million plastic hoops were sold in less than four months. The hula hoop “fad” is still going strong today.

Which of the following is NOT mentioned as a way of enjoying hula hoop fun?$r$, $r$["Striking.","Twirling.","Spinning.","Kicking."]$r$::jsonb, $r$["Kicking."]$r$::jsonb, $r$正確答案：(D)Kicking。$r$, $r${"paperNumber":37,"paper":"112 學測英文","source":"gsat-112","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$dad37deffcf60f0711dc5ab60268af6918484dc7763f19488e1c2a18bf4434ea$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dad37deffcf60f0711dc5ab60268af6918484dc7763f19488e1c2a18bf4434ea$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When did people first experience the joy of the hula hoop? Although the term did not emerge until the 18th century, toy hoops twirled around the waist, limbs, or neck can be traced back to ancient times. As early as 1000 BC, Egyptian children played with hoop toys of dried grapevine. They threw, jumped, and slung them around their bodies as we do today. They also struck them with sticks to roll them down the road. Hoop rolling was also popular in ancient Greece. Their hoops, often made of metal, were not merely toys for Greek children but served as exercise devices as well.

In the 14th century, hoops were popular as a form of recreation in Great Britain. The craze for hoops even resulted in dislocated backs and heart attacks, according to medical records. The term “hula,” however, did not enter the English language until the 1700s, when British sailors first witnessed hula dancing in the Hawaiian Islands. Though no hoops were used, the movements of the ritual dances looked very similar to those in hooping. Thus “hula” and “hoop” came together, resulting in the term “hula hooping.”

Hoops spun their way through the cultures of pre-colonial America as well. Often considered as representing the circle of life, hoops featured prominently in the ritual dances of Native Americans. Dancers used small reed hoops as symbolic representations of animals such as eagles or snakes. With very rapid movements, they used the hoops to construct the symbolic forms around their bodies.

The hula hoop gained international popularity in the late 1950s, when a plastic version was successfully marketed by California’s Wham-O toy company. Twenty-five million plastic hoops were sold in less than four months. The hula hoop “fad” is still going strong today.

According to the passage, what materials have been used for making hoops?$r$, $r$["reed, grapevine, bamboo, plastic","reed, grapevine, plastic, metal","reed, bamboo, plastic, animal skin","grapevine, plastic, metal, animal skin"]$r$::jsonb, $r$["reed, grapevine, plastic, metal"]$r$::jsonb, $r$正確答案：(B)reed, grapevine, plastic, metal。$r$, $r${"paperNumber":38,"paper":"112 學測英文","source":"gsat-112","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$857ecda691916c334a2cce15fd8868e4c999f5fd429f00fab62e822a4a1bb792$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$857ecda691916c334a2cce15fd8868e4c999f5fd429f00fab62e822a4a1bb792$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When you enjoy your morning cup of tea, you are probably not aware that those tea leaves can mean injury, or even death, for Asian elephants roaming Indian tea gardens.

In the Indian state of Assam, growing numbers of tea farms are destroying the Asian elephant’s habitats and endangering their population. Much of the forest land where tea is grown in Assam is flat and thus farmers must dig drainage trenches to prevent water from accumulating and hurting the shrubs. The trenches, however, can be death traps for the elephants. Since the elephants need to use tea plantations as landmarks when navigating forests, they almost inevitably have to move through the farms. Moreover, because there are fewer humans around, pregnant females often use tea-growing areas as safe shelters to give birth. But baby elephants, not used to negotiating rough ground, may easily fall into the trenches and get hurt; and once injured, they might not be able to climb out. When mothers try to dig their babies out, both may be trapped and smothered by thick mud. Furthermore, elephants are known to resist leaving their sick or dying behind, and a herd may linger at a trench with a trapped baby for hours, reluctant to move on until all hope is lost.

Is it possible for elephants to coexist with the prosperous tea business? Elephant Friendly Tea is an organization that takes the initiative to make it possible. The organization encourages consumers to choose brands that take precautions to protect elephants and has set up a certification program to reward tea growers who are doing it right. Until now, only smaller tea brands have been certified, but awareness is growing. The organization believes that people may be motivated to buy elephant-friendly brands when they know more about the risk tea can pose to these endangered animals.

Why do farmers in Assam dig trenches in tea gardens?$r$, $r$["To protect tea trees.","To trap elephants.","To expand tea farms.","To mark boundaries of tea gardens."]$r$::jsonb, $r$["To protect tea trees."]$r$::jsonb, $r$正確答案：(A)To protect tea trees。$r$, $r${"paperNumber":39,"paper":"112 學測英文","source":"gsat-112","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$358d8d821dd4b7853f7ecdfdb7fd79d41820dae3097477c7d3213aa08a8f3148$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$358d8d821dd4b7853f7ecdfdb7fd79d41820dae3097477c7d3213aa08a8f3148$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When you enjoy your morning cup of tea, you are probably not aware that those tea leaves can mean injury, or even death, for Asian elephants roaming Indian tea gardens.

In the Indian state of Assam, growing numbers of tea farms are destroying the Asian elephant’s habitats and endangering their population. Much of the forest land where tea is grown in Assam is flat and thus farmers must dig drainage trenches to prevent water from accumulating and hurting the shrubs. The trenches, however, can be death traps for the elephants. Since the elephants need to use tea plantations as landmarks when navigating forests, they almost inevitably have to move through the farms. Moreover, because there are fewer humans around, pregnant females often use tea-growing areas as safe shelters to give birth. But baby elephants, not used to negotiating rough ground, may easily fall into the trenches and get hurt; and once injured, they might not be able to climb out. When mothers try to dig their babies out, both may be trapped and smothered by thick mud. Furthermore, elephants are known to resist leaving their sick or dying behind, and a herd may linger at a trench with a trapped baby for hours, reluctant to move on until all hope is lost.

Is it possible for elephants to coexist with the prosperous tea business? Elephant Friendly Tea is an organization that takes the initiative to make it possible. The organization encourages consumers to choose brands that take precautions to protect elephants and has set up a certification program to reward tea growers who are doing it right. Until now, only smaller tea brands have been certified, but awareness is growing. The organization believes that people may be motivated to buy elephant-friendly brands when they know more about the risk tea can pose to these endangered animals.

Why are baby elephants easily injured in the Assam tea gardens according to the passage?$r$, $r$["They cannot find a safe shelter when climbing out of the trenches.","They cannot locate the landmarks while trying to navigate forests.","They are trapped by the sharp branches of the tea trees.","They have difficulties moving around the uneven fields."]$r$::jsonb, $r$["They have difficulties moving around the uneven fields."]$r$::jsonb, $r$正確答案：(D)They have difficulties moving around the uneven fields。$r$, $r${"paperNumber":40,"paper":"112 學測英文","source":"gsat-112","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$fdb5ada9011bd5207827450daa607b63fd3ab41a6b2636f15956cfb0605af5df$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fdb5ada9011bd5207827450daa607b63fd3ab41a6b2636f15956cfb0605af5df$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When you enjoy your morning cup of tea, you are probably not aware that those tea leaves can mean injury, or even death, for Asian elephants roaming Indian tea gardens.

In the Indian state of Assam, growing numbers of tea farms are destroying the Asian elephant’s habitats and endangering their population. Much of the forest land where tea is grown in Assam is flat and thus farmers must dig drainage trenches to prevent water from accumulating and hurting the shrubs. The trenches, however, can be death traps for the elephants. Since the elephants need to use tea plantations as landmarks when navigating forests, they almost inevitably have to move through the farms. Moreover, because there are fewer humans around, pregnant females often use tea-growing areas as safe shelters to give birth. But baby elephants, not used to negotiating rough ground, may easily fall into the trenches and get hurt; and once injured, they might not be able to climb out. When mothers try to dig their babies out, both may be trapped and smothered by thick mud. Furthermore, elephants are known to resist leaving their sick or dying behind, and a herd may linger at a trench with a trapped baby for hours, reluctant to move on until all hope is lost.

Is it possible for elephants to coexist with the prosperous tea business? Elephant Friendly Tea is an organization that takes the initiative to make it possible. The organization encourages consumers to choose brands that take precautions to protect elephants and has set up a certification program to reward tea growers who are doing it right. Until now, only smaller tea brands have been certified, but awareness is growing. The organization believes that people may be motivated to buy elephant-friendly brands when they know more about the risk tea can pose to these endangered animals.

Which of the following statements about elephants and the tea gardens is true according to the passage?$r$, $r$["The elephants use the trenches to roam around the tea gardens.","The fast growth of the tea gardens destroys the elephants’ food source.","Elephants are unwilling to leave their injured members behind in the tea gardens.","Pregnant elephants avoid delivering babies in the tea gardens for fear of being disturbed."]$r$::jsonb, $r$["Elephants are unwilling to leave their injured members behind in the tea gardens."]$r$::jsonb, $r$正確答案：(C)Elephants are unwilling to leave their injured members behind in the tea gardens。$r$, $r${"paperNumber":41,"paper":"112 學測英文","source":"gsat-112","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$98c32e6863c160f58597feb574a4184f1cba6476a65cce073397b6a7c076c177$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$98c32e6863c160f58597feb574a4184f1cba6476a65cce073397b6a7c076c177$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
When you enjoy your morning cup of tea, you are probably not aware that those tea leaves can mean injury, or even death, for Asian elephants roaming Indian tea gardens.

In the Indian state of Assam, growing numbers of tea farms are destroying the Asian elephant’s habitats and endangering their population. Much of the forest land where tea is grown in Assam is flat and thus farmers must dig drainage trenches to prevent water from accumulating and hurting the shrubs. The trenches, however, can be death traps for the elephants. Since the elephants need to use tea plantations as landmarks when navigating forests, they almost inevitably have to move through the farms. Moreover, because there are fewer humans around, pregnant females often use tea-growing areas as safe shelters to give birth. But baby elephants, not used to negotiating rough ground, may easily fall into the trenches and get hurt; and once injured, they might not be able to climb out. When mothers try to dig their babies out, both may be trapped and smothered by thick mud. Furthermore, elephants are known to resist leaving their sick or dying behind, and a herd may linger at a trench with a trapped baby for hours, reluctant to move on until all hope is lost.

Is it possible for elephants to coexist with the prosperous tea business? Elephant Friendly Tea is an organization that takes the initiative to make it possible. The organization encourages consumers to choose brands that take precautions to protect elephants and has set up a certification program to reward tea growers who are doing it right. Until now, only smaller tea brands have been certified, but awareness is growing. The organization believes that people may be motivated to buy elephant-friendly brands when they know more about the risk tea can pose to these endangered animals.

What does “it” in the last paragraph refer to?$r$, $r$["To certify elephant-friendly trenches and organizations.","To reward tea growers for protecting the environment.","To encourage consumers to choose high-quality brands.","To create a win-win situation for elephants and tea farms."]$r$::jsonb, $r$["To create a win-win situation for elephants and tea farms."]$r$::jsonb, $r$正確答案：(D)To create a win-win situation for elephants and tea farms。$r$, $r${"paperNumber":42,"paper":"112 學測英文","source":"gsat-112","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$f930fd5a60efc3366232e775d453f8de7aa4b3adc6aa17a103e9421bb9dd92b1$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f930fd5a60efc3366232e775d453f8de7aa4b3adc6aa17a103e9421bb9dd92b1$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Situated off the coast of Tanzania and washed by the warm, clean waters of the Indian Ocean, Zanzibar is a tropical archipelago comprised of several scattered islands. This popular beach destination is now famous for its white sand beaches, slender palms, and turquoise seas. But few people know that in the past, control of Zanzibar meant access to unimaginable wealth.

From ancient times, Zanzibar has been a trading hotspot, thanks to its location on the trade route between Arabia and Africa. Traders from Asia had already visited the islands 900 years before the arrival of its first permanent settlers from the African mainland (around 1000 AD). In the 8th century, Persian merchants built settlements here, which grew over the next four centuries into their trading posts. Between the 12th and 15th centuries, trade increased between Arabia, Persia, and Zanzibar, bringing the archipelago both wealth and power.

During the Age of Exploration, commerce in Zanzibar quickly boomed, largely due to the rise of the spice trade. At the close of the 15th century, Europeans’ craze for spices gave rise to the Spice Route, a network of sea lanes joining Europe with the Far East, where most spices came from. In 1498, Portuguese explorer Vasco da Gama made the first sea voyage to India, via the southernmost tip of Africa. In 1499, he arrived at Zanzibar, an archipelago sitting at the crossroads of the Spice Route. The islands soon attracted traders from different lands. Hundreds of ships sailing the Spice Route docked here, bringing spices and goods for transaction, and Zanzibar became one of the biggest trading centers in the world.

Since the 16th century, Zanzibar has come under the rule of the Portuguese, the Arabians, and then the British, each leaving a mark on the place. The paths of various religions also crossed here: Muslims have lived peacefully with Christians and Buddhists on the islands for centuries. The unique cultural intersections, scented with the aroma of cloves, vanilla, and cinnamon floating in the air, give these jewels on the Indian Ocean an amazing charm that goes far beyond tropical beach fun.

Which of the following is true about the earliest traders in Zanzibar?$r$, $r$["The earliest traders arrived around 900 AD.","Most of the earliest merchants came from Africa.","Asian merchants arrived centuries before the African settlers.","Traders from Persia settled down permanently around 1000 AD."]$r$::jsonb, $r$["Asian merchants arrived centuries before the African settlers."]$r$::jsonb, $r$正確答案：(C)Asian merchants arrived centuries before the African settlers。$r$, $r${"paperNumber":43,"paper":"112 學測英文","source":"gsat-112","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$a818d64a458d15810e81ab25af929030f1554dcf91c232c3e1963c17e1347262$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a818d64a458d15810e81ab25af929030f1554dcf91c232c3e1963c17e1347262$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Situated off the coast of Tanzania and washed by the warm, clean waters of the Indian Ocean, Zanzibar is a tropical archipelago comprised of several scattered islands. This popular beach destination is now famous for its white sand beaches, slender palms, and turquoise seas. But few people know that in the past, control of Zanzibar meant access to unimaginable wealth.

From ancient times, Zanzibar has been a trading hotspot, thanks to its location on the trade route between Arabia and Africa. Traders from Asia had already visited the islands 900 years before the arrival of its first permanent settlers from the African mainland (around 1000 AD). In the 8th century, Persian merchants built settlements here, which grew over the next four centuries into their trading posts. Between the 12th and 15th centuries, trade increased between Arabia, Persia, and Zanzibar, bringing the archipelago both wealth and power.

During the Age of Exploration, commerce in Zanzibar quickly boomed, largely due to the rise of the spice trade. At the close of the 15th century, Europeans’ craze for spices gave rise to the Spice Route, a network of sea lanes joining Europe with the Far East, where most spices came from. In 1498, Portuguese explorer Vasco da Gama made the first sea voyage to India, via the southernmost tip of Africa. In 1499, he arrived at Zanzibar, an archipelago sitting at the crossroads of the Spice Route. The islands soon attracted traders from different lands. Hundreds of ships sailing the Spice Route docked here, bringing spices and goods for transaction, and Zanzibar became one of the biggest trading centers in the world.

Since the 16th century, Zanzibar has come under the rule of the Portuguese, the Arabians, and then the British, each leaving a mark on the place. The paths of various religions also crossed here: Muslims have lived peacefully with Christians and Buddhists on the islands for centuries. The unique cultural intersections, scented with the aroma of cloves, vanilla, and cinnamon floating in the air, give these jewels on the Indian Ocean an amazing charm that goes far beyond tropical beach fun.

According to the passage, where is Zanzibar most likely located on the following map? [Map: a world map with four circled locations — A in the Atlantic Ocean west of Europe, B in the Indian Ocean off the east coast of southern Africa, C in the sea south of India and Southeast Asia, D in the ocean south of Africa.]$r$, $r$["A","B","C","D"]$r$::jsonb, $r$["B"]$r$::jsonb, $r$正確答案：(B)B。$r$, $r${"paperNumber":44,"paper":"112 學測英文","source":"gsat-112","group":"43-46","section":"閱讀測驗","images":[{"src":"/gsat-112-q44-map.jpg","alt":"圖 map"}]}$r$::jsonb, $r$520ce79692fce001aaca968b93b713350c2e7c0ee8341871d0e0a4aa087ea97e$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$520ce79692fce001aaca968b93b713350c2e7c0ee8341871d0e0a4aa087ea97e$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Situated off the coast of Tanzania and washed by the warm, clean waters of the Indian Ocean, Zanzibar is a tropical archipelago comprised of several scattered islands. This popular beach destination is now famous for its white sand beaches, slender palms, and turquoise seas. But few people know that in the past, control of Zanzibar meant access to unimaginable wealth.

From ancient times, Zanzibar has been a trading hotspot, thanks to its location on the trade route between Arabia and Africa. Traders from Asia had already visited the islands 900 years before the arrival of its first permanent settlers from the African mainland (around 1000 AD). In the 8th century, Persian merchants built settlements here, which grew over the next four centuries into their trading posts. Between the 12th and 15th centuries, trade increased between Arabia, Persia, and Zanzibar, bringing the archipelago both wealth and power.

During the Age of Exploration, commerce in Zanzibar quickly boomed, largely due to the rise of the spice trade. At the close of the 15th century, Europeans’ craze for spices gave rise to the Spice Route, a network of sea lanes joining Europe with the Far East, where most spices came from. In 1498, Portuguese explorer Vasco da Gama made the first sea voyage to India, via the southernmost tip of Africa. In 1499, he arrived at Zanzibar, an archipelago sitting at the crossroads of the Spice Route. The islands soon attracted traders from different lands. Hundreds of ships sailing the Spice Route docked here, bringing spices and goods for transaction, and Zanzibar became one of the biggest trading centers in the world.

Since the 16th century, Zanzibar has come under the rule of the Portuguese, the Arabians, and then the British, each leaving a mark on the place. The paths of various religions also crossed here: Muslims have lived peacefully with Christians and Buddhists on the islands for centuries. The unique cultural intersections, scented with the aroma of cloves, vanilla, and cinnamon floating in the air, give these jewels on the Indian Ocean an amazing charm that goes far beyond tropical beach fun.

Which of the following can be inferred from the passage about Zanzibar?$r$, $r$["For centuries, Zanzibar has been a heaven for beach lovers.","Cloves, vanilla, and cinnamon are common spices in Zanzibar.","Besides spices, Zanzibar is well known for a great variety of jewelry.","Vasco da Gama was Zanzibar’s first foreign ruler during the Age of Exploration."]$r$::jsonb, $r$["Cloves, vanilla, and cinnamon are common spices in Zanzibar."]$r$::jsonb, $r$正確答案：(B)Cloves, vanilla, and cinnamon are common spices in Zanzibar。$r$, $r${"paperNumber":45,"paper":"112 學測英文","source":"gsat-112","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$a36846da5420674abccb9072719621c3eb2370803440bc6d9dd5308488394dc9$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a36846da5420674abccb9072719621c3eb2370803440bc6d9dd5308488394dc9$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Situated off the coast of Tanzania and washed by the warm, clean waters of the Indian Ocean, Zanzibar is a tropical archipelago comprised of several scattered islands. This popular beach destination is now famous for its white sand beaches, slender palms, and turquoise seas. But few people know that in the past, control of Zanzibar meant access to unimaginable wealth.

From ancient times, Zanzibar has been a trading hotspot, thanks to its location on the trade route between Arabia and Africa. Traders from Asia had already visited the islands 900 years before the arrival of its first permanent settlers from the African mainland (around 1000 AD). In the 8th century, Persian merchants built settlements here, which grew over the next four centuries into their trading posts. Between the 12th and 15th centuries, trade increased between Arabia, Persia, and Zanzibar, bringing the archipelago both wealth and power.

During the Age of Exploration, commerce in Zanzibar quickly boomed, largely due to the rise of the spice trade. At the close of the 15th century, Europeans’ craze for spices gave rise to the Spice Route, a network of sea lanes joining Europe with the Far East, where most spices came from. In 1498, Portuguese explorer Vasco da Gama made the first sea voyage to India, via the southernmost tip of Africa. In 1499, he arrived at Zanzibar, an archipelago sitting at the crossroads of the Spice Route. The islands soon attracted traders from different lands. Hundreds of ships sailing the Spice Route docked here, bringing spices and goods for transaction, and Zanzibar became one of the biggest trading centers in the world.

Since the 16th century, Zanzibar has come under the rule of the Portuguese, the Arabians, and then the British, each leaving a mark on the place. The paths of various religions also crossed here: Muslims have lived peacefully with Christians and Buddhists on the islands for centuries. The unique cultural intersections, scented with the aroma of cloves, vanilla, and cinnamon floating in the air, give these jewels on the Indian Ocean an amazing charm that goes far beyond tropical beach fun.

Which set of words is used in the passage to refer to Zanzibar?$r$, $r$["islands, settlements, posts, crossroads","islands, posts, jewels, destination","archipelago, islands, jewels, destination","archipelago, settlements, paths, islands"]$r$::jsonb, $r$["archipelago, islands, jewels, destination"]$r$::jsonb, $r$正確答案：(C)archipelago, islands, jewels, destination。$r$, $r${"paperNumber":46,"paper":"112 學測英文","source":"gsat-112","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$dfcc919866098507bf770d44e4beaf14d717f6e8a96a04aa628fba5530b716e3$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dfcc919866098507bf770d44e4beaf14d717f6e8a96a04aa628fba5530b716e3$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$
Even if you’re not a vegetarian, there’s a good chance you’ve heard of plant-based meat. These meat substitutes are often advertised as beneficial for the environment. But do the customers really like them? Read the following chatroom discussions about GreenBurger, a product using alternative-meat patties.
(A) Olivia
That’s a firm NO! I tried one when I was a prep cook for Next Level Burgers…tasted awful, just like mashed peas gone to rot.
(B) Smith
I haven’t tried them. I just don’t see the point. They are heavily processed with more calories and sodium than meat and are more expensive too! Unless you are a strict vegetarian and eschew meat for ethical reasons, meat is surely a better deal.
(C) Mika
Not really. It tastes too much like actual meat. If I wanted to eat a dead cow, I would go for real burgers. Being vegan means I try to stick to plant food. But this is just not something that will ever interest me.
(D) Thomas
GreenBurger just tastes “beany” to me, so I think that whatever form it comes in, it works better in recipes that would usually contain beans, such as in a rice bowl (as ground meat substitute). That being said, I’m definitely a carnivore and prefer meat, but I don’t see anything wrong with choosing one of the fakey-fakey meaty things once in a while—just for a change.
(E) Rico
I finally tried one last week. It didn’t taste that bad, but I was surprised to find it had 40 more calories than the meat version! Isn’t it supposed to be a healthy choice?
(F) Linda
I liked it fine. I did NOT like the price, though. Hopefully that will come down. I’m trying to eat less beef.
(G) Ablo
Yes! My whole family does. We’ve been mostly vegan 90% of the time for the last 6 years and we cannot thank GreenBurger enough! Especially when a burger craving hits…a GreenBurger does the trick. I’ve tried all kinds of vegan “burgers,” and GreenBurgers are closer to what I’m looking for. In fact, I can have them every day—vegan or not!
(H) Alexander
Well, they taste good if you add plenty of spices and sauces. Good for you? No, not at all. They’re highly processed and contain no vegetables. They also contain a very large amount of processed coconut oil, which is even worse than lard. It’s a killer for sure if eaten regularly. So why risk your life?

47-48 請從文章中找出最適當的單詞（word）填入下列句子空格中，並視語法需要做適當的字形變化。每格限填一個單詞（word）。（填充，4分）
On the whole, the chatroom discussions about GreenBurger mainly focus on the issues of ＿＿＿＿, price, and 48 concerns.$r$, $r$[]$r$::jsonb, $r$["taste","health"]$r$::jsonb, $r$正確答案：taste、health。$r$, $r${"paperNumber":47,"paper":"112 學測英文","source":"gsat-112","group":"47-50","section":"混合題","blanks":[{"hint":"47","points":2,"answers":["taste","health"]}]}$r$::jsonb, $r$974919cd750ac8a277bc45597837a2ebad70cb47826bed6e8e59bcbd234e6542$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$974919cd750ac8a277bc45597837a2ebad70cb47826bed6e8e59bcbd234e6542$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$
Even if you’re not a vegetarian, there’s a good chance you’ve heard of plant-based meat. These meat substitutes are often advertised as beneficial for the environment. But do the customers really like them? Read the following chatroom discussions about GreenBurger, a product using alternative-meat patties.
(A) Olivia
That’s a firm NO! I tried one when I was a prep cook for Next Level Burgers…tasted awful, just like mashed peas gone to rot.
(B) Smith
I haven’t tried them. I just don’t see the point. They are heavily processed with more calories and sodium than meat and are more expensive too! Unless you are a strict vegetarian and eschew meat for ethical reasons, meat is surely a better deal.
(C) Mika
Not really. It tastes too much like actual meat. If I wanted to eat a dead cow, I would go for real burgers. Being vegan means I try to stick to plant food. But this is just not something that will ever interest me.
(D) Thomas
GreenBurger just tastes “beany” to me, so I think that whatever form it comes in, it works better in recipes that would usually contain beans, such as in a rice bowl (as ground meat substitute). That being said, I’m definitely a carnivore and prefer meat, but I don’t see anything wrong with choosing one of the fakey-fakey meaty things once in a while—just for a change.
(E) Rico
I finally tried one last week. It didn’t taste that bad, but I was surprised to find it had 40 more calories than the meat version! Isn’t it supposed to be a healthy choice?
(F) Linda
I liked it fine. I did NOT like the price, though. Hopefully that will come down. I’m trying to eat less beef.
(G) Ablo
Yes! My whole family does. We’ve been mostly vegan 90% of the time for the last 6 years and we cannot thank GreenBurger enough! Especially when a burger craving hits…a GreenBurger does the trick. I’ve tried all kinds of vegan “burgers,” and GreenBurgers are closer to what I’m looking for. In fact, I can have them every day—vegan or not!
(H) Alexander
Well, they taste good if you add plenty of spices and sauces. Good for you? No, not at all. They’re highly processed and contain no vegetables. They also contain a very large amount of processed coconut oil, which is even worse than lard. It’s a killer for sure if eaten regularly. So why risk your life?

47-48 請從文章中找出最適當的單詞（word）填入下列句子空格中，並視語法需要做適當的字形變化。每格限填一個單詞（word）。（填充，4分）
On the whole, the chatroom discussions about GreenBurger mainly focus on the issues of 47, price, and ＿＿＿＿ concerns.$r$, $r$[]$r$::jsonb, $r$["health","taste"]$r$::jsonb, $r$正確答案：health、taste。$r$, $r${"paperNumber":48,"paper":"112 學測英文","source":"gsat-112","group":"47-50","section":"混合題","blanks":[{"hint":"48","points":2,"answers":["health","taste"]}]}$r$::jsonb, $r$744692ea61de0d3fee3878d86119dc6a4225b7bd9f20b3a0517f87a45603c6c4$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$744692ea61de0d3fee3878d86119dc6a4225b7bd9f20b3a0517f87a45603c6c4$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$
Even if you’re not a vegetarian, there’s a good chance you’ve heard of plant-based meat. These meat substitutes are often advertised as beneficial for the environment. But do the customers really like them? Read the following chatroom discussions about GreenBurger, a product using alternative-meat patties.
(A) Olivia
That’s a firm NO! I tried one when I was a prep cook for Next Level Burgers…tasted awful, just like mashed peas gone to rot.
(B) Smith
I haven’t tried them. I just don’t see the point. They are heavily processed with more calories and sodium than meat and are more expensive too! Unless you are a strict vegetarian and eschew meat for ethical reasons, meat is surely a better deal.
(C) Mika
Not really. It tastes too much like actual meat. If I wanted to eat a dead cow, I would go for real burgers. Being vegan means I try to stick to plant food. But this is just not something that will ever interest me.
(D) Thomas
GreenBurger just tastes “beany” to me, so I think that whatever form it comes in, it works better in recipes that would usually contain beans, such as in a rice bowl (as ground meat substitute). That being said, I’m definitely a carnivore and prefer meat, but I don’t see anything wrong with choosing one of the fakey-fakey meaty things once in a while—just for a change.
(E) Rico
I finally tried one last week. It didn’t taste that bad, but I was surprised to find it had 40 more calories than the meat version! Isn’t it supposed to be a healthy choice?
(F) Linda
I liked it fine. I did NOT like the price, though. Hopefully that will come down. I’m trying to eat less beef.
(G) Ablo
Yes! My whole family does. We’ve been mostly vegan 90% of the time for the last 6 years and we cannot thank GreenBurger enough! Especially when a burger craving hits…a GreenBurger does the trick. I’ve tried all kinds of vegan “burgers,” and GreenBurgers are closer to what I’m looking for. In fact, I can have them every day—vegan or not!
(H) Alexander
Well, they taste good if you add plenty of spices and sauces. Good for you? No, not at all. They’re highly processed and contain no vegetables. They also contain a very large amount of processed coconut oil, which is even worse than lard. It’s a killer for sure if eaten regularly. So why risk your life?

From (A) to (H) in the above chatroom discussions, which ones show that GreenBurger can be a choice for the chatroom participants themselves only under certain circumstances? （多選題，4分）$r$, $r$["(A) Olivia","(B) Smith","(C) Mika","(D) Thomas","(E) Rico","(F) Linda","(G) Ablo","(H) Alexander"]$r$::jsonb, $r$["(D) Thomas","(F) Linda"]$r$::jsonb, $r$正確答案：(D)Thomas、(F)Linda。$r$, $r${"paperNumber":49,"paper":"112 學測英文","source":"gsat-112","group":"47-50","section":"混合題","pickCount":2}$r$::jsonb, $r$4d7094d4259fa78cad7257df1bd80fc41a785fc51e45cd9dca229826453bcac6$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4d7094d4259fa78cad7257df1bd80fc41a785fc51e45cd9dca229826453bcac6$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$
Even if you’re not a vegetarian, there’s a good chance you’ve heard of plant-based meat. These meat substitutes are often advertised as beneficial for the environment. But do the customers really like them? Read the following chatroom discussions about GreenBurger, a product using alternative-meat patties.
(A) Olivia
That’s a firm NO! I tried one when I was a prep cook for Next Level Burgers…tasted awful, just like mashed peas gone to rot.
(B) Smith
I haven’t tried them. I just don’t see the point. They are heavily processed with more calories and sodium than meat and are more expensive too! Unless you are a strict vegetarian and eschew meat for ethical reasons, meat is surely a better deal.
(C) Mika
Not really. It tastes too much like actual meat. If I wanted to eat a dead cow, I would go for real burgers. Being vegan means I try to stick to plant food. But this is just not something that will ever interest me.
(D) Thomas
GreenBurger just tastes “beany” to me, so I think that whatever form it comes in, it works better in recipes that would usually contain beans, such as in a rice bowl (as ground meat substitute). That being said, I’m definitely a carnivore and prefer meat, but I don’t see anything wrong with choosing one of the fakey-fakey meaty things once in a while—just for a change.
(E) Rico
I finally tried one last week. It didn’t taste that bad, but I was surprised to find it had 40 more calories than the meat version! Isn’t it supposed to be a healthy choice?
(F) Linda
I liked it fine. I did NOT like the price, though. Hopefully that will come down. I’m trying to eat less beef.
(G) Ablo
Yes! My whole family does. We’ve been mostly vegan 90% of the time for the last 6 years and we cannot thank GreenBurger enough! Especially when a burger craving hits…a GreenBurger does the trick. I’ve tried all kinds of vegan “burgers,” and GreenBurgers are closer to what I’m looking for. In fact, I can have them every day—vegan or not!
(H) Alexander
Well, they taste good if you add plenty of spices and sauces. Good for you? No, not at all. They’re highly processed and contain no vegetables. They also contain a very large amount of processed coconut oil, which is even worse than lard. It’s a killer for sure if eaten regularly. So why risk your life?

Which phrase in the chatroom discussions means “serves the purpose” or “works well”?（簡答，2分）

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["does the trick"]$r$::jsonb, $r$正確答案：does the trick。$r$, $r${"paperNumber":50,"paper":"112 學測英文","source":"gsat-112","group":"47-50","section":"混合題","blanks":[{"hint":"50","points":2,"answers":["does the trick"]}]}$r$::jsonb, $r$c4bc12f5b71efe24aa76b4094e561e31c8591b4e32c0952fa16919141d8899bd$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c4bc12f5b71efe24aa76b4094e561e31c8591b4e32c0952fa16919141d8899bd$r$);

-- Q51 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$依題號將以下中文句子譯成正確、通順、達意的英文。
歷史一再證明，戰爭會造成極為可怕的災難。$r$, $r$[]$r$::jsonb, $r$["History has proven time and again that wars will cause extremely terrible disasters."]$r$::jsonb, $r$History has proven time and again that wars will cause extremely terrible disasters.$r$, $r${"paperNumber":51,"paper":"112 學測英文","source":"gsat-112","group":"1-2","section":"中譯英","referenceAnswer":"History has proven time and again that wars will cause extremely terrible disasters.","maxPoints":4,"alternates":["History proves time and again that wars will cause extremely terrible disasters.","History has proved repeatedly that wars will lead to extremely horrible disasters.","History has proven repeatedly that wars will cause extremely horrible disasters."]}$r$::jsonb, $r$8a49ca35c288901aace7bdeb22840ec88270d9a206c6fd5278c2ff99c869c13d$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8a49ca35c288901aace7bdeb22840ec88270d9a206c6fd5278c2ff99c869c13d$r$);

-- Q52 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$依題號將以下中文句子譯成正確、通順、達意的英文。
避免衝突、確保世界和平應該是所有人類追求的目標。$r$, $r$[]$r$::jsonb, $r$["To avoid conflicts and ensure world peace should be the goal pursued by all human beings."]$r$::jsonb, $r$To avoid conflicts and ensure world peace should be the goal pursued by all human beings.$r$, $r${"paperNumber":52,"paper":"112 學測英文","source":"gsat-112","group":"1-2","section":"中譯英","referenceAnswer":"To avoid conflicts and ensure world peace should be the goal pursued by all human beings.","maxPoints":4,"alternates":["Avoiding conflicts and ensuring world peace should be the goal pursued by all human beings."]}$r$::jsonb, $r$b6a9a8ab70b5168ca5c319188e06d7cf88d5344c140001027a15e8ad517c8cfc$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b6a9a8ab70b5168ca5c319188e06d7cf88d5344c140001027a15e8ad517c8cfc$r$);

-- Q53 (英文作文）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少120個單詞（words）。
提示：隨著社群媒體的普及，表情符號（emoji）的使用也極為普遍。請參考下列表情符號，寫一篇英文作文，文分兩段。第一段說明人們何以喜歡使用表情符號，並從下列的表情符號中舉一至二例，說明表情符號在溝通上有何功能。第二段則以個人或親友的經驗為例，討論表情符號在訊息表達或解讀上可能造成的誤會或困擾，並提出可以化解的方法。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"112 學測英文","source":"gsat-112","group":"作文","section":"英文作文","maxPoints":20,"rubric":"英文作文依考生在內容、組織、文法句構、字彙拼字之表現評分，各項得分加總後給予一個整體分數（holistic score），總分 20 分，分為五等級：特優（19-20 分）、優（15-18 分）、可（10-14 分）、差（5-9 分）、劣（0-4 分）。評分要項：內容是否切題、組織是否具連貫性、句子結構與文法、用字是否適切表達文意、拼字與標點符號是否正確。各分項（內容、組織、文法句構、字彙拼字）優為 5-4 分、可為 3 分、差為 2-1 分、劣為 0 分；文不對題或沒寫者，其他各項均以零分計算。字數明顯不足者，扣總分 1 分；未分段者，亦扣總分 1 分。","imagePrompt":"四張表情符號圖片：1 號為閉眼大笑的開心笑臉；2 號為生氣的臉（眉毛下壓、嘴角下垂）；3 號為大笑到流淚的臉（眼睛眯成斜線、嘴巴大張、一滴淚）；4 號為雙眼呈愛心形狀的微笑臉。","images":[{"src":"/gsat-112-essay-1.jpg","alt":"圖 1"},{"src":"/gsat-112-essay-2.jpg","alt":"圖 2"},{"src":"/gsat-112-essay-3.jpg","alt":"圖 3"},{"src":"/gsat-112-essay-4.jpg","alt":"圖 4"}]}$r$::jsonb, $r$19c69eace73c4d524d011e283e3f4fb4cb357e19333e18dd61b635e0b54cf659$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$19c69eace73c4d524d011e283e3f4fb4cb357e19333e18dd61b635e0b54cf659$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ff2646bc0dbc4b2b5715f810d58339392e402d9df945dcd27550275f01923553$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":1,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ff2646bc0dbc4b2b5715f810d58339392e402d9df945dcd27550275f01923553$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f99a674f1544f967eed6444024e438279c4fd7c2aafc9aecb20954bc338979d1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":2,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f99a674f1544f967eed6444024e438279c4fd7c2aafc9aecb20954bc338979d1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b38b3209882692086dedb09b48f555ff8ddd5c1eda2f43e51f00be04188b8656$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":3,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b38b3209882692086dedb09b48f555ff8ddd5c1eda2f43e51f00be04188b8656$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5fd76972c994bfbf4935dbe2aadc9773d4476543b54054fa02d7b0d85cf0450c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":4,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5fd76972c994bfbf4935dbe2aadc9773d4476543b54054fa02d7b0d85cf0450c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$43d0ee6fcb789de6a077453acd834fb3ce0416d965655f38387dfdcf6356f0b0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":5,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$43d0ee6fcb789de6a077453acd834fb3ce0416d965655f38387dfdcf6356f0b0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca8429daea5ea45afdd86abd27201de6ca0a3987d8b16dacd6b6fbac5f27003c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":6,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca8429daea5ea45afdd86abd27201de6ca0a3987d8b16dacd6b6fbac5f27003c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8f8b055af90d9c931dfd944240f502c8572b6cf610ccfbdfab3853ca1b8fe401$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":7,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8f8b055af90d9c931dfd944240f502c8572b6cf610ccfbdfab3853ca1b8fe401$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d973f6e1dd6e6e69427386b84960d68abb0daef330005b967d64b0ef333114f2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":8,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d973f6e1dd6e6e69427386b84960d68abb0daef330005b967d64b0ef333114f2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b2a01003c8c0f966437f74f2fcfb5ac8db7ebd34905c6ac85b52be6be8ea3e5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":9,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b2a01003c8c0f966437f74f2fcfb5ac8db7ebd34905c6ac85b52be6be8ea3e5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c0faea0946e63532d29acf627ef99f642775ef94ddc1be3e1f33c86307f346a4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":10,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c0faea0946e63532d29acf627ef99f642775ef94ddc1be3e1f33c86307f346a4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$494710330f0015e81bb07ab08e113a160afe2598c935f3f35ac7e7b64a0eedb3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":11,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$494710330f0015e81bb07ab08e113a160afe2598c935f3f35ac7e7b64a0eedb3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$261e839e3f98ed8cb2b77c71b889694741ac005b09ef709066ae907cbd92a2e9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":12,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$261e839e3f98ed8cb2b77c71b889694741ac005b09ef709066ae907cbd92a2e9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$87065b294ee1b311f050d266b4d42567e1151f10250d23bafbeeac0ec3974e84$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":13,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$87065b294ee1b311f050d266b4d42567e1151f10250d23bafbeeac0ec3974e84$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$841804e96dfb2818a03150f25b0ac019fee8aa45cf38db83195c08f60acf5e31$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":14,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$841804e96dfb2818a03150f25b0ac019fee8aa45cf38db83195c08f60acf5e31$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8f007ef39d9e9cf9a9bbbe8b6014f0eea9543f58b3096e7510b8ba234515d8e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":15,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8f007ef39d9e9cf9a9bbbe8b6014f0eea9543f58b3096e7510b8ba234515d8e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0fba2dce86127374035a41bf3407c9b0759fa99a878302f47457301a31a1b39c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":16,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0fba2dce86127374035a41bf3407c9b0759fa99a878302f47457301a31a1b39c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$64ee95aa36f40f861a2a7217a6c82747e4b07b1d01f05a3d9baea5e1f6fe8be5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":17,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$64ee95aa36f40f861a2a7217a6c82747e4b07b1d01f05a3d9baea5e1f6fe8be5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4905ebb23f5f657c7d56ff6b46b09eecb813fcc4c73c111693e7c5443e894597$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":18,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4905ebb23f5f657c7d56ff6b46b09eecb813fcc4c73c111693e7c5443e894597$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a7c8f6f870ab9d5f2ab1aef4a30fbf803bbe50e92d5f5cb3f38f3e9d3b66e8a8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":19,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a7c8f6f870ab9d5f2ab1aef4a30fbf803bbe50e92d5f5cb3f38f3e9d3b66e8a8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bb8f84d4de080ef2f5bdbf0078bb0328dee97481d250574a28a4c8f19588c9ca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":20,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bb8f84d4de080ef2f5bdbf0078bb0328dee97481d250574a28a4c8f19588c9ca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9d38145a5fb4f237263979f491c29d56b3384173b8231d166903e09f81ee147e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":21,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9d38145a5fb4f237263979f491c29d56b3384173b8231d166903e09f81ee147e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0227dce5fefcfb1b86c80fa5591f4cf4bea0585711a94857336bf4fc52e8a23a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":22,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0227dce5fefcfb1b86c80fa5591f4cf4bea0585711a94857336bf4fc52e8a23a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0c21e944140903c1e7e09aa95858dbcd80a89440dedfbcddd80084e4fa2add27$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":23,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0c21e944140903c1e7e09aa95858dbcd80a89440dedfbcddd80084e4fa2add27$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$902b92e34ecedc77ce9da6bc09db8759745429d71e0302713e4052127806e636$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":24,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$902b92e34ecedc77ce9da6bc09db8759745429d71e0302713e4052127806e636$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$57ffc275630c5a7faca5392b13cf8c3a1f8b6d6dd7cc2cf988d8b98f0aa8a56f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":25,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$57ffc275630c5a7faca5392b13cf8c3a1f8b6d6dd7cc2cf988d8b98f0aa8a56f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eee11334a912788f833cb38a2a4d5c07d480ee6dcfccad59e282f6c60f1ba12c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":26,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eee11334a912788f833cb38a2a4d5c07d480ee6dcfccad59e282f6c60f1ba12c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2e8c0f012631fd7e98e234993056e24fd7a809375ea2a8b4d6b8c39f1b4366b7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":27,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2e8c0f012631fd7e98e234993056e24fd7a809375ea2a8b4d6b8c39f1b4366b7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8bbe52a279406030e9632de730dea4a8926aae4baab4d1f2da9bb14053383912$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":28,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8bbe52a279406030e9632de730dea4a8926aae4baab4d1f2da9bb14053383912$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a747ed41d7d99a04c9e1d35f38c64b2453f99ec9c3745a3642239df4323bf03$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":29,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a747ed41d7d99a04c9e1d35f38c64b2453f99ec9c3745a3642239df4323bf03$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78db270f98b12de0402fd65b8dfe349b818593863e13f4fc479e5252e8b40a7a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":30,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78db270f98b12de0402fd65b8dfe349b818593863e13f4fc479e5252e8b40a7a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c61db0d912dd76a9149c3cecf5afa38fd7d6489cc4d42ea206ba9d0598e9e70$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":31,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c61db0d912dd76a9149c3cecf5afa38fd7d6489cc4d42ea206ba9d0598e9e70$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f71448a6d953cd0854e83aeacea1c71f88c3ee9adf93d663aaf9f2273077ac0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":32,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f71448a6d953cd0854e83aeacea1c71f88c3ee9adf93d663aaf9f2273077ac0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$243243fcb607ce7fd0c37898ca1267404aac148a1e793483a3f9397e1703859a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":33,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$243243fcb607ce7fd0c37898ca1267404aac148a1e793483a3f9397e1703859a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3f3cee05248b03cde982e4311fb1c64e705189775d223af6cb7d6526e637216c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":34,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3f3cee05248b03cde982e4311fb1c64e705189775d223af6cb7d6526e637216c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8d3f0517e5a1cef8efb4bd60354c75126425de8e234cbdae31e5fe8845c8c8cb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":35,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8d3f0517e5a1cef8efb4bd60354c75126425de8e234cbdae31e5fe8845c8c8cb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7abec53330b418bd3c9b5bd5b7aef65f504cfb943f1889b70ad628a1f18ea793$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":36,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7abec53330b418bd3c9b5bd5b7aef65f504cfb943f1889b70ad628a1f18ea793$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dad37deffcf60f0711dc5ab60268af6918484dc7763f19488e1c2a18bf4434ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":37,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dad37deffcf60f0711dc5ab60268af6918484dc7763f19488e1c2a18bf4434ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$857ecda691916c334a2cce15fd8868e4c999f5fd429f00fab62e822a4a1bb792$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":38,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$857ecda691916c334a2cce15fd8868e4c999f5fd429f00fab62e822a4a1bb792$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$358d8d821dd4b7853f7ecdfdb7fd79d41820dae3097477c7d3213aa08a8f3148$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":39,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$358d8d821dd4b7853f7ecdfdb7fd79d41820dae3097477c7d3213aa08a8f3148$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fdb5ada9011bd5207827450daa607b63fd3ab41a6b2636f15956cfb0605af5df$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":40,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fdb5ada9011bd5207827450daa607b63fd3ab41a6b2636f15956cfb0605af5df$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$98c32e6863c160f58597feb574a4184f1cba6476a65cce073397b6a7c076c177$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":41,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$98c32e6863c160f58597feb574a4184f1cba6476a65cce073397b6a7c076c177$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f930fd5a60efc3366232e775d453f8de7aa4b3adc6aa17a103e9421bb9dd92b1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":42,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f930fd5a60efc3366232e775d453f8de7aa4b3adc6aa17a103e9421bb9dd92b1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a818d64a458d15810e81ab25af929030f1554dcf91c232c3e1963c17e1347262$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":43,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a818d64a458d15810e81ab25af929030f1554dcf91c232c3e1963c17e1347262$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$520ce79692fce001aaca968b93b713350c2e7c0ee8341871d0e0a4aa087ea97e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":44,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$520ce79692fce001aaca968b93b713350c2e7c0ee8341871d0e0a4aa087ea97e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a36846da5420674abccb9072719621c3eb2370803440bc6d9dd5308488394dc9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":45,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a36846da5420674abccb9072719621c3eb2370803440bc6d9dd5308488394dc9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dfcc919866098507bf770d44e4beaf14d717f6e8a96a04aa628fba5530b716e3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":46,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dfcc919866098507bf770d44e4beaf14d717f6e8a96a04aa628fba5530b716e3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$974919cd750ac8a277bc45597837a2ebad70cb47826bed6e8e59bcbd234e6542$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":47,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$974919cd750ac8a277bc45597837a2ebad70cb47826bed6e8e59bcbd234e6542$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$744692ea61de0d3fee3878d86119dc6a4225b7bd9f20b3a0517f87a45603c6c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":48,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$744692ea61de0d3fee3878d86119dc6a4225b7bd9f20b3a0517f87a45603c6c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4d7094d4259fa78cad7257df1bd80fc41a785fc51e45cd9dca229826453bcac6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":49,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4d7094d4259fa78cad7257df1bd80fc41a785fc51e45cd9dca229826453bcac6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c4bc12f5b71efe24aa76b4094e561e31c8591b4e32c0952fa16919141d8899bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":50,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c4bc12f5b71efe24aa76b4094e561e31c8591b4e32c0952fa16919141d8899bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8a49ca35c288901aace7bdeb22840ec88270d9a206c6fd5278c2ff99c869c13d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":51,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8a49ca35c288901aace7bdeb22840ec88270d9a206c6fd5278c2ff99c869c13d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b6a9a8ab70b5168ca5c319188e06d7cf88d5344c140001027a15e8ad517c8cfc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":52,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b6a9a8ab70b5168ca5c319188e06d7cf88d5344c140001027a15e8ad517c8cfc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:a790a20b-10af-582d-8473-08d7036360ae","source":"gsat-112"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$19c69eace73c4d524d011e283e3f4fb4cb357e19333e18dd61b635e0b54cf659$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 學測英文$r$, $r${"paperNumber":53,"source":"gsat-112"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$19c69eace73c4d524d011e283e3f4fb4cb357e19333e18dd61b635e0b54cf659$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub, 1 bank, 53 questions, 53 memberships, 53 sources for this paper.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$a790a20b-10af-582d-8473-08d7036360ae$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:a790a20b-10af-582d-8473-08d7036360ae$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$1ff2c994-6752-57e6-8132-50be851367ab$r$::uuid) AS memberships;
