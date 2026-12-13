-- SCORE RANGES (級距）: NO 級距/級分 conversion table exists in any of the supplied PDFs for this year (paper + key + scoring guide all checked); none is stored and none is invented. Wei will provide 級距 details separately.
-- 113 學年度學科能力測驗 英文考科（113 學測英文）：
-- 53 questions (single 46, multiple 1, fill 3, translation 2, essay 1),
-- auto-scored target_score 72 (translation 8 pts judged separately by AI on meaning; essay 20 pts NOT scored — rubric shown for self-review).
-- Source: Wei's files 113-09d35c2e.pdf (paper), 113-f6389b54.pdf (MC key), 113.pdf (non-MC scoring guide).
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
-- FLAG: The scoring guide accepts two words for this blank: group or collective.
-- FLAG: The paper labels this a 簡答題 (short-answer question, 2 points); it is stored as type "fill" since the scoring guide gives accepted short answers.
-- FLAG: paperNumber 51 is assigned sequentially after Q50: the paper numbers this item “1” inside Part 3 （中譯英）.
-- FLAG: paperNumber 52 is assigned sequentially after Q50: the paper numbers this item “2” inside Part 3 （中譯英）.
-- FLAG: This essay is based on THREE pictures, not two, so images are recorded as A, B and C (the task template named only A/B).
-- FLAG: paperNumber 53 is assigned sequentially after Q50: the paper does not number the essay; it is Part 3, item 二 （英文作文）.
-- FLAG: Essay pictures were cropped from the rendered paper page (white background as printed); the raw embedded images carry a transparency mask that renders as a black background when extracted directly.

-- Dedicated question bank for the hub (inserted BEFORE the hub).
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$113 學測英文 專屬題庫$r$, $r$113 學年度學科能力測驗英文考科：官方歷屆試題（選擇題 62 分、混合題 10 分、非選擇題 28 分）。$r$, $r$英文$r$, $r$0$r$, $r$senior$r$, $r$exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b$r$, $r$exam$r$, $r${"examHubId":"d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","kind":"gsat","year":113}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b$r$);

-- Exam hub (published, any school, not grade-scoped, GSAT).
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b$r$::uuid, $r$113 學測英文$r$, $r$senior$r$, $r$$r$, 0, $r$學測$r$, 72, NULL, NULL, $r$published$r$, $r$113 學測英文：53 題（單選 46、多選 1、填空 3、翻譯 2、作文 1），限時 100 分鐘，自動計分滿分 72 分，翻譯每題另計 4 分，作文 20 分不計分，請對照評分原則自評。答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel":"senior","schoolName":"","grade":0,"subject":"英文","examNumber":"學測","kind":"gsat","year":113,"chapters":[],"units":[],"vocabularyRange":[],"questionTypes":["essay","fill","multiple","single","translation"],"difficulty":"normal","timeLimitSeconds":6000}$r$::jsonb, $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$People who desire a ______ figure should exercise regularly and maintain healthy eating habits.$r$, $r$["spicy","slender","slight","slippery"]$r$::jsonb, $r$["slender"]$r$::jsonb, $r$正確答案：(B)slender。$r$, $r${"paperNumber":1,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$73be045fe480a5dfd6a19f390ef4028b5a927ea2333b85fe16bd7757a5ad8305$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$73be045fe480a5dfd6a19f390ef4028b5a927ea2333b85fe16bd7757a5ad8305$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Watching the sun ______ from a sea of clouds is a must-do activity for all visitors to Ali Mountain.$r$, $r$["emerging","flashing","rushing","floating"]$r$::jsonb, $r$["emerging"]$r$::jsonb, $r$正確答案：(A)emerging。$r$, $r${"paperNumber":2,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$08ab28200eb0af79a50974014175dc37ce0279e73194282468aa7b309a7b851e$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$08ab28200eb0af79a50974014175dc37ce0279e73194282468aa7b309a7b851e$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Do you know what time the next bus is ______? I’ve been waiting here for more than 30 minutes.$r$, $r$["apt","due","bound","docked"]$r$::jsonb, $r$["due"]$r$::jsonb, $r$正確答案：(B)due。$r$, $r${"paperNumber":3,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$d31a9621e39b623b333207d9dffe97b6c8169d68876e22bb336ed712f5ba78e9$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d31a9621e39b623b333207d9dffe97b6c8169d68876e22bb336ed712f5ba78e9$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The roasting heat and high ______ made me feel hot and sticky, no matter what I did to cool off.$r$, $r$["density","humidity","circulation","atmosphere"]$r$::jsonb, $r$["humidity"]$r$::jsonb, $r$正確答案：(B)humidity。$r$, $r${"paperNumber":4,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$3406ea130dbecf763818dfb08a70d6ee3486e6815193faab35782a62171645f6$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3406ea130dbecf763818dfb08a70d6ee3486e6815193faab35782a62171645f6$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Artwork created by truly great artists such as Picasso and Monet will no doubt ______ the test of time.$r$, $r$["stay","take","serve","stand"]$r$::jsonb, $r$["stand"]$r$::jsonb, $r$正確答案：(D)stand。$r$, $r${"paperNumber":5,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$3fb2e74d8b98633bb2c03d0052b45dbf79862bd514608c1b7d7b0e47b2cdd253$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3fb2e74d8b98633bb2c03d0052b45dbf79862bd514608c1b7d7b0e47b2cdd253$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In some countries, military service is ______ for men only; women do not have to serve in the military.$r$, $r$["forceful","realistic","compulsory","distinctive"]$r$::jsonb, $r$["compulsory"]$r$::jsonb, $r$正確答案：(C)compulsory。$r$, $r${"paperNumber":6,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$8ade152fbdedd46aa96bee6d0149a2488d050f28dcc0223bc643b8f5debc29d3$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8ade152fbdedd46aa96bee6d0149a2488d050f28dcc0223bc643b8f5debc29d3$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The team complained that its leader always took the ______ for all the hard work done by the team members.$r$, $r$["advantage","revenge","remedy","credit"]$r$::jsonb, $r$["credit"]$r$::jsonb, $r$正確答案：(D)credit。$r$, $r${"paperNumber":7,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$fc0a8aa724f7a160d452db27b89664778ddee5d6f03fb58c4047d4eae7330dc9$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fc0a8aa724f7a160d452db27b89664778ddee5d6f03fb58c4047d4eae7330dc9$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Located at the center of the city, the business hotel ______ not only good service but also convenient public transport.$r$, $r$["proposes","contains","promises","confirms"]$r$::jsonb, $r$["promises"]$r$::jsonb, $r$正確答案：(C)promises。$r$, $r${"paperNumber":8,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$707e6f0095651137e771561d0caaf50ccd7fcab6895ca375c136f16181eff8d0$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$707e6f0095651137e771561d0caaf50ccd7fcab6895ca375c136f16181eff8d0$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$As blood supplies have fallen to a critically low level, many hospitals are making an ______ for the public to donate blood.$r$, $r$["appeal","approach","operation","observation"]$r$::jsonb, $r$["appeal"]$r$::jsonb, $r$正確答案：(A)appeal。$r$, $r${"paperNumber":9,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$ce6563592eb4dac9bdac4ae2a791f495c6153e46f4d10ba1017ca93c47aa4076$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ce6563592eb4dac9bdac4ae2a791f495c6153e46f4d10ba1017ca93c47aa4076$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$David felt disappointed when he found out that he could not choose his study partners, but would be ______ placed in a study group.$r$, $r$["eligibly","randomly","apparently","consequently"]$r$::jsonb, $r$["randomly"]$r$::jsonb, $r$正確答案：(B)randomly。$r$, $r${"paperNumber":10,"paper":"113 學測英文","source":"gsat-113","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$de9bcfc61735931d5f0eba3dba1344846f2834780489f1b12e2140babf7f39e2$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de9bcfc61735931d5f0eba3dba1344846f2834780489f1b12e2140babf7f39e2$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
Mystery shoppers are paid consumers who are hired to shop in stores and collect data. They are sent to a wide variety of service-based businesses, including stores, restaurants, and banks—potentially anywhere customers are served. Sometimes referred to as secret shoppers, mystery shoppers 11 regular customers to purchase items, eat in restaurants, make inquiries, or return items. They grade and report on the quality of products, customer service, and environment of the stores 12 they are assigned.

When evaluating a business, mystery shoppers have to follow certain standard procedures to avoid 13. They are often given a checklist that provides directions on what to observe or look out for to ensure consistency. Sometimes these shoppers collect data about their “normal” observations, such as cleanliness of the store or timeliness of the service. They may also pretend to be 14 customers, arguing with a salesperson without a good reason. With the data they collect, mystery shoppers can identify areas for 15 and thereby help enhance the quality of products and services. In this way, these secret shoppers may help a business gain a competitive edge.

