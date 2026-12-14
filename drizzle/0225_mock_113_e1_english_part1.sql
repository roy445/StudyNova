-- StudyNova mock SQL 0225: 113-E1 part 1/4. Run in number order 0209-0231 in Neon. Re-run safe.
-- MOCK EXAM 113-E1 (113 學年度全國高級中學學科能力測驗模擬考試, exam date 2024-08-01): 113 全國模擬考英文
-- 53 questions (single 47, multiple 1, fill 2, translation 2, essay 1), auto-scored target_score 72 (translation 8 pts judged separately by AI on meaning; essay 20 pts NOT scored, rubric for self-review).
-- Source: Wei's files 113-E1.pdf (paper), 113-E1-04cd4aaa.pdf (key + 詳解), 113-E1-c7202af9.pdf (stats). Transcribed verbatim; answers/explanations only from the supplied key.
-- SCORE RANGES: formalScope.scoreRanges = THIS mock's own English 級距/五標 from its stats sheet (113-E1-c7202af9.pdf (B200 原始分數與級分對照表 + B305 全體各科級分統計圖，考試日期 2024/08/01); bandWidth 6.06982, fiveStandards {'頂標': 12, '前標': 10, '均標': 7, '後標': 5, '底標': 4}). MOCK-ONLY: never copy these bands onto GSAT （學測歷屆 has no 級距; Wei confirmed mock stats are not GSAT 級距）. Papers without their own stats sheet get NO scoreRanges until Wei explains the latest-band rule; none invented.
-- GRADE: 0 (not grade-scoped, same sentinel as GSAT) so the hub never leaks into grade views; entry point is a 模擬考 section inside 題庫大雜燴 (UI wiring still to build, preview first). Single-hub timed exam works for any logged-in student once published.
-- STATUS: published (Wei: publish complete mocks). Upload image(s) to public/ before running.
-- TIMING: 100 minutes (formalScope.timeLimitSeconds 6000). No deduction for wrong answers (single); multiple-choice partial credit per paper rules is NOT modelled by the scorer (exact match), same as GSAT import.
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint, memberships ON CONFLICT DO NOTHING, question_sources guarded on (question_id, source_type). Safe to rerun. No foreign-key reference to the users table anywhere; created_by uses (SELECT id FROM users ...) / NULL.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The four options in the paper are pictures, not text; the option strings above are descriptions of the pictures. The original picture files are saved in ~/workspace/mock-import/images/ as mock-113-e1-q46-a.jpg to mock-113-e1-q46-d.jpg; Wei must upload them to public/ before this hub goes live.
-- FLAG: Q48/Q49 share one printed fill-in sentence; stored as two fill questions, each stem carrying both numbered blanks (48/49) like the GSAT import.
-- FLAG: The key prints the answer as merit(s); both merit and merits are accepted in blanks.
-- FLAG: Q48/Q49 share one printed fill-in sentence; stored as two fill questions, each stem carrying both numbered blanks (48/49) like the GSAT import.
-- FLAG: paperNumber 51 is assigned sequentially after Q50: the paper numbers this item “1” inside Part 3 （中譯英）.
-- FLAG: Reference answer assembled from the key's bracketed alternatives; alternates record the other accepted wordings printed in the key.
-- FLAG: paperNumber 52 is assigned sequentially after Q50: the paper numbers this item “2” inside Part 3 （中譯英）.
-- FLAG: Reference answer assembled from the key's bracketed alternatives; alternates record the other accepted wordings printed in the key.
-- FLAG: paperNumber 53 is assigned sequentially after Q50: the paper does not number the essay; it is Part 3, item 二 （英文作文）.
-- FLAG: Essay pictures A (nursing home) and B (public library) cropped from rendered paper page 10 (mock-113-e1-essay.jpg); Wei must upload it to public/ before this hub goes live.

-- Dedicated question bank for the hub (inserted BEFORE the hub).
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$113 全國模擬考英文 專屬題庫$r$, $r$113 學年度全國高級中學學科能力測驗模擬考試英文考科：模擬考試題（選擇題 62 分、混合題 10 分、非選擇題 28 分）。$r$, $r$英文$r$, $r$0$r$, $r$senior$r$, $r$exam:84ba24b3-ba78-5335-a33e-478ca9259fc7$r$, $r$exam$r$, $r${"examHubId":"84ba24b3-ba78-5335-a33e-478ca9259fc7","kind":"mock","code":"113-E1","year":113}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:84ba24b3-ba78-5335-a33e-478ca9259fc7$r$);

