-- 0217 mock 112_e3 part 1/4 — run in numeric order; statement-safe split; re-run safe.
-- MOCK EXAM 112-E3 (新竹區高級中等學校 112 學年度學科能力測驗聯合模擬考試, exam date not printed on the paper): 112 新竹區聯合模擬考英文
-- 53 questions (single 48, multiple 1, fill 1, translation 2, essay 1), auto-scored target_score 72 (translation 8 pts judged separately by AI on meaning; essay 20 pts NOT scored, rubric for self-review).
-- Source: Wei's files 112-E3-982b981a.pdf (paper), 112-E3.pdf (key + 詳解), no stats sheet. Transcribed verbatim; answers/explanations only from the supplied key.
-- SCORE RANGES: NONE. No stats sheet was supplied for this paper, so formalScope carries NO scoreRanges: no 級距/五標 invented and none borrowed from another mock or from GSAT. Add this mock's own bands only if Wei supplies its stats sheet / explains the latest-band rule.
-- GRADE: 0 (not grade-scoped, same sentinel as GSAT) so the hub never leaks into grade views; entry point is a 模擬考 section inside 題庫大雜燴 (UI wiring still to build, preview first). Single-hub timed exam works for any logged-in student once published.
-- STATUS: published (Wei: publish complete mocks). Upload image(s) to public/ before running.
-- TIMING: 100 minutes (formalScope.timeLimitSeconds 6000). No deduction for wrong answers (single); multiple-choice partial credit per paper rules is NOT modelled by the scorer (exact match), same as GSAT import.
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint, memberships ON CONFLICT DO NOTHING, question_sources guarded on (question_id, source_type). Safe to rerun. No foreign-key reference to the users table anywhere; created_by uses (SELECT id FROM users ...) / NULL.
-- FLAG: The paper prints “you cannot never be too careful” (double negative); transcribed verbatim.
-- FLAG: The paper prints “In Swiss” (not “In Switzerland”); transcribed verbatim.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The paper prints only four options (A)–(D) for this 篇章結構 group, not five.
-- FLAG: The paper prints “workers priority list” and “Workers jobs” without apostrophes; transcribed verbatim.
-- FLAG: Q45 options are four whale illustrations printed on paper page 8; cropped to mock-112-e3-q45.jpg (Wei must upload it to public/ before this hub goes live) and stored as options A–D.
-- FLAG: Q48 is one printed 簡答 item (4 分) with two numbered blanks (1)/(2); stored as one fill question with two blanks, points 4. The key scores each blank 2 分 (各小題須全對才給分).
-- FLAG: paperNumber 51 is assigned sequentially after Q50: the paper numbers this item “1” inside Part 3 （中譯英）.
-- FLAG: Reference answer assembled from the key's segmented answer (// marks scoring segments); no alternates printed in the key.
-- FLAG: paperNumber 52 is assigned sequentially after Q50: the paper numbers this item “2” inside Part 3 （中譯英）.
-- FLAG: Reference answer assembled from the key's segmented answer (// marks scoring segments); the key prints “electric vehicles / cars”.
-- FLAG: paperNumber 53 is assigned sequentially after Q50: the paper does not number the essay; it is Part 3, item 二 （英文作文）.
-- FLAG: Essay pictures A (amusement park) and B (picnic) cropped together from rendered paper page 10 (mock-112-e3-essay.jpg); Wei must upload it to public/ before this hub goes live.

-- Dedicated question bank for the hub (inserted BEFORE the hub).
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$112 新竹區聯合模擬考英文 專屬題庫$r$, $r$新竹區高級中等學校 112 學年度學科能力測驗聯合模擬考試英文考科：模擬考試題（選擇題 62 分、混合題 10 分、非選擇題 28 分）。$r$, $r$英文$r$, $r$0$r$, $r$senior$r$, $r$exam:b2c3dd79-15af-5707-b629-f351cd4f1357$r$, $r$exam$r$, $r${"examHubId":"b2c3dd79-15af-5707-b629-f351cd4f1357","kind":"mock","code":"112-E3","year":112}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:b2c3dd79-15af-5707-b629-f351cd4f1357$r$);

