-- TOEIC Part 5 drills from Chris Lin class handouts (2021), per lesson plan
-- ~/workspace/proactivity/toeic-lesson-plan-2026-12-09.md §2 (Units 1-10, approved 2026-12-09).
-- COUNT RECONCILIATION: the plan quotes 181 grammar + 20 vocab = 201 raw questions.
-- This file imports 197: mock Q23 excluded (options C/D both 'initiative'), and 3
-- tense-voice items excluded (duplicates of participle-gerund items, kept once there).
-- Unit 11 (ReadingTest 1-6) is NOT imported: Wei has not chosen an option yet.
-- TOEIC Part 5 grammar drills from Chris Lin class handouts (2021).
-- Source files (Google Drive folder 多益專區, teacher handouts by Chris Lin):
--   50題 文法綜合模擬考題.pdf / Chris 假設語態考題.pdf / Chris連接副詞統整.pdf /
--   Chris易混淆詞分詞動名詞考法.pdf / Chris 介係詞考題.pdf / Chris 時態語態考題大統整.pdf /
--   Chris易混淆詞.pdf / Chris多益精選單字題.pdf / 各類代名詞考題.pdf / 精選難的詞性考題20題.pdf
-- All questions, options and answers come from those files, except:
--   * 50題 文法綜合模擬考題.pdf has NO answer key in the file (answers were via
--     Facebook DM). Its key was solved from grammar rules; Q45 is a judgment call
--     (would have gone vs was going) and is flagged in the teaching module.
--   * Q23 of that mock is EXCLUDED: options (C) and (D) are both 'initiative' in the source.
--   * Q10 of that mock: the printed blank sits after 'have'; moved to after 'of'
--     (several customers of ______ have recently moved) so the sentence is grammatical.
--   * 3 questions in 時態語態 duplicate 分詞與動名詞 items; kept once (in 分詞與動名詞).
--   * vocab-questions Q10: source key says A (number); corrected to B (fraction) —
--     'only a fraction of the population' is the natural collocation; 'only a number of'
--     is unidiomatic with 'only'.
-- Stored as reading_passages (category 'grammar', TOEIC sort_order 13-22) so the
-- existing reading API/UI (modes, submit, history, mistake book) works with zero new
-- server code. Scores are raw counts only; nothing converts to a TOEIC score.
-- Non-official: not affiliated with ETS. Idempotent (WHERE NOT EXISTS guards).

-- Unit 1: 時態與語態 (18 題，來源：07-tense-voice-chris.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$時態與語態$r$, $r$【單元導讀】本單元訓練時態與語態的判斷：先找時間標記（recently、yesterday、next week、over the past week），再看主詞是主動還是被動。

【現在完成式：沒有明確過去時間點】
recently、ever since、over the past week 等標記，搭配 have/has + 過去分詞；若動作持續進行，用 have/has been + V-ing。
例：The price of gold has stabilized at $1,300 per ounce over the past week, yet most financial experts agree that it is likely to rise due to a lack of investor confidence in the stock market.

【被動語態：be + 過去分詞】
主詞是動作的承受者時用被動，常見 must be + p.p.、will be + p.p.，by 後面接執行者。
例：The delegation will depart from the embassy at 9 A.M. and will be accompanied to the airport by the Minister of Sports.

【if / as soon as 子句用現在式表未來】
條件句與時間副詞子句談未來時，子句用現在式，主句才用未來式。
例：If the shuttle bus leaves before you get into the station, we can arrange for someone to pick you up.

【明確過去時間用過去式】
yesterday、when + 過去式等明確過去標記，動詞用過去式，不用完成式。
例：Businesses on Ellory Avenue closed early yesterday to allow work crews to repave the street.

【常見陷阱】
・if 子句誤用未來式（條件句的子句要用現在式表未來）。
・看到 by 就選被動，忽略主詞其實是主動者。
・over the past week、recently 誤配現在式或過去式。
・被動語態漏掉 be 動詞，只寫過去分詞。

【應考技巧】
・先圈出時間標記：yesterday 用過去式，next week 用未來式，over the past week 用完成式。
・看到 by + 人，先檢查主詞是不是被動作的對象。
・if、as soon as、when 子句裡不要用 will。$r$, $r$normal$r$, 13
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$The business association ______ the dramatic rise in sales to population growth.$r$, $r$["was attributed", "attributing", "attribute", "has attributed"]$r$::jsonb, $r$has attributed$r$, $r$本句沒有明確的過去時間點，且強調到目前為止的結果，用現在完成式 has attributed；was attributed 是被動語態，協會是主動歸因者，語態錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Natural Living Spa takes every step ______ the quality of our services by listening to customer feedback.$r$, $r$["improves", "will improve", "improved", "to improve"]$r$::jsonb, $r$to improve$r$, $r$takes every step to improve… 表示目的「採取措施以提升品質」，目的要用不定詞 to improve；will improve 是未來式，不能接在 step 後面表目的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$If the shuttle bus ______ before you get into the station, we can arrange for someone to pick you up.$r$, $r$["leaving", "was leaving", "left", "leaves"]$r$::jsonb, $r$leaves$r$, $r$if 條件子句談未來事件要用現在式代替未來式，所以選 leaves；left 是過去式，was leaving 是過去進行式，都不能用在條件子句表未來。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$A dinner and seminar ______ by the International Association of Businesswomen will be held at the New Delhi Hotel.$r$, $r$["sponsored", "sponsors", "was sponsored", "sponsoring"]$r$::jsonb, $r$sponsored$r$, $r$dinner and seminar sponsored by… 是省略關係代名詞的被動分詞片語，晚宴是「被贊助」的，故用過去分詞 sponsored；sponsoring 是主動分詞，語意顛倒。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Most of our investors are ______ about the possibility of inflation rising at a faster rate.$r$, $r$["concerns", "concerning", "concerned", "to concern"]$r$::jsonb, $r$concerned$r$, $r$be concerned about 是固定搭配，形容詞 concerned 表示「擔心的」；concerning 是分詞，不能放在 be 動詞後面作主詞補語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$The completed progress report must be ______ to Ms. Weaver by Tuesday no later than 7 P.M.$r$, $r$["submitting", "submitted", "to submit", "submission"]$r$::jsonb, $r$submitted$r$, $r$must be submitted 是情態動詞被動式，報告是「被提交」的，故用過去分詞 submitted；submitting 是主動分詞，語態錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Mineral Designs, a local manufacturer, ______ its line of jewelry products for the domestic market beginning next week.$r$, $r$["had been expanding", "will be expanding", "is expanding", "should be expanded"]$r$::jsonb, $r$will be expanding$r$, $r$beginning next week 表示未來，且 expand 是持續進行的動作，用未來進行式 will be expanding；is expanding 是現在進行式，不能搭配 next week 表未來。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Because the boardroom is being painted, the meeting this afternoon will ______ in the conference room on the fourth floor.$r$, $r$["have held", "be holding", "hold", "be held"]$r$::jsonb, $r$be held$r$, $r$will be held 是未來式被動語態，會議是「被舉行」的；be holding 是主動語態，會議不能自己舉行，語態錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Ever since Mr. Derrick joined the staff, Mr. Zapata and Ms. Coleman have ______ the marketing team for its excellent results.$r$, $r$["to be praised", "praise", "been praising", "been praised"]$r$::jsonb, $r$been praising$r$, $r$Ever since… joined 表示從過去持續到現在的動作，用現在完成進行式 have been praising；been praised 是被動，會變成行銷團隊被讚美，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Liza Baley recently ______ positive reviews for her performance in Mike Keric’s new drama, Nightfall.$r$, $r$["receives", "was receiving", "is received", "received"]$r$::jsonb, $r$received$r$, $r$recently + 簡單過去式表示剛發生的事，且 review 是已完成的動作，用過去式 received；receives 是現在式，與 recently 的過去語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Businesses on Ellory Avenue ______ early yesterday to allow work crews to repave the street.$r$, $r$["are closed", "to close", "closing", "closed"]$r$::jsonb, $r$closed$r$, $r$early yesterday 是明確的過去時間點，要用過去式 closed；are closed 是現在式，時間不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Construction on a new wing at the Markunas Museum ______ as soon as additional funding has been arranged.$r$, $r$["has been resumed", "will resume", "was resumed", "to be resuming"]$r$::jsonb, $r$will resume$r$, $r$as soon as… has been arranged 是時間子句，主句談未來要用未來式 will resume；has been resumed 是現在完成被動，時態不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Akira Nakayama ______ delay the filming of his documentary in the rainforest when his equipment did not arrive on schedule.$r$, $r$["has to", "will have to", "having to", "had to"]$r$::jsonb, $r$had to$r$, $r$when his equipment did not arrive 是過去事件，過去的「不得不」要用 had to；has to 是現在式，時態不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$I trust that you have enjoyed the many benefits of belonging to the Drayton Fitness Center. According to our records, your membership ______ at the end of December.$r$, $r$["will expire", "expired", "to expire", "expiring"]$r$::jsonb, $r$will expire$r$, $r$at the end of December 是未來時間點，會員資格「將到期」，用未來式 will expire；expired 是過去式，時間不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$The training office at Delton Publishing ______ together a schedule of workshops for the coming year. We invite your suggestions for topics that you think would benefit you in the performance of your current job tasks.$r$, $r$["had put", "is putting", "have put", "were putting"]$r$::jsonb, $r$is putting$r$, $r$for the coming year 且句子描述目前正在進行的籌備工作，用現在進行式 is putting；have put 是完成式，主詞 the training office 是單數，have 也與主詞不一致。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$The delegation will depart from the embassy at 9 A.M. and ______ to the airport by the Minister of Sports.$r$, $r$["will accompany", "accompanied", "will be accompanied", "being accompanied"]$r$::jsonb, $r$will be accompanied$r$, $r$by the Minister of Sports 顯示被動語態，且出發時間是未來，用未來式被動 will be accompanied；will accompany 是主動語態，代表團不能自己陪同自己。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$Recently, those in supervisory positions ______ in more classes on positive leadership and employee motivation.$r$, $r$["would have registered", "are to be registering", "have been registering", "will have been registering"]$r$::jsonb, $r$have been registering$r$, $r$Recently + 現在完成進行式表示最近持續進行的動作，用 have been registering；would have registered 是假設語氣，與語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$The price of gold ______ at $1,300 per ounce over the past week, yet most financial experts agree that it is likely to rise due to a lack of investor confidence in the stock market.$r$, $r$["is stabilizing", "will have stabilized", "will be stabilizing", "has stabilized"]$r$::jsonb, $r$has stabilized$r$, $r$over the past week 是現在完成式的典型時間標記，表示到目前為止的狀態，用 has stabilized；is stabilizing 是現在進行式，無法搭配 over the past week 的完成語意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 13
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);