Sometimes referred to as secret shoppers, mystery shoppers 11 regular customers to purchase items, eat in restaurants, make inquiries, or return items.$r$, $r$["call for","pose as","attend to","engage in"]$r$::jsonb, $r$["pose as"]$r$::jsonb, $r$正確答案：(B)pose as。$r$, $r${"paperNumber":11,"paper":"113 學測英文","source":"gsat-113","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$b9424653385ade0cd25ec5529e534cfb07189fd3da7264a3e56e3fabeb1cb571$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b9424653385ade0cd25ec5529e534cfb07189fd3da7264a3e56e3fabeb1cb571$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
Mystery shoppers are paid consumers who are hired to shop in stores and collect data. They are sent to a wide variety of service-based businesses, including stores, restaurants, and banks—potentially anywhere customers are served. Sometimes referred to as secret shoppers, mystery shoppers 11 regular customers to purchase items, eat in restaurants, make inquiries, or return items. They grade and report on the quality of products, customer service, and environment of the stores 12 they are assigned.

When evaluating a business, mystery shoppers have to follow certain standard procedures to avoid 13. They are often given a checklist that provides directions on what to observe or look out for to ensure consistency. Sometimes these shoppers collect data about their “normal” observations, such as cleanliness of the store or timeliness of the service. They may also pretend to be 14 customers, arguing with a salesperson without a good reason. With the data they collect, mystery shoppers can identify areas for 15 and thereby help enhance the quality of products and services. In this way, these secret shoppers may help a business gain a competitive edge.

They grade and report on the quality of products, customer service, and environment of the stores 12 they are assigned.$r$, $r$["in that","with which","for that","to which"]$r$::jsonb, $r$["to which"]$r$::jsonb, $r$正確答案：(D)to which。$r$, $r${"paperNumber":12,"paper":"113 學測英文","source":"gsat-113","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$fa5382ea8ee877ceaca34bc2efcbfdab398578f347dcd24ca6cdbf91932388ce$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fa5382ea8ee877ceaca34bc2efcbfdab398578f347dcd24ca6cdbf91932388ce$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
Mystery shoppers are paid consumers who are hired to shop in stores and collect data. They are sent to a wide variety of service-based businesses, including stores, restaurants, and banks—potentially anywhere customers are served. Sometimes referred to as secret shoppers, mystery shoppers 11 regular customers to purchase items, eat in restaurants, make inquiries, or return items. They grade and report on the quality of products, customer service, and environment of the stores 12 they are assigned.

When evaluating a business, mystery shoppers have to follow certain standard procedures to avoid 13. They are often given a checklist that provides directions on what to observe or look out for to ensure consistency. Sometimes these shoppers collect data about their “normal” observations, such as cleanliness of the store or timeliness of the service. They may also pretend to be 14 customers, arguing with a salesperson without a good reason. With the data they collect, mystery shoppers can identify areas for 15 and thereby help enhance the quality of products and services. In this way, these secret shoppers may help a business gain a competitive edge.

When evaluating a business, mystery shoppers have to follow certain standard procedures to avoid 13 .$r$, $r$["keen competitions","financial hardship","racial conflicts","personal bias"]$r$::jsonb, $r$["personal bias"]$r$::jsonb, $r$正確答案：(D)personal bias。$r$, $r${"paperNumber":13,"paper":"113 學測英文","source":"gsat-113","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$976db567ae54efe5077a913c1c4c29ce452347facddadc1a34ed5d14418b6919$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$976db567ae54efe5077a913c1c4c29ce452347facddadc1a34ed5d14418b6919$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
Mystery shoppers are paid consumers who are hired to shop in stores and collect data. They are sent to a wide variety of service-based businesses, including stores, restaurants, and banks—potentially anywhere customers are served. Sometimes referred to as secret shoppers, mystery shoppers 11 regular customers to purchase items, eat in restaurants, make inquiries, or return items. They grade and report on the quality of products, customer service, and environment of the stores 12 they are assigned.

When evaluating a business, mystery shoppers have to follow certain standard procedures to avoid 13. They are often given a checklist that provides directions on what to observe or look out for to ensure consistency. Sometimes these shoppers collect data about their “normal” observations, such as cleanliness of the store or timeliness of the service. They may also pretend to be 14 customers, arguing with a salesperson without a good reason. With the data they collect, mystery shoppers can identify areas for 15 and thereby help enhance the quality of products and services. In this way, these secret shoppers may help a business gain a competitive edge.

They may also pretend to be 14 customers, arguing with a salesperson without a good reason.$r$, $r$["difficult","potential","constant","anonymous"]$r$::jsonb, $r$["difficult"]$r$::jsonb, $r$正確答案：(A)difficult。$r$, $r${"paperNumber":14,"paper":"113 學測英文","source":"gsat-113","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$07ccdb989aae62bdf83471f3e1996e3bad3f223160ac046cde3ae9cf7adaecee$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07ccdb989aae62bdf83471f3e1996e3bad3f223160ac046cde3ae9cf7adaecee$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
Mystery shoppers are paid consumers who are hired to shop in stores and collect data. They are sent to a wide variety of service-based businesses, including stores, restaurants, and banks—potentially anywhere customers are served. Sometimes referred to as secret shoppers, mystery shoppers 11 regular customers to purchase items, eat in restaurants, make inquiries, or return items. They grade and report on the quality of products, customer service, and environment of the stores 12 they are assigned.

When evaluating a business, mystery shoppers have to follow certain standard procedures to avoid 13. They are often given a checklist that provides directions on what to observe or look out for to ensure consistency. Sometimes these shoppers collect data about their “normal” observations, such as cleanliness of the store or timeliness of the service. They may also pretend to be 14 customers, arguing with a salesperson without a good reason. With the data they collect, mystery shoppers can identify areas for 15 and thereby help enhance the quality of products and services. In this way, these secret shoppers may help a business gain a competitive edge.

With the data they collect, mystery shoppers can identify areas for 15 and thereby help enhance the quality of products and services.$r$, $r$["distribution","expectation","improvement","management"]$r$::jsonb, $r$["improvement"]$r$::jsonb, $r$正確答案：(C)improvement。$r$, $r${"paperNumber":15,"paper":"113 學測英文","source":"gsat-113","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$4ad7aea8a1fc57c07e416df8e1eb249199d0dcba2c20cb74278f2403e898aaf6$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ad7aea8a1fc57c07e416df8e1eb249199d0dcba2c20cb74278f2403e898aaf6$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
The modern worker rolls out of bed, groans, and turns off an alarm clock before reluctantly getting up for the day’s work. But how did people get to work on time before alarm clocks were widely used?

During the second Industrial Age, people toiled at unusual hours in mines or factories and often had to get up for work early in the morning. They 16 alarm clocks because adjustable alarms had been invented by the mid-19th century. But the new device was still relatively expensive and unreliable. British workers thus relied on a human alarm clock known as a “knocker-up.” 17 sticks or pea shooters, the human alarms would tour the streets, tap on windows, or blast them with dried peas, trying to wake paying customers in time for work.

Whether they wielded rods or pea shooters, knockers-up became 18 throughout the United Kingdom. Every morning, these people, often older in age, were seen in big streets and small alleys, waking up their customers professionally. They usually would not leave people’s houses until they were sure their customers were awake.

While the practice continued in some parts of the country until the 1970s, it 19 as alarm clocks became more widespread and affordable. Today, beeping alarm clocks and smartphones that play morning music are surely simpler and more convenient. However, they cannot 20 the personal attention coming from the distinctive tap of a pea shooter.

They 16 alarm clocks because adjustable alarms had been invented by the mid-19th century.$r$, $r$["must be using","could have used","had hardly used","were mostly using"]$r$::jsonb, $r$["could have used"]$r$::jsonb, $r$正確答案：(B)could have used。$r$, $r${"paperNumber":16,"paper":"113 學測英文","source":"gsat-113","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$fa12ac4ee83e3c845b259f4e50353108a640b1ab30a4d3a45617b2cae5e9f3d0$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fa12ac4ee83e3c845b259f4e50353108a640b1ab30a4d3a45617b2cae5e9f3d0$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
The modern worker rolls out of bed, groans, and turns off an alarm clock before reluctantly getting up for the day’s work. But how did people get to work on time before alarm clocks were widely used?

During the second Industrial Age, people toiled at unusual hours in mines or factories and often had to get up for work early in the morning. They 16 alarm clocks because adjustable alarms had been invented by the mid-19th century. But the new device was still relatively expensive and unreliable. British workers thus relied on a human alarm clock known as a “knocker-up.” 17 sticks or pea shooters, the human alarms would tour the streets, tap on windows, or blast them with dried peas, trying to wake paying customers in time for work.

Whether they wielded rods or pea shooters, knockers-up became 18 throughout the United Kingdom. Every morning, these people, often older in age, were seen in big streets and small alleys, waking up their customers professionally. They usually would not leave people’s houses until they were sure their customers were awake.

While the practice continued in some parts of the country until the 1970s, it 19 as alarm clocks became more widespread and affordable. Today, beeping alarm clocks and smartphones that play morning music are surely simpler and more convenient. However, they cannot 20 the personal attention coming from the distinctive tap of a pea shooter.

17 sticks or pea shooters, the human alarms would tour the streets, tap on windows, or blast them with dried peas, trying to wake paying customers in time for work.$r$, $r$["Aimed at","Trained for","Equipped with","Exhausted by"]$r$::jsonb, $r$["Equipped with"]$r$::jsonb, $r$正確答案：(C)Equipped with。$r$, $r${"paperNumber":17,"paper":"113 學測英文","source":"gsat-113","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$78e16256fa3507eb294e9cd04dae8896393e7bb5301201bc06a1fc1515f828bc$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78e16256fa3507eb294e9cd04dae8896393e7bb5301201bc06a1fc1515f828bc$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
The modern worker rolls out of bed, groans, and turns off an alarm clock before reluctantly getting up for the day’s work. But how did people get to work on time before alarm clocks were widely used?

During the second Industrial Age, people toiled at unusual hours in mines or factories and often had to get up for work early in the morning. They 16 alarm clocks because adjustable alarms had been invented by the mid-19th century. But the new device was still relatively expensive and unreliable. British workers thus relied on a human alarm clock known as a “knocker-up.” 17 sticks or pea shooters, the human alarms would tour the streets, tap on windows, or blast them with dried peas, trying to wake paying customers in time for work.

Whether they wielded rods or pea shooters, knockers-up became 18 throughout the United Kingdom. Every morning, these people, often older in age, were seen in big streets and small alleys, waking up their customers professionally. They usually would not leave people’s houses until they were sure their customers were awake.

While the practice continued in some parts of the country until the 1970s, it 19 as alarm clocks became more widespread and affordable. Today, beeping alarm clocks and smartphones that play morning music are surely simpler and more convenient. However, they cannot 20 the personal attention coming from the distinctive tap of a pea shooter.

Whether they wielded rods or pea shooters, knockers-up became 18 throughout the United Kingdom.$r$, $r$["familiar presences","distant memories","vague images","public eyesores"]$r$::jsonb, $r$["familiar presences"]$r$::jsonb, $r$正確答案：(A)familiar presences。$r$, $r${"paperNumber":18,"paper":"113 學測英文","source":"gsat-113","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$172cede63fd8939fc6d8bb8e9931b3114c7df9cb17c6ae379c1155e25bc45b24$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$172cede63fd8939fc6d8bb8e9931b3114c7df9cb17c6ae379c1155e25bc45b24$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
The modern worker rolls out of bed, groans, and turns off an alarm clock before reluctantly getting up for the day’s work. But how did people get to work on time before alarm clocks were widely used?

During the second Industrial Age, people toiled at unusual hours in mines or factories and often had to get up for work early in the morning. They 16 alarm clocks because adjustable alarms had been invented by the mid-19th century. But the new device was still relatively expensive and unreliable. British workers thus relied on a human alarm clock known as a “knocker-up.” 17 sticks or pea shooters, the human alarms would tour the streets, tap on windows, or blast them with dried peas, trying to wake paying customers in time for work.

Whether they wielded rods or pea shooters, knockers-up became 18 throughout the United Kingdom. Every morning, these people, often older in age, were seen in big streets and small alleys, waking up their customers professionally. They usually would not leave people’s houses until they were sure their customers were awake.

While the practice continued in some parts of the country until the 1970s, it 19 as alarm clocks became more widespread and affordable. Today, beeping alarm clocks and smartphones that play morning music are surely simpler and more convenient. However, they cannot 20 the personal attention coming from the distinctive tap of a pea shooter.

While the practice continued in some parts of the country until the 1970s, it 19 as alarm clocks became more widespread and affordable.$r$, $r$["remained","dismissed","revised","declined"]$r$::jsonb, $r$["declined"]$r$::jsonb, $r$正確答案：(D)declined。$r$, $r${"paperNumber":19,"paper":"113 學測英文","source":"gsat-113","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$3c93cf6e34728f19d8a3362b198da4a9a6ad73456d941ae6142788a6b43cb695$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3c93cf6e34728f19d8a3362b198da4a9a6ad73456d941ae6142788a6b43cb695$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
The modern worker rolls out of bed, groans, and turns off an alarm clock before reluctantly getting up for the day’s work. But how did people get to work on time before alarm clocks were widely used?

During the second Industrial Age, people toiled at unusual hours in mines or factories and often had to get up for work early in the morning. They 16 alarm clocks because adjustable alarms had been invented by the mid-19th century. But the new device was still relatively expensive and unreliable. British workers thus relied on a human alarm clock known as a “knocker-up.” 17 sticks or pea shooters, the human alarms would tour the streets, tap on windows, or blast them with dried peas, trying to wake paying customers in time for work.

Whether they wielded rods or pea shooters, knockers-up became 18 throughout the United Kingdom. Every morning, these people, often older in age, were seen in big streets and small alleys, waking up their customers professionally. They usually would not leave people’s houses until they were sure their customers were awake.

While the practice continued in some parts of the country until the 1970s, it 19 as alarm clocks became more widespread and affordable. Today, beeping alarm clocks and smartphones that play morning music are surely simpler and more convenient. However, they cannot 20 the personal attention coming from the distinctive tap of a pea shooter.

However, they cannot 20 the personal attention coming from the distinctive tap of a pea shooter.$r$, $r$["forget","change","match","regret"]$r$::jsonb, $r$["match"]$r$::jsonb, $r$正確答案：(C)match。$r$, $r${"paperNumber":20,"paper":"113 學測英文","source":"gsat-113","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$3c075bdb53e7d968fe1faecd525507de89e44f3601258782fe2bee479c87a8c4$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3c075bdb53e7d968fe1faecd525507de89e44f3601258782fe2bee479c87a8c4$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["departed"]$r$::jsonb, $r$正確答案：(E)departed。$r$, $r${"paperNumber":21,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$52eea68f57f314e8fbc8c7f0c057c9316999f63cf4a1e933da32bb56458883e1$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$52eea68f57f314e8fbc8c7f0c057c9316999f63cf4a1e933da32bb56458883e1$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

People come to speak to those they have lost, to say the words they never got to say on that 22 day.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["fateful"]$r$::jsonb, $r$正確答案：(I)fateful。$r$, $r${"paperNumber":22,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$b0c5432ab629b18b27b5e94ec174d997eb83faf82303961347eb4f85bdb0369d$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b0c5432ab629b18b27b5e94ec174d997eb83faf82303961347eb4f85bdb0369d$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["brought forth"]$r$::jsonb, $r$正確答案：(J)brought forth。$r$, $r${"paperNumber":23,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$0738c2038682f627f6cbe9cc83cc5f5a95814a264520f7e06c72a0d936b9bbd8$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0738c2038682f627f6cbe9cc83cc5f5a95814a264520f7e06c72a0d936b9bbd8$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

Feeling that he needed a private space to help him navigate through the 24 , Sasaki positioned a booth where he could “speak” to the dead relative.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["sorrow"]$r$::jsonb, $r$正確答案：(C)sorrow。$r$, $r${"paperNumber":24,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$6d43b16f4f0106f9d957e75d7464a9e48fab19d8a31a5fb0ac842734d23a4794$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6d43b16f4f0106f9d957e75d7464a9e48fab19d8a31a5fb0ac842734d23a4794$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

The booth he built 25 only an old dial phone with a disconnected phone line.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["housed"]$r$::jsonb, $r$正確答案：(G)housed。$r$, $r${"paperNumber":25,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$bceba08f48f7e88926de9dc22018ecf2c5ac03a2ebdbc21782554ad9fe6e4210$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bceba08f48f7e88926de9dc22018ecf2c5ac03a2ebdbc21782554ad9fe6e4210$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.”$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["passed on"]$r$::jsonb, $r$正確答案：(A)passed on。$r$, $r${"paperNumber":26,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$1a5694c0bc23dc6bf9de6d14d95664b61403f0db0fe94b9eafcfc3d86a4d324a$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a5694c0bc23dc6bf9de6d14d95664b61403f0db0fe94b9eafcfc3d86a4d324a$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["manageable"]$r$::jsonb, $r$正確答案：(H)manageable。$r$, $r${"paperNumber":27,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$b2ab79b01f03cb5e666ce6ec6a6f9359b185a83989b8b442f81ce568e52e8f02$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b2ab79b01f03cb5e666ce6ec6a6f9359b185a83989b8b442f81ce568e52e8f02$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

News about the phone gradually spread, and the booth has become a 28 between the living and the dead.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["bridge"]$r$::jsonb, $r$正確答案：(B)bridge。$r$, $r${"paperNumber":28,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$e613efc726b709c279248a4df2559ec20ab8eae3d299e31d50f39b9ffca7cdc5$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e613efc726b709c279248a4df2559ec20ab8eae3d299e31d50f39b9ffca7cdc5$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["mechanism"]$r$::jsonb, $r$正確答案：(F)mechanism。$r$, $r${"paperNumber":29,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$64d1c3fe11aff857956b5c21ba63c35b7d5dd4f93f5b9ce57080fbdcbf165ec4$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$64d1c3fe11aff857956b5c21ba63c35b7d5dd4f93f5b9ce57080fbdcbf165ec4$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
On a hilltop overlooking the 2011-tsunami hit Otsuchi Town in northeastern Japan, there is a white phone booth standing all alone in the wind. The lonely “wind phone” serves to connect family members to their 21 loved ones who died in the tsunami that claimed 18,000 lives. People come to speak to those they have lost, to say the words they never got to say on that 22 day.

The idea for the wind phone was first 23 by a Japanese garden designer named Itaru Sasaki, who was grieving over the death of his cousin in 2010, before the tsunami. Feeling that he needed a private space to help him navigate through the 24, Sasaki positioned a booth where he could “speak” to the dead relative. The booth he built 25 only an old dial phone with a disconnected phone line. When he stepped into the booth, he could pick up the phone to call his cousin, telling him how he was, and how he missed him. Sasaki stated in an interview: “Because my thoughts couldn’t be 26 through a regular phone line, I wanted them to be carried on the wind.” Hence, the wind phone allows Sasaki to create a one-way conversation with deep, soulful personal meaning, and renders the grieving process more 27 for him.

Sasaki opened his wind phone to the public in 2011, after the devastating tsunami. News about the phone gradually spread, and the booth has become a 28 between the living and the dead. Phones resembling the wind phone have since been built around the world. Some were even set up to allow people to call their loved ones lost in the COVID-19 pandemic.

Grieving is a natural 29 for coping with loss of a loved one, and people grieve in various ways. For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.

For those who speak into the wind phone, 30 is always there: They believe that their messages will—through some unknown way—reach the deceased.$r$, $r$["passed on","bridge","sorrow","hope","departed","mechanism","housed","manageable","fateful","brought forth"]$r$::jsonb, $r$["hope"]$r$::jsonb, $r$正確答案：(D)hope。$r$, $r${"paperNumber":30,"paper":"113 學測英文","source":"gsat-113","group":"21-30","section":"文意選填"}$r$::jsonb, $r$7e343ac89627928291d82ef1cdf3d67cb16575650eb9be4268d05f4c8c6fcd1a$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e343ac89627928291d82ef1cdf3d67cb16575650eb9be4268d05f4c8c6fcd1a$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
While Dr. Weinstein, a surgeon at Dartmouth College, was trying to lift a heavy box, he twisted his back. The pain was agonizing. The surgeon could not sit, and when he lay down he could barely get up. So he decided to go out for a run. He took an aspirin, iced the injured area, and off he went. When he returned, he felt “pretty good.”

31 When people have sprained a muscle or tendon, they are usually advised not to go right back to exercising until the pain goes away. But Dr. Weinstein says that approach is outdated and counterproductive. In fact, when active people consult him, he usually tells them to just keep exercising.

Dr. Weinstein is not alone in his treatment of sports injury, but the specific advice can differ from specialist to specialist. 32 They nevertheless caution that a cutback may be necessary, such as running shorter distances or going more slowly. Others say the patients may need to engage in sports outside of their usual, main sport (that is, to cross-train), at least some of the time. Still others say the safest thing to do is cross-train all the time until the pain is gone. 33 Their consensus, however, is that unless the injury involves something as serious as a broken bone or a ripped muscle, moderate exercise can actually speed healing.

34 Thus, more and more patients are now advised to keep moving despite the pain. The rule of thumb, however, is to see a doctor first and get an accurate diagnosis. If a serious injury is ruled out and the pain is not getting worse after exercising, then the exercise “makes a lot of sense.”

Question 31: choose the sentence that belongs in the blank marked 31, at the beginning of the second paragraph (immediately after “he felt “pretty good.””).$r$, $r$["For example, an injured runner might end up cycling and swimming instead of running.","Over time, researchers have come to realize the importance of exercising when injured.","Many suggest that most patients can continue with the sport they love.","This seems to run counter to the common practice."]$r$::jsonb, $r$["This seems to run counter to the common practice."]$r$::jsonb, $r$正確答案：(D)This seems to run counter to the common practice.。$r$, $r${"paperNumber":31,"paper":"113 學測英文","source":"gsat-113","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$1d4ed5f879edef7215211e9bad5c5b973aa7a5150e2b7cf07734495066075755$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1d4ed5f879edef7215211e9bad5c5b973aa7a5150e2b7cf07734495066075755$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
While Dr. Weinstein, a surgeon at Dartmouth College, was trying to lift a heavy box, he twisted his back. The pain was agonizing. The surgeon could not sit, and when he lay down he could barely get up. So he decided to go out for a run. He took an aspirin, iced the injured area, and off he went. When he returned, he felt “pretty good.”

31 When people have sprained a muscle or tendon, they are usually advised not to go right back to exercising until the pain goes away. But Dr. Weinstein says that approach is outdated and counterproductive. In fact, when active people consult him, he usually tells them to just keep exercising.

Dr. Weinstein is not alone in his treatment of sports injury, but the specific advice can differ from specialist to specialist. 32 They nevertheless caution that a cutback may be necessary, such as running shorter distances or going more slowly. Others say the patients may need to engage in sports outside of their usual, main sport (that is, to cross-train), at least some of the time. Still others say the safest thing to do is cross-train all the time until the pain is gone. 33 Their consensus, however, is that unless the injury involves something as serious as a broken bone or a ripped muscle, moderate exercise can actually speed healing.

34 Thus, more and more patients are now advised to keep moving despite the pain. The rule of thumb, however, is to see a doctor first and get an accurate diagnosis. If a serious injury is ruled out and the pain is not getting worse after exercising, then the exercise “makes a lot of sense.”

Question 32: choose the sentence that belongs in the blank marked 32, in the third paragraph (immediately after “but the specific advice can differ from specialist to specialist.”).$r$, $r$["For example, an injured runner might end up cycling and swimming instead of running.","Over time, researchers have come to realize the importance of exercising when injured.","Many suggest that most patients can continue with the sport they love.","This seems to run counter to the common practice."]$r$::jsonb, $r$["Many suggest that most patients can continue with the sport they love."]$r$::jsonb, $r$正確答案：(C)Many suggest that most patients can continue with the sport they love.。$r$, $r${"paperNumber":32,"paper":"113 學測英文","source":"gsat-113","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$26e38650be378b44fc506448d5b140735deff45956d6d6544686afd1a7686d51$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$26e38650be378b44fc506448d5b140735deff45956d6d6544686afd1a7686d51$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
While Dr. Weinstein, a surgeon at Dartmouth College, was trying to lift a heavy box, he twisted his back. The pain was agonizing. The surgeon could not sit, and when he lay down he could barely get up. So he decided to go out for a run. He took an aspirin, iced the injured area, and off he went. When he returned, he felt “pretty good.”

31 When people have sprained a muscle or tendon, they are usually advised not to go right back to exercising until the pain goes away. But Dr. Weinstein says that approach is outdated and counterproductive. In fact, when active people consult him, he usually tells them to just keep exercising.

Dr. Weinstein is not alone in his treatment of sports injury, but the specific advice can differ from specialist to specialist. 32 They nevertheless caution that a cutback may be necessary, such as running shorter distances or going more slowly. Others say the patients may need to engage in sports outside of their usual, main sport (that is, to cross-train), at least some of the time. Still others say the safest thing to do is cross-train all the time until the pain is gone. 33 Their consensus, however, is that unless the injury involves something as serious as a broken bone or a ripped muscle, moderate exercise can actually speed healing.

34 Thus, more and more patients are now advised to keep moving despite the pain. The rule of thumb, however, is to see a doctor first and get an accurate diagnosis. If a serious injury is ruled out and the pain is not getting worse after exercising, then the exercise “makes a lot of sense.”

Question 33: choose the sentence that belongs in the blank marked 33, in the third paragraph (immediately after “Still others say the safest thing to do is cross-train all the time until the pain is gone.”).$r$, $r$["For example, an injured runner might end up cycling and swimming instead of running.","Over time, researchers have come to realize the importance of exercising when injured.","Many suggest that most patients can continue with the sport they love.","This seems to run counter to the common practice."]$r$::jsonb, $r$["For example, an injured runner might end up cycling and swimming instead of running."]$r$::jsonb, $r$正確答案：(A)For example, an injured runner might end up cycling and swimming instead of running.。$r$, $r${"paperNumber":33,"paper":"113 學測英文","source":"gsat-113","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$1e0724fa21ed9fbd5206962ce06b8716e30bb0fcd3f39d611970ef71d764735b$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1e0724fa21ed9fbd5206962ce06b8716e30bb0fcd3f39d611970ef71d764735b$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$篇章結構$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-34 題】
While Dr. Weinstein, a surgeon at Dartmouth College, was trying to lift a heavy box, he twisted his back. The pain was agonizing. The surgeon could not sit, and when he lay down he could barely get up. So he decided to go out for a run. He took an aspirin, iced the injured area, and off he went. When he returned, he felt “pretty good.”

31 When people have sprained a muscle or tendon, they are usually advised not to go right back to exercising until the pain goes away. But Dr. Weinstein says that approach is outdated and counterproductive. In fact, when active people consult him, he usually tells them to just keep exercising.

Dr. Weinstein is not alone in his treatment of sports injury, but the specific advice can differ from specialist to specialist. 32 They nevertheless caution that a cutback may be necessary, such as running shorter distances or going more slowly. Others say the patients may need to engage in sports outside of their usual, main sport (that is, to cross-train), at least some of the time. Still others say the safest thing to do is cross-train all the time until the pain is gone. 33 Their consensus, however, is that unless the injury involves something as serious as a broken bone or a ripped muscle, moderate exercise can actually speed healing.

34 Thus, more and more patients are now advised to keep moving despite the pain. The rule of thumb, however, is to see a doctor first and get an accurate diagnosis. If a serious injury is ruled out and the pain is not getting worse after exercising, then the exercise “makes a lot of sense.”

Question 34: choose the sentence that belongs in the blank marked 34, at the beginning of the fourth paragraph.$r$, $r$["For example, an injured runner might end up cycling and swimming instead of running.","Over time, researchers have come to realize the importance of exercising when injured.","Many suggest that most patients can continue with the sport they love.","This seems to run counter to the common practice."]$r$::jsonb, $r$["Over time, researchers have come to realize the importance of exercising when injured."]$r$::jsonb, $r$正確答案：(B)Over time, researchers have come to realize the importance of exercising when injured.。$r$, $r${"paperNumber":34,"paper":"113 學測英文","source":"gsat-113","group":"31-34","section":"篇章結構"}$r$::jsonb, $r$4d6edaf30704d7f7b39aa1fb89925d953d49fefab2de533935bcf83780ec1bca$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4d6edaf30704d7f7b39aa1fb89925d953d49fefab2de533935bcf83780ec1bca$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
One fine morning in 1941, Swiss engineer George de Mestral went for a walk in the woods with his dog. Upon their return home, he found a lot of burrs (from plants) stuck to the dog’s fur and his pants. He immediately rushed to his microscope and examined the burrs attached on his pants—feeling a lightbulb moment coming on.

Upon closer examination, de Mestral observed that the burrs, which appeared straight to the naked eye, actually contained many small hooks that clung firmly to the loops in the fabric of his pants. He determined that if he could recreate the same thing, making hooks-and-loops that bind to each other firmly, he could produce a strong fastener with many uses.

De Mestral’s first challenge was finding a fabric for a strong bonding system. He first tried cotton, but it proved too soft and could not withstand repeated openings and closures. After years of research and testing, he learned that synthetics worked best and eventually settled on heat-treated nylon, a strong and durable substance. By 1955, he had completed an improved version of the product, with each square inch of material containing 300 hooks, which made it stay fastened and yet easy enough to pull apart when needed. Named “Velcro,” from the French words velours (velvet) and crochet (hook), the new product received a patent from the Swiss government in 1955. De Mestral thus began mass-producing Velcro, opening plants in Europe and eventually into Canada and the United States.

Initially Velcro did not fare well. As most fashion critics considered it ugly and cheap-looking, the use of Velcro was limited to athletic equipment. In the early 1960s, the product received a huge boost in popularity when NASA began using it in a lot of equipment that went into space along with astronauts. Today, de Mestral’s design is found almost everywhere: clothing and footwear, toys, airline seat cushions, blood pressure cuffs and surgeons’ gowns. Most impressively, the magical fastener was used in the first human artificial heart transplantation to hold together parts of the device.

Which of the following pictures shows de Mestral’s invention?$r$, $r$["[Picture] Metal snap buttons (press studs) on fabric, shown close up, with two loose snap parts.","[Picture] Hands pulling apart two strips of hook-and-loop fastener, with a close-up inset of the hooked surface.","[Picture] Hands holding carabiner clips attached to a coiled cord, with an inset of several lanyard hooks.","[Picture] Hook-and-eye closures on a garment, shown close up, with an inset of the fastened hooks and eyes."]$r$::jsonb, $r$["[Picture] Hands pulling apart two strips of hook-and-loop fastener, with a close-up inset of the hooked surface."]$r$::jsonb, $r$正確答案：(B)[Picture] Hands pulling apart two strips of hook-and-loop fastener, with a close-up inset of the hooked surface.。$r$, $r${"paperNumber":35,"paper":"113 學測英文","source":"gsat-113","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$a0aee0b73ca0e6343a366867fdb0a500b69864b00f2b2072c4da6d2c92d16131$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a0aee0b73ca0e6343a366867fdb0a500b69864b00f2b2072c4da6d2c92d16131$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
One fine morning in 1941, Swiss engineer George de Mestral went for a walk in the woods with his dog. Upon their return home, he found a lot of burrs (from plants) stuck to the dog’s fur and his pants. He immediately rushed to his microscope and examined the burrs attached on his pants—feeling a lightbulb moment coming on.

Upon closer examination, de Mestral observed that the burrs, which appeared straight to the naked eye, actually contained many small hooks that clung firmly to the loops in the fabric of his pants. He determined that if he could recreate the same thing, making hooks-and-loops that bind to each other firmly, he could produce a strong fastener with many uses.

De Mestral’s first challenge was finding a fabric for a strong bonding system. He first tried cotton, but it proved too soft and could not withstand repeated openings and closures. After years of research and testing, he learned that synthetics worked best and eventually settled on heat-treated nylon, a strong and durable substance. By 1955, he had completed an improved version of the product, with each square inch of material containing 300 hooks, which made it stay fastened and yet easy enough to pull apart when needed. Named “Velcro,” from the French words velours (velvet) and crochet (hook), the new product received a patent from the Swiss government in 1955. De Mestral thus began mass-producing Velcro, opening plants in Europe and eventually into Canada and the United States.

Initially Velcro did not fare well. As most fashion critics considered it ugly and cheap-looking, the use of Velcro was limited to athletic equipment. In the early 1960s, the product received a huge boost in popularity when NASA began using it in a lot of equipment that went into space along with astronauts. Today, de Mestral’s design is found almost everywhere: clothing and footwear, toys, airline seat cushions, blood pressure cuffs and surgeons’ gowns. Most impressively, the magical fastener was used in the first human artificial heart transplantation to hold together parts of the device.

What does the author mean by “a lightbulb moment” in the first paragraph?$r$, $r$["A blessing in disguise.","A happy ending.","An unpredictable future.","A sudden inspiration."]$r$::jsonb, $r$["A sudden inspiration."]$r$::jsonb, $r$正確答案：(D)A sudden inspiration.。$r$, $r${"paperNumber":36,"paper":"113 學測英文","source":"gsat-113","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$e428316f770e28a7adf4a6c087ebebb6091c9ddb0126278b29b08a35158ce1d0$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e428316f770e28a7adf4a6c087ebebb6091c9ddb0126278b29b08a35158ce1d0$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
One fine morning in 1941, Swiss engineer George de Mestral went for a walk in the woods with his dog. Upon their return home, he found a lot of burrs (from plants) stuck to the dog’s fur and his pants. He immediately rushed to his microscope and examined the burrs attached on his pants—feeling a lightbulb moment coming on.

Upon closer examination, de Mestral observed that the burrs, which appeared straight to the naked eye, actually contained many small hooks that clung firmly to the loops in the fabric of his pants. He determined that if he could recreate the same thing, making hooks-and-loops that bind to each other firmly, he could produce a strong fastener with many uses.

De Mestral’s first challenge was finding a fabric for a strong bonding system. He first tried cotton, but it proved too soft and could not withstand repeated openings and closures. After years of research and testing, he learned that synthetics worked best and eventually settled on heat-treated nylon, a strong and durable substance. By 1955, he had completed an improved version of the product, with each square inch of material containing 300 hooks, which made it stay fastened and yet easy enough to pull apart when needed. Named “Velcro,” from the French words velours (velvet) and crochet (hook), the new product received a patent from the Swiss government in 1955. De Mestral thus began mass-producing Velcro, opening plants in Europe and eventually into Canada and the United States.

Initially Velcro did not fare well. As most fashion critics considered it ugly and cheap-looking, the use of Velcro was limited to athletic equipment. In the early 1960s, the product received a huge boost in popularity when NASA began using it in a lot of equipment that went into space along with astronauts. Today, de Mestral’s design is found almost everywhere: clothing and footwear, toys, airline seat cushions, blood pressure cuffs and surgeons’ gowns. Most impressively, the magical fastener was used in the first human artificial heart transplantation to hold together parts of the device.

Which of the following statements about Velcro is true?$r$, $r$["It has been a market favorite since its first appearance.","Cotton was not durable enough to be used as its materials.","It was given a French name because it was first produced in France.","The design was intended to look as shiny and smooth as velvet."]$r$::jsonb, $r$["Cotton was not durable enough to be used as its materials."]$r$::jsonb, $r$正確答案：(B)Cotton was not durable enough to be used as its materials.。$r$, $r${"paperNumber":37,"paper":"113 學測英文","source":"gsat-113","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$a39be03c2b804a81199d8d1c7c65f6612aad74669482598111adf126b3773ee2$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a39be03c2b804a81199d8d1c7c65f6612aad74669482598111adf126b3773ee2$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
One fine morning in 1941, Swiss engineer George de Mestral went for a walk in the woods with his dog. Upon their return home, he found a lot of burrs (from plants) stuck to the dog’s fur and his pants. He immediately rushed to his microscope and examined the burrs attached on his pants—feeling a lightbulb moment coming on.

Upon closer examination, de Mestral observed that the burrs, which appeared straight to the naked eye, actually contained many small hooks that clung firmly to the loops in the fabric of his pants. He determined that if he could recreate the same thing, making hooks-and-loops that bind to each other firmly, he could produce a strong fastener with many uses.

De Mestral’s first challenge was finding a fabric for a strong bonding system. He first tried cotton, but it proved too soft and could not withstand repeated openings and closures. After years of research and testing, he learned that synthetics worked best and eventually settled on heat-treated nylon, a strong and durable substance. By 1955, he had completed an improved version of the product, with each square inch of material containing 300 hooks, which made it stay fastened and yet easy enough to pull apart when needed. Named “Velcro,” from the French words velours (velvet) and crochet (hook), the new product received a patent from the Swiss government in 1955. De Mestral thus began mass-producing Velcro, opening plants in Europe and eventually into Canada and the United States.

Initially Velcro did not fare well. As most fashion critics considered it ugly and cheap-looking, the use of Velcro was limited to athletic equipment. In the early 1960s, the product received a huge boost in popularity when NASA began using it in a lot of equipment that went into space along with astronauts. Today, de Mestral’s design is found almost everywhere: clothing and footwear, toys, airline seat cushions, blood pressure cuffs and surgeons’ gowns. Most impressively, the magical fastener was used in the first human artificial heart transplantation to hold together parts of the device.

Which of the following fields is NOT mentioned for Velcro uses in the passage?$r$, $r$["Civil engineering.","Aerospace industry.","Medical technology.","Sports and recreation."]$r$::jsonb, $r$["Civil engineering."]$r$::jsonb, $r$正確答案：(A)Civil engineering.。$r$, $r${"paperNumber":38,"paper":"113 學測英文","source":"gsat-113","group":"35-38","section":"閱讀測驗"}$r$::jsonb, $r$274f22c868429d9c550c0590cae350578a50ccace3d72f7f59f496d043341470$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$274f22c868429d9c550c0590cae350578a50ccace3d72f7f59f496d043341470$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Thomas Moran, a famous painter in the 19th century, played an important role in the establishment of American national parks. His vivid paintings brought the splendor of the extraordinary landscapes before the eyes of American people, thus setting the stage for the regions to be widely recognized and officially established as national parks.

Moran came to the United States at age 7 with his family and settled in Philadelphia. They came from northwest England, the blackened heart of the Industrial Revolution: Its main street was “a dark, unattractive hole” and the river running through it was a string of dirty water. That was all the nature that Moran knew. Moran began painting by age 15, inspired by the landscape paintings of the British master J.M.W. Turner. There was plenty of landscape for him to paint in America, much different from his hometown. Showing great talent in painting, Moran was soon hired as an illustrator at Scribner’s Monthly, and later appointed chief illustrator by age 34. In 1871, he was appointed to illustrate The Wonders of Yellowstone, a story by Nathaniel P. Langford, who had participated in an expedition to Yellowstone. Captivated by the utterly fantastic sights Langford described, Moran became eager to see this odd territory for himself.

In 1871 Moran joined the first US government survey of the Yellowstone region with photographer William Henry Jackson. For two weeks he filled his sketchbook with the landscape’s most stunning sights. Moran’s watercolors—the first color renderings of the area—as well as Jackson’s photos and the survey results were presented to the Congress. His powerful images of Yellowstone fired the imagination of Congress members. In March 1872, lawmakers officially made Yellowstone a national park, the world’s first.

Before Moran arrived, Yellowstone in the popular imagination was a harsh, wild place with hot water and steam coming out of hellish holes in the ground. Since the painter’s work appeared, Yellowstone National Park has come to be known as a picturesque wonderland. By the time Moran died, he had painted a dozen other areas that would become national parks or monuments.

What can we learn from the passage?$r$, $r$["How national parks around the world were established.","How Yellowstone’s natural features were formed.","Why Moran’s family moved to the United States.","Why Moran started painting Yellowstone."]$r$::jsonb, $r$["Why Moran started painting Yellowstone."]$r$::jsonb, $r$正確答案：(D)Why Moran started painting Yellowstone.。$r$, $r${"paperNumber":39,"paper":"113 學測英文","source":"gsat-113","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$a3a28230bccfd463a9420896e43676cd6f28d02ac7a71e489b197cc3aafb7ba4$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a3a28230bccfd463a9420896e43676cd6f28d02ac7a71e489b197cc3aafb7ba4$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Thomas Moran, a famous painter in the 19th century, played an important role in the establishment of American national parks. His vivid paintings brought the splendor of the extraordinary landscapes before the eyes of American people, thus setting the stage for the regions to be widely recognized and officially established as national parks.

Moran came to the United States at age 7 with his family and settled in Philadelphia. They came from northwest England, the blackened heart of the Industrial Revolution: Its main street was “a dark, unattractive hole” and the river running through it was a string of dirty water. That was all the nature that Moran knew. Moran began painting by age 15, inspired by the landscape paintings of the British master J.M.W. Turner. There was plenty of landscape for him to paint in America, much different from his hometown. Showing great talent in painting, Moran was soon hired as an illustrator at Scribner’s Monthly, and later appointed chief illustrator by age 34. In 1871, he was appointed to illustrate The Wonders of Yellowstone, a story by Nathaniel P. Langford, who had participated in an expedition to Yellowstone. Captivated by the utterly fantastic sights Langford described, Moran became eager to see this odd territory for himself.

In 1871 Moran joined the first US government survey of the Yellowstone region with photographer William Henry Jackson. For two weeks he filled his sketchbook with the landscape’s most stunning sights. Moran’s watercolors—the first color renderings of the area—as well as Jackson’s photos and the survey results were presented to the Congress. His powerful images of Yellowstone fired the imagination of Congress members. In March 1872, lawmakers officially made Yellowstone a national park, the world’s first.

Before Moran arrived, Yellowstone in the popular imagination was a harsh, wild place with hot water and steam coming out of hellish holes in the ground. Since the painter’s work appeared, Yellowstone National Park has come to be known as a picturesque wonderland. By the time Moran died, he had painted a dozen other areas that would become national parks or monuments.

Why does the author use “the blackened heart” in paragraph 2 to describe Moran’s hometown?$r$, $r$["The place was severely polluted.","The town was filled with darkened holes.","There were many evil-hearted industry owners.","The laborers mostly wore dark and dirty uniforms."]$r$::jsonb, $r$["The place was severely polluted."]$r$::jsonb, $r$正確答案：(A)The place was severely polluted.。$r$, $r${"paperNumber":40,"paper":"113 學測英文","source":"gsat-113","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$20803e390cdb89779335c9aaa19e184806e1c8bbf25bf0adecf0700bc01dc3fc$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$20803e390cdb89779335c9aaa19e184806e1c8bbf25bf0adecf0700bc01dc3fc$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Thomas Moran, a famous painter in the 19th century, played an important role in the establishment of American national parks. His vivid paintings brought the splendor of the extraordinary landscapes before the eyes of American people, thus setting the stage for the regions to be widely recognized and officially established as national parks.

Moran came to the United States at age 7 with his family and settled in Philadelphia. They came from northwest England, the blackened heart of the Industrial Revolution: Its main street was “a dark, unattractive hole” and the river running through it was a string of dirty water. That was all the nature that Moran knew. Moran began painting by age 15, inspired by the landscape paintings of the British master J.M.W. Turner. There was plenty of landscape for him to paint in America, much different from his hometown. Showing great talent in painting, Moran was soon hired as an illustrator at Scribner’s Monthly, and later appointed chief illustrator by age 34. In 1871, he was appointed to illustrate The Wonders of Yellowstone, a story by Nathaniel P. Langford, who had participated in an expedition to Yellowstone. Captivated by the utterly fantastic sights Langford described, Moran became eager to see this odd territory for himself.

In 1871 Moran joined the first US government survey of the Yellowstone region with photographer William Henry Jackson. For two weeks he filled his sketchbook with the landscape’s most stunning sights. Moran’s watercolors—the first color renderings of the area—as well as Jackson’s photos and the survey results were presented to the Congress. His powerful images of Yellowstone fired the imagination of Congress members. In March 1872, lawmakers officially made Yellowstone a national park, the world’s first.

Before Moran arrived, Yellowstone in the popular imagination was a harsh, wild place with hot water and steam coming out of hellish holes in the ground. Since the painter’s work appeared, Yellowstone National Park has come to be known as a picturesque wonderland. By the time Moran died, he had painted a dozen other areas that would become national parks or monuments.

Which of the following statements is true about the Yellowstone National Park?$r$, $r$["Its establishment was proposed by Langford.","Americans knew little about its beauty before the 1870s.","The government project was started due to its rich natural resources.","It was the only national park established because of Moran’s works."]$r$::jsonb, $r$["Americans knew little about its beauty before the 1870s."]$r$::jsonb, $r$正確答案：(B)Americans knew little about its beauty before the 1870s.。$r$, $r${"paperNumber":41,"paper":"113 學測英文","source":"gsat-113","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$9a909ede61a9289b4f606676a0f744974cfc3779dbd277da4456fcd7fd0cb66a$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9a909ede61a9289b4f606676a0f744974cfc3779dbd277da4456fcd7fd0cb66a$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Thomas Moran, a famous painter in the 19th century, played an important role in the establishment of American national parks. His vivid paintings brought the splendor of the extraordinary landscapes before the eyes of American people, thus setting the stage for the regions to be widely recognized and officially established as national parks.

Moran came to the United States at age 7 with his family and settled in Philadelphia. They came from northwest England, the blackened heart of the Industrial Revolution: Its main street was “a dark, unattractive hole” and the river running through it was a string of dirty water. That was all the nature that Moran knew. Moran began painting by age 15, inspired by the landscape paintings of the British master J.M.W. Turner. There was plenty of landscape for him to paint in America, much different from his hometown. Showing great talent in painting, Moran was soon hired as an illustrator at Scribner’s Monthly, and later appointed chief illustrator by age 34. In 1871, he was appointed to illustrate The Wonders of Yellowstone, a story by Nathaniel P. Langford, who had participated in an expedition to Yellowstone. Captivated by the utterly fantastic sights Langford described, Moran became eager to see this odd territory for himself.

In 1871 Moran joined the first US government survey of the Yellowstone region with photographer William Henry Jackson. For two weeks he filled his sketchbook with the landscape’s most stunning sights. Moran’s watercolors—the first color renderings of the area—as well as Jackson’s photos and the survey results were presented to the Congress. His powerful images of Yellowstone fired the imagination of Congress members. In March 1872, lawmakers officially made Yellowstone a national park, the world’s first.

Before Moran arrived, Yellowstone in the popular imagination was a harsh, wild place with hot water and steam coming out of hellish holes in the ground. Since the painter’s work appeared, Yellowstone National Park has come to be known as a picturesque wonderland. By the time Moran died, he had painted a dozen other areas that would become national parks or monuments.

What can be inferred from the passage?$r$, $r$["Scribner’s Monthly was a magazine promoting national parks.","Moran had visited Yellowstone before he started painting its landscapes.","Color photos were not common when Moran started painting Yellowstone.","Watercolor was the most popular form of landscape painting in the 19th century."]$r$::jsonb, $r$["Color photos were not common when Moran started painting Yellowstone."]$r$::jsonb, $r$正確答案：(C)Color photos were not common when Moran started painting Yellowstone.。$r$, $r${"paperNumber":42,"paper":"113 學測英文","source":"gsat-113","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$8c86a4669eff3b8506985afd1ed462e4351f1fc1a8fc7b3aaac9c7dc98b415ed$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c86a4669eff3b8506985afd1ed462e4351f1fc1a8fc7b3aaac9c7dc98b415ed$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
In 2020, Petur Oddsson, a power station worker in Iceland, was struck by a 60,000-volt current. The electrical shock burned almost half of his body and melted layers of his skin off. Such deep and extensive burns can be fatal. But Oddsson’s life was saved by a creative invention: transplanting codfish skins onto human bodies.

A triumph for medical technology, Oddsson’s fish skin transplantation was actually part of the astonishing achievement of “100% Fish,” an ambitious task in promoting environmental efficiency. The Icelandic project, from which this pioneering procedure emerged, strives for making a fundamental change in the marine industry. It aims to encourage full utilization of each fish caught, and to strengthen innovation in seafood products.

Reducing waste of fish catch has become a serious issue today, when many countries are faced with food crises. According to a 2003 study, about 60% of a codfish caught in Iceland was lost or wasted during the production process for human consumption. Under the guidance of 100% Fish, however, Icelanders are now using almost 95% of a cod. Cod skin, for example, is made into calcium supplement and energy drinks, and even as material for skin transplantation as in Oddsson’s case. Dried fish heads and spines are exported to West Africa, where they are used as the base of a protein-rich soup. Other groundbreaking products, including Omega-3 capsules, cold virus pretreatment sprays, and dog snacks are made from what was once cod catch detritus.

The Icelandic success is accomplished largely through cooperative efforts across various industries. 100% Fish takes the initiative to show seafood companies the importance of collaboration, and facilitate valuable connections between fishing companies and other participants of the project, including academia, start-ups, and research and development teams. By sharing knowledge and information, the different sectors are able to come up with improved processing and handling, through which creation of various innovative products was made possible. The project not only helps Icelanders to get 30% more value from each cod than most developed countries, but also provides an effective model to promote resource efficiency worldwide.

What is the primary goal of 100% Fish?$r$, $r$["To advance ocean technology.","To reduce food crises worldwide.","To enhance cross-industry cooperation.","To make the most of marine resources."]$r$::jsonb, $r$["To make the most of marine resources."]$r$::jsonb, $r$正確答案：(D)To make the most of marine resources.。$r$, $r${"paperNumber":43,"paper":"113 學測英文","source":"gsat-113","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$c4f830b4e75069513de1ed9668df997b10c1e9fcceb887e11a4d58f37f97feb9$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c4f830b4e75069513de1ed9668df997b10c1e9fcceb887e11a4d58f37f97feb9$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
In 2020, Petur Oddsson, a power station worker in Iceland, was struck by a 60,000-volt current. The electrical shock burned almost half of his body and melted layers of his skin off. Such deep and extensive burns can be fatal. But Oddsson’s life was saved by a creative invention: transplanting codfish skins onto human bodies.

A triumph for medical technology, Oddsson’s fish skin transplantation was actually part of the astonishing achievement of “100% Fish,” an ambitious task in promoting environmental efficiency. The Icelandic project, from which this pioneering procedure emerged, strives for making a fundamental change in the marine industry. It aims to encourage full utilization of each fish caught, and to strengthen innovation in seafood products.

Reducing waste of fish catch has become a serious issue today, when many countries are faced with food crises. According to a 2003 study, about 60% of a codfish caught in Iceland was lost or wasted during the production process for human consumption. Under the guidance of 100% Fish, however, Icelanders are now using almost 95% of a cod. Cod skin, for example, is made into calcium supplement and energy drinks, and even as material for skin transplantation as in Oddsson’s case. Dried fish heads and spines are exported to West Africa, where they are used as the base of a protein-rich soup. Other groundbreaking products, including Omega-3 capsules, cold virus pretreatment sprays, and dog snacks are made from what was once cod catch detritus.

The Icelandic success is accomplished largely through cooperative efforts across various industries. 100% Fish takes the initiative to show seafood companies the importance of collaboration, and facilitate valuable connections between fishing companies and other participants of the project, including academia, start-ups, and research and development teams. By sharing knowledge and information, the different sectors are able to come up with improved processing and handling, through which creation of various innovative products was made possible. The project not only helps Icelanders to get 30% more value from each cod than most developed countries, but also provides an effective model to promote resource efficiency worldwide.

What does “this pioneering procedure” in the second paragraph refer to?$r$, $r$["100% Fish’s mission.","Oddsson’s skin transplant.","A fundamental change in seafood business.","A new approach to protect the environment."]$r$::jsonb, $r$["Oddsson’s skin transplant."]$r$::jsonb, $r$正確答案：(B)Oddsson’s skin transplant.。$r$, $r${"paperNumber":44,"paper":"113 學測英文","source":"gsat-113","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$3782226226561104b878a7d176f0ca82199b860d78934e5b1851cde8285add53$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3782226226561104b878a7d176f0ca82199b860d78934e5b1851cde8285add53$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
In 2020, Petur Oddsson, a power station worker in Iceland, was struck by a 60,000-volt current. The electrical shock burned almost half of his body and melted layers of his skin off. Such deep and extensive burns can be fatal. But Oddsson’s life was saved by a creative invention: transplanting codfish skins onto human bodies.

A triumph for medical technology, Oddsson’s fish skin transplantation was actually part of the astonishing achievement of “100% Fish,” an ambitious task in promoting environmental efficiency. The Icelandic project, from which this pioneering procedure emerged, strives for making a fundamental change in the marine industry. It aims to encourage full utilization of each fish caught, and to strengthen innovation in seafood products.

Reducing waste of fish catch has become a serious issue today, when many countries are faced with food crises. According to a 2003 study, about 60% of a codfish caught in Iceland was lost or wasted during the production process for human consumption. Under the guidance of 100% Fish, however, Icelanders are now using almost 95% of a cod. Cod skin, for example, is made into calcium supplement and energy drinks, and even as material for skin transplantation as in Oddsson’s case. Dried fish heads and spines are exported to West Africa, where they are used as the base of a protein-rich soup. Other groundbreaking products, including Omega-3 capsules, cold virus pretreatment sprays, and dog snacks are made from what was once cod catch detritus.

The Icelandic success is accomplished largely through cooperative efforts across various industries. 100% Fish takes the initiative to show seafood companies the importance of collaboration, and facilitate valuable connections between fishing companies and other participants of the project, including academia, start-ups, and research and development teams. By sharing knowledge and information, the different sectors are able to come up with improved processing and handling, through which creation of various innovative products was made possible. The project not only helps Icelanders to get 30% more value from each cod than most developed countries, but also provides an effective model to promote resource efficiency worldwide.

Which of the following is true according to the passage?$r$, $r$["Iceland has increased their fish catch by 30% in the last 20 years.","Petur Oddsson was an important member of the Icelandic project.","Cross-field collaboration has proved to be very fruitful for 100% Fish.","100% Fish is a big international enterprise marketing seafood products."]$r$::jsonb, $r$["Cross-field collaboration has proved to be very fruitful for 100% Fish."]$r$::jsonb, $r$正確答案：(C)Cross-field collaboration has proved to be very fruitful for 100% Fish.。$r$, $r${"paperNumber":45,"paper":"113 學測英文","source":"gsat-113","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$6f2f3a51d390d03a1eced05fc337b44c95ec51bdfb5cb86b9f522b7ea1138f24$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6f2f3a51d390d03a1eced05fc337b44c95ec51bdfb5cb86b9f522b7ea1138f24$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
In 2020, Petur Oddsson, a power station worker in Iceland, was struck by a 60,000-volt current. The electrical shock burned almost half of his body and melted layers of his skin off. Such deep and extensive burns can be fatal. But Oddsson’s life was saved by a creative invention: transplanting codfish skins onto human bodies.

A triumph for medical technology, Oddsson’s fish skin transplantation was actually part of the astonishing achievement of “100% Fish,” an ambitious task in promoting environmental efficiency. The Icelandic project, from which this pioneering procedure emerged, strives for making a fundamental change in the marine industry. It aims to encourage full utilization of each fish caught, and to strengthen innovation in seafood products.

Reducing waste of fish catch has become a serious issue today, when many countries are faced with food crises. According to a 2003 study, about 60% of a codfish caught in Iceland was lost or wasted during the production process for human consumption. Under the guidance of 100% Fish, however, Icelanders are now using almost 95% of a cod. Cod skin, for example, is made into calcium supplement and energy drinks, and even as material for skin transplantation as in Oddsson’s case. Dried fish heads and spines are exported to West Africa, where they are used as the base of a protein-rich soup. Other groundbreaking products, including Omega-3 capsules, cold virus pretreatment sprays, and dog snacks are made from what was once cod catch detritus.

The Icelandic success is accomplished largely through cooperative efforts across various industries. 100% Fish takes the initiative to show seafood companies the importance of collaboration, and facilitate valuable connections between fishing companies and other participants of the project, including academia, start-ups, and research and development teams. By sharing knowledge and information, the different sectors are able to come up with improved processing and handling, through which creation of various innovative products was made possible. The project not only helps Icelanders to get 30% more value from each cod than most developed countries, but also provides an effective model to promote resource efficiency worldwide.

Here is a sentence: “Almost nothing of a fish is left for the trash bin.” Which paragraph is most suitable to have it as the final sentence?$r$, $r$["Paragraph 1.","Paragraph 2.","Paragraph 3.","Paragraph 4."]$r$::jsonb, $r$["Paragraph 3."]$r$::jsonb, $r$正確答案：(C)Paragraph 3.。$r$, $r${"paperNumber":46,"paper":"113 學測英文","source":"gsat-113","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$9b917c7817c2bb44311e3f74a0df2eb98ca8885ce3da547e686d5ec7a983f897$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b917c7817c2bb44311e3f74a0df2eb98ca8885ce3da547e686d5ec7a983f897$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Many animals are known to live and move in groups to secure food and avoid predators. Over the years, people have been curious about the way they deal with disturbances arising from the environment, and the operations underlying their responses as a group. Studies on jackdaws and turtle ants may provide some insights into the issue.

Jackdaws are birds in the crow family often found in the English countryside. They are highly social birds and often travel in large flocks. Normally, the birds enjoy a smooth flight together as a group when “commuting” between two locations, such as from their nesting site to their feeding ground. However, if a predator (such as a fox) is present, the pattern of their flight will change immediately. Instead of paying attention to all the other members and following the group pattern, they now focus only on the birds within a fixed distance from them, based on information coming from other members. By doing so, the flock members are able to keep a safe distance between themselves, and thus avoid crashing into each other while they flee from the predator.

Turtle ants often live in the cavities of dead branches in American forests. They have evolved search strategies to link their food source to their nests. They travel entirely along tree branches and vines, laying down trails of pheromone (a chemical substance) behind them so that other ants can follow. The trails connect the ants’ colonies and sources of food, forming a sort of communication network. However, since these trails can easily be broken by wind or rain, the ants have to find new paths to get around the broken points and reestablish the network. Often they have to work together to explore alternative routes many times before they finally settle on the most efficient one. By working collectively, the ants are able to improve the efficiency of their network and adapt to their ever-changing environment.

Studies show that animals like jackdaws and turtle ants are able to use ＿＿＿＿ intelligence in both solving problems and 48 to new challenging environment.$r$, $r$[]$r$::jsonb, $r$["group","collective"]$r$::jsonb, $r$滿分參考答案：group / collective。$r$, $r${"paperNumber":47,"paper":"113 學測英文","source":"gsat-113","group":"47-50","section":"混合題","blanks":[{"hint":"47","points":2,"answers":["group","collective"]}]}$r$::jsonb, $r$9decf2c410d849d030c4fc5245a5005c1227c25efc14bf804e84b2e16d18e7ee$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9decf2c410d849d030c4fc5245a5005c1227c25efc14bf804e84b2e16d18e7ee$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Many animals are known to live and move in groups to secure food and avoid predators. Over the years, people have been curious about the way they deal with disturbances arising from the environment, and the operations underlying their responses as a group. Studies on jackdaws and turtle ants may provide some insights into the issue.

Jackdaws are birds in the crow family often found in the English countryside. They are highly social birds and often travel in large flocks. Normally, the birds enjoy a smooth flight together as a group when “commuting” between two locations, such as from their nesting site to their feeding ground. However, if a predator (such as a fox) is present, the pattern of their flight will change immediately. Instead of paying attention to all the other members and following the group pattern, they now focus only on the birds within a fixed distance from them, based on information coming from other members. By doing so, the flock members are able to keep a safe distance between themselves, and thus avoid crashing into each other while they flee from the predator.

Turtle ants often live in the cavities of dead branches in American forests. They have evolved search strategies to link their food source to their nests. They travel entirely along tree branches and vines, laying down trails of pheromone (a chemical substance) behind them so that other ants can follow. The trails connect the ants’ colonies and sources of food, forming a sort of communication network. However, since these trails can easily be broken by wind or rain, the ants have to find new paths to get around the broken points and reestablish the network. Often they have to work together to explore alternative routes many times before they finally settle on the most efficient one. By working collectively, the ants are able to improve the efficiency of their network and adapt to their ever-changing environment.

Studies show that animals like jackdaws and turtle ants are able to use 47 intelligence in both solving problems and ＿＿＿＿ to new challenging environment.$r$, $r$[]$r$::jsonb, $r$["adapting"]$r$::jsonb, $r$滿分參考答案：adapting。$r$, $r${"paperNumber":48,"paper":"113 學測英文","source":"gsat-113","group":"47-50","section":"混合題","blanks":[{"hint":"48","points":2,"answers":["adapting"]}]}$r$::jsonb, $r$c1b924e13f3afd87a507496281ebb92c2b138b974b81391dff344bdd44dc87a8$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c1b924e13f3afd87a507496281ebb92c2b138b974b81391dff344bdd44dc87a8$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 47-50 題】
Many animals are known to live and move in groups to secure food and avoid predators. Over the years, people have been curious about the way they deal with disturbances arising from the environment, and the operations underlying their responses as a group. Studies on jackdaws and turtle ants may provide some insights into the issue.

Jackdaws are birds in the crow family often found in the English countryside. They are highly social birds and often travel in large flocks. Normally, the birds enjoy a smooth flight together as a group when “commuting” between two locations, such as from their nesting site to their feeding ground. However, if a predator (such as a fox) is present, the pattern of their flight will change immediately. Instead of paying attention to all the other members and following the group pattern, they now focus only on the birds within a fixed distance from them, based on information coming from other members. By doing so, the flock members are able to keep a safe distance between themselves, and thus avoid crashing into each other while they flee from the predator.

Turtle ants often live in the cavities of dead branches in American forests. They have evolved search strategies to link their food source to their nests. They travel entirely along tree branches and vines, laying down trails of pheromone (a chemical substance) behind them so that other ants can follow. The trails connect the ants’ colonies and sources of food, forming a sort of communication network. However, since these trails can easily be broken by wind or rain, the ants have to find new paths to get around the broken points and reestablish the network. Often they have to work together to explore alternative routes many times before they finally settle on the most efficient one. By working collectively, the ants are able to improve the efficiency of their network and adapt to their ever-changing environment.

From (A) to (F) below, choose the ONES that are true for both jackdaws and turtle ants.$r$, $r$["They have special strategies to locate food sources.","They have complex interactions led by a leader.","They share information with their group members.","They establish rules to stay away from enemies.","They change their nesting sites from time to time.","They show behavior governed by a unique system of communication."]$r$::jsonb, $r$["They share information with their group members.","They show behavior governed by a unique system of communication."]$r$::jsonb, $r$正確答案：(C)They share information with their group members.、(F)They show behavior governed by a unique system of communication.。$r$, $r${"paperNumber":49,"paper":"113 學測英文","source":"gsat-113","group":"47-50","section":"混合題","pickCount":2}$r$::jsonb, $r$e8ddb97fff64bdc1d14eab34c64f5bf18a5cdabf5731d6714de91dfa12c48b76$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8ddb97fff64bdc1d14eab34c64f5bf18a5cdabf5731d6714de91dfa12c48b76$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Many animals are known to live and move in groups to secure food and avoid predators. Over the years, people have been curious about the way they deal with disturbances arising from the environment, and the operations underlying their responses as a group. Studies on jackdaws and turtle ants may provide some insights into the issue.

Jackdaws are birds in the crow family often found in the English countryside. They are highly social birds and often travel in large flocks. Normally, the birds enjoy a smooth flight together as a group when “commuting” between two locations, such as from their nesting site to their feeding ground. However, if a predator (such as a fox) is present, the pattern of their flight will change immediately. Instead of paying attention to all the other members and following the group pattern, they now focus only on the birds within a fixed distance from them, based on information coming from other members. By doing so, the flock members are able to keep a safe distance between themselves, and thus avoid crashing into each other while they flee from the predator.

Turtle ants often live in the cavities of dead branches in American forests. They have evolved search strategies to link their food source to their nests. They travel entirely along tree branches and vines, laying down trails of pheromone (a chemical substance) behind them so that other ants can follow. The trails connect the ants’ colonies and sources of food, forming a sort of communication network. However, since these trails can easily be broken by wind or rain, the ants have to find new paths to get around the broken points and reestablish the network. Often they have to work together to explore alternative routes many times before they finally settle on the most efficient one. By working collectively, the ants are able to improve the efficiency of their network and adapt to their ever-changing environment.

What is the “disturbance” for jackdaws mentioned in the passage?

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["a predator","a fox"]$r$::jsonb, $r$滿分參考答案：a predator / a fox。$r$, $r${"paperNumber":50,"paper":"113 學測英文","source":"gsat-113","group":"47-50","section":"混合題","blanks":[{"hint":"50","points":2,"answers":["a predator","a fox"]}]}$r$::jsonb, $r$42e89a0aeaddf931a58b6e7e663e09e57c12e53388a0e777152de5a8ce0b1c13$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$42e89a0aeaddf931a58b6e7e663e09e57c12e53388a0e777152de5a8ce0b1c13$r$);

-- Q51 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
每逢選舉季節，總會看到政治人物造訪各地著名廟宇。$r$, $r$[]$r$::jsonb, $r$["Every election season, politicians can be seen visiting famous temples in different places."]$r$::jsonb, $r$Every election season, politicians can be seen visiting famous temples in different places.$r$, $r${"paperNumber":51,"paper":"113 學測英文","source":"gsat-113","group":"中譯英","section":"中譯英","referenceAnswer":"Every election season, politicians can be seen visiting famous temples in different places.","maxPoints":4,"alternates":["During election season, politicians can be seen visiting famous temples in different places.","Every election season, politicians will be seen making visits to famous temples in different areas.","During election season, politicians will be seen making a visit to famous temples in different places."]}$r$::jsonb, $r$15ca42c2da718043df688b421cb6b438a5dd0092e524453d8576ba6e8fa63ce4$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$15ca42c2da718043df688b421cb6b438a5dd0092e524453d8576ba6e8fa63ce4$r$);

-- Q52 (中譯英）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
除了祈求好的選舉結果，他們也希望展現對在地文化與習俗的尊重。$r$, $r$[]$r$::jsonb, $r$["Besides praying for good election results, they also hope to show respect to local culture and customs."]$r$::jsonb, $r$Besides praying for good election results, they also hope to show respect to local culture and customs.$r$, $r${"paperNumber":52,"paper":"113 學測英文","source":"gsat-113","group":"中譯英","section":"中譯英","referenceAnswer":"Besides praying for good election results, they also hope to show respect to local culture and customs.","maxPoints":4,"alternates":["Aside from praying for good election results, they also hope to show respect to local culture and customs.","Apart from praying for good voting results, they also hope to show respect to local culture and customs.","In addition to praying for good election results, they also hope to show respect to local culture and customs."]}$r$::jsonb, $r$87adde63bd7b365d87eb6be5448af703183971a8ed09b52acc5d9a17478a867c$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$87adde63bd7b365d87eb6be5448af703183971a8ed09b52acc5d9a17478a867c$r$);

-- Q53 (英文作文）
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 學測英文$r$, $r$英文$r$, $r$學測英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少120個單詞（words）。

提示：這個世代的青少年除了有課業壓力外，生活上也常面對一些困擾與挑戰。下列三張圖分別呈現青少年經常遭遇的三種問題，如果你有一個機器人小幫手可以幫你解決其中一個問題，你會選擇哪一個？請寫一篇英文作文，文分兩段，第一段說明你最想解決哪一個問題，並解釋原因。第二段說明你希望這個機器人小幫手具備什麼特質或能力、可以如何和你分工合作來解決此問題。

1. First Heartbreak
2. Caring What Others Think
3. Mood Swings$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"113 學測英文","source":"gsat-113","group":"英文作文","section":"英文作文","maxPoints":20,"rubric":"Scored holistically out of 20 on content, organization, grammar and sentence structure, and vocabulary and spelling: 特優 (excellent) 19–20, 優 (good) 15–18, 可 (fair) 10–14, 差 (poor) 5–9, 劣 (very poor) 0–4. Content must address the prompt with specific, well-developed details; organization must be coherent, with a clear opening, development and conclusion and appropriate transitions; grammar, vocabulary, spelling and punctuation must be accurate. Deduct 1 point for a clearly insufficient word count and 1 point for not dividing the essay into paragraphs.","imagePrompt":"Three labelled drawings: (1) “First Heartbreak” — a large cracked grey heart with a small figure sitting beside it, crying; (2) “Caring What Others Think” — a person looking at their reflection in a mirror, a person scratching their head under a thought cloud full of question marks, and two people whispering to each other; (3) “Mood Swings” — a person holding their head in their hands, surrounded by four emoji faces showing different moods (smiling, angry, crying, laughing).","images":[{"src":"/gsat-113-essay-a.jpg","alt":"圖 A"},{"src":"/gsat-113-essay-b.jpg","alt":"圖 B"},{"src":"/gsat-113-essay-c.jpg","alt":"圖 C"}]}$r$::jsonb, $r$98622c75eb444df0427b7dc96a35c4cb580b72b445cbdce65b038be1c1c933a2$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$98622c75eb444df0427b7dc96a35c4cb580b72b445cbdce65b038be1c1c933a2$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$73be045fe480a5dfd6a19f390ef4028b5a927ea2333b85fe16bd7757a5ad8305$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":1,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$73be045fe480a5dfd6a19f390ef4028b5a927ea2333b85fe16bd7757a5ad8305$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$08ab28200eb0af79a50974014175dc37ce0279e73194282468aa7b309a7b851e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":2,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$08ab28200eb0af79a50974014175dc37ce0279e73194282468aa7b309a7b851e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d31a9621e39b623b333207d9dffe97b6c8169d68876e22bb336ed712f5ba78e9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":3,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d31a9621e39b623b333207d9dffe97b6c8169d68876e22bb336ed712f5ba78e9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3406ea130dbecf763818dfb08a70d6ee3486e6815193faab35782a62171645f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":4,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3406ea130dbecf763818dfb08a70d6ee3486e6815193faab35782a62171645f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3fb2e74d8b98633bb2c03d0052b45dbf79862bd514608c1b7d7b0e47b2cdd253$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":5,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3fb2e74d8b98633bb2c03d0052b45dbf79862bd514608c1b7d7b0e47b2cdd253$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8ade152fbdedd46aa96bee6d0149a2488d050f28dcc0223bc643b8f5debc29d3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":6,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8ade152fbdedd46aa96bee6d0149a2488d050f28dcc0223bc643b8f5debc29d3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fc0a8aa724f7a160d452db27b89664778ddee5d6f03fb58c4047d4eae7330dc9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":7,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fc0a8aa724f7a160d452db27b89664778ddee5d6f03fb58c4047d4eae7330dc9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$707e6f0095651137e771561d0caaf50ccd7fcab6895ca375c136f16181eff8d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":8,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$707e6f0095651137e771561d0caaf50ccd7fcab6895ca375c136f16181eff8d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ce6563592eb4dac9bdac4ae2a791f495c6153e46f4d10ba1017ca93c47aa4076$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":9,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ce6563592eb4dac9bdac4ae2a791f495c6153e46f4d10ba1017ca93c47aa4076$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de9bcfc61735931d5f0eba3dba1344846f2834780489f1b12e2140babf7f39e2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":10,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de9bcfc61735931d5f0eba3dba1344846f2834780489f1b12e2140babf7f39e2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b9424653385ade0cd25ec5529e534cfb07189fd3da7264a3e56e3fabeb1cb571$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":11,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b9424653385ade0cd25ec5529e534cfb07189fd3da7264a3e56e3fabeb1cb571$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fa5382ea8ee877ceaca34bc2efcbfdab398578f347dcd24ca6cdbf91932388ce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":12,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fa5382ea8ee877ceaca34bc2efcbfdab398578f347dcd24ca6cdbf91932388ce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$976db567ae54efe5077a913c1c4c29ce452347facddadc1a34ed5d14418b6919$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":13,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$976db567ae54efe5077a913c1c4c29ce452347facddadc1a34ed5d14418b6919$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07ccdb989aae62bdf83471f3e1996e3bad3f223160ac046cde3ae9cf7adaecee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":14,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07ccdb989aae62bdf83471f3e1996e3bad3f223160ac046cde3ae9cf7adaecee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ad7aea8a1fc57c07e416df8e1eb249199d0dcba2c20cb74278f2403e898aaf6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":15,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ad7aea8a1fc57c07e416df8e1eb249199d0dcba2c20cb74278f2403e898aaf6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fa12ac4ee83e3c845b259f4e50353108a640b1ab30a4d3a45617b2cae5e9f3d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":16,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fa12ac4ee83e3c845b259f4e50353108a640b1ab30a4d3a45617b2cae5e9f3d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78e16256fa3507eb294e9cd04dae8896393e7bb5301201bc06a1fc1515f828bc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":17,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78e16256fa3507eb294e9cd04dae8896393e7bb5301201bc06a1fc1515f828bc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$172cede63fd8939fc6d8bb8e9931b3114c7df9cb17c6ae379c1155e25bc45b24$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":18,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$172cede63fd8939fc6d8bb8e9931b3114c7df9cb17c6ae379c1155e25bc45b24$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c93cf6e34728f19d8a3362b198da4a9a6ad73456d941ae6142788a6b43cb695$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":19,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c93cf6e34728f19d8a3362b198da4a9a6ad73456d941ae6142788a6b43cb695$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c075bdb53e7d968fe1faecd525507de89e44f3601258782fe2bee479c87a8c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":20,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c075bdb53e7d968fe1faecd525507de89e44f3601258782fe2bee479c87a8c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$52eea68f57f314e8fbc8c7f0c057c9316999f63cf4a1e933da32bb56458883e1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":21,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$52eea68f57f314e8fbc8c7f0c057c9316999f63cf4a1e933da32bb56458883e1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b0c5432ab629b18b27b5e94ec174d997eb83faf82303961347eb4f85bdb0369d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":22,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b0c5432ab629b18b27b5e94ec174d997eb83faf82303961347eb4f85bdb0369d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0738c2038682f627f6cbe9cc83cc5f5a95814a264520f7e06c72a0d936b9bbd8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":23,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0738c2038682f627f6cbe9cc83cc5f5a95814a264520f7e06c72a0d936b9bbd8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6d43b16f4f0106f9d957e75d7464a9e48fab19d8a31a5fb0ac842734d23a4794$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":24,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6d43b16f4f0106f9d957e75d7464a9e48fab19d8a31a5fb0ac842734d23a4794$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bceba08f48f7e88926de9dc22018ecf2c5ac03a2ebdbc21782554ad9fe6e4210$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":25,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bceba08f48f7e88926de9dc22018ecf2c5ac03a2ebdbc21782554ad9fe6e4210$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a5694c0bc23dc6bf9de6d14d95664b61403f0db0fe94b9eafcfc3d86a4d324a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":26,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a5694c0bc23dc6bf9de6d14d95664b61403f0db0fe94b9eafcfc3d86a4d324a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b2ab79b01f03cb5e666ce6ec6a6f9359b185a83989b8b442f81ce568e52e8f02$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":27,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b2ab79b01f03cb5e666ce6ec6a6f9359b185a83989b8b442f81ce568e52e8f02$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e613efc726b709c279248a4df2559ec20ab8eae3d299e31d50f39b9ffca7cdc5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":28,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e613efc726b709c279248a4df2559ec20ab8eae3d299e31d50f39b9ffca7cdc5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$64d1c3fe11aff857956b5c21ba63c35b7d5dd4f93f5b9ce57080fbdcbf165ec4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":29,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$64d1c3fe11aff857956b5c21ba63c35b7d5dd4f93f5b9ce57080fbdcbf165ec4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e343ac89627928291d82ef1cdf3d67cb16575650eb9be4268d05f4c8c6fcd1a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":30,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e343ac89627928291d82ef1cdf3d67cb16575650eb9be4268d05f4c8c6fcd1a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1d4ed5f879edef7215211e9bad5c5b973aa7a5150e2b7cf07734495066075755$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":31,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1d4ed5f879edef7215211e9bad5c5b973aa7a5150e2b7cf07734495066075755$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$26e38650be378b44fc506448d5b140735deff45956d6d6544686afd1a7686d51$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":32,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$26e38650be378b44fc506448d5b140735deff45956d6d6544686afd1a7686d51$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1e0724fa21ed9fbd5206962ce06b8716e30bb0fcd3f39d611970ef71d764735b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":33,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1e0724fa21ed9fbd5206962ce06b8716e30bb0fcd3f39d611970ef71d764735b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4d6edaf30704d7f7b39aa1fb89925d953d49fefab2de533935bcf83780ec1bca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":34,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4d6edaf30704d7f7b39aa1fb89925d953d49fefab2de533935bcf83780ec1bca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a0aee0b73ca0e6343a366867fdb0a500b69864b00f2b2072c4da6d2c92d16131$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":35,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a0aee0b73ca0e6343a366867fdb0a500b69864b00f2b2072c4da6d2c92d16131$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e428316f770e28a7adf4a6c087ebebb6091c9ddb0126278b29b08a35158ce1d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":36,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e428316f770e28a7adf4a6c087ebebb6091c9ddb0126278b29b08a35158ce1d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a39be03c2b804a81199d8d1c7c65f6612aad74669482598111adf126b3773ee2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":37,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a39be03c2b804a81199d8d1c7c65f6612aad74669482598111adf126b3773ee2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$274f22c868429d9c550c0590cae350578a50ccace3d72f7f59f496d043341470$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":38,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$274f22c868429d9c550c0590cae350578a50ccace3d72f7f59f496d043341470$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a3a28230bccfd463a9420896e43676cd6f28d02ac7a71e489b197cc3aafb7ba4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":39,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a3a28230bccfd463a9420896e43676cd6f28d02ac7a71e489b197cc3aafb7ba4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$20803e390cdb89779335c9aaa19e184806e1c8bbf25bf0adecf0700bc01dc3fc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":40,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$20803e390cdb89779335c9aaa19e184806e1c8bbf25bf0adecf0700bc01dc3fc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9a909ede61a9289b4f606676a0f744974cfc3779dbd277da4456fcd7fd0cb66a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":41,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9a909ede61a9289b4f606676a0f744974cfc3779dbd277da4456fcd7fd0cb66a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c86a4669eff3b8506985afd1ed462e4351f1fc1a8fc7b3aaac9c7dc98b415ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":42,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c86a4669eff3b8506985afd1ed462e4351f1fc1a8fc7b3aaac9c7dc98b415ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c4f830b4e75069513de1ed9668df997b10c1e9fcceb887e11a4d58f37f97feb9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":43,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c4f830b4e75069513de1ed9668df997b10c1e9fcceb887e11a4d58f37f97feb9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3782226226561104b878a7d176f0ca82199b860d78934e5b1851cde8285add53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":44,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3782226226561104b878a7d176f0ca82199b860d78934e5b1851cde8285add53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6f2f3a51d390d03a1eced05fc337b44c95ec51bdfb5cb86b9f522b7ea1138f24$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":45,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6f2f3a51d390d03a1eced05fc337b44c95ec51bdfb5cb86b9f522b7ea1138f24$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b917c7817c2bb44311e3f74a0df2eb98ca8885ce3da547e686d5ec7a983f897$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":46,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b917c7817c2bb44311e3f74a0df2eb98ca8885ce3da547e686d5ec7a983f897$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9decf2c410d849d030c4fc5245a5005c1227c25efc14bf804e84b2e16d18e7ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":47,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9decf2c410d849d030c4fc5245a5005c1227c25efc14bf804e84b2e16d18e7ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c1b924e13f3afd87a507496281ebb92c2b138b974b81391dff344bdd44dc87a8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":48,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c1b924e13f3afd87a507496281ebb92c2b138b974b81391dff344bdd44dc87a8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8ddb97fff64bdc1d14eab34c64f5bf18a5cdabf5731d6714de91dfa12c48b76$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":49,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8ddb97fff64bdc1d14eab34c64f5bf18a5cdabf5731d6714de91dfa12c48b76$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42e89a0aeaddf931a58b6e7e663e09e57c12e53388a0e777152de5a8ce0b1c13$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":50,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42e89a0aeaddf931a58b6e7e663e09e57c12e53388a0e777152de5a8ce0b1c13$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$15ca42c2da718043df688b421cb6b438a5dd0092e524453d8576ba6e8fa63ce4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":51,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$15ca42c2da718043df688b421cb6b438a5dd0092e524453d8576ba6e8fa63ce4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$87adde63bd7b365d87eb6be5448af703183971a8ed09b52acc5d9a17478a867c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":52,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$87adde63bd7b365d87eb6be5448af703183971a8ed09b52acc5d9a17478a867c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b","source":"gsat-113"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$98622c75eb444df0427b7dc96a35c4cb580b72b445cbdce65b038be1c1c933a2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 學測英文$r$, $r${"paperNumber":53,"source":"gsat-113"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$98622c75eb444df0427b7dc96a35c4cb580b72b445cbdce65b038be1c1c933a2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub, 1 bank, 53 questions, 53 memberships, 53 sources for this paper.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:d94dc93e-2f1a-53d3-ac59-bb9fe1d51d4b$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$1e99bc60-692e-53cb-a0f0-af3756f6a9d8$r$::uuid) AS memberships;
