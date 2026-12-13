-- SCORE RANGES (級距）: NO 級距/級分 conversion table exists in any of the supplied PDFs for this year (paper + key + scoring guide all checked); none is stored and none is invented. Wei will provide 級距 details separately.
-- 111 學年度學科能力測驗 英文考科（111 學測英文）：
-- 53 questions (single 46, multiple 1, fill 3, translation 2, essay 1),
-- auto-scored target_score 72 (translation 8 pts judged separately by AI on meaning; essay 20 pts NOT scored — rubric shown for self-review).
-- Source: Wei's files 111-5877adb4.pdf (paper), 111-e3c22802.pdf (MC key), 111.pdf (non-MC scoring guide).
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
-- FLAG: The four options in the paper are pictures, not text; the option strings above are descriptions of the pictures. The original picture files are saved in ~/workspace/gsat-import/images/ as gsat-111-q35-a.jpg to gsat-111-q35-d.jpg.
-- FLAG: The two stories are printed side by side in two columns in the paper; they are transcribed here in reading order (Yusra Mardini first, then Popole Misenga).
-- FLAG: The two stories are printed side by side in two columns in the paper; they are transcribed here in reading order (Yusra Mardini first, then Popole Misenga).
-- FLAG: The scoring guide prints the reference answer as “asylum/Asylum.”; both capitalizations are listed as accepted.
-- FLAG: The essay is labelled 二、英文作文 in the paper, not a numbered question; paperNumber 3 is a placeholder for ordering.
-- FLAG: The two essay pictures were extracted from the paper PDF and saved in ~/workspace/gsat-import/images/ as gsat-111-essay-a.jpg (picture A, playground) and gsat-111-essay-b.jpg (picture B, tree-lined park).

-- Dedicated question bank for the hub (inserted BEFORE the hub).
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$111 學測英文 專屬題庫$r$, $r$111 學年度學科能力測驗英文考科：官方歷屆試題（選擇題 62 分、混合題 10 分、非選擇題 28 分）。$r$, $r$英文$r$, $r$0$r$, $r$senior$r$, $r$exam:c08c7552-dc95-54e3-9987-f4a968bfc3df$r$, $r$exam$r$, $r${"examHubId":"c08c7552-dc95-54e3-9987-f4a968bfc3df","kind":"gsat","year":111}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:c08c7552-dc95-54e3-9987-f4a968bfc3df$r$);

-- Exam hub (published, any school, not grade-scoped, GSAT).
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$c08c7552-dc95-54e3-9987-f4a968bfc3df$r$::uuid, $r$111 學測英文$r$, $r$senior$r$, $r$$r$, 0, $r$學測$r$, 72, NULL, NULL, $r$published$r$, $r$111 學測英文：53 題（單選 46、多選 1、填空 3、翻譯 2、作文 1），限時 100 分鐘，自動計分滿分 72 分，翻譯每題另計 4 分，作文 20 分不計分，請對照評分原則自評。答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel":"senior","schoolName":"","grade":0,"subject":"英文","examNumber":"學測","kind":"gsat","year":111,"chapters":[],"units":[],"vocabularyRange":[],"questionTypes":["essay","fill","multiple","single","translation"],"difficulty":"normal","timeLimitSeconds":6000}$r$::jsonb, $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$c08c7552-dc95-54e3-9987-f4a968bfc3df$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$When Jeffery doesn’t feel like cooking, he often orders pizza online and has it ______ to his house.$r$, $r$["advanced","delivered","offered","stretched"]$r$::jsonb, $r$["delivered"]$r$::jsonb, $r$正確答案：(B)delivered。$r$, $r${"paperNumber":1,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$908029917f68c33192364f9891a08caa81c2cba195aae0f01f47031186d78c2a$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$908029917f68c33192364f9891a08caa81c2cba195aae0f01f47031186d78c2a$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Jane is the best ______ I have ever had. I cannot imagine running my office without her help.$r$, $r$["assistant","influence","contribution","politician"]$r$::jsonb, $r$["assistant"]$r$::jsonb, $r$正確答案：(A)assistant。$r$, $r${"paperNumber":2,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$cdfb68ee8d374f8d2bb745fb77df21088d5e4130aa5dac5d6c167cd8e3b871d2$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cdfb68ee8d374f8d2bb745fb77df21088d5e4130aa5dac5d6c167cd8e3b871d2$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The temple celebrated Mazu Festival by hosting ten days of lion dances, Taiwanese operas, and traditional hand ______ shows.$r$, $r$["chat","quiz","puppet","variety"]$r$::jsonb, $r$["puppet"]$r$::jsonb, $r$正確答案：(C)puppet。$r$, $r${"paperNumber":3,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$affe8e48b85497cf5127a836ef35e031be92d2abb3c50f845045812938db43e2$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$affe8e48b85497cf5127a836ef35e031be92d2abb3c50f845045812938db43e2$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The new vaccine was banned by the Food and Drug Administration due to its ______ fatal side effects.$r$, $r$["potentially","delicately","ambiguously","optionally"]$r$::jsonb, $r$["potentially"]$r$::jsonb, $r$正確答案：(A)potentially。$r$, $r${"paperNumber":4,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$7e1ff370e540c9b7e9590a6d8df5885f6777613485b5833e7700333fc0650931$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e1ff370e540c9b7e9590a6d8df5885f6777613485b5833e7700333fc0650931$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$______ the photos with dates and keywords help you sort them easily in your file.$r$, $r$["Tagging","Flocking","Rolling","Snapping"]$r$::jsonb, $r$["Tagging"]$r$::jsonb, $r$正確答案：(A)Tagging。$r$, $r${"paperNumber":5,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$fb4ba76c3d1a5260988ddb49fa8b02644c1b81d7b912bb0e4a103423a401ecdb$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fb4ba76c3d1a5260988ddb49fa8b02644c1b81d7b912bb0e4a103423a401ecdb$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$An ______ person is usually pleasant and easy to get along with, but don’t expect that he or she will always say “yes” to everything.$r$, $r$["enormous","intimate","agreeable","ultimate"]$r$::jsonb, $r$["agreeable"]$r$::jsonb, $r$正確答案：(C)agreeable。$r$, $r${"paperNumber":6,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$1be0ec49d1cd35153e8fd89a49aed2daf80ca96a569d073b928bad86554b3080$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1be0ec49d1cd35153e8fd89a49aed2daf80ca96a569d073b928bad86554b3080$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Hidden deep in a small alley among various tiny shops, the entrance of the Michelin star restaurant is barely ______ to passersby.$r$, $r$["identical","visible","available","remarkable"]$r$::jsonb, $r$["visible"]$r$::jsonb, $r$正確答案：(B)visible。$r$, $r${"paperNumber":7,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$0b974580a77633a605eecafc42749a723c1db6f96a4748f5f3669127adeeb034$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b974580a77633a605eecafc42749a723c1db6f96a4748f5f3669127adeeb034$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The original budget for my round-island trip was NT$5,000, but the ______ cost is likely to be 50 percent higher.$r$, $r$["moderate","absolute","promising","eventual"]$r$::jsonb, $r$["eventual"]$r$::jsonb, $r$正確答案：(D)eventual。$r$, $r${"paperNumber":8,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$2175985994a1cd264b8691bfc6cefff1f8c7d4d1f7151db6ed6ad35fd5b6e087$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2175985994a1cd264b8691bfc6cefff1f8c7d4d1f7151db6ed6ad35fd5b6e087$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$After watching a TV program on natural history, Adam decided to go on a ______ for dinosaur fossils in South Dakota.$r$, $r$["trial","route","strike","quest"]$r$::jsonb, $r$["quest"]$r$::jsonb, $r$正確答案：(D)quest。$r$, $r${"paperNumber":9,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$1e5dece5fc04a9bff52a5f386d6de2ebf8182b064a0a7a9ad1122312b993004a$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1e5dece5fc04a9bff52a5f386d6de2ebf8182b064a0a7a9ad1122312b993004a$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$With pink cherry blossoms blooming everywhere, the valley ______ like a young bride under the bright spring sunshine.$r$, $r$["bounces","blushes","polishes","transfers"]$r$::jsonb, $r$["blushes"]$r$::jsonb, $r$正確答案：(B)blushes。$r$, $r${"paperNumber":10,"paper":"111 學測英文","source":"gsat-111","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$b1e727e869673723a18d83bae614ee6a06dbc8f2f0104ab0e758855d3e87a716$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b1e727e869673723a18d83bae614ee6a06dbc8f2f0104ab0e758855d3e87a716$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A book town is a rural town in which second-hand and antiquarian bookshops are concentrated. The concept was 11 by Richard Booth, who opened the first second-hand bookshop in Hay-on-Wye, UK in 1961. Following him, many local people opened their own bookshops, and the small town soon became a model of sustainable rural development and tourism. Since the 1970s, book towns like Hay-on-Wye 12 up all over the world.

Although all book towns have a great number of bookshops, that’s where the similarities 13. Each of these towns shows unique features of its own. Some have many small private shops, while others have organizations steered by volunteers. Some even run regular activities to attract visitors. For example, an annual book festival is held in Hay-on-Wye. Clunes, in Australia, holds a monthly book talk that hosts authors to discuss their latest 14.

As digital reading is changing our traditional way of reading, book towns like Hay-on-Wye are particularly important to 15. The feel of a book, the smell, the weight, and the knowledge that a particular book might be more than a hundred years old—all these highlight the importance of preserving the physical book as a complement to technology.