-- Unit 2: 假設語態 (10 題，來源：03-subjunctive-chris.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$假設語態$r$, $r$【單元導讀】本單元專練假設語氣與條件句：三種假設句的時態搭配（第一／第二／第三條件句），以及 Unless、倒裝、were to、混合條件句四個多益常考點。題目與答案出自 Chris《假設語態考題》10 題，解析按單元規劃 §3 全文採用。

【三種假設句，一張表記住】
第一條件句：有可能發生，if 子句現在式，主要子句 will + 原形動詞。第二條件句：現在不可能／假想，if 子句過去式，主要子句 would + 原形動詞。第三條件句：過去已經不可能，if 子句 had + 過去分詞，主要子句 would have + 過去分詞。
例：If it rains, we will stay home. / If I had money, I would travel. / If I had studied, I would have passed.

【Unless = if not】
Unless 後面接肯定句，意思等於 if not；主要子句講未來時用 will／won't，不要用 would。
例：Unless you promise, I won't take you.（= If you don't promise…）

【倒裝：if 省略，助動詞提前】
if 子句的 had／should／were 可以移到句首，省略 if。第三條件句倒裝用 Had，第二條件句倒裝用 Were，第一條件句倒裝用 Should；Would 不能倒裝。
例：Had we known…（= If we had known…）

【were to + 原形動詞】
比第二條件句更正式、更假想的語氣；多益考題裡 were to 是標準答案，was 在口語可以，但在考題裡不如 were to 正確。
例：If the CEO were to fire him, many staff would leave.

【混合條件句】
if 子句講過去，主要子句講現在的結果；或是 if 子句用 had + 過去分詞，主要子句用 could／would have + 過去分詞，意思一樣是「過去沒做到，所以當時沒幫上忙」。題目第 10 題就是這種。
例：If I had arrived early, I could have helped you with your job.

【常見陷阱】
・if 子句不放 will／would：看到 if + will／would，先懷疑。唯一的例外是 will 表示「願意」，多益幾乎不考。
・先看主要子句，再決定 if 子句：will → 現在式；would → 過去式；would have → had + 過去分詞。順序反過來想就對了。
・倒裝只認 Had／Should／Were：Had we known…、Should you need…、Were I you…，if 省略、助動詞提前。

【應考技巧】
・先找主句的助動詞：看到 would have 就知道是第三條件句，if 子句要用 had + 過去分詞。
・看到句首的 Had、Were、Should 加主詞，就是省略 if 的倒裝條件句。
・if 子句中出現 will 或 would 通常是錯的（除非表意願），先排除。$r$, $r$normal$r$, 14
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$If sales taxes go up again, the economic situation ______ from bad to worse.$r$, $r$["will go", "would go", "goes", "is going"]$r$::jsonb, $r$will go$r$, $r$答案 A（will go）。if 子句是 go up（現在式），講的是未來有可能發生的事 → 第一條件句，主要子句用 will go。would go 是第二條件句，要配過去式，不對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$We could solve this problem if we ______ to use another software.$r$, $r$["try", "have tried", "tried", "would try"]$r$::jsonb, $r$tried$r$, $r$答案 C（tried）。主要子句是 could solve，已經告訴你是第二條件句，if 子句要用過去式 tried。would try 不能放在 if 子句裡，這是多益最愛考的陷阱。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$If the pension policy ______ approved, there might have been a strike.$r$, $r$["is not", "was not", "had not", "had not been"]$r$::jsonb, $r$had not been$r$, $r$答案 D（had not been）。主要子句 might have been 是第三條件句，if 子句要用 had + 過去分詞；policy 是被批准，所以是被動 had not been approved。had not approved 是主動，意思變成「政策沒批准別人」，不對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$we will underestimate our expenses if we ______ overhead.$r$, $r$["neglect", "would neglect", "neglected", "will neglect"]$r$::jsonb, $r$neglect$r$, $r$答案 A（neglect）。主要子句 will underestimate → 第一條件句，if 子句用現在式 neglect。記住：if 子句裡面不放 will。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$If you ______ harder, you would have passed the exam.$r$, $r$["studied", "had studied", "have studied", "would study"]$r$::jsonb, $r$had studied$r$, $r$答案 B（had studied）。主要子句 would have passed → 第三條件句，if 子句用 had studied。studied 只是過去式，那是第二條件句，配不上 would have passed。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$______ we known about Mr.Vincent's tardiness, we would never have offered him a three-year contract.$r$, $r$["Should", "Had", "If", "Would"]$r$::jsonb, $r$Had$r$, $r$答案 B（Had）。主要子句 would never have offered → 第三條件句，if 子句是 had known；had 移到句首倒裝，省略 if：Had we known…。Should 是第一條件句的倒裝，Would 不能倒裝。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$If the CEO ______ fire the competent employee, many staff members would leave the company.$r$, $r$["were to", "were", "was to", "was"]$r$::jsonb, $r$were to$r$, $r$答案 A（were to）。would leave 是第二條件句，if 子句要用過去式；were to fire 是正式的假想用法，比 was 更正確。was 在口語可以，但在多益考題裡 were to 是標準答案。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Unless you promise to behave yourself, Johnny, I ______ take you to the movies this weekend.$r$, $r$["won't", "wouldn't", "couldn't", "don't"]$r$::jsonb, $r$won't$r$, $r$答案 A（won't）。Unless = if you don't promise，主要子句講未來 → won't。wouldn't 是第二條件句，條件不成立。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$If John ______ me for help, I believe I would definitely give him a hand.$r$, $r$["asking", "ask", "asks", "asked"]$r$::jsonb, $r$asked$r$, $r$答案 D（asked）。would give 是第二條件句，if 子句用過去式 asked。asks 是現在式，配 will 才對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$If I ______ early, I am sure I could have helped you with your job.$r$, $r$["arrived", "had arrived", "arrive", "have arrived"]$r$::jsonb, $r$had arrived$r$, $r$答案 B（had arrived）。主要子句 could have helped → 過去的事，if 子句用 had arrived（第三條件句／混合條件句）。arrived 只是過去式，配不上 could have helped。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 14
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);

-- Unit 3: 介係詞 (20 題，來源：06-preposition-chris.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$介係詞$r$, $r$【單元導讀】本單元訓練介係詞與連接詞的搭配：先看空格後面接的是名詞片語還是子句，再判斷時間、讓步、條件等語意關係。

【時間介係詞：for、until、within、before】
for 接一段時間（持續多久），until 接時間點（持續到何時），within 接一段時間（在期限內），before 接時間點（在……之前）。
例：The crew from the Facility Department will be at your workplace for 60 minutes, so you need to plan your time accordingly.

【讓步與例外：Despite、other than】
Despite 後接名詞片語表讓步，意思是「儘管」；other than 表「除了……之外」，用來排除某一項。
例：Despite his enthusiasm for the electric car, Mr. Jameson has failed to commercialize it thus far.

【介係詞 vs 連接詞：看後面接什麼】
介係詞後面接名詞片語（because of、during），連接詞後面接完整子句（since、when、as long as、after），先看空格後面的結構再選。
例：Since the price of the product is expected to increase, potential buyers should make their purchases soon.

【固定搭配：Under、Upon、from…to…】
under this warranty、upon arrival、from…to… 都是多益常見固定搭配，要整組記住，不要逐字翻譯。
例：Under this warranty, the manufacturer has obligations to repair any defective parts at no cost to the owner.

【常見陷阱】
・Despite 後面誤接子句（表讓步加子句要用 Even though）。
・Because of 後面誤接完整子句（接子句要用 Because 或 Since）。
・for、within、before 搞混時間長度與時間點。
・during 後面誤接子句（during 只接名詞片語）。

【應考技巧】
・先看空格後面是名詞還是子句：名詞找介係詞，子句找連接詞。
・看到 for、within、until、before，先判斷後面是時間長度還是時間點。
・固定搭配（under warranty、upon arrival、from…to…）直接整組背起來。$r$, $r$normal$r$, 15
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$The neighborhood coffee shop in Seattle is closed ______ March 5, for nearly two weeks in total.$r$, $r$["by", "until", "to", "in"]$r$::jsonb, $r$until$r$, $r$closed until March 5 表示「關閉到 3 月 5 日為止」，強調持續到某個時間點；by 只能表示「不遲於」，與「長達近兩週」的語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$The crew from the Facility Department will be at your workplace ______ 60 minutes, so you need to plan your time accordingly.$r$, $r$["at", "by", "for", "within"]$r$::jsonb, $r$for$r$, $r$for + 一段時間表示持續多久，for 60 minutes 指「停留 60 分鐘」；within 表示「在……之內」，at、by 都不能接時間長度。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$______ his enthusiasm for the electric car, Mr. Jameson has failed to commercialize it thus far.$r$, $r$["Other than", "Despite", "Unless", "Even though"]$r$::jsonb, $r$Despite$r$, $r$Despite + 名詞片語表示讓步「儘管熱情高漲」，與後面 failed 形成對比；Even though 後面要接子句，不能接名詞片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Applicants for openings at the city’s main mail processing center can complete a skills test on any weekday ______ the first Monday of each month.$r$, $r$["in place of", "by means of", "other than", "after which"]$r$::jsonb, $r$other than$r$, $r$other than 表示「除了……之外」，指每週任何一天都可測驗，唯獨每月第一個週一除外；in place of 是「代替」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Mr. Nawas served as the chairman of the board ______ the company’s period of strong growth.$r$, $r$["during", "when", "then", "only"]$r$::jsonb, $r$during$r$, $r$during + 名詞表示「在……期間」，during the company's period of strong growth 指在公司高速成長的時期；when 是連接詞，要接子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$It is expected that the price of local goods and services will rise ______ the gasoline tax takes effect.$r$, $r$["after", "through", "onto", "until"]$r$::jsonb, $r$after$r$, $r$after + 子句表示「在……之後」，汽油稅生效後價格才上漲；until 表示「直到」，語意相反。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Paul Roman’s album Tolanika Sunrise sold very many copies ______ three months of its debut last year.$r$, $r$["within", "before", "since", "while"]$r$::jsonb, $r$within$r$, $r$within three months 表示「在三個月內」，強調在期限內完成；since 後面要接時間點且多用於完成式，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$______ this warranty, the manufacturer has obligations to repair any defective parts at no cost to the owner.$r$, $r$["Under", "Through", "Across", "Among"]$r$::jsonb, $r$Under$r$, $r$Under this warranty 是固定搭配，表示「根據這份保固條款」；Through、Across、Among 都不能與 warranty 搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Staff members are asked to report any problems they encounter on the company’s new Web site ______ log-on issues and pages.$r$, $r$["such as", "on behalf of", "as a result", "instead"]$r$::jsonb, $r$such as$r$, $r$such as 用來舉例，後面接 log-on issues and pages 等例子；on behalf of 是「代表」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Carnival Restaurant’s new hours are ______10:00 A.M. to 7 P.M. every day.$r$, $r$["at", "from", "within", "before"]$r$::jsonb, $r$from$r$, $r$from 10:00 A.M. to 7 P.M. 是固定搭配，表示營業時間的起點；at、within、before 都不能與 to 搭配表示時段。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Employees who are working the night shift should park in the lot ______ the east side of Building M.$r$, $r$["along", "about", "except", "between"]$r$::jsonb, $r$along$r$, $r$along the east side 表示「沿著東側」，指停車場位於大樓東側一帶；about、except、between 都不能描述這個位置關係。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$______ arrival, please check in with Ms. Jude at the registration desk in the lobby of the Grand Hotel.$r$, $r$["Upon", "Onto", "From", "Below"]$r$::jsonb, $r$Upon$r$, $r$Upon arrival 是固定搭配，意思是「一抵達」，相當於 on arrival；Onto 表示「到……上面」，From、Below 語意都不通。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Market Street will be closed to vehicular traffic ______ the festival takes place.$r$, $r$["so", "when", "otherwise", "with regard to"]$r$::jsonb, $r$when$r$, $r$when + 子句表示時間「當嘉年華舉行時」，引導時間副詞子句；so、otherwise 都是副詞或連接詞，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$Harding Menswear will exchange any item of clothing ______ it has not been worn extensively.$r$, $r$["other than", "without", "in case", "as long as"]$r$::jsonb, $r$as long as$r$, $r$as long as + 子句表示條件「只要衣服沒有被大量穿過」；in case 是「以防萬一」，other than 語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$Mr. Gilbert will prepare an information packet ______ each potential customer.$r$, $r$["into", "with", "for", "until"]$r$::jsonb, $r$for$r$, $r$prepare a packet for each customer 表示「為每位顧客準備」，for 表對象；into、with、until 都不能表達「為……準備」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$______ the price of the product is expected to increase, potential buyers should make their purchases soon.$r$, $r$["For instance", "Since", "As for", "Because of"]$r$::jsonb, $r$Since$r$, $r$Since 在此是連接詞，表示原因「因為價格預期上漲」，後面接完整子句；Because of 後面只能接名詞片語，不能接子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$Electronic communication ______ the branch offices is restricted to the company’s secure e-mail system.$r$, $r$["despite", "against", "unlike", "between"]$r$::jsonb, $r$between$r$, $r$between the branch offices 表示「在各分公司之間」，指兩個以上地點之間的通訊；despite、against、unlike 語意都不通。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Our courier service can be used to send important documents ______ clients at any location.$r$, $r$["upon", "to", "beside", "with"]$r$::jsonb, $r$to$r$, $r$send documents to clients 表示寄送的對象是客戶，to 表方向；upon、beside、with 都不能表達寄送對象。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$______ tomorrow’s tour group, its members have stated that they prefer attending the evening cultural performance.$r$, $r$["Even if", "Due to", "As for", "Given that"]$r$::jsonb, $r$As for$r$, $r$As for + 名詞表示「至於……」，用來轉換話題；Due to 表原因，Given that 後面要接子句，語意都不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$The annual budget report needs to be submitted ______ Monday so that it can be reviewed by the immediate supervisor.$r$, $r$["within", "beside", "in", "before"]$r$::jsonb, $r$before$r$, $r$before Monday 表示「在週一之前」，強調截止時間；within 後面要接一段時間長度，不能直接接 Monday。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 15
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);

