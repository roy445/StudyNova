-- SCORE RANGES (級距）: NO 級距/級分 conversion table exists in any of the supplied PDFs for this year (paper + key + scoring guide all checked); none is stored and none is invented. Wei will provide 級距 details separately.
-- 114 學年度學科能力測驗 英文考科（114 學測英文）：
-- 53 questions (single 46, multiple 1, fill 3, translation 2, essay 1),
-- auto-scored target_score 72 (translation 8 pts judged separately by AI on meaning; essay 20 pts NOT scored — rubric shown for self-review).
-- Source: Wei's files 114-51c8d9f7.pdf (paper), 114-f96658a0.pdf (MC key), 114.pdf (non-MC scoring guide).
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
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The blank is a whole missing sentence; the stem states where the blank is located in the passage.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The blank is a whole missing sentence; the stem states where the blank is located in the passage.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The blank is a whole missing sentence; the stem states where the blank is located in the passage.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The blank is a whole missing sentence; the stem states where the blank is located in the passage.
-- FLAG: The four options are pictures printed in the paper, not words; each option below describes the picture as printed.
-- FLAG: The scoring guide accepts two words for this blank: entertaining or educating.
-- FLAG: The scoring guide accepts two words for this blank: confined or caged.
-- FLAG: The paper labels this a 簡答題 (short-answer question, 2 points); it is stored as type "fill" since the scoring guide gives an accepted short answer.
-- FLAG: paperNumber 51 is assigned sequentially after Q50: the paper numbers this item “1” inside Part 3 （中譯英）.
-- FLAG: The scoring guide’s reference uses “imagination and creativity is” (singular verb) as printed; kept verbatim.
-- FLAG: paperNumber 52 is assigned sequentially after Q50: the paper numbers this item “2” inside Part 3 （中譯英）.
-- FLAG: paperNumber 53 is assigned sequentially after Q50: the paper does not number the essay; it is Part 3, item 二 （英文作文）.
-- FLAG: The two contrast photographs carry no printed captions in the paper; they are described from the images and saved as gsat-114-essay-a.jpg (queue) and gsat-114-essay-b.jpg (rainy street).

-- Dedicated question bank for the hub (inserted BEFORE the hub).
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$114 學測英文 專屬題庫$r$, $r$114 學年度學科能力測驗英文考科：官方歷屆試題（選擇題 62 分、混合題 10 分、非選擇題 28 分）。$r$, $r$英文$r$, $r$0$r$, $r$senior$r$, $r$exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990$r$, $r$exam$r$, $r${"examHubId":"432a2452-9c8b-5d79-943a-9fa2d4a2a990","kind":"gsat","year":114}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990$r$);

-- Exam hub (published, any school, not grade-scoped, GSAT).
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$432a2452-9c8b-5d79-943a-9fa2d4a2a990$r$::uuid, $r$114 學測英文$r$, $r$senior$r$, $r$$r$, 0, $r$學測$r$, 72, NULL, NULL, $r$published$r$, $r$114 學測英文：53 題（單選 46、多選 1、填空 3、翻譯 2、作文 1），限時 100 分鐘，自動計分滿分 72 分，翻譯每題另計 4 分，作文 20 分不計分，請對照評分原則自評。答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel":"senior","schoolName":"","grade":0,"subject":"英文","examNumber":"學測","kind":"gsat","year":114,"chapters":[],"units":[],"vocabularyRange":[],"questionTypes":["essay","fill","multiple","single","translation"],"difficulty":"normal","timeLimitSeconds":6000}$r$::jsonb, $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$432a2452-9c8b-5d79-943a-9fa2d4a2a990$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$If you put a ______ under a leaking faucet, you will be surprised at the amount of water collected in 24 hours.$r$, $r$["border","timer","container","marker"]$r$::jsonb, $r$["container"]$r$::jsonb, $r$正確答案：(C)container。$r$, $r${"paperNumber":1,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$6d43dfc9873ee8ce060ec0ea4bbb62a3cf55957163b1feabf3846ab12389209c$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6d43dfc9873ee8ce060ec0ea4bbb62a3cf55957163b1feabf3846ab12389209c$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The local farmers’ market is popular as it offers a variety of fresh seasonal ______ to people in the community.$r$, $r$["produce","fashion","brand","trend"]$r$::jsonb, $r$["produce"]$r$::jsonb, $r$正確答案：(A)produce。$r$, $r${"paperNumber":2,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$10c50b9bf3043fb15f396476dcc00eda3a1b2a588b3aefbd6afefe1175585587$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$10c50b9bf3043fb15f396476dcc00eda3a1b2a588b3aefbd6afefe1175585587$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$As the years have passed by, many of my childhood memories are already ______; I can no longer recall clearly what happened back then.$r$, $r$["blurring","trimming","draining","glaring"]$r$::jsonb, $r$["blurring"]$r$::jsonb, $r$正確答案：(A)blurring。$r$, $r${"paperNumber":3,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$429ef852cd99013d5ac262e382c85963baf8293828a49ba1838b0bcd98fdca90$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$429ef852cd99013d5ac262e382c85963baf8293828a49ba1838b0bcd98fdca90$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Racist remarks are by nature ______ and hurtful, and should be avoided on all occasions.$r$, $r$["excessive","furious","offensive","stubborn"]$r$::jsonb, $r$["offensive"]$r$::jsonb, $r$正確答案：(C)offensive。$r$, $r${"paperNumber":4,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$41dc7e51ab5b12f93028b4bfa39da982da0ede7050760ace88465a9efd8646b5$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$41dc7e51ab5b12f93028b4bfa39da982da0ede7050760ace88465a9efd8646b5$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Not satisfied with the first ______ of her essay, Mary revised it several times before turning it in to the teacher.$r$, $r$["text","brush","draft","plot"]$r$::jsonb, $r$["draft"]$r$::jsonb, $r$正確答案：(C)draft。$r$, $r${"paperNumber":5,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$bc2835befd012d5d5ca4809718cd9516116ab3e1d0882b96880a274037ece82b$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bc2835befd012d5d5ca4809718cd9516116ab3e1d0882b96880a274037ece82b$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Left ______ for years, the deserted house was filled with a thick coating of dust and a smell of old damp wood.$r$, $r$["casual","fragile","remote","vacant"]$r$::jsonb, $r$["vacant"]$r$::jsonb, $r$正確答案：(D)vacant。$r$, $r${"paperNumber":6,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$9eae45da3d30834d5ca5890bf024badd439736a1bf325570f531b000547b96ef$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9eae45da3d30834d5ca5890bf024badd439736a1bf325570f531b000547b96ef$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The high school student showed ______ courage when she helped the old man escape from the fire.$r$, $r$["gigantic","exclusive","multiple","enormous"]$r$::jsonb, $r$["enormous"]$r$::jsonb, $r$正確答案：(D)enormous。$r$, $r${"paperNumber":7,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$370ed58dff06f77fd139a0c36a06f35d622349a2de6139d02e8860ff75a629f1$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$370ed58dff06f77fd139a0c36a06f35d622349a2de6139d02e8860ff75a629f1$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Publicly financed projects are often ______ or delayed during tough economic times due to a lack of resources.$r$, $r$["halted","hatched","possessed","reinforced"]$r$::jsonb, $r$["halted"]$r$::jsonb, $r$正確答案：(A)halted。$r$, $r${"paperNumber":8,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$cce7e48b22aa2b91ecf6f13428612ab7f445260c9051e9dc5f534fb464e638ff$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cce7e48b22aa2b91ecf6f13428612ab7f445260c9051e9dc5f534fb464e638ff$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Despite his busy schedule, the President ______ the school’s graduation ceremony with his presence and a heartwarming speech.$r$, $r$["praised","graced","addressed","credited"]$r$::jsonb, $r$["graced"]$r$::jsonb, $r$正確答案：(B)graced。$r$, $r${"paperNumber":9,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$a9acf57b59c692d07e814f4baddf28bd7be17b32bc554687cc2565093cff5500$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a9acf57b59c692d07e814f4baddf28bd7be17b32bc554687cc2565093cff5500$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The manager of the company was sued for ______ abusing his colleagues, calling them “hopeless losers.”$r$, $r$["verbally","dominantly","legitimately","relevantly"]$r$::jsonb, $r$["verbally"]$r$::jsonb, $r$正確答案：(A)verbally。$r$, $r${"paperNumber":10,"paper":"114 學測英文","source":"gsat-114","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$cf2d68b303859edc43cd08a380cede821ff4c27f70a48e3a0cbb4df828cbc2fd$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf2d68b303859edc43cd08a380cede821ff4c27f70a48e3a0cbb4df828cbc2fd$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In 1995, a group of business and academic leaders met at the home of Juanita Brown and David Isaacs in Mill Valley, California. None of them had any idea they were about to create a social innovation that 11 rapidly around the world.

The group was supposed to have a large-circle discussion in their beautiful garden. Unfortunately, it started pouring. With their plan 12 by the rain, the two dozen participants squeezed into the living room. They broke into small, intimate table conversations, recording their insights on paper tablecloths. They periodically stopped their conversations to switch tables so the insights and ideas might 13 and deepen. As they moved from one table to another, they noticed new ideas emerging from the discussions. This in turn enriched subsequent rounds of conversation. Over the course of the morning, the innovative discussion process 14 a new form of collective effort that transformed the depth, scope, and quality of their discussion.

The World Café was 15 created. Since that rainy morning in Mill Valley, the World Café approach has been applied to multi-group discussions and cooperative actions by businesses, industries, and educational institutions around the world.