The concept was 11 by Richard Booth, who opened the first second-hand bookshop in Hay-on-Wye, UK in 1961.$r$, $r$["initiated","represented","acknowledged","manipulated"]$r$::jsonb, $r$["initiated"]$r$::jsonb, $r$正確答案：(A)initiated。$r$, $r${"paperNumber":11,"paper":"111 學測英文","source":"gsat-111","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$46e7b89bf6dd46ef7f40dea31eccb71f432243c2584dcac896deb2665ac9028d$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$46e7b89bf6dd46ef7f40dea31eccb71f432243c2584dcac896deb2665ac9028d$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A book town is a rural town in which second-hand and antiquarian bookshops are concentrated. The concept was 11 by Richard Booth, who opened the first second-hand bookshop in Hay-on-Wye, UK in 1961. Following him, many local people opened their own bookshops, and the small town soon became a model of sustainable rural development and tourism. Since the 1970s, book towns like Hay-on-Wye 12 up all over the world.

Although all book towns have a great number of bookshops, that’s where the similarities 13. Each of these towns shows unique features of its own. Some have many small private shops, while others have organizations steered by volunteers. Some even run regular activities to attract visitors. For example, an annual book festival is held in Hay-on-Wye. Clunes, in Australia, holds a monthly book talk that hosts authors to discuss their latest 14.

As digital reading is changing our traditional way of reading, book towns like Hay-on-Wye are particularly important to 15. The feel of a book, the smell, the weight, and the knowledge that a particular book might be more than a hundred years old—all these highlight the importance of preserving the physical book as a complement to technology.

Since the 1970s, book towns like Hay-on-Wye 12 up all over the world.$r$, $r$["spring","sprang","had sprung","have been springing"]$r$::jsonb, $r$["have been springing"]$r$::jsonb, $r$正確答案：(D)have been springing。$r$, $r${"paperNumber":12,"paper":"111 學測英文","source":"gsat-111","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$6aaa02b85da83d0e30c017e3d73b961b1d8f7638e87800608f7193fca559da07$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6aaa02b85da83d0e30c017e3d73b961b1d8f7638e87800608f7193fca559da07$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A book town is a rural town in which second-hand and antiquarian bookshops are concentrated. The concept was 11 by Richard Booth, who opened the first second-hand bookshop in Hay-on-Wye, UK in 1961. Following him, many local people opened their own bookshops, and the small town soon became a model of sustainable rural development and tourism. Since the 1970s, book towns like Hay-on-Wye 12 up all over the world.

Although all book towns have a great number of bookshops, that’s where the similarities 13. Each of these towns shows unique features of its own. Some have many small private shops, while others have organizations steered by volunteers. Some even run regular activities to attract visitors. For example, an annual book festival is held in Hay-on-Wye. Clunes, in Australia, holds a monthly book talk that hosts authors to discuss their latest 14.

As digital reading is changing our traditional way of reading, book towns like Hay-on-Wye are particularly important to 15. The feel of a book, the smell, the weight, and the knowledge that a particular book might be more than a hundred years old—all these highlight the importance of preserving the physical book as a complement to technology.

Although all book towns have a great number of bookshops, that’s where the similarities 13.$r$, $r$["form","count","end","matter"]$r$::jsonb, $r$["end"]$r$::jsonb, $r$正確答案：(C)end。$r$, $r${"paperNumber":13,"paper":"111 學測英文","source":"gsat-111","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$befa67ed42f0ad41f8a3bae0eac46ce2d56124d53aa530d2d16765a93f594224$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$befa67ed42f0ad41f8a3bae0eac46ce2d56124d53aa530d2d16765a93f594224$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A book town is a rural town in which second-hand and antiquarian bookshops are concentrated. The concept was 11 by Richard Booth, who opened the first second-hand bookshop in Hay-on-Wye, UK in 1961. Following him, many local people opened their own bookshops, and the small town soon became a model of sustainable rural development and tourism. Since the 1970s, book towns like Hay-on-Wye 12 up all over the world.

Although all book towns have a great number of bookshops, that’s where the similarities 13. Each of these towns shows unique features of its own. Some have many small private shops, while others have organizations steered by volunteers. Some even run regular activities to attract visitors. For example, an annual book festival is held in Hay-on-Wye. Clunes, in Australia, holds a monthly book talk that hosts authors to discuss their latest 14.

As digital reading is changing our traditional way of reading, book towns like Hay-on-Wye are particularly important to 15. The feel of a book, the smell, the weight, and the knowledge that a particular book might be more than a hundred years old—all these highlight the importance of preserving the physical book as a complement to technology.

Clunes, in Australia, holds a monthly book talk that hosts authors to discuss their latest 14.$r$, $r$["trends","releases","agendas","announcements"]$r$::jsonb, $r$["releases"]$r$::jsonb, $r$正確答案：(B)releases。$r$, $r${"paperNumber":14,"paper":"111 學測英文","source":"gsat-111","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$c9a30ac4462f3e2eabdbc891c3b4ee555f6e5ad5c03b5f1cdf13279f593c4ca0$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c9a30ac4462f3e2eabdbc891c3b4ee555f6e5ad5c03b5f1cdf13279f593c4ca0$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A book town is a rural town in which second-hand and antiquarian bookshops are concentrated. The concept was 11 by Richard Booth, who opened the first second-hand bookshop in Hay-on-Wye, UK in 1961. Following him, many local people opened their own bookshops, and the small town soon became a model of sustainable rural development and tourism. Since the 1970s, book towns like Hay-on-Wye 12 up all over the world.

Although all book towns have a great number of bookshops, that’s where the similarities 13. Each of these towns shows unique features of its own. Some have many small private shops, while others have organizations steered by volunteers. Some even run regular activities to attract visitors. For example, an annual book festival is held in Hay-on-Wye. Clunes, in Australia, holds a monthly book talk that hosts authors to discuss their latest 14.

As digital reading is changing our traditional way of reading, book towns like Hay-on-Wye are particularly important to 15. The feel of a book, the smell, the weight, and the knowledge that a particular book might be more than a hundred years old—all these highlight the importance of preserving the physical book as a complement to technology.

As digital reading is changing our traditional way of reading, book towns like Hay-on-Wye are particularly important to 15.$r$, $r$["get their worldwide fame","conform to the new mode","make their visitors satisfied","keep the printed word alive"]$r$::jsonb, $r$["keep the printed word alive"]$r$::jsonb, $r$正確答案：(D)keep the printed word alive。$r$, $r${"paperNumber":15,"paper":"111 學測英文","source":"gsat-111","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$8f485b61d2e0bda52e6bec940a4c5af4b1f75a299666d628845a21f53d6f2797$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8f485b61d2e0bda52e6bec940a4c5af4b1f75a299666d628845a21f53d6f2797$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Airline passengers may have noticed that all plane windows have rounded edges, instead of the hard corners commonly found in our house. The round windows are indeed pleasant to the eye, but they actually were designed for reasons 16 aesthetics.

In the early days of aviation, plane windows 17 square in shape. Then as commercial air travel became popular in the 1950s and airplanes began flying higher and faster, three planes mysteriously broke apart in midair. The cause? Square windows. Scientists found that sharp corners are natural weak spots where stress concentrates. The problem is 18 when airplanes fly at higher altitudes, where the difference between the inside and outside pressure increases, causing added stress. When subjected to repeated pressurization high in the sky, the four corners on a square window may 19.

Curved windows, on the other hand, distribute stress around more evenly, reducing the likelihood of cracks or breaks. Circular shapes are also stronger and resist deformation, and therefore can 20 extreme differences in pressure inside and outside of an aircraft.

Thus, round windows are a major safety innovation that keeps planes from disintegrating mid-flight. They are also used on ships and spacecraft for their greater structural integrity.

The round windows are indeed pleasant to the eye, but they actually were designed for reasons 16 aesthetics.$r$, $r$["contrary to","except for","more of","other than"]$r$::jsonb, $r$["other than"]$r$::jsonb, $r$正確答案：(D)other than。$r$, $r${"paperNumber":16,"paper":"111 學測英文","source":"gsat-111","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$0355f6ed0fa9937986cef45262ec2644d770a1d50f16eba98182cbe11bfc1d44$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0355f6ed0fa9937986cef45262ec2644d770a1d50f16eba98182cbe11bfc1d44$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Airline passengers may have noticed that all plane windows have rounded edges, instead of the hard corners commonly found in our house. The round windows are indeed pleasant to the eye, but they actually were designed for reasons 16 aesthetics.

In the early days of aviation, plane windows 17 square in shape. Then as commercial air travel became popular in the 1950s and airplanes began flying higher and faster, three planes mysteriously broke apart in midair. The cause? Square windows. Scientists found that sharp corners are natural weak spots where stress concentrates. The problem is 18 when airplanes fly at higher altitudes, where the difference between the inside and outside pressure increases, causing added stress. When subjected to repeated pressurization high in the sky, the four corners on a square window may 19.

Curved windows, on the other hand, distribute stress around more evenly, reducing the likelihood of cracks or breaks. Circular shapes are also stronger and resist deformation, and therefore can 20 extreme differences in pressure inside and outside of an aircraft.

Thus, round windows are a major safety innovation that keeps planes from disintegrating mid-flight. They are also used on ships and spacecraft for their greater structural integrity.

In the early days of aviation, plane windows 17 square in shape.$r$, $r$["used to be","were to be","would have been","must have been"]$r$::jsonb, $r$["used to be"]$r$::jsonb, $r$正確答案：(A)used to be。$r$, $r${"paperNumber":17,"paper":"111 學測英文","source":"gsat-111","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$febf6cba9464cbedbee321d922bdbf953bd8d68c971d1ae97c0714332f7453b8$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$febf6cba9464cbedbee321d922bdbf953bd8d68c971d1ae97c0714332f7453b8$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Airline passengers may have noticed that all plane windows have rounded edges, instead of the hard corners commonly found in our house. The round windows are indeed pleasant to the eye, but they actually were designed for reasons 16 aesthetics.

In the early days of aviation, plane windows 17 square in shape. Then as commercial air travel became popular in the 1950s and airplanes began flying higher and faster, three planes mysteriously broke apart in midair. The cause? Square windows. Scientists found that sharp corners are natural weak spots where stress concentrates. The problem is 18 when airplanes fly at higher altitudes, where the difference between the inside and outside pressure increases, causing added stress. When subjected to repeated pressurization high in the sky, the four corners on a square window may 19.

Curved windows, on the other hand, distribute stress around more evenly, reducing the likelihood of cracks or breaks. Circular shapes are also stronger and resist deformation, and therefore can 20 extreme differences in pressure inside and outside of an aircraft.

Thus, round windows are a major safety innovation that keeps planes from disintegrating mid-flight. They are also used on ships and spacecraft for their greater structural integrity.

The problem is 18 when airplanes fly at higher altitudes, where the difference between the inside and outside pressure increases, causing added stress.$r$, $r$["disguised","understood","confronted","intensified"]$r$::jsonb, $r$["intensified"]$r$::jsonb, $r$正確答案：(D)intensified。$r$, $r${"paperNumber":18,"paper":"111 學測英文","source":"gsat-111","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$ee63940a7524ab30bda8b9b549ad4b0581bca77dcc21e3514901846f537d8da3$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ee63940a7524ab30bda8b9b549ad4b0581bca77dcc21e3514901846f537d8da3$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Airline passengers may have noticed that all plane windows have rounded edges, instead of the hard corners commonly found in our house. The round windows are indeed pleasant to the eye, but they actually were designed for reasons 16 aesthetics.

In the early days of aviation, plane windows 17 square in shape. Then as commercial air travel became popular in the 1950s and airplanes began flying higher and faster, three planes mysteriously broke apart in midair. The cause? Square windows. Scientists found that sharp corners are natural weak spots where stress concentrates. The problem is 18 when airplanes fly at higher altitudes, where the difference between the inside and outside pressure increases, causing added stress. When subjected to repeated pressurization high in the sky, the four corners on a square window may 19.

Curved windows, on the other hand, distribute stress around more evenly, reducing the likelihood of cracks or breaks. Circular shapes are also stronger and resist deformation, and therefore can 20 extreme differences in pressure inside and outside of an aircraft.

Thus, round windows are a major safety innovation that keeps planes from disintegrating mid-flight. They are also used on ships and spacecraft for their greater structural integrity.

When subjected to repeated pressurization high in the sky, the four corners on a square window may 19.$r$, $r$["cause conflict","rebuild strength","spell disaster","endure shock"]$r$::jsonb, $r$["spell disaster"]$r$::jsonb, $r$正確答案：(C)spell disaster。$r$, $r${"paperNumber":19,"paper":"111 學測英文","source":"gsat-111","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$36115896f3c605e6e0fbedf243e38003d1b3a6136038caa78783f55d4dcf47e4$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$36115896f3c605e6e0fbedf243e38003d1b3a6136038caa78783f55d4dcf47e4$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Airline passengers may have noticed that all plane windows have rounded edges, instead of the hard corners commonly found in our house. The round windows are indeed pleasant to the eye, but they actually were designed for reasons 16 aesthetics.

In the early days of aviation, plane windows 17 square in shape. Then as commercial air travel became popular in the 1950s and airplanes began flying higher and faster, three planes mysteriously broke apart in midair. The cause? Square windows. Scientists found that sharp corners are natural weak spots where stress concentrates. The problem is 18 when airplanes fly at higher altitudes, where the difference between the inside and outside pressure increases, causing added stress. When subjected to repeated pressurization high in the sky, the four corners on a square window may 19.

Curved windows, on the other hand, distribute stress around more evenly, reducing the likelihood of cracks or breaks. Circular shapes are also stronger and resist deformation, and therefore can 20 extreme differences in pressure inside and outside of an aircraft.

Thus, round windows are a major safety innovation that keeps planes from disintegrating mid-flight. They are also used on ships and spacecraft for their greater structural integrity.

Circular shapes are also stronger and resist deformation, and therefore can 20 extreme differences in pressure inside and outside of an aircraft.$r$, $r$["tolerate","improve","justify","obtain"]$r$::jsonb, $r$["tolerate"]$r$::jsonb, $r$正確答案：(A)tolerate。$r$, $r${"paperNumber":20,"paper":"111 學測英文","source":"gsat-111","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$dd0292ba874cd35c0c9cea5346e00990bb4666488c54b6041fd4d65bdf9fd4a2$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dd0292ba874cd35c0c9cea5346e00990bb4666488c54b6041fd4d65bdf9fd4a2$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["risky"]$r$::jsonb, $r$正確答案：(C)risky。$r$, $r${"paperNumber":21,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$a9be927daa486e6ced7e3a200f6e9f81a53284ca378ec9ea5223a9ee485bfc5a$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a9be927daa486e6ced7e3a200f6e9f81a53284ca378ec9ea5223a9ee485bfc5a$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

Stunt work emerged out of 22 over time.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["necessity"]$r$::jsonb, $r$正確答案：(I)necessity。$r$, $r${"paperNumber":22,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$154b27da9d6553af42a1c77309b23bc456578d602897344690266024e237e88a$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$154b27da9d6553af42a1c77309b23bc456578d602897344690266024e237e88a$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

There were, however, no 23 crew members to perform impressive stunts at that time.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["professional"]$r$::jsonb, $r$正確答案：(F)professional。$r$, $r${"paperNumber":23,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$8bc06b399d6092d3a44b38562eed6458450900ea2f0b047a3ddd333d0195fb18$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8bc06b399d6092d3a44b38562eed6458450900ea2f0b047a3ddd333d0195fb18$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["tried out"]$r$::jsonb, $r$正確答案：(H)tried out。$r$, $r${"paperNumber":24,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$a649c7c00b4de8d0990645475f55606f5673a5c069ff32544f34bc724f8a400d$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a649c7c00b4de8d0990645475f55606f5673a5c069ff32544f34bc724f8a400d$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["cost"]$r$::jsonb, $r$正確答案：(D)cost。$r$, $r${"paperNumber":25,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$eb6098323f335e78c7c1c3fccd0931f7230017063ea04b785c0d935aaba3db11$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eb6098323f335e78c7c1c3fccd0931f7230017063ea04b785c0d935aaba3db11$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["called for"]$r$::jsonb, $r$正確答案：(G)called for。$r$, $r${"paperNumber":26,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$1823b1b7befb5e930a2ba8dcf857b569b3e6005efd61fe70ab79c7d477fbadac$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1823b1b7befb5e930a2ba8dcf857b569b3e6005efd61fe70ab79c7d477fbadac$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["career"]$r$::jsonb, $r$正確答案：(J)career。$r$, $r${"paperNumber":27,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$2700a23496b50c8018629e273dc239c41e08d877c58a55956e16dc54739baeab$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2700a23496b50c8018629e273dc239c41e08d877c58a55956e16dc54739baeab$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["witnessed"]$r$::jsonb, $r$正確答案：(E)witnessed。$r$, $r${"paperNumber":28,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$1ec49132cc764b10c77ed8bae44995ae186a87d26a028822e7882ff9dfafada2$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1ec49132cc764b10c77ed8bae44995ae186a87d26a028822e7882ff9dfafada2$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["possible"]$r$::jsonb, $r$正確答案：(A)possible。$r$, $r${"paperNumber":29,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$703cace7d2d1ab00a4f4d220da69c0d1ca8ff8d3b52e9dcb57ca24d89071fa5e$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$703cace7d2d1ab00a4f4d220da69c0d1ca8ff8d3b52e9dcb57ca24d89071fa5e$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A stunt person is a man or a woman who performs dangerous acts, usually in the television or movie industry. In this line of work, the person is paid to do daring actions that are deemed too 21 for the regular actor to perform, including jumping from heights, crashing cars, or fighting with weapons.

Stunt work emerged out of 22 over time. In the early days of the film industry, actors themselves shot acrobatic acts and dangerous scenes, until they began to get injured. There were, however, no 23 crew members to perform impressive stunts at that time. If something dangerous needed to be done for a scene, the producers would hire anyone crazy or desperate enough to do it. These people were not trained to perform stunts, so they often 24 things for the first time during the actual shooting. They had to learn from their own mistakes, which 25 some their lives, and almost all suffered light or severe injuries.

Beginning around 1910, audiences developed a taste for serial action movies, which 26 the use of dedicated stunt people to perform in dangerous scenes. Such demand increased with the rise of western movies, and many cowboys with masterful skills on horseback found a new 27 as a stunt person. Tom Mix and Yakima Canutt were among the most famous. The 1960s and’70s 28 the development of most modern stunt technology, like air rams and bullet squibs. That technology has continued to evolve into the present.

Today, CGI (computer generated imagery) is widely used in filmmaking, and it is now 29 to create very lifelike scenes without using real stunt people. However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt. So the stunt industry is probably in no immediate danger of dying off.

However, CGI has difficulties of its own, and there will always be a demand for the realism and thrilling 30 of an actual stunt.$r$, $r$["possible","sensation","risky","cost","witnessed","professional","called for","tried out","necessity","career"]$r$::jsonb, $r$["sensation"]$r$::jsonb, $r$正確答案：(B)sensation。$r$, $r${"paperNumber":30,"paper":"111 學測英文","source":"gsat-111","group":"21-30","section":"文意選填"}$r$::jsonb, $r$6bb51bdacc5a9333b9cee8a5cefdff90cd47acd222d1130437171ead0e8fc580$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6bb51bdacc5a9333b9cee8a5cefdff90cd47acd222d1130437171ead0e8fc580$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Obon, or the Bon Festival, is a Japanese holiday that honors the spirits of the dead. 31 The festival usually lasts for four to five days in August. During this period, many people travel back to their hometowns and spend time with loved ones, both past and present.

Though not a national holiday, Obon is surely one of the most traditional events of the year. Celebration often begins with mukaebi (welcoming fire), during which people make a small bonfire in front of their house to guide spirits upon their return back home. 32 Food offerings are presented at house altars and temples. Some regions prepare horses made of cucumbers and cows made of eggplants, hoping that the spirits will come back to Earth quickly, on a horse, and leave slowly, riding the cow.

33 Paper lanterns and offerings are sent floating down rivers to accompany the ancestors back to their resting place. Many areas will also organize bon-odori dances. The style of the dances varies from region to region but is normally based on the rhythms of taiko drums. Performers usually play on a tall stage with lanterns and banners strung all around. Participants, often dressed in light cotton kimonos, are encouraged to dance to the music around the stage. 34 Originally dedicated to the deceased, the dances have now become a symbol of the summer festival themselves.

Obon, or the Bon Festival, is a Japanese holiday that honors the spirits of the dead. [31] The festival usually lasts for four to five days in August.$r$, $r$["Some people also visit the cemetery to clean up the family graves and pray for their ancestors.","Such festive activities are usually held in parks, temples, and other public places around Japan.","Obon concludes with another bonfire, okuribi, lighting up the sky to see the ancestors’ spirits off.","Originating from the Chinese Ghost Festival, this annual event has evolved into a time of family reunion."]$r$::jsonb, $r$["Originating from the Chinese Ghost Festival, this annual event has evolved into a time of family reunion."]$r$::jsonb, $r$正確答案：(D)Originating from the Chinese Ghost Festival, this annual event has evolved into a time of family reunion。$r$, $r${"paperNumber":31,"paper":"111 學測英文","source":"gsat-111","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$4cd038af6a414aaf23b573bde3015ee094f64036cac65427d7d2d3e760c86c4b$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4cd038af6a414aaf23b573bde3015ee094f64036cac65427d7d2d3e760c86c4b$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Obon, or the Bon Festival, is a Japanese holiday that honors the spirits of the dead. 31 The festival usually lasts for four to five days in August. During this period, many people travel back to their hometowns and spend time with loved ones, both past and present.

Though not a national holiday, Obon is surely one of the most traditional events of the year. Celebration often begins with mukaebi (welcoming fire), during which people make a small bonfire in front of their house to guide spirits upon their return back home. 32 Food offerings are presented at house altars and temples. Some regions prepare horses made of cucumbers and cows made of eggplants, hoping that the spirits will come back to Earth quickly, on a horse, and leave slowly, riding the cow.

33 Paper lanterns and offerings are sent floating down rivers to accompany the ancestors back to their resting place. Many areas will also organize bon-odori dances. The style of the dances varies from region to region but is normally based on the rhythms of taiko drums. Performers usually play on a tall stage with lanterns and banners strung all around. Participants, often dressed in light cotton kimonos, are encouraged to dance to the music around the stage. 34 Originally dedicated to the deceased, the dances have now become a symbol of the summer festival themselves.

Celebration often begins with mukaebi (welcoming fire), during which people make a small bonfire in front of their house to guide spirits upon their return back home. [32] Food offerings are presented at house altars and temples.$r$, $r$["Some people also visit the cemetery to clean up the family graves and pray for their ancestors.","Such festive activities are usually held in parks, temples, and other public places around Japan.","Obon concludes with another bonfire, okuribi, lighting up the sky to see the ancestors’ spirits off.","Originating from the Chinese Ghost Festival, this annual event has evolved into a time of family reunion."]$r$::jsonb, $r$["Some people also visit the cemetery to clean up the family graves and pray for their ancestors."]$r$::jsonb, $r$正確答案：(A)Some people also visit the cemetery to clean up the family graves and pray for their ancestors。$r$, $r${"paperNumber":32,"paper":"111 學測英文","source":"gsat-111","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$2b9e7fe08b51760232fb6a9a0071f4a1600b2637552c47200dbcd4804e9975b2$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2b9e7fe08b51760232fb6a9a0071f4a1600b2637552c47200dbcd4804e9975b2$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Obon, or the Bon Festival, is a Japanese holiday that honors the spirits of the dead. 31 The festival usually lasts for four to five days in August. During this period, many people travel back to their hometowns and spend time with loved ones, both past and present.

Though not a national holiday, Obon is surely one of the most traditional events of the year. Celebration often begins with mukaebi (welcoming fire), during which people make a small bonfire in front of their house to guide spirits upon their return back home. 32 Food offerings are presented at house altars and temples. Some regions prepare horses made of cucumbers and cows made of eggplants, hoping that the spirits will come back to Earth quickly, on a horse, and leave slowly, riding the cow.

33 Paper lanterns and offerings are sent floating down rivers to accompany the ancestors back to their resting place. Many areas will also organize bon-odori dances. The style of the dances varies from region to region but is normally based on the rhythms of taiko drums. Performers usually play on a tall stage with lanterns and banners strung all around. Participants, often dressed in light cotton kimonos, are encouraged to dance to the music around the stage. 34 Originally dedicated to the deceased, the dances have now become a symbol of the summer festival themselves.

[33] Paper lanterns and offerings are sent floating down rivers to accompany the ancestors back to their resting place.$r$, $r$["Some people also visit the cemetery to clean up the family graves and pray for their ancestors.","Such festive activities are usually held in parks, temples, and other public places around Japan.","Obon concludes with another bonfire, okuribi, lighting up the sky to see the ancestors’ spirits off.","Originating from the Chinese Ghost Festival, this annual event has evolved into a time of family reunion."]$r$::jsonb, $r$["Obon concludes with another bonfire, okuribi, lighting up the sky to see the ancestors’ spirits off."]$r$::jsonb, $r$正確答案：(C)Obon concludes with another bonfire, okuribi, lighting up the sky to see the ancestors’ spirits off。$r$, $r${"paperNumber":33,"paper":"111 學測英文","source":"gsat-111","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$7ba7f2c9dd42c6f46e315e2f45e511f0cac3c2f488e8338c19b9464ae1521d5f$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7ba7f2c9dd42c6f46e315e2f45e511f0cac3c2f488e8338c19b9464ae1521d5f$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Obon, or the Bon Festival, is a Japanese holiday that honors the spirits of the dead. 31 The festival usually lasts for four to five days in August. During this period, many people travel back to their hometowns and spend time with loved ones, both past and present.

Though not a national holiday, Obon is surely one of the most traditional events of the year. Celebration often begins with mukaebi (welcoming fire), during which people make a small bonfire in front of their house to guide spirits upon their return back home. 32 Food offerings are presented at house altars and temples. Some regions prepare horses made of cucumbers and cows made of eggplants, hoping that the spirits will come back to Earth quickly, on a horse, and leave slowly, riding the cow.

33 Paper lanterns and offerings are sent floating down rivers to accompany the ancestors back to their resting place. Many areas will also organize bon-odori dances. The style of the dances varies from region to region but is normally based on the rhythms of taiko drums. Performers usually play on a tall stage with lanterns and banners strung all around. Participants, often dressed in light cotton kimonos, are encouraged to dance to the music around the stage. 34 Originally dedicated to the deceased, the dances have now become a symbol of the summer festival themselves.

Participants, often dressed in light cotton kimonos, are encouraged to dance to the music around the stage. [34] Originally dedicated to the deceased, the dances have now become a symbol of the summer festival themselves.$r$, $r$["Some people also visit the cemetery to clean up the family graves and pray for their ancestors.","Such festive activities are usually held in parks, temples, and other public places around Japan.","Obon concludes with another bonfire, okuribi, lighting up the sky to see the ancestors’ spirits off.","Originating from the Chinese Ghost Festival, this annual event has evolved into a time of family reunion."]$r$::jsonb, $r$["Such festive activities are usually held in parks, temples, and other public places around Japan."]$r$::jsonb, $r$正確答案：(B)Such festive activities are usually held in parks, temples, and other public places around Japan。$r$, $r${"paperNumber":34,"paper":"111 學測英文","source":"gsat-111","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$d22e09eda24f058911470c67445f0bb1d453b462cccf79042b8f2b4d8b7f51fa$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d22e09eda24f058911470c67445f0bb1d453b462cccf79042b8f2b4d8b7f51fa$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Standing proud in the savannah with their red blankets and painted shields, the Maasai people are one of the widely known symbols of East Africa. Their unique style, as remarked by Karen Blixen, author of Out of Africa, “has grown from the inside, and is an expression of the race and its history.”

The Maasai are a semi-nomadic group in Kenya and northern Tanzania, wandering in bands and living almost entirely on the meat, blood, and milk of their herds. Over the years, the fearless tribesmen have stood strong against slavery, and resisted the urging of the Kenyan and Tanzanian governments to adopt a more modern lifestyle. In fact, they are one of the few tribes that have retained most of their traditions. Up until recently, the only way for a Maasai boy to achieve warrior status was to single-handedly kill a lion with his spear.

Maasai clothing varies with age, gender, and place. The most recognizable piece of clothing is the shúkà, a sheet of fabric worn wrapped around the body. Red is a popular color, and women generally opt for checked, striped, or patterned pieces of cloth. Young men wear black for several months after their circumcision, a ritual signifying their coming of age. A Maasai warrior is rarely seen without his spear and shield. In Blixen’s words, “their weapons and finery are as much a part of their being as are a stag’s antlers” (a male deer’s horns).

Beadwork is an important part of Maasai culture. Beaded jewelry is made by women, and is famous for its complexity. Natural materials such as clay, shells, and ivory were used before trading with the Europeans in the 19th century. They were then replaced by colorful glass beads, allowing for more detailed beadwork and color patterns. Multicolored beadwork is popular among both men and women. Each color holds a special meaning: White stands for peace, green for land and production, while red—the most favored color among the Maasai—is the symbol of unity and bravery.

Which of the following pictures best represents the image of a typical Maasai warrior?$r$, $r$["[picture] (A) A man drawing a bow and arrow","[picture] (B) A man standing with a long spear and a round painted shield, wearing a draped cloth, beaded necklaces and ankle ornaments","[picture] (C) A man standing with a tall oval shield, wearing a leopard-skin cloth","[picture] (D) A man standing with a spear and a patterned skirt-like cloth, wearing a beaded collar"]$r$::jsonb, $r$["[picture] (B) A man standing with a long spear and a round painted shield, wearing a draped cloth, beaded necklaces and ankle ornaments"]$r$::jsonb, $r$正確答案：(B)[picture] A man standing with a long spear and a round painted shield, wearing a draped cloth, beaded necklaces and ankle ornaments。$r$, $r${"paperNumber":35,"paper":"111 學測英文","source":"gsat-111","group":"35-38","section":"閱讀測驗","images":[{"src":"/gsat-111-q35-a.jpg","alt":"圖 A"},{"src":"/gsat-111-q35-b.jpg","alt":"圖 B"},{"src":"/gsat-111-q35-c.jpg","alt":"圖 C"},{"src":"/gsat-111-q35-d.jpg","alt":"圖 D"}]}$r$::jsonb, $r$5b0b93332e90a17543138ff16421d18e5dfe66e64f94e03b59bd1cd1aa9c1eb5$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5b0b93332e90a17543138ff16421d18e5dfe66e64f94e03b59bd1cd1aa9c1eb5$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Standing proud in the savannah with their red blankets and painted shields, the Maasai people are one of the widely known symbols of East Africa. Their unique style, as remarked by Karen Blixen, author of Out of Africa, “has grown from the inside, and is an expression of the race and its history.”

The Maasai are a semi-nomadic group in Kenya and northern Tanzania, wandering in bands and living almost entirely on the meat, blood, and milk of their herds. Over the years, the fearless tribesmen have stood strong against slavery, and resisted the urging of the Kenyan and Tanzanian governments to adopt a more modern lifestyle. In fact, they are one of the few tribes that have retained most of their traditions. Up until recently, the only way for a Maasai boy to achieve warrior status was to single-handedly kill a lion with his spear.

Maasai clothing varies with age, gender, and place. The most recognizable piece of clothing is the shúkà, a sheet of fabric worn wrapped around the body. Red is a popular color, and women generally opt for checked, striped, or patterned pieces of cloth. Young men wear black for several months after their circumcision, a ritual signifying their coming of age. A Maasai warrior is rarely seen without his spear and shield. In Blixen’s words, “their weapons and finery are as much a part of their being as are a stag’s antlers” (a male deer’s horns).

Beadwork is an important part of Maasai culture. Beaded jewelry is made by women, and is famous for its complexity. Natural materials such as clay, shells, and ivory were used before trading with the Europeans in the 19th century. They were then replaced by colorful glass beads, allowing for more detailed beadwork and color patterns. Multicolored beadwork is popular among both men and women. Each color holds a special meaning: White stands for peace, green for land and production, while red—the most favored color among the Maasai—is the symbol of unity and bravery.

What can we learn from the passage about the Maasai people?$r$, $r$["They have been urged by governments to leave behind their traditions.","They resist foreign influence because they were enslaved in the past.","A boy has to kill a lion by himself before becoming an adult.","A Maasai woman is usually good at beadwork and farming."]$r$::jsonb, $r$["They have been urged by governments to leave behind their traditions."]$r$::jsonb, $r$正確答案：(A)They have been urged by governments to leave behind their traditions。$r$, $r${"paperNumber":36,"paper":"111 學測英文","source":"gsat-111","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$503902b38a99f02bce0ac4652543c3d00a7963d5a448b1b5fcfa8fa2f1e9981b$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$503902b38a99f02bce0ac4652543c3d00a7963d5a448b1b5fcfa8fa2f1e9981b$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Standing proud in the savannah with their red blankets and painted shields, the Maasai people are one of the widely known symbols of East Africa. Their unique style, as remarked by Karen Blixen, author of Out of Africa, “has grown from the inside, and is an expression of the race and its history.”

The Maasai are a semi-nomadic group in Kenya and northern Tanzania, wandering in bands and living almost entirely on the meat, blood, and milk of their herds. Over the years, the fearless tribesmen have stood strong against slavery, and resisted the urging of the Kenyan and Tanzanian governments to adopt a more modern lifestyle. In fact, they are one of the few tribes that have retained most of their traditions. Up until recently, the only way for a Maasai boy to achieve warrior status was to single-handedly kill a lion with his spear.

Maasai clothing varies with age, gender, and place. The most recognizable piece of clothing is the shúkà, a sheet of fabric worn wrapped around the body. Red is a popular color, and women generally opt for checked, striped, or patterned pieces of cloth. Young men wear black for several months after their circumcision, a ritual signifying their coming of age. A Maasai warrior is rarely seen without his spear and shield. In Blixen’s words, “their weapons and finery are as much a part of their being as are a stag’s antlers” (a male deer’s horns).

Beadwork is an important part of Maasai culture. Beaded jewelry is made by women, and is famous for its complexity. Natural materials such as clay, shells, and ivory were used before trading with the Europeans in the 19th century. They were then replaced by colorful glass beads, allowing for more detailed beadwork and color patterns. Multicolored beadwork is popular among both men and women. Each color holds a special meaning: White stands for peace, green for land and production, while red—the most favored color among the Maasai—is the symbol of unity and bravery.

Which of the following is true about Maasai clothing and beadwork?$r$, $r$["Striped and patterned cloth is preferred by young adults.","Young men cannot wear black until they become warriors.","Colorful glass jewelry became popular after the 19th century.","The color of the shúkà represented one’s importance in the tribe."]$r$::jsonb, $r$["Colorful glass jewelry became popular after the 19th century."]$r$::jsonb, $r$正確答案：(C)Colorful glass jewelry became popular after the 19th century。$r$, $r${"paperNumber":37,"paper":"111 學測英文","source":"gsat-111","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$f13f375398d25a260205122323d00a434993d726fe2414c1a2c3a35ccaeb5305$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f13f375398d25a260205122323d00a434993d726fe2414c1a2c3a35ccaeb5305$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Standing proud in the savannah with their red blankets and painted shields, the Maasai people are one of the widely known symbols of East Africa. Their unique style, as remarked by Karen Blixen, author of Out of Africa, “has grown from the inside, and is an expression of the race and its history.”

The Maasai are a semi-nomadic group in Kenya and northern Tanzania, wandering in bands and living almost entirely on the meat, blood, and milk of their herds. Over the years, the fearless tribesmen have stood strong against slavery, and resisted the urging of the Kenyan and Tanzanian governments to adopt a more modern lifestyle. In fact, they are one of the few tribes that have retained most of their traditions. Up until recently, the only way for a Maasai boy to achieve warrior status was to single-handedly kill a lion with his spear.

Maasai clothing varies with age, gender, and place. The most recognizable piece of clothing is the shúkà, a sheet of fabric worn wrapped around the body. Red is a popular color, and women generally opt for checked, striped, or patterned pieces of cloth. Young men wear black for several months after their circumcision, a ritual signifying their coming of age. A Maasai warrior is rarely seen without his spear and shield. In Blixen’s words, “their weapons and finery are as much a part of their being as are a stag’s antlers” (a male deer’s horns).

Beadwork is an important part of Maasai culture. Beaded jewelry is made by women, and is famous for its complexity. Natural materials such as clay, shells, and ivory were used before trading with the Europeans in the 19th century. They were then replaced by colorful glass beads, allowing for more detailed beadwork and color patterns. Multicolored beadwork is popular among both men and women. Each color holds a special meaning: White stands for peace, green for land and production, while red—the most favored color among the Maasai—is the symbol of unity and bravery.

Why does the author quote Blixen’s comment at the end of the third paragraph?$r$, $r$["To explain how Maasai warriors hunt for deer in the wild.","To exemplify the types of weapons used by Maasai warriors.","To emphasize that weapons are an inseparable part of a Maasai warrior’s outfit.","To show the similarities between the behavior of a Maasai warrior and that of a male deer."]$r$::jsonb, $r$["To emphasize that weapons are an inseparable part of a Maasai warrior’s outfit."]$r$::jsonb, $r$正確答案：(C)To emphasize that weapons are an inseparable part of a Maasai warrior’s outfit。$r$, $r${"paperNumber":38,"paper":"111 學測英文","source":"gsat-111","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$07a341b3267fce3a4e4b507929d97e5471ee6a47b2867777931940ddad843402$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07a341b3267fce3a4e4b507929d97e5471ee6a47b2867777931940ddad843402$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A hard hat is a helmet used mostly at worksites to protect the head from injuries due to falling objects. Since its introduction in the early 20th century, the headgear has saved countless lives and is considered the number one safety tool for construction workers.

The hard hat was invented in 1919 by Edward W. Bullard, who had just returned from World War I. Before the war, workers used to smear their hats with coal tar for protection of their head. Bullard, having witnessed the life-saving power of the metal helmet in the War, decided to produce a head protection device that was affordable for every worker and lightweight enough to be worn all day long. The Hard Boiled Hat was thus born, using steamed canvas and leather, covered with black paint, and featuring a suspension system to reduce impact. Soon, hard hats became widely used. The headgear was later made mandatory at construction sites in major construction projects, such as the Hoover Dam in 1931 and the Golden Gate Bridge in 1933.

Over the past century, hard hats have advanced considerably, evolving from canvas and leather to aluminum, fiberglass, and, eventually, to thermoplastic. Recently, new models have been introduced and accessories added to meet the needs of laborers working on various job sites. For instance, a ventilated hard hat was developed to keep wearers cooler, and see-through face shields were attached to better see the hazards lurking above. Today, attachments include radios, sensors, cameras, and a lot more. A common color code has also been developed for recognizing people and their roles on site. Yellow is used for general laborers and contractors, white (or sometimes black) for supervisors and managers, and green for inspectors and new workers.

New products continue to expand the market. Global sales of hard hats totaled USD 2.1 billion in 2016, and are expected to reach USD 3.19 billion in 2025.

Which of the following aspects about hard hats is NOT discussed in the passage?$r$, $r$["Their functions.","Their appearances.","Their materials.","Their limitations."]$r$::jsonb, $r$["Their limitations."]$r$::jsonb, $r$正確答案：(D)Their limitations。$r$, $r${"paperNumber":39,"paper":"111 學測英文","source":"gsat-111","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$3af96b4dde3507f4babcb373a52a9e85ec77af95a2e7d4d63d6ae0f9f3464d15$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3af96b4dde3507f4babcb373a52a9e85ec77af95a2e7d4d63d6ae0f9f3464d15$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A hard hat is a helmet used mostly at worksites to protect the head from injuries due to falling objects. Since its introduction in the early 20th century, the headgear has saved countless lives and is considered the number one safety tool for construction workers.

The hard hat was invented in 1919 by Edward W. Bullard, who had just returned from World War I. Before the war, workers used to smear their hats with coal tar for protection of their head. Bullard, having witnessed the life-saving power of the metal helmet in the War, decided to produce a head protection device that was affordable for every worker and lightweight enough to be worn all day long. The Hard Boiled Hat was thus born, using steamed canvas and leather, covered with black paint, and featuring a suspension system to reduce impact. Soon, hard hats became widely used. The headgear was later made mandatory at construction sites in major construction projects, such as the Hoover Dam in 1931 and the Golden Gate Bridge in 1933.

Over the past century, hard hats have advanced considerably, evolving from canvas and leather to aluminum, fiberglass, and, eventually, to thermoplastic. Recently, new models have been introduced and accessories added to meet the needs of laborers working on various job sites. For instance, a ventilated hard hat was developed to keep wearers cooler, and see-through face shields were attached to better see the hazards lurking above. Today, attachments include radios, sensors, cameras, and a lot more. A common color code has also been developed for recognizing people and their roles on site. Yellow is used for general laborers and contractors, white (or sometimes black) for supervisors and managers, and green for inspectors and new workers.

New products continue to expand the market. Global sales of hard hats totaled USD 2.1 billion in 2016, and are expected to reach USD 3.19 billion in 2025.

In what order did the following protective hats appear?
a. fiberglass hats
b. hats with see-through shields
c. hats with canvas and leather
d. hats with tar over them$r$, $r$["d→c→a→b","c→d→b→a","c→b→a→d","d→c→b→a"]$r$::jsonb, $r$["d→c→a→b"]$r$::jsonb, $r$正確答案：(A)d→c→a→b。$r$, $r${"paperNumber":40,"paper":"111 學測英文","source":"gsat-111","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$b352069d7e5648fbde24d527bd6d3ce04b5e592d6f4ca629b948682259b67e27$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b352069d7e5648fbde24d527bd6d3ce04b5e592d6f4ca629b948682259b67e27$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A hard hat is a helmet used mostly at worksites to protect the head from injuries due to falling objects. Since its introduction in the early 20th century, the headgear has saved countless lives and is considered the number one safety tool for construction workers.

The hard hat was invented in 1919 by Edward W. Bullard, who had just returned from World War I. Before the war, workers used to smear their hats with coal tar for protection of their head. Bullard, having witnessed the life-saving power of the metal helmet in the War, decided to produce a head protection device that was affordable for every worker and lightweight enough to be worn all day long. The Hard Boiled Hat was thus born, using steamed canvas and leather, covered with black paint, and featuring a suspension system to reduce impact. Soon, hard hats became widely used. The headgear was later made mandatory at construction sites in major construction projects, such as the Hoover Dam in 1931 and the Golden Gate Bridge in 1933.

Over the past century, hard hats have advanced considerably, evolving from canvas and leather to aluminum, fiberglass, and, eventually, to thermoplastic. Recently, new models have been introduced and accessories added to meet the needs of laborers working on various job sites. For instance, a ventilated hard hat was developed to keep wearers cooler, and see-through face shields were attached to better see the hazards lurking above. Today, attachments include radios, sensors, cameras, and a lot more. A common color code has also been developed for recognizing people and their roles on site. Yellow is used for general laborers and contractors, white (or sometimes black) for supervisors and managers, and green for inspectors and new workers.

New products continue to expand the market. Global sales of hard hats totaled USD 2.1 billion in 2016, and are expected to reach USD 3.19 billion in 2025.

According to the passage, which of the following statements is true about the hard hat?$r$, $r$["Global sales have doubled every ten years.","The inspiration came from the inventor’s wartime experience.","It was standard equipment for construction workers in the 1920s.","Different colors are used in different industries to signal the roles of people on site."]$r$::jsonb, $r$["The inspiration came from the inventor’s wartime experience."]$r$::jsonb, $r$正確答案：(B)The inspiration came from the inventor’s wartime experience。$r$, $r${"paperNumber":41,"paper":"111 學測英文","source":"gsat-111","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$1735719ee2930d3ebdd685fe8b8412c5107acce93735bf46f6efb41130adbb42$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1735719ee2930d3ebdd685fe8b8412c5107acce93735bf46f6efb41130adbb42$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
A hard hat is a helmet used mostly at worksites to protect the head from injuries due to falling objects. Since its introduction in the early 20th century, the headgear has saved countless lives and is considered the number one safety tool for construction workers.

The hard hat was invented in 1919 by Edward W. Bullard, who had just returned from World War I. Before the war, workers used to smear their hats with coal tar for protection of their head. Bullard, having witnessed the life-saving power of the metal helmet in the War, decided to produce a head protection device that was affordable for every worker and lightweight enough to be worn all day long. The Hard Boiled Hat was thus born, using steamed canvas and leather, covered with black paint, and featuring a suspension system to reduce impact. Soon, hard hats became widely used. The headgear was later made mandatory at construction sites in major construction projects, such as the Hoover Dam in 1931 and the Golden Gate Bridge in 1933.

Over the past century, hard hats have advanced considerably, evolving from canvas and leather to aluminum, fiberglass, and, eventually, to thermoplastic. Recently, new models have been introduced and accessories added to meet the needs of laborers working on various job sites. For instance, a ventilated hard hat was developed to keep wearers cooler, and see-through face shields were attached to better see the hazards lurking above. Today, attachments include radios, sensors, cameras, and a lot more. A common color code has also been developed for recognizing people and their roles on site. Yellow is used for general laborers and contractors, white (or sometimes black) for supervisors and managers, and green for inspectors and new workers.

New products continue to expand the market. Global sales of hard hats totaled USD 2.1 billion in 2016, and are expected to reach USD 3.19 billion in 2025.

Which of the following words are used in the passage to refer to the hard hat?
a. tool b. code c. device d. helmet e. accessory f. headgear$r$, $r$["a, b, d, e","a, c, d, f","c, d, e, f","a, d, e, f"]$r$::jsonb, $r$["a, c, d, f"]$r$::jsonb, $r$正確答案：(B)a, c, d, f。$r$, $r${"paperNumber":42,"paper":"111 學測英文","source":"gsat-111","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$451381971a1dc5aca963bf717adcfae677a4d767769bff6064a387b3a59006c0$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$451381971a1dc5aca963bf717adcfae677a4d767769bff6064a387b3a59006c0$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Zebrafish, named for their characteristic stripes, have been a popular test subject for researchers. Only a few centimeters in length, the fish breed easily in captivity, grow quickly, and their transparent body makes it easy to study their organs. Above all, they possess some amazing “self-healing” power. When part of their heart is removed, they can grow it back in a matter of weeks. When blinded, they can quickly regain the ability to see.

Recent studies show that humans and zebrafish have the same major organs and share 70 percent of the genes. Moreover, 84 percent of human genes associated with disease find a counterpart in zebrafish. Scientists thus hope that understanding the self-healing mystery of the fish may one day allow humans to regenerate such organs as eyes, hearts, and spines.

Researchers at Vanderbilt University are particularly interested in zebrafish retina regeneration. They have learned that damage of retina can cause blindness in zebrafish, yet it only takes about three to four weeks before vision is restored. The structure and cell types of zebrafish retinas are almost identical to those of humans. If the process can be replicated in humans, it may give rise to new treatments for blindness caused by retinal damage.

In order to know exactly how zebrafish retina is regenerated, the team looked at the neurotransmitter gamma-aminobutyric acid (GABA), a chemical messenger in the brain that reduces the activity of neurons. They found that lowering GABA levels in zebrafish can trigger retina regeneration, while a high level of GABA concentration will suppress the regeneration process. This suggested that GABA plays an important role in the fish’s ability to regain their sight.

The team is beginning to test the GABA theory on mice. If that works, human trials will be next on the agenda. If the research proves successful in humans, some of the nearly 40 million blind people worldwide may one day have a tiny, striped fish to thank.

What can we learn about zebrafish from the passage?$r$, $r$["How they should be studied in labs.","Where they derive their regenerative ability.","Why they share humans’ genetic code.","What they may offer in medical advancements."]$r$::jsonb, $r$["What they may offer in medical advancements."]$r$::jsonb, $r$正確答案：(D)What they may offer in medical advancements。$r$, $r${"paperNumber":43,"paper":"111 學測英文","source":"gsat-111","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$65c4e7efd1477c95d9da9c56ae036ad53715407cf58f544ce9702da0493efe00$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$65c4e7efd1477c95d9da9c56ae036ad53715407cf58f544ce9702da0493efe00$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Zebrafish, named for their characteristic stripes, have been a popular test subject for researchers. Only a few centimeters in length, the fish breed easily in captivity, grow quickly, and their transparent body makes it easy to study their organs. Above all, they possess some amazing “self-healing” power. When part of their heart is removed, they can grow it back in a matter of weeks. When blinded, they can quickly regain the ability to see.

Recent studies show that humans and zebrafish have the same major organs and share 70 percent of the genes. Moreover, 84 percent of human genes associated with disease find a counterpart in zebrafish. Scientists thus hope that understanding the self-healing mystery of the fish may one day allow humans to regenerate such organs as eyes, hearts, and spines.

Researchers at Vanderbilt University are particularly interested in zebrafish retina regeneration. They have learned that damage of retina can cause blindness in zebrafish, yet it only takes about three to four weeks before vision is restored. The structure and cell types of zebrafish retinas are almost identical to those of humans. If the process can be replicated in humans, it may give rise to new treatments for blindness caused by retinal damage.

In order to know exactly how zebrafish retina is regenerated, the team looked at the neurotransmitter gamma-aminobutyric acid (GABA), a chemical messenger in the brain that reduces the activity of neurons. They found that lowering GABA levels in zebrafish can trigger retina regeneration, while a high level of GABA concentration will suppress the regeneration process. This suggested that GABA plays an important role in the fish’s ability to regain their sight.

The team is beginning to test the GABA theory on mice. If that works, human trials will be next on the agenda. If the research proves successful in humans, some of the nearly 40 million blind people worldwide may one day have a tiny, striped fish to thank.

Which of the following statements is true regarding GABA in zebrafish?$r$, $r$["Increasing GABA level facilitates neuron activities.","There is a high level of GABA in the brain of zebrafish.","Lowering GABA levels in the brain can stimulate retina regrowth.","GABA contains chemical elements that trigger the growth of neurons."]$r$::jsonb, $r$["Lowering GABA levels in the brain can stimulate retina regrowth."]$r$::jsonb, $r$正確答案：(C)Lowering GABA levels in the brain can stimulate retina regrowth。$r$, $r${"paperNumber":44,"paper":"111 學測英文","source":"gsat-111","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$496c24e7bc6dac70003e63d73dcd37932f5d31b3a51114f7f0da91f9974250ce$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$496c24e7bc6dac70003e63d73dcd37932f5d31b3a51114f7f0da91f9974250ce$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Zebrafish, named for their characteristic stripes, have been a popular test subject for researchers. Only a few centimeters in length, the fish breed easily in captivity, grow quickly, and their transparent body makes it easy to study their organs. Above all, they possess some amazing “self-healing” power. When part of their heart is removed, they can grow it back in a matter of weeks. When blinded, they can quickly regain the ability to see.

Recent studies show that humans and zebrafish have the same major organs and share 70 percent of the genes. Moreover, 84 percent of human genes associated with disease find a counterpart in zebrafish. Scientists thus hope that understanding the self-healing mystery of the fish may one day allow humans to regenerate such organs as eyes, hearts, and spines.

Researchers at Vanderbilt University are particularly interested in zebrafish retina regeneration. They have learned that damage of retina can cause blindness in zebrafish, yet it only takes about three to four weeks before vision is restored. The structure and cell types of zebrafish retinas are almost identical to those of humans. If the process can be replicated in humans, it may give rise to new treatments for blindness caused by retinal damage.

In order to know exactly how zebrafish retina is regenerated, the team looked at the neurotransmitter gamma-aminobutyric acid (GABA), a chemical messenger in the brain that reduces the activity of neurons. They found that lowering GABA levels in zebrafish can trigger retina regeneration, while a high level of GABA concentration will suppress the regeneration process. This suggested that GABA plays an important role in the fish’s ability to regain their sight.

The team is beginning to test the GABA theory on mice. If that works, human trials will be next on the agenda. If the research proves successful in humans, some of the nearly 40 million blind people worldwide may one day have a tiny, striped fish to thank.

Which of the following is closest in meaning to “replicated” in the third paragraph?$r$, $r$["Reproduced.","Reassembled.","Recycled.","Restored."]$r$::jsonb, $r$["Reproduced."]$r$::jsonb, $r$正確答案：(A)Reproduced。$r$, $r${"paperNumber":45,"paper":"111 學測英文","source":"gsat-111","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$db360781a6f7df622111a4f19476f12e53e2d28939804557bf03fabdd76581c7$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$db360781a6f7df622111a4f19476f12e53e2d28939804557bf03fabdd76581c7$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$
Zebrafish, named for their characteristic stripes, have been a popular test subject for researchers. Only a few centimeters in length, the fish breed easily in captivity, grow quickly, and their transparent body makes it easy to study their organs. Above all, they possess some amazing “self-healing” power. When part of their heart is removed, they can grow it back in a matter of weeks. When blinded, they can quickly regain the ability to see.

Recent studies show that humans and zebrafish have the same major organs and share 70 percent of the genes. Moreover, 84 percent of human genes associated with disease find a counterpart in zebrafish. Scientists thus hope that understanding the self-healing mystery of the fish may one day allow humans to regenerate such organs as eyes, hearts, and spines.

Researchers at Vanderbilt University are particularly interested in zebrafish retina regeneration. They have learned that damage of retina can cause blindness in zebrafish, yet it only takes about three to four weeks before vision is restored. The structure and cell types of zebrafish retinas are almost identical to those of humans. If the process can be replicated in humans, it may give rise to new treatments for blindness caused by retinal damage.

In order to know exactly how zebrafish retina is regenerated, the team looked at the neurotransmitter gamma-aminobutyric acid (GABA), a chemical messenger in the brain that reduces the activity of neurons. They found that lowering GABA levels in zebrafish can trigger retina regeneration, while a high level of GABA concentration will suppress the regeneration process. This suggested that GABA plays an important role in the fish’s ability to regain their sight.

The team is beginning to test the GABA theory on mice. If that works, human trials will be next on the agenda. If the research proves successful in humans, some of the nearly 40 million blind people worldwide may one day have a tiny, striped fish to thank.

According to the passage, which of the following is an opinion, but NOT a fact?$r$, $r$["Humans and zebrafish have 70 percent of genes in common.","Zebrafish can quickly recover vision after damage to the retina.","Scientists are testing if the GABA theory works on mice as it does on zebrafish.","Understanding regeneration in zebrafish may allow humans to regrow their organs."]$r$::jsonb, $r$["Understanding regeneration in zebrafish may allow humans to regrow their organs."]$r$::jsonb, $r$正確答案：(D)Understanding regeneration in zebrafish may allow humans to regrow their organs。$r$, $r${"paperNumber":46,"paper":"111 學測英文","source":"gsat-111","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$dc6637878dfe1452e11c4b0220dda14aeaef79f48e11d863b217b1b14dc37ec0$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dc6637878dfe1452e11c4b0220dda14aeaef79f48e11d863b217b1b14dc37ec0$r$);

-- Q47A
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$
To support refugees and people facing crises around the world, the International Olympic Committee created the Refugee Olympic Team. Refugee athletes have been invited to compete in the Olympic Games since 2016. Here are two refugee athletes and their stories.

Yusra Mardini is a swimmer who grew up in the war-torn country of Syria. Due to the unstable political situation there, Yusra sometimes had to train in pools under roofs that had been blown open by bombings.

In 2015 when she was just a 17-year-old, her house was destroyed in the civil war, so she decided to flee her home country. She managed to reach Turkey through Lebanon. From Turkey, she boarded a small boat that held 20 people and set sail into the deep waters of the Aegean Sea. But 30 minutes later, the engine stopped and the boat began to sink. Yusra dove into the cold water, and—with the help of her sister and two men—swam and pushed the boat for over three hours to reach the Greek island of Lesbos. They saved everyone aboard.

Yusra eventually settled in Germany and has since worked to inspire others to pursue their dreams. Her incredible story and superior swimming skills won her the opportunity to participate in the Olympic Games. She was a member of the Refugee Olympic Team for both the 2016 Rio Games and 2021 Tokyo Games.

Popole Misenga was born in the Democratic Republic of the Congo. When he was nine, the country’s civil war claimed the life of his mother and left him homeless. Escaping from the war zone, he wandered alone for a week in a rainforest before being rescued and taken to a center for displaced children in the capital, Kinshasa.

There, Popole discovered judo, from which he gained strength in body and mind. “Judo helped me by giving me serenity, discipline, commitment—everything,” he said. He trained hard and became a professional judoka. However, each time he lost a competition, his coaches would lock him in a cage for days, feeding him only coffee and bread. Finally, when he was cruelly abused for not winning medals at the 2013 World Championships in Brazil, he decided to seek protection.

Popole was granted asylum in 2014 by Brazilian government and later continued judo training at a youth facility. He made his Olympic debut at Rio 2016. He also represented the Refugee Olympic Team in 2021 Tokyo Games.

請根據選文內容，從兩則故事中各選出一個單詞（word），分別填入下列兩句的空格，並視語法需要作適當的字形變化，使句子語意完整、語法正確，且符合全文文意。（填空，4分）
With her amazing courage and swimming skills, Yusra Mardini was not only able to save lives but also fulfill her dream of ＿＿＿＿ in the Olympic Games.$r$, $r$[]$r$::jsonb, $r$["participating","swimming","participation"]$r$::jsonb, $r$正確答案：participating、swimming、participation。$r$, $r${"paperNumber":"47A","paper":"111 學測英文","source":"gsat-111","group":"47-49","section":"混合題","blanks":[{"hint":"47A","points":2,"answers":["participating","swimming","participation"]}]}$r$::jsonb, $r$6674b6f1009ce242b989648932bbfe89442a8aaecbbab0bc32875d0f84c2fef1$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6674b6f1009ce242b989648932bbfe89442a8aaecbbab0bc32875d0f84c2fef1$r$);

-- Q47B
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$
To support refugees and people facing crises around the world, the International Olympic Committee created the Refugee Olympic Team. Refugee athletes have been invited to compete in the Olympic Games since 2016. Here are two refugee athletes and their stories.

Yusra Mardini is a swimmer who grew up in the war-torn country of Syria. Due to the unstable political situation there, Yusra sometimes had to train in pools under roofs that had been blown open by bombings.

In 2015 when she was just a 17-year-old, her house was destroyed in the civil war, so she decided to flee her home country. She managed to reach Turkey through Lebanon. From Turkey, she boarded a small boat that held 20 people and set sail into the deep waters of the Aegean Sea. But 30 minutes later, the engine stopped and the boat began to sink. Yusra dove into the cold water, and—with the help of her sister and two men—swam and pushed the boat for over three hours to reach the Greek island of Lesbos. They saved everyone aboard.

Yusra eventually settled in Germany and has since worked to inspire others to pursue their dreams. Her incredible story and superior swimming skills won her the opportunity to participate in the Olympic Games. She was a member of the Refugee Olympic Team for both the 2016 Rio Games and 2021 Tokyo Games.

Popole Misenga was born in the Democratic Republic of the Congo. When he was nine, the country’s civil war claimed the life of his mother and left him homeless. Escaping from the war zone, he wandered alone for a week in a rainforest before being rescued and taken to a center for displaced children in the capital, Kinshasa.

There, Popole discovered judo, from which he gained strength in body and mind. “Judo helped me by giving me serenity, discipline, commitment—everything,” he said. He trained hard and became a professional judoka. However, each time he lost a competition, his coaches would lock him in a cage for days, feeding him only coffee and bread. Finally, when he was cruelly abused for not winning medals at the 2013 World Championships in Brazil, he decided to seek protection.

Popole was granted asylum in 2014 by Brazilian government and later continued judo training at a youth facility. He made his Olympic debut at Rio 2016. He also represented the Refugee Olympic Team in 2021 Tokyo Games.

請根據選文內容，從兩則故事中各選出一個單詞（word），分別填入下列兩句的空格，並視語法需要作適當的字形變化，使句子語意完整、語法正確，且符合全文文意。（填空，4分）
Judo helped Popole Misenga to be strong both physically and mentally, and gave him the courage to escape from the ＿＿＿＿ of his coaches.$r$, $r$[]$r$::jsonb, $r$["abuse","abuses","abusing","cruelty","cruelties"]$r$::jsonb, $r$正確答案：abuse、abuses、abusing、cruelty、cruelties。$r$, $r${"paperNumber":"47B","paper":"111 學測英文","source":"gsat-111","group":"47-49","section":"混合題","blanks":[{"hint":"47B","points":2,"answers":["abuse","abuses","abusing","cruelty","cruelties"]}]}$r$::jsonb, $r$290cac1f6eef21c65de807731e018e085ad262abb3067922e5edec261042540a$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$290cac1f6eef21c65de807731e018e085ad262abb3067922e5edec261042540a$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$
To support refugees and people facing crises around the world, the International Olympic Committee created the Refugee Olympic Team. Refugee athletes have been invited to compete in the Olympic Games since 2016. Here are two refugee athletes and their stories.

Yusra Mardini is a swimmer who grew up in the war-torn country of Syria. Due to the unstable political situation there, Yusra sometimes had to train in pools under roofs that had been blown open by bombings.

In 2015 when she was just a 17-year-old, her house was destroyed in the civil war, so she decided to flee her home country. She managed to reach Turkey through Lebanon. From Turkey, she boarded a small boat that held 20 people and set sail into the deep waters of the Aegean Sea. But 30 minutes later, the engine stopped and the boat began to sink. Yusra dove into the cold water, and—with the help of her sister and two men—swam and pushed the boat for over three hours to reach the Greek island of Lesbos. They saved everyone aboard.

Yusra eventually settled in Germany and has since worked to inspire others to pursue their dreams. Her incredible story and superior swimming skills won her the opportunity to participate in the Olympic Games. She was a member of the Refugee Olympic Team for both the 2016 Rio Games and 2021 Tokyo Games.

Popole Misenga was born in the Democratic Republic of the Congo. When he was nine, the country’s civil war claimed the life of his mother and left him homeless. Escaping from the war zone, he wandered alone for a week in a rainforest before being rescued and taken to a center for displaced children in the capital, Kinshasa.

There, Popole discovered judo, from which he gained strength in body and mind. “Judo helped me by giving me serenity, discipline, commitment—everything,” he said. He trained hard and became a professional judoka. However, each time he lost a competition, his coaches would lock him in a cage for days, feeding him only coffee and bread. Finally, when he was cruelly abused for not winning medals at the 2013 World Championships in Brazil, he decided to seek protection.

Popole was granted asylum in 2014 by Brazilian government and later continued judo training at a youth facility. He made his Olympic debut at Rio 2016. He also represented the Refugee Olympic Team in 2021 Tokyo Games.

Which word in Popole Misenga’s story means “protection given by a country or embassy to refugees from another country”?（簡答，2分）

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["asylum","Asylum"]$r$::jsonb, $r$正確答案：asylum、Asylum。$r$, $r${"paperNumber":48,"paper":"111 學測英文","source":"gsat-111","group":"47-49","section":"混合題","blanks":[{"hint":"48","points":2,"answers":["asylum","Asylum"]}]}$r$::jsonb, $r$ffa10e9fe3b3189ceb01e808006c5195e96c6a033205757fd20795b0b3700418$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ffa10e9fe3b3189ceb01e808006c5195e96c6a033205757fd20795b0b3700418$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$
To support refugees and people facing crises around the world, the International Olympic Committee created the Refugee Olympic Team. Refugee athletes have been invited to compete in the Olympic Games since 2016. Here are two refugee athletes and their stories.

Yusra Mardini is a swimmer who grew up in the war-torn country of Syria. Due to the unstable political situation there, Yusra sometimes had to train in pools under roofs that had been blown open by bombings.

In 2015 when she was just a 17-year-old, her house was destroyed in the civil war, so she decided to flee her home country. She managed to reach Turkey through Lebanon. From Turkey, she boarded a small boat that held 20 people and set sail into the deep waters of the Aegean Sea. But 30 minutes later, the engine stopped and the boat began to sink. Yusra dove into the cold water, and—with the help of her sister and two men—swam and pushed the boat for over three hours to reach the Greek island of Lesbos. They saved everyone aboard.

Yusra eventually settled in Germany and has since worked to inspire others to pursue their dreams. Her incredible story and superior swimming skills won her the opportunity to participate in the Olympic Games. She was a member of the Refugee Olympic Team for both the 2016 Rio Games and 2021 Tokyo Games.

Popole Misenga was born in the Democratic Republic of the Congo. When he was nine, the country’s civil war claimed the life of his mother and left him homeless. Escaping from the war zone, he wandered alone for a week in a rainforest before being rescued and taken to a center for displaced children in the capital, Kinshasa.

There, Popole discovered judo, from which he gained strength in body and mind. “Judo helped me by giving me serenity, discipline, commitment—everything,” he said. He trained hard and became a professional judoka. However, each time he lost a competition, his coaches would lock him in a cage for days, feeding him only coffee and bread. Finally, when he was cruelly abused for not winning medals at the 2013 World Championships in Brazil, he decided to seek protection.

Popole was granted asylum in 2014 by Brazilian government and later continued judo training at a youth facility. He made his Olympic debut at Rio 2016. He also represented the Refugee Olympic Team in 2021 Tokyo Games.

請從下列(A)到(F)中，選出對Yusra Mardini 和 Popole Misenga都正確的選項。（多選題，4分）$r$, $r$["Being an Olympic medalist.","Growing up in an orphanage.","Joining the Olympic Games more than once.","Leaving his/her hometown because of war.","Showing talent in sports after going to a foreign country.","Traveling through several countries before securing protection."]$r$::jsonb, $r$["Joining the Olympic Games more than once.","Leaving his/her hometown because of war."]$r$::jsonb, $r$正確答案：(C)Joining the Olympic Games more than once.、(D)Leaving his/her hometown because of war。$r$, $r${"paperNumber":49,"paper":"111 學測英文","source":"gsat-111","group":"47-49","section":"混合題","pickCount":2}$r$::jsonb, $r$433d82faa78e2aadbd14024ee6cabd72bc5cd305b9bf89542223a3d1a9161229$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$433d82faa78e2aadbd14024ee6cabd72bc5cd305b9bf89542223a3d1a9161229$r$);

-- Q51 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$依題號將以下中文句子譯成正確、通順、達意的英文。
飼養寵物並非一項短暫的人生體驗，而是一個對動物的終生承諾。$r$, $r$[]$r$::jsonb, $r$["Keeping a pet is not a short-term life experience, but a lifelong commitment to an animal."]$r$::jsonb, $r$Keeping a pet is not a short-term life experience, but a lifelong commitment to an animal.$r$, $r${"paperNumber":51,"paper":"111 學測英文","source":"gsat-111","group":"1-2","section":"中譯英","referenceAnswer":"Keeping a pet is not a short-term life experience, but a lifelong commitment to an animal.","maxPoints":4,"alternates":["Raising pets is not a temporary experience in life, but a lifelong promise to animals.","Keeping pets is not a short-term life experience, but a lifelong commitment to animals.","Raising a pet is not a temporary life experience, but a lifelong promise to an animal."]}$r$::jsonb, $r$eea4abdb05f3547982e16d68668743cf692701794797d478cf4990b7a99ad186$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eea4abdb05f3547982e16d68668743cf692701794797d478cf4990b7a99ad186$r$);

-- Q52 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$依題號將以下中文句子譯成正確、通順、達意的英文。
在享受寵物所帶來的歡樂時，我們不該忽略要善盡照顧他們的責任。$r$, $r$[]$r$::jsonb, $r$["When we enjoy the joy they bring to us, we should not ignore the responsibility of taking good care of them."]$r$::jsonb, $r$When we enjoy the joy they bring to us, we should not ignore the responsibility of taking good care of them.$r$, $r${"paperNumber":52,"paper":"111 學測英文","source":"gsat-111","group":"1-2","section":"中譯英","referenceAnswer":"When we enjoy the joy they bring to us, we should not ignore the responsibility of taking good care of them.","maxPoints":4,"alternates":["While enjoying the fun brought by pets, we should not neglect the responsibility to take care of them well.","When enjoying the pleasure they bring to us, we should not overlook the responsibility of taking good care of them.","When we enjoy the joy from pets, we should not ignore the responsibility of taking good care of them."]}$r$::jsonb, $r$dc6f724ec8638e4d2263be4d1a8c2a3b7bbf059122811807528bea4578495007$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dc6f724ec8638e4d2263be4d1a8c2a3b7bbf059122811807528bea4578495007$r$);

-- Q53 (英文作文）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少120個單詞（words）。
提示：不同的公園，可能樣貌不同，特色也不同。請以此為主題，並依據下列兩張圖片的內容，寫一篇英文作文，文分兩段。第一段描述圖 A 和圖 B 中的公園各有何特色，第二段則說明你心目中理想公園的樣貌與特色，並解釋你的理由。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"111 學測英文","source":"gsat-111","group":"作文","section":"英文作文","maxPoints":20,"rubric":"英文作文依考生在內容、組織、文法句構、字彙拼字之表現評分，各項得分加總後給予一個整體分數（holistic score），總分 20 分，分為五等級：特優（19-20 分）、優（15-18 分）、可（10-14 分）、差（5-9 分）、劣（0-4 分）。評分要項：內容是否切題、組織是否具連貫性、句子結構與文法、用字是否適切表達文意、拼字與標點符號使用是否正確。各分項（內容、組織、文法句構、字彙拼字）優為 5-4 分、可為 3 分、差為 2-1 分、劣為 0 分；文不對題或沒寫者，其他各項均以零分計算。字數明顯不足者，扣總分 1 分；未分段者，亦扣總分 1 分。","imagePrompt":"圖 A：一座兒童遊樂場公園，地面鋪設地墊，有滑梯、攀爬架、鞦韆等遊樂設施，以及一座有圓頂的遊樂塔。圖 B：一座綠樹成蔭的公園，有高大的樹木、草地、花叢，遠處可見池塘，環境幽靜自然。","images":[{"src":"/gsat-111-essay-a.jpg","alt":"圖 A"},{"src":"/gsat-111-essay-b.jpg","alt":"圖 B"}]}$r$::jsonb, $r$d890e4aa521822e9a62fb39e45dc59af5598cbb8ba4c3b62d093a09b4c633167$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d890e4aa521822e9a62fb39e45dc59af5598cbb8ba4c3b62d093a09b4c633167$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$908029917f68c33192364f9891a08caa81c2cba195aae0f01f47031186d78c2a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":1,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$908029917f68c33192364f9891a08caa81c2cba195aae0f01f47031186d78c2a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cdfb68ee8d374f8d2bb745fb77df21088d5e4130aa5dac5d6c167cd8e3b871d2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":2,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cdfb68ee8d374f8d2bb745fb77df21088d5e4130aa5dac5d6c167cd8e3b871d2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$affe8e48b85497cf5127a836ef35e031be92d2abb3c50f845045812938db43e2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":3,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$affe8e48b85497cf5127a836ef35e031be92d2abb3c50f845045812938db43e2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e1ff370e540c9b7e9590a6d8df5885f6777613485b5833e7700333fc0650931$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":4,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e1ff370e540c9b7e9590a6d8df5885f6777613485b5833e7700333fc0650931$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fb4ba76c3d1a5260988ddb49fa8b02644c1b81d7b912bb0e4a103423a401ecdb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":5,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fb4ba76c3d1a5260988ddb49fa8b02644c1b81d7b912bb0e4a103423a401ecdb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1be0ec49d1cd35153e8fd89a49aed2daf80ca96a569d073b928bad86554b3080$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":6,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1be0ec49d1cd35153e8fd89a49aed2daf80ca96a569d073b928bad86554b3080$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b974580a77633a605eecafc42749a723c1db6f96a4748f5f3669127adeeb034$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":7,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b974580a77633a605eecafc42749a723c1db6f96a4748f5f3669127adeeb034$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2175985994a1cd264b8691bfc6cefff1f8c7d4d1f7151db6ed6ad35fd5b6e087$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":8,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2175985994a1cd264b8691bfc6cefff1f8c7d4d1f7151db6ed6ad35fd5b6e087$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1e5dece5fc04a9bff52a5f386d6de2ebf8182b064a0a7a9ad1122312b993004a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":9,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1e5dece5fc04a9bff52a5f386d6de2ebf8182b064a0a7a9ad1122312b993004a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b1e727e869673723a18d83bae614ee6a06dbc8f2f0104ab0e758855d3e87a716$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":10,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b1e727e869673723a18d83bae614ee6a06dbc8f2f0104ab0e758855d3e87a716$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$46e7b89bf6dd46ef7f40dea31eccb71f432243c2584dcac896deb2665ac9028d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":11,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$46e7b89bf6dd46ef7f40dea31eccb71f432243c2584dcac896deb2665ac9028d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6aaa02b85da83d0e30c017e3d73b961b1d8f7638e87800608f7193fca559da07$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":12,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6aaa02b85da83d0e30c017e3d73b961b1d8f7638e87800608f7193fca559da07$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$befa67ed42f0ad41f8a3bae0eac46ce2d56124d53aa530d2d16765a93f594224$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":13,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$befa67ed42f0ad41f8a3bae0eac46ce2d56124d53aa530d2d16765a93f594224$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c9a30ac4462f3e2eabdbc891c3b4ee555f6e5ad5c03b5f1cdf13279f593c4ca0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":14,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c9a30ac4462f3e2eabdbc891c3b4ee555f6e5ad5c03b5f1cdf13279f593c4ca0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8f485b61d2e0bda52e6bec940a4c5af4b1f75a299666d628845a21f53d6f2797$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":15,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8f485b61d2e0bda52e6bec940a4c5af4b1f75a299666d628845a21f53d6f2797$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0355f6ed0fa9937986cef45262ec2644d770a1d50f16eba98182cbe11bfc1d44$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":16,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0355f6ed0fa9937986cef45262ec2644d770a1d50f16eba98182cbe11bfc1d44$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$febf6cba9464cbedbee321d922bdbf953bd8d68c971d1ae97c0714332f7453b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":17,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$febf6cba9464cbedbee321d922bdbf953bd8d68c971d1ae97c0714332f7453b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ee63940a7524ab30bda8b9b549ad4b0581bca77dcc21e3514901846f537d8da3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":18,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ee63940a7524ab30bda8b9b549ad4b0581bca77dcc21e3514901846f537d8da3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$36115896f3c605e6e0fbedf243e38003d1b3a6136038caa78783f55d4dcf47e4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":19,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$36115896f3c605e6e0fbedf243e38003d1b3a6136038caa78783f55d4dcf47e4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dd0292ba874cd35c0c9cea5346e00990bb4666488c54b6041fd4d65bdf9fd4a2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":20,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dd0292ba874cd35c0c9cea5346e00990bb4666488c54b6041fd4d65bdf9fd4a2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a9be927daa486e6ced7e3a200f6e9f81a53284ca378ec9ea5223a9ee485bfc5a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":21,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a9be927daa486e6ced7e3a200f6e9f81a53284ca378ec9ea5223a9ee485bfc5a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$154b27da9d6553af42a1c77309b23bc456578d602897344690266024e237e88a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":22,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$154b27da9d6553af42a1c77309b23bc456578d602897344690266024e237e88a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8bc06b399d6092d3a44b38562eed6458450900ea2f0b047a3ddd333d0195fb18$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":23,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8bc06b399d6092d3a44b38562eed6458450900ea2f0b047a3ddd333d0195fb18$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a649c7c00b4de8d0990645475f55606f5673a5c069ff32544f34bc724f8a400d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":24,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a649c7c00b4de8d0990645475f55606f5673a5c069ff32544f34bc724f8a400d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eb6098323f335e78c7c1c3fccd0931f7230017063ea04b785c0d935aaba3db11$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":25,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eb6098323f335e78c7c1c3fccd0931f7230017063ea04b785c0d935aaba3db11$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1823b1b7befb5e930a2ba8dcf857b569b3e6005efd61fe70ab79c7d477fbadac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":26,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1823b1b7befb5e930a2ba8dcf857b569b3e6005efd61fe70ab79c7d477fbadac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2700a23496b50c8018629e273dc239c41e08d877c58a55956e16dc54739baeab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":27,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2700a23496b50c8018629e273dc239c41e08d877c58a55956e16dc54739baeab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1ec49132cc764b10c77ed8bae44995ae186a87d26a028822e7882ff9dfafada2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":28,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1ec49132cc764b10c77ed8bae44995ae186a87d26a028822e7882ff9dfafada2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$703cace7d2d1ab00a4f4d220da69c0d1ca8ff8d3b52e9dcb57ca24d89071fa5e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":29,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$703cace7d2d1ab00a4f4d220da69c0d1ca8ff8d3b52e9dcb57ca24d89071fa5e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6bb51bdacc5a9333b9cee8a5cefdff90cd47acd222d1130437171ead0e8fc580$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":30,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6bb51bdacc5a9333b9cee8a5cefdff90cd47acd222d1130437171ead0e8fc580$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4cd038af6a414aaf23b573bde3015ee094f64036cac65427d7d2d3e760c86c4b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":31,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4cd038af6a414aaf23b573bde3015ee094f64036cac65427d7d2d3e760c86c4b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2b9e7fe08b51760232fb6a9a0071f4a1600b2637552c47200dbcd4804e9975b2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":32,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2b9e7fe08b51760232fb6a9a0071f4a1600b2637552c47200dbcd4804e9975b2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7ba7f2c9dd42c6f46e315e2f45e511f0cac3c2f488e8338c19b9464ae1521d5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":33,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7ba7f2c9dd42c6f46e315e2f45e511f0cac3c2f488e8338c19b9464ae1521d5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d22e09eda24f058911470c67445f0bb1d453b462cccf79042b8f2b4d8b7f51fa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":34,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d22e09eda24f058911470c67445f0bb1d453b462cccf79042b8f2b4d8b7f51fa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5b0b93332e90a17543138ff16421d18e5dfe66e64f94e03b59bd1cd1aa9c1eb5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":35,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5b0b93332e90a17543138ff16421d18e5dfe66e64f94e03b59bd1cd1aa9c1eb5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$503902b38a99f02bce0ac4652543c3d00a7963d5a448b1b5fcfa8fa2f1e9981b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":36,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$503902b38a99f02bce0ac4652543c3d00a7963d5a448b1b5fcfa8fa2f1e9981b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f13f375398d25a260205122323d00a434993d726fe2414c1a2c3a35ccaeb5305$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":37,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f13f375398d25a260205122323d00a434993d726fe2414c1a2c3a35ccaeb5305$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07a341b3267fce3a4e4b507929d97e5471ee6a47b2867777931940ddad843402$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":38,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07a341b3267fce3a4e4b507929d97e5471ee6a47b2867777931940ddad843402$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3af96b4dde3507f4babcb373a52a9e85ec77af95a2e7d4d63d6ae0f9f3464d15$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":39,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3af96b4dde3507f4babcb373a52a9e85ec77af95a2e7d4d63d6ae0f9f3464d15$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b352069d7e5648fbde24d527bd6d3ce04b5e592d6f4ca629b948682259b67e27$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":40,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b352069d7e5648fbde24d527bd6d3ce04b5e592d6f4ca629b948682259b67e27$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1735719ee2930d3ebdd685fe8b8412c5107acce93735bf46f6efb41130adbb42$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":41,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1735719ee2930d3ebdd685fe8b8412c5107acce93735bf46f6efb41130adbb42$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$451381971a1dc5aca963bf717adcfae677a4d767769bff6064a387b3a59006c0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":42,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$451381971a1dc5aca963bf717adcfae677a4d767769bff6064a387b3a59006c0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$65c4e7efd1477c95d9da9c56ae036ad53715407cf58f544ce9702da0493efe00$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":43,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$65c4e7efd1477c95d9da9c56ae036ad53715407cf58f544ce9702da0493efe00$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$496c24e7bc6dac70003e63d73dcd37932f5d31b3a51114f7f0da91f9974250ce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":44,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$496c24e7bc6dac70003e63d73dcd37932f5d31b3a51114f7f0da91f9974250ce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$db360781a6f7df622111a4f19476f12e53e2d28939804557bf03fabdd76581c7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":45,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$db360781a6f7df622111a4f19476f12e53e2d28939804557bf03fabdd76581c7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dc6637878dfe1452e11c4b0220dda14aeaef79f48e11d863b217b1b14dc37ec0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":46,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dc6637878dfe1452e11c4b0220dda14aeaef79f48e11d863b217b1b14dc37ec0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6674b6f1009ce242b989648932bbfe89442a8aaecbbab0bc32875d0f84c2fef1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":"47A","source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6674b6f1009ce242b989648932bbfe89442a8aaecbbab0bc32875d0f84c2fef1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$290cac1f6eef21c65de807731e018e085ad262abb3067922e5edec261042540a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":"47B","source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$290cac1f6eef21c65de807731e018e085ad262abb3067922e5edec261042540a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ffa10e9fe3b3189ceb01e808006c5195e96c6a033205757fd20795b0b3700418$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":48,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ffa10e9fe3b3189ceb01e808006c5195e96c6a033205757fd20795b0b3700418$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$433d82faa78e2aadbd14024ee6cabd72bc5cd305b9bf89542223a3d1a9161229$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":49,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$433d82faa78e2aadbd14024ee6cabd72bc5cd305b9bf89542223a3d1a9161229$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eea4abdb05f3547982e16d68668743cf692701794797d478cf4990b7a99ad186$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":51,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eea4abdb05f3547982e16d68668743cf692701794797d478cf4990b7a99ad186$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dc6f724ec8638e4d2263be4d1a8c2a3b7bbf059122811807528bea4578495007$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":52,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dc6f724ec8638e4d2263be4d1a8c2a3b7bbf059122811807528bea4578495007$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:c08c7552-dc95-54e3-9987-f4a968bfc3df","source":"gsat-111"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d890e4aa521822e9a62fb39e45dc59af5598cbb8ba4c3b62d093a09b4c633167$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 學測英文$r$, $r${"paperNumber":53,"source":"gsat-111"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d890e4aa521822e9a62fb39e45dc59af5598cbb8ba4c3b62d093a09b4c633167$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub, 1 bank, 53 questions, 53 memberships, 53 sources for this paper.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$c08c7552-dc95-54e3-9987-f4a968bfc3df$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:c08c7552-dc95-54e3-9987-f4a968bfc3df$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$d20f54ae-8197-5e40-8d66-c9d9df354ec8$r$::uuid) AS memberships;