-- Unit 4: 連接副詞 (10 題，來源：04-conjunctive-adverb-chris.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$連接副詞$r$, $r$【單元導讀】本單元專練連接詞與連接副詞，重點在區分原因、條件、讓步、時間等關係，以及連接詞與介系詞片語的用法差異。

【條件與時間連接詞】
if 表「如果」，once 表「一旦」，unless 表「除非」，三者後面都接完整子句；unless 相當於 if not，子句本身不加 not。
例：Incorrectly addressed packages must be delivered to their recipients once the correct addresses have been determined.

【原因連接詞】
since 與 now that 都可表「由於、既然」，後面接完整子句；because of、due to 後面只能接名詞片語，不能接子句。
例：Now that Mr. Wong has been promoted to a managerial position, he will have the opportunity to oversee multiple projects.

【讓步與例外】
although 引導讓步子句，後面接完整子句；except（for）表「除了」，後面接名詞或名詞片語；in spite of 後面只能接名詞片語。
例：Although construction of the new building wing commenced last week, it will take longer than expected.

【介系詞片語作連接】
along with（連同）、following（在……之後）、from（向……）都是介系詞，後面接名詞；看到空格後面是名詞時，優先考慮介系詞片語。
例：All applicants should submit a one-page statement summarizing their involvement in public service activities along with their application.

【常見陷阱】
・把 because of、due to 當連接詞用：它們後面只能接名詞，不能接完整子句（Q10）。
・混淆 although 與 in spite of：although 後面接子句，in spite of 後面接名詞片語（Q7）。
・誤用 so 表條件：so 表結果，不是條件；條件要用 if、unless、once（Q1、Q6）。
・誤把 once 當副詞：once 作連接詞時意為「一旦」，後面接完整子句（Q3）。

【應考技巧】
・先判斷空格後面是子句還是名詞片語：接子句用連接詞（although、since），接名詞用介系詞（despite、because of、along with）。
・看到 due to、because of、in spite of，檢查後面是不是名詞；若是完整子句，立刻排除。
・區分 since 的兩種意思：接時間點表「自從」，接原因表「由於」，看主句時態判斷。$r$, $r$normal$r$, 16
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$To enroll in an accounting workshop, you need to set up an online account first ______ you currently do not have one.$r$, $r$["so", "if", "that", "in fact"]$r$::jsonb, $r$if$r$, $r$「if you currently do not have one」是條件子句，if 意為「如果」；so 表結果，that 不能引導條件子句，in fact 是「事實上」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Those who have completed the software training will be invited, ______ for those who have essential roles.$r$, $r$["but", "aside", "even", "except"]$r$::jsonb, $r$except$r$, $r$except for those... 意為「除了……之外」，指已完成訓練者受邀，但有重要職務者例外；but 是連接詞，後面須接完整子句，aside、even 語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Incorrectly addressed packages must be delivered to their recipients ______ the correct addresses have been determined.$r$, $r$["but", "once", "since", "as well as"]$r$::jsonb, $r$once$r$, $r$once 在此是連接詞，意為「一旦……就……」，once the correct addresses have been determined；but 表轉折，since 表原因或時間，語意都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$All applicants should submit a one-page statement summarizing their involvement in public service activities ______ their application.$r$, $r$["as well", "along with", "because of", "on behalf of"]$r$::jsonb, $r$along with$r$, $r$「along with」意為「連同、隨同」，submit a statement along with their application；as well 是副詞片語，不能接名詞，because of 表原因，on behalf of 表代表，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$______ the arrival of cruise ships to the small coastal town, the hotels and restaurants there have been thriving due to the large number of visitors.$r$, $r$["Only", "Even", "While", "Since"]$r$::jsonb, $r$Since$r$, $r$Since 在此表原因，意為「由於……」，主句用現在完成式 have been thriving；Only、Even 不能引導原因子句，While 表時間或對比，語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Mr. David will begin recruiting potential candidates for the marketing position ______ the committee can recommend someone.$r$, $r$["now that", "as a result", "unless", "otherwise"]$r$::jsonb, $r$unless$r$, $r$句意是「除非委員會能推薦人選，否則他不會開始招募」，unless 表「除非」；now that 表「既然」，as a result 表結果，otherwise 是副詞，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$______ construction of the new building wing commenced last week, it will take longer than expected.$r$, $r$["Although", "Whether", "In spite of", "In addition to"]$r$::jsonb, $r$Although$r$, $r$前後是讓步關係：雖然施工上週才開始，卻會比預期久；Although 引導讓步子句，Whether 表「是否」，In spite of 後面接名詞片語（但後面是完整子句），In addition to 表「除此之外」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Passengers on the Newport Ferry must purchase tickets ______ the ticket agent from the terminal before entering the waiting area.$r$, $r$["from", "with", "before", "amid"]$r$::jsonb, $r$from$r$, $r$purchase tickets from the ticket agent：from 表來源「向……購買」；with 表「用」，before 表時間，amid 表「在……之中」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$All participants will take a final examination ______ the training workshop.$r$, $r$["among", "except", "toward", "following"]$r$::jsonb, $r$following$r$, $r$following 在此是介系詞，意為「在……之後」，take an examination following the workshop；among 表「在……之中」，except 表「除了」，toward 表「朝向」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$______ Mr. Wong has been promoted to a managerial position, he will have the opportunity to oversee multiple projects.$r$, $r$["Now that", "Due to", "Even so", "Ever since"]$r$::jsonb, $r$Now that$r$, $r$「Now that」意為「既然、既然……已經」，引導原因子句；Due to 後面接名詞片語，不能接完整子句，Even so 表「即使如此」，Ever since 表「自從」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 16
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);

-- Unit 5: 代名詞 (20 題，來源：10-pronouns.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$代名詞$r$, $r$【單元導讀】本單元訓練各類代名詞的格與用法，學會看空格在句中的功能（修飾名詞、作主詞、作受詞、引導子句），選出正確形式的代名詞。

【所有格形容詞修飾名詞】
空格後面有名詞時，答案一定是所有格形容詞：their duties（他們的職責）、its rivals（它的競爭對手）、our website（我們的網站）、their contracted partner（其簽約夥伴）。they、them、theirs 都不能放在名詞前面。
例：The production supervisor must make sure that workers perform their specific duties effectively.

【主格與受格代名詞看句中功能】
空格作主詞用主格（they began、he submits、she received），作受詞用受格。先找出空格後面的動詞，判斷空格是動作的執行者還是接受者。
例：Mr. Kim can receive reimbursement for his travel expenses once he submits the appropriate paperwork to HR.

【關係代名詞看逗號與先行詞】
that 引導限定關係子句、which 引導非限定關係子句（有逗號隔開）；which one、which new branches 這種 which + 名詞的結構用來問「哪一個」。看到逗號加關係子句，that 可直接刪去。
例：The Samar Art Museum, which houses several masterpieces, will host a special exhibition next month.

【反身代名詞表「親自」】
himself、yourself 這類反身代名詞放在動詞或受詞後面，表示「親自、自己動手」；on your own 則是「獨自地」的慣用語。看到「考慮自己做、後來決定請人」這種對比，就要想到反身代名詞。
例：Karl Palin considered painting the building’s interior himself but then decided to hire a painter instead.

【常見陷阱】
・用 they、them 修飾名詞，忘了修飾名詞要用所有格 their、its、our。
・非限定關係子句（有逗號）誤用 that，忘了 that 只能引導限定關係子句。
・把 whoever 與 whomever 搞混，忘了看它在子句中作主詞還是受詞。
・every 後面誤接複數名詞，忘了 every 只能接單數名詞。

【應考技巧】
・先看空格後面有沒有名詞：有就是所有格形容詞，沒有再看句中功能。
・先看空格在子句中作主詞還是受詞，主詞用主格、受詞用受格。
・看到逗號加關係子句，that 直接刪去；看到 which + 名詞，想想是不是在問「哪一個」。$r$, $r$normal$r$, 17
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$The production supervisor must make sure that workers perform ______ specific duties effectively.$r$, $r$["they", "their", "theirs", "them"]$r$::jsonb, $r$their$r$, $r$本題考所有格形容詞修飾名詞。their 放在 specific duties 前面，表示「他們（工人）的特定職責」；they 是主格、theirs 是所有格代名詞、them 是受格，都不能放在名詞前面修飾名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$At a minimum, a basic GPS device is installed in ______ vehicle maintained by the rental agency.$r$, $r$["some", "every", "several", "all"]$r$::jsonb, $r$every$r$, $r$本題考 every + 單數名詞。every vehicle 指「每一輛車」；some、several、all 後面不能直接接單數可數名詞 vehicle。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Next week’s conference will feature speakers ______ have already established successful businesses.$r$, $r$["whose", "what", "when", "that"]$r$::jsonb, $r$that$r$, $r$本題考關係代名詞 that 引導限定關係子句修飾 speakers，並在子句中作主詞（have 的主詞）。whose 表所有格、when 表時間、what 不能引導關係子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Ms. Okoro extensively researched different models of products before deciding ______ one to purchase for the assembly line.$r$, $r$["how", "whom", "which", "whether"]$r$::jsonb, $r$which$r$, $r$本題考 which one（哪一個）作 deciding 的受詞，指決定要買「哪一個」型號。whom 指人作受格、how 表方式、whether 表是否，都不合句意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$After the suggestions for revision are sent, you can update the entire report on ______.$r$, $r$["you", "your own", "yours", "yourself"]$r$::jsonb, $r$your own$r$, $r$本題考慣用語 on your own（獨自地、自行）。收到修改建議後，你可以「自行」更新整份報告；yours 是所有格代名詞、yourself 是反身代名詞，都不能接在介系詞 on 後面表「獨自」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$The Gamelan Music Company has released more new products than most of ______ rivals.$r$, $r$["it", "their", "itself", "its"]$r$::jsonb, $r$its$r$, $r$本題考所有格形容詞 its 修飾 rivals，指「它（Gamelan Music 公司）的競爭對手」。their 指「他們的」，與單數主詞不一致；itself 是反身代名詞，不能修飾名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$When you need to replace your tables, you can order new ones from ______ website at reduced costs.$r$, $r$["we", "us", "our", "ourselves"]$r$::jsonb, $r$our$r$, $r$本題考所有格形容詞 our 修飾 website，指「我們的網站」。we 是主格、us 是受格、ourselves 是反身代名詞，都不能放在名詞前面修飾名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$The planning committee at National Bank is deciding ______ new branches to open over the next six months.$r$, $r$["where", "that", "how", "which"]$r$::jsonb, $r$which$r$, $r$本題考 which + 名詞（which new branches）作 deciding 的受詞，表「決定要開哪些新分行」。where 表地點、that 不能引導疑問內容、how 表方式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$______ needs to meet Mr. Parkhurst this afternoon to review the financial figures.$r$, $r$["Some", "Them", "No one", "Whoever"]$r$::jsonb, $r$No one$r$, $r$本題考不定代名詞作主詞。No one needs… 指「沒有人需要去見 Parkhurst 先生」；Some 語意不符、Them 是受格，不能作主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Latex Technologies is offering free trial versions of its new database to ______ has a current subscription.$r$, $r$["whomever", "wherever", "whenever", "whoever"]$r$::jsonb, $r$whoever$r$, $r$本題考 whoever 引導名詞子句，並在子句中作主詞（has 的主詞），指「任何有訂閱的人」。whomever 是受格、wherever 表地點、whenever 表時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$The president of Simple Transportation announced that ______ is merging with another textile company.$r$, $r$["it", "by itself", "there", "itself"]$r$::jsonb, $r$it$r$, $r$本題考 it 作主詞，指前面提到的公司 Simple Transportation（它正與另一家公司合併）。there 不能作指涉公司的代名詞主詞；itself 是反身代名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$The employees would meet less frequently at the company café as ______ began to prepare for their exams.$r$, $r$["they", "them", "theirs", "themselves"]$r$::jsonb, $r$they$r$, $r$本題考主格代名詞 they 作子句主詞（began 的主詞），指 the employees。them 是受格、theirs 是所有格代名詞，都不能作主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$During their annual reviews, employees should be prepared to explain ______ they will meet their performance goals.$r$, $r$["each", "which", "how", "then"]$r$::jsonb, $r$how$r$, $r$本題考 how 引導名詞子句，表「如何達成業績目標」。which 表哪一個、then 表時間，都不合句意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$Karl Palin considered painting the building’s interior ______ but then decided to hire a painter instead.$r$, $r$["he", "himself", "his", "his own"]$r$::jsonb, $r$himself$r$, $r$本題考反身代名詞 himself 表「親自（自己動手）」。Karl 考慮「親自」粉刷室內，後來決定請油漆工；he 是主格、his 是所有格，都不能表達「親自」的意思。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$Packaged meals are distributed to the airlines by United Wing Foods, ______ contracted partner.$r$, $r$["they", "them", "their", "theirs"]$r$::jsonb, $r$their$r$, $r$本題考所有格形容詞 their 修飾 contracted partner，指 United Wing Foods 的「其」簽約合作夥伴。they 是主格、them 是受格，都不能修飾名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$Mr. Kim can receive reimbursement for his travel expenses once ______ submits the appropriate paperwork to HR.$r$, $r$["him", "he", "his", "himself"]$r$::jsonb, $r$he$r$, $r$本題考主格代名詞 he 作子句主詞（submits 的主詞），指 Mr. Kim。him 是受格、his 是所有格，都不能作主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$The Samar Art Museum, ______ houses several masterpieces, will host a special exhibition next month.$r$, $r$["which", "that", "what", "whose"]$r$::jsonb, $r$which$r$, $r$本題考非限定關係子句（有逗號隔開）修飾事物，必須用 which，不能用 that，因為 that 只能引導限定關係子句。what、whose 語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Ms. Empire’s file indicates that ______ recently received a security clearance.$r$, $r$["her", "hers", "it", "she"]$r$::jsonb, $r$she$r$, $r$本題考主格代名詞 she 作子句主詞，指 Ms. Empire（她最近獲得安全許可）。her 是受格、hers 是所有格代名詞，都不能作主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$Mountain Glory hiking boots are the cheapest ______ available at department stores.$r$, $r$["those", "ones", "that", "ever"]$r$::jsonb, $r$ones$r$, $r$本題考 ones 代替前面提過的複數名詞 boots，the cheapest ones 就是「最便宜的靴子」。those 雖可作代名詞，但 the cheapest those 不合文法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$In the Chicago office, there are ______ employees with advanced programming skills.$r$, $r$["little", "several", "another", "every"]$r$::jsonb, $r$several$r$, $r$本題考 several + 複數名詞 employees，指「好幾位員工」。little 修飾不可數名詞、another 後面接單數名詞、every 後面接單數名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 17
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);