-- Exam hub (DRAFT until Wei approves the preview; not grade-scoped, mock).
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$b2c3dd79-15af-5707-b629-f351cd4f1357$r$::uuid, $r$112 新竹區聯合模擬考英文$r$, $r$senior$r$, $r$$r$, 0, $r$模擬考$r$, 72, NULL, NULL, $r$published$r$, $r$112 新竹區聯合模擬考英文：53 題（單選 48、多選 1、填空 1、翻譯 2、作文 1），限時 100 分鐘，自動計分滿分 72 分，翻譯每題另計 4 分，作文 20 分不計分，請對照評分原則自評。答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel":"senior","schoolName":"","grade":0,"subject":"英文","examNumber":"模擬考","kind":"mock","code":"112-E3","year":112,"organizer":"新竹區高級中等學校 112 學年度學科能力測驗聯合模擬考試","examDate":"","chapters":[],"units":[],"vocabularyRange":[],"questionTypes":["essay","fill","multiple","single","translation"],"difficulty":"normal","timeLimitSeconds":6000}$r$::jsonb, $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$b2c3dd79-15af-5707-b629-f351cd4f1357$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A South African entrepreneur began a rhino breeding project decades ago and so far has ______ to increase his stock of the animals.$r$, $r$["admitted","dared","surrendered","managed"]$r$::jsonb, $r$["managed"]$r$::jsonb, $r$正確答案：(D)managed。
解析：考動詞。一位南非企業家幾十年前開始了一個犀牛飼養計畫，並已設法增加犀牛的數量。(A)承認 (B)膽敢 (C)投降 (D)設法$r$, $r${"paperNumber":1,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$879f049a924186acaa5c92f6310af2cac3867d03ac6e60deb4163239116631b0$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$879f049a924186acaa5c92f6310af2cac3867d03ac6e60deb4163239116631b0$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In a study that examined the effects of extreme ______ and deprivation on physical and mental health, an athlete volunteered to live in solitude in a cave 70 meters deep for three weeks.$r$, $r$["inhabitant","hostility","isolation","indifference"]$r$::jsonb, $r$["isolation"]$r$::jsonb, $r$正確答案：(C)isolation。
解析：考名詞。在一項探索極端孤立和剝奪對身體和心理健康影響的科學研究中，有一位運動員自願生活在一個 70 公尺深的洞穴中三個禮拜。(A)居民 (B)敵意 (C)孤立 (D)冷漠$r$, $r${"paperNumber":2,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$328774df0d5e0623f47a3a9993314bd57e4d3bbaed7b24effd3cd505c530a22b$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$328774df0d5e0623f47a3a9993314bd57e4d3bbaed7b24effd3cd505c530a22b$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Scientists have discovered that plants emit sounds when they are stressed, but the sounds are at too high a ______ for the human ear to pick up.$r$, $r$["foundation","frequency","framework","feedback"]$r$::jsonb, $r$["frequency"]$r$::jsonb, $r$正確答案：(B)frequency。
解析：考名詞。科學家們發現植物在遭受壓力時會發出聲音，但這些聲音的頻率太高，人耳無法聽到。(A)基礎 (B)頻率 (C)架構 (D)反饋$r$, $r${"paperNumber":3,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$ade9841aa79cdb38cb43bb434661729ccb79d0706da58e67f8195e831c1ca6db$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ade9841aa79cdb38cb43bb434661729ccb79d0706da58e67f8195e831c1ca6db$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A team of researchers found that forgetting no-longer-relevant information is beneficial as it keeps the brain working ______.$r$, $r$["smoothly","roughly","generally","primarily"]$r$::jsonb, $r$["smoothly"]$r$::jsonb, $r$正確答案：(A)smoothly。
解析：考副詞。一個研究團隊發現大腦遺忘不再相關的信息對大腦有益，因為這能使大腦運作順暢。(A)順暢地 (B)粗略地 (C)一般地 (D)主要地$r$, $r${"paperNumber":4,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$6f14655c82643fc40cc988d2f7cbb4f340526af788e1590d4babd7c66865ae4f$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6f14655c82643fc40cc988d2f7cbb4f340526af788e1590d4babd7c66865ae4f$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Despite the beauty of the emerging buds signaling the arrival of spring, many people ______ this annual phenomenon due to the seasonal allergies it brings, such as hay fever.$r$, $r$["extend","cripple","dread","deserve"]$r$::jsonb, $r$["dread"]$r$::jsonb, $r$正確答案：(C)dread。
解析：考動詞。雖然在春天看著花苞露出細緻的花瓣賞心悅目，但有些人因為伴隨春天而來的季節性過敏例如花粉症，而對於每年這個時期感到害怕。(A)延伸 (B)削弱 (C)害怕 (D)應得$r$, $r${"paperNumber":5,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$c98bdc1d7926f3a11d8e9336a795fa4f699480c42527662f7da143b9629e9b96$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c98bdc1d7926f3a11d8e9336a795fa4f699480c42527662f7da143b9629e9b96$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$This species of bird is becoming increasingly ______, so a new law to protect these birds is to be introduced to prevent them from becoming extinct.$r$, $r$["realistic","rare","exclusive","intense"]$r$::jsonb, $r$["rare"]$r$::jsonb, $r$正確答案：(B)rare。
解析：考形容詞。這品種的鳥類已經愈來愈稀少，所以政府打算推出一項新法來保護這些鳥類以免他們瀕臨滅絕。(A)實際的 (B)少見的 (C)專用的 (D)強烈的$r$, $r${"paperNumber":6,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$afbece7d8667269991e672f44f5312b93c336f2bb9887df2a8f203f0283b67bf$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$afbece7d8667269991e672f44f5312b93c336f2bb9887df2a8f203f0283b67bf$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The National Federation of Teachers Unions is urging the government to abandon its bilingual nation policy for Taiwan by 2030, for this plan ______ with Taiwan’s test-oriented system.$r$, $r$["corresponds","cooperates","coincides","clashes"]$r$::jsonb, $r$["clashes"]$r$::jsonb, $r$正確答案：(D)clashes。
解析：考動詞。教師聯盟正敦促政府在 2030 年之前放棄雙語教育政策，因為這個計畫與臺灣的考試導向制度有衝突。(A)相符 (B)合作 (C)一致 (D)牴觸$r$, $r${"paperNumber":7,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$6fa42954b67ddaccf0b86db59ab9ce3d21d834240ef5ce0159fa2a3f6fd30e3f$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6fa42954b67ddaccf0b86db59ab9ce3d21d834240ef5ce0159fa2a3f6fd30e3f$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Before deciding on the purchase, Ken conducted a thorough ______ of the car, examining its exterior as well as its interior, leaving no detail unnoticed.$r$, $r$["inspection","introduction","invasion","indication"]$r$::jsonb, $r$["inspection"]$r$::jsonb, $r$正確答案：(A)inspection。
解析：考名詞。在決定購買之前，Ken 對車子的外觀與內裝做了仔細的檢查，沒有漏掉任何細節。(A)檢查 (B)介紹 (C)入侵 (D)跡象$r$, $r${"paperNumber":8,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$cc3e20d7f4a0f77adfcfed1d6d213763c74a8408d8c7c36ac98fb51177eab906$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cc3e20d7f4a0f77adfcfed1d6d213763c74a8408d8c7c36ac98fb51177eab906$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$On the night before the piano recital, Jane practiced ______, playing the same piece over and over again until she mastered it.$r$, $r$["collectively","continuously","conservatively","consistently"]$r$::jsonb, $r$["continuously"]$r$::jsonb, $r$正確答案：(B)continuously。
解析：考副詞。在鋼琴演奏會前一晚，Jane 持續練習鋼琴，一再地彈同一首曲子直到精熟。(A)共同地 (B)持續地 (C)保守地 (D)始終如一地$r$, $r${"paperNumber":9,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$15a2b71c5a1f242f0ea76a1403c11de97dee7ca6e796a159b34e6fe13bb06dde$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$15a2b71c5a1f242f0ea76a1403c11de97dee7ca6e796a159b34e6fe13bb06dde$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$詞彙題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$With her morning swim ______ disrupted by the pandemic, Lisa, in her 60s, took to weight training and has participated in several competitions so far.$r$, $r$["response","route","routine","resort"]$r$::jsonb, $r$["routine"]$r$::jsonb, $r$正確答案：(C)routine。
解析：考名詞。在疫情打斷她每天早上的游泳鍛鍊後，六十多歲的 Lisa 開始練習舉重，而且甚至參加了舉重比賽。(A)回應 (B)路線 (C)例行公事 (D)渡假勝地$r$, $r${"paperNumber":10,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"1-10","section":"詞彙題"}$r$::jsonb, $r$093dc52092abc2dbbf41ad7b1239fc88988826addc417f98c2653345e26bd2fc$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$093dc52092abc2dbbf41ad7b1239fc88988826addc417f98c2653345e26bd2fc$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
While it is common for the public to visit temples, many still remain uncertain about the proper way to worship. Often, people simply enter the temple and light incense without much consideration. However, there are some specific protocols and 11. for worshiping in temples.

One of them is following the principle of “Left Honored, Right Inferior.” When looking out from the temple, the doors on both sides are respectively called “Dragon Gate” and “Tiger Gate.” Entering through the Dragon Gate is believed to enable the worshipper to 12. the auspicious power of the dragon to ward off evil and invite good fortune. Exiting through the Tiger Gate channels the formidable energy of the tiger to suppress malevolent forces, 13. a rebirth or renewal. Besides observing the direction, one can also pay attention to the ornamentation on the walls beside the gates. Dragon gates often feature auspicious dragon sculptures, while tiger gates are 14. fierce tiger depictions.

By observing this custom and paying attention to the symbolic decorations, one can engage in worship 15. respect and invite positive energy. To demonstrate a devout attitude, you cannot never be too careful during temple visits.

However, there are some specific protocols and 11. for worshiping in temples.$r$, $r$["regulations","trials","etiquettes","adjustments"]$r$::jsonb, $r$["etiquettes"]$r$::jsonb, $r$正確答案：(C)etiquettes。
解析：(A)規則；條例 (B)試驗；審判 (C)禮儀；規矩 (D)調整；適應。此題考單字文意，故選(C)。$r$, $r${"paperNumber":11,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$f31fcd594f13df549866d4d939a5c4944b2e0dd33d067fe882fa507e6cd7eb82$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f31fcd594f13df549866d4d939a5c4944b2e0dd33d067fe882fa507e6cd7eb82$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
While it is common for the public to visit temples, many still remain uncertain about the proper way to worship. Often, people simply enter the temple and light incense without much consideration. However, there are some specific protocols and 11. for worshiping in temples.

One of them is following the principle of “Left Honored, Right Inferior.” When looking out from the temple, the doors on both sides are respectively called “Dragon Gate” and “Tiger Gate.” Entering through the Dragon Gate is believed to enable the worshipper to 12. the auspicious power of the dragon to ward off evil and invite good fortune. Exiting through the Tiger Gate channels the formidable energy of the tiger to suppress malevolent forces, 13. a rebirth or renewal. Besides observing the direction, one can also pay attention to the ornamentation on the walls beside the gates. Dragon gates often feature auspicious dragon sculptures, while tiger gates are 14. fierce tiger depictions.

By observing this custom and paying attention to the symbolic decorations, one can engage in worship 15. respect and invite positive energy. To demonstrate a devout attitude, you cannot never be too careful during temple visits.

Entering through the Dragon Gate is believed to enable the worshipper to 12. the auspicious power of the dragon to ward off evil and invite good fortune.$r$, $r$["take over","turn to","build on","tap into"]$r$::jsonb, $r$["tap into"]$r$::jsonb, $r$正確答案：(D)tap into。
解析：(A)接管；接手 (B)（尤指因不開心）開始使用不好之物 (C)以…當基礎 (D)使用…以獲得好結果。此題考相關片語的搭配，根據文意據信從龍門進入可以借助龍的祥瑞之氣以招福避邪。$r$, $r${"paperNumber":12,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$4b5607ec7e0ef1309477f3d7ef73593f270f437988e1fa617c0acdc5e2ee6c1a$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4b5607ec7e0ef1309477f3d7ef73593f270f437988e1fa617c0acdc5e2ee6c1a$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
While it is common for the public to visit temples, many still remain uncertain about the proper way to worship. Often, people simply enter the temple and light incense without much consideration. However, there are some specific protocols and 11. for worshiping in temples.

One of them is following the principle of “Left Honored, Right Inferior.” When looking out from the temple, the doors on both sides are respectively called “Dragon Gate” and “Tiger Gate.” Entering through the Dragon Gate is believed to enable the worshipper to 12. the auspicious power of the dragon to ward off evil and invite good fortune. Exiting through the Tiger Gate channels the formidable energy of the tiger to suppress malevolent forces, 13. a rebirth or renewal. Besides observing the direction, one can also pay attention to the ornamentation on the walls beside the gates. Dragon gates often feature auspicious dragon sculptures, while tiger gates are 14. fierce tiger depictions.

By observing this custom and paying attention to the symbolic decorations, one can engage in worship 15. respect and invite positive energy. To demonstrate a devout attitude, you cannot never be too careful during temple visits.

Exiting through the Tiger Gate channels the formidable energy of the tiger to suppress malevolent forces, 13. a rebirth or renewal.$r$, $r$["symbolizing","symbolized","to symbolize","having symbolized"]$r$::jsonb, $r$["symbolizing"]$r$::jsonb, $r$正確答案：(A)symbolizing。
解析：此格考非限定形容詞子句改為的分詞片語。原句為 Exiting through the Tiger Gate channels the formidable energy of the tiger to suppress malevolent forces, which symbolizes a rebirth or renewal.$r$, $r${"paperNumber":13,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$5be9e4bd86c50940222e161263a0e8b0e2d4d0a58e9895a045562382f10fe138$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5be9e4bd86c50940222e161263a0e8b0e2d4d0a58e9895a045562382f10fe138$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
While it is common for the public to visit temples, many still remain uncertain about the proper way to worship. Often, people simply enter the temple and light incense without much consideration. However, there are some specific protocols and 11. for worshiping in temples.

One of them is following the principle of “Left Honored, Right Inferior.” When looking out from the temple, the doors on both sides are respectively called “Dragon Gate” and “Tiger Gate.” Entering through the Dragon Gate is believed to enable the worshipper to 12. the auspicious power of the dragon to ward off evil and invite good fortune. Exiting through the Tiger Gate channels the formidable energy of the tiger to suppress malevolent forces, 13. a rebirth or renewal. Besides observing the direction, one can also pay attention to the ornamentation on the walls beside the gates. Dragon gates often feature auspicious dragon sculptures, while tiger gates are 14. fierce tiger depictions.

By observing this custom and paying attention to the symbolic decorations, one can engage in worship 15. respect and invite positive energy. To demonstrate a devout attitude, you cannot never be too careful during temple visits.

Dragon gates often feature auspicious dragon sculptures, while tiger gates are 14. fierce tiger depictions.$r$, $r$["decorated with","composed of","accompanied by","provided with"]$r$::jsonb, $r$["decorated with"]$r$::jsonb, $r$正確答案：(A)decorated with。
解析：(A)裝飾有 (B)由…組成；構成 (C)伴隨著 (D)提供。此題考相關片語的搭配，根據文意虎門上裝飾有凶猛的虎的圖案。$r$, $r${"paperNumber":14,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$a763583a99cafe82a874263281d247936847144a54c1e6dcffdea807f7311681$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a763583a99cafe82a874263281d247936847144a54c1e6dcffdea807f7311681$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-15 題】
While it is common for the public to visit temples, many still remain uncertain about the proper way to worship. Often, people simply enter the temple and light incense without much consideration. However, there are some specific protocols and 11. for worshiping in temples.

One of them is following the principle of “Left Honored, Right Inferior.” When looking out from the temple, the doors on both sides are respectively called “Dragon Gate” and “Tiger Gate.” Entering through the Dragon Gate is believed to enable the worshipper to 12. the auspicious power of the dragon to ward off evil and invite good fortune. Exiting through the Tiger Gate channels the formidable energy of the tiger to suppress malevolent forces, 13. a rebirth or renewal. Besides observing the direction, one can also pay attention to the ornamentation on the walls beside the gates. Dragon gates often feature auspicious dragon sculptures, while tiger gates are 14. fierce tiger depictions.

By observing this custom and paying attention to the symbolic decorations, one can engage in worship 15. respect and invite positive energy. To demonstrate a devout attitude, you cannot never be too careful during temple visits.

By observing this custom and paying attention to the symbolic decorations, one can engage in worship 15. respect and invite positive energy.$r$, $r$["for","with","via","in"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(B)with。
解析：(A)為了 (B)有著 (C)藉由 (D)在…裡面。此題考介系詞，根據文意透過遵守這項習俗並注意象徵性的裝飾，我們可以在拜拜時保有一顆虔誠的心。$r$, $r${"paperNumber":15,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"11-15","section":"綜合測驗"}$r$::jsonb, $r$3393aae66e1a6816f8cd4ea7b3be8cd1962c4276303b5db5c9c9e0a01f09b287$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3393aae66e1a6816f8cd4ea7b3be8cd1962c4276303b5db5c9c9e0a01f09b287$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Learning new course material is a challenge that students face every semester. Many students 16. traditional study methods like repetitive studying and re-reading notes or textbooks, believing that reviewing the same material repeatedly is the best way to retain information. However, research has indicated that there are more effective methods for long-term retention and successful retrieval of information.

One of the most powerful learning strategies to improve the retention and retrieval of information is retrieval practice. Retrieval practice involves actively recalling information from memory without consulting course materials, followed by a 17. accuracy check. The accuracy check must be done after the active recall, as it helps students identify the areas they need to improve.

To use retrieval practice, students can 18. methods such as making practice tests or flashcards, covering lecture slides to recall information, or focusing on the types of questions that will be on the exam. By incorporating such retrieval practice into their study routines, students can significantly improve their exam performance and long-term retention of course materials.

However, many students find retrieval practice uncomfortable and challenging. They may feel they are not learning the material when they get answers wrong. On the contrary, when they read and re-read the material, there is a(n) 19. of mastery. To change this, teachers must constantly remind students that repetitive studying doesn’t involve the cognitive process that exams require, 20. retrieval practice reinforces neural pathways associated with learned information, leading to more permanent memory.

Many students 16. traditional study methods like repetitive studying and re-reading notes or textbooks, believing that reviewing the same material repeatedly is the best way to retain information.$r$, $r$["make up","jot down","rely on","put forward"]$r$::jsonb, $r$["rely on"]$r$::jsonb, $r$正確答案：(C)rely on。
解析：(A)編造 (B)寫下 (C)依靠 (D)撥快。此格考動詞片語，根據前後文意，最適合的語意是：「依靠」，故選(C)。$r$, $r${"paperNumber":16,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$b6332f40b6fe26393d8bdb6be440b8ba80ef0c641e7c9d8202c59415cbd189ba$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b6332f40b6fe26393d8bdb6be440b8ba80ef0c641e7c9d8202c59415cbd189ba$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Learning new course material is a challenge that students face every semester. Many students 16. traditional study methods like repetitive studying and re-reading notes or textbooks, believing that reviewing the same material repeatedly is the best way to retain information. However, research has indicated that there are more effective methods for long-term retention and successful retrieval of information.

One of the most powerful learning strategies to improve the retention and retrieval of information is retrieval practice. Retrieval practice involves actively recalling information from memory without consulting course materials, followed by a 17. accuracy check. The accuracy check must be done after the active recall, as it helps students identify the areas they need to improve.

To use retrieval practice, students can 18. methods such as making practice tests or flashcards, covering lecture slides to recall information, or focusing on the types of questions that will be on the exam. By incorporating such retrieval practice into their study routines, students can significantly improve their exam performance and long-term retention of course materials.

However, many students find retrieval practice uncomfortable and challenging. They may feel they are not learning the material when they get answers wrong. On the contrary, when they read and re-read the material, there is a(n) 19. of mastery. To change this, teachers must constantly remind students that repetitive studying doesn’t involve the cognitive process that exams require, 20. retrieval practice reinforces neural pathways associated with learned information, leading to more permanent memory.

Retrieval practice involves actively recalling information from memory without consulting course materials, followed by a 17. accuracy check.$r$, $r$["simultaneous","prior","disruptive","subsequent"]$r$::jsonb, $r$["subsequent"]$r$::jsonb, $r$正確答案：(D)subsequent。
解析：(A)同時的 (B)在前的 (C)引起混亂的 (D)接著的。此格考形容詞，根據後文意「準確性檢查必須在積極回憶後才能進行」，最適合的語意是：「接著的」，故選(D)。$r$, $r${"paperNumber":17,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$445f196c392d1e0c16e20510d05676fcc83898f3cfb79ec249f1131648e8d03b$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$445f196c392d1e0c16e20510d05676fcc83898f3cfb79ec249f1131648e8d03b$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Learning new course material is a challenge that students face every semester. Many students 16. traditional study methods like repetitive studying and re-reading notes or textbooks, believing that reviewing the same material repeatedly is the best way to retain information. However, research has indicated that there are more effective methods for long-term retention and successful retrieval of information.

One of the most powerful learning strategies to improve the retention and retrieval of information is retrieval practice. Retrieval practice involves actively recalling information from memory without consulting course materials, followed by a 17. accuracy check. The accuracy check must be done after the active recall, as it helps students identify the areas they need to improve.

To use retrieval practice, students can 18. methods such as making practice tests or flashcards, covering lecture slides to recall information, or focusing on the types of questions that will be on the exam. By incorporating such retrieval practice into their study routines, students can significantly improve their exam performance and long-term retention of course materials.

However, many students find retrieval practice uncomfortable and challenging. They may feel they are not learning the material when they get answers wrong. On the contrary, when they read and re-read the material, there is a(n) 19. of mastery. To change this, teachers must constantly remind students that repetitive studying doesn’t involve the cognitive process that exams require, 20. retrieval practice reinforces neural pathways associated with learned information, leading to more permanent memory.

To use retrieval practice, students can 18. methods such as making practice tests or flashcards, covering lecture slides to recall information, or focusing on the types of questions that will be on the exam.$r$, $r$["reverse","employ","oversee","prescribe"]$r$::jsonb, $r$["employ"]$r$::jsonb, $r$正確答案：(B)employ。
解析：(A)推翻 (B)使用 (C)監管 (D)規定。此格考動詞，根據前後文意，此句的意思是學生可以使用下列所述的提取練習方法，最適合的語意是：「使用」，故選(B)。$r$, $r${"paperNumber":18,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$10cb81e105e0f36ba4ad09f7b76402664f8408716ea82aafcb1fa1de5c4d3952$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$10cb81e105e0f36ba4ad09f7b76402664f8408716ea82aafcb1fa1de5c4d3952$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Learning new course material is a challenge that students face every semester. Many students 16. traditional study methods like repetitive studying and re-reading notes or textbooks, believing that reviewing the same material repeatedly is the best way to retain information. However, research has indicated that there are more effective methods for long-term retention and successful retrieval of information.

One of the most powerful learning strategies to improve the retention and retrieval of information is retrieval practice. Retrieval practice involves actively recalling information from memory without consulting course materials, followed by a 17. accuracy check. The accuracy check must be done after the active recall, as it helps students identify the areas they need to improve.

To use retrieval practice, students can 18. methods such as making practice tests or flashcards, covering lecture slides to recall information, or focusing on the types of questions that will be on the exam. By incorporating such retrieval practice into their study routines, students can significantly improve their exam performance and long-term retention of course materials.

However, many students find retrieval practice uncomfortable and challenging. They may feel they are not learning the material when they get answers wrong. On the contrary, when they read and re-read the material, there is a(n) 19. of mastery. To change this, teachers must constantly remind students that repetitive studying doesn’t involve the cognitive process that exams require, 20. retrieval practice reinforces neural pathways associated with learned information, leading to more permanent memory.

On the contrary, when they read and re-read the material, there is a(n) 19. of mastery.$r$, $r$["illusion","ideology","fraud","syndrome"]$r$::jsonb, $r$["illusion"]$r$::jsonb, $r$正確答案：(A)illusion。
解析：(A)錯覺 (B)意識形態 (C)詐欺 (D)症狀。此格考名詞，根據前後文意，最適合的語意是：「錯覺」，故選(A)。$r$, $r${"paperNumber":19,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$74ed97fb986712472bfc3aa9e2c0b26b8a6b813720c605b06e2643093e702f08$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$74ed97fb986712472bfc3aa9e2c0b26b8a6b813720c605b06e2643093e702f08$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$綜合測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-20 題】
Learning new course material is a challenge that students face every semester. Many students 16. traditional study methods like repetitive studying and re-reading notes or textbooks, believing that reviewing the same material repeatedly is the best way to retain information. However, research has indicated that there are more effective methods for long-term retention and successful retrieval of information.

One of the most powerful learning strategies to improve the retention and retrieval of information is retrieval practice. Retrieval practice involves actively recalling information from memory without consulting course materials, followed by a 17. accuracy check. The accuracy check must be done after the active recall, as it helps students identify the areas they need to improve.

To use retrieval practice, students can 18. methods such as making practice tests or flashcards, covering lecture slides to recall information, or focusing on the types of questions that will be on the exam. By incorporating such retrieval practice into their study routines, students can significantly improve their exam performance and long-term retention of course materials.

However, many students find retrieval practice uncomfortable and challenging. They may feel they are not learning the material when they get answers wrong. On the contrary, when they read and re-read the material, there is a(n) 19. of mastery. To change this, teachers must constantly remind students that repetitive studying doesn’t involve the cognitive process that exams require, 20. retrieval practice reinforces neural pathways associated with learned information, leading to more permanent memory.

To change this, teachers must constantly remind students that repetitive studying doesn’t involve the cognitive process that exams require, 20. retrieval practice reinforces neural pathways associated with learned information, leading to more permanent memory.$r$, $r$["whether","while","unless","since"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(B)while。
解析：(A)是否 (B)然而 (C)除非 (D)因為。此格考連接詞，根據前後文意，最適合的語意是：「然而」，故選(B)。$r$, $r${"paperNumber":20,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"16-20","section":"綜合測驗"}$r$::jsonb, $r$18d6f8d7e3b8206a1db7a11a335c6a8c24c36c17d8b42149b37f688d9330a31b$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$18d6f8d7e3b8206a1db7a11a335c6a8c24c36c17d8b42149b37f688d9330a31b$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$文意選填$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
For centuries, people have savored pretzels as a pastry that can be either sweet or savory. Despite their original knot-like shape, pretzels nowadays come in a diverse array of shapes and 21.. Some taste soft and fluffy, and others are hard and crisp like crackers. It is believed that pretzels originated in 610. At that time, a monk from Italy came up with pretiola to 22. his students to study harder. It was a snack made by rolling bread dough into long ropes and then twisting them into two loops. The monk saw pretiola as hands 23. in prayer over the chest. Pretiola consisted of basic 24. such as flour, salt, and water. For this reason, they became a 25. food choice during the month of Lent, when meat, dairy, and eggs were strictly forbidden. As a result, their popularity 26., and they spread throughout Europe, finally reaching Germany, where they evolved into what we now know as pretzels. It was after German immigrants introduced them to Pennsylvania in the 1700s that pretzels 27. the world. Today, the worldwide pretzel industry has a value of nearly US$500 million!

Pretzels are taken as a good-luck symbol in parts of Europe. On New Year’s Day, it used to be customary for German children to wear necklaces made of pretzels. In Swiss, the interconnected loops of the pretzel are a representation of 28. love. This symbol is the source of the phrase “tying the knot.”

These days, pretzels are available in an extensive range of flavors. They can be salted, dipped in chocolate, topped with nuts and seeds, or served with cheese 29.. They can also be found in a multitude of shapes, ranging from pretzel sticks to heart-shaped pretzels. Some even 30. letters! Pretzels have truly come a long way from their humble Italian beginnings. So don’t go tying yourself in knots over them; grab some pretzels and dig in!

Despite their original knot-like shape, pretzels nowadays come in a diverse array of shapes and 21. .$r$, $r$["motivate","spread","eternal","crossed","took over","surged","textures","suitable","ingredients","resemble"]$r$::jsonb, $r$["textures"]$r$::jsonb, $r$正確答案：(G)textures。
解析：此句要求填入名詞。根據下一句：椒鹽捲餅有些嘗起來鬆軟，而有些則像蘇打餅乾一樣硬脆脆的，故選(G)。詞彙選項：(A)鼓勵 (B)抹醬 (C)永恆的 (D)交叉 (E)接管；征服 (F)高漲 (G)質地 (H)適合的 (I)成分 (J)相似。$r$, $r${"paperNumber":21,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"21-30","section":"文意選填"}$r$::jsonb, $r$430683f7e6354b19106b8e977ebc11cf8b09e3ddcf17ee7486a9826a69e6200f$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$430683f7e6354b19106b8e977ebc11cf8b09e3ddcf17ee7486a9826a69e6200f$r$);