-- Exam hub (DRAFT until Wei approves the preview; not grade-scoped, mock).
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$84ba24b3-ba78-5335-a33e-478ca9259fc7$r$::uuid, $r$113 全國模擬考英文$r$, $r$senior$r$, $r$$r$, 0, $r$模擬考$r$, 72, NULL, NULL, $r$published$r$, $r$113 全國模擬考英文：53 題（單選 47、多選 1、填空 2、翻譯 2、作文 1），限時 100 分鐘，自動計分滿分 72 分，翻譯每題另計 4 分，作文 20 分不計分，請對照評分原則自評。答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel":"senior","schoolName":"","grade":0,"subject":"英文","examNumber":"模擬考","kind":"mock","code":"113-E1","year":113,"organizer":"113 學年度全國高級中學學科能力測驗模擬考試","examDate":"2024-08-01","chapters":[],"units":[],"vocabularyRange":[],"questionTypes":["essay","fill","multiple","single","translation"],"difficulty":"normal","timeLimitSeconds":6000,"scoreRanges":{"source":"113-E1-c7202af9.pdf (B200 原始分數與級分對照表 + B305 全體各科級分統計圖，考試日期 2024/08/01)","subject":"英文","bandWidth":6.06982,"fiveStandards":{"頂標":12,"前標":10,"均標":7,"後標":5,"底標":4},"candidates":50073,"note":"模擬考級距，僅適用本卷；不是學測級距，不得套用到學測歷屆。"}}$r$::jsonb, $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$84ba24b3-ba78-5335-a33e-478ca9259fc7$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】The restaurant is so popular that we must ______ a table several months in advance.$r$, $r$["announce","present","propose","reserve"]$r$::jsonb, $r$["reserve"]$r$::jsonb, $r$正確答案：(D)reserve。
解析：這家餐廳非常受歡迎，我們必須提前幾個月預約位置。(A)宣布 (B)呈現 (C)提議 (D)預約$r$, $r${"paperNumber":1,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$e0b62c244e40a85fd003a5641fa608c9aa9864bb1893f8644858e4eb3192d16c$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e0b62c244e40a85fd003a5641fa608c9aa9864bb1893f8644858e4eb3192d16c$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】The cake tasted much better than we had thought; it definitely went beyond our ______.$r$, $r$["expectations","expansions","intentions","definitions"]$r$::jsonb, $r$["expectations"]$r$::jsonb, $r$正確答案：(A)expectations。
解析：蛋糕的味道比我們想像的還要好；它絕對超出了我們的期待。(A)期望 (B)擴張 (C)意圖 (D)定義$r$, $r${"paperNumber":2,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$19c6281aa450d53053d739659cb084e55f29cc8ab199b7d7139ce1ea280fffb3$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$19c6281aa450d53053d739659cb084e55f29cc8ab199b7d7139ce1ea280fffb3$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】Judy goes shopping only out of ______ and always manages her monthly budget wisely.$r$, $r$["ambition","impulse","necessity","elegance"]$r$::jsonb, $r$["necessity"]$r$::jsonb, $r$正確答案：(C)necessity。
解析：茱蒂有需要才會去購物，並且總是能聰明管理她每個月的預算。(A)抱負 (B)衝動 (C)必要性；需要 (D)優雅$r$, $r${"paperNumber":3,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$f1592485604f062f960cea32026a7fb761b51109ee70ce41aa6cb0966c59f12c$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f1592485604f062f960cea32026a7fb761b51109ee70ce41aa6cb0966c59f12c$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】Ben is obviously eager to ______ everyone, since he never turns down anyone and always does everything as he is told.$r$, $r$["annoy","please","suspect","excuse"]$r$::jsonb, $r$["please"]$r$::jsonb, $r$正確答案：(B)please。
解析：班顯然渴望討好大家，因為他從不拒絕任何人，總是照做一切事情。(A)惹惱 (B)取悅；討好 (C)懷疑 (D)原諒$r$, $r${"paperNumber":4,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$d20a1df43b3d456da39c5fc8dfeddb11a82d00a877e432c9958ff2a739b98e21$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d20a1df43b3d456da39c5fc8dfeddb11a82d00a877e432c9958ff2a739b98e21$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】I’ve got a(n) ______ stomach from the raw seafood last night and keep having to go to the toilet every few minutes.$r$, $r$["heavy","light","tough","upset"]$r$::jsonb, $r$["upset"]$r$::jsonb, $r$正確答案：(D)upset。
解析：昨晚吃生海鮮後，我的胃很不舒服，每隔幾分鐘就得跑廁所。(A)沉重的 (B)輕的 (C)艱難的 (D)不舒服的$r$, $r${"paperNumber":5,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$5c922f9f48acf8099645f11300c4a4d1e3407640bbc178d6b7122255c7c85040$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5c922f9f48acf8099645f11300c4a4d1e3407640bbc178d6b7122255c7c85040$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】His brave deeds were really ______ considering the various potential dangers and risks.$r$, $r$["admirable","official","tempting","definite"]$r$::jsonb, $r$["admirable"]$r$::jsonb, $r$正確答案：(A)admirable。
解析：考慮到各種潛在的危險和風險，他的英勇行為真是令人欽佩。(A)令人欽佩的 (B)官方的 (C)誘人的 (D)確定的$r$, $r${"paperNumber":6,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$bfa5835bc76cbe0827b18fc6771c88ed73098df91dccdffdb03667bfe027fa36$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bfa5835bc76cbe0827b18fc6771c88ed73098df91dccdffdb03667bfe027fa36$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】Even if you aren’t satisfied with the test result, I’m sure you will perform better on your second ______.$r$, $r$["attempt","position","release","status"]$r$::jsonb, $r$["attempt"]$r$::jsonb, $r$正確答案：(A)attempt。
解析：即使你對考試結果不滿意，我相信你再嘗試一次會有更好的表現。(A)嘗試 (B)位置；姿勢 (C)發布 (D)狀態；地位$r$, $r${"paperNumber":7,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$2a2800e7508351d524fd9851e1429f2e8c311810dbf2bb8791e1914c143a81ae$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2a2800e7508351d524fd9851e1429f2e8c311810dbf2bb8791e1914c143a81ae$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】Sam considers himself ______ to his peers because he seldom performs as well as they do academically.$r$, $r$["credible","vulnerable","inferior","identical"]$r$::jsonb, $r$["inferior"]$r$::jsonb, $r$正確答案：(C)inferior。
解析：山姆認為自己不如他的同儕，因為他在學業上很少表現得和他們一樣好。(A)可信的 (B)易受…的影響或傷害 (C)次等的；劣於… (D)一模一樣的$r$, $r${"paperNumber":8,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$21021380706ae65eb4c66a08b367a3437e4b1fe9017c87e64819fec93675fb85$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$21021380706ae65eb4c66a08b367a3437e4b1fe9017c87e64819fec93675fb85$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】This dessert is meant to be enjoyed in small bites, not ______ whole all at once.$r$, $r$["displayed","packaged","steamed","swallowed"]$r$::jsonb, $r$["swallowed"]$r$::jsonb, $r$正確答案：(D)swallowed。
解析：這道甜點應該慢慢享用，而不是一口全部吞下。(A)展示 (B)打包 (C)蒸的 (D)吞嚥$r$, $r${"paperNumber":9,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$e1eae55a4f9de86a286e2810b701cab2f5e0da0956e87bc0b838f5e97487ca8d$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e1eae55a4f9de86a286e2810b701cab2f5e0da0956e87bc0b838f5e97487ca8d$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 1-10 題】The earthquake shook the buildings ______, causing panic among the unprepared residents.$r$, $r$["highly","openly","broadly","violently"]$r$::jsonb, $r$["violently"]$r$::jsonb, $r$正確答案：(D)violently。
解析：地震使建築物劇烈搖晃，引起了準備不足的居民恐慌。(A)高度地 (B)公開地 (C)廣泛地 (D)暴力地；劇烈地$r$, $r${"paperNumber":10,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$196ecbfbb18ea8e0166066d6246a43fad79e7a8317248062440212acb6c8f4fc$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$196ecbfbb18ea8e0166066d6246a43fad79e7a8317248062440212acb6c8f4fc$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In Japan, ensuring the well-being of bus drivers is a top priority, and technology plays a crucial role in this endeavor. GPS technology, commonly employed in everyday devices like smartphones, 11 in buses to monitor and manage driver schedules effectively. By tracking the location and movement of buses in real-time, the authorities can prevent drivers from 12 their maximum working hours. This means that drivers can stick to a reasonable routine, reduce the risk of exhaustion and stay alert and focused on the road.

Moreover, GPS technology allows drivers to make adjustments on the spot based on traffic conditions and other factors. It can also play a crucial role in determining 13 where drivers are less likely to run into traffic jams or possible accidents. It will not only ensure a smoother ride but also bring greater returns for bus companies in the long run.

14, the adoption of GPS technology in Japan’s transportation system not only enhances safety but also improves the well-being of bus drivers. All of these efforts demonstrate the country’s 15 improving the health and safety of its workforce. Hopefully, they will bring about a safer environment for all road users.

GPS technology, commonly employed in everyday devices like smartphones, 11 in buses to monitor and manage driver schedules effectively.$r$, $r$["used","using","is used","to be used"]$r$::jsonb, $r$["is used"]$r$::jsonb, $r$正確答案：(C)is used。
解析：這一題需要判斷出空格為該句的動詞，前面的 commonly employed 是 which is commonly employed 縮寫後的分詞片語，加上本句前後文指的是常態，且應該為被動，故選之。$r$, $r${"paperNumber":11,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$94cb5a2b9997f08fc93175f89f9e3b805238b8b00ae467ea6510ed76043e01f4$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$94cb5a2b9997f08fc93175f89f9e3b805238b8b00ae467ea6510ed76043e01f4$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In Japan, ensuring the well-being of bus drivers is a top priority, and technology plays a crucial role in this endeavor. GPS technology, commonly employed in everyday devices like smartphones, 11 in buses to monitor and manage driver schedules effectively. By tracking the location and movement of buses in real-time, the authorities can prevent drivers from 12 their maximum working hours. This means that drivers can stick to a reasonable routine, reduce the risk of exhaustion and stay alert and focused on the road.

Moreover, GPS technology allows drivers to make adjustments on the spot based on traffic conditions and other factors. It can also play a crucial role in determining 13 where drivers are less likely to run into traffic jams or possible accidents. It will not only ensure a smoother ride but also bring greater returns for bus companies in the long run.

14, the adoption of GPS technology in Japan’s transportation system not only enhances safety but also improves the well-being of bus drivers. All of these efforts demonstrate the country’s 15 improving the health and safety of its workforce. Hopefully, they will bring about a safer environment for all road users.

By tracking the location and movement of buses in real-time, the authorities can prevent drivers from 12 their maximum working hours.$r$, $r$["supplying","exceeding","commanding","replacing"]$r$::jsonb, $r$["exceeding"]$r$::jsonb, $r$正確答案：(B)exceeding。
解析：(A)供應 (B)超過 (C)命令 (D)取代。空格後文提到可以讓公車司機合理工作、避免疲勞，所以應該是讓他們不會超時工作最合理。$r$, $r${"paperNumber":12,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$788c3eff55b8e95e3004de1db85f3527cae40240268bfca6a3d4a5207f49b044$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$788c3eff55b8e95e3004de1db85f3527cae40240268bfca6a3d4a5207f49b044$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In Japan, ensuring the well-being of bus drivers is a top priority, and technology plays a crucial role in this endeavor. GPS technology, commonly employed in everyday devices like smartphones, 11 in buses to monitor and manage driver schedules effectively. By tracking the location and movement of buses in real-time, the authorities can prevent drivers from 12 their maximum working hours. This means that drivers can stick to a reasonable routine, reduce the risk of exhaustion and stay alert and focused on the road.

Moreover, GPS technology allows drivers to make adjustments on the spot based on traffic conditions and other factors. It can also play a crucial role in determining 13 where drivers are less likely to run into traffic jams or possible accidents. It will not only ensure a smoother ride but also bring greater returns for bus companies in the long run.

14, the adoption of GPS technology in Japan’s transportation system not only enhances safety but also improves the well-being of bus drivers. All of these efforts demonstrate the country’s 15 improving the health and safety of its workforce. Hopefully, they will bring about a safer environment for all road users.

It can also play a crucial role in determining 13 where drivers are less likely to run into traffic jams or possible accidents.$r$, $r$["strengths","breaks","switches","routes"]$r$::jsonb, $r$["routes"]$r$::jsonb, $r$正確答案：(D)routes。
解析：(A)力量；優點 (B)休息 (C)調換；開關 (D)路線。因為後文提到避開車潮或是容易發生事故的地方，所以和路線最有關係。此外，題目中的 where 可還原為「介系詞＋which」，本句可拆解為「It can also play a crucial role in determining routes. Through the routes, drivers are less likely to …」，以此判斷亦是 routes 最適合。$r$, $r${"paperNumber":13,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$f7d21547a587a0a3b3081c8eb00e4e01745a19cd3c158511e182a08dfe490c19$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f7d21547a587a0a3b3081c8eb00e4e01745a19cd3c158511e182a08dfe490c19$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In Japan, ensuring the well-being of bus drivers is a top priority, and technology plays a crucial role in this endeavor. GPS technology, commonly employed in everyday devices like smartphones, 11 in buses to monitor and manage driver schedules effectively. By tracking the location and movement of buses in real-time, the authorities can prevent drivers from 12 their maximum working hours. This means that drivers can stick to a reasonable routine, reduce the risk of exhaustion and stay alert and focused on the road.

Moreover, GPS technology allows drivers to make adjustments on the spot based on traffic conditions and other factors. It can also play a crucial role in determining 13 where drivers are less likely to run into traffic jams or possible accidents. It will not only ensure a smoother ride but also bring greater returns for bus companies in the long run.

14, the adoption of GPS technology in Japan’s transportation system not only enhances safety but also improves the well-being of bus drivers. All of these efforts demonstrate the country’s 15 improving the health and safety of its workforce. Hopefully, they will bring about a safer environment for all road users.

14, the adoption of GPS technology in Japan’s transportation system not only enhances safety but also improves the well-being of bus drivers.$r$, $r$["Better yet","Overall","In contrast","By chance"]$r$::jsonb, $r$["Overall"]$r$::jsonb, $r$正確答案：(B)Overall。
解析：(A)更好的是 (B)總而言之；整體上 (C)相較之下 (D)偶然地。這一段落的內容並無提出新概念，也沒有做比較，而是為前面兩段做摘要統整，故選(B)最合適。$r$, $r${"paperNumber":14,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$d1bc5c5c311d56f7b40e40bde5312fced3d125e53835e185b981cd02425fe754$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d1bc5c5c311d56f7b40e40bde5312fced3d125e53835e185b981cd02425fe754$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
In Japan, ensuring the well-being of bus drivers is a top priority, and technology plays a crucial role in this endeavor. GPS technology, commonly employed in everyday devices like smartphones, 11 in buses to monitor and manage driver schedules effectively. By tracking the location and movement of buses in real-time, the authorities can prevent drivers from 12 their maximum working hours. This means that drivers can stick to a reasonable routine, reduce the risk of exhaustion and stay alert and focused on the road.

Moreover, GPS technology allows drivers to make adjustments on the spot based on traffic conditions and other factors. It can also play a crucial role in determining 13 where drivers are less likely to run into traffic jams or possible accidents. It will not only ensure a smoother ride but also bring greater returns for bus companies in the long run.

14, the adoption of GPS technology in Japan’s transportation system not only enhances safety but also improves the well-being of bus drivers. All of these efforts demonstrate the country’s 15 improving the health and safety of its workforce. Hopefully, they will bring about a safer environment for all road users.

All of these efforts demonstrate the country’s 15 improving the health and safety of its workforce.$r$, $r$["application for","remarks on","dedication to","reliance on"]$r$::jsonb, $r$["dedication to"]$r$::jsonb, $r$正確答案：(C)dedication to。
解析：(A)應用 (B)對…的評論 (C)對…的付出 (D)對…的依賴。dedication to 的 to 為介系詞，後面接上名詞或動名詞，是「對…的付出；投入」的意思，符合前後文的文意和文法，故選之。$r$, $r${"paperNumber":15,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$acd98aa5de02ae7cb357385070d98f2a7a9849dad7526d95fede8afd83f06c10$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$acd98aa5de02ae7cb357385070d98f2a7a9849dad7526d95fede8afd83f06c10$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Some people argue that declining birth rates can actually benefit the economy in several ways. Firstly, they can relieve strain on resources and infrastructure, particularly in areas with 16 populations where there’s plenty of pressure and demand on housing, healthcare, and educational systems. Low birthrates allow for more efficient sharing of resources and potentially reduce government spending.

Also, declining birth rates mean a decreasing supply of labor, which in turn will drive the demand for workers as employers seek to make up for the shrinking labor pool. To 17 skilled and more qualified workers, employers must offer better salaries and benefits, which is no doubt welcome news for those on the payroll.

18, it’s argued that declining birth rates can encourage greater female labor force participation as women are less burdened by caregiving responsibilities. This means a more 19 workforce, with more women nowadays represented at the workplace. Indeed, 20 declining birth rates may initially raise concerns about the economy coming to a standstill, some believe that it can actually foster a more sustainable and prosperous economy. In any case, only time will tell.

Firstly, they can relieve strain on resources and infrastructure, particularly in areas with 16 populations where there’s plenty of pressure and demand on housing, healthcare, and educational systems.$r$, $r$["dense","stable","economic","realistic"]$r$::jsonb, $r$["dense"]$r$::jsonb, $r$正確答案：(A)dense。
解析：(A)稠密的 (B)穩定的 (C)經濟相關的 (D)務實的；寫實的。因為後文提到對於各項資源有更多的壓力和需求，可以推得應該和人口密度或是增長最有關聯，故選 dense 一詞修飾人口。$r$, $r${"paperNumber":16,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$4f858998ab28aae80066d7825becbcbb38784f38a742c030f63d0fe37265b374$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4f858998ab28aae80066d7825becbcbb38784f38a742c030f63d0fe37265b374$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Some people argue that declining birth rates can actually benefit the economy in several ways. Firstly, they can relieve strain on resources and infrastructure, particularly in areas with 16 populations where there’s plenty of pressure and demand on housing, healthcare, and educational systems. Low birthrates allow for more efficient sharing of resources and potentially reduce government spending.

Also, declining birth rates mean a decreasing supply of labor, which in turn will drive the demand for workers as employers seek to make up for the shrinking labor pool. To 17 skilled and more qualified workers, employers must offer better salaries and benefits, which is no doubt welcome news for those on the payroll.

18, it’s argued that declining birth rates can encourage greater female labor force participation as women are less burdened by caregiving responsibilities. This means a more 19 workforce, with more women nowadays represented at the workplace. Indeed, 20 declining birth rates may initially raise concerns about the economy coming to a standstill, some believe that it can actually foster a more sustainable and prosperous economy. In any case, only time will tell.

To 17 skilled and more qualified workers, employers must offer better salaries and benefits, which is no doubt welcome news for those on the payroll.$r$, $r$["come across","take up","compete for","turn into"]$r$::jsonb, $r$["compete for"]$r$::jsonb, $r$正確答案：(C)compete for。
解析：(A)偶遇 (B)從事 (C)為了…競爭 (D)轉變成…。空格前文提到勞力的供給減少、推升需求，造成後文所提到雇主提出更好的薪資與福利的現象，可以推論出應該是雇主為了搶到好人才所致，故選之。$r$, $r${"paperNumber":17,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$3bcb65a44ce3951778279ac80768624ebb9fd8c6ee7624a602e136e47af3d843$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3bcb65a44ce3951778279ac80768624ebb9fd8c6ee7624a602e136e47af3d843$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Some people argue that declining birth rates can actually benefit the economy in several ways. Firstly, they can relieve strain on resources and infrastructure, particularly in areas with 16 populations where there’s plenty of pressure and demand on housing, healthcare, and educational systems. Low birthrates allow for more efficient sharing of resources and potentially reduce government spending.

Also, declining birth rates mean a decreasing supply of labor, which in turn will drive the demand for workers as employers seek to make up for the shrinking labor pool. To 17 skilled and more qualified workers, employers must offer better salaries and benefits, which is no doubt welcome news for those on the payroll.

18, it’s argued that declining birth rates can encourage greater female labor force participation as women are less burdened by caregiving responsibilities. This means a more 19 workforce, with more women nowadays represented at the workplace. Indeed, 20 declining birth rates may initially raise concerns about the economy coming to a standstill, some believe that it can actually foster a more sustainable and prosperous economy. In any case, only time will tell.

18, it’s argued that declining birth rates can encourage greater female labor force participation as women are less burdened by caregiving responsibilities.$r$, $r$["Therefore","Furthermore","That is","Nonetheless"]$r$::jsonb, $r$["Furthermore"]$r$::jsonb, $r$正確答案：(B)Furthermore。
解析：(A)因此；所以 (B)此外 (C)換言之 (D)儘管如此。第一段中的 Firstly 和第二段開頭的 Also 代表低出生率所帶來不同的影響，第三段的內容是有別於前面兩段的原因，所以選擇(B)最為合理。$r$, $r${"paperNumber":18,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$b6a379d2e81afb20531962951b69c8aadc326e4a3aac39bf4d408de9362581d6$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b6a379d2e81afb20531962951b69c8aadc326e4a3aac39bf4d408de9362581d6$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Some people argue that declining birth rates can actually benefit the economy in several ways. Firstly, they can relieve strain on resources and infrastructure, particularly in areas with 16 populations where there’s plenty of pressure and demand on housing, healthcare, and educational systems. Low birthrates allow for more efficient sharing of resources and potentially reduce government spending.

Also, declining birth rates mean a decreasing supply of labor, which in turn will drive the demand for workers as employers seek to make up for the shrinking labor pool. To 17 skilled and more qualified workers, employers must offer better salaries and benefits, which is no doubt welcome news for those on the payroll.

18, it’s argued that declining birth rates can encourage greater female labor force participation as women are less burdened by caregiving responsibilities. This means a more 19 workforce, with more women nowadays represented at the workplace. Indeed, 20 declining birth rates may initially raise concerns about the economy coming to a standstill, some believe that it can actually foster a more sustainable and prosperous economy. In any case, only time will tell.

This means a more 19 workforce, with more women nowadays represented at the workplace.$r$, $r$["sensitive","technical","plain","diverse"]$r$::jsonb, $r$["diverse"]$r$::jsonb, $r$正確答案：(D)diverse。
解析：(A)敏感的 (B)技術上的 (C)簡單的；樸實的 (D)多元的。因為前後文皆有提到有更多女性加入職場，所以勞動人口變得較為多元。$r$, $r${"paperNumber":19,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$461f574c7fe7572604f4f91603d427ff07fe1a5a7f64dab7716f1a4e1c193bed$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$461f574c7fe7572604f4f91603d427ff07fe1a5a7f64dab7716f1a4e1c193bed$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Some people argue that declining birth rates can actually benefit the economy in several ways. Firstly, they can relieve strain on resources and infrastructure, particularly in areas with 16 populations where there’s plenty of pressure and demand on housing, healthcare, and educational systems. Low birthrates allow for more efficient sharing of resources and potentially reduce government spending.

Also, declining birth rates mean a decreasing supply of labor, which in turn will drive the demand for workers as employers seek to make up for the shrinking labor pool. To 17 skilled and more qualified workers, employers must offer better salaries and benefits, which is no doubt welcome news for those on the payroll.

18, it’s argued that declining birth rates can encourage greater female labor force participation as women are less burdened by caregiving responsibilities. This means a more 19 workforce, with more women nowadays represented at the workplace. Indeed, 20 declining birth rates may initially raise concerns about the economy coming to a standstill, some believe that it can actually foster a more sustainable and prosperous economy. In any case, only time will tell.

Indeed, 20 declining birth rates may initially raise concerns about the economy coming to a standstill, some believe that it can actually foster a more sustainable and prosperous economy.$r$, $r$["while","if","unless","since"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(A)while。
解析：(A)然而 (B)如果 (C)除非 (D)因為；既然。這一題選的是連接詞。前半句提到擔憂，但後半句卻提出對於經濟的正面影響，前後屬於轉折語氣，故選之。$r$, $r${"paperNumber":20,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$7d0a27a4ecd4e7d0b0168f7fec8078de0ecf7a5ddf5e2699ad33ff6711adb45e$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7d0a27a4ecd4e7d0b0168f7fec8078de0ecf7a5ddf5e2699ad33ff6711adb45e$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["beverage"]$r$::jsonb, $r$正確答案：(B)beverage。
解析：從上下文可推得是瓶罐回收系統，且後文的 cans 和 bottles 推論應是飲料的容器，故選之。詞彙選項：(A)丟棄 (B)飲料 (C)應對 (D)實施 (E)造成 (F)受限的 (G)獎勵 (H)提升 (I)保育 (J)大量的$r$, $r${"paperNumber":21,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$6086f29a417305f49195c841b5f817c943e37ac65aa8ecfd6d6e28cbc5cdd783$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6086f29a417305f49195c841b5f817c943e37ac65aa8ecfd6d6e28cbc5cdd783$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

The public will be 22 with money for the cans or bottles returned.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["rewarded"]$r$::jsonb, $r$正確答案：(G)rewarded。
解析：這一題要填分詞，後文提到金錢，所以選擇獎勵最為相關，此外，「be rewarded with」亦是常見的搭配用法。$r$, $r${"paperNumber":22,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$edef1ea136e18ebce20158b26bb9bffad47fc515917a7b737176e0e2270d9547$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$edef1ea136e18ebce20158b26bb9bffad47fc515917a7b737176e0e2270d9547$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["promotes"]$r$::jsonb, $r$正確答案：(H)promotes。
解析：這一題要填現在式的動詞，表示常態，promote 有「提升；推廣」一意，都可以和空格後面的受詞搭配，故選之。$r$, $r${"paperNumber":23,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$92cc791848cce2fa6ddbc55a8467983f9325266d6a844fdff87bdde03ac574c9$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$92cc791848cce2fa6ddbc55a8467983f9325266d6a844fdff87bdde03ac574c9$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["disposal"]$r$::jsonb, $r$正確答案：(A)disposal。
解析：這一題要填單數的名詞，指的是對廢棄物的某種動作，後半句又提到避免物品變成環境中的垃圾，可以推得應該是適當垃圾「丟棄」和處理最合理，此外「disposal of」亦是常見搭配用法。$r$, $r${"paperNumber":24,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$d1cc3b7ac8048c1e09dccd16fcf473c2ffdb1dff35c40996e79dbb01a4a5a473$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d1cc3b7ac8048c1e09dccd16fcf473c2ffdb1dff35c40996e79dbb01a4a5a473$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

It will help with the 25 of wildlife in various ecosystems and safeguard human health.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["conservation"]$r$::jsonb, $r$正確答案：(I)conservation。
解析：這一題要填名詞，因為後半句提到捍衛人類健康，所以前半句應該是相近概念，選擇「保育」野生動物最合適。$r$, $r${"paperNumber":25,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$39abf0bbb1790207026eab305b5bdebf24c990dcc819ea7b2c7d6af1949f9411$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$39abf0bbb1790207026eab305b5bdebf24c990dcc819ea7b2c7d6af1949f9411$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["contributing"]$r$::jsonb, $r$正確答案：(E)contributing。
解析：這一格要考分詞的概念，原句為「… reducing the demand for raw materials, which contributes to …」。減少原物料的需求可以主動「促進」保護自然棲息地和生物多樣性，所以選擇 Ving 結尾的分詞。$r$, $r${"paperNumber":26,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$eb3e04f32e4954c605e19f219cb2f92ea02340b9ac8ee55245b2f45dbff16ff3$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eb3e04f32e4954c605e19f219cb2f92ea02340b9ac8ee55245b2f45dbff16ff3$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["significant"]$r$::jsonb, $r$正確答案：(J)significant。
解析：這一段主題句即點出這系統也有缺點。空格這一句提到過程繁瑣，需要預算、基礎建設和人力等。significant 除了有「重要」的意思，也有「重大」的意思，符合前後文意。$r$, $r${"paperNumber":27,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$25c4c92fc23d8348817c7daff11301d430c5b0f352772e3e7cb85f327e3e8230$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$25c4c92fc23d8348817c7daff11301d430c5b0f352772e3e7cb85f327e3e8230$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$14f3bfcf-9574-5859-8748-ff6140fce8d4$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 全國模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The pant system in Sweden serves as an example of a forward-thinking approach to environmental sustainability. By placing a small deposit on 21 containers at the point of purchase, the system motivates consumers to return these containers for recycling. The public will be 22 with money for the cans or bottles returned. The system 23 the efficient use of resources by ensuring that materials like aluminum and plastic are recycled rather than discarded.

One of the key benefits of the pant system is its ability to alleviate pollution. Proper 24 of waste through designated recycling stations helps prevent these items from entering the environment as litter. It will help with the 25 of wildlife in various ecosystems and safeguard human health. Additionally, the system plays a crucial role in reducing the demand for raw materials, 26 to the protection of natural habitats and biodiversity.

However, the pant system is not without its challenges. Managing the logistics of collecting, sorting, and processing returned containers requires 27 budget, infrastructure and labor. Besides, the system’s 28 scope may overlook other sources of waste and pollution. In light of such shortcomings, it seems crucial to adopt measures to 29 broader environmental challenges. Despite these drawbacks, the pant system has been 30 since 1984, and is here to stay. It proves how innovative solutions can pave the way towards a more sustainable future.

Besides, the system’s 28 scope may overlook other sources of waste and pollution.$r$, $r$["disposal","beverage","address","implemented","contributing","limited","rewarded","promotes","conservation","significant"]$r$::jsonb, $r$["limited"]$r$::jsonb, $r$正確答案：(F)limited。
解析：這一段主題句即點出這系統也有缺點，所以空格應該要填負面形容詞較適合，且後面提到忽略其他種廢棄物和汙染，可以反推應該是這項系統有其侷限的地方，故選之。$r$, $r${"paperNumber":28,"paper":"113 全國模擬考英文","source":"mock-113-e1","group":"21-30","section":"文意選填"}$r$::jsonb, $r$36e6bb7016a0a7989f23daead4de39dd60d43c2cc2e6ed5029e00ae25ff31249$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$36e6bb7016a0a7989f23daead4de39dd60d43c2cc2e6ed5029e00ae25ff31249$r$);