-- Unit 6: 分詞與動名詞 (20 題，來源：05-confusing-participle-chris.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$分詞與動名詞$r$, $r$【單元導讀】本單元訓練分詞與動名詞的判斷：看到 -ing 或 -ed，先問是主動還是被動、是動詞還是名詞修飾語，再決定用現在分詞、過去分詞、動名詞或不定詞。

【主動用 -ing，被動用 -ed】
修飾名詞或構成片語時，先判斷名詞與動作的關係：名詞主動執行用現在分詞，被動承受用過去分詞。
例：Davana Labs has created a suitable technique for repairing damaged components.

【介係詞後面接動名詞】
in favor of、while 等介係詞後面只能接動名詞，不能接動詞原形或過去式。
例：Homeowners are particularly in favor of revising the property tax code to reduce financial burdens.

【動詞作主詞用動名詞】
當「做某事」本身是句子的主詞時，動詞要變成動名詞 -ing 形式，不能用動詞原形或第三人稱單數。
例：Last month, Kimber Technology and Ace Electronics agreed that designing a line of products together would benefit both companies alike.

【attempt 與表目的用不定詞】
attempt 後面固定接 to + 動詞原形；表示「為了……」的目的時，也用不定詞，而不是 -ing。
例：An effective department manager attempts to enhance collaboration between work groups as much as possible.

【常見陷阱】
・看到 -ing 就選現在分詞，忽略主詞與動作之間的主被動關係。
・介係詞 of、in favor of 後面誤接動詞原形或過去分詞，而不是動名詞。
・動名詞作主詞時，誤用動詞第三人稱單數（如 designs）來當主詞。
・attempt 後面誤接動名詞 enhancing，而不是不定詞 to enhance。

【應考技巧】
・先找句子的主要動詞，剩下的 -ing / -ed 多半是分詞修飾語。
・修飾名詞時問一句：這個名詞是做動作還是被動作？主動選 -ing，被動選 -ed。
・介係詞 of、in favor of、while 後面直接找 -ing 形式。$r$, $r$normal$r$, 18
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$The payroll office will send its employees the ______ form to give new service providers.$r$, $r$["update", "updated", "updates", "updating"]$r$::jsonb, $r$updated$r$, $r$修飾名詞 form 時，要用過去分詞表示「已被更新的」，所以選 updated；updating 是現在分詞，表示「正在更新（某物）的」，用來修飾表格本身語意不通。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Tanu Bupitra is a skilled data analyst ______ the online records of dozens of government agencies.$r$, $r$["access", "accessed", "accesses", "accessing"]$r$::jsonb, $r$accessing$r$, $r$這裡是省略關係代名詞的分詞片語，分析師主動「存取」紀錄，故用主動的現在分詞 accessing；accessed 是被動分詞，會變成紀錄被存取，語意顛倒。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$We are excited to announce that Ms. Elizabeth Owens will take over as interim program director ______ next Friday.$r$, $r$["begin", "began", "beginning", "beginners"]$r$::jsonb, $r$beginning$r$, $r$beginning next Friday 是分詞片語作時間副詞，表示「從下週五開始」；begin 是動詞原形，beginners 是名詞，都不能放在句首修飾整個句子。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$The TV series achieved considerable success, ______ multiple awards, including two consecutive international Emmy Awards.$r$, $r$["win", "wins", "won", "winning"]$r$::jsonb, $r$winning$r$, $r$winning multiple awards 是分詞片語，表示伴隨的結果「贏得多項大獎」，主詞 TV series 主動獲獎，故用現在分詞 winning；won 是過去式，不能作片語修飾語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Last month, Kimber Technology and Ace Electronics agreed that ______ a line of products together would benefit both companies alike.$r$, $r$["designed", "designs", "designing", "design"]$r$::jsonb, $r$designing$r$, $r$句子的主詞是「設計產品線」這個動作，動詞作主詞要用動名詞 designing；designs 是第三人稱單數動詞，不能當主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Expenses accrued while ______ on official business can be reimbursed up to a week after the trip.$r$, $r$["travel", "traveled", "traveling", "travelers"]$r$::jsonb, $r$traveling$r$, $r$while traveling 是省略主詞與 be 動詞的副詞子句，員工主動出差，故用現在分詞 traveling；traveled 是過去分詞，表示被動，與語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Homeowners are particularly in favor of ______ the property tax code to reduce financial burdens.$r$, $r$["revises", "revising", "revised", "being revised"]$r$::jsonb, $r$revising$r$, $r$介係詞 of 後面要接動名詞作受詞，所以選 revising；revises 是動詞，revised 是過去分詞，都不能放在介係詞後面。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Able Solutions provides companies with reliable marketing data ______ sound decisions about sales strategies.$r$, $r$["to make", "makes", "making", "being made"]$r$::jsonb, $r$to make$r$, $r$這裡表示目的「提供資料以便做出決定」，目的要用不定詞 to make；making 雖是分詞，但無法表達「為了……」的目的語意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$By reviewing the surveys ______ by its Marketing Department, Bright Lights improves its customer satisfaction levels.$r$, $r$["conduct", "conducts", "have been conducted", "conducted"]$r$::jsonb, $r$conducted$r$, $r$surveys conducted by… 是省略關係代名詞的被動分詞片語，問卷是「被執行」的，故用過去分詞 conducted；conduct 是動詞原形，不能修飾名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$When ______ to a new location, remember to provide the postal service with mail forwarding instructions.$r$, $r$["moved", "moves", "moving", "to move"]$r$::jsonb, $r$moving$r$, $r$When moving 是省略主詞的副詞子句，搬家的人主動移動，故用現在分詞 moving；moved 是過去分詞，會變成「被搬動」，語意不通。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$______ of existing settings is only permitted by technicians maintaining the photocopy machine.$r$, $r$["Modification", "To modify", "Modifying", "Modifies"]$r$::jsonb, $r$Modification$r$, $r$句首主詞必須是名詞，Modification of existing settings 才是完整的主詞片語；Modifying 後面不能接 of，Modifying of existing settings 文法錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Tommason Health Care has high standards, ______ to employ only highly trained graduates.$r$, $r$["choosing", "choose", "chosen", "choice"]$r$::jsonb, $r$choosing$r$, $r$choosing to employ… 是分詞片語，補充說明公司「選擇只聘用受過高度訓練的畢業生」；choice 是名詞，放在逗號後面無法構成片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Davana Labs has created a suitable technique for repairing ______ components.$r$, $r$["damage", "damaging", "damages", "damaged"]$r$::jsonb, $r$damaged$r$, $r$components 是「受損的」零件，處於被動狀態，修飾名詞要用過去分詞 damaged；damaging 是現在分詞，會變成「會造成損害的」零件，語意相反。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$An effective department manager attempts ______ collaboration between work groups as much as possible.$r$, $r$["enhance", "is enhancing", "to enhance", "enhancing"]$r$::jsonb, $r$to enhance$r$, $r$attempt 後面要接不定詞 to enhance（attempt to do sth）；enhancing 是動名詞，不能接在 attempt 後面。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$______ of your request is contingent upon a review by the present vice-president.$r$, $r$["Approved", "Approving", "Approves", "Approval"]$r$::jsonb, $r$Approval$r$, $r$句子的主詞必須是名詞，Approval of your request 才是正確的主詞片語；Approving 後面不能接 of，Approving of your request 文法錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$A ceremony will be organized to welcome the recently ______ company representative to the Beijing office.$r$, $r$["appointed", "appoint", "appointing", "appointment"]$r$::jsonb, $r$appointed$r$, $r$representative 是「被任命」的，處於被動狀態，修飾名詞要用過去分詞 appointed；appointing 是主動分詞，會變成「正在任命別人的」代表，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$______ made before November 15 will be shipped by express mail.$r$, $r$["Purchased", "Purchasing", "To purchase", "Purchases"]$r$::jsonb, $r$Purchases$r$, $r$本句的動詞是 will be shipped，主詞必須是名詞 Purchases（訂單）；Purchased 是過去分詞，不能單獨作主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Roger Morris has promised to send a memo to all sales staff members ______ the proposed changes to the compensation program.$r$, $r$["concern", "concerning", "concerned", "concerns"]$r$::jsonb, $r$concerning$r$, $r$concerning 在此相當於介係詞，意思是「關於」，修飾 memo 的內容；concerned 是形容詞，表示「擔心的」，不能接名詞片語作修飾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$The company believes that the ______ shipment was likely delivered to the wrong address.$r$, $r$["misses", "to miss", "missing", "missed"]$r$::jsonb, $r$missing$r$, $r$shipment 是「遺失的」貨件，missing 在此作形容詞，表示處於遺失狀態；missed 是過去分詞，會變成「被錯過的」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$______ the safety of his daughter, the president of the multi-national company decided to trade a great amount of ransom with the kidnappers.$r$, $r$["Concerning", "Concerned with", "Having concerned with", "Being concerned with"]$r$::jsonb, $r$Concerned with$r$, $r$句首分詞片語表示原因「因為擔心女兒的安全」，主詞 president 處於「感到擔心」的被動狀態，故用 Concerned with；Concerning 雖可表「關於」，但無法表達「擔心」的原因語意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 18
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);

