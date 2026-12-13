-- SCORE RANGES (級距）: NO 級距/級分 conversion table exists in any of the supplied PDFs for this year (paper + key + scoring guide all checked); none is stored and none is invented. Wei will provide 級距 details separately.
-- 115 學年度學科能力測驗 英文考科（115 學測英文）：
-- 53 questions (single 46, multiple 1, fill 3, translation 2, essay 1),
-- auto-scored target_score 72 (translation 8 pts judged separately by AI on meaning; essay 20 pts NOT scored — rubric shown for self-review).
-- Source: Wei's files 115-e5a644f0.pdf (paper), 115-f8edda87.pdf (MC key), 115.pdf (non-MC scoring guide).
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
-- FLAG: Options are four printed route maps (A–D); the option images are crops of the printed page including the place labels, because the map images embedded in the PDF lack the labels (South Georgia, Elephant Island, Weddell Sea, etc.).
-- FLAG: The paper prints arrow symbols between the materials; transcribed here as →.
-- FLAG: The paper also prints a street map of Wonder Village with the six shops; saved as gsat-115-mixed-map.png (shop-name labels are separate text in the PDF, not part of the image).
-- FLAG: The scoring guide gives segment alternatives (Now / Nowadays; English use / using English); the referenceAnswer joins them into one canonical full-mark sentence.
-- FLAG: The scoring guide gives segment alternatives (ability / proficiency; various / diverse / a variety of); the referenceAnswer joins them into one canonical full-mark sentence.
-- FLAG: The paper prints two essay pictures: A is the single park photo; B is a two-panel composite (family with baby/child doing homework; couple feeding two dogs). Saved as gsat-115-essay-a.jpg and gsat-115-essay-b.jpg.

-- Dedicated question bank for the hub (inserted BEFORE the hub).
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$115 學測英文 專屬題庫$r$, $r$115 學年度學科能力測驗英文考科：官方歷屆試題（選擇題 62 分、混合題 10 分、非選擇題 28 分）。$r$, $r$英文$r$, $r$0$r$, $r$senior$r$, $r$exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab$r$, $r$exam$r$, $r${"examHubId":"38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","kind":"gsat","year":115}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab$r$);

-- Exam hub (published, any school, not grade-scoped, GSAT).
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$38aff33d-7619-5c9c-8620-ac6f8cc2a5ab$r$::uuid, $r$115 學測英文$r$, $r$senior$r$, $r$$r$, 0, $r$學測$r$, 72, NULL, NULL, $r$published$r$, $r$115 學測英文：53 題（單選 46、多選 1、填空 3、翻譯 2、作文 1），限時 100 分鐘，自動計分滿分 72 分，翻譯每題另計 4 分，作文 20 分不計分，請對照評分原則自評。答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel":"senior","schoolName":"","grade":0,"subject":"英文","examNumber":"學測","kind":"gsat","year":115,"chapters":[],"units":[],"vocabularyRange":[],"questionTypes":["essay","fill","multiple","single","translation"],"difficulty":"normal","timeLimitSeconds":6000}$r$::jsonb, $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$38aff33d-7619-5c9c-8620-ac6f8cc2a5ab$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The mayor has such a ______ schedule that it takes weeks to arrange an interview with her.$r$, $r$["hasty","tight","diligent","routine"]$r$::jsonb, $r$["tight"]$r$::jsonb, $r$正確答案：(B)tight。$r$, $r${"paperNumber":1,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$8ebb145186e1f6618d7787147b0c1b40fc19b9be5245522875775f6b594aad11$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8ebb145186e1f6618d7787147b0c1b40fc19b9be5245522875775f6b594aad11$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Jane started as an ______ art designer, but now she has a professional studio of her own.$r$, $r$["official","instant","amateur","elementary"]$r$::jsonb, $r$["amateur"]$r$::jsonb, $r$正確答案：(C)amateur。$r$, $r${"paperNumber":2,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$6a5ca7f065b777f83112626eba72cfaf980c1aa4c50fb6f2e2642076e8917a3e$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a5ca7f065b777f83112626eba72cfaf980c1aa4c50fb6f2e2642076e8917a3e$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The teaching ______ at the famous high school soon attracted more than a dozen well-qualified applicants.$r$, $r$["career","vacancy","expectation","inspiration"]$r$::jsonb, $r$["vacancy"]$r$::jsonb, $r$正確答案：(B)vacancy。$r$, $r${"paperNumber":3,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$0c108e93b307ca607f17d8c62993663b8a35fb32577c40798a1ffa06754a1bda$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0c108e93b307ca607f17d8c62993663b8a35fb32577c40798a1ffa06754a1bda$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Designed by a young engineer, the new product has created far more profit than ______ expected.$r$, $r$["initially","genuinely","alternatively","fundamentally"]$r$::jsonb, $r$["initially"]$r$::jsonb, $r$正確答案：(A)initially。$r$, $r${"paperNumber":4,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$6a601fd7c97c1ab79dd6105c68af8af697b83cc7ce31e39bfe72f8f31b9c649d$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a601fd7c97c1ab79dd6105c68af8af697b83cc7ce31e39bfe72f8f31b9c649d$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It has been confirmed that a balanced ______ of fruit and vegetables is a key element to good health.$r$, $r$["dimension","integration","provision","consumption"]$r$::jsonb, $r$["consumption"]$r$::jsonb, $r$正確答案：(D)consumption。$r$, $r${"paperNumber":5,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$6512dcf03e4c44cbfff25e6991bfae88c7d147b63908632e7d5a8c8f8298cc20$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6512dcf03e4c44cbfff25e6991bfae88c7d147b63908632e7d5a8c8f8298cc20$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$As a shy boy afraid of making public appearances, Timmy ______ the thought of speaking before large audiences.$r$, $r$["dreads","stresses","wanders","escapes"]$r$::jsonb, $r$["dreads"]$r$::jsonb, $r$正確答案：(A)dreads。$r$, $r${"paperNumber":6,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$b2831e455074dbd7c1c89d712e6ad53d08e8e959bd2989aabb2a8b32493da079$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b2831e455074dbd7c1c89d712e6ad53d08e8e959bd2989aabb2a8b32493da079$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$To the newly-crowned winner of the piano competition, music is his life’s ______, which he has devoted himself to whole-heartedly.$r$, $r$["resource","impact","passion","emphasis"]$r$::jsonb, $r$["passion"]$r$::jsonb, $r$正確答案：(C)passion。$r$, $r${"paperNumber":7,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$b8bbdf60e1a0477ecbe8354243a8854e4702751af69ef4df2f308d4905909b8e$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b8bbdf60e1a0477ecbe8354243a8854e4702751af69ef4df2f308d4905909b8e$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The drunk driver who shouted at passers-by and ______ them with glass bottles was quickly arrested by the police.$r$, $r$["shattered","assaulted","overturned","condemned"]$r$::jsonb, $r$["assaulted"]$r$::jsonb, $r$正確答案：(B)assaulted。$r$, $r${"paperNumber":8,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$b3dbb4cc641059b59b09d01807d9372297cb88ad9b18c01be36d28742fe02c5b$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b3dbb4cc641059b59b09d01807d9372297cb88ad9b18c01be36d28742fe02c5b$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$There were so many people at the bus station that I had to ______ my way through the crowd to board the bus in time.$r$, $r$["crash","tumble","elbow","struggle"]$r$::jsonb, $r$["elbow"]$r$::jsonb, $r$正確答案：(C)elbow。$r$, $r${"paperNumber":9,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$efa9db72186e6487c8b48b2669564e5bf39622cbfa1b0c8a1eb154c325035fbb$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$efa9db72186e6487c8b48b2669564e5bf39622cbfa1b0c8a1eb154c325035fbb$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Deadly shootings on US campuses have raised ______ concerns about how to prevent such tragic incidents from happening again.$r$, $r$["swift","brutal","harsh","grave"]$r$::jsonb, $r$["grave"]$r$::jsonb, $r$正確答案：(D)grave。$r$, $r${"paperNumber":10,"paper":"115 學測英文","source":"gsat-115","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$9bdd3b8ad7591d3a7b9325df1b1dad248dbaa763449ec46c9e653742c1612f39$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9bdd3b8ad7591d3a7b9325df1b1dad248dbaa763449ec46c9e653742c1612f39$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第11-15題】
From the campfire to the café, people have always gathered together to share the latest news. White rhinoceroses, 11 , do the same thing—only their choice of meeting place is a giant pile of poop.
A new study indicates that rhinos have a smelly way to 12 . Scientists studying white rhinos in South Africa have found that these animals leave messages in their poop. In particular, they leave their poop in the same place for all the other members in the group to smell—just like humans leaving messages on social media. Furthermore, different rhinos leave different chemicals in their poop, which provide important 13 about the age, sex, general health, and reproductive conditions of each specific rhino. This is of great significance for the peace and harmony in the group. When all members in a group know what’s going on with each other, it is 14 that they will fight.
The researchers have even made “fake poop” to see how different rhinos would react. They find that dominant males are particularly 15 the “fake poop” that carries chemicals from females ready to mate. The males sniff it for longer duration and come back to the same spot more frequently, a clear sign that they are gathering information about mating opportunities from the poop.