None of them had any idea they were about to create a social innovation that 11 rapidly around the world.$r$, $r$["had spread","would spread","had been spreading","would have spread"]$r$::jsonb, $r$["would spread"]$r$::jsonb, $r$正確答案：(B)would spread。$r$, $r${"paperNumber":11,"paper":"114 學測英文","source":"gsat-114","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$fbd713bfcff0dcc9f3e3f0ba8a9710736b4d64968fc2b4a9bf7a2273d1dabed6$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fbd713bfcff0dcc9f3e3f0ba8a9710736b4d64968fc2b4a9bf7a2273d1dabed6$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In 1995, a group of business and academic leaders met at the home of Juanita Brown and David Isaacs in Mill Valley, California. None of them had any idea they were about to create a social innovation that 11 rapidly around the world.

The group was supposed to have a large-circle discussion in their beautiful garden. Unfortunately, it started pouring. With their plan 12 by the rain, the two dozen participants squeezed into the living room. They broke into small, intimate table conversations, recording their insights on paper tablecloths. They periodically stopped their conversations to switch tables so the insights and ideas might 13 and deepen. As they moved from one table to another, they noticed new ideas emerging from the discussions. This in turn enriched subsequent rounds of conversation. Over the course of the morning, the innovative discussion process 14 a new form of collective effort that transformed the depth, scope, and quality of their discussion.

The World Café was 15 created. Since that rainy morning in Mill Valley, the World Café approach has been applied to multi-group discussions and cooperative actions by businesses, industries, and educational institutions around the world.

With their plan 12 by the rain, the two dozen participants squeezed into the living room.$r$, $r$["facilitated","disrupted","disclosed","fulfilled"]$r$::jsonb, $r$["disrupted"]$r$::jsonb, $r$正確答案：(B)disrupted。$r$, $r${"paperNumber":12,"paper":"114 學測英文","source":"gsat-114","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$c7e25c0a31ee2991f8ab6c21f98867d31d94e5f2a60fbac4574816b83161b029$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c7e25c0a31ee2991f8ab6c21f98867d31d94e5f2a60fbac4574816b83161b029$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In 1995, a group of business and academic leaders met at the home of Juanita Brown and David Isaacs in Mill Valley, California. None of them had any idea they were about to create a social innovation that 11 rapidly around the world.

The group was supposed to have a large-circle discussion in their beautiful garden. Unfortunately, it started pouring. With their plan 12 by the rain, the two dozen participants squeezed into the living room. They broke into small, intimate table conversations, recording their insights on paper tablecloths. They periodically stopped their conversations to switch tables so the insights and ideas might 13 and deepen. As they moved from one table to another, they noticed new ideas emerging from the discussions. This in turn enriched subsequent rounds of conversation. Over the course of the morning, the innovative discussion process 14 a new form of collective effort that transformed the depth, scope, and quality of their discussion.

The World Café was 15 created. Since that rainy morning in Mill Valley, the World Café approach has been applied to multi-group discussions and cooperative actions by businesses, industries, and educational institutions around the world.

They periodically stopped their conversations to switch tables so the insights and ideas might 13 and deepen.$r$, $r$["circulate","emphasize","recover","preserve"]$r$::jsonb, $r$["circulate"]$r$::jsonb, $r$正確答案：(A)circulate。$r$, $r${"paperNumber":13,"paper":"114 學測英文","source":"gsat-114","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$407db32337e1f017062023a0906eb52eb8291a3266b31d23c79a4451b1fb69cc$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$407db32337e1f017062023a0906eb52eb8291a3266b31d23c79a4451b1fb69cc$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In 1995, a group of business and academic leaders met at the home of Juanita Brown and David Isaacs in Mill Valley, California. None of them had any idea they were about to create a social innovation that 11 rapidly around the world.

The group was supposed to have a large-circle discussion in their beautiful garden. Unfortunately, it started pouring. With their plan 12 by the rain, the two dozen participants squeezed into the living room. They broke into small, intimate table conversations, recording their insights on paper tablecloths. They periodically stopped their conversations to switch tables so the insights and ideas might 13 and deepen. As they moved from one table to another, they noticed new ideas emerging from the discussions. This in turn enriched subsequent rounds of conversation. Over the course of the morning, the innovative discussion process 14 a new form of collective effort that transformed the depth, scope, and quality of their discussion.

The World Café was 15 created. Since that rainy morning in Mill Valley, the World Café approach has been applied to multi-group discussions and cooperative actions by businesses, industries, and educational institutions around the world.

Over the course of the morning, the innovative discussion process 14 a new form of collective effort that transformed the depth, scope, and quality of their discussion.$r$, $r$["made up for","kept track of","gave rise to","looked out for"]$r$::jsonb, $r$["gave rise to"]$r$::jsonb, $r$正確答案：(C)gave rise to。$r$, $r${"paperNumber":14,"paper":"114 學測英文","source":"gsat-114","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$60f7e1b0e7ce6b5c389cc2759d0f5c50440a6fbe50a7c6ba455eeb401428a03e$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$60f7e1b0e7ce6b5c389cc2759d0f5c50440a6fbe50a7c6ba455eeb401428a03e$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In 1995, a group of business and academic leaders met at the home of Juanita Brown and David Isaacs in Mill Valley, California. None of them had any idea they were about to create a social innovation that 11 rapidly around the world.

The group was supposed to have a large-circle discussion in their beautiful garden. Unfortunately, it started pouring. With their plan 12 by the rain, the two dozen participants squeezed into the living room. They broke into small, intimate table conversations, recording their insights on paper tablecloths. They periodically stopped their conversations to switch tables so the insights and ideas might 13 and deepen. As they moved from one table to another, they noticed new ideas emerging from the discussions. This in turn enriched subsequent rounds of conversation. Over the course of the morning, the innovative discussion process 14 a new form of collective effort that transformed the depth, scope, and quality of their discussion.

The World Café was 15 created. Since that rainy morning in Mill Valley, the World Café approach has been applied to multi-group discussions and cooperative actions by businesses, industries, and educational institutions around the world.

The World Café was 15 created.$r$, $r$["still","also","further","thus"]$r$::jsonb, $r$["thus"]$r$::jsonb, $r$正確答案：(D)thus。$r$, $r${"paperNumber":15,"paper":"114 學測英文","source":"gsat-114","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$947bd40b3d844932f6171148b03d3cc21a3b89f332280e66d9eac1822d0e861b$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$947bd40b3d844932f6171148b03d3cc21a3b89f332280e66d9eac1822d0e861b$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
If you have ever been sick to your stomach on a rocking boat or a bumpy car ride, you know the discomfort of motion sickness. It can 16 suddenly, progressing from a feeling of uneasiness to a cold sweat. Soon, it can lead to dizziness, nausea, and vomiting.

Motion sickness occurs when the signals your brain receives from your eyes, ears, and body 17 . Your brain doesn’t know whether you are stationary or moving when these parts send conflicting information: One part of your balance-sensing system detects that your body is moving, but the other parts 18 . Your brain’s confused reaction makes you feel sick. You may experience the discomfort from the motion of cars, boats, or amusement park rides. You may also get sick from playing video games, or looking through a microscope.

You can take some 19 to help avoid the discomfort. If you are traveling, reserve seats where motion is felt the least, such as the front row of a car or forward cars of a train. Looking out into the distance from the vehicle can help 20 . You can also take medicine before your ride to avoid or reduce nausea and vomiting.

It can 16 suddenly, progressing from a feeling of uneasiness to a cold sweat.$r$, $r$["crash","flush","burst","strike"]$r$::jsonb, $r$["strike"]$r$::jsonb, $r$正確答案：(D)strike。$r$, $r${"paperNumber":16,"paper":"114 學測英文","source":"gsat-114","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$e482061a18485138e177bd771ec5a202d249dfc9121b62b1ba6f7efe485f4b68$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e482061a18485138e177bd771ec5a202d249dfc9121b62b1ba6f7efe485f4b68$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
If you have ever been sick to your stomach on a rocking boat or a bumpy car ride, you know the discomfort of motion sickness. It can 16 suddenly, progressing from a feeling of uneasiness to a cold sweat. Soon, it can lead to dizziness, nausea, and vomiting.

Motion sickness occurs when the signals your brain receives from your eyes, ears, and body 17 . Your brain doesn’t know whether you are stationary or moving when these parts send conflicting information: One part of your balance-sensing system detects that your body is moving, but the other parts 18 . Your brain’s confused reaction makes you feel sick. You may experience the discomfort from the motion of cars, boats, or amusement park rides. You may also get sick from playing video games, or looking through a microscope.

You can take some 19 to help avoid the discomfort. If you are traveling, reserve seats where motion is felt the least, such as the front row of a car or forward cars of a train. Looking out into the distance from the vehicle can help 20 . You can also take medicine before your ride to avoid or reduce nausea and vomiting.

Motion sickness occurs when the signals your brain receives from your eyes, ears, and body 17 .$r$, $r$["are not regular","can hardly move","do not match","are rarely cued"]$r$::jsonb, $r$["do not match"]$r$::jsonb, $r$正確答案：(C)do not match。$r$, $r${"paperNumber":17,"paper":"114 學測英文","source":"gsat-114","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$8fd970447f605cf9f2ea214b16a31d282d6fcb068197e946b0b62d11a0f4483c$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8fd970447f605cf9f2ea214b16a31d282d6fcb068197e946b0b62d11a0f4483c$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
If you have ever been sick to your stomach on a rocking boat or a bumpy car ride, you know the discomfort of motion sickness. It can 16 suddenly, progressing from a feeling of uneasiness to a cold sweat. Soon, it can lead to dizziness, nausea, and vomiting.

Motion sickness occurs when the signals your brain receives from your eyes, ears, and body 17 . Your brain doesn’t know whether you are stationary or moving when these parts send conflicting information: One part of your balance-sensing system detects that your body is moving, but the other parts 18 . Your brain’s confused reaction makes you feel sick. You may experience the discomfort from the motion of cars, boats, or amusement park rides. You may also get sick from playing video games, or looking through a microscope.

You can take some 19 to help avoid the discomfort. If you are traveling, reserve seats where motion is felt the least, such as the front row of a car or forward cars of a train. Looking out into the distance from the vehicle can help 20 . You can also take medicine before your ride to avoid or reduce nausea and vomiting.

One part of your balance-sensing system detects that your body is moving, but the other parts 18 .$r$, $r$["aren’t","won’t","don’t","haven’t"]$r$::jsonb, $r$["don’t"]$r$::jsonb, $r$正確答案：(C)don’t。$r$, $r${"paperNumber":18,"paper":"114 學測英文","source":"gsat-114","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$e267a7b92f3d053030820bcd61f5d73f64858cfbedca211501fa01504fee4448$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e267a7b92f3d053030820bcd61f5d73f64858cfbedca211501fa01504fee4448$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
If you have ever been sick to your stomach on a rocking boat or a bumpy car ride, you know the discomfort of motion sickness. It can 16 suddenly, progressing from a feeling of uneasiness to a cold sweat. Soon, it can lead to dizziness, nausea, and vomiting.

Motion sickness occurs when the signals your brain receives from your eyes, ears, and body 17 . Your brain doesn’t know whether you are stationary or moving when these parts send conflicting information: One part of your balance-sensing system detects that your body is moving, but the other parts 18 . Your brain’s confused reaction makes you feel sick. You may experience the discomfort from the motion of cars, boats, or amusement park rides. You may also get sick from playing video games, or looking through a microscope.

You can take some 19 to help avoid the discomfort. If you are traveling, reserve seats where motion is felt the least, such as the front row of a car or forward cars of a train. Looking out into the distance from the vehicle can help 20 . You can also take medicine before your ride to avoid or reduce nausea and vomiting.

You can take some 19 to help avoid the discomfort.$r$, $r$["special opportunities","preventive measures","potential risks","significant advantages"]$r$::jsonb, $r$["preventive measures"]$r$::jsonb, $r$正確答案：(B)preventive measures。$r$, $r${"paperNumber":19,"paper":"114 學測英文","source":"gsat-114","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$de81315b2e0b4fa381b8fc4ef381d5f824eae5ead00db777440ef9622ab72af2$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de81315b2e0b4fa381b8fc4ef381d5f824eae5ead00db777440ef9622ab72af2$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
If you have ever been sick to your stomach on a rocking boat or a bumpy car ride, you know the discomfort of motion sickness. It can 16 suddenly, progressing from a feeling of uneasiness to a cold sweat. Soon, it can lead to dizziness, nausea, and vomiting.

Motion sickness occurs when the signals your brain receives from your eyes, ears, and body 17 . Your brain doesn’t know whether you are stationary or moving when these parts send conflicting information: One part of your balance-sensing system detects that your body is moving, but the other parts 18 . Your brain’s confused reaction makes you feel sick. You may experience the discomfort from the motion of cars, boats, or amusement park rides. You may also get sick from playing video games, or looking through a microscope.

You can take some 19 to help avoid the discomfort. If you are traveling, reserve seats where motion is felt the least, such as the front row of a car or forward cars of a train. Looking out into the distance from the vehicle can help 20 . You can also take medicine before your ride to avoid or reduce nausea and vomiting.

Looking out into the distance from the vehicle can help 20 .$r$, $r$["as well","by far","at least","after all"]$r$::jsonb, $r$["as well"]$r$::jsonb, $r$正確答案：(A)as well。$r$, $r${"paperNumber":20,"paper":"114 學測英文","source":"gsat-114","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$fbcb61b0c89fbfea40cb65f1d0a9341caab28b474a6b8afaf5f090f79bdcbb6f$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fbcb61b0c89fbfea40cb65f1d0a9341caab28b474a6b8afaf5f090f79bdcbb6f$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["noted"]$r$::jsonb, $r$正確答案：(I)noted。$r$, $r${"paperNumber":21,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$ce0fb90d318ee7ed0dcf6bab7d85d1d89690b341cea8ed90b4780c9490364e82$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ce0fb90d318ee7ed0dcf6bab7d85d1d89690b341cea8ed90b4780c9490364e82$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["reference"]$r$::jsonb, $r$正確答案：(A)reference。$r$, $r${"paperNumber":22,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$deabe852b9e07fc9e689e89d63b78b9a7e4b8a56562adf2892b2cfd563a9854a$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$deabe852b9e07fc9e689e89d63b78b9a7e4b8a56562adf2892b2cfd563a9854a$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

The 10 bells vary in size, each 23 a name.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["bearing"]$r$::jsonb, $r$正確答案：(B)bearing。$r$, $r${"paperNumber":23,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$9b0fe2991a72b7d52aacb4ede85c9371003cdb6394c07ffb8ce49e1a64a66472$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b0fe2991a72b7d52aacb4ede85c9371003cdb6394c07ffb8ce49e1a64a66472$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["survived"]$r$::jsonb, $r$正確答案：(F)survived。$r$, $r${"paperNumber":24,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$7f3ed7c1efeb65e031ccaebdb801584bfb6bc0d4074ee48ce49917a7a79212ad$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7f3ed7c1efeb65e031ccaebdb801584bfb6bc0d4074ee48ce49917a7a79212ad$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["retained"]$r$::jsonb, $r$正確答案：(D)retained。$r$, $r${"paperNumber":25,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$d4111d89d473a5918a2feb77c5a7cda74b096186edbeebb7a68f5bc383bee107$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d4111d89d473a5918a2feb77c5a7cda74b096186edbeebb7a68f5bc383bee107$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.”$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["familiar"]$r$::jsonb, $r$正確答案：(C)familiar。$r$, $r${"paperNumber":26,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$dcfab90ef702dd38e98ff7f69e29d7dff299499da4c147670731678b49447c3f$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dcfab90ef702dd38e98ff7f69e29d7dff299499da4c147670731678b49447c3f$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["faithful"]$r$::jsonb, $r$正確答案：(E)faithful。$r$, $r${"paperNumber":27,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$d43f35a250f101547387b072810fd013587c343b5d31474e846fb67518b36945$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d43f35a250f101547387b072810fd013587c343b5d31474e846fb67518b36945$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["celebration"]$r$::jsonb, $r$正確答案：(G)celebration。$r$, $r${"paperNumber":28,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$6647247f8c6fb2e373609fe0bb4ec35c4acaa5a8a607ec4583d266267f21b33e$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6647247f8c6fb2e373609fe0bb4ec35c4acaa5a8a607ec4583d266267f21b33e$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 .$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["silent"]$r$::jsonb, $r$正確答案：(J)silent。$r$, $r${"paperNumber":29,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$3310c681e33d29e4dca53db726d8763ab7c2789aa36f8bffe41e3641f299cf81$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3310c681e33d29e4dca53db726d8763ab7c2789aa36f8bffe41e3641f299cf81$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The Notre-Dame de Paris is one of the most famous cathedrals in Europe. Located at the heart of Paris, this medieval cathedral is 21 for its intricate architecture, stunning stained glass windows, and, above all, its bells.

Mounted in the two tall towers of the cathedral, Notre-Dame’s bells have been ringing for over 800 years. In fact, there is documented 22 to the ringing of bells even before the cathedral’s construction was completed, dating as far back as the 12th century. The 10 bells vary in size, each 23 a name. The largest one, named “Emmanuel,” weighs over 13 tons. It is the only one of the whole group that 24 the French Revolution, while the rest were melted down for weapons. The melted bells were recast in the late 19th century. But due to their poor acoustic quality, all of the bells were replaced in 2013—except for Emmanuel, which 25 its renowned, excellent sound. This particular bell, ringing in F sharp, is considered one of the most harmonically beautiful in Europe.

Over centuries, the bells have become a 26 part of life in Paris, where they are known as “the cathedral’s voice.” They have been used to mark the hours of the day, to call the 27 to prayer, and to signal emergency situations such as fires and invasions. They have also rung in times of 28 and of mourning, announcing such events as royal weddings and coronations of kings, as well as funerals of heads of state.

However, after the devastating fire that damaged the cathedral in 2019, the bells fell 29 . The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024. The sounds of Notre-Dame bells once again filled the air in Paris, and will be heard for generations to come.

The building went through a complex and time-consuming process of 30 , and the famous monument was finally reopened on December 8, 2024.$r$, $r$["reference","bearing","familiar","retained","faithful","survived","celebration","restoration","noted","silent"]$r$::jsonb, $r$["restoration"]$r$::jsonb, $r$正確答案：(H)restoration。$r$, $r${"paperNumber":30,"paper":"114 學測英文","source":"gsat-114","group":"21-30","section":"文意選填"}$r$::jsonb, $r$8950affd4de4a616b999c7a4a54e0fe80eb6fd70cd0b4450d93cbc574db2cef4$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8950affd4de4a616b999c7a4a54e0fe80eb6fd70cd0b4450d93cbc574db2cef4$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
A capsule hotel, also known as a pod hotel, is a unique type of basic, affordable accommodation. Originated in Japan, these hotels were initially meant for business professionals to stay close to populated business districts without spending a lot. 31

A typical room of a capsule hotel is roughly the length and width of a single bed, with sufficient height for a guest to crawl in and sit up on the bed. The walls of each capsule may be made of wood, metal or any rigid material, but are often fiberglass or plastic. 32 Each capsule is equipped with a comfortable mattress, a small light, and sometimes a television or other entertainment options. Such minimalist design is what makes these hotels both inexpensive and efficient, providing only the essential elements for a good night sleep.

The first capsule hotel, the Capsule Inn Osaka, opened in 1979. Since then, capsule hotels have quickly spread to other cities and countries. Chains have emerged in Taiwan, Singapore, and even on resort islands like Bali. Pod hotels are also seen in Europe and North America, especially in big cities like New York, London, and Paris. 33 Instead of the traditional bare pod-sized style, new chains now feature interior design that appeals to digitally connected travelers from around the world. Guests may enjoy facilities such as free Wi-Fi, mobile charging, and even a soundless alarm system that raises the sleeping guests into a seated position while gradually brightening the lights.

While offering budget-conscious travelers a unique option, capsule hotels may not be suitable for everyone. Some hotels may not provide air conditioning in the capsules, leading to poor air flow. 34 Also, you may have to share common facilities (such as bathrooms) with other guests. And, if you’re worried about feeling claustrophobic in small spaces, you’d better think twice before making a reservation.

Question 31: choose the sentence that belongs in the blank marked 31, at the end of the first paragraph (immediately after “without spending a lot.”).$r$, $r$["In response to rising demands, these hotels are embracing a wave of innovation.","The room’s thin plastic walls easily transmit the sound of snoring made by neighboring guests.","The chambers are stacked side-by-side, two units high, with the upper rooms reached by a ladder.","Today, they provide low-budget, overnight lodging in commerce centers in large cities worldwide."]$r$::jsonb, $r$["Today, they provide low-budget, overnight lodging in commerce centers in large cities worldwide."]$r$::jsonb, $r$正確答案：(D)Today, they provide low-budget, overnight lodging in commerce centers in large cities worldwide.。$r$, $r${"paperNumber":31,"paper":"114 學測英文","source":"gsat-114","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$267fa725f8534b2e33b0fd30dcc9f665b80e5f0a95e8a98c4e897c16ae06b742$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$267fa725f8534b2e33b0fd30dcc9f665b80e5f0a95e8a98c4e897c16ae06b742$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
A capsule hotel, also known as a pod hotel, is a unique type of basic, affordable accommodation. Originated in Japan, these hotels were initially meant for business professionals to stay close to populated business districts without spending a lot. 31

A typical room of a capsule hotel is roughly the length and width of a single bed, with sufficient height for a guest to crawl in and sit up on the bed. The walls of each capsule may be made of wood, metal or any rigid material, but are often fiberglass or plastic. 32 Each capsule is equipped with a comfortable mattress, a small light, and sometimes a television or other entertainment options. Such minimalist design is what makes these hotels both inexpensive and efficient, providing only the essential elements for a good night sleep.

The first capsule hotel, the Capsule Inn Osaka, opened in 1979. Since then, capsule hotels have quickly spread to other cities and countries. Chains have emerged in Taiwan, Singapore, and even on resort islands like Bali. Pod hotels are also seen in Europe and North America, especially in big cities like New York, London, and Paris. 33 Instead of the traditional bare pod-sized style, new chains now feature interior design that appeals to digitally connected travelers from around the world. Guests may enjoy facilities such as free Wi-Fi, mobile charging, and even a soundless alarm system that raises the sleeping guests into a seated position while gradually brightening the lights.

While offering budget-conscious travelers a unique option, capsule hotels may not be suitable for everyone. Some hotels may not provide air conditioning in the capsules, leading to poor air flow. 34 Also, you may have to share common facilities (such as bathrooms) with other guests. And, if you’re worried about feeling claustrophobic in small spaces, you’d better think twice before making a reservation.

Question 32: choose the sentence that belongs in the blank marked 32, in the second paragraph (immediately after “but are often fiberglass or plastic.”).$r$, $r$["In response to rising demands, these hotels are embracing a wave of innovation.","The room’s thin plastic walls easily transmit the sound of snoring made by neighboring guests.","The chambers are stacked side-by-side, two units high, with the upper rooms reached by a ladder.","Today, they provide low-budget, overnight lodging in commerce centers in large cities worldwide."]$r$::jsonb, $r$["The chambers are stacked side-by-side, two units high, with the upper rooms reached by a ladder."]$r$::jsonb, $r$正確答案：(C)The chambers are stacked side-by-side, two units high, with the upper rooms reached by a ladder.。$r$, $r${"paperNumber":32,"paper":"114 學測英文","source":"gsat-114","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$adeb37fc7daa328f852c99fa9f619b42ee6f9728d58a48e93f1dce427fa83106$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$adeb37fc7daa328f852c99fa9f619b42ee6f9728d58a48e93f1dce427fa83106$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
A capsule hotel, also known as a pod hotel, is a unique type of basic, affordable accommodation. Originated in Japan, these hotels were initially meant for business professionals to stay close to populated business districts without spending a lot. 31

A typical room of a capsule hotel is roughly the length and width of a single bed, with sufficient height for a guest to crawl in and sit up on the bed. The walls of each capsule may be made of wood, metal or any rigid material, but are often fiberglass or plastic. 32 Each capsule is equipped with a comfortable mattress, a small light, and sometimes a television or other entertainment options. Such minimalist design is what makes these hotels both inexpensive and efficient, providing only the essential elements for a good night sleep.

The first capsule hotel, the Capsule Inn Osaka, opened in 1979. Since then, capsule hotels have quickly spread to other cities and countries. Chains have emerged in Taiwan, Singapore, and even on resort islands like Bali. Pod hotels are also seen in Europe and North America, especially in big cities like New York, London, and Paris. 33 Instead of the traditional bare pod-sized style, new chains now feature interior design that appeals to digitally connected travelers from around the world. Guests may enjoy facilities such as free Wi-Fi, mobile charging, and even a soundless alarm system that raises the sleeping guests into a seated position while gradually brightening the lights.

While offering budget-conscious travelers a unique option, capsule hotels may not be suitable for everyone. Some hotels may not provide air conditioning in the capsules, leading to poor air flow. 34 Also, you may have to share common facilities (such as bathrooms) with other guests. And, if you’re worried about feeling claustrophobic in small spaces, you’d better think twice before making a reservation.

Question 33: choose the sentence that belongs in the blank marked 33, in the third paragraph (immediately after “especially in big cities like New York, London, and Paris.”).$r$, $r$["In response to rising demands, these hotels are embracing a wave of innovation.","The room’s thin plastic walls easily transmit the sound of snoring made by neighboring guests.","The chambers are stacked side-by-side, two units high, with the upper rooms reached by a ladder.","Today, they provide low-budget, overnight lodging in commerce centers in large cities worldwide."]$r$::jsonb, $r$["In response to rising demands, these hotels are embracing a wave of innovation."]$r$::jsonb, $r$正確答案：(A)In response to rising demands, these hotels are embracing a wave of innovation.。$r$, $r${"paperNumber":33,"paper":"114 學測英文","source":"gsat-114","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$d49ed4f1a9f5c286979032946e0d92b2196c5d746e4f563ce7d56bb7a8d0c11b$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d49ed4f1a9f5c286979032946e0d92b2196c5d746e4f563ce7d56bb7a8d0c11b$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
A capsule hotel, also known as a pod hotel, is a unique type of basic, affordable accommodation. Originated in Japan, these hotels were initially meant for business professionals to stay close to populated business districts without spending a lot. 31

A typical room of a capsule hotel is roughly the length and width of a single bed, with sufficient height for a guest to crawl in and sit up on the bed. The walls of each capsule may be made of wood, metal or any rigid material, but are often fiberglass or plastic. 32 Each capsule is equipped with a comfortable mattress, a small light, and sometimes a television or other entertainment options. Such minimalist design is what makes these hotels both inexpensive and efficient, providing only the essential elements for a good night sleep.

The first capsule hotel, the Capsule Inn Osaka, opened in 1979. Since then, capsule hotels have quickly spread to other cities and countries. Chains have emerged in Taiwan, Singapore, and even on resort islands like Bali. Pod hotels are also seen in Europe and North America, especially in big cities like New York, London, and Paris. 33 Instead of the traditional bare pod-sized style, new chains now feature interior design that appeals to digitally connected travelers from around the world. Guests may enjoy facilities such as free Wi-Fi, mobile charging, and even a soundless alarm system that raises the sleeping guests into a seated position while gradually brightening the lights.

While offering budget-conscious travelers a unique option, capsule hotels may not be suitable for everyone. Some hotels may not provide air conditioning in the capsules, leading to poor air flow. 34 Also, you may have to share common facilities (such as bathrooms) with other guests. And, if you’re worried about feeling claustrophobic in small spaces, you’d better think twice before making a reservation.

Question 34: choose the sentence that belongs in the blank marked 34, in the fourth paragraph (immediately after “leading to poor air flow.”).$r$, $r$["In response to rising demands, these hotels are embracing a wave of innovation.","The room’s thin plastic walls easily transmit the sound of snoring made by neighboring guests.","The chambers are stacked side-by-side, two units high, with the upper rooms reached by a ladder.","Today, they provide low-budget, overnight lodging in commerce centers in large cities worldwide."]$r$::jsonb, $r$["The room’s thin plastic walls easily transmit the sound of snoring made by neighboring guests."]$r$::jsonb, $r$正確答案：(B)The room’s thin plastic walls easily transmit the sound of snoring made by neighboring guests.。$r$, $r${"paperNumber":34,"paper":"114 學測英文","source":"gsat-114","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$6d100797dacae5f3c9f7c550912241a255df6cee9649fdaa49b70b8e9d499278$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6d100797dacae5f3c9f7c550912241a255df6cee9649fdaa49b70b8e9d499278$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
While waiting to cross the street at busy intersections, have you ever wondered who invented the traffic light? Most people credit the first traffic light to Nottingham engineer John Peake Knight. A railway manager, Knight specialized in designing the signaling system for Britain’s growing railway network in the 1860s. He saw no reason why this could not be adapted for use on the busy London intersections. Thus, he proposed a signaling system based on the railway movable-arm signal: Arms extending horizontally commanded drivers to stop, whereas arms lowered to a 45-degree angle told drivers to move on, resembling a traffic director’s gestures. Red and green gas lamps were added to the signal for use at night. A police officer was stationed by the side to operate the system.

Knight’s traffic signal was installed near London’s Westminster Bridge in December 1868, but the system was short-lived. A gas leak one month later caused an explosion in the lights, injuring the policeman operating it. Deemed a public hazard, the project was immediately dropped, and traffic lights were banned until their return in 1929 back to the British streets.

In the early 1900s, versions of the British traffic lights appeared in big cities in America, where traffic was on a sharp rise. Systems using movable arms were popular in Chicago, while those using the red and green lights were adopted in San Francisco. Patents with innovations on Knight’s ideas were filed nationwide. A major breakthrough was the yellow light invented by a Detroit police officer William Potts. Installed in Detroit in 1920, Potts’ three-color system allowed for the added signal “proceed with caution” to be displayed.

Now, with the emergence of self-driving cars, researchers have begun to suggest that traffic signals are no longer necessary. Intersections will operate in a way that cars automatically adjust their speed to cross through, while maintaining safe distances from other vehicles. In the near future, we may experience a brand new form of traffic management!

What is this passage mainly about?$r$, $r$["The evolution of traffic control systems.","The inventors of traffic lights in history.","The functions of different traffic signals.","The development of modern transportation."]$r$::jsonb, $r$["The evolution of traffic control systems."]$r$::jsonb, $r$正確答案：(A)The evolution of traffic control systems.。$r$, $r${"paperNumber":35,"paper":"114 學測英文","source":"gsat-114","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$6cfa95658d9699218cb2005ab4e78be447c901f779760f372a627793a5490c11$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6cfa95658d9699218cb2005ab4e78be447c901f779760f372a627793a5490c11$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
While waiting to cross the street at busy intersections, have you ever wondered who invented the traffic light? Most people credit the first traffic light to Nottingham engineer John Peake Knight. A railway manager, Knight specialized in designing the signaling system for Britain’s growing railway network in the 1860s. He saw no reason why this could not be adapted for use on the busy London intersections. Thus, he proposed a signaling system based on the railway movable-arm signal: Arms extending horizontally commanded drivers to stop, whereas arms lowered to a 45-degree angle told drivers to move on, resembling a traffic director’s gestures. Red and green gas lamps were added to the signal for use at night. A police officer was stationed by the side to operate the system.

Knight’s traffic signal was installed near London’s Westminster Bridge in December 1868, but the system was short-lived. A gas leak one month later caused an explosion in the lights, injuring the policeman operating it. Deemed a public hazard, the project was immediately dropped, and traffic lights were banned until their return in 1929 back to the British streets.

In the early 1900s, versions of the British traffic lights appeared in big cities in America, where traffic was on a sharp rise. Systems using movable arms were popular in Chicago, while those using the red and green lights were adopted in San Francisco. Patents with innovations on Knight’s ideas were filed nationwide. A major breakthrough was the yellow light invented by a Detroit police officer William Potts. Installed in Detroit in 1920, Potts’ three-color system allowed for the added signal “proceed with caution” to be displayed.

Now, with the emergence of self-driving cars, researchers have begun to suggest that traffic signals are no longer necessary. Intersections will operate in a way that cars automatically adjust their speed to cross through, while maintaining safe distances from other vehicles. In the near future, we may experience a brand new form of traffic management!

Which of the following pictures shows Knight’s proposed traffic signal?$r$, $r$["[Picture] A tall, ornate traffic-light post with two large round lamps and a small figure on top.","[Picture] A tall pole with two dark movable arms, one near the top and one below it, set at different angles.","[Picture] A decorative post topped by a lamp, with two wide semaphore arms extending out to the sides.","[Picture] A boxy signal on a pole displaying the words “STOP” and “GO”."]$r$::jsonb, $r$["[Picture] A decorative post topped by a lamp, with two wide semaphore arms extending out to the sides."]$r$::jsonb, $r$正確答案：(C)[Picture] A decorative post topped by a lamp, with two wide semaphore arms extending out to the sides.。$r$, $r${"paperNumber":36,"paper":"114 學測英文","source":"gsat-114","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$31a03e5e44ad0d815ceaae34dac32a14d11055c27accd28cc2ac8cd18480d397$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31a03e5e44ad0d815ceaae34dac32a14d11055c27accd28cc2ac8cd18480d397$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
While waiting to cross the street at busy intersections, have you ever wondered who invented the traffic light? Most people credit the first traffic light to Nottingham engineer John Peake Knight. A railway manager, Knight specialized in designing the signaling system for Britain’s growing railway network in the 1860s. He saw no reason why this could not be adapted for use on the busy London intersections. Thus, he proposed a signaling system based on the railway movable-arm signal: Arms extending horizontally commanded drivers to stop, whereas arms lowered to a 45-degree angle told drivers to move on, resembling a traffic director’s gestures. Red and green gas lamps were added to the signal for use at night. A police officer was stationed by the side to operate the system.

Knight’s traffic signal was installed near London’s Westminster Bridge in December 1868, but the system was short-lived. A gas leak one month later caused an explosion in the lights, injuring the policeman operating it. Deemed a public hazard, the project was immediately dropped, and traffic lights were banned until their return in 1929 back to the British streets.

In the early 1900s, versions of the British traffic lights appeared in big cities in America, where traffic was on a sharp rise. Systems using movable arms were popular in Chicago, while those using the red and green lights were adopted in San Francisco. Patents with innovations on Knight’s ideas were filed nationwide. A major breakthrough was the yellow light invented by a Detroit police officer William Potts. Installed in Detroit in 1920, Potts’ three-color system allowed for the added signal “proceed with caution” to be displayed.

Now, with the emergence of self-driving cars, researchers have begun to suggest that traffic signals are no longer necessary. Intersections will operate in a way that cars automatically adjust their speed to cross through, while maintaining safe distances from other vehicles. In the near future, we may experience a brand new form of traffic management!

Which of the following statements is true, according to the passage?$r$, $r$["Knight was injured in the explosion of his traffic light.","Potts’ traffic light was the first one to appear in the USA.","The first traffic signal originated from the idea of a traffic director.","Future vehicles may not need traffic lights to cross an intersection."]$r$::jsonb, $r$["Future vehicles may not need traffic lights to cross an intersection."]$r$::jsonb, $r$正確答案：(D)Future vehicles may not need traffic lights to cross an intersection.。$r$, $r${"paperNumber":37,"paper":"114 學測英文","source":"gsat-114","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$424a6d9d738e97965d75d2dc2d00fb3c90ac247da65cfacb5bdee595372b7248$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$424a6d9d738e97965d75d2dc2d00fb3c90ac247da65cfacb5bdee595372b7248$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
While waiting to cross the street at busy intersections, have you ever wondered who invented the traffic light? Most people credit the first traffic light to Nottingham engineer John Peake Knight. A railway manager, Knight specialized in designing the signaling system for Britain’s growing railway network in the 1860s. He saw no reason why this could not be adapted for use on the busy London intersections. Thus, he proposed a signaling system based on the railway movable-arm signal: Arms extending horizontally commanded drivers to stop, whereas arms lowered to a 45-degree angle told drivers to move on, resembling a traffic director’s gestures. Red and green gas lamps were added to the signal for use at night. A police officer was stationed by the side to operate the system.

Knight’s traffic signal was installed near London’s Westminster Bridge in December 1868, but the system was short-lived. A gas leak one month later caused an explosion in the lights, injuring the policeman operating it. Deemed a public hazard, the project was immediately dropped, and traffic lights were banned until their return in 1929 back to the British streets.

In the early 1900s, versions of the British traffic lights appeared in big cities in America, where traffic was on a sharp rise. Systems using movable arms were popular in Chicago, while those using the red and green lights were adopted in San Francisco. Patents with innovations on Knight’s ideas were filed nationwide. A major breakthrough was the yellow light invented by a Detroit police officer William Potts. Installed in Detroit in 1920, Potts’ three-color system allowed for the added signal “proceed with caution” to be displayed.

Now, with the emergence of self-driving cars, researchers have begun to suggest that traffic signals are no longer necessary. Intersections will operate in a way that cars automatically adjust their speed to cross through, while maintaining safe distances from other vehicles. In the near future, we may experience a brand new form of traffic management!

Here is a sentence: “This design was adopted in later traffic light designs across the world.” Which paragraph is most suitable to have it as the final sentence?$r$, $r$["Paragraph 1.","Paragraph 2.","Paragraph 3.","Paragraph 4."]$r$::jsonb, $r$["Paragraph 3."]$r$::jsonb, $r$正確答案：(C)Paragraph 3.。$r$, $r${"paperNumber":38,"paper":"114 學測英文","source":"gsat-114","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$07fa1f665e5287838f64ed04e9885fe3acf00168aa5ec23069f002f20e374997$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07fa1f665e5287838f64ed04e9885fe3acf00168aa5ec23069f002f20e374997$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Typically featuring zombies and serial killers, horror movies are too frightening to be fun for some people. But many others enjoy a good fear spectacle, and line up to see the latest scary movie. Given the variations in preferences, new studies have started to untangle the benefits and risks of horror movies.

One benefit of horror movies revolves around the concept of so-called “safe fear.” When watching a frightening film, people are in the comfort of their own home or theater seats rather than under the threat of any real danger. In a controlled environment, these films may actually reduce the negative impact on viewers and help them become tougher. Secondly, as people are drawn into the story, they tend to take the perspective of the characters and rehearse the plot unconsciously. Researchers believe that viewers are learning vicariously this way, picking up tips on how to handle threats in the real world. In addition, studies show that the thrill and excitement linked with scary films can be therapeutic: It allows viewers to release bottled-up emotions and experience a sense of relief after the movie is over. This probably explains why during the COVID-19 pandemic, horror and pandemic thrillers were the most-watched movies on digital movie apps.

However, researchers also find that horror movies can have negative effects on some people. People who are more sensitive to anxiety can panic after viewing a thriller. For those with unpleasant experiences, trauma may be triggered by the themes and images in the movies, which could make their symptoms worse. Furthermore, watching horror movies can disturb sleep patterns, as the residual fear and anxiety they evoke may keep people awake all night, thus leading to fatigue and irritability the following day. Finally, specialists warn that frightening films can have a negative impact on children. Children under 14 who watch horror movies have a greater chance of developing anxiety later in adulthood. Worse yet, exposure to graphic violence and bloodshed can make them less sensitive to real-life violence and more accepting of aggression.

What field of study does the research mentioned in the passage most likely belong to?$r$, $r$["Psychology.","Education.","Philosophy.","Communication."]$r$::jsonb, $r$["Psychology."]$r$::jsonb, $r$正確答案：(A)Psychology.。$r$, $r${"paperNumber":39,"paper":"114 學測英文","source":"gsat-114","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$9662cf36962ce602273f5122955fa6533a047da2f5270fbf195be5b8ba80d95e$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9662cf36962ce602273f5122955fa6533a047da2f5270fbf195be5b8ba80d95e$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Typically featuring zombies and serial killers, horror movies are too frightening to be fun for some people. But many others enjoy a good fear spectacle, and line up to see the latest scary movie. Given the variations in preferences, new studies have started to untangle the benefits and risks of horror movies.

One benefit of horror movies revolves around the concept of so-called “safe fear.” When watching a frightening film, people are in the comfort of their own home or theater seats rather than under the threat of any real danger. In a controlled environment, these films may actually reduce the negative impact on viewers and help them become tougher. Secondly, as people are drawn into the story, they tend to take the perspective of the characters and rehearse the plot unconsciously. Researchers believe that viewers are learning vicariously this way, picking up tips on how to handle threats in the real world. In addition, studies show that the thrill and excitement linked with scary films can be therapeutic: It allows viewers to release bottled-up emotions and experience a sense of relief after the movie is over. This probably explains why during the COVID-19 pandemic, horror and pandemic thrillers were the most-watched movies on digital movie apps.

However, researchers also find that horror movies can have negative effects on some people. People who are more sensitive to anxiety can panic after viewing a thriller. For those with unpleasant experiences, trauma may be triggered by the themes and images in the movies, which could make their symptoms worse. Furthermore, watching horror movies can disturb sleep patterns, as the residual fear and anxiety they evoke may keep people awake all night, thus leading to fatigue and irritability the following day. Finally, specialists warn that frightening films can have a negative impact on children. Children under 14 who watch horror movies have a greater chance of developing anxiety later in adulthood. Worse yet, exposure to graphic violence and bloodshed can make them less sensitive to real-life violence and more accepting of aggression.

What does the author mean by “learning vicariously” in the second paragraph?$r$, $r$["Making inquiries without reservation.","Gaining knowledge through observation.","Acquiring insights by face-to-face interaction.","Obtaining information from personal experience."]$r$::jsonb, $r$["Gaining knowledge through observation."]$r$::jsonb, $r$正確答案：(B)Gaining knowledge through observation.。$r$, $r${"paperNumber":40,"paper":"114 學測英文","source":"gsat-114","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$4a721cf8a3cab61fa005c936f7ab701fe727f939e2caaec8fe8cfdcf0d733c89$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4a721cf8a3cab61fa005c936f7ab701fe727f939e2caaec8fe8cfdcf0d733c89$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Typically featuring zombies and serial killers, horror movies are too frightening to be fun for some people. But many others enjoy a good fear spectacle, and line up to see the latest scary movie. Given the variations in preferences, new studies have started to untangle the benefits and risks of horror movies.

One benefit of horror movies revolves around the concept of so-called “safe fear.” When watching a frightening film, people are in the comfort of their own home or theater seats rather than under the threat of any real danger. In a controlled environment, these films may actually reduce the negative impact on viewers and help them become tougher. Secondly, as people are drawn into the story, they tend to take the perspective of the characters and rehearse the plot unconsciously. Researchers believe that viewers are learning vicariously this way, picking up tips on how to handle threats in the real world. In addition, studies show that the thrill and excitement linked with scary films can be therapeutic: It allows viewers to release bottled-up emotions and experience a sense of relief after the movie is over. This probably explains why during the COVID-19 pandemic, horror and pandemic thrillers were the most-watched movies on digital movie apps.

However, researchers also find that horror movies can have negative effects on some people. People who are more sensitive to anxiety can panic after viewing a thriller. For those with unpleasant experiences, trauma may be triggered by the themes and images in the movies, which could make their symptoms worse. Furthermore, watching horror movies can disturb sleep patterns, as the residual fear and anxiety they evoke may keep people awake all night, thus leading to fatigue and irritability the following day. Finally, specialists warn that frightening films can have a negative impact on children. Children under 14 who watch horror movies have a greater chance of developing anxiety later in adulthood. Worse yet, exposure to graphic violence and bloodshed can make them less sensitive to real-life violence and more accepting of aggression.

Which of the following statements about horror movies can be inferred from the passage?$r$, $r$["Most horror movie lovers are prone to aggressive behavior.","There are far more benefits to horror movies than disadvantages.","COVID-19 was an important source of inspiration for horror movies.","Watching horror movies may have a long-term effect on personality."]$r$::jsonb, $r$["Watching horror movies may have a long-term effect on personality."]$r$::jsonb, $r$正確答案：(D)Watching horror movies may have a long-term effect on personality.。$r$, $r${"paperNumber":41,"paper":"114 學測英文","source":"gsat-114","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$7e58f204ca3eba2e1bac2ba4ee1cd00e2e917d392ee17b6cd2816d798675c0e3$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e58f204ca3eba2e1bac2ba4ee1cd00e2e917d392ee17b6cd2816d798675c0e3$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Typically featuring zombies and serial killers, horror movies are too frightening to be fun for some people. But many others enjoy a good fear spectacle, and line up to see the latest scary movie. Given the variations in preferences, new studies have started to untangle the benefits and risks of horror movies.

One benefit of horror movies revolves around the concept of so-called “safe fear.” When watching a frightening film, people are in the comfort of their own home or theater seats rather than under the threat of any real danger. In a controlled environment, these films may actually reduce the negative impact on viewers and help them become tougher. Secondly, as people are drawn into the story, they tend to take the perspective of the characters and rehearse the plot unconsciously. Researchers believe that viewers are learning vicariously this way, picking up tips on how to handle threats in the real world. In addition, studies show that the thrill and excitement linked with scary films can be therapeutic: It allows viewers to release bottled-up emotions and experience a sense of relief after the movie is over. This probably explains why during the COVID-19 pandemic, horror and pandemic thrillers were the most-watched movies on digital movie apps.

However, researchers also find that horror movies can have negative effects on some people. People who are more sensitive to anxiety can panic after viewing a thriller. For those with unpleasant experiences, trauma may be triggered by the themes and images in the movies, which could make their symptoms worse. Furthermore, watching horror movies can disturb sleep patterns, as the residual fear and anxiety they evoke may keep people awake all night, thus leading to fatigue and irritability the following day. Finally, specialists warn that frightening films can have a negative impact on children. Children under 14 who watch horror movies have a greater chance of developing anxiety later in adulthood. Worse yet, exposure to graphic violence and bloodshed can make them less sensitive to real-life violence and more accepting of aggression.

How does the author develop the ideas in this passage?$r$, $r$["By defining and illustrating a concept.","By showing opposing views of an issue.","By presenting cause and effect of a problem.","By providing steps for settling a disagreement."]$r$::jsonb, $r$["By showing opposing views of an issue."]$r$::jsonb, $r$正確答案：(B)By showing opposing views of an issue.。$r$, $r${"paperNumber":42,"paper":"114 學測英文","source":"gsat-114","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$876677ef5ee2be9daac21fe9b0c4205e65f03825106c265985f08356374285e6$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$876677ef5ee2be9daac21fe9b0c4205e65f03825106c265985f08356374285e6$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
Russia is widely portrayed as the most alcohol-dependent country in the world. Critics of the country say that drinking is almost an inherent trait of the Russian people. However, there is more to the story.

The consumption of alcoholic beverages was unusual in ancient Russia. Before the adoption of Christianity in Russia (10th century), there were no vineyards and therefore no wine. People only drank beverages with low alcohol content. Vodka, Russia’s national drink, was not a Russian invention. The liquid was originally a grape alcohol introduced from France in the late 14th century. The first Russian-made vodka appeared in the 15th century, and the drink remained relatively low in alcohol content until the mid-18th century.

There is contradictory information about Russians’ inclination toward alcohol in the 15th and 16th centuries. Some documents noted that Russians “indulge in excessive drinking whenever the occasion arises,” while others claimed that Russians “rarely drink wine.” The heaviest drinkers in medieval Europe were actually Germans. There were many sayings about their desire for alcohol, such as “drunk as a German.”

The Russian state played a significant role in the spread of alcohol consumption in the country. In the 19th century, the emperors began to establish a state monopoly, largely due to the rise of illegal production of low-quality vodka. Thus, only the government was permitted to produce the alcohol. This soon filled the state treasury with huge revenues, but it also encouraged vodka consumption. The situation worsened when the industrial production of vodka began in the country, causing its prices to drop sharply and making it available to even low-income citizens.

Meanwhile, a powerful anti-alcohol movement started in the 19th century. Government policies were made and public organizations established to prevent the spread of alcoholism in the country. The movement continued over the years; however, the problem remains. Although Russia does not occupy first place when it comes to alcohol consumption per capita, it is still close to the top.

What is the main purpose of the second paragraph in the passage?$r$, $r$["To discuss the content of alcoholic drinks in ancient Europe.","To highlight the French impact on Russians’ drinking habits.","To argue against the assumption that Russians are born drinkers.","To link Russians’ vodka consumption to their adoption of Christianity."]$r$::jsonb, $r$["To argue against the assumption that Russians are born drinkers."]$r$::jsonb, $r$正確答案：(C)To argue against the assumption that Russians are born drinkers.。$r$, $r${"paperNumber":43,"paper":"114 學測英文","source":"gsat-114","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$a88ce5108d35a2c3a5ff126994ac00011e985c8eb5574dc37398bf7f72fa171d$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a88ce5108d35a2c3a5ff126994ac00011e985c8eb5574dc37398bf7f72fa171d$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
Russia is widely portrayed as the most alcohol-dependent country in the world. Critics of the country say that drinking is almost an inherent trait of the Russian people. However, there is more to the story.

The consumption of alcoholic beverages was unusual in ancient Russia. Before the adoption of Christianity in Russia (10th century), there were no vineyards and therefore no wine. People only drank beverages with low alcohol content. Vodka, Russia’s national drink, was not a Russian invention. The liquid was originally a grape alcohol introduced from France in the late 14th century. The first Russian-made vodka appeared in the 15th century, and the drink remained relatively low in alcohol content until the mid-18th century.

There is contradictory information about Russians’ inclination toward alcohol in the 15th and 16th centuries. Some documents noted that Russians “indulge in excessive drinking whenever the occasion arises,” while others claimed that Russians “rarely drink wine.” The heaviest drinkers in medieval Europe were actually Germans. There were many sayings about their desire for alcohol, such as “drunk as a German.”

The Russian state played a significant role in the spread of alcohol consumption in the country. In the 19th century, the emperors began to establish a state monopoly, largely due to the rise of illegal production of low-quality vodka. Thus, only the government was permitted to produce the alcohol. This soon filled the state treasury with huge revenues, but it also encouraged vodka consumption. The situation worsened when the industrial production of vodka began in the country, causing its prices to drop sharply and making it available to even low-income citizens.

Meanwhile, a powerful anti-alcohol movement started in the 19th century. Government policies were made and public organizations established to prevent the spread of alcoholism in the country. The movement continued over the years; however, the problem remains. Although Russia does not occupy first place when it comes to alcohol consumption per capita, it is still close to the top.

Which of the following is true about vodka production?$r$, $r$["Vodka production in Russia started in the 15th century.","The first vodka made from wheat was imported from France.","Germany was the biggest vodka producer in medieval Europe.","Russian people were encouraged to make their own vodka in the 19th century."]$r$::jsonb, $r$["Vodka production in Russia started in the 15th century."]$r$::jsonb, $r$正確答案：(A)Vodka production in Russia started in the 15th century.。$r$, $r${"paperNumber":44,"paper":"114 學測英文","source":"gsat-114","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$f8e3d149e566c896cd092ed36f535c73ca6ebc21fea4c48624f2ef43136d7df2$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f8e3d149e566c896cd092ed36f535c73ca6ebc21fea4c48624f2ef43136d7df2$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
Russia is widely portrayed as the most alcohol-dependent country in the world. Critics of the country say that drinking is almost an inherent trait of the Russian people. However, there is more to the story.

The consumption of alcoholic beverages was unusual in ancient Russia. Before the adoption of Christianity in Russia (10th century), there were no vineyards and therefore no wine. People only drank beverages with low alcohol content. Vodka, Russia’s national drink, was not a Russian invention. The liquid was originally a grape alcohol introduced from France in the late 14th century. The first Russian-made vodka appeared in the 15th century, and the drink remained relatively low in alcohol content until the mid-18th century.

There is contradictory information about Russians’ inclination toward alcohol in the 15th and 16th centuries. Some documents noted that Russians “indulge in excessive drinking whenever the occasion arises,” while others claimed that Russians “rarely drink wine.” The heaviest drinkers in medieval Europe were actually Germans. There were many sayings about their desire for alcohol, such as “drunk as a German.”

The Russian state played a significant role in the spread of alcohol consumption in the country. In the 19th century, the emperors began to establish a state monopoly, largely due to the rise of illegal production of low-quality vodka. Thus, only the government was permitted to produce the alcohol. This soon filled the state treasury with huge revenues, but it also encouraged vodka consumption. The situation worsened when the industrial production of vodka began in the country, causing its prices to drop sharply and making it available to even low-income citizens.

Meanwhile, a powerful anti-alcohol movement started in the 19th century. Government policies were made and public organizations established to prevent the spread of alcoholism in the country. The movement continued over the years; however, the problem remains. Although Russia does not occupy first place when it comes to alcohol consumption per capita, it is still close to the top.

What does “This” in the fourth paragraph refer to?$r$, $r$["The alcohol.","The government.","The illegal production.","The state monopoly."]$r$::jsonb, $r$["The state monopoly."]$r$::jsonb, $r$正確答案：(D)The state monopoly.。$r$, $r${"paperNumber":45,"paper":"114 學測英文","source":"gsat-114","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$77bba138304f9e91536d55c0288f9c8b8f3e38946694a1c1f8f8e7521130c50d$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$77bba138304f9e91536d55c0288f9c8b8f3e38946694a1c1f8f8e7521130c50d$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
Russia is widely portrayed as the most alcohol-dependent country in the world. Critics of the country say that drinking is almost an inherent trait of the Russian people. However, there is more to the story.

The consumption of alcoholic beverages was unusual in ancient Russia. Before the adoption of Christianity in Russia (10th century), there were no vineyards and therefore no wine. People only drank beverages with low alcohol content. Vodka, Russia’s national drink, was not a Russian invention. The liquid was originally a grape alcohol introduced from France in the late 14th century. The first Russian-made vodka appeared in the 15th century, and the drink remained relatively low in alcohol content until the mid-18th century.

There is contradictory information about Russians’ inclination toward alcohol in the 15th and 16th centuries. Some documents noted that Russians “indulge in excessive drinking whenever the occasion arises,” while others claimed that Russians “rarely drink wine.” The heaviest drinkers in medieval Europe were actually Germans. There were many sayings about their desire for alcohol, such as “drunk as a German.”

The Russian state played a significant role in the spread of alcohol consumption in the country. In the 19th century, the emperors began to establish a state monopoly, largely due to the rise of illegal production of low-quality vodka. Thus, only the government was permitted to produce the alcohol. This soon filled the state treasury with huge revenues, but it also encouraged vodka consumption. The situation worsened when the industrial production of vodka began in the country, causing its prices to drop sharply and making it available to even low-income citizens.

Meanwhile, a powerful anti-alcohol movement started in the 19th century. Government policies were made and public organizations established to prevent the spread of alcoholism in the country. The movement continued over the years; however, the problem remains. Although Russia does not occupy first place when it comes to alcohol consumption per capita, it is still close to the top.

How does the author conclude the passage in the last paragraph?$r$, $r$["By providing further facts.","By summarizing the main ideas.","By raising a new problem.","By making a future prediction."]$r$::jsonb, $r$["By providing further facts."]$r$::jsonb, $r$正確答案：(A)By providing further facts.。$r$, $r${"paperNumber":46,"paper":"114 學測英文","source":"gsat-114","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$7e84c90c4720c31a3e0aa30e4e276acf17a6186dc148fb2c96e94d40f77edfb4$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e84c90c4720c31a3e0aa30e4e276acf17a6186dc148fb2c96e94d40f77edfb4$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
A zoo is a place where animals in captivity are put on display for humans to see. While early zoos put emphasis on displaying as many unusual creatures as possible, most modern zoos now focus on conservation and education. Still, many animal rights activists believe the cost of confining animals outweighs the benefits. What are your opinions? Feel free to share your ideas on this forum.

A. Amy
Personally I’m against zoos, though I do understand some of the arguments why they should exist. I don’t agree with caging animals for our entertainment.

B. Ben
What gives humans the right to capture, confine, or breed other species? Even if an animal is endangered, does that justify restricting its freedom?

C. Cathy
Zoos are a tradition, and a visit to a zoo is a wholesome family activity. Wildlife encounters are unforgettable experiences for children and adults alike.

D. Daniel
To me, a zoo can be a good place for endangered species which have difficulty finding suitable mates in the wild.

E. Eddie
My childhood memory of a polar bear pacing back and forth in a very small space in a zoo keeps haunting me. Is it a good idea to keep animals in sites not suited to them?

F. Frank
Well, if zoos are an inevitability, zoo keepers must provide the best possible conditions for the animals that live in captivity—to say the least!

G. George
Zoos have an educational aspect to it. It’s easier to learn about an animal by seeing them in person.

H. Henry
Most animals in zoos are not endangered, nor are they being prepared for release into natural habitats. In fact, it is nearly impossible to release captive-bred animals.

I. Irene
Fostering empathy…By seeing an animal up close, the public could be encouraged to be more sensitive and compassionate to a species that is facing extinction in the wild.

J. Jack
In making a case for or against zoos, both sides argue that they’re saving animals. Whether or not zoos benefit the animal community, they certainly do make money. Like it or not, zoos will continue to exist as long as there is a demand for them.

Modern zoos serve the purposes of conserving endangered species as well as ＿＿＿＿ visitors. However, some people are against zoos because the animals 48 there will lose the freedom they enjoy in the wild.$r$, $r$[]$r$::jsonb, $r$["entertaining","educating"]$r$::jsonb, $r$滿分參考答案：entertaining / educating。$r$, $r${"paperNumber":47,"paper":"114 學測英文","source":"gsat-114","group":"47-50","section":"混合題","blanks":[{"hint":"47","points":2,"answers":["entertaining","educating"]}]}$r$::jsonb, $r$a8c0c96b9b06abfc1a088e15e36fbc010c781628b560842f7a1af180c3904d4d$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a8c0c96b9b06abfc1a088e15e36fbc010c781628b560842f7a1af180c3904d4d$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
A zoo is a place where animals in captivity are put on display for humans to see. While early zoos put emphasis on displaying as many unusual creatures as possible, most modern zoos now focus on conservation and education. Still, many animal rights activists believe the cost of confining animals outweighs the benefits. What are your opinions? Feel free to share your ideas on this forum.

A. Amy
Personally I’m against zoos, though I do understand some of the arguments why they should exist. I don’t agree with caging animals for our entertainment.

B. Ben
What gives humans the right to capture, confine, or breed other species? Even if an animal is endangered, does that justify restricting its freedom?

C. Cathy
Zoos are a tradition, and a visit to a zoo is a wholesome family activity. Wildlife encounters are unforgettable experiences for children and adults alike.

D. Daniel
To me, a zoo can be a good place for endangered species which have difficulty finding suitable mates in the wild.

E. Eddie
My childhood memory of a polar bear pacing back and forth in a very small space in a zoo keeps haunting me. Is it a good idea to keep animals in sites not suited to them?

F. Frank
Well, if zoos are an inevitability, zoo keepers must provide the best possible conditions for the animals that live in captivity—to say the least!

G. George
Zoos have an educational aspect to it. It’s easier to learn about an animal by seeing them in person.

H. Henry
Most animals in zoos are not endangered, nor are they being prepared for release into natural habitats. In fact, it is nearly impossible to release captive-bred animals.

I. Irene
Fostering empathy…By seeing an animal up close, the public could be encouraged to be more sensitive and compassionate to a species that is facing extinction in the wild.

J. Jack
In making a case for or against zoos, both sides argue that they’re saving animals. Whether or not zoos benefit the animal community, they certainly do make money. Like it or not, zoos will continue to exist as long as there is a demand for them.

Modern zoos serve the purposes of conserving endangered species as well as 47 visitors. However, some people are against zoos because the animals ＿＿＿＿ there will lose the freedom they enjoy in the wild.$r$, $r$[]$r$::jsonb, $r$["confined","caged"]$r$::jsonb, $r$滿分參考答案：confined / caged。$r$, $r${"paperNumber":48,"paper":"114 學測英文","source":"gsat-114","group":"47-50","section":"混合題","blanks":[{"hint":"48","points":2,"answers":["confined","caged"]}]}$r$::jsonb, $r$31f2c8f49a951851578adfc1190e1ac35c05c1ccbfe970dccd0f29f2a876ca19$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31f2c8f49a951851578adfc1190e1ac35c05c1ccbfe970dccd0f29f2a876ca19$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 47-50 題】
A zoo is a place where animals in captivity are put on display for humans to see. While early zoos put emphasis on displaying as many unusual creatures as possible, most modern zoos now focus on conservation and education. Still, many animal rights activists believe the cost of confining animals outweighs the benefits. What are your opinions? Feel free to share your ideas on this forum.

A. Amy
Personally I’m against zoos, though I do understand some of the arguments why they should exist. I don’t agree with caging animals for our entertainment.

B. Ben
What gives humans the right to capture, confine, or breed other species? Even if an animal is endangered, does that justify restricting its freedom?

C. Cathy
Zoos are a tradition, and a visit to a zoo is a wholesome family activity. Wildlife encounters are unforgettable experiences for children and adults alike.

D. Daniel
To me, a zoo can be a good place for endangered species which have difficulty finding suitable mates in the wild.

E. Eddie
My childhood memory of a polar bear pacing back and forth in a very small space in a zoo keeps haunting me. Is it a good idea to keep animals in sites not suited to them?

F. Frank
Well, if zoos are an inevitability, zoo keepers must provide the best possible conditions for the animals that live in captivity—to say the least!

G. George
Zoos have an educational aspect to it. It’s easier to learn about an animal by seeing them in person.

H. Henry
Most animals in zoos are not endangered, nor are they being prepared for release into natural habitats. In fact, it is nearly impossible to release captive-bred animals.

I. Irene
Fostering empathy…By seeing an animal up close, the public could be encouraged to be more sensitive and compassionate to a species that is facing extinction in the wild.

J. Jack
In making a case for or against zoos, both sides argue that they’re saving animals. Whether or not zoos benefit the animal community, they certainly do make money. Like it or not, zoos will continue to exist as long as there is a demand for them.

From (A) to (J) in the above forum discussion, which ONES show a positive attitude toward zoos?$r$, $r$["Amy: Personally I’m against zoos, though I do understand some of the arguments why they should exist. I don’t agree with caging animals for our entertainment.","Ben: What gives humans the right to capture, confine, or breed other species? Even if an animal is endangered, does that justify restricting its freedom?","Cathy: Zoos are a tradition, and a visit to a zoo is a wholesome family activity. Wildlife encounters are unforgettable experiences for children and adults alike.","Daniel: To me, a zoo can be a good place for endangered species which have difficulty finding suitable mates in the wild.","Eddie: My childhood memory of a polar bear pacing back and forth in a very small space in a zoo keeps haunting me. Is it a good idea to keep animals in sites not suited to them?","Frank: Well, if zoos are an inevitability, zoo keepers must provide the best possible conditions for the animals that live in captivity—to say the least!","George: Zoos have an educational aspect to it. It’s easier to learn about an animal by seeing them in person.","Henry: Most animals in zoos are not endangered, nor are they being prepared for release into natural habitats. In fact, it is nearly impossible to release captive-bred animals.","Irene: Fostering empathy…By seeing an animal up close, the public could be encouraged to be more sensitive and compassionate to a species that is facing extinction in the wild.","Jack: In making a case for or against zoos, both sides argue that they’re saving animals. Whether or not zoos benefit the animal community, they certainly do make money. Like it or not, zoos will continue to exist as long as there is a demand for them."]$r$::jsonb, $r$["Cathy: Zoos are a tradition, and a visit to a zoo is a wholesome family activity. Wildlife encounters are unforgettable experiences for children and adults alike.","Daniel: To me, a zoo can be a good place for endangered species which have difficulty finding suitable mates in the wild.","George: Zoos have an educational aspect to it. It’s easier to learn about an animal by seeing them in person.","Irene: Fostering empathy…By seeing an animal up close, the public could be encouraged to be more sensitive and compassionate to a species that is facing extinction in the wild."]$r$::jsonb, $r$正確答案：(C)Cathy: Zoos are a tradition, and a visit to a zoo is a wholesome family activity. Wildlife encounters are unforgettable experiences for children and adults alike.、(D)Daniel: To me, a zoo can be a good place for endangered species which have difficulty finding suitable mates in the wild.、(G)George: Zoos have an educational aspect to it. It’s easier to learn about an animal by seeing them in person.、(I)Irene: Fostering empathy…By seeing an animal up close, the public could be encouraged to be more sensitive and compassionate to a species that is facing extinction in the wild.。$r$, $r${"paperNumber":49,"paper":"114 學測英文","source":"gsat-114","group":"47-50","section":"混合題","pickCount":4}$r$::jsonb, $r$680d4ca7897382ab827678ca3cf7564b273383126d684e0efeffb6513c0d415c$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$680d4ca7897382ab827678ca3cf7564b273383126d684e0efeffb6513c0d415c$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
A zoo is a place where animals in captivity are put on display for humans to see. While early zoos put emphasis on displaying as many unusual creatures as possible, most modern zoos now focus on conservation and education. Still, many animal rights activists believe the cost of confining animals outweighs the benefits. What are your opinions? Feel free to share your ideas on this forum.

A. Amy
Personally I’m against zoos, though I do understand some of the arguments why they should exist. I don’t agree with caging animals for our entertainment.

B. Ben
What gives humans the right to capture, confine, or breed other species? Even if an animal is endangered, does that justify restricting its freedom?

C. Cathy
Zoos are a tradition, and a visit to a zoo is a wholesome family activity. Wildlife encounters are unforgettable experiences for children and adults alike.

D. Daniel
To me, a zoo can be a good place for endangered species which have difficulty finding suitable mates in the wild.

E. Eddie
My childhood memory of a polar bear pacing back and forth in a very small space in a zoo keeps haunting me. Is it a good idea to keep animals in sites not suited to them?

F. Frank
Well, if zoos are an inevitability, zoo keepers must provide the best possible conditions for the animals that live in captivity—to say the least!

G. George
Zoos have an educational aspect to it. It’s easier to learn about an animal by seeing them in person.

H. Henry
Most animals in zoos are not endangered, nor are they being prepared for release into natural habitats. In fact, it is nearly impossible to release captive-bred animals.

I. Irene
Fostering empathy…By seeing an animal up close, the public could be encouraged to be more sensitive and compassionate to a species that is facing extinction in the wild.

J. Jack
In making a case for or against zoos, both sides argue that they’re saving animals. Whether or not zoos benefit the animal community, they certainly do make money. Like it or not, zoos will continue to exist as long as there is a demand for them.

Which phrase on the forum discussion carries the meaning of “building the ability to understand and share the feelings of others”?

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["fostering empathy","Fostering empathy"]$r$::jsonb, $r$滿分參考答案：fostering empathy。$r$, $r${"paperNumber":50,"paper":"114 學測英文","source":"gsat-114","group":"47-50","section":"混合題","blanks":[{"hint":"50","points":2,"answers":["fostering empathy","Fostering empathy"]}]}$r$::jsonb, $r$b1482a2d72fa4dbf904af1d6c37d06dccc52d7ec4dea58c26fd990d602f2a024$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b1482a2d72fa4dbf904af1d6c37d06dccc52d7ec4dea58c26fd990d602f2a024$r$);

-- Q51 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
人類的想像和創意是科技進步最大的驅動力。$r$, $r$[]$r$::jsonb, $r$["Human’s imagination and creativity is the biggest driving force for technological advancement."]$r$::jsonb, $r$Human’s imagination and creativity is the biggest driving force for technological advancement.$r$, $r${"paperNumber":51,"paper":"114 學測英文","source":"gsat-114","group":"中譯英","section":"中譯英","referenceAnswer":"Human’s imagination and creativity is the biggest driving force for technological advancement.","maxPoints":4,"alternates":["Mankind’s imagination and creativity is the strongest driving power for technological advancement.","Human’s imagination and creativity is the biggest driving force for technological advances.","Mankind’s imagination and creativity is the strongest driving force for technological advance."]}$r$::jsonb, $r$4a298128c94719499846fb3686c6d158ef1a8d279db31a493acdd3cbfb98d042$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4a298128c94719499846fb3686c6d158ef1a8d279db31a493acdd3cbfb98d042$r$);

-- Q52 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
過去在科幻電影中出現的神奇物件，現在正逐一成真。$r$, $r$[]$r$::jsonb, $r$["Amazing things that appeared in science-fiction movies in the past are now becoming reality one by one."]$r$::jsonb, $r$Amazing things that appeared in science-fiction movies in the past are now becoming reality one by one.$r$, $r${"paperNumber":52,"paper":"114 學測英文","source":"gsat-114","group":"中譯英","section":"中譯英","referenceAnswer":"Amazing things that appeared in science-fiction movies in the past are now becoming reality one by one.","maxPoints":4,"alternates":["Fantastic objects that appeared in sci-fi films in the past are now becoming real one by one.","Amazing things that appeared in science-fiction movies in the past are now becoming real one by one."]}$r$::jsonb, $r$8b3004254dca6d3265ca5ab7232eaa50e79305b9101689af829a5db5ae1f7ec8$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8b3004254dca6d3265ca5ab7232eaa50e79305b9101689af829a5db5ae1f7ec8$r$);

-- Q53 (英文作文）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$114 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少120個單詞（words）。

提示：每逢颱風逼近臺灣，各縣市政府會依氣象預報的內容而決定隔日是否停止上班上課。請針對這個議題寫一篇英文作文，文分兩段。第一段根據下方對比圖片，描述颱風假時，實際上可能出現的兩種不同情景；第二段說明你對放颱風假的看法與經驗。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"114 學測英文","source":"gsat-114","group":"英文作文","section":"英文作文","maxPoints":20,"rubric":"Scored holistically out of 20 on content, organization, grammar and sentence structure, and vocabulary and spelling: 特優 (excellent) 19–20, 優 (good) 15–18, 可 (fair) 10–14, 差 (poor) 5–9, 劣 (very poor) 0–4. Content must address the prompt with specific, well-developed details; organization must be coherent, with a clear opening, development and conclusion and appropriate transitions; grammar, vocabulary, spelling and punctuation must be accurate. Deduct 1 point for a clearly insufficient word count and 1 point for not dividing the essay into paragraphs.","imagePrompt":"Two side-by-side black-and-white photographs: (left) a long queue of people waiting indoors in a food court, standing behind barrier ropes in front of food counters; (right) a rain-soaked street during a typhoon, with scooter riders in rain gear and cars driving through heavy rain and standing water.","images":[{"src":"/gsat-114-essay-a.jpg","alt":"圖 A"},{"src":"/gsat-114-essay-b.jpg","alt":"圖 B"}]}$r$::jsonb, $r$603a85e975f1d5bea33f060afa2dfd4beb17f152c81d575c836680f57a15d228$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$603a85e975f1d5bea33f060afa2dfd4beb17f152c81d575c836680f57a15d228$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6d43dfc9873ee8ce060ec0ea4bbb62a3cf55957163b1feabf3846ab12389209c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":1,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6d43dfc9873ee8ce060ec0ea4bbb62a3cf55957163b1feabf3846ab12389209c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10c50b9bf3043fb15f396476dcc00eda3a1b2a588b3aefbd6afefe1175585587$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":2,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10c50b9bf3043fb15f396476dcc00eda3a1b2a588b3aefbd6afefe1175585587$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$429ef852cd99013d5ac262e382c85963baf8293828a49ba1838b0bcd98fdca90$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":3,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$429ef852cd99013d5ac262e382c85963baf8293828a49ba1838b0bcd98fdca90$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$41dc7e51ab5b12f93028b4bfa39da982da0ede7050760ace88465a9efd8646b5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":4,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$41dc7e51ab5b12f93028b4bfa39da982da0ede7050760ace88465a9efd8646b5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bc2835befd012d5d5ca4809718cd9516116ab3e1d0882b96880a274037ece82b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":5,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bc2835befd012d5d5ca4809718cd9516116ab3e1d0882b96880a274037ece82b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9eae45da3d30834d5ca5890bf024badd439736a1bf325570f531b000547b96ef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":6,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9eae45da3d30834d5ca5890bf024badd439736a1bf325570f531b000547b96ef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$370ed58dff06f77fd139a0c36a06f35d622349a2de6139d02e8860ff75a629f1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":7,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$370ed58dff06f77fd139a0c36a06f35d622349a2de6139d02e8860ff75a629f1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cce7e48b22aa2b91ecf6f13428612ab7f445260c9051e9dc5f534fb464e638ff$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":8,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cce7e48b22aa2b91ecf6f13428612ab7f445260c9051e9dc5f534fb464e638ff$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a9acf57b59c692d07e814f4baddf28bd7be17b32bc554687cc2565093cff5500$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":9,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a9acf57b59c692d07e814f4baddf28bd7be17b32bc554687cc2565093cff5500$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf2d68b303859edc43cd08a380cede821ff4c27f70a48e3a0cbb4df828cbc2fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":10,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf2d68b303859edc43cd08a380cede821ff4c27f70a48e3a0cbb4df828cbc2fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fbd713bfcff0dcc9f3e3f0ba8a9710736b4d64968fc2b4a9bf7a2273d1dabed6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":11,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fbd713bfcff0dcc9f3e3f0ba8a9710736b4d64968fc2b4a9bf7a2273d1dabed6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c7e25c0a31ee2991f8ab6c21f98867d31d94e5f2a60fbac4574816b83161b029$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":12,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c7e25c0a31ee2991f8ab6c21f98867d31d94e5f2a60fbac4574816b83161b029$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$407db32337e1f017062023a0906eb52eb8291a3266b31d23c79a4451b1fb69cc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":13,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$407db32337e1f017062023a0906eb52eb8291a3266b31d23c79a4451b1fb69cc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$60f7e1b0e7ce6b5c389cc2759d0f5c50440a6fbe50a7c6ba455eeb401428a03e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":14,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$60f7e1b0e7ce6b5c389cc2759d0f5c50440a6fbe50a7c6ba455eeb401428a03e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$947bd40b3d844932f6171148b03d3cc21a3b89f332280e66d9eac1822d0e861b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":15,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$947bd40b3d844932f6171148b03d3cc21a3b89f332280e66d9eac1822d0e861b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e482061a18485138e177bd771ec5a202d249dfc9121b62b1ba6f7efe485f4b68$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":16,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e482061a18485138e177bd771ec5a202d249dfc9121b62b1ba6f7efe485f4b68$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8fd970447f605cf9f2ea214b16a31d282d6fcb068197e946b0b62d11a0f4483c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":17,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8fd970447f605cf9f2ea214b16a31d282d6fcb068197e946b0b62d11a0f4483c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e267a7b92f3d053030820bcd61f5d73f64858cfbedca211501fa01504fee4448$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":18,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e267a7b92f3d053030820bcd61f5d73f64858cfbedca211501fa01504fee4448$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de81315b2e0b4fa381b8fc4ef381d5f824eae5ead00db777440ef9622ab72af2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":19,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de81315b2e0b4fa381b8fc4ef381d5f824eae5ead00db777440ef9622ab72af2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fbcb61b0c89fbfea40cb65f1d0a9341caab28b474a6b8afaf5f090f79bdcbb6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":20,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fbcb61b0c89fbfea40cb65f1d0a9341caab28b474a6b8afaf5f090f79bdcbb6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ce0fb90d318ee7ed0dcf6bab7d85d1d89690b341cea8ed90b4780c9490364e82$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":21,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ce0fb90d318ee7ed0dcf6bab7d85d1d89690b341cea8ed90b4780c9490364e82$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$deabe852b9e07fc9e689e89d63b78b9a7e4b8a56562adf2892b2cfd563a9854a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":22,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$deabe852b9e07fc9e689e89d63b78b9a7e4b8a56562adf2892b2cfd563a9854a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b0fe2991a72b7d52aacb4ede85c9371003cdb6394c07ffb8ce49e1a64a66472$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":23,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b0fe2991a72b7d52aacb4ede85c9371003cdb6394c07ffb8ce49e1a64a66472$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7f3ed7c1efeb65e031ccaebdb801584bfb6bc0d4074ee48ce49917a7a79212ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":24,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7f3ed7c1efeb65e031ccaebdb801584bfb6bc0d4074ee48ce49917a7a79212ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d4111d89d473a5918a2feb77c5a7cda74b096186edbeebb7a68f5bc383bee107$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":25,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d4111d89d473a5918a2feb77c5a7cda74b096186edbeebb7a68f5bc383bee107$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dcfab90ef702dd38e98ff7f69e29d7dff299499da4c147670731678b49447c3f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":26,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dcfab90ef702dd38e98ff7f69e29d7dff299499da4c147670731678b49447c3f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d43f35a250f101547387b072810fd013587c343b5d31474e846fb67518b36945$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":27,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d43f35a250f101547387b072810fd013587c343b5d31474e846fb67518b36945$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6647247f8c6fb2e373609fe0bb4ec35c4acaa5a8a607ec4583d266267f21b33e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":28,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6647247f8c6fb2e373609fe0bb4ec35c4acaa5a8a607ec4583d266267f21b33e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3310c681e33d29e4dca53db726d8763ab7c2789aa36f8bffe41e3641f299cf81$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":29,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3310c681e33d29e4dca53db726d8763ab7c2789aa36f8bffe41e3641f299cf81$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8950affd4de4a616b999c7a4a54e0fe80eb6fd70cd0b4450d93cbc574db2cef4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":30,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8950affd4de4a616b999c7a4a54e0fe80eb6fd70cd0b4450d93cbc574db2cef4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$267fa725f8534b2e33b0fd30dcc9f665b80e5f0a95e8a98c4e897c16ae06b742$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":31,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$267fa725f8534b2e33b0fd30dcc9f665b80e5f0a95e8a98c4e897c16ae06b742$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$adeb37fc7daa328f852c99fa9f619b42ee6f9728d58a48e93f1dce427fa83106$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":32,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$adeb37fc7daa328f852c99fa9f619b42ee6f9728d58a48e93f1dce427fa83106$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d49ed4f1a9f5c286979032946e0d92b2196c5d746e4f563ce7d56bb7a8d0c11b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":33,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d49ed4f1a9f5c286979032946e0d92b2196c5d746e4f563ce7d56bb7a8d0c11b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6d100797dacae5f3c9f7c550912241a255df6cee9649fdaa49b70b8e9d499278$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":34,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6d100797dacae5f3c9f7c550912241a255df6cee9649fdaa49b70b8e9d499278$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6cfa95658d9699218cb2005ab4e78be447c901f779760f372a627793a5490c11$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":35,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6cfa95658d9699218cb2005ab4e78be447c901f779760f372a627793a5490c11$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31a03e5e44ad0d815ceaae34dac32a14d11055c27accd28cc2ac8cd18480d397$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":36,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31a03e5e44ad0d815ceaae34dac32a14d11055c27accd28cc2ac8cd18480d397$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$424a6d9d738e97965d75d2dc2d00fb3c90ac247da65cfacb5bdee595372b7248$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":37,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$424a6d9d738e97965d75d2dc2d00fb3c90ac247da65cfacb5bdee595372b7248$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07fa1f665e5287838f64ed04e9885fe3acf00168aa5ec23069f002f20e374997$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":38,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07fa1f665e5287838f64ed04e9885fe3acf00168aa5ec23069f002f20e374997$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9662cf36962ce602273f5122955fa6533a047da2f5270fbf195be5b8ba80d95e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":39,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9662cf36962ce602273f5122955fa6533a047da2f5270fbf195be5b8ba80d95e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4a721cf8a3cab61fa005c936f7ab701fe727f939e2caaec8fe8cfdcf0d733c89$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":40,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4a721cf8a3cab61fa005c936f7ab701fe727f939e2caaec8fe8cfdcf0d733c89$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e58f204ca3eba2e1bac2ba4ee1cd00e2e917d392ee17b6cd2816d798675c0e3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":41,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e58f204ca3eba2e1bac2ba4ee1cd00e2e917d392ee17b6cd2816d798675c0e3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$876677ef5ee2be9daac21fe9b0c4205e65f03825106c265985f08356374285e6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":42,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$876677ef5ee2be9daac21fe9b0c4205e65f03825106c265985f08356374285e6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a88ce5108d35a2c3a5ff126994ac00011e985c8eb5574dc37398bf7f72fa171d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":43,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a88ce5108d35a2c3a5ff126994ac00011e985c8eb5574dc37398bf7f72fa171d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f8e3d149e566c896cd092ed36f535c73ca6ebc21fea4c48624f2ef43136d7df2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":44,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f8e3d149e566c896cd092ed36f535c73ca6ebc21fea4c48624f2ef43136d7df2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$77bba138304f9e91536d55c0288f9c8b8f3e38946694a1c1f8f8e7521130c50d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":45,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$77bba138304f9e91536d55c0288f9c8b8f3e38946694a1c1f8f8e7521130c50d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e84c90c4720c31a3e0aa30e4e276acf17a6186dc148fb2c96e94d40f77edfb4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":46,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e84c90c4720c31a3e0aa30e4e276acf17a6186dc148fb2c96e94d40f77edfb4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a8c0c96b9b06abfc1a088e15e36fbc010c781628b560842f7a1af180c3904d4d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":47,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a8c0c96b9b06abfc1a088e15e36fbc010c781628b560842f7a1af180c3904d4d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31f2c8f49a951851578adfc1190e1ac35c05c1ccbfe970dccd0f29f2a876ca19$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":48,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31f2c8f49a951851578adfc1190e1ac35c05c1ccbfe970dccd0f29f2a876ca19$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$680d4ca7897382ab827678ca3cf7564b273383126d684e0efeffb6513c0d415c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":49,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$680d4ca7897382ab827678ca3cf7564b273383126d684e0efeffb6513c0d415c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b1482a2d72fa4dbf904af1d6c37d06dccc52d7ec4dea58c26fd990d602f2a024$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":50,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b1482a2d72fa4dbf904af1d6c37d06dccc52d7ec4dea58c26fd990d602f2a024$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4a298128c94719499846fb3686c6d158ef1a8d279db31a493acdd3cbfb98d042$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":51,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4a298128c94719499846fb3686c6d158ef1a8d279db31a493acdd3cbfb98d042$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8b3004254dca6d3265ca5ab7232eaa50e79305b9101689af829a5db5ae1f7ec8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":52,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8b3004254dca6d3265ca5ab7232eaa50e79305b9101689af829a5db5ae1f7ec8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990","source":"gsat-114"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$603a85e975f1d5bea33f060afa2dfd4beb17f152c81d575c836680f57a15d228$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$114 學測英文$r$, $r${"paperNumber":53,"source":"gsat-114"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$603a85e975f1d5bea33f060afa2dfd4beb17f152c81d575c836680f57a15d228$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub, 1 bank, 53 questions, 53 memberships, 53 sources for this paper.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$432a2452-9c8b-5d79-943a-9fa2d4a2a990$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:432a2452-9c8b-5d79-943a-9fa2d4a2a990$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$7f2b1ea3-6fac-5d78-ab23-fdc7759d273b$r$::uuid) AS memberships;