-- Unit 7: 詞性 (20 題，來源：11-pos-20.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$詞性$r$, $r$【單元導讀】本單元訓練依空格在句中的位置判斷詞性，學會用字尾與前後線索（助動詞、冠詞、所有格）選出正確形式的單字。

【副詞修飾動詞，字尾多為 -ly】
空格修飾動詞時，答案是 -ly 結尾的副詞：proceeding cautiously（謹慎地進行）、typically have to（通常必須）、worked persistently（堅持不懈地工作）、entering data accurately（準確地輸入資料）。看到動詞旁邊的空格，先想到副詞。
例：The negotiations are proceeding cautiously because specific information about the merger between both companies is unclear.

【形容詞修飾名詞】
空格在名詞前面時，答案是形容詞：original photograph（原創照片）、confidential meetings（機密會議）、beneficial advice（有益的建議）。副詞（originally、confidentially）不能修飾名詞，看到名詞前面的空格就刪去副詞選項。
例：The original photograph on the book’s cover was taken by Pierre LeGrande last week.

【冠詞與所有格後面接名詞】
the、a、its 後面必須接名詞：its investigation（它的調查）、a delay（一次延誤）、the authenticity of…（……的真實性）、the instructions（指示）。看到這些線索，動詞與形容詞選項可直接刪去。
例：Flagstaff Consulting plans to release the results of its investigation later this week.

【動詞形式看助動詞】
will 後面接原形動詞（will accelerate）、to 後面接原形動詞（to store）、be 動詞後面接過去分詞表被動（are advised）；動名詞可以作主詞（designing a line of products… would benefit…）。先看空格前面的助動詞，再決定動詞形式。
例：Highland Biotechnology’s new approach to create marketable products will accelerate growth for the company.

【常見陷阱】
・修飾動詞卻選了形容詞，如 typical、accurate，忘了修飾動詞要用 -ly 副詞。
・will、to 後面誤接第三人稱單數或過去式，忘了助動詞後面接原形動詞。
・its、the 後面誤接動詞或形容詞，忘了冠詞與所有格後面一定是名詞。
・比較級前面有 even 卻選了原級 great，忘了 even 是修飾比較級的標誌。

【應考技巧】
・空格修飾動詞選 -ly 副詞，修飾名詞選形容詞，先看空格前後是什麼詞。
・看到 will、to、be 等助動詞，先決定動詞形式再選答案。
・看到冠詞（a、the）或所有格（its、their），後面一定是名詞，動詞與形容詞選項可直接刪去。$r$, $r$normal$r$, 19
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$The negotiations are proceeding ______ because specific information about the merger between both companies is unclear.$r$, $r$["cautioning", "cautiously", "cautions", "cautioned"]$r$::jsonb, $r$cautiously$r$, $r$本題考副詞修飾動詞 proceeding。空格修飾動詞，必須用副詞 cautiously（謹慎地）；cautioning 是動名詞、cautions 是動詞或名詞複數，都不能修飾動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Highland Biotechnology’s new approach to create marketable products will ______ growth for the company.$r$, $r$["accelerates", "accelerating", "be accelerated", "accelerate"]$r$::jsonb, $r$accelerate$r$, $r$本題考 will + 原形動詞。will 後面接原形動詞 accelerate（將加速成長）；accelerates 是第三人稱單數、be accelerated 是被動語態，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$______ of purchases require providing the original store receipt and merchandise.$r$, $r$["Refunded", "Refunding", "Refundable", "Refunds"]$r$::jsonb, $r$Refunds$r$, $r$本題考名詞作主詞。of purchases require… 的主詞必須是複數名詞 Refunds（退款），才能搭配複數動詞 require；Refunded 是過去分詞、Refunding 是動名詞，作主詞時動詞應用單數 requires。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Davos Materials’ security protocols permit employees to ______ files in separate databases.$r$, $r$["store", "stored", "stores", "storing"]$r$::jsonb, $r$store$r$, $r$本題考 to + 原形動詞。permit employees to ______ files，to 後面接原形動詞 store（儲存檔案）；stored 是過去式或過去分詞、stores 是第三人稱單數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$The company’s financial status has been excellent over the last three years, but even ______ revenues are expected in the future.$r$, $r$["great", "greater", "greatest", "greatly"]$r$::jsonb, $r$greater$r$, $r$本題考比較級。even 修飾比較級，句意是「甚至更大的營收」，所以用 greater；great 是原級、greatest 是最高級，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$The ______ in my neighborhood strives to provide the best possible service to his customers.$r$, $r$["mechanic", "mechanical", "mechanism", "mechanics"]$r$::jsonb, $r$mechanic$r$, $r$本題考指人的名詞。The ______ in my neighborhood strives…，主詞是「修車技工」mechanic；mechanical 是形容詞、mechanism 是「機械裝置」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Flagstaff Consulting plans to release the results of its ______ later this week.$r$, $r$["investigate", "investigating", "investigation", "investigator"]$r$::jsonb, $r$investigation$r$, $r$本題考 its + 名詞。its 後面必須接名詞 investigation（調查）；investigate 是動詞、investigator 是「調查員」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Flashing lights alert passengers that there is a ______ with the arrival of a train.$r$, $r$["delays", "delay", "delaying", "delayed"]$r$::jsonb, $r$delay$r$, $r$本題考 a + 單數名詞。a 後面接單數名詞 delay（延誤）；delays 是複數名詞、delaying 是動名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Because of the construction on Highway 22, commuters ______ have to leave their homes early to arrive at work on time.$r$, $r$["typical", "typicality", "typically", "topicalities"]$r$::jsonb, $r$typically$r$, $r$本題考副詞修飾動詞 have to。空格修飾動詞片語，必須用副詞 typically（通常）；typical 是形容詞、typicality 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$The ______ photograph on the book’s cover was taken by Pierre LeGrande last week.$r$, $r$["originally", "originals", "original", "originality"]$r$::jsonb, $r$original$r$, $r$本題考形容詞修飾名詞 photograph。photograph 前面必須用形容詞 original（原創的）；originally 是副詞、originals 是名詞複數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$New sales representatives are ______ to become knowledgeable about all aspects of the company’s products.$r$, $r$["advise", "advised", "advises", "advising"]$r$::jsonb, $r$advised$r$, $r$本題考被動語態 are + 過去分詞。New sales representatives are ______ to become…，be 動詞後面接過去分詞 advised（被建議）表被動；advise 是原形、advises 是第三人稱單數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$The event organizer will be available to answer questions about the ______ running the workshops.$r$, $r$["present", "presence", "presented", "presenters"]$r$::jsonb, $r$presenters$r$, $r$本題考指人的複數名詞。about the ______ running the workshops，空格指「主持工作坊的人」presenters；presence 是「出席」、presented 是過去分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Mr. Carlson has worked ______ to attract investors to his real estate development projects.$r$, $r$["persisted", "persistent", "persistence", "persistently"]$r$::jsonb, $r$persistently$r$, $r$本題考副詞修飾動詞 worked。has worked ______ to attract…，修飾動詞必須用副詞 persistently（堅持不懈地）；persistent 是形容詞、persistence 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$______ of ours will release an array of new consumer products in the coming months.$r$, $r$["Competition", "Competitors", "Competitive", "Competing"]$r$::jsonb, $r$Competitors$r$, $r$本題考複數名詞作主詞。______ of ours will release…，of ours 前面必須是複數名詞 Competitors（競爭對手）；Competition 是不可數名詞、Competitive 是形容詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$At Express Fitness Centers, all members can receive ______ advice for losing weight.$r$, $r$["beneficial", "benefiting", "benefits", "benefited"]$r$::jsonb, $r$beneficial$r$, $r$本題考形容詞修飾名詞 advice。advice 前面必須用形容詞 beneficial（有益的）；benefiting 是動名詞、benefits 是名詞或動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$Last month, Kimber Technology and Ace Electronics agreed that ______ a line of products together would benefit both companies alike.$r$, $r$["designed", "designs", "designing", "design"]$r$::jsonb, $r$designing$r$, $r$本題考動名詞作主詞。______ a line of products together would benefit…，主詞是動名詞 designing（設計產品線）；designed 是過去分詞、designs 是動詞第三人稱單數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$After the auditors presented their report, it immediately threw doubt on the ______ of the company’s financial records.$r$, $r$["authenticate", "authenticity", "authentic", "authentically"]$r$::jsonb, $r$authenticity$r$, $r$本題考 the + 名詞。doubt on the ______ of…，the 後面接名詞 authenticity（真實性）；authentic 是形容詞、authentically 是副詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$The initial discoveries by researchers at the company were discussed at ______ meetings with government agencies.$r$, $r$["confidentially", "confiding", "confidence", "confidential"]$r$::jsonb, $r$confidential$r$, $r$本題考形容詞修飾名詞 meetings。meetings 前面必須用形容詞 confidential（機密的）；confidentially 是副詞、confidence 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$Roger’s supervisor commended Mr. Kim for entering client data ______ in the updated spreadsheets.$r$, $r$["accurate", "accurately", "accuracy", "accurateness"]$r$::jsonb, $r$accurately$r$, $r$本題考副詞修飾動詞 entering。entering client data ______，修飾動詞必須用副詞 accurately（準確地）；accurate 是形容詞、accuracy 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$Following the ______ in the guide will help you to diagnose the problem with the appliance.$r$, $r$["instructs", "instructors", "instructed", "instructions"]$r$::jsonb, $r$instructions$r$, $r$本題考 the + 複數名詞。Following the ______ in the guide，the 後面接名詞 instructions（指示）；instructs 是動詞、instructors 是「講師」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 19
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);