White rhinoceroses, 11 , do the same thing—only their choice of meeting place is a giant pile of poop.$r$, $r$["what is more","it turns out","in other words","all in all"]$r$::jsonb, $r$["it turns out"]$r$::jsonb, $r$正確答案：(B)it turns out。$r$, $r${"paperNumber":11,"paper":"115 學測英文","source":"gsat-115","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$4b90166ae1cb274778fa5547489d32969ee8d749187d3ac1c0ec98dbec296dc0$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4b90166ae1cb274778fa5547489d32969ee8d749187d3ac1c0ec98dbec296dc0$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第11-15題】
From the campfire to the café, people have always gathered together to share the latest news. White rhinoceroses, 11 , do the same thing—only their choice of meeting place is a giant pile of poop.
A new study indicates that rhinos have a smelly way to 12 . Scientists studying white rhinos in South Africa have found that these animals leave messages in their poop. In particular, they leave their poop in the same place for all the other members in the group to smell—just like humans leaving messages on social media. Furthermore, different rhinos leave different chemicals in their poop, which provide important 13 about the age, sex, general health, and reproductive conditions of each specific rhino. This is of great significance for the peace and harmony in the group. When all members in a group know what’s going on with each other, it is 14 that they will fight.
The researchers have even made “fake poop” to see how different rhinos would react. They find that dominant males are particularly 15 the “fake poop” that carries chemicals from females ready to mate. The males sniff it for longer duration and come back to the same spot more frequently, a clear sign that they are gathering information about mating opportunities from the poop.

A new study indicates that rhinos have a smelly way to 12 .$r$, $r$["demonstrate","immigrate","communicate","manipulate"]$r$::jsonb, $r$["communicate"]$r$::jsonb, $r$正確答案：(C)communicate。$r$, $r${"paperNumber":12,"paper":"115 學測英文","source":"gsat-115","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$83e46cb7ff856663164a86b0b2aac527ad9d36fcdcd740182dce1d687f6b5016$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$83e46cb7ff856663164a86b0b2aac527ad9d36fcdcd740182dce1d687f6b5016$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第11-15題】
From the campfire to the café, people have always gathered together to share the latest news. White rhinoceroses, 11 , do the same thing—only their choice of meeting place is a giant pile of poop.
A new study indicates that rhinos have a smelly way to 12 . Scientists studying white rhinos in South Africa have found that these animals leave messages in their poop. In particular, they leave their poop in the same place for all the other members in the group to smell—just like humans leaving messages on social media. Furthermore, different rhinos leave different chemicals in their poop, which provide important 13 about the age, sex, general health, and reproductive conditions of each specific rhino. This is of great significance for the peace and harmony in the group. When all members in a group know what’s going on with each other, it is 14 that they will fight.
The researchers have even made “fake poop” to see how different rhinos would react. They find that dominant males are particularly 15 the “fake poop” that carries chemicals from females ready to mate. The males sniff it for longer duration and come back to the same spot more frequently, a clear sign that they are gathering information about mating opportunities from the poop.

Furthermore, different rhinos leave different chemicals in their poop, which provide important 13 about the age, sex, general health, and reproductive conditions of each specific rhino.$r$, $r$["doubts","icons","matches","clues"]$r$::jsonb, $r$["clues"]$r$::jsonb, $r$正確答案：(D)clues。$r$, $r${"paperNumber":13,"paper":"115 學測英文","source":"gsat-115","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$1bb055948d28a53ecb91dbbcd17e0acbee59ce01afdaec60e7936875e19a1a0e$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1bb055948d28a53ecb91dbbcd17e0acbee59ce01afdaec60e7936875e19a1a0e$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第11-15題】
From the campfire to the café, people have always gathered together to share the latest news. White rhinoceroses, 11 , do the same thing—only their choice of meeting place is a giant pile of poop.
A new study indicates that rhinos have a smelly way to 12 . Scientists studying white rhinos in South Africa have found that these animals leave messages in their poop. In particular, they leave their poop in the same place for all the other members in the group to smell—just like humans leaving messages on social media. Furthermore, different rhinos leave different chemicals in their poop, which provide important 13 about the age, sex, general health, and reproductive conditions of each specific rhino. This is of great significance for the peace and harmony in the group. When all members in a group know what’s going on with each other, it is 14 that they will fight.
The researchers have even made “fake poop” to see how different rhinos would react. They find that dominant males are particularly 15 the “fake poop” that carries chemicals from females ready to mate. The males sniff it for longer duration and come back to the same spot more frequently, a clear sign that they are gathering information about mating opportunities from the poop.

When all members in a group know what’s going on with each other, it is 14 that they will fight.$r$, $r$["hardly surprising","more acceptable","truly important","less likely"]$r$::jsonb, $r$["less likely"]$r$::jsonb, $r$正確答案：(D)less likely。$r$, $r${"paperNumber":14,"paper":"115 學測英文","source":"gsat-115","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$e38c2c862330b2b626d2ac2bbb778a80f1f2b52044f2f70273122490fbe6499c$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e38c2c862330b2b626d2ac2bbb778a80f1f2b52044f2f70273122490fbe6499c$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第11-15題】
From the campfire to the café, people have always gathered together to share the latest news. White rhinoceroses, 11 , do the same thing—only their choice of meeting place is a giant pile of poop.
A new study indicates that rhinos have a smelly way to 12 . Scientists studying white rhinos in South Africa have found that these animals leave messages in their poop. In particular, they leave their poop in the same place for all the other members in the group to smell—just like humans leaving messages on social media. Furthermore, different rhinos leave different chemicals in their poop, which provide important 13 about the age, sex, general health, and reproductive conditions of each specific rhino. This is of great significance for the peace and harmony in the group. When all members in a group know what’s going on with each other, it is 14 that they will fight.
The researchers have even made “fake poop” to see how different rhinos would react. They find that dominant males are particularly 15 the “fake poop” that carries chemicals from females ready to mate. The males sniff it for longer duration and come back to the same spot more frequently, a clear sign that they are gathering information about mating opportunities from the poop.

They find that dominant males are particularly 15 the “fake poop” that carries chemicals from females ready to mate.$r$, $r$["responsive to","annoyed at","considerate of","tolerant with"]$r$::jsonb, $r$["responsive to"]$r$::jsonb, $r$正確答案：(A)responsive to。$r$, $r${"paperNumber":15,"paper":"115 學測英文","source":"gsat-115","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$e7650b18a426cc78e8640bc50b950fe53999cd085629c5c0f292107fc5974bbe$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e7650b18a426cc78e8640bc50b950fe53999cd085629c5c0f292107fc5974bbe$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第16-20題】
The history of dim sum stretches back to the early days of the Silk Road, an ancient network of trade routes connecting the East and the West. Those who traveled along the routes through China needed places to rest. Teahouses thus sprang up to 16 the weary travelers, offering them a cup of tea to help them regain energy. But the culinary art of dim sum 17 , for it was considered inappropriate to pair tea with food. Centuries later, the ability of tea to aid in digestion finally became known. Teahouse owners therefore began providing bite-sized snacks as an accompaniment, and the tradition of these Cantonese delicacies was born.
Dim sum is more than just an example of Chinese cuisine. It is 18 an enjoyable dining experience that can span hours. The small portions were designed to merely “touch the heart,” as the name literally means, and 19 were first enjoyed as snacks. The small size allows the customer to order a great variety of dishes, creating a banquet of different tastes and flavors. It is customary for big groups to enjoy simple dishes together as 20 . Ultimately, dim sum—the food—is only a small part of the dim sum experience.

Teahouses thus sprang up to 16 the weary travelers, offering them a cup of tea to help them regain energy.$r$, $r$["accommodate","compensate","anticipate","reinforce"]$r$::jsonb, $r$["accommodate"]$r$::jsonb, $r$正確答案：(A)accommodate。$r$, $r${"paperNumber":16,"paper":"115 學測英文","source":"gsat-115","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$0b9b960b84e7dfaf5620587be30d2928f736a768eb421996de8754cb1d0d39de$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b9b960b84e7dfaf5620587be30d2928f736a768eb421996de8754cb1d0d39de$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第16-20題】
The history of dim sum stretches back to the early days of the Silk Road, an ancient network of trade routes connecting the East and the West. Those who traveled along the routes through China needed places to rest. Teahouses thus sprang up to 16 the weary travelers, offering them a cup of tea to help them regain energy. But the culinary art of dim sum 17 , for it was considered inappropriate to pair tea with food. Centuries later, the ability of tea to aid in digestion finally became known. Teahouse owners therefore began providing bite-sized snacks as an accompaniment, and the tradition of these Cantonese delicacies was born.
Dim sum is more than just an example of Chinese cuisine. It is 18 an enjoyable dining experience that can span hours. The small portions were designed to merely “touch the heart,” as the name literally means, and 19 were first enjoyed as snacks. The small size allows the customer to order a great variety of dishes, creating a banquet of different tastes and flavors. It is customary for big groups to enjoy simple dishes together as 20 . Ultimately, dim sum—the food—is only a small part of the dim sum experience.

But the culinary art of dim sum 17 , for it was considered inappropriate to pair tea with food.$r$, $r$["would hardly develop","had yet to develop","was fast developing","had almost developed"]$r$::jsonb, $r$["had yet to develop"]$r$::jsonb, $r$正確答案：(B)had yet to develop。$r$, $r${"paperNumber":17,"paper":"115 學測英文","source":"gsat-115","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$c4a3c1e6e0ee845bcd6ddcc84a51604c3eeac1bcf0eda2abc77b32e44e3a8491$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c4a3c1e6e0ee845bcd6ddcc84a51604c3eeac1bcf0eda2abc77b32e44e3a8491$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第16-20題】
The history of dim sum stretches back to the early days of the Silk Road, an ancient network of trade routes connecting the East and the West. Those who traveled along the routes through China needed places to rest. Teahouses thus sprang up to 16 the weary travelers, offering them a cup of tea to help them regain energy. But the culinary art of dim sum 17 , for it was considered inappropriate to pair tea with food. Centuries later, the ability of tea to aid in digestion finally became known. Teahouse owners therefore began providing bite-sized snacks as an accompaniment, and the tradition of these Cantonese delicacies was born.
Dim sum is more than just an example of Chinese cuisine. It is 18 an enjoyable dining experience that can span hours. The small portions were designed to merely “touch the heart,” as the name literally means, and 19 were first enjoyed as snacks. The small size allows the customer to order a great variety of dishes, creating a banquet of different tastes and flavors. It is customary for big groups to enjoy simple dishes together as 20 . Ultimately, dim sum—the food—is only a small part of the dim sum experience.

It is 18 an enjoyable dining experience that can span hours.$r$, $r$["passed on to","brought up as","thought to have","meant to be"]$r$::jsonb, $r$["meant to be"]$r$::jsonb, $r$正確答案：(D)meant to be。$r$, $r${"paperNumber":18,"paper":"115 學測英文","source":"gsat-115","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$197c823bb4a37f296e5c73ea620a4f049db0ad23d39540b4359fe8dccc091243$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$197c823bb4a37f296e5c73ea620a4f049db0ad23d39540b4359fe8dccc091243$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第16-20題】
The history of dim sum stretches back to the early days of the Silk Road, an ancient network of trade routes connecting the East and the West. Those who traveled along the routes through China needed places to rest. Teahouses thus sprang up to 16 the weary travelers, offering them a cup of tea to help them regain energy. But the culinary art of dim sum 17 , for it was considered inappropriate to pair tea with food. Centuries later, the ability of tea to aid in digestion finally became known. Teahouse owners therefore began providing bite-sized snacks as an accompaniment, and the tradition of these Cantonese delicacies was born.
Dim sum is more than just an example of Chinese cuisine. It is 18 an enjoyable dining experience that can span hours. The small portions were designed to merely “touch the heart,” as the name literally means, and 19 were first enjoyed as snacks. The small size allows the customer to order a great variety of dishes, creating a banquet of different tastes and flavors. It is customary for big groups to enjoy simple dishes together as 20 . Ultimately, dim sum—the food—is only a small part of the dim sum experience.

The small portions were designed to merely “touch the heart,” as the name literally means, and 19 were first enjoyed as snacks.$r$, $r$["if so","as such","by then","in that"]$r$::jsonb, $r$["as such"]$r$::jsonb, $r$正確答案：(B)as such。$r$, $r${"paperNumber":19,"paper":"115 學測英文","source":"gsat-115","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$f2928010b630cde77ccfec0ecc3bbec55931a364f5bf9d7766aa1ad4a992a254$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f2928010b630cde77ccfec0ecc3bbec55931a364f5bf9d7766aa1ad4a992a254$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第16-20題】
The history of dim sum stretches back to the early days of the Silk Road, an ancient network of trade routes connecting the East and the West. Those who traveled along the routes through China needed places to rest. Teahouses thus sprang up to 16 the weary travelers, offering them a cup of tea to help them regain energy. But the culinary art of dim sum 17 , for it was considered inappropriate to pair tea with food. Centuries later, the ability of tea to aid in digestion finally became known. Teahouse owners therefore began providing bite-sized snacks as an accompaniment, and the tradition of these Cantonese delicacies was born.
Dim sum is more than just an example of Chinese cuisine. It is 18 an enjoyable dining experience that can span hours. The small portions were designed to merely “touch the heart,” as the name literally means, and 19 were first enjoyed as snacks. The small size allows the customer to order a great variety of dishes, creating a banquet of different tastes and flavors. It is customary for big groups to enjoy simple dishes together as 20 . Ultimately, dim sum—the food—is only a small part of the dim sum experience.

It is customary for big groups to enjoy simple dishes together as 20 .$r$, $r$["a widely known delicacy","an intimate romantic dinner","a joyful social activity","an amazing local cuisine"]$r$::jsonb, $r$["a joyful social activity"]$r$::jsonb, $r$正確答案：(C)a joyful social activity。$r$, $r${"paperNumber":20,"paper":"115 學測英文","source":"gsat-115","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$c658677e2d32094b1f4379aebb4e070bb809cd0aebc317929a5ad7bdf386b93b$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c658677e2d32094b1f4379aebb4e070bb809cd0aebc317929a5ad7bdf386b93b$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

Taking a nap in the middle of the day is by no means 21 .$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["unproductive"]$r$::jsonb, $r$正確答案：(E)unproductive。$r$, $r${"paperNumber":21,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$a9e8b5f797f5df9f9e281db75e22c9474b9c06579d1a1facd261b8afed734877$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a9e8b5f797f5df9f9e281db75e22c9474b9c06579d1a1facd261b8afed734877$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["function"]$r$::jsonb, $r$正確答案：(G)function。$r$, $r${"paperNumber":22,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$93bb28f4094b3b06d4e642a2de8ca4954f985b50609596da969df4c44c5f0e6b$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$93bb28f4094b3b06d4e642a2de8ca4954f985b50609596da969df4c44c5f0e6b$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["risk"]$r$::jsonb, $r$正確答案：(F)risk。$r$, $r${"paperNumber":23,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$6bd79310728d6198487b44ee7e49bfd62ae1250c746669a668f71a60fe44c8ac$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6bd79310728d6198487b44ee7e49bfd62ae1250c746669a668f71a60fe44c8ac$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["delay"]$r$::jsonb, $r$正確答案：(D)delay。$r$, $r${"paperNumber":24,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$7284c5fba69a7164ecb24225120b27ffd2c7a1bb10a87f2a2bdf952eb437123f$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7284c5fba69a7164ecb24225120b27ffd2c7a1bb10a87f2a2bdf952eb437123f$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["retain"]$r$::jsonb, $r$正確答案：(A)retain。$r$, $r${"paperNumber":25,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$07b07d6e6bfdac5b0fab9a13e5f10629bab10616010aeecaeabc9624abbda527$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07b07d6e6bfdac5b0fab9a13e5f10629bab10616010aeecaeabc9624abbda527$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["point to"]$r$::jsonb, $r$正確答案：(J)point to。$r$, $r${"paperNumber":26,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$7bf6aaea688aec16dd5fd8727b3af6b62b9d56390739a9144a80f9e3a0db0837$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7bf6aaea688aec16dd5fd8727b3af6b62b9d56390739a9144a80f9e3a0db0837$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

The best nap length, however, may 27 a person’s physical condition and fatigue level.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["depend on"]$r$::jsonb, $r$正確答案：(B)depend on。$r$, $r${"paperNumber":27,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$ea4afc986d3aa185992e10bf7ffcce046275a73efba5194eb48d62adaa6d2fa7$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea4afc986d3aa185992e10bf7ffcce046275a73efba5194eb48d62adaa6d2fa7$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

For some people, even a five-minute nap can bring about surprisingly 28 benefits.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["dramatic"]$r$::jsonb, $r$正確答案：(I)dramatic。$r$, $r${"paperNumber":28,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$d953103055ad98eefdebafb3bebe2cdf458c1d4dc2cd0b46fb89d1bdba57a42b$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d953103055ad98eefdebafb3bebe2cdf458c1d4dc2cd0b46fb89d1bdba57a42b$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

So, find yourself a quiet place with 29 light or with blackout curtains.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["minimal"]$r$::jsonb, $r$正確答案：(H)minimal。$r$, $r${"paperNumber":29,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$666d0eed612b2b984642c26c31a74bdbbd5d865e8bfa8569a7a9b16b4d6b7ddd$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$666d0eed612b2b984642c26c31a74bdbbd5d865e8bfa8569a7a9b16b4d6b7ddd$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第21-30題】
Are you feeling a little guilty about your daily mid-afternoon snooze? Well, you don’t need to. Taking a nap in the middle of the day is by no means 21 . In fact, you are giving your brain and your body some time to recharge and turn up refreshed.
Research has shown that napping is linked with brain size and 22 ; specifically, it can boost our cognition and memory. In our early 20s, our brain starts shrinking, which gradually slows cognition and increases dementia 23 in later life. The brain size of habitual nappers, however, is found to be better preserved. This suggests that napping may significantly 24 age-related brain shrinkage, and thus lower the possibility of developing dementia. Neurologists also confirm that naps can enhance memory and learning. For students cramming for college exams, napping will help 25 acquired knowledge and learned skills.
Understanding how to perfect your nap is vital for reaping its benefits. To begin with, you need to find out the ideal length of a nap. Some studies recommend napping for 20 to 40 minutes, while others 26 shorter naps, such as 15 to 20 minutes. The best nap length, however, may 27 a person’s physical condition and fatigue level. For some people, even a five-minute nap can bring about surprisingly 28 benefits.
Furthermore, the environment where naps are taken also plays an important role. A dark space with little distraction is ideal for napping. So, find yourself a quiet place with 29 light or with blackout curtains. If you can’t find a dark room, consider wearing a sleep mask. You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.

You can also add some soothing nature sounds to create a relaxing 30 , which can make your naps more effective.$r$, $r$["retain","depend on","atmosphere","delay","unproductive","risk","function","minimal","dramatic","point to"]$r$::jsonb, $r$["atmosphere"]$r$::jsonb, $r$正確答案：(C)atmosphere。$r$, $r${"paperNumber":30,"paper":"115 學測英文","source":"gsat-115","group":"21-30","section":"文意選填"}$r$::jsonb, $r$d69cb251a0064d4991a602c4db75695b8d51aed671190aeef1f6705c01ae1aef$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d69cb251a0064d4991a602c4db75695b8d51aed671190aeef1f6705c01ae1aef$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第31-34題】
Smiling is a gesture that many people engage in dozens of times a day without thought. Most people believe that smiling is an expression of good feelings, a simple way to show happiness and friendliness. But does this hold true across time and cultures?
31 In the West, for example, portraits of men and women before the 1700s typically depicted them with a serious, unsmiling expression. The absence of smiles stemmed partly from the attempt to hide their decayed teeth caused by poor dental hygiene. More importantly, smiling and laughter had long been perceived in the society as manifestations of a lack of self-control and good manners. Paintings with white-toothed smiles emerged after the 1700s, with the gradual rise of a culture that valued perception and responsiveness.
Recent studies also show that interpretations of smiling may vary from culture to culture. While in most cultures smiling is associated with positive emotions, in certain cultures the same person can be judged as less intelligent when smiling. 32
The amount people smile is culturally influenced as well. People smile more when they are from countries that are high in individualism and low in population. These are often places where the needs and rights of the individual take precedence over those of the group. 33 Newcomers from different parts of the world are found to smile more. Without a shared language, they often resort to smiling to get along with others. For them, smiling is a straightforward way to indicate that one is reliable and trustworthy.
34 As many psychologists now point out, this simple gesture is in fact far more complicated than it may appear.

In the West, for example, portraits of men and women before the 1700s typically depicted them with a serious, unsmiling expression.$r$, $r$["Another crucial factor is a society’s immigration diversity.","Various factors have thus contributed to the phenomenon of smiling.","For most of recorded human history, the open smile has been deeply unfashionable.","A genuine smile indicates contentment, while a forced smile suggests underlying distress.","In fact, there is a well-known Russian proverb that goes, “Smiling with no reason is a sign of stupidity.”"]$r$::jsonb, $r$["For most of recorded human history, the open smile has been deeply unfashionable."]$r$::jsonb, $r$正確答案：(C)For most of recorded human history, the open smile has been deeply unfashionable.。$r$, $r${"paperNumber":31,"paper":"115 學測英文","source":"gsat-115","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$340505698085733bac3ca121c859c32b94a664ee6c7736a5a86c08da79ed28ec$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$340505698085733bac3ca121c859c32b94a664ee6c7736a5a86c08da79ed28ec$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第31-34題】
Smiling is a gesture that many people engage in dozens of times a day without thought. Most people believe that smiling is an expression of good feelings, a simple way to show happiness and friendliness. But does this hold true across time and cultures?
31 In the West, for example, portraits of men and women before the 1700s typically depicted them with a serious, unsmiling expression. The absence of smiles stemmed partly from the attempt to hide their decayed teeth caused by poor dental hygiene. More importantly, smiling and laughter had long been perceived in the society as manifestations of a lack of self-control and good manners. Paintings with white-toothed smiles emerged after the 1700s, with the gradual rise of a culture that valued perception and responsiveness.
Recent studies also show that interpretations of smiling may vary from culture to culture. While in most cultures smiling is associated with positive emotions, in certain cultures the same person can be judged as less intelligent when smiling. 32
The amount people smile is culturally influenced as well. People smile more when they are from countries that are high in individualism and low in population. These are often places where the needs and rights of the individual take precedence over those of the group. 33 Newcomers from different parts of the world are found to smile more. Without a shared language, they often resort to smiling to get along with others. For them, smiling is a straightforward way to indicate that one is reliable and trustworthy.
34 As many psychologists now point out, this simple gesture is in fact far more complicated than it may appear.

While in most cultures smiling is associated with positive emotions, in certain cultures the same person can be judged as less intelligent when smiling.$r$, $r$["Another crucial factor is a society’s immigration diversity.","Various factors have thus contributed to the phenomenon of smiling.","For most of recorded human history, the open smile has been deeply unfashionable.","A genuine smile indicates contentment, while a forced smile suggests underlying distress.","In fact, there is a well-known Russian proverb that goes, “Smiling with no reason is a sign of stupidity.”"]$r$::jsonb, $r$["In fact, there is a well-known Russian proverb that goes, “Smiling with no reason is a sign of stupidity.”"]$r$::jsonb, $r$正確答案：(E)In fact, there is a well-known Russian proverb that goes, “Smiling with no reason is a sign of stupidity.”。$r$, $r${"paperNumber":32,"paper":"115 學測英文","source":"gsat-115","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$ff0a09637a90b796515b57952e9a9125e6112025f5af747a2faaf50878e9d195$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ff0a09637a90b796515b57952e9a9125e6112025f5af747a2faaf50878e9d195$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第31-34題】
Smiling is a gesture that many people engage in dozens of times a day without thought. Most people believe that smiling is an expression of good feelings, a simple way to show happiness and friendliness. But does this hold true across time and cultures?
31 In the West, for example, portraits of men and women before the 1700s typically depicted them with a serious, unsmiling expression. The absence of smiles stemmed partly from the attempt to hide their decayed teeth caused by poor dental hygiene. More importantly, smiling and laughter had long been perceived in the society as manifestations of a lack of self-control and good manners. Paintings with white-toothed smiles emerged after the 1700s, with the gradual rise of a culture that valued perception and responsiveness.
Recent studies also show that interpretations of smiling may vary from culture to culture. While in most cultures smiling is associated with positive emotions, in certain cultures the same person can be judged as less intelligent when smiling. 32
The amount people smile is culturally influenced as well. People smile more when they are from countries that are high in individualism and low in population. These are often places where the needs and rights of the individual take precedence over those of the group. 33 Newcomers from different parts of the world are found to smile more. Without a shared language, they often resort to smiling to get along with others. For them, smiling is a straightforward way to indicate that one is reliable and trustworthy.
34 As many psychologists now point out, this simple gesture is in fact far more complicated than it may appear.

Newcomers from different parts of the world are found to smile more.$r$, $r$["Another crucial factor is a society’s immigration diversity.","Various factors have thus contributed to the phenomenon of smiling.","For most of recorded human history, the open smile has been deeply unfashionable.","A genuine smile indicates contentment, while a forced smile suggests underlying distress.","In fact, there is a well-known Russian proverb that goes, “Smiling with no reason is a sign of stupidity.”"]$r$::jsonb, $r$["Another crucial factor is a society’s immigration diversity."]$r$::jsonb, $r$正確答案：(A)Another crucial factor is a society’s immigration diversity.。$r$, $r${"paperNumber":33,"paper":"115 學測英文","source":"gsat-115","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$376679b4cbeefe6bb4219e41f19a0bde52fc915d3107c5cbbaa6ecab136c48a2$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$376679b4cbeefe6bb4219e41f19a0bde52fc915d3107c5cbbaa6ecab136c48a2$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第31-34題】
Smiling is a gesture that many people engage in dozens of times a day without thought. Most people believe that smiling is an expression of good feelings, a simple way to show happiness and friendliness. But does this hold true across time and cultures?
31 In the West, for example, portraits of men and women before the 1700s typically depicted them with a serious, unsmiling expression. The absence of smiles stemmed partly from the attempt to hide their decayed teeth caused by poor dental hygiene. More importantly, smiling and laughter had long been perceived in the society as manifestations of a lack of self-control and good manners. Paintings with white-toothed smiles emerged after the 1700s, with the gradual rise of a culture that valued perception and responsiveness.
Recent studies also show that interpretations of smiling may vary from culture to culture. While in most cultures smiling is associated with positive emotions, in certain cultures the same person can be judged as less intelligent when smiling. 32
The amount people smile is culturally influenced as well. People smile more when they are from countries that are high in individualism and low in population. These are often places where the needs and rights of the individual take precedence over those of the group. 33 Newcomers from different parts of the world are found to smile more. Without a shared language, they often resort to smiling to get along with others. For them, smiling is a straightforward way to indicate that one is reliable and trustworthy.
34 As many psychologists now point out, this simple gesture is in fact far more complicated than it may appear.

As many psychologists now point out, this simple gesture is in fact far more complicated than it may appear.$r$, $r$["Another crucial factor is a society’s immigration diversity.","Various factors have thus contributed to the phenomenon of smiling.","For most of recorded human history, the open smile has been deeply unfashionable.","A genuine smile indicates contentment, while a forced smile suggests underlying distress.","In fact, there is a well-known Russian proverb that goes, “Smiling with no reason is a sign of stupidity.”"]$r$::jsonb, $r$["Various factors have thus contributed to the phenomenon of smiling."]$r$::jsonb, $r$正確答案：(B)Various factors have thus contributed to the phenomenon of smiling.。$r$, $r${"paperNumber":34,"paper":"115 學測英文","source":"gsat-115","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$1cd0156da1dba1a1e1d4efe0f71361f0512d7b9165c26a5c3fdac92072e0e7b8$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1cd0156da1dba1a1e1d4efe0f71361f0512d7b9165c26a5c3fdac92072e0e7b8$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第35-38題】
In March 2022, the Endurance—the lost vessel of the famed polar explorer Ernest Shackleton—was found in Antarctica, 107 years after it sank. The news made headlines around the world, not only for the incredible achievement of the search team, but because the discovery marked the final chapter in a legendary story of extraordinary courage and perseverance.
On August 4, 1914, Sir Ernest Shackleton, along with a skilled crew of 27, set sail on the Endurance toward the South Pole, hoping to make the first land crossing over Antarctica. From Plymouth, UK, the team arrived in Buenos Aires, Argentina, and on November 5 reached South Georgia Island, the last settlement of civilization en route to Antarctica. There, the real challenge began. Two days after leaving South Georgia in December, the Endurance encountered floating ice, and was soon completely trapped in pack ice.
The worthy vessel held up for nine months, drifting down south slowly and then pushed northward by the ice. Gradually, the pressure from the ice buckled the planks. Freezing water rushed in and exacerbated the situation. On October 27, 1915, Shackleton ordered his crew to abandon the ship, pitching tents on the ice a mile and a half away. Weeks later, they watched the Endurance sink beneath the Weddell Sea.
The next five months, the crew camped out on the pack ice as it drifted north, surviving on penguins, seals, and seaweed. Finally, the ice broke up enough for them to escape in lifeboats. For seven days, they sailed more than a hundred miles to the uninhabited Elephant Island. But the crew couldn’t survive long there. So, Shackleton made a dangerous attempt to get help: With five crew members, he sailed 800 miles over 16 days across freezing, stormy seas to South Georgia Island. Then the group hiked for 36 hours across the island to reach a whaling station.
Help was almost at hand, but ice and bad weather hindered their return. On August 30, 1916, Shackleton finally got back to Elephant Island with a ship big enough to rescue the rest of his men. All the members of the expedition team survived, but the Endurance remained lost under the sea until its discovery in 2022.

What is this passage mainly about?$r$, $r$["A renowned Antarctic explorer.","The extreme weather in Antarctica.","A challenging voyage to Antarctica.","The amazing discovery of a sunken ship."]$r$::jsonb, $r$["A challenging voyage to Antarctica."]$r$::jsonb, $r$正確答案：(C)A challenging voyage to Antarctica.。$r$, $r${"paperNumber":35,"paper":"115 學測英文","source":"gsat-115","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$f1bfb2794dd2811d788f5211083351ce7db88b1b05ff94d353c529824df52a80$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f1bfb2794dd2811d788f5211083351ce7db88b1b05ff94d353c529824df52a80$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第35-38題】
In March 2022, the Endurance—the lost vessel of the famed polar explorer Ernest Shackleton—was found in Antarctica, 107 years after it sank. The news made headlines around the world, not only for the incredible achievement of the search team, but because the discovery marked the final chapter in a legendary story of extraordinary courage and perseverance.
On August 4, 1914, Sir Ernest Shackleton, along with a skilled crew of 27, set sail on the Endurance toward the South Pole, hoping to make the first land crossing over Antarctica. From Plymouth, UK, the team arrived in Buenos Aires, Argentina, and on November 5 reached South Georgia Island, the last settlement of civilization en route to Antarctica. There, the real challenge began. Two days after leaving South Georgia in December, the Endurance encountered floating ice, and was soon completely trapped in pack ice.
The worthy vessel held up for nine months, drifting down south slowly and then pushed northward by the ice. Gradually, the pressure from the ice buckled the planks. Freezing water rushed in and exacerbated the situation. On October 27, 1915, Shackleton ordered his crew to abandon the ship, pitching tents on the ice a mile and a half away. Weeks later, they watched the Endurance sink beneath the Weddell Sea.
The next five months, the crew camped out on the pack ice as it drifted north, surviving on penguins, seals, and seaweed. Finally, the ice broke up enough for them to escape in lifeboats. For seven days, they sailed more than a hundred miles to the uninhabited Elephant Island. But the crew couldn’t survive long there. So, Shackleton made a dangerous attempt to get help: With five crew members, he sailed 800 miles over 16 days across freezing, stormy seas to South Georgia Island. Then the group hiked for 36 hours across the island to reach a whaling station.
Help was almost at hand, but ice and bad weather hindered their return. On August 30, 1916, Shackleton finally got back to Elephant Island with a ship big enough to rescue the rest of his men. All the members of the expedition team survived, but the Endurance remained lost under the sea until its discovery in 2022.

Which of the following idioms is closest in meaning to “exacerbated the situation” in the third paragraph?$r$, $r$["Broke the ice.","Cost an arm and a leg.","Missed the boat.","Added fuel to the fire."]$r$::jsonb, $r$["Added fuel to the fire."]$r$::jsonb, $r$正確答案：(D)Added fuel to the fire.。$r$, $r${"paperNumber":36,"paper":"115 學測英文","source":"gsat-115","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$2d86928e769e9dc147f13320a13f9de487e279b7cb0b9b97d0318123f3a4175e$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2d86928e769e9dc147f13320a13f9de487e279b7cb0b9b97d0318123f3a4175e$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第35-38題】
In March 2022, the Endurance—the lost vessel of the famed polar explorer Ernest Shackleton—was found in Antarctica, 107 years after it sank. The news made headlines around the world, not only for the incredible achievement of the search team, but because the discovery marked the final chapter in a legendary story of extraordinary courage and perseverance.
On August 4, 1914, Sir Ernest Shackleton, along with a skilled crew of 27, set sail on the Endurance toward the South Pole, hoping to make the first land crossing over Antarctica. From Plymouth, UK, the team arrived in Buenos Aires, Argentina, and on November 5 reached South Georgia Island, the last settlement of civilization en route to Antarctica. There, the real challenge began. Two days after leaving South Georgia in December, the Endurance encountered floating ice, and was soon completely trapped in pack ice.
The worthy vessel held up for nine months, drifting down south slowly and then pushed northward by the ice. Gradually, the pressure from the ice buckled the planks. Freezing water rushed in and exacerbated the situation. On October 27, 1915, Shackleton ordered his crew to abandon the ship, pitching tents on the ice a mile and a half away. Weeks later, they watched the Endurance sink beneath the Weddell Sea.
The next five months, the crew camped out on the pack ice as it drifted north, surviving on penguins, seals, and seaweed. Finally, the ice broke up enough for them to escape in lifeboats. For seven days, they sailed more than a hundred miles to the uninhabited Elephant Island. But the crew couldn’t survive long there. So, Shackleton made a dangerous attempt to get help: With five crew members, he sailed 800 miles over 16 days across freezing, stormy seas to South Georgia Island. Then the group hiked for 36 hours across the island to reach a whaling station.
Help was almost at hand, but ice and bad weather hindered their return. On August 30, 1916, Shackleton finally got back to Elephant Island with a ship big enough to rescue the rest of his men. All the members of the expedition team survived, but the Endurance remained lost under the sea until its discovery in 2022.

According to the passage, which of the following is true about Shackleton and his Antarctic expedition?$r$, $r$["His journey lasted more than two years.","He was the first man to cross over the Antarctic.","His team camped out on Elephant Island for five months.","He sent five crew members on a lifeboat to get help from a whaling station."]$r$::jsonb, $r$["His journey lasted more than two years."]$r$::jsonb, $r$正確答案：(A)His journey lasted more than two years.。$r$, $r${"paperNumber":37,"paper":"115 學測英文","source":"gsat-115","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$ba784e3bbdbc879c79d87a4582491a9bd9766ebddc3333a7f4e7c01182dbdf4e$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ba784e3bbdbc879c79d87a4582491a9bd9766ebddc3333a7f4e7c01182dbdf4e$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第35-38題】
In March 2022, the Endurance—the lost vessel of the famed polar explorer Ernest Shackleton—was found in Antarctica, 107 years after it sank. The news made headlines around the world, not only for the incredible achievement of the search team, but because the discovery marked the final chapter in a legendary story of extraordinary courage and perseverance.
On August 4, 1914, Sir Ernest Shackleton, along with a skilled crew of 27, set sail on the Endurance toward the South Pole, hoping to make the first land crossing over Antarctica. From Plymouth, UK, the team arrived in Buenos Aires, Argentina, and on November 5 reached South Georgia Island, the last settlement of civilization en route to Antarctica. There, the real challenge began. Two days after leaving South Georgia in December, the Endurance encountered floating ice, and was soon completely trapped in pack ice.
The worthy vessel held up for nine months, drifting down south slowly and then pushed northward by the ice. Gradually, the pressure from the ice buckled the planks. Freezing water rushed in and exacerbated the situation. On October 27, 1915, Shackleton ordered his crew to abandon the ship, pitching tents on the ice a mile and a half away. Weeks later, they watched the Endurance sink beneath the Weddell Sea.
The next five months, the crew camped out on the pack ice as it drifted north, surviving on penguins, seals, and seaweed. Finally, the ice broke up enough for them to escape in lifeboats. For seven days, they sailed more than a hundred miles to the uninhabited Elephant Island. But the crew couldn’t survive long there. So, Shackleton made a dangerous attempt to get help: With five crew members, he sailed 800 miles over 16 days across freezing, stormy seas to South Georgia Island. Then the group hiked for 36 hours across the island to reach a whaling station.
Help was almost at hand, but ice and bad weather hindered their return. On August 30, 1916, Shackleton finally got back to Elephant Island with a ship big enough to rescue the rest of his men. All the members of the expedition team survived, but the Endurance remained lost under the sea until its discovery in 2022.

Which of the following shows the correct route of the Endurance after leaving South Georgia?$r$, $r$["gsat-115-q38-a.png","gsat-115-q38-b.png","gsat-115-q38-c.png","gsat-115-q38-d.png"]$r$::jsonb, $r$["gsat-115-q38-c.png"]$r$::jsonb, $r$正確答案：(C)（地圖選項）。$r$, $r${"paperNumber":38,"paper":"115 學測英文","source":"gsat-115","group":"35-38","section":"閱讀測驗","images":[{"src":"/gsat-115-q38-a.png","alt":"圖 A"},{"src":"/gsat-115-q38-b.png","alt":"圖 B"},{"src":"/gsat-115-q38-c.png","alt":"圖 C"},{"src":"/gsat-115-q38-d.png","alt":"圖 D"}]}$r$::jsonb, $r$1eb7e5ec45e4d198efeb9fc1193ef655e63f04e8cd6d02ec38f88147a1b92723$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1eb7e5ec45e4d198efeb9fc1193ef655e63f04e8cd6d02ec38f88147a1b92723$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第39-42題】
In many old castles in Europe, visitors often find a fantastic spiral staircase, which provides a captivating focal point as it winds up the building. This prominent structure actually has a long and rich heritage.
In the Old Testament, reference is made to spiral staircases in the Temple of Solomon, suggesting that they were already in use by around 1,000 BC. The oldest spiral staircase still standing today is at Trajan’s Column in Rome. The staircase was built in 113 AD, with a total of 185 steps carved in stone and marble. Around this time, spiral staircases began to find much wider use in Roman architecture and across Europe.
Throughout the Middle Ages, winding staircases became a well-established feature of European castles, mainly for their advantages in helping to defend against attackers. To begin with, these staircases were quite narrow, so attackers would have to ascend one at a time, making it impossible to launch a mass attack. Also, the stairs were designed to turn clockwise upwards. This means that ascenders would have their right hand tight against the narrowest part of the staircases, close to the central pole, and as a result were unable to use their sword effectively. The attackers’ challenge was further complicated by the uneven steps of the staircase, often strategically designed by the castle owners. The defenders, living in the castles, were familiar with the stair pattern and could retreat up them very swiftly; while the attackers were much more likely to stumble and fall, particularly in the dimly lit confines of the staircase.
Being associated with medieval castles and kings, spiral staircases gradually won popularity in European architecture, with new materials emerging to cope with customers’ needs. In Victorian times, cast iron spiral staircases were popular for public buildings and homes for the rich. In the latter half of the 20th century, steel frames became cost-effective, and thus affordable for a much wider staircase market. Then, steel spiral staircases as fire escape stairs appeared in many buildings. Today, spiral staircases come in a wide variety of materials: steel, wood, concrete, and recently even glass. The timeless appeal of their classical design makes spiral staircases a much-desired feature in luxury homes, offices, and public buildings nowadays.

Which question can the passage answer?$r$, $r$["Where was the first spiral staircase constructed?","Who was the first designer of the spiral staircase?","What is the world’s most famous spiral staircase?","Why is the spiral staircase popular in modern times?"]$r$::jsonb, $r$["Why is the spiral staircase popular in modern times?"]$r$::jsonb, $r$正確答案：(D)Why is the spiral staircase popular in modern times?。$r$, $r${"paperNumber":39,"paper":"115 學測英文","source":"gsat-115","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$54e05ccf2a89e9c6e3ca17ee58e46b82876f4d818c34b2dbf39a22675a4cd41d$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$54e05ccf2a89e9c6e3ca17ee58e46b82876f4d818c34b2dbf39a22675a4cd41d$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第39-42題】
In many old castles in Europe, visitors often find a fantastic spiral staircase, which provides a captivating focal point as it winds up the building. This prominent structure actually has a long and rich heritage.
In the Old Testament, reference is made to spiral staircases in the Temple of Solomon, suggesting that they were already in use by around 1,000 BC. The oldest spiral staircase still standing today is at Trajan’s Column in Rome. The staircase was built in 113 AD, with a total of 185 steps carved in stone and marble. Around this time, spiral staircases began to find much wider use in Roman architecture and across Europe.
Throughout the Middle Ages, winding staircases became a well-established feature of European castles, mainly for their advantages in helping to defend against attackers. To begin with, these staircases were quite narrow, so attackers would have to ascend one at a time, making it impossible to launch a mass attack. Also, the stairs were designed to turn clockwise upwards. This means that ascenders would have their right hand tight against the narrowest part of the staircases, close to the central pole, and as a result were unable to use their sword effectively. The attackers’ challenge was further complicated by the uneven steps of the staircase, often strategically designed by the castle owners. The defenders, living in the castles, were familiar with the stair pattern and could retreat up them very swiftly; while the attackers were much more likely to stumble and fall, particularly in the dimly lit confines of the staircase.
Being associated with medieval castles and kings, spiral staircases gradually won popularity in European architecture, with new materials emerging to cope with customers’ needs. In Victorian times, cast iron spiral staircases were popular for public buildings and homes for the rich. In the latter half of the 20th century, steel frames became cost-effective, and thus affordable for a much wider staircase market. Then, steel spiral staircases as fire escape stairs appeared in many buildings. Today, spiral staircases come in a wide variety of materials: steel, wood, concrete, and recently even glass. The timeless appeal of their classical design makes spiral staircases a much-desired feature in luxury homes, offices, and public buildings nowadays.

What does “them” in the third paragraph refer to?$r$, $r$["Stairs.","Confines.","Attackers.","Defenders."]$r$::jsonb, $r$["Stairs."]$r$::jsonb, $r$正確答案：(A)Stairs.。$r$, $r${"paperNumber":40,"paper":"115 學測英文","source":"gsat-115","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$5ebb692f2ee2c68f0c2561cb85ce08029f1a2f438b495a1c5c82f937193a6ffb$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5ebb692f2ee2c68f0c2561cb85ce08029f1a2f438b495a1c5c82f937193a6ffb$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第39-42題】
In many old castles in Europe, visitors often find a fantastic spiral staircase, which provides a captivating focal point as it winds up the building. This prominent structure actually has a long and rich heritage.
In the Old Testament, reference is made to spiral staircases in the Temple of Solomon, suggesting that they were already in use by around 1,000 BC. The oldest spiral staircase still standing today is at Trajan’s Column in Rome. The staircase was built in 113 AD, with a total of 185 steps carved in stone and marble. Around this time, spiral staircases began to find much wider use in Roman architecture and across Europe.
Throughout the Middle Ages, winding staircases became a well-established feature of European castles, mainly for their advantages in helping to defend against attackers. To begin with, these staircases were quite narrow, so attackers would have to ascend one at a time, making it impossible to launch a mass attack. Also, the stairs were designed to turn clockwise upwards. This means that ascenders would have their right hand tight against the narrowest part of the staircases, close to the central pole, and as a result were unable to use their sword effectively. The attackers’ challenge was further complicated by the uneven steps of the staircase, often strategically designed by the castle owners. The defenders, living in the castles, were familiar with the stair pattern and could retreat up them very swiftly; while the attackers were much more likely to stumble and fall, particularly in the dimly lit confines of the staircase.
Being associated with medieval castles and kings, spiral staircases gradually won popularity in European architecture, with new materials emerging to cope with customers’ needs. In Victorian times, cast iron spiral staircases were popular for public buildings and homes for the rich. In the latter half of the 20th century, steel frames became cost-effective, and thus affordable for a much wider staircase market. Then, steel spiral staircases as fire escape stairs appeared in many buildings. Today, spiral staircases come in a wide variety of materials: steel, wood, concrete, and recently even glass. The timeless appeal of their classical design makes spiral staircases a much-desired feature in luxury homes, offices, and public buildings nowadays.

According to the passage, which is a correct time sequence of the materials used in making spiral staircases?$r$, $r$["stone → iron → steel → glass","stone → wood → iron → steel","iron → marble → wood → glass","marble → wood → stone → concrete"]$r$::jsonb, $r$["stone → iron → steel → glass"]$r$::jsonb, $r$正確答案：(A)stone → iron → steel → glass。$r$, $r${"paperNumber":41,"paper":"115 學測英文","source":"gsat-115","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$eb4b453917c12abb6a40453b6a9c617a74639c4d592d75575e54da38eaf7d168$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eb4b453917c12abb6a40453b6a9c617a74639c4d592d75575e54da38eaf7d168$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第39-42題】
In many old castles in Europe, visitors often find a fantastic spiral staircase, which provides a captivating focal point as it winds up the building. This prominent structure actually has a long and rich heritage.
In the Old Testament, reference is made to spiral staircases in the Temple of Solomon, suggesting that they were already in use by around 1,000 BC. The oldest spiral staircase still standing today is at Trajan’s Column in Rome. The staircase was built in 113 AD, with a total of 185 steps carved in stone and marble. Around this time, spiral staircases began to find much wider use in Roman architecture and across Europe.
Throughout the Middle Ages, winding staircases became a well-established feature of European castles, mainly for their advantages in helping to defend against attackers. To begin with, these staircases were quite narrow, so attackers would have to ascend one at a time, making it impossible to launch a mass attack. Also, the stairs were designed to turn clockwise upwards. This means that ascenders would have their right hand tight against the narrowest part of the staircases, close to the central pole, and as a result were unable to use their sword effectively. The attackers’ challenge was further complicated by the uneven steps of the staircase, often strategically designed by the castle owners. The defenders, living in the castles, were familiar with the stair pattern and could retreat up them very swiftly; while the attackers were much more likely to stumble and fall, particularly in the dimly lit confines of the staircase.
Being associated with medieval castles and kings, spiral staircases gradually won popularity in European architecture, with new materials emerging to cope with customers’ needs. In Victorian times, cast iron spiral staircases were popular for public buildings and homes for the rich. In the latter half of the 20th century, steel frames became cost-effective, and thus affordable for a much wider staircase market. Then, steel spiral staircases as fire escape stairs appeared in many buildings. Today, spiral staircases come in a wide variety of materials: steel, wood, concrete, and recently even glass. The timeless appeal of their classical design makes spiral staircases a much-desired feature in luxury homes, offices, and public buildings nowadays.

Which of the following statements can be inferred about spiral staircases in the Medieval Ages?$r$, $r$["The staircase was too narrow to allow any quick retreat.","The clockwise design favored right-handed castle defenders.","The uneven steps made it easier to ascend than descend the stairs.","The staircase was dark enough for defenders to hide from attackers."]$r$::jsonb, $r$["The clockwise design favored right-handed castle defenders."]$r$::jsonb, $r$正確答案：(B)The clockwise design favored right-handed castle defenders.。$r$, $r${"paperNumber":42,"paper":"115 學測英文","source":"gsat-115","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$78dcb63db395e30f2362deefdc3cb5de14ec98fafb460b6f9249665923629d23$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78dcb63db395e30f2362deefdc3cb5de14ec98fafb460b6f9249665923629d23$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第43-46題】
Have you ever wondered why north comes at the top of a map? Well, north may seem a natural choice for the top spot today, but that wasn’t always the case.
Documents from ancient times indicate that many maps in early ages were pointing to the east, where the sun rose. In ancient India, for example, maps were most likely oriented to the east. Though there is no physical evidence to support this, the word dakshina “south” in Indian languages also means “right,” suggesting that ancient Indians were oriented toward the east, and therefore south was on their right-hand side. Ample evidences from the Old Testament also suggest that east was at the top of maps in pre-Biblical and Biblical eras, a reason why east is still referred to as the “Orient” today.
In the oldest surviving maps, south is at the top, and north points down. Early Egyptian maps showed south on top, most likely because the Nile, vital to Egyptian livelihood, originated in the south. As rivers were believed to flow downward, “up” was therefore south. Map makers in Arabia also drew maps with south on top since the earliest Muslims lived north of Mecca, and a south-oriented map would show the followers looking up toward their holy city.
The preference for north arose during the European age of exploration. At the time, sailors relied on the North Star to find their way across the Mediterranean and later the Atlantic. By the 16th century, when Europe’s search for trading routes was at its peak, maps became Eurocentric, with north on top. The expansion of European imperialism in the following centuries further established the “north up” practice as the standard.
Today, map orientation is taking on a new perspective. In perhaps our most common interaction with maps—the use of GPS systems on our phones and in our cars, directions have ceased to be as important. The layouts are dynamic, oriented toward our travel path.
So, perhaps the north-on-top practice is less a rule and more a blip. After centuries of technological advancements, it seems we’ve ended up right where we began in ancient times: with ourselves in the middle, and our destinations at the top.

What is the passage mainly about?$r$, $r$["Why east is referred to as the “Orient.”","How maps differ from GPS in function.","How map orientation evolved over time.","Why maps were important during the age of exploration."]$r$::jsonb, $r$["How map orientation evolved over time."]$r$::jsonb, $r$正確答案：(C)How map orientation evolved over time.。$r$, $r${"paperNumber":43,"paper":"115 學測英文","source":"gsat-115","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$31196f5cc4280b9621e60138e8ef633fbf90e8b4fe31fbb65243419aca485767$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31196f5cc4280b9621e60138e8ef633fbf90e8b4fe31fbb65243419aca485767$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第43-46題】
Have you ever wondered why north comes at the top of a map? Well, north may seem a natural choice for the top spot today, but that wasn’t always the case.
Documents from ancient times indicate that many maps in early ages were pointing to the east, where the sun rose. In ancient India, for example, maps were most likely oriented to the east. Though there is no physical evidence to support this, the word dakshina “south” in Indian languages also means “right,” suggesting that ancient Indians were oriented toward the east, and therefore south was on their right-hand side. Ample evidences from the Old Testament also suggest that east was at the top of maps in pre-Biblical and Biblical eras, a reason why east is still referred to as the “Orient” today.
In the oldest surviving maps, south is at the top, and north points down. Early Egyptian maps showed south on top, most likely because the Nile, vital to Egyptian livelihood, originated in the south. As rivers were believed to flow downward, “up” was therefore south. Map makers in Arabia also drew maps with south on top since the earliest Muslims lived north of Mecca, and a south-oriented map would show the followers looking up toward their holy city.
The preference for north arose during the European age of exploration. At the time, sailors relied on the North Star to find their way across the Mediterranean and later the Atlantic. By the 16th century, when Europe’s search for trading routes was at its peak, maps became Eurocentric, with north on top. The expansion of European imperialism in the following centuries further established the “north up” practice as the standard.
Today, map orientation is taking on a new perspective. In perhaps our most common interaction with maps—the use of GPS systems on our phones and in our cars, directions have ceased to be as important. The layouts are dynamic, oriented toward our travel path.
So, perhaps the north-on-top practice is less a rule and more a blip. After centuries of technological advancements, it seems we’ve ended up right where we began in ancient times: with ourselves in the middle, and our destinations at the top.

What does “this” refer to in the second paragraph?$r$, $r$["The word dakshina.","Physical evidence.","Ancient India.","East-orientation of maps."]$r$::jsonb, $r$["East-orientation of maps."]$r$::jsonb, $r$正確答案：(D)East-orientation of maps.。$r$, $r${"paperNumber":44,"paper":"115 學測英文","source":"gsat-115","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$3b2b8ea3251d4efbd8a85758bb77bd6e13f25525999c5974874adeb9695d513a$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3b2b8ea3251d4efbd8a85758bb77bd6e13f25525999c5974874adeb9695d513a$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第43-46題】
Have you ever wondered why north comes at the top of a map? Well, north may seem a natural choice for the top spot today, but that wasn’t always the case.
Documents from ancient times indicate that many maps in early ages were pointing to the east, where the sun rose. In ancient India, for example, maps were most likely oriented to the east. Though there is no physical evidence to support this, the word dakshina “south” in Indian languages also means “right,” suggesting that ancient Indians were oriented toward the east, and therefore south was on their right-hand side. Ample evidences from the Old Testament also suggest that east was at the top of maps in pre-Biblical and Biblical eras, a reason why east is still referred to as the “Orient” today.
In the oldest surviving maps, south is at the top, and north points down. Early Egyptian maps showed south on top, most likely because the Nile, vital to Egyptian livelihood, originated in the south. As rivers were believed to flow downward, “up” was therefore south. Map makers in Arabia also drew maps with south on top since the earliest Muslims lived north of Mecca, and a south-oriented map would show the followers looking up toward their holy city.
The preference for north arose during the European age of exploration. At the time, sailors relied on the North Star to find their way across the Mediterranean and later the Atlantic. By the 16th century, when Europe’s search for trading routes was at its peak, maps became Eurocentric, with north on top. The expansion of European imperialism in the following centuries further established the “north up” practice as the standard.
Today, map orientation is taking on a new perspective. In perhaps our most common interaction with maps—the use of GPS systems on our phones and in our cars, directions have ceased to be as important. The layouts are dynamic, oriented toward our travel path.
So, perhaps the north-on-top practice is less a rule and more a blip. After centuries of technological advancements, it seems we’ve ended up right where we began in ancient times: with ourselves in the middle, and our destinations at the top.

Which of the following is closest in meaning to “a blip” in the last paragraph?$r$, $r$["A temporary state.","An urgent need.","A critical decision.","An advanced system."]$r$::jsonb, $r$["A temporary state."]$r$::jsonb, $r$正確答案：(A)A temporary state.。$r$, $r${"paperNumber":45,"paper":"115 學測英文","source":"gsat-115","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$c39c5ce66460975cd5195609bdd8d07f4550c11a8879028d99a92b1e9f651fc8$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c39c5ce66460975cd5195609bdd8d07f4550c11a8879028d99a92b1e9f651fc8$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第43-46題】
Have you ever wondered why north comes at the top of a map? Well, north may seem a natural choice for the top spot today, but that wasn’t always the case.
Documents from ancient times indicate that many maps in early ages were pointing to the east, where the sun rose. In ancient India, for example, maps were most likely oriented to the east. Though there is no physical evidence to support this, the word dakshina “south” in Indian languages also means “right,” suggesting that ancient Indians were oriented toward the east, and therefore south was on their right-hand side. Ample evidences from the Old Testament also suggest that east was at the top of maps in pre-Biblical and Biblical eras, a reason why east is still referred to as the “Orient” today.
In the oldest surviving maps, south is at the top, and north points down. Early Egyptian maps showed south on top, most likely because the Nile, vital to Egyptian livelihood, originated in the south. As rivers were believed to flow downward, “up” was therefore south. Map makers in Arabia also drew maps with south on top since the earliest Muslims lived north of Mecca, and a south-oriented map would show the followers looking up toward their holy city.
The preference for north arose during the European age of exploration. At the time, sailors relied on the North Star to find their way across the Mediterranean and later the Atlantic. By the 16th century, when Europe’s search for trading routes was at its peak, maps became Eurocentric, with north on top. The expansion of European imperialism in the following centuries further established the “north up” practice as the standard.
Today, map orientation is taking on a new perspective. In perhaps our most common interaction with maps—the use of GPS systems on our phones and in our cars, directions have ceased to be as important. The layouts are dynamic, oriented toward our travel path.
So, perhaps the north-on-top practice is less a rule and more a blip. After centuries of technological advancements, it seems we’ve ended up right where we began in ancient times: with ourselves in the middle, and our destinations at the top.

Which of the following statements is true?$r$, $r$["Sailors took the North Star as their final destination.","The GPS system has a fixed direction for orientation.","South was placed at the top of maps in the pre-Biblical era.","Old Islamic maps put south at the top for religious purposes."]$r$::jsonb, $r$["Old Islamic maps put south at the top for religious purposes."]$r$::jsonb, $r$正確答案：(D)Old Islamic maps put south at the top for religious purposes.。$r$, $r${"paperNumber":46,"paper":"115 學測英文","source":"gsat-115","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$783b2a7c0fabe99dc1c51a2522927c56601ebe9c20c559d2e71aa6972852f2cd$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$783b2a7c0fabe99dc1c51a2522927c56601ebe9c20c559d2e71aa6972852f2cd$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第47-50題】
Located along the sparkling coastline of the Pacific Ocean, Wonder Village is a famous indigenous district in eastern Taiwan. The historic village exhibits the traditional way of life of the tribe there. However, it does not live in the past. As numerous new restaurants and shops have sprung up in recent years, it has become not only a cultural center but also a unique commercial zone. The following six shops are examples of some of the specialty stores there.
A. Oh Eco
Greatly concerned about the presence of fake “green” products on the market, Alice Bao decided to open this shop. She sells environmentally friendly items such as reusable bottles, bamboo toothbrushes, and soy candles. “Here everyone looks out for each other and the neighborhood,” she says. “There’s a sense of community in the area.”
B. After Work
Neighborhood beer lovers rejoiced when After Work moved in last summer. “We knew we were coming into a really cool neighborhood,” says co-owner Joey Ma. Aside from handcrafted beer, the menu boasts hand-made gourmet pizzas such as the Yummy Duck n’ Cheese, loaded with roast duck and, yes, creamy delicious cheese. A truly unique blend!
C. Aroma Paradise
The fragrances at this scent shop are largely customized to meet the individual shopper’s taste. Owner Joseph Tang says he knew the idea would work well in this unique district: “Each store is one of a kind in Wonder Village,” he states. “Aroma Paradise wants to create a paradise for those who are looking for fragrance made for their special preferences.”
D. Something Different
Looking for something unique? Yes, at this tiny antique store you can always find, as promised, something different. Open since 1996, the store features traditional-style home accessories, ranging from cabinets and chairs to picture frames and decorative mirrors.
E. Beyond World
Owner Foting Mayaw opened this boutique in what he calls “the most fascinating area in Taiwan.” The shop focuses on selling various “good goods” that showcase the skill and spirit of neighborhood artisans. From fashion items to rice snacks, it carries products only from local makers and small businesses owned by indigenous people.
F. The Pinery
This restaurant got its name from the pineapple farms that once populated the area. Indeed, the fruit appears in some innovative menu items (e.g., pineapple jam on the burger). “Wonder Village is much more than just a tourist destination,” says owner Carol Hon. “It is a place where the old meets the new: diverse, unique, and always full of surprises.”

47-48 下列簡短敘述摘記上方文章重點。請從文章中找出兩個單詞，分別填入下列句子空格中，並視句型結構需要做適當的字形變化，使句子語意完整、語法正確，並符合全文文意。每格限填一個單詞（word）。（填充題，4分）
Wonder Village, a famous tourist site, is characterized by its diversity and uniqueness. It is a place where the old meets the new—where tradition coexists harmoniously with ＿＿＿＿ , and local features are perfectly 48 with foreign elements.$r$, $r$[]$r$::jsonb, $r$["innovation"]$r$::jsonb, $r$正確答案：innovation。$r$, $r${"paperNumber":47,"paper":"115 學測英文","source":"gsat-115","group":"47-50","section":"混合題","blanks":[{"hint":"47","points":2,"answers":["innovation"]}],"images":[{"src":"/gsat-115-mixed-map.png","alt":"圖 map"}]}$r$::jsonb, $r$9e3a2e62348884a688a589abe734bcf89c842da288099508043f6f1cf3af7691$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9e3a2e62348884a688a589abe734bcf89c842da288099508043f6f1cf3af7691$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第47-50題】
Located along the sparkling coastline of the Pacific Ocean, Wonder Village is a famous indigenous district in eastern Taiwan. The historic village exhibits the traditional way of life of the tribe there. However, it does not live in the past. As numerous new restaurants and shops have sprung up in recent years, it has become not only a cultural center but also a unique commercial zone. The following six shops are examples of some of the specialty stores there.
A. Oh Eco
Greatly concerned about the presence of fake “green” products on the market, Alice Bao decided to open this shop. She sells environmentally friendly items such as reusable bottles, bamboo toothbrushes, and soy candles. “Here everyone looks out for each other and the neighborhood,” she says. “There’s a sense of community in the area.”
B. After Work
Neighborhood beer lovers rejoiced when After Work moved in last summer. “We knew we were coming into a really cool neighborhood,” says co-owner Joey Ma. Aside from handcrafted beer, the menu boasts hand-made gourmet pizzas such as the Yummy Duck n’ Cheese, loaded with roast duck and, yes, creamy delicious cheese. A truly unique blend!
C. Aroma Paradise
The fragrances at this scent shop are largely customized to meet the individual shopper’s taste. Owner Joseph Tang says he knew the idea would work well in this unique district: “Each store is one of a kind in Wonder Village,” he states. “Aroma Paradise wants to create a paradise for those who are looking for fragrance made for their special preferences.”
D. Something Different
Looking for something unique? Yes, at this tiny antique store you can always find, as promised, something different. Open since 1996, the store features traditional-style home accessories, ranging from cabinets and chairs to picture frames and decorative mirrors.
E. Beyond World
Owner Foting Mayaw opened this boutique in what he calls “the most fascinating area in Taiwan.” The shop focuses on selling various “good goods” that showcase the skill and spirit of neighborhood artisans. From fashion items to rice snacks, it carries products only from local makers and small businesses owned by indigenous people.
F. The Pinery
This restaurant got its name from the pineapple farms that once populated the area. Indeed, the fruit appears in some innovative menu items (e.g., pineapple jam on the burger). “Wonder Village is much more than just a tourist destination,” says owner Carol Hon. “It is a place where the old meets the new: diverse, unique, and always full of surprises.”

47-48 下列簡短敘述摘記上方文章重點。請從文章中找出兩個單詞，分別填入下列句子空格中，並視句型結構需要做適當的字形變化，使句子語意完整、語法正確，並符合全文文意。每格限填一個單詞（word）。（填充題，4分）
Wonder Village, a famous tourist site, is characterized by its diversity and uniqueness. It is a place where the old meets the new—where tradition coexists harmoniously with 47 , and local features are perfectly ＿＿＿＿ with foreign elements.$r$, $r$[]$r$::jsonb, $r$["blended"]$r$::jsonb, $r$正確答案：blended。$r$, $r${"paperNumber":48,"paper":"115 學測英文","source":"gsat-115","group":"47-50","section":"混合題","blanks":[{"hint":"48","points":2,"answers":["blended"]}]}$r$::jsonb, $r$72041e1199aff77a4b330e27ba26509d21ed06ae2871595fb3c648e3f9d3ae4c$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$72041e1199aff77a4b330e27ba26509d21ed06ae2871595fb3c648e3f9d3ae4c$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第47-50題】
Located along the sparkling coastline of the Pacific Ocean, Wonder Village is a famous indigenous district in eastern Taiwan. The historic village exhibits the traditional way of life of the tribe there. However, it does not live in the past. As numerous new restaurants and shops have sprung up in recent years, it has become not only a cultural center but also a unique commercial zone. The following six shops are examples of some of the specialty stores there.
A. Oh Eco
Greatly concerned about the presence of fake “green” products on the market, Alice Bao decided to open this shop. She sells environmentally friendly items such as reusable bottles, bamboo toothbrushes, and soy candles. “Here everyone looks out for each other and the neighborhood,” she says. “There’s a sense of community in the area.”
B. After Work
Neighborhood beer lovers rejoiced when After Work moved in last summer. “We knew we were coming into a really cool neighborhood,” says co-owner Joey Ma. Aside from handcrafted beer, the menu boasts hand-made gourmet pizzas such as the Yummy Duck n’ Cheese, loaded with roast duck and, yes, creamy delicious cheese. A truly unique blend!
C. Aroma Paradise
The fragrances at this scent shop are largely customized to meet the individual shopper’s taste. Owner Joseph Tang says he knew the idea would work well in this unique district: “Each store is one of a kind in Wonder Village,” he states. “Aroma Paradise wants to create a paradise for those who are looking for fragrance made for their special preferences.”
D. Something Different
Looking for something unique? Yes, at this tiny antique store you can always find, as promised, something different. Open since 1996, the store features traditional-style home accessories, ranging from cabinets and chairs to picture frames and decorative mirrors.
E. Beyond World
Owner Foting Mayaw opened this boutique in what he calls “the most fascinating area in Taiwan.” The shop focuses on selling various “good goods” that showcase the skill and spirit of neighborhood artisans. From fashion items to rice snacks, it carries products only from local makers and small businesses owned by indigenous people.
F. The Pinery
This restaurant got its name from the pineapple farms that once populated the area. Indeed, the fruit appears in some innovative menu items (e.g., pineapple jam on the burger). “Wonder Village is much more than just a tourist destination,” says owner Carol Hon. “It is a place where the old meets the new: diverse, unique, and always full of surprises.”

49. While visiting Wonder Village, the Chen family decide to buy the following items as souvenirs:
(1) a 19th century oil lamp
(2) recycled plastic sunglasses
(3) an aboriginal wooden beads necklace
Which stores should they go to for these items?
請選出商店名稱前的英文大寫字母（如 A、B、C 等），並劃記在「答題卷」作答區內。（多選題，4 分）$r$, $r$["A. Oh Eco","B. After Work","C. Aroma Paradise","D. Something Different","E. Beyond World","F. The Pinery"]$r$::jsonb, $r$["A. Oh Eco","D. Something Different","E. Beyond World"]$r$::jsonb, $r$正確答案：A、D、E。$r$, $r${"paperNumber":49,"paper":"115 學測英文","source":"gsat-115","group":"47-50","section":"混合題","pickCount":3}$r$::jsonb, $r$c0ba7f50f57575d8fa53d98bec5912f9ecfe931cb6c7a1bc06e2972a00d90fb2$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c0ba7f50f57575d8fa53d98bec5912f9ecfe931cb6c7a1bc06e2972a00d90fb2$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第47-50題】
Located along the sparkling coastline of the Pacific Ocean, Wonder Village is a famous indigenous district in eastern Taiwan. The historic village exhibits the traditional way of life of the tribe there. However, it does not live in the past. As numerous new restaurants and shops have sprung up in recent years, it has become not only a cultural center but also a unique commercial zone. The following six shops are examples of some of the specialty stores there.
A. Oh Eco
Greatly concerned about the presence of fake “green” products on the market, Alice Bao decided to open this shop. She sells environmentally friendly items such as reusable bottles, bamboo toothbrushes, and soy candles. “Here everyone looks out for each other and the neighborhood,” she says. “There’s a sense of community in the area.”
B. After Work
Neighborhood beer lovers rejoiced when After Work moved in last summer. “We knew we were coming into a really cool neighborhood,” says co-owner Joey Ma. Aside from handcrafted beer, the menu boasts hand-made gourmet pizzas such as the Yummy Duck n’ Cheese, loaded with roast duck and, yes, creamy delicious cheese. A truly unique blend!
C. Aroma Paradise
The fragrances at this scent shop are largely customized to meet the individual shopper’s taste. Owner Joseph Tang says he knew the idea would work well in this unique district: “Each store is one of a kind in Wonder Village,” he states. “Aroma Paradise wants to create a paradise for those who are looking for fragrance made for their special preferences.”
D. Something Different
Looking for something unique? Yes, at this tiny antique store you can always find, as promised, something different. Open since 1996, the store features traditional-style home accessories, ranging from cabinets and chairs to picture frames and decorative mirrors.
E. Beyond World
Owner Foting Mayaw opened this boutique in what he calls “the most fascinating area in Taiwan.” The shop focuses on selling various “good goods” that showcase the skill and spirit of neighborhood artisans. From fashion items to rice snacks, it carries products only from local makers and small businesses owned by indigenous people.
F. The Pinery
This restaurant got its name from the pineapple farms that once populated the area. Indeed, the fruit appears in some innovative menu items (e.g., pineapple jam on the burger). “Wonder Village is much more than just a tourist destination,” says owner Carol Hon. “It is a place where the old meets the new: diverse, unique, and always full of surprises.”

50. Which phrase is used by Joseph Tang to describe the “uniqueness” of the stores in Wonder Village?（簡答題，2 分）

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["one of a kind"]$r$::jsonb, $r$正確答案：one of a kind。$r$, $r${"paperNumber":50,"paper":"115 學測英文","source":"gsat-115","group":"47-50","section":"混合題","blanks":[{"hint":"50","points":2,"answers":["one of a kind"]}]}$r$::jsonb, $r$61c86afd1d02250ebcb038137887974a2d1d1ae907f573df62f41141ab7c60fb$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$61c86afd1d02250ebcb038137887974a2d1d1ae907f573df62f41141ab7c60fb$r$);

-- Q51 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$請將以下中文句子譯成正確、通順、達意的英文：
現在越來越多高中英文老師已經增加在課堂上使用英文的百分比。$r$, $r$[]$r$::jsonb, $r$["Nowadays, more and more senior high school English teachers have increased the percentage of using English in class."]$r$::jsonb, $r$Nowadays, more and more senior high school English teachers have increased the percentage of using English in class.$r$, $r${"paperNumber":51,"paper":"115 學測英文","source":"gsat-115","group":"中譯英","section":"中譯英","referenceAnswer":"Nowadays, more and more senior high school English teachers have increased the percentage of using English in class.","maxPoints":4,"alternates":["Now, more and more senior high school English teachers have increased the percentage of using English in class.","Nowadays, more and more senior high school English teachers have increased the percentage of English use in class.","Now, more and more senior high school English teachers have increased the percentage of English use in class."]}$r$::jsonb, $r$38cc5b7dfa0239047388018fc874794cf073a1e005f258d2a209850c35a910bc$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$38cc5b7dfa0239047388018fc874794cf073a1e005f258d2a209850c35a910bc$r$);

-- Q52 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$請將以下中文句子譯成正確、通順、達意的英文：
他們將學生依英語能力分成不同組別，進行多樣的聽、說活動。$r$, $r$[]$r$::jsonb, $r$["They divide students into different groups based on their English ability and conduct various listening and speaking activities."]$r$::jsonb, $r$They divide students into different groups based on their English ability and conduct various listening and speaking activities.$r$, $r${"paperNumber":52,"paper":"115 學測英文","source":"gsat-115","group":"中譯英","section":"中譯英","referenceAnswer":"They divide students into different groups based on their English ability and conduct various listening and speaking activities.","maxPoints":4,"alternates":["They divide students into different groups based on their English proficiency and conduct various listening and speaking activities.","They divide students into different groups based on their English ability and conduct diverse listening and speaking activities.","They divide students into different groups based on their English ability and conduct a variety of listening and speaking activities.","They divide students into different groups based on their English proficiency and conduct diverse listening and speaking activities.","They divide students into different groups based on their English proficiency and conduct a variety of listening and speaking activities."]}$r$::jsonb, $r$e8e89641ae11385a8aca64700836071887c94124dc5e2d2469e990858f25e607$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8e89641ae11385a8aca64700836071887c94124dc5e2d2469e990858f25e607$r$);

-- Q53 (英文作文）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$115 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少120個單詞（words）。
提示：近年來養寵物的風氣在臺灣日漸普遍，而寵物在人們生活中的角色也與過去不同。請以此為主題，並參照下列圖片，寫一篇英文作文，文分兩段。第一段描述這些圖片中所呈現的現象；第二段則根據你自身的經驗或觀察，說明此現象的原因以及可能的影響。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"115 學測英文","source":"gsat-115","group":"英文作文","section":"英文作文","maxPoints":20,"rubric":"英文作文依考生在內容、組織、文法句構、字彙拼字之表現評分，各項得分加總後給予一個整體分數（holistic score）。閱卷委員在評閱考生的作答內容後，再依其內容是否切題、組織是否具連貫性、句子結構與文法、用字是否適切表達文意，及拼字與標點符號使用是否正確等要項，進行評分；為確保評分一致性，試閱時，閱卷委員皆須完全熟悉及理解各分項的評分標準（分項說明詳見表一）。字數明顯不足者，扣總分1分；未分段者，亦扣總分1分。\n表一、英文作文評分指標：內容—優：主題（句）清楚切題，並有具體、完整的相關細節支持；可：主題不夠清楚或突顯，部分相關敘述發展不全；差：主題不明，大部分相關敘述發展不全或與主題無關；劣：幾乎沒有內容或文意難辨。組織—優：重點分明，有開頭、發展、結尾，前後連貫，轉承語使用得當；可：重點安排不妥，前後發展比例與轉承語使用欠妥；差：重點不明、前後連貫性差；劣：毫無重點、前後不連貫。文法、句構—優：文法、格式、標點幾乎無誤，文句結構富變化；可：文法、格式、標點偶有錯誤，但不影響文意表達；差：文法、格式、標點錯誤多，明顯影響文意表達；劣：文法、格式、標點幾乎全錯，嚴重影響文意表達。字彙、拼字—優：用字精確、得宜，拼字、大小寫幾乎無誤；可：字詞單調、重複，用字偶有不當，拼字、大小寫偶有錯誤，但不影響文意表達；差：用字、拼字、大小寫錯誤多，明顯影響文意表達；劣：用字、拼字幾乎全錯，嚴重影響文意表達。\n0分：空白、完全文不對題或離題、完全抄襲選文、文句完全錯誤或文字不足成句。","imagePrompt":"Picture A (left photo): in a park, several families walk with dogs riding in pet strollers and a wagon; adults hold small dogs, and two young children sit in a wagon. Picture B (right, two panels): left panel — a family at home, the mother bottle-feeding a baby while the father and a young son do homework at a table; right panel — a couple at home feeding two small dogs (a white dog and a Shiba Inu wearing clothes) at a low table with bowls of food.","images":[{"src":"/gsat-115-essay-a.jpg","alt":"圖 A"},{"src":"/gsat-115-essay-b.jpg","alt":"圖 B"}]}$r$::jsonb, $r$3a2f0fe47afe6b9e28d40e3114f900061b02ae69afb39c7ad7d8a0d4bcfdfc63$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3a2f0fe47afe6b9e28d40e3114f900061b02ae69afb39c7ad7d8a0d4bcfdfc63$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8ebb145186e1f6618d7787147b0c1b40fc19b9be5245522875775f6b594aad11$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":1,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8ebb145186e1f6618d7787147b0c1b40fc19b9be5245522875775f6b594aad11$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a5ca7f065b777f83112626eba72cfaf980c1aa4c50fb6f2e2642076e8917a3e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":2,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a5ca7f065b777f83112626eba72cfaf980c1aa4c50fb6f2e2642076e8917a3e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0c108e93b307ca607f17d8c62993663b8a35fb32577c40798a1ffa06754a1bda$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":3,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0c108e93b307ca607f17d8c62993663b8a35fb32577c40798a1ffa06754a1bda$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a601fd7c97c1ab79dd6105c68af8af697b83cc7ce31e39bfe72f8f31b9c649d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":4,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a601fd7c97c1ab79dd6105c68af8af697b83cc7ce31e39bfe72f8f31b9c649d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6512dcf03e4c44cbfff25e6991bfae88c7d147b63908632e7d5a8c8f8298cc20$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":5,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6512dcf03e4c44cbfff25e6991bfae88c7d147b63908632e7d5a8c8f8298cc20$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b2831e455074dbd7c1c89d712e6ad53d08e8e959bd2989aabb2a8b32493da079$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":6,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b2831e455074dbd7c1c89d712e6ad53d08e8e959bd2989aabb2a8b32493da079$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b8bbdf60e1a0477ecbe8354243a8854e4702751af69ef4df2f308d4905909b8e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":7,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b8bbdf60e1a0477ecbe8354243a8854e4702751af69ef4df2f308d4905909b8e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b3dbb4cc641059b59b09d01807d9372297cb88ad9b18c01be36d28742fe02c5b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":8,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b3dbb4cc641059b59b09d01807d9372297cb88ad9b18c01be36d28742fe02c5b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$efa9db72186e6487c8b48b2669564e5bf39622cbfa1b0c8a1eb154c325035fbb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":9,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$efa9db72186e6487c8b48b2669564e5bf39622cbfa1b0c8a1eb154c325035fbb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9bdd3b8ad7591d3a7b9325df1b1dad248dbaa763449ec46c9e653742c1612f39$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":10,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9bdd3b8ad7591d3a7b9325df1b1dad248dbaa763449ec46c9e653742c1612f39$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4b90166ae1cb274778fa5547489d32969ee8d749187d3ac1c0ec98dbec296dc0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":11,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4b90166ae1cb274778fa5547489d32969ee8d749187d3ac1c0ec98dbec296dc0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$83e46cb7ff856663164a86b0b2aac527ad9d36fcdcd740182dce1d687f6b5016$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":12,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$83e46cb7ff856663164a86b0b2aac527ad9d36fcdcd740182dce1d687f6b5016$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1bb055948d28a53ecb91dbbcd17e0acbee59ce01afdaec60e7936875e19a1a0e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":13,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1bb055948d28a53ecb91dbbcd17e0acbee59ce01afdaec60e7936875e19a1a0e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e38c2c862330b2b626d2ac2bbb778a80f1f2b52044f2f70273122490fbe6499c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":14,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e38c2c862330b2b626d2ac2bbb778a80f1f2b52044f2f70273122490fbe6499c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e7650b18a426cc78e8640bc50b950fe53999cd085629c5c0f292107fc5974bbe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":15,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e7650b18a426cc78e8640bc50b950fe53999cd085629c5c0f292107fc5974bbe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b9b960b84e7dfaf5620587be30d2928f736a768eb421996de8754cb1d0d39de$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":16,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b9b960b84e7dfaf5620587be30d2928f736a768eb421996de8754cb1d0d39de$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c4a3c1e6e0ee845bcd6ddcc84a51604c3eeac1bcf0eda2abc77b32e44e3a8491$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":17,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c4a3c1e6e0ee845bcd6ddcc84a51604c3eeac1bcf0eda2abc77b32e44e3a8491$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$197c823bb4a37f296e5c73ea620a4f049db0ad23d39540b4359fe8dccc091243$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":18,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$197c823bb4a37f296e5c73ea620a4f049db0ad23d39540b4359fe8dccc091243$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f2928010b630cde77ccfec0ecc3bbec55931a364f5bf9d7766aa1ad4a992a254$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":19,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f2928010b630cde77ccfec0ecc3bbec55931a364f5bf9d7766aa1ad4a992a254$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c658677e2d32094b1f4379aebb4e070bb809cd0aebc317929a5ad7bdf386b93b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":20,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c658677e2d32094b1f4379aebb4e070bb809cd0aebc317929a5ad7bdf386b93b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a9e8b5f797f5df9f9e281db75e22c9474b9c06579d1a1facd261b8afed734877$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":21,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a9e8b5f797f5df9f9e281db75e22c9474b9c06579d1a1facd261b8afed734877$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$93bb28f4094b3b06d4e642a2de8ca4954f985b50609596da969df4c44c5f0e6b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":22,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$93bb28f4094b3b06d4e642a2de8ca4954f985b50609596da969df4c44c5f0e6b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6bd79310728d6198487b44ee7e49bfd62ae1250c746669a668f71a60fe44c8ac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":23,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6bd79310728d6198487b44ee7e49bfd62ae1250c746669a668f71a60fe44c8ac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7284c5fba69a7164ecb24225120b27ffd2c7a1bb10a87f2a2bdf952eb437123f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":24,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7284c5fba69a7164ecb24225120b27ffd2c7a1bb10a87f2a2bdf952eb437123f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07b07d6e6bfdac5b0fab9a13e5f10629bab10616010aeecaeabc9624abbda527$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":25,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07b07d6e6bfdac5b0fab9a13e5f10629bab10616010aeecaeabc9624abbda527$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7bf6aaea688aec16dd5fd8727b3af6b62b9d56390739a9144a80f9e3a0db0837$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":26,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7bf6aaea688aec16dd5fd8727b3af6b62b9d56390739a9144a80f9e3a0db0837$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea4afc986d3aa185992e10bf7ffcce046275a73efba5194eb48d62adaa6d2fa7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":27,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea4afc986d3aa185992e10bf7ffcce046275a73efba5194eb48d62adaa6d2fa7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d953103055ad98eefdebafb3bebe2cdf458c1d4dc2cd0b46fb89d1bdba57a42b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":28,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d953103055ad98eefdebafb3bebe2cdf458c1d4dc2cd0b46fb89d1bdba57a42b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$666d0eed612b2b984642c26c31a74bdbbd5d865e8bfa8569a7a9b16b4d6b7ddd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":29,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$666d0eed612b2b984642c26c31a74bdbbd5d865e8bfa8569a7a9b16b4d6b7ddd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d69cb251a0064d4991a602c4db75695b8d51aed671190aeef1f6705c01ae1aef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":30,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d69cb251a0064d4991a602c4db75695b8d51aed671190aeef1f6705c01ae1aef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$340505698085733bac3ca121c859c32b94a664ee6c7736a5a86c08da79ed28ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":31,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$340505698085733bac3ca121c859c32b94a664ee6c7736a5a86c08da79ed28ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ff0a09637a90b796515b57952e9a9125e6112025f5af747a2faaf50878e9d195$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":32,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ff0a09637a90b796515b57952e9a9125e6112025f5af747a2faaf50878e9d195$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$376679b4cbeefe6bb4219e41f19a0bde52fc915d3107c5cbbaa6ecab136c48a2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":33,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$376679b4cbeefe6bb4219e41f19a0bde52fc915d3107c5cbbaa6ecab136c48a2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1cd0156da1dba1a1e1d4efe0f71361f0512d7b9165c26a5c3fdac92072e0e7b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":34,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1cd0156da1dba1a1e1d4efe0f71361f0512d7b9165c26a5c3fdac92072e0e7b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f1bfb2794dd2811d788f5211083351ce7db88b1b05ff94d353c529824df52a80$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":35,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f1bfb2794dd2811d788f5211083351ce7db88b1b05ff94d353c529824df52a80$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2d86928e769e9dc147f13320a13f9de487e279b7cb0b9b97d0318123f3a4175e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":36,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2d86928e769e9dc147f13320a13f9de487e279b7cb0b9b97d0318123f3a4175e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ba784e3bbdbc879c79d87a4582491a9bd9766ebddc3333a7f4e7c01182dbdf4e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":37,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ba784e3bbdbc879c79d87a4582491a9bd9766ebddc3333a7f4e7c01182dbdf4e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1eb7e5ec45e4d198efeb9fc1193ef655e63f04e8cd6d02ec38f88147a1b92723$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":38,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1eb7e5ec45e4d198efeb9fc1193ef655e63f04e8cd6d02ec38f88147a1b92723$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$54e05ccf2a89e9c6e3ca17ee58e46b82876f4d818c34b2dbf39a22675a4cd41d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":39,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$54e05ccf2a89e9c6e3ca17ee58e46b82876f4d818c34b2dbf39a22675a4cd41d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5ebb692f2ee2c68f0c2561cb85ce08029f1a2f438b495a1c5c82f937193a6ffb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":40,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5ebb692f2ee2c68f0c2561cb85ce08029f1a2f438b495a1c5c82f937193a6ffb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eb4b453917c12abb6a40453b6a9c617a74639c4d592d75575e54da38eaf7d168$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":41,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eb4b453917c12abb6a40453b6a9c617a74639c4d592d75575e54da38eaf7d168$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78dcb63db395e30f2362deefdc3cb5de14ec98fafb460b6f9249665923629d23$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":42,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78dcb63db395e30f2362deefdc3cb5de14ec98fafb460b6f9249665923629d23$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31196f5cc4280b9621e60138e8ef633fbf90e8b4fe31fbb65243419aca485767$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":43,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31196f5cc4280b9621e60138e8ef633fbf90e8b4fe31fbb65243419aca485767$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3b2b8ea3251d4efbd8a85758bb77bd6e13f25525999c5974874adeb9695d513a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":44,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3b2b8ea3251d4efbd8a85758bb77bd6e13f25525999c5974874adeb9695d513a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c39c5ce66460975cd5195609bdd8d07f4550c11a8879028d99a92b1e9f651fc8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":45,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c39c5ce66460975cd5195609bdd8d07f4550c11a8879028d99a92b1e9f651fc8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$783b2a7c0fabe99dc1c51a2522927c56601ebe9c20c559d2e71aa6972852f2cd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":46,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$783b2a7c0fabe99dc1c51a2522927c56601ebe9c20c559d2e71aa6972852f2cd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e3a2e62348884a688a589abe734bcf89c842da288099508043f6f1cf3af7691$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":47,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e3a2e62348884a688a589abe734bcf89c842da288099508043f6f1cf3af7691$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$72041e1199aff77a4b330e27ba26509d21ed06ae2871595fb3c648e3f9d3ae4c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":48,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$72041e1199aff77a4b330e27ba26509d21ed06ae2871595fb3c648e3f9d3ae4c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c0ba7f50f57575d8fa53d98bec5912f9ecfe931cb6c7a1bc06e2972a00d90fb2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":49,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c0ba7f50f57575d8fa53d98bec5912f9ecfe931cb6c7a1bc06e2972a00d90fb2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$61c86afd1d02250ebcb038137887974a2d1d1ae907f573df62f41141ab7c60fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":50,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$61c86afd1d02250ebcb038137887974a2d1d1ae907f573df62f41141ab7c60fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$38cc5b7dfa0239047388018fc874794cf073a1e005f258d2a209850c35a910bc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":51,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$38cc5b7dfa0239047388018fc874794cf073a1e005f258d2a209850c35a910bc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8e89641ae11385a8aca64700836071887c94124dc5e2d2469e990858f25e607$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":52,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8e89641ae11385a8aca64700836071887c94124dc5e2d2469e990858f25e607$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab","source":"gsat-115"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3a2f0fe47afe6b9e28d40e3114f900061b02ae69afb39c7ad7d8a0d4bcfdfc63$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$115 學測英文$r$, $r${"paperNumber":53,"source":"gsat-115"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3a2f0fe47afe6b9e28d40e3114f900061b02ae69afb39c7ad7d8a0d4bcfdfc63$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub, 1 bank, 53 questions, 53 memberships, 53 sources for this paper.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$38aff33d-7619-5c9c-8620-ac6f8cc2a5ab$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:38aff33d-7619-5c9c-8620-ac6f8cc2a5ab$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$c6d13f4a-3b1e-5234-970e-ff53ce248a7c$r$::uuid) AS memberships;