-- Unit 8: 易混淆詞 (10 題，來源：08-confusing-words-chris.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$易混淆詞$r$, $r$【單元導讀】本單元訓練易混淆單字的精確語意與固定搭配，學會看空格前後的搭配與句意，選出意思最貼切的單字。

【動詞與受詞的固定搭配】
很多動詞只能接特定類型的受詞：achieve 接目標或成就，speak one's mind 是「直言不諱」的慣用語，cost 以事物為主詞表示花費。選字時先看動詞後面接的是什麼，再判斷哪個動詞搭得上。
例：What do you hope to achieve by the end of your first year here in our graduate program?

【程度副詞與極端形容詞】
freezing、exhausted 這類本身意思就很強烈的「極端形容詞」，不能用 very、extremely 修飾，要用 absolutely、totally 這類副詞，其中 absolutely freezing 是最常見的固定搭配。
例：The opening ceremony was held in late November, so it was absolutely freezing.

【意思相近的名詞要看句意】
fine、fee、fare、tax 都和錢有關，但只有 fine 是「罰款」；sponsorship 是「贊助」、obstacle 是「障礙」，意思相近的名詞一定要回到句子的情境來區分，不能只看中文直覺。
例：There is no doubt that corporate sponsorship plays an important role in community relations.

【常見陷阱】
・把 obtain、achieve、fulfill 混用，沒注意 achieve 接目標、obtain 接具體物品、fulfill 接承諾或職責。
・在 freezing 等極端形容詞前面用 very 或 extremely，忘了極端形容詞要搭配 absolutely。
・把 fee、fare、tax 當成「罰款」，忘了只有 fine 有「受罰」的意思。
・寫出 accepted to a wage cut，忘了 accept 後面直接接受詞，同意某安排要用 agree to。

【應考技巧】
・先看空格前後的搭配線索（to、冠詞、介系詞），再從選項中挑搭配正確的單字。
・遇到意思相近的選項，先用中文想清楚句意，再回推哪個英文單字最貼切。
・看到 freezing、exhausted 這類極端形容詞，very、extremely 可直接刪去。$r$, $r$normal$r$, 20
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What do you hope to ______ by the end of your first year here in our graduate program?$r$, $r$["obtain", "fulfill", "achieve", "reach"]$r$::jsonb, $r$achieve$r$, $r$本題考「達成目標」的動詞搭配。achieve 指「達成（目標、成就）」，What do you hope to achieve... 是「你希望達成什麼」；obtain 指「獲得具體物品」、fulfill 指「履行承諾或職責」，都不搭配抽象的學業目標。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Every employee has ______ to a wage cut in order to safeguard the future of the company.$r$, $r$["admitted", "agreed", "requested", "accepted"]$r$::jsonb, $r$agreed$r$, $r$本題考動詞片語 agree to（同意、接受某項安排）。員工「同意減薪」要用 agreed to a wage cut；accepted 後面應直接接受詞（accept a wage cut），不能接 to，而 admitted 是「承認」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$We have not yet made any ______ to introduce on-site waste disposal facilities.$r$, $r$["agendas", "lists", "plans", "schedules"]$r$::jsonb, $r$plans$r$, $r$本題考固定搭配 make plans to do something（制定計畫做某事）。plans 是唯一能與 make any ______ to introduce 搭配的名詞；agendas 指「議程」、schedules 指「時間表」，語意與搭配都不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$The customs paperwork we need in order to import these goods will ______ us over $250.$r$, $r$["cost", "charge", "spend", "pay"]$r$::jsonb, $r$cost$r$, $r$本題考 cost 的用法：以事物為主詞，表示「花費（某人）多少錢」，句型是 something costs someone + 金額，所以海關文件 will cost us over $250。charge 的主詞應是收費的人、spend 的主詞必須是人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Andrew always ______ his mind in meetings, no matter what the consequences.$r$, $r$["talks", "says", "tells", "speaks"]$r$::jsonb, $r$speaks$r$, $r$本題考慣用語 speak one's mind（直言不諱）。Andrew 在會議上「直言」要用 speaks；says 後面要接說話的內容、tells 後面要接受詞（告訴某人），都不能接 one's mind。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$The opening ceremony was held in late November, so it was ______ freezing.$r$, $r$["very", "extremely", "absolutely", "totally"]$r$::jsonb, $r$absolutely$r$, $r$本題考程度副詞與極端形容詞的搭配。freezing 是「極冷」這類不可分級的極端形容詞，習慣用 absolutely 修飾，absolutely freezing 是固定搭配；very、extremely 只能修飾一般形容詞（如 very cold）。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$We were very surprised to get a ______ as we were unaware of the parking restrictions.$r$, $r$["fee", "fine", "fare", "tax"]$r$::jsonb, $r$fine$r$, $r$本題考「罰款」的英文是 fine，指因違反規定（如停車限制）而被處的罰款。fee 是「費用」、fare 是「車資」、tax 是「稅」，都不含「受罰」的意思。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Gary is the best player on the ______, and he has not missed a game all season.$r$, $r$["club", "team", "group", "crowd"]$r$::jsonb, $r$team$r$, $r$本題考「球隊、隊伍」用 team。Gary 是隊上最好的球員，team 指上場比賽的隊伍；club 指「俱樂部（組織）」、group 指一般的「團體」、crowd 指「人群」，都不指比賽隊伍。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$There is no doubt that corporate ______ plays an important role in community relations.$r$, $r$["promotion", "backing", "sponsorship", "advertising"]$r$::jsonb, $r$sponsorship$r$, $r$本題考固定搭配 corporate sponsorship（企業贊助），指企業出錢支持社區活動。promotion 是「促銷、升遷」、advertising 是「廣告」，語意都不同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$The main ______ to further growth is the lack of leadership in the manufacturing industry.$r$, $r$["weakness", "disadvantage", "drawback", "obstacle"]$r$::jsonb, $r$obstacle$r$, $r$本題考 obstacle to（通往……的障礙）這個搭配，指阻礙進一步成長的因素，所以用 obstacle。weakness 是「弱點」、disadvantage 是「不利條件」，都不能表達「阻礙目標」的意思。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 20
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);

-- Unit 9: 多益精選單字 (20 題，來源：09-vocab-questions-chris.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$多益精選單字$r$, $r$【單元導讀】本單元訓練多益高頻單字的語意與固定搭配，學會依上下文與詞性，選出意思最貼切的單字。

【形容詞與名詞的固定搭配】
很多形容詞只修飾特定名詞：acclaimed authors（受推崇的作家）、authentic dishes（道地菜餚）、sensitive topic（敏感話題）、absolute faith（絕對的信心）、feasible method（可行的方法）。背單字時要連同它常修飾的名詞一起記。
例：Our talented chefs at Giovanni’s Ristorante prepare a variety of authentic dishes from Northern Italy.

【副詞修飾動詞或形容詞】
副詞說明動作的方式或程度：systematically tested（有系統地檢測）、continually assessing（持續評估）、extremely rare（極為稀有）、prominently（顯眼地刊登）。先判斷空格修飾的是動詞還是形容詞，再選語意相符的副詞。
例：The computer technician systematically tested the network to determine the source of the connectivity problem.

【動詞與介系詞的固定搭配】
comply with（遵守）、arrange one's schedule（安排行程）、specify the exact number（明確指出確切數字）都是固定用法。看到 with、to 等介系詞時，先想哪個動詞與它固定搭配。
例：All restaurants must comply with the new health safety rules issued by the government.

【常見陷阱】
・把 suitable、relevant 當成 comparable，忘了比較句要用 comparable to。
・把 observe 當成 comply with 的同義搭配，忘了 observe 後面不接 with。
・忽略 respectively 必須對應兩個以上的人或事，看到兩個人名就該想到它。
・把 eventually（最終）與 recently（最近）混淆，沒注意句子的時間指向是未來。

【應考技巧】
・先判斷空格的詞性：修飾名詞選形容詞，修飾動詞或形容詞選副詞。
・看到 with、to 等介系詞，先想固定搭配是哪個動詞。
・不認識的單字先用句意刪去明顯不合的選項，再從剩下的選項判斷。$r$, $r$normal$r$, 21
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$The Paulson Convention Center offers amenities ______ to those found at high-end facilities.$r$, $r$["suitable", "beneficial", "comparable", "relevant"]$r$::jsonb, $r$comparable$r$, $r$本題考 comparable to（與……相當、可比）這個固定搭配。會展中心的設施 comparable to those found at high-end facilities，指「可與高級場所的設施媲美」；suitable 是「適合的」、relevant 是「相關的」，都不能接 to 表比較。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$The computer technician ______ tested the network to determine the source of the connectivity problem.$r$, $r$["systematically", "exceedingly", "increasingly", "currently"]$r$::jsonb, $r$systematically$r$, $r$本題考副詞修飾動詞 tested。systematically（有系統地）說明技術人員檢測網路的方式；exceedingly 是「極度地」，修飾程度而非方式，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$New scientific ______ and improved production techniques were necessary components for developing a successful vaccine.$r$, $r$["drawing", "findings", "belongings", "surroundings"]$r$::jsonb, $r$findings$r$, $r$本題考固定搭配 scientific findings（科學研究發現）。findings 指研究後得到的發現；drawing 是「圖畫」、belongings 是「財物」、surroundings 是「周遭環境」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Participants in the working group on solar energy are asked to ______ their schedules around the opening event.$r$, $r$["design", "arrange", "inform", "measure"]$r$::jsonb, $r$arrange$r$, $r$本題考 arrange one's schedule（安排行程）。工作小組成員要「配合開幕活動調整行程」，用 arrange；design 是「設計」、inform 是「通知」、measure 是「測量」，都不能搭配 schedules。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Before the bookstore can be scheduled to host ______ authors, its workers must replace the damaged flooring and repaint the walls.$r$, $r$["reduced", "acquired", "acclaimed", "limited"]$r$::jsonb, $r$acclaimed$r$, $r$本題考 acclaimed（備受讚譽的）修飾 authors，指「受推崇的作家」。acquired 是「獲得的」、reduced 是「減少的」，都不能形容作家受肯定。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$While Mr. Logan is away, his supervisory and budgetary responsibilities will be handed to Kevin Lu and Alisson Ho,______$r$, $r$["respectively", "particularly", "both", "beyond"]$r$::jsonb, $r$respectively$r$, $r$本題考 respectively（分別地），用來對應前面提到的兩個人（Kevin Lu 和 Alisson Ho）與兩項職責（監督與預算）。particularly 是「特別地」、both 是「兩者」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Discussions about performance-based bonuses can be a ______ topic between job applicants and hiring managers.$r$, $r$["capable", "flexible", "sensitive", "provisional"]$r$::jsonb, $r$sensitive$r$, $r$本題考 sensitive topic（敏感話題），指績效獎金這類談起來棘手的話題。capable 是「有能力的」、flexible 是「靈活的」，都不能形容話題的性質。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Our talented chefs at Giovanni’s Ristorante prepare a variety of ______ dishes from Northern Italy.$r$, $r$["authentic", "consistent", "projected", "compatible"]$r$::jsonb, $r$authentic$r$, $r$本題考 authentic（道地的）形容地方菜餚，指北義大利的「正宗」菜色。consistent 是「一致的」、compatible 是「相容的」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Thanks to good medical care, the condition experienced by Mr. Gardner has been ______ with medication.$r$, $r$["deduced", "mentioned", "controlled", "revised"]$r$::jsonb, $r$controlled$r$, $r$本題考 condition be controlled with medication（病情靠藥物控制）。controlled 指病情受到控制；deduced 是「推斷」、revised 是「修改」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$With the decline in the popularity of DVD technology, analysts expect that only a ______ of the population will continue to purchase it.$r$, $r$["number", "fraction", "limit", "quantity"]$r$::jsonb, $r$fraction$r$, $r$本題考 a fraction of（一小部分），句意是「只有一小部分人會繼續購買 DVD」。a number of 是「一些」，和 only 連用語意不自然；limit 是「限度」、quantity 是「數量」，都不能構成 a ______ of the population 的片語。（原講義答案為 number，已按正確用法修正，詳見回報。）$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$After deciding to return to her previous company, Kelly Grayson turned in her ______ to her current manager.$r$, $r$["objective", "resignation", "assessment", "promotion"]$r$::jsonb, $r$resignation$r$, $r$本題考 turn in one's resignation（遞交辭呈）。Kelly 決定回前公司，要向現任主管遞交 resignation；objective 是「目標」、assessment 是「評估」、promotion 是「升遷」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$All restaurants must ______ with the new health safety rules issued by the government.$r$, $r$["observe", "prevent", "comply", "decide"]$r$::jsonb, $r$comply$r$, $r$本題考 comply with（遵守）這個固定搭配，指餐廳必須遵守新的健康安全規定。observe 雖也有「遵守」之意，但 observe with 不是固定搭配；prevent 是「防止」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Direct Foods has ______ faith in the success of its new online grocery shopping application.$r$, $r$["final", "absolute", "competent", "common"]$r$::jsonb, $r$absolute$r$, $r$本題考固定搭配 absolute faith（絕對的信心）。absolute 修飾 faith 表示毫不懷疑的信心；final 是「最終的」、common 是「普通的」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$The IT Department is ______ assessing the performance of the network and upgrading components as needed.$r$, $r$["nearly", "previously", "substantially", "continually"]$r$::jsonb, $r$continually$r$, $r$本題考 continually（持續不斷地）修飾 assessing，指 IT 部門不斷評估網路效能。nearly 是「幾乎」、previously 是「先前」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$Although Cheap Rides is still losing market share, its overall market position is expected to ______ stabilize.$r$, $r$["eventually", "recently", "exclusively", "centrally"]$r$::jsonb, $r$eventually$r$, $r$本題考 eventually（最終）表示未來會穩定下來。Cheap Rides 雖然仍在流失市占率，但整體地位「最終」可望穩定；recently 是「最近」、exclusively 是「專門地」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$For an extra charge, New World magazine will place your company’s advertisement ______ on its front pages.$r$, $r$["prominently", "formerly", "primarily", "dramatically"]$r$::jsonb, $r$prominently$r$, $r$本題考 prominently（顯眼地）修飾 place…on its front pages，指廣告刊登在雜誌封面顯眼處。formerly 是「以前」、primarily 是「主要地」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$Winchester Auctions will have a special sale on ______ rare art next month.$r$, $r$["honestly", "extremely", "seemingly", "progressively"]$r$::jsonb, $r$extremely$r$, $r$本題考 extremely（極度地）修飾 rare，指「極為稀有的藝術品」。honestly 是「誠實地」、seemingly 是「表面上」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Mr. Siegfried ______ the exact number of guests attending the conference.$r$, $r$["specified", "notified", "described", "prepared"]$r$::jsonb, $r$specified$r$, $r$本題考動詞 specify（明確指出），答案 specified 指 Siegfried 先生明確指出參加會議的確切人數。notified 是「通知（某人）」、described 是「描述」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$Engineers at the Aero Corporation are trying to determine a ______ method for manufacturing the parts inexpensively.$r$, $r$["various", "following", "likable", "feasible"]$r$::jsonb, $r$feasible$r$, $r$本題考 feasible method（可行的方法），指工程師要找出便宜製造零件的「可行」方法。various 是「各種各樣的」、likable 是「討人喜歡的」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$Register to receive special promotions sent ______ to employees of the Airmark Corporation.$r$, $r$["exclusively", "entertainingly", "economically", "eventually"]$r$::jsonb, $r$exclusively$r$, $r$本題考 exclusively（專門地、僅限）表示促銷只寄給 Airmark 公司的員工。economically 是「經濟地」、eventually 是「最終」，語意不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 21
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);

-- Unit 10: 文法綜合模擬考 (49 題，來源：01-grammar-50.txt)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$grammar$r$, $r$文法綜合模擬考$r$, $r$【單元導讀】本單元是文法綜合模擬考，涵蓋固定片語、詞性判斷、假設語氣、被動語態與分詞構句等 TOEIC Part 5 核心考點。

【固定片語與介系詞搭配】
as a result of、account for、under warranty、at one's disposal、take for granted、on behalf of 等片語必須整組記熟，介系詞不能憑感覺替換；看到熟悉的片語開頭，先想它的固定介系詞。
例：As a result of the air traffic controllers’ strike, all flights have been diverted to alternative destinations.

【詞性判斷：先看空格前後】
空格在名詞前通常考形容詞（beneficial effects、manufacturing facilities），作主詞考名詞（Financial analysts），be 動詞後考形容詞（It is likely that...）；先定詞性，再從同字根的選項中挑對的形式。
例：Health care workers should always explain the beneficial effects of physical exercise to their patients

【假設語氣與條件句】
if 子句與主句時態必須成對出現：與過去事實相反用 had + 過去分詞／would have + 過去分詞；recommend、suggest 後的 that 子句動詞用原形；unless 子句表未來條件用現在式。
例：If John had found the wallet, we would have called you right away.

【分詞構句與 -ing／-ed 形容詞】
All things considered、Weather permitting、Having dealt with 都是獨立分詞構句，整組背下來；-ing 形容詞描述事物本身令人如何，-ed 形容詞描述人的感受。
例：Weather permitting, the morning activity will be a hike in the mountains or, for those who are interested in fine art, a visit to the museum.

【常見陷阱】
・把及物動詞 reduced 當不及物動詞用：risk 後面沒有受詞時要用 lessened（Q5）。
・混淆 -ing 與 -ed 形容詞：描述事物用 disappointing、touching，描述人的感受才用 disappointed、touched（Q15、Q48）。
・在 unless、if 條件子句中誤用 will：表未來條件時子句用現在式（Q41）。
・固定片語只記一半：neither 後面一定是 nor，account 後面是 for，take for granted 不能換成 accepted（Q7、Q20、Q42）。

【應考技巧】
・先看空格前後：空格在名詞前通常考形容詞，在動詞後常考副詞或受詞，先定詞性再選詞。
・看到 neither、recommend、suggest、It is likely that 等信號詞，立刻想起固定句型。
・條件句先看 if 子句的時態，主句時態必須成對出現。$r$, $r$hard$r$, 22
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$As a result ______ the air traffic controllers’ strike, all flights have been diverted to alternative destinations.$r$, $r$["with", "from", "of", "for"]$r$::jsonb, $r$of$r$, $r$「as a result of」是固定片語，意為「因為、由於」，後面接名詞，所以空格填 of；as a result from 不是慣用搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Financial ______ are predicting that a slowdown in consumer spending will affect profit margins.$r$, $r$["analysis", "analysts", "analyze", "analytical"]$r$::jsonb, $r$analysts$r$, $r$空格作主詞，須用名詞；Financial analysts 指「金融分析師」，複數名詞與動詞 are 呼應；analysis 是不可數名詞，無法在此作主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$In her new position as dean of the university, Dr. Morganti will ______ full responsibility for academic affairs and curricular development.$r$, $r$["resume", "presume", "consume", "assume"]$r$::jsonb, $r$assume$r$, $r$「assume responsibility」是固定搭配，意為「承擔責任」；presume 是「假定」，consume 是「消耗」，語意都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Transferring our ______ facilities to areas with lower labor costs will lead to greater profitability in the long term.$r$, $r$["manufactured", "manufactures", "manufacturing", "manufacturer"]$r$::jsonb, $r$manufacturing$r$, $r$空格修飾名詞 facilities，須用形容詞；manufacturing 是現在分詞作形容詞（製造業的設施），manufacturer 是名詞「製造商」，不能修飾名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Many economists believe that the latest figures show that the risk of inflation has ______ slightly over the past six months.$r$, $r$["limited", "reduced", "cut", "lessened"]$r$::jsonb, $r$lessened$r$, $r$risk 後面沒有受詞，須用不及物動詞；lessened 意為「減輕了」，reduced 是及物動詞，後面必須接受詞（the risk has been reduced 才是被動）。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Hardly ______ of the parts that we ordered are in stock.$r$, $r$["any", "few", "none", "some"]$r$::jsonb, $r$any$r$, $r$「Hardly any」是固定搭配，意為「幾乎沒有」；hardly 本身是否定意味，後面不接 none（雙重否定），也不接 some。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$The warehouse manager has been unable to account ______ the missing supplies.$r$, $r$["by", "for", "to", "with"]$r$::jsonb, $r$for$r$, $r$「account for」是固定片語，意為「解釋、說明（去向）」；account by、account to、account with 都不是慣用搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Product managers ______ performance is considered exceptional will be awarded an annual bonus.$r$, $r$["whose", "who", "which", "whom"]$r$::jsonb, $r$whose$r$, $r$空格後接 performance（名詞），須用所有格關係代名詞 whose；who 是主格，whom 是受格，which 指事物且無所有格形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$With energy prices ______ than ever, many petroleum companies are investing in deep water exploration .$r$, $r$["high", "higher", "highly", "highest"]$r$::jsonb, $r$higher$r$, $r$「than ever」前面須用比較級，higher than ever 意為「比以往任何時候都高」；high 是原級，highest 是最高級，都不能接 than。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Brisbane Associates has revealed that several customers of ______ have recently moved to rival brokerage firms.$r$, $r$["them", "their", "theirs", "themselves"]$r$::jsonb, $r$theirs$r$, $r$of 後面要接獨立所有格，customers of theirs 意為「他們的顧客」；their 是限定詞，不能單獨放在 of 後面，theirs 才是正確形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Mr. Walton’s physical therapist recommended that he ______ the treatment until the swelling has gone down.$r$, $r$["continue", "continued", "has continued", "is continuing"]$r$::jsonb, $r$continue$r$, $r$recommend 後面的 that 子句用假設語氣，動詞用原形 continue；continued、has continued、is continuing 都不符合 recommend that + 原形動詞的句型。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Goods that are returned ______ warranty should be accompanied by proof of purchase.$r$, $r$["with", "under", "over", "on"]$r$::jsonb, $r$under$r$, $r$「under warranty」是固定片語，意為「在保固期內」；with warranty、over warranty、on warranty 都不是慣用說法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Health care workers should always explain the ______ effects of physical exercise to their patients$r$, $r$["benefiting", "benefits", "beneficiary", "beneficial"]$r$::jsonb, $r$beneficial$r$, $r$空格修飾名詞 effects，須用形容詞 beneficial（有益的）；benefits 是名詞或動詞，beneficiary 是「受益人」，都不能修飾名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$Professor Singh argues that the major aid institutions could make better use of the funds that they have at their ______.$r$, $r$["disapproval", "dismissal", "dispersal", "disposal"]$r$::jsonb, $r$disposal$r$, $r$「at one's disposal」是固定片語，意為「任憑支配、可自由運用」；disapproval 是「不贊成」，dismissal 是「解雇」，dispersal 是「散開」，語意都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$Ms. Sato admitted that the sales of her division have been ______ but said she expected better results next month.$r$, $r$["disappointed", "disappointing", "disappointingly", "disappointment"]$r$::jsonb, $r$disappointing$r$, $r$主詞 sales 是事物，描述事物本身「令人失望」要用 -ing 形容詞 disappointing；disappointed 是「感到失望的」，用來形容人的感受。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$The hotel complex is conveniently located next to the freeway ______ five miles of the international airport$r$, $r$["within", "without", "beneath", "beside"]$r$::jsonb, $r$within$r$, $r$「within five miles of」意為「在……五英里範圍內」；without 是「沒有」，beneath 是「在下方」，beside 是「在旁邊」，語意都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$______ Mr. Meyers pointed out at the meeting, centralizing the order processing system will mean standardizing procedures across all business units.$r$, $r$["as", "Such as", "Since", "So"]$r$::jsonb, $r$as$r$, $r$as 在此引導副詞子句，意為「正如……所指出的」，As Mr. Meyers pointed out 是慣用說法；Since 雖可表原因，但本句是引用對方先前的說法，用 as 最自然。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$The human resources manager has warned labor unions that prolonged strikes could ______ the company’s plan to invest in a new plant and lead to layoffs.$r$, $r$["economize", "jeopardize", "monopolize", "penalize"]$r$::jsonb, $r$jeopardize$r$, $r$句意是罷工可能「危及」投資新廠的計畫，jeopardize 意為「危及、危害」；economize 是「節約」，monopolize 是「壟斷」，penalize 是「懲罰」，語意都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$The increase in profits during the third quarter was ______ due to a national advertising campaign.$r$, $r$["almost", "most", "mostly", "much"]$r$::jsonb, $r$mostly$r$, $r$due to 前面須用副詞修飾，mostly（主要地）最合句意；almost 語意不通，most 是形容詞或代名詞，不能修飾 due to。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$Please note that neither Dr. Johnson ______ Dr. Lang is available for consultation on Monday and Friday mornings.$r$, $r$["or", "nor", "but", "and"]$r$::jsonb, $r$nor$r$, $r$「neither...nor」是固定搭配，意為「既不……也不……」；neither 後面必須接 nor，不能接 or、and 或 but。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$The hospital director ______ following allegations of financial mismanagement.$r$, $r$["dismissed", "has been dismissed", "has dismissed", "will dismiss"]$r$::jsonb, $r$has been dismissed$r$, $r$主詞 the hospital director 是「被解職」的一方，須用被動語態；has been dismissed 是現在完成被動式，has dismissed 是主動，語意正好相反。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$______ flexible work time was introduced, productivity levels have improved by almost five percent.$r$, $r$["As", "Before", "Since", "While"]$r$::jsonb, $r$Since$r$, $r$Since 引導的時間子句用過去式，主句用現在完成式 have improved，表示「自從……以來」；Before、While 語意不合，As 不如 since 明確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$Under ______ circumstances are visitors allowed to enter the Research and Development center.$r$, $r$["none", "no", "any", "all"]$r$::jsonb, $r$no$r$, $r$「Under no circumstances」是固定片語，意為「在任何情況下都不」，no 修飾 circumstances；none 不能修飾名詞，any 會讓語意變成肯定，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$The report form must be completed and ______ to the workshop supervisor within 24 hours of an accident.$r$, $r$["substituted", "subscribed", "submitted", "subjected"]$r$::jsonb, $r$submitted$r$, $r$報告表須「提交」給主管，submitted 意為「提交」；substitute 是「代替」，subscribe 是「訂閱」，subject 是「使服從」，語意都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$All personnel are required to report for work, ______ of prevailing weather conditions.$r$, $r$["although", "despite", "even", "regardless"]$r$::jsonb, $r$regardless$r$, $r$「regardless of」是固定片語，意為「不論、不管」；although 是連接詞，後面須接完整子句，不能接 of；despite 後面直接接名詞，despite of 不是正確搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$It is ______ that permission to build will be refused as the site is zoned for residential use only.$r$, $r$["likely", "possibly", "probably", "surely"]$r$::jsonb, $r$likely$r$, $r$It is ______ that 句型中，空格須用形容詞；likely（很可能）是形容詞，possibly、probably、surely 都是副詞，不能放在 be 動詞後面。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$There is ______ chance of the mayor being reelected unless he can restore confidence in the business community.$r$, $r$["few", "least", "low", "little"]$r$::jsonb, $r$little$r$, $r$chance 是不可數名詞，須用 little 修飾，little chance 意為「機會很小」；few 修飾可數名詞，least 是最高級，low 不能直接修飾不可數名詞 chance。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$Food and beverage suppliers will once again be ______ the main sponsors of this years Bellevue city marathon.$r$, $r$["along", "amid", "among", "around"]$r$::jsonb, $r$among$r$, $r$among 後接複數名詞，意為「在……之中」；sponsors 是複數，故用 among；along 是副詞，amid 語意偏向混亂之中，around 是「在周圍」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$The proposed alliance between the two companies fell ______ after they failed to reach an agreement about the transfer of technology.$r$, $r$["through", "down", "out", "over"]$r$::jsonb, $r$through$r$, $r$「fall through」是固定片語，意為「（計畫、談判）破裂、告吹」；fall down 是「倒下」，fall out 是「吵架、掉出」，fall over 是「跌倒」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$The Caribbean islands are still one of the most popular tourist ______ during the winter season.$r$, $r$["situations", "positions", "directions", "destinations"]$r$::jsonb, $r$destinations$r$, $r$句意是加勒比海島嶼是冬季最受歡迎的「旅遊目的地」，tourist destinations 是固定搭配；situations 是「情況」，positions 是「位置」，directions 是「方向」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$______ having an advanced degree in molecular biology, Ms. Dempsey has led several research projects in biotechnology.$r$, $r$["Beneath", "Beside", "Besides", "Between"]$r$::jsonb, $r$Besides$r$, $r$Besides 在此意為「除了……之外（還）」，後接分詞片語 having...；Beside 是「在旁邊」，Between 是「在兩者之間」，Beneath 是「在下方」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$All things ______, the board’s decision to pay a dividend may not have been the right one.$r$, $r$["consider", "considerable", "considerate", "considered"]$r$::jsonb, $r$considered$r$, $r$「All things considered」是獨立分詞構句，意為「總體而言、考慮到一切」；consider 是原形動詞，considerable 是「相當大的」，considerate 是「體貼的」，都不能構成此片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$We ______ to the joint venture if we’d known more about our partner’s real intentions.$r$, $r$["will not agree", "will not have agreed", "would not agree", "would not have agreed"]$r$::jsonb, $r$would not have agreed$r$, $r$if 子句是 if we'd known（與過去事實相反），主句須用 would have + 過去分詞；would not have agreed 是第三條件句的正確形式，would not agree 是第二條件句，時態不配合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$ABC Associates has always ______ to provide its clients with innovative and cost-effective solutions for information management.$r$, $r$["sought", "searched", "prepared", "demanded"]$r$::jsonb, $r$sought$r$, $r$「seek to + 原形動詞」意為「力求、致力於」，has always sought to provide 是正確搭配；search 後面不接 to + 原形動詞作此意，search for 才表示尋找。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$Not one of our representatives ______ participate in the final draft.$r$, $r$["chosen", "were choosing", "have been chosen", "has been chosen"]$r$::jsonb, $r$has been chosen$r$, $r$「Not one of + 複數名詞」後面動詞用單數，主詞是 not one；has been chosen 是單數被動式，have been chosen 是複數，were choosing 時態與語態都錯。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$If John had found the wallet, we ______ you right away.$r$, $r$["called", "would call", "would have called", "would be calling"]$r$::jsonb, $r$would have called$r$, $r$if 子句是過去完成式 had found，主句須用 would have + 過去分詞；would have called 是第三條件句，would call 是第二條件句，時態不配合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$He bought an air conditioner and installed ______ himself.$r$, $r$["them", "it", "him", "your"]$r$::jsonb, $r$it$r$, $r$it 指前面的 air conditioner（單數），作 install 的受詞用受格 it；them 是複數，him 指人，your 是所有格，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$The most successful investors are ______ who can evaluate the effects that strategic challenges will have on a company’s stock price.$r$, $r$["those", "their", "these", "them"]$r$::jsonb, $r$those$r$, $r$those who 是固定用法，those 指「那些人」，後接關係子句 who...；their 是所有格，these 指「這些」，them 是受格，都不能接關係子句修飾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$Many domestic appliances are left to run continuously and ______ consume large amounts of electricity.$r$, $r$["although", "even though", "whereas", "thus"]$r$::jsonb, $r$thus$r$, $r$前後是因果關係：電器一直開著，「因此」耗電量大；thus 是副詞「因此」，although、even though、whereas 都是連接詞，後面須接完整子句，不能直接接動詞 consume。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$Alternative energies will never become economical unless governments ______ incentives to homeowners and corporations.$r$, $r$["is providing", "provide", "provided", "will provide"]$r$::jsonb, $r$provide$r$, $r$unless 子句表未來條件時用現在式，governments provide 是正確形式；will provide 不能用在 unless 子句中，provided 是過去式，語意變成假設語氣。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$With more than 200,000 domestic accidents every year, household safety is not something that should be taken for$r$, $r$["granted", "accepted", "agreed", "given"]$r$::jsonb, $r$granted$r$, $r$「take something for granted」是固定片語，意為「視為理所當然」；accepted、agreed、given 都不能構成此片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$Due to the unusually cool weather last month, the number of visitors to the state*s major theme parks was ______ lower than forecast.$r$, $r$["extremely", "highly", "significantly", "well"]$r$::jsonb, $r$significantly$r$, $r$lower 是比較級，前面須用副詞修飾；significantly（顯著地）是修飾比較級的慣用副詞，extremely 修飾原級形容詞（如 extremely low），不修飾比較級 lower。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$The professor praised him for his ______ the class when she was sick.$r$, $r$["assist", "to assist", "assisting", "assisted"]$r$::jsonb, $r$assisting$r$, $r$for 後面接動名詞；praised him for assisting（讚揚他協助）是正確句型，to assist 是不定詞，不能放在 for 後面。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$According to the Financial Times, the prime rate ______ up slightly even without the housing boom.$r$, $r$["would have gone", "will have gone", "were to go", "was going"]$r$::jsonb, $r$would have gone$r$, $r$「even without the housing boom」帶有假設意味（即使沒有房市熱潮），用 would have gone 表與過去事實相反的推測；was going 雖合文法，但無法傳達「即使沒有……也會」的假設語氣。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$I am honored to accept this award ______ our departed director.$r$, $r$["in light of", "because of", "on account of", "on behalf of"]$r$::jsonb, $r$on behalf of$r$, $r$句意是「代表已故的主任」接受獎項，on behalf of 意為「代表」；in light of 是「鑑於」，because of 是「因為」，on account of 是「由於」，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$Many scientists doubt the safety of mineral water and encourage people to drink ______ water instead.$r$, $r$["boil", "the boil", "boiling", "boiled"]$r$::jsonb, $r$boiled$r$, $r$water 是「被煮開的」，須用過去分詞作形容詞；boiled water 意為「開水」，boiling water 是「正在沸騰的水」，語意不同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$The CEO's personal experience was itself a ______ story.$r$, $r$["touching", "touched", "touchy", "to touch"]$r$::jsonb, $r$touching$r$, $r$story 是事物，描述其「令人感動」用 -ing 形容詞 touching；touched 是「感到感動的」，用來形容人，touchy 是「敏感易怒的」，語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$______ such a problem before, the CEO knows how complicated it can be and how long it will take to solve it.$r$, $r$["Dealt with", "Dealt in", "Having dealt with", "Being dealt with"]$r$::jsonb, $r$Having dealt with$r$, $r$分詞構句的主詞 the CEO 在主要動作之前「已經處理過」此類問題，須用完成式分詞 Having dealt with；Dealt with 是過去分詞，語態被動，語意錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 48, $r$Weather ______, the morning activity will be a hike in the mountains or, for those who are interested in fine art, a visit to the museum.$r$, $r$["permits", "permit", "permitted", "permitting"]$r$::jsonb, $r$permitting$r$, $r$「Weather permitting」是獨立分詞構句，意為「天氣允許的話」；permits 是動詞，須有主詞，permitted 是過去分詞，語意被動，都不能構成此片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 22
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 48);
