-- TOEIC full Reading tests 1-6, converted to online practice questions.
-- Source: Wei's own files (Google Drive folder 多益專區), Wei confirmed
-- 2026-12-09 they are his own materials; he chose online questions over PDF
-- download. Stored as reading_passages (category 'reading-test', TOEIC
-- sort_order 23-40) so the existing reading API/UI (modes, submit, history,
-- mistake book) works with zero new server code. Scores are raw counts only;
-- nothing converts to a TOEIC score. Non-official: not affiliated with ETS.
-- Idempotent (WHERE NOT EXISTS guards on (zone, sort_order) and
-- (passage_id, q_index); safe to rerun).
--
-- COUNT RECONCILIATION (verified against the source PDFs):
--   Test 1 (18-reading-1.pdf): Part 5 40 / Part 6 12 / Part 7 48 = 100 questions; answer key: none.
--   Test 2 (14-reading-2.pdf): Part 5 40 / Part 6 12 / Part 7 48 = 100 questions; answer key: full.
--   Test 3 (17-reading-3.pdf): Part 5 40 / Part 6 12 / Part 7 48 = 100 questions; answer key: full.
--   Test 4 (15-reading-4.pdf): Part 5 40 / Part 6 12 / Part 7 48 = 100 questions; answer key: full.
--   Test 5 (12-reading-5.pdf): Part 5 40 / Part 6 12 / Part 7 48 = 100 questions; answer key: full.
--   Test 6 (16-reading-6.pdf): Part 5 40 / Part 6 12 / Part 7 48 = 100 questions; answer key: full.
-- TOTAL: 600 questions across 6 tests.
--
-- ANSWER-KEY COVERAGE: Test 6 has a full printed answer key with
-- per-question explanations (used verbatim in Traditional Chinese). Tests 1-5
-- were solved from the passages / grammar rules where no key was present in
-- the file; every solved answer carries a confidence flag in the JSON source
-- (see ~/workspace/proactivity/toeic-reading-tests/test<N>.json).
-- LOW-CONFIDENCE ANSWERS: none.
-- EXCLUDED QUESTIONS: none.

-- Test 1 Part 5 單句填空 (sort_order 23)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 1 — Part 5 單句填空$r$, $r$Part 5 單句填空：每題有一個空格，從四個選項中選出最適合填入空格的字詞。第 101–140 題。$r$, $r$hard$r$, 23
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$We are relying on the ______ of everyone in the department to meet the deadline on this project.$r$, $r$["collaborate", "collaborator", "collaboration", "collaboratively"]$r$::jsonb, $r$collaboration$r$, $r$空格前有定冠詞 the，後接 of，需要名詞；collaboration 是名詞「合作」，語意也最合適。collaborator 是「合作者」，collaboratively 是副詞，皆不合文法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$As soon as Ms. Lark ______ the documents, I will put them in an envelope and mail them.$r$, $r$["is signing", "will sign", "signed", "signs"]$r$::jsonb, $r$signs$r$, $r$as soon as 引導的時間副詞子句中，用現在簡單式代替未來式，主詞 Ms. Lark 為第三人稱單數，故用 signs。will sign 不可用於時間子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Since so few people were able to attend, we decided to put ______ the meeting until next week.$r$, $r$["off", "on", "up", "in"]$r$::jsonb, $r$off$r$, $r$put off 是固定片語，意為「延期」。put on 是「舉辦、穿上」，put up 是「張貼、留宿」，語意皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$The amount they paid the consultant is quite low and not fair ______ for the high quality of work he did.$r$, $r$["expenditure", "disbursement", "compensation", "indebtedness"]$r$::jsonb, $r$compensation$r$, $r$compensation 指「報酬、補償」，與 paid、fair 搭配，語意為工作應得的合理報酬。expenditure 是「支出」，disbursement 是「付款」，indebtedness 是「負債」，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$______ the office is located in a prime downtown location, the rent is actually not very high.$r$, $r$["Because", "Although", "Even", "Therefore"]$r$::jsonb, $r$Although$r$, $r$前後句為讓步關係（地點好，但租金不高），應用 Although。Because 表原因，Therefore 表結果，語意相反。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$If you place your desk ______ those two windows, you will be able to take advantage of the natural sunlight.$r$, $r$["through", "between", "inside of", "from"]$r$::jsonb, $r$between$r$, $r$two windows 是兩個窗戶，介於兩者之間用 between。through 表「穿過」，from 表「從」，語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Several members of the audience left the auditorium before the speaker ______ his speech.$r$, $r$["finishing", "have finished", "had finished", "had been finished"]$r$::jsonb, $r$had finished$r$, $r$left 是過去式，演講結束發生在離開之前，須用過去完成式 had finished。have finished 是現在完成式，時態不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$______ we expected work on this project to be finished by June, but now it looks as though we will need a few more weeks.$r$, $r$["initial", "Initiate", "Initiative", "Initially"]$r$::jsonb, $r$Initially$r$, $r$空格修飾整個句子，須用副詞 Initially「起初」。initial 是形容詞，Initiate 是動詞，Initiative 是名詞，詞性皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$We hope to see a substantial ______ in sales by the end of the quarter.$r$, $r$["rise", "raise", "up", "elevate"]$r$::jsonb, $r$rise$r$, $r$rise in sales 是固定搭配，指「銷售額上升」；rise 是名詞。raise 多作動詞或指「加薪」，elevate 是動詞，皆不能接 in。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Mr. Kim expects ______ with several clients during his trip to the coast.$r$, $r$["meet", "meeting", "to meet", "meets"]$r$::jsonb, $r$to meet$r$, $r$expect 後接不定詞 to meet，構成 expect to do 的固定用法。meeting 是動名詞，不能接在 expect 後。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Anyone who remains ______ in finding out more about this opportunity should contact the program director.$r$, $r$["interest", "interested", "interesting", "interests"]$r$::jsonb, $r$interested$r$, $r$be interested in 是固定片語，意為「對……感興趣」，主詞 anyone 是感到興趣的人，用過去分詞 interested。interesting 是「令人感興趣的」，用來形容事物。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Because of our large backlog, we won't be able to review your request ______ Friday.$r$, $r$["to", "soon", "until", "as"]$r$::jsonb, $r$until$r$, $r$won't be able to... until Friday 表示「要到星期五才能」，符合積壓案件多的語境。to 和 as 不能表達此意，soon 是副詞，位置不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Unless you have a minimum of five years' experience in this field, you won't ______ for the job.$r$, $r$["qualify", "quantify", "quantity", "qualification"]$r$::jsonb, $r$qualify$r$, $r$qualify for the job 是固定搭配，意為「符合資格」。quantify 是「量化」，quantity 和 qualification 是名詞，詞性或語意皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$Dr. Chantal ______ in Europe this week, but she will be back in the office next Monday.$r$, $r$["travel", "have traveled", "did travel", "is traveling"]$r$::jsonb, $r$is traveling$r$, $r$this week 表示本週正在進行的暫時性安排，用現在進行式 is traveling。travel 是現在簡單式，表習慣性動作，不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$It really is a very informative article if you ______ a few minor factual errors.$r$, $r$["overhead", "overload", "overstay", "overlook"]$r$::jsonb, $r$overlook$r$, $r$overlook 在此意為「忽略、忽視」，指忽略文章中的小錯誤。overhead 是名詞「開銷」，overload 是「超載」，overstay 是「逗留過久」，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$If you leave the office early this afternoon, you ______ the holiday party we have planned.$r$, $r$["miss", "will miss", "have missed", "are missing"]$r$::jsonb, $r$will miss$r$, $r$if 條件句表未來可能發生的事，主要子句用未來式 will miss。miss 是現在式，have missed 是完成式，時態皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$______ with your supervisor directly about this problem is probably the best way to handle it.$r$, $r$["Speak", "Speaks", "Speaking", "Will speak"]$r$::jsonb, $r$Speaking$r$, $r$空格處作主詞，須用動名詞 Speaking。Speak 是原形動詞，Speaks 是第三人稱單數，Will speak 是未來式，皆不能作主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Any employee who has worked here a minimum of two years ______ eligible for a raise.$r$, $r$["is", "are", "be", "have"]$r$::jsonb, $r$is$r$, $r$主詞 Any employee 是單數，動詞須用 is。are 和 have 是複數動詞，be 不能單獨作述語動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$We probably should put some money aside in a special ______ to ensure that we can meet these extra expenses.$r$, $r$["account", "accountant", "accounting", "accountable"]$r$::jsonb, $r$account$r$, $r$special account 指「特別帳戶」，用來存錢以備支出。accountant 是「會計師」，accounting 是「會計學」，accountable 是形容詞「應負責的」，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$It will be difficult to go back and change the details of the contract ______ it has been signed.$r$, $r$["by", "once", "during", "following"]$r$::jsonb, $r$once$r$, $r$once 在此作連接詞，意為「一旦」，指合約一經簽署就很難更改。by 和 during 不能引導此類子句，following 須接名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$Roger decided not to accept the job ______ the salary he was offered was a good deal less than he had hoped for.$r$, $r$["unless", "since", "though", "despite"]$r$::jsonb, $r$since$r$, $r$前後句為因果關係（薪水比期望低，所以拒絕工作），應用 since「因為」。unless 表條件，though 表讓步，despite 後接名詞，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$Miranda gained a lot of ______ into French culture while living and working in Paris all those years.$r$, $r$["inspire", "inside", "insight", "inspect"]$r$::jsonb, $r$insight$r$, $r$insight into 是固定搭配，意為「對……的深入了解」。inspire 是動詞「啟發」，inside 是「裡面」，inspect 是「檢查」，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$We ______ have job openings in this office, so I suggest you submit your application to another department of the company.$r$, $r$["seldom", "always", "usually", "often"]$r$::jsonb, $r$seldom$r$, $r$下文建議對方去別的部門應徵，說明此辦公室很少有職缺，故用 seldom。always、usually、often 皆與建議矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$We cannot do anything to correct the problem if no one is willing to take ______ for the mistakes that were made.$r$, $r$["response", "responsible", "responsibly", "responsibility"]$r$::jsonb, $r$responsibility$r$, $r$take responsibility for 是固定片語，意為「承擔責任」。response 是「回應」，responsible 是形容詞，responsibly 是副詞，詞性皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$If the weather hadn't been so bad, more people ______ up for the meeting.$r$, $r$["showed", "shown", "had shown", "would have shown"]$r$::jsonb, $r$would have shown$r$, $r$If 過去完成式 hadn't been...，主要子句須用 would have + 過去分詞，表示與過去事實相反的假設。showed 和 had shown 皆不符合假設語氣。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$Mr. Smithers is not in the office right now, but you could ______ him on his cell phone.$r$, $r$["call", "to call", "calling", "will call"]$r$::jsonb, $r$call$r$, $r$could 後接原形動詞 call。to call、calling 和 will call 皆不能接在 could 後。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$I considered ______ for a job with that company, but I finally decided to stay where I am.$r$, $r$["apply", "to apply", "applying", "applied"]$r$::jsonb, $r$applying$r$, $r$consider 後接動名詞，consider applying for a job 是固定用法。to apply 和 applied 皆不能接在 consider 後。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$In order to ______ expenses on our trip, we have decided to stay at a less luxurious hotel.$r$, $r$["minimal", "minimize", "minimum", "miniature"]$r$::jsonb, $r$minimize$r$, $r$in order to 後接原形動詞，minimize 意為「使……減至最少」，符合節省開支的語境。minimal 是形容詞，minimum 是名詞，miniature 是「微型的」，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Everybody ______ that the new city theater is a great improvement over the old one.$r$, $r$["agree", "agrees", "have agreed", "agreements"]$r$::jsonb, $r$agrees$r$, $r$主詞 Everybody 是單數不定代名詞，動詞須用第三人稱單數 agrees。agree 是複數動詞，have agreed 時態不合，agreements 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$After the conference in Honolulu, I plan to catch a plane ______ Tokyo.$r$, $r$["to", "by", "at", "on"]$r$::jsonb, $r$to$r$, $r$catch a plane to Tokyo 表示目的地，用介系詞 to。by、at、on 皆不能表示「前往某地」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$Neither the bus ______ the train will get you to the meeting on time.$r$, $r$["either", "and", "nor", "or"]$r$::jsonb, $r$nor$r$, $r$neither... nor... 是固定搭配，意為「既不……也不……」。neither 後不可接 either、and 或 or。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$The play last night wasn't bad, but I thought the one we saw last week was ______.$r$, $r$["entertained", "entertainment", "most entertaining", "more entertaining"]$r$::jsonb, $r$more entertaining$r$, $r$比較上週看的戲與昨晚的戲，兩者比較用比較級 more entertaining。most entertaining 是最高級，須比較三者以上；entertained 是動詞過去分詞，語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$After you have reviewed those documents, ______ them on my desk.$r$, $r$["leave", "to leave", "leaving", "have left"]$r$::jsonb, $r$leave$r$, $r$祈使句應用原形動詞 leave，意為「把文件留在我的桌上」。to leave、leaving 和 have left 皆不能作祈使句的動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$I never eat in the cafeteria because I don't like the ______ of food they offer.$r$, $r$["select", "selective", "selection", "selectively"]$r$::jsonb, $r$selection$r$, $r$the selection of food 指「食物的選擇、種類」，須用名詞。select 是動詞，selective 是形容詞「挑剔的」，selectively 是副詞，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$We have been ______ this space for the past seven years and would like to stay for at least another seven.$r$, $r$["rent", "rents", "rented", "renting"]$r$::jsonb, $r$renting$r$, $r$have been + 現在分詞構成現在完成進行式，renting 表示持續租用此空間七年。rent 是原形，rents 是第三人稱單數，rented 是過去分詞，皆不能接在 have been 後。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$Of all the reports I have read about the situation, this one is certainly the ______.$r$, $r$["more comprehensive", "most comprehensive", "comprehensive", "comprehension"]$r$::jsonb, $r$most comprehensive$r$, $r$Of all the reports... 表示在所有報告中比較，須用最高級 most comprehensive。more comprehensive 是比較級，僅比較兩者。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$We plan on ______ at least a week at the beach next month.$r$, $r$["spend", "to spend", "spending", "may spend"]$r$::jsonb, $r$spending$r$, $r$plan on 後接動名詞，plan on spending 是固定用法。to spend、spend 和 may spend 皆不能接在 plan on 後。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$I have asked the new assistant ______ me put the mailing together.$r$, $r$["helped", "can help", "helping", "to help"]$r$::jsonb, $r$to help$r$, $r$ask 某人 to do 某事是固定用法，ask the assistant to help me。helped 是過去式，can help 須接 that 子句，helping 不能接在 ask 後。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$We decided to have the entire office ______ before the conference next month.$r$, $r$["painted", "painter", "painting", "paint"]$r$::jsonb, $r$painted$r$, $r$have + 受詞 + 過去分詞表示「請人做某事」，have the office painted 意為「請人把辦公室粉刷好」。paint 是原形，painter 是名詞，painting 是動名詞，皆不合此結構。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$I ______ in an apartment ever since I sold my house last summer.$r$, $r$["live", "lived", "am living", "have been living"]$r$::jsonb, $r$have been living$r$, $r$ever since 搭配現在完成進行式 have been living，表示從去年夏天賣房後一直住在公寓至今。live 是現在式，lived 是過去式，am living 是現在進行式，皆不能與 ever since 搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 23
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
-- Test 1 Part 6 短文填空 (sort_order 24)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 1 — Part 6 短文填空$r$, $r$【第 141–143 題】電子郵件

From: marina@company.com
To: larry@larryinc.com
Subject: Car

Hi Larry,

I hope everything is going well with your business. I'm writing to ask if you would do me a tremendous favor. A client will be visiting from out of town tomorrow. We have meetings and appointments planned at several different locations around the city, and I was expecting to use my car to get to them. Unfortunately, it broke down yesterday and is now at the garage. The ______ says he can't have it repaired and ready for me until sometime next week. So I was wondering if I could ______ your car tomorrow. I would pick it up at your house in the morning and bring it back to you by early evening. I would even drop you off at the subway station so you could get to work. Please ______ me know if you can help me out. I would greatly appreciate it.

Thanks,
Marina

【第 144–146 題】退貨政策說明

Store Return Policy

You may return your purchase to the store for a complete refund at any time and for any reason ______ 60 days of the purchase date. You must return your purchase in ______ original packaging, and you must include all parts. Returns must be accompanied by the receipt as proof of place and date of purchase. Any item that is obviously used or mishandled or that is missing parts is not returnable. You may choose to receive your refund in the form of ______ cash or store credit. Please direct any questions about this policy to the store manager.

【第 147–149 題】新聞文章

The City Council voted yesterday to ______ ten million dollars in additional funds to expand parking in the downtown commercial district. Shoppers and merchants ______ have long been complaining about the lack of adequate parking downtown. "It simply drives customers away," said Charlene Pembroke, spokesperson for the Downtown Merchants Association. "It hurts our bottom line." A recent poll sponsored by the association showed that more and more shoppers are choosing to spend their time and dollars in suburban malls rather than fight for parking spaces downtown. Pembroke expressed ______ with the decision of the City Council. "On behalf of the members of the Downtown Merchants Association, I thank the City Council for finally showing some sense," she said in an interview yesterday.

【第 150–152 題】公司內部備忘錄

Interoffice Memo
To: All staff
From: P. J. Jenkins, Office Manager
Subject: Out of the office

I will be out of the office for all of next week. In my absence, any questions regarding office procedures should ______ to my assistant, Mary Stevens. She will also have the key to the supply closet and can ______ you with any office supplies you may need during this time. If you have been contemplating any large purchase orders, I ask you ______ until my return on August 10. I will be happy to assist with ordering at that time.

Thank you.$r$, $r$hard$r$, 24
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$The ______ says he can't have it repaired and ready for me until sometime next week.$r$, $r$["mechanic", "mechanical", "mechanism", "mechanistic"]$r$::jsonb, $r$mechanic$r$, $r$空格指修車的人，須用名詞 mechanic「修車技工」。mechanical 是形容詞，mechanism 是「機制」，mechanistic 是形容詞，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$So I was wondering if I could ______ your car tomorrow.$r$, $r$["lend", "give", "loan", "borrow"]$r$::jsonb, $r$borrow$r$, $r$Marina 想向 Larry 借車，自己是借用者，應用 borrow。lend 和 loan 都是「借出」，主詞應是車主 Larry，語意相反；give 是「給予」，不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Please ______ me know if you can help me out.$r$, $r$["to let", "lets", "let", "letting"]$r$::jsonb, $r$let$r$, $r$Please let me know 是固定用法，let 後接原形動詞。to let 不能接在 Please 後，lets 是第三人稱單數，letting 是動名詞，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$You may return your purchase to the store for a complete refund at any time and for any reason ______ 60 days of the purchase date.$r$, $r$["without", "within", "during", "while"]$r$::jsonb, $r$within$r$, $r$within 60 days 意為「在 60 天內」，符合退貨期限的語境。without 是「沒有」，during 後接時間段但不表期限，while 引導時間子句，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$You must return your purchase in ______ original packaging, and you must include all parts.$r$, $r$["it", "its", "their", "yours"]$r$::jsonb, $r$its$r$, $r$空格修飾 packaging，須用所有格代名詞；purchase 是單數無生命，指涉它時用 its。it 是主格，their 是複數所有格，yours 是「你的」，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$You may choose to receive your refund in the form of ______ cash or store credit.$r$, $r$["either", "both", "also", "nor"]$r$::jsonb, $r$either$r$, $r$in the form of either cash or store credit 是固定搭配，either... or... 表示「兩者擇一」。both 須接 and，also 和 nor 皆不能與 or 搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$The City Council voted yesterday to ______ ten million dollars in additional funds to expand parking in the downtown commercial district.$r$, $r$["disprove", "reprove", "approve", "improve"]$r$::jsonb, $r$approve$r$, $r$vote to approve 是固定搭配，意為「投票通過（撥款）」。disprove 是「反駁」，reprove 是「譴責」，improve 是「改善」，皆與撥款語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Shoppers and merchants ______ have long been complaining about the lack of adequate parking downtown.$r$, $r$["agree", "equal", "same", "alike"]$r$::jsonb, $r$alike$r$, $r$Shoppers and merchants alike 意為「購物者和商家都一樣」，alike 是副詞，修飾整個主詞。agree 是動詞，equal 和 same 是形容詞，皆不能放在此位置。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Pembroke expressed ______ with the decision of the City Council.$r$, $r$["satisfaction", "satisfactorily", "satisfactory", "satisfy"]$r$::jsonb, $r$satisfaction$r$, $r$expressed 後接名詞受詞，satisfaction「滿意」最合語意。satisfactorily 是副詞，satisfactory 是形容詞，satisfy 是動詞，詞性皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$In my absence, any questions regarding office procedures should ______ to my assistant, Mary Stevens.$r$, $r$["direct", "directed", "be directed", "are directing"]$r$::jsonb, $r$be directed$r$, $r$questions should be directed to... 是被動語態，意為「問題應轉交給……」。direct 是主動，directed 缺少 be，are directing 是進行式，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$She will also have the key to the supply closet and can ______ you with any office supplies you may need during this time.$r$, $r$["instruct", "provide", "require", "arrange"]$r$::jsonb, $r$provide$r$, $r$provide you with... 是固定搭配，意為「提供你……」。instruct 是「指示」，require 是「要求」，arrange 是「安排」，皆不能接 with any office supplies。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$If you have been contemplating any large purchase orders, I ask you ______ until my return on August 10.$r$, $r$["wait", "waiting", "to wait", "may wait"]$r$::jsonb, $r$to wait$r$, $r$ask 某人 to do 某事是固定用法，I ask you to wait。wait 是原形動詞，不能直接接在 ask you 後；waiting 和 may wait 皆不合此結構。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 24
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
-- Test 1 Part 7 閱讀理解 (sort_order 25)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 1 — Part 7 閱讀理解$r$, $r$【第 153–154 題】廣告

Come on down to Herbert's for the annual end-of-the-year sale. Only three days left to get unbelievable prices on selected items.
Men's and Ladies' Sweaters............ $20-$30
All Footwear in Store — 30% off
Childrens Winter Jackets...... $10, $15, or $20 off
Men's Shirts and Pants — Up to 20% off

Coupon: Herbert's $20 off coupon. Good for any purchase exclusive of sale items. One coupon per customer per visit. Good through December 21.

【第 155–158 題】通知

The next meeting of the Techno Business Group will take place on February 23 from noon until 2:00 p.m. at the Woodside Cafe. This is the third in a series of networking events organized for people who are considering starting up a technology business. The intent is to provide a relaxed and casual atmosphere in which to network with other technology business owners and potential business partners. This event is co-sponsored by the Woodside Economic Development Corporation, the Northside Investment Advisory Group, and Woodside Business College.

There is no charge for attending this event beyond the cost of the lunch provided by the cafe ($15/person). The event is open to all who are interested. Membership is not required. However, membership information is available at our website, www.technogroup.com.

A list of upcoming events will be posted on the website soon, or you can call the events coordinator, Janet Selway, at 594-555-9761.

【第 159–160 題】估價單

Steadman Brothers Company — Estimate
Date: May 14
Job description: To paint the premises at 346 Cornwall Avenue, Suite 34. Walls and ceilings. Includes prep work: spackling, sanding, minor repairs, and cleanup after job. Start date May 21, with completion by May 30.
Colors: Ceilings: flat white; Walls: satin light blue
Estimate: $4,000. We require a 25% deposit. Please remit a check for $1,000 made out to Steadman Brothers Company. Balance of $3,000 due upon completion of the job.

Thank you for your business!

【第 161–162 題】廣告

For Rent: First floor of Main Street building suitable for retail. Large display windows facing street, storage area, manager's office, total of 5,000 square feet. Customer parking in rear. In mixed residential/commercial neighborhood convenient to public transportation. Call landlord for further information: 867-555-4825. Open house next Sunday, 2-5 p.m. 436 South Main Street. Looking for something a little different? We have other commercial properties available. Visit our website to see what's available.

【第 163–165 題】旅遊手冊

Sunshine, Inc. — Winter Packages
Has winter got you down? Try a little Sunshine!

We'll whisk you away to a tropical paradise where you can luxuriate in the warm sand and gentle ocean breezes. You'll stay at a luxury beachside hotel with all the amenities. You can spend your days relaxing poolside or take advantage of any of our optional side excursions. If a more active vacation suits your fancy, we also have a variety of hiking, fishing, sailing, and horseback riding trips. See inside to find out more.

Beach Resort Vacations
Seven days, breakfast and dinner included.......... $1500/person (double occupancy)*
Ten days, breakfast and dinner included.............. $2000/person (double occupancy)*
Two weeks, breakfast included............................... $2700/person (double occupancy)*

* subtract $50 a day for single occupancy
All prices exclusive of airfare. Call our office for current prices on airline tickets at 800-555-4300.

【第 166–169 題】文章 — Disaster Loans Available

Disaster relief programs that arose after the Green River overflowed its banks last spring are still in operation, providing assistance to homeowners and businesses alike. Government and private charitable organizations have been making funds available in the form of both loans and grants to people who lost property as a result of the flood. These are monies offered to help families rebuild homes that were washed away and to assist businesses with replacing inventory that was submerged in the flood waters.

In addition, a number of local banks have set up programs for people who need smaller amounts of money to repair lesser damages caused by the disaster. Stateside Bank is one of several banks that have set up a special loan program to make it possible for local residents to complete small jobs, such as repairing flooded basements and replacing waterlogged furnaces. Stateside is offering loans in amounts up to $15,000 per family. The low rate of four percent with a maximum term of ten years makes it possible for working families to take on these loans without undue financial burden. So far, the bank has lent out over $500,000 in these loans, and strong interest in the loans continues. As a result of the continuing interest, the bank has decided to extend the program for three more months. Qualifying families have until December 31 to apply. The bank has earmarked one million dollars for these special disaster-relief loans. Property insurance typically covers fires, storms, and earthquakes but not flood damage unless special flood insurance has been purchased, so this type of loan assistance is crucial to the recovery of the region.

【第 170–172 題】通知

NOTICE

The next meeting of the Oakmont Condo Association will take place on Saturday, September 12 at 1:00 p.m. in the first floor lounge. This is the regular general monthly meeting and is open to all building residents. Items on the agenda will include:
- Fixing the roof: costs, schedule, bid procedure
- Improving visitor parking: whether we need more spaces, possible locations
- Building maintenance crew: whether we need additional workers
- Painting interior halls: we need to vote on a color
In addition, the Social Committee will present their ideas for the annual holiday party and also ask for ideas from the association members. We plan to adjourn at 2:30 p.m., at which time refreshments will be served. All who wish to may stay to enjoy a social hour. The room has been reserved by another group at 5:00 p.m. Please be considerate and leave the room clean.

【第 173–176 題】文章 — Is Breakfast Part of Your Day?

Do you often find yourself feeling sluggish midmorning? Do you reach for coffee, a sugary soda, or a candy bar in order to keep going? Unfortunately, this scenario is all too common. Walk into any office around 11:00 in the morning and you are likely to see desks littered with candy bar wrappers and empty cups. Contrary to what you may think, this is not due to heavy morning workloads. The problem starts earlier in the day, at the breakfast table. There is nothing truer than that old adage, "Breakfast is the most important meal of the day." Some people skip breakfast because they are in a hurry. Others are watching their weight and want to avoid the calories. However, starting the day without breakfast actually ends up causing more problems later in the day. A nutritious breakfast provides you with the energy you need to stay alert and productive throughout the morning. Without it, you end up reaching for that caffeine or candy bar. This gives you a short burst of energy but then leaves you feeling even more tired. And, as everyone knows, candy and soda provide you with only empty calories and no nutritional value. So make breakfast part of your day. It doesn't have to be a huge meal but should be nutritionally balanced. Make sure it includes fruit, protein, and a grain. You'll arrive at the office with the energy you need to tackle whatever is waiting for you at your desk.

【第 177–180 題】信件

July 10, 20—
Roberta Palmer
Marketing Director
The Waldo Company
P.O. Box 295040
Outerbridge, WY 73901

Dear Ms. Palmer,
I very much enjoyed meeting with you yesterday and discussing career opportunities at Waldo. The tour of the Waldo facilities was very informative. The spirit of cooperation among the Waldo staff is quite evident, and the friendly yet professional atmosphere made it seem like such a pleasant place to work. I was especially interested to see the work of the overseas section of the Marketing Department, as international marketing is a particular interest of mine. As I mentioned to you yesterday, I would love to have the opportunity to gain experience in this area.
I am still very much interested in pursuing a possible position at Waldo. You already have my resume and letters of reference, and I would be glad to provide you with any further information you may need. I am enclosing a copy of my review of current innovations in marketing, which I mentioned to you yesterday. It appeared in the March issue of Modern Marketing journal and explains in some detail my thoughts on several of the approaches we discussed yesterday.
Again, thank you for taking the time to meet with me yesterday. I look forward to hearing from you.

Sincerely,
Carlos Lopez

【第 181–185 題】手冊與表格

Professional Development Opportunities
The Human Resources Department is pleased to present a series of professional development opportunities. These workshops are available to all company employees at no charge. The one exception to this is Word Processing training, which is provided by an outside company. See below for further information.

If you are interested in attending any of these workshops, please fill out the attached form and submit it to the Human Resources Department at least two weeks prior to the date of the workshop. Please don't forget to have your supervisor sign to indicate approval. Please address any questions about workshop content or registration procedures to Mr. Clark in the Human Resources Department.

WORKSHOPS
Writing
Business Writing — May 10, 8:00 a.m.-3:00 p.m.
Proposal Writing — May 14, 10:00 a.m.-4:00 p.m.
Technical Writing — May 14, 8:00 a.m.-3:00 p.m. and May 21, 8:00 a.m.-3:00 p.m.
Writing for the Web — May 18, 10:00 a.m.-2:00 p.m.
Instructors: To be determined

Computer Skills
Databases — May 10, 1:00 p.m.-4:00 p.m.
Web Design — May 11, 8:00 a.m.-3:00 p.m.
Word Processing* — May 12, 8:00 a.m.-4:00 p.m.
Instructors: To be determined

The writing workshops will take place in Conference Room A. The computer skills workshops will take place in the training room.

*The cost of this workshop is $250 for the entire day, or $150 for the morning only. If you have any concerns about your ability to pay, speak with Mr. Clark in Human Resources.

Workshop Registration Form
Date: April 12, 20—
Name: Louise Flynn
Department: Public Relations
Title: Public Relations Assistant
I wish to register for the following workshop(s):
Databases — May 10
Web Design — May 11
Approved by supervisor. Please submit to Mr. Clark in the Human Resources Department.

【第 186–190 題】廣告與信件

Wanted: Experienced office manager for small downtown business firm. Organize office procedures, monitor supplies, maintain appointments calendar, organize meetings/events, answer phones, greet clients. Must have minimum three years' experience in a similar position and basic knowledge of office software. Benefits include health, dental, and vision insurance, paid sick leave and vacation days, retirement. Send resume detailing relevant experience and names of three references to: Sylvia Burns, HR Director, P.O. Box 17, Scarborough, ME 04070.

June 14, 20—
Sylvia Burns
HR Director
P.O. Box 17
Scarborough, ME 04070

Dear Ms. Burns:
I am responding to the employment ad you ran in yesterday's Scarborough Times. I believe I am the perfect candidate for the position you advertised. You ask for three years' experience in a similar position, and I have a total of six years' office experience. Until a month ago, I was employed as an administrative assistant at a local engineering firm and was in that position for four years. Before that, while I was still in school, I worked in the school office for two years. I graduated from Scarborough Business College five years ago, and my school records show that I was at the top of my class. In addition, I have taken computer training classes at the Computer Institute and received certificates of expertise in several types of office software.
Aside from my school and work experience, I believe I have the qualities needed to perform well at the job. I am efficient, reliable, adaptable, and friendly. I am good at organizing things and enjoy interacting with clients.
I am enclosing the information you asked for in the ad, including the names and contact information of three people who have agreed to write letters of recommendation for me. Thank you very much. I look forward to meeting you.

Sincerely,
David McHugh

【第 191–195 題】會議議程與電子郵件

Clemson, Inc.
Monthly Staff Meeting
January 10, 20—
Conference Room 3

9:00-9:30 Report from the London office — Nigel Brinkley
9:30-10:00 Quarterly sales report — Maria Bridgewater
10:00-10:30 Marketing plan — Peter O'Hare / Jon Greene
10:30-10:45 Break
10:45-11:30 Budget report — Marta Guzman
11:30-12:00 Personnel issues — Rita Garibaldi
Following the meeting, lunch will be served in Conference Room 1.

To: Maria Bridgewater
From: Jon Greene
Date: January 11, 20—

Hello Maria,

You asked me to let you know about yesterday's staff meeting since you were unable to be there. I'm happy to say that it went quite well. I gave your presentation for you; thank you for the files you sent me for that. The graphs and charts were very helpful. Peter took over the marketing plan report and gave that entire presentation himself. He did a good job and ended up going 15 minutes over his scheduled time, but we all agreed it was worth it. Since Marta needed less time than she anticipated, we were able to end exactly on time. I thought you would want the figures for the budget report, so I'm attaching a copy. You'll want them when you meet with the New York office next week. I'm sorry you had to miss the meeting, but of course if a client needs your help, that must take priority. I hope everything went well with that. Let me know if you need any further information.

Jon

【第 196–200 題】廣告與電子郵件

Executive Transportation Services
Does this describe your situation? You want to give your out-of-town clients the luxury treatment, but your company doesn't want the hassle and expense of maintaining its own fleet of cars. Executive Transportation Services is here to help. We provide transportation in comfortable, luxurious cars driven by certified professional drivers.

FEES
Vehicle Type — Per Hour (in the city) — Per Hour (outside of the city) — Per Day
Luxury Sedan (seats 4-6) — $50 — $65 — $350
Small Limousine (seats 8) — $100 — $125 — $700
Large Limousine (seats 12) — $125 — $135 — $850
Van (seats 20) — $150 — $165 — $1,000

Ask about our Airport Special. We will take you from the airport to any downtown location for $55 per passenger. See our website for limitations and restrictions on this offer.

From: Marcella Hynes
Date: Monday, October 10, 20—
To: Executive Transportation Services
Subject: Hiring your service

I saw your ad in the newspaper recently and am interested in hiring your service. Our company will be hosting four clients from Tokyo next week. They'll be arriving on Sunday and will stay at the Flint Hotel downtown, so I'd like to arrange for a car to meet them at the airport and take them to their hotel. We'll be taking them to visit various sites around the city on Tuesday, so I'd like to hire a car for that entire day. In addition to the clients, two or three of our staff members will be with them, so we'll need a car large enough to accommodate everyone. Then on Wednesday, we plan to take them to visit our factory in Farmingham. A larger group will be going along on that trip, so I'd like to hire a van. Although that is an out of town trip, it's nearby, so I think we'll just need the car for a few hours. Finally, our visitors have an early flight back to Tokyo on Friday morning and will need transportation to the airport. Please let me know if you can accommodate all these needs. Also, let me know how much you require for a deposit, and I'll send a messenger with a check for you right away.

Thank you for your help.
Marcella Hynes$r$, $r$hard$r$, 25
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What is on sale at a 30 percent discount?$r$, $r$["Jackets", "Sweaters", "Shoes and boots", "Shirts and pants"]$r$::jsonb, $r$Shoes and boots$r$, $r$廣告寫明 All Footwear in Store — 30% off，footwear 即鞋靴類。夾克是折價固定金額，毛衣是標價區間，襯衫褲子是最高 20% off。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What can the coupon be used for?$r$, $r$["All items", "All sale items", "All children's items", "All regularly priced items"]$r$::jsonb, $r$All regularly priced items$r$, $r$優惠券寫明 Good for any purchase exclusive of sale items，即只適用於非特價商品，也就是原價商品。不能用於特價品。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Who is the meeting for?$r$, $r$["Business entrepreneurs", "Business professors", "Investment advisors", "Development organizations"]$r$::jsonb, $r$Business entrepreneurs$r$, $r$通知寫明活動是為考慮創立科技事業的人舉辦的 networking 活動，即創業者。教授、投資顧問和發展組織只是主辦或協辦單位。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$How many meetings have already taken place?$r$, $r$["One", "Two", "Three", "Four"]$r$::jsonb, $r$Two$r$, $r$通知說這是系列活動中的第三場（the third in a series），表示之前已舉辦過兩場。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$What is the purpose of the meeting?$r$, $r$["To have lunch", "To meet others with similar interests", "To learn about making investments", "To recruit members"]$r$::jsonb, $r$To meet others with similar interests$r$, $r$通知寫明目的是提供輕鬆氛圍，讓科技創業者彼此交流、認識潛在合作夥伴。午餐只是附帶，並非目的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$What information does Janet Selway offer?$r$, $r$["A schedule of future events", "Reports on past events", "Membership applications", "Cafe lunch menus"]$r$::jsonb, $r$A schedule of future events$r$, $r$通知寫明未來活動清單將公布於網站，或可打電話給活動協調員 Janet Selway 詢問，即她能提供未來活動的時程表。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$When will the painting work begin?$r$, $r$["May 14", "May 12", "May 21", "May 30"]$r$::jsonb, $r$May 21$r$, $r$估價單寫明 Start date May 21，May 14 是估價單日期，May 30 是完工期限。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$How much has to be paid before the work begins?$r$, $r$["$1,000", "$2,500", "$3,000", "$4,000"]$r$::jsonb, $r$$1,000$r$, $r$估價單要求 25% 訂金，請匯 $1,000 支票；$3,000 是完工後付的尾款，$4,000 是總價。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$What is for rent?$r$, $r$["A house", "Office space", "Store space", "An apartment building"]$r$::jsonb, $r$Store space$r$, $r$廣告寫明適合零售（suitable for retail）的臨街一樓店面，屬於商店空間，而非住宅、辦公室或公寓大樓。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$How can you see the space?$r$, $r$["Call the owner for an appointment", "Speak with the property manager", "Visit it next Sunday", "Look at a website"]$r$::jsonb, $r$Visit it next Sunday$r$, $r$廣告寫明 Open house next Sunday, 2-5 p.m.，可直接在下週日參觀。網站只能看其他物件清單，打電話是詢問詳情，而非看現場。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$What kind of business is Sunshine, Inc.?$r$, $r$["A hotel resort", "A travel company", "A cruise ship company", "A package delivery service"]$r$::jsonb, $r$A travel company$r$, $r$Sunshine, Inc. 提供度假套裝行程、飯店住宿與附加行程，屬於旅行社。文中並未說它擁有飯店或郵輪，也不是快遞公司。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$The word "amenities" in line 6 is closest in meaning to$r$, $r$["services", "rooms", "meals", "guests"]$r$::jsonb, $r$services$r$, $r$amenities 指飯店提供的各項便利服務與設施，最接近 services。rooms 是房間，meals 是餐點，guests 是客人，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$What is NOT found in the brochure?$r$, $r$["The office phone number", "Information about trips", "Airline ticket prices", "A list of vacation types"]$r$::jsonb, $r$Airline ticket prices$r$, $r$手冊寫明機票價格請打電話詢問，表示價格未刊登在手冊中。辦公室電話、行程資訊和度假種類都出現在手冊裡。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$What was the disaster?$r$, $r$["A flood", "A fire", "A storm", "An earthquake"]$r$::jsonb, $r$A flood$r$, $r$文章開頭寫明 Green River 氾濫（overflowed its banks），災情是水災。火災、暴風和地震只是文中提到保險通常承保的項目。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$Who qualifies for the Stateside Bank loans?$r$, $r$["Families who lost their homes", "Business owners who lost their inventory", "People who want to buy homes", "Families whose houses had minor damage"]$r$::jsonb, $r$Families whose houses had minor damage$r$, $r$Stateside Bank 的貸款是給需要較小金額修復輕微損害的居民，例如修地下室、換暖爐。失去房屋的家庭適用的是政府與慈善組織的補助。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$When do the Stateside Bank loans have to be repaid?$r$, $r$["Before December 31", "Before next spring", "Within three months", "Within ten years"]$r$::jsonb, $r$Within ten years$r$, $r$文章寫明貸款最長期限為十年（a maximum term of ten years），即須在十年內還清。December 31 是申請截止日，不是還款期限。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$What is the total amount Stateside Bank plans to lend in disaster loans?$r$, $r$["$15,000", "$150,000", "$500,000", "$1,000,000"]$r$::jsonb, $r$$1,000,000$r$, $r$文章寫明銀行已撥出一百萬美元（earmarked one million dollars）作為災害救濟貸款總額。$15,000 是每戶上限，$500,000 是已貸出的金額。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Who is the meeting for?$r$, $r$["Occupants of the building", "Visitors to the building", "Building staff", "Committee heads"]$r$::jsonb, $r$Occupants of the building$r$, $r$通知寫明會議開放給所有 building residents 參加，即大樓住戶。訪客、員工和委員會負責人並非對象。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$Which of the following will NOT be discussed?$r$, $r$["Building repairs", "Hiring staff", "Social events", "Condo fees"]$r$::jsonb, $r$Condo fees$r$, $r$議程包括修屋頂、改善訪客停車、增聘維修人員、粉刷走廊，以及社交委員會的節日派對，唯獨沒有討論公寓管理費（condo fees）。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$The word "adjourn" in line 14 means$r$, $r$["begin", "enjoy", "end", "stay"]$r$::jsonb, $r$end$r$, $r$adjourn 在此意為「休會、結束會議」，We plan to adjourn at 2:30 p.m. 後接著提供茶點，顯然是會議結束。begin 是開始，語意相反。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$Who is this information for?$r$, $r$["Office workers", "Nutritionists", "Dieters", "Cooks"]$r$::jsonb, $r$Office workers$r$, $r$文章以辦公室上午 11 點的景象為例，談上班族不吃早餐的問題，目標讀者是辦公室工作者。營養師、節食者和廚師並非對象。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$What commonly happens around midmorning?$r$, $r$["People start to feel tired.", "The workload gets heavier.", "People clean up their desks.", "There is a scheduled coffee break."]$r$::jsonb, $r$People start to feel tired.$r$, $r$文章寫明上午常感到疲倦（feeling sluggish midmorning），並非工作量變重、清理桌面或有固定咖啡休息時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$The word "skip" in line 10 is closest in meaning to$r$, $r$["share", "omit", "dislike", "prefer"]$r$::jsonb, $r$omit$r$, $r$skip breakfast 意為「不吃早餐、略過早餐」，最接近 omit「省略、略過」。share 是分享，dislike 是不喜歡，prefer 是偏好，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$What does the writer recommend?$r$, $r$["Drink coffee", "Eat at your desk", "Eat low-calorie food", "Have breakfast"]$r$::jsonb, $r$Have breakfast$r$, $r$作者結論是 So make breakfast part of your day，建議吃早餐。喝咖啡、吃低卡食物都不是作者的建議，在桌上吃東西也未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$Why did Carlos write this letter?$r$, $r$["To provide an evaluation of the Waldo company", "To inquire about job openings at Waldo", "To follow up on a job interview", "To offer Ms. Palmer a job"]$r$::jsonb, $r$To follow up on a job interview$r$, $r$Carlos 前一天已與 Palmer 女士面談並參觀公司，此信是面談後的跟進致謝信。他不是來評估公司、詢問職缺或提供工作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$The word "evident" in paragraph 1, line 3 is closest in meaning to$r$, $r$["nice", "clear", "unusual", "needed"]$r$::jsonb, $r$clear$r$, $r$evident 意為「明顯的、清楚的」，指合作精神顯而易見，最接近 clear。nice 是「美好的」，unusual 是「不尋常的」，needed 是「需要的」，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$What does Carlos say about international marketing?$r$, $r$["He spent a year overseas in college.", "He is an international expert in this area.", "He would like to expand his experience.", "He thinks the company should be more involved."]$r$::jsonb, $r$He would like to expand his experience.$r$, $r$Carlos 寫道 I would love to have the opportunity to gain experience in this area，表示希望擴展國際行銷方面的經驗。他並未說自己已是專家或曾在海外待一年。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$What did Carlos send with the letter?$r$, $r$["A copy of an article", "A journal he wrote", "A resume", "A reference letter"]$r$::jsonb, $r$A copy of an article$r$, $r$Carlos 寫道 I am enclosing a copy of my review（他撰寫的評論文章影本）。履歷和推薦信是他之前已提供的，不是隨信附上的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Which workshop is offered twice?$r$, $r$["Business Writing", "Proposal Writing", "Technical Writing", "Writing for the Web"]$r$::jsonb, $r$Technical Writing$r$, $r$Technical Writing 列出 May 14 和 May 21 兩個日期，是唯一開設兩次的課程。Business Writing、Proposal Writing 和 Writing for the Web 各只有一個日期。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$Which workshop is offered in the afternoon only?$r$, $r$["Writing for the Web", "Databases", "Web Design", "Word Processing"]$r$::jsonb, $r$Databases$r$, $r$Databases 是 May 10 下午 1:00-4:00，唯一僅在下午開設的課程。Writing for the Web 是上午 10 點至下午 2 點，Web Design 和 Word Processing 都是全天。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$Where will Louise go to take her workshops?$r$, $r$["Human Resources Department", "Public Relations Office", "Conference Room A", "Training room"]$r$::jsonb, $r$Training room$r$, $r$Louise 報名的是 Databases 和 Web Design，屬於電腦技能課程，手冊寫明電腦技能課程在 training room 舉行。寫作課程才在 Conference Room A。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$How much will Louise pay for her workshops?$r$, $r$["$0", "$150", "$250", "$500"]$r$::jsonb, $r$$0$r$, $r$手冊寫明所有課程免費，唯一例外是 Word Processing 課程要收費；Louise 報名的兩門課都不收費，故付 $0。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$Who had to sign Louise's form?$r$, $r$["Her co-worker", "Human Resources", "The instructor", "Her supervisor"]$r$::jsonb, $r$Her supervisor$r$, $r$手冊要求表格須經主管簽名表示核准（have your supervisor sign），表格上也寫明 Approved by supervisor。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$When did the ad appear in the newspaper?$r$, $r$["June 13", "June 14", "June 15", "June 16"]$r$::jsonb, $r$June 13$r$, $r$信件日期是 June 14，David 寫道廣告刊登在「昨天的」報紙上，因此廣告出現於 June 13。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$Which of the following types of insurance is NOT mentioned as a job benefit?$r$, $r$["Life", "Health", "Dental", "Vision"]$r$::jsonb, $r$Life$r$, $r$廣告列出的福利包括 health、dental 和 vision 保險，唯獨沒有 life 保險。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$What position is David applying for?$r$, $r$["Human resources director", "Administrative assistant", "Office manager", "Engineer"]$r$::jsonb, $r$Office manager$r$, $r$廣告徵求的是 experienced office manager，David 回信應徵的也是此職。Administrative assistant 是他先前的工作，不是應徵的職位。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$How many years did David work at his most recent job?$r$, $r$["Two", "Three", "Four", "Six"]$r$::jsonb, $r$Four$r$, $r$David 寫道最近一份工作是在工程公司擔任行政助理四年（in that position for four years）。六年是他的總工作年資，兩年是在學時的工作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$What did David enclose with his letter?$r$, $r$["Letters of recommendation", "A training certificate", "His school records", "A resume"]$r$::jsonb, $r$A resume$r$, $r$廣告要求寄送履歷及三位推薦人的姓名，David 回信說隨信附上廣告要求的資料，包括推薦人姓名與聯絡方式，因此附上了履歷。他附的是推薦人的姓名，不是推薦信本身。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$Who gave the quarterly sales report?$r$, $r$["Jon Greene", "Maria Bridgewater", "Peter O'Hare", "Marta Guzman"]$r$::jsonb, $r$Jon Greene$r$, $r$Jon 在信中說 I gave your presentation for you，即他代 Maria 做了季度銷售報告。議程上原定報告人是 Maria，但她缺席。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$What time did the meeting end?$r$, $r$["11:30", "11:45", "12:00", "12:15"]$r$::jsonb, $r$12:00$r$, $r$議程最後一項在 11:30-12:00，Jon 說會議準時結束（end exactly on time），因此是 12:00。午餐在會後供應。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$Why did Jon send the e-mail to Maria?$r$, $r$["To ask her for some files", "To report on the meeting", "To tell her about a client who needs help", "To find out why she was absent from the meeting"]$r$::jsonb, $r$To report on the meeting$r$, $r$Jon 開頭寫道 You asked me to let you know about yesterday's staff meeting，目的是向缺席的 Maria 報告會議情形。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$What did Jon attach to the e-mail he sent Maria?$r$, $r$["Charts and graphs", "A meeting agenda", "The lunch menu", "The budget report"]$r$::jsonb, $r$The budget report$r$, $r$Jon 寫道 I'm attaching a copy（of the figures for the budget report），附件是預算報告的數字。圖表是 Maria 先前寄給他的，不是他附上的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$Where was Maria yesterday?$r$, $r$["Sick at home", "With a client", "At the New York office", "At the staff meeting"]$r$::jsonb, $r$With a client$r$, $r$Jon 寫道 if a client needs your help, that must take priority，暗示 Maria 昨天因客戶有事而缺席。她並非在紐約辦公室，也不是生病在家。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$How much does it cost to rent a luxury sedan for one day?$r$, $r$["$50", "$65", "$350", "$700"]$r$::jsonb, $r$$350$r$, $r$價目表上 Luxury Sedan 的 Per Day 欄位是 $350。$50 是市內每小時價，$65 是市外每小時價。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$How much does a trip to the airport cost?$r$, $r$["$55 for each person", "$55 for each hour", "$55 for each car", "$55 for the entire day"]$r$::jsonb, $r$$55 for each person$r$, $r$Airport Special 寫明 $55 per passenger，即每人 $55。不是每小時、每輛車或每天的價格。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$What size car should Ms. Hynes hire on Tuesday?$r$, $r$["Luxury sedan", "Small limousine", "Large limousine", "Van"]$r$::jsonb, $r$Small limousine$r$, $r$週二一行人是 4 位客戶加 2-3 位員工，共 6-7 人；豪華轎車最多坐 6 人不夠，小型禮車坐 8 人剛好。大型禮車和廂型車都過大。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$How much will Ms. Hynes pay per hour for transportation on Wednesday?$r$, $r$["$125", "$135", "$150", "$165"]$r$::jsonb, $r$$165$r$, $r$週三要租廂型車（van）去市外的工廠，價目表上 Van 的市外每小時價是 $165。$150 是市內價。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$When will the clients return home?$r$, $r$["Sunday", "Monday", "Wednesday", "Friday"]$r$::jsonb, $r$Friday$r$, $r$信中寫道訪客週五早上搭早班機回東京（an early flight back to Tokyo on Friday morning）。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 25
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
-- Test 2 Part 5 單句填空 (sort_order 26)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 2 — Part 5 單句填空$r$, $r$Part 5 單句填空：每題有一個空格，從四個選項中選出最適合填入空格的字詞。第 101–140 題。$r$, $r$hard$r$, 26
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$Both companies are ______ the same business.$r$, $r$["in", "with", "from", "through"]$r$::jsonb, $r$in$r$, $r$in 表示「從事同一行業」，兩家公司都在同一行業。with 會讓語意變成「和……一起」，不合邏輯；from 表來源，through 表穿過，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$______ there were so many options, everyone was satisfied.$r$, $r$["If", "Why", "Because", "When"]$r$::jsonb, $r$Because$r$, $r$Because 表因果：選項太多，所以大家都滿意。If 表條件，Why 和 When 是疑問詞或關係詞，不合句意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$If they ______ more aware of the trends, they could have avoided bankruptcy.$r$, $r$["were", "are", "have been", "had been"]$r$::jsonb, $r$had been$r$, $r$與過去事實相反的假設，if 子句要用過去完成式 had been。were 是過去式，are 是現在式，have been 是現在完成式，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Make checks ______ to the company.$r$, $r$["paid", "payable", "paying", "pay"]$r$::jsonb, $r$payable$r$, $r$使役動詞 make 後接形容詞 payable（應付的），相當於 which are paid 的簡化說法。paid 是過去分詞，paying 是現在分詞，pay 是原形動詞，皆不能接在 make 後作此用法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Ms. Bolton is both a strong manager ______ a skilled negotiator.$r$, $r$["or", "with", "and", "though"]$r$::jsonb, $r$and$r$, $r$both...and 是固定配對連接詞，and 才能與 both 搭配。or、with、though 都不能與 both 配對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$______ the stockbrokers said the market was healthy, they refused to invest more money.$r$, $r$["Because", "Although", "In addition", "So"]$r$::jsonb, $r$Although$r$, $r$雖然經紀人說市場健康，他們卻拒絕投資，語意轉折，用 Although。Because 表原因，In addition 表補充，So 表結果，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$The seminar will adjourn ______ five o'clock.$r$, $r$["in", "on", "at", "the"]$r$::jsonb, $r$at$r$, $r$特定時間點 five o'clock 前用 at。in 用於較長時段，on 用於日期，the 是冠詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Marketing is important; ______, we're hiring a new public relations firm.$r$, $r$["therefore", "even though", "nevertheless", "but"]$r$::jsonb, $r$therefore$r$, $r$行銷很重要，所以聘請新公關公司，是因果關係，用 therefore。even though、nevertheless、but 皆表轉折。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$The secretary had the messenger ______ the envelope as soon as possible.$r$, $r$["delivering", "to deliver", "deliver", "delivered"]$r$::jsonb, $r$deliver$r$, $r$使役動詞 had 後接原形動詞 deliver。delivering 是現在分詞，to deliver 是不定詞，delivered 是過去分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$The board meetings usually ______ on time.$r$, $r$["have started", "start", "are starting", "have been starting"]$r$::jsonb, $r$start$r$, $r$usually 表習慣性動作，用現在簡單式 start，主詞 meetings 是複數。have started 暗示動作始於過去，are starting 表正在進行，have been starting 表自過去持續至今，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Everyone was disappointed to hear that the company's proposal was ______.$r$, $r$["turned up", "turned on", "turned away", "turned down"]$r$::jsonb, $r$turned down$r$, $r$提案被「拒絕」，用 turned down。turned up 是出現，turned on 是打開，turned away 是打發走。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Even though the exchange rate was high, we ______ from them.$r$, $r$["buy", "must have bought", "had to buy", "had better buy"]$r$::jsonb, $r$had to buy$r$, $r$雖然匯率很高，我們「不得不」向他們買，過去的必要性用 had to buy。buy 是現在式，must have bought 表過去的推測，had better buy 表建議。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$______ Dr. Rossi hired the new assistant, the office has become more organized.$r$, $r$["When", "Before", "While", "Since"]$r$::jsonb, $r$Since$r$, $r$自從 Rossi 博士聘了新助理，辦公室變得更有條理，因果關係用 Since。When 需主句用過去式才平行，Before 與現在完成式 have become 不合，While 表雖然或同時。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$Mr. Cutler will ______ as president.$r$, $r$["step out", "step down", "step from", "step through"]$r$::jsonb, $r$step down$r$, $r$Cutler 將「卸任」總裁職務，step down 意為辭職下台。step out 是走出，step from 是從……走下，step through 是穿過。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$Ms. Silva sent the memo ______ it had been approved.$r$, $r$["so", "but", "after", "until"]$r$::jsonb, $r$after$r$, $r$備忘錄在核准「之後」才寄出，時間先後關係用 after。so 表結果，but 表轉折，until 表直到……為止。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$It's time to take advantage of current ______ rates.$r$, $r$["interesting", "interest", "interested", "interests"]$r$::jsonb, $r$interest$r$, $r$interest rates 是固定搭配，interest 作名詞修飾 rates。interesting 是現在分詞，interested 是過去分詞，interests 是動詞第三人稱。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$The manager has to ______ the presentation until next week.$r$, $r$["put off", "put with", "put on", "put through"]$r$::jsonb, $r$put off$r$, $r$延後簡報用 put off（postpone）。put with 是忍受，put on 是穿上，put through 是接通電話或使經歷。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$When the directors ______ a profit, they'll be satisfied.$r$, $r$["will see", "are seeing", "see", "have been seeing"]$r$::jsonb, $r$see$r$, $r$未來時間副詞子句中用現在式 see。will see 是未來式，不能用於時間子句；are seeing、have been seeing 中 see 為狀態動詞，不用進行式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$Do ______ an estimate before getting it in writing.$r$, $r$["not ever accept", "never accept", "accept never", "not accept ever"]$r$::jsonb, $r$not ever accept$r$, $r$否定祈使句用 Do not ever + 原形動詞，ever 放在動詞前。never accept 雖然語意接近，但與 do 並用時語序錯誤；accept never、not accept ever 語序皆錯。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$Production went down ______ morale was low.$r$, $r$["even though", "when", "but", "to"]$r$::jsonb, $r$when$r$, $r$生產下降「當時」士氣低落，同時發生的時間關係用 when。even though、but 表對比，to 是介系詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$The distributors will collaborate ______ a British company.$r$, $r$["with", "in", "from", "of"]$r$::jsonb, $r$with$r$, $r$collaborate with 是固定搭配，表示與……合作。in、from、of 皆不能與 collaborate 搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$If banks ______ the number of credit cards, the economy would improve.$r$, $r$["limiting", "limited", "had limited", "are limiting"]$r$::jsonb, $r$limited$r$, $r$第二條件句（與現在事實相反的假設），if 子句用過去式 limited。limiting 是現在分詞，had limited 是過去完成式（第三條件句），are limiting 是現在進行式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$One suggestion was to ______ gasoline taxes.$r$, $r$["raise", "have raised", "be raising", "raising"]$r$::jsonb, $r$raise$r$, $r$was to + 原形動詞，raise 是正確的不定詞形式。have raised 是完成式，be raising、raising 皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$The host will want the total amount ______ before paying the bill.$r$, $r$["checked", "be checked", "checking", "check"]$r$::jsonb, $r$checked$r$, $r$want + 受詞 + 過去分詞（want the amount checked），checked 正確。be checked 多了不必要的 be，checking 是現在分詞，check 是原形動詞，皆不能接在 want 後作此用法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$The new sales manager cooperates with her colleagues; ______, she is a valued member.$r$, $r$["although", "however", "for example", "therefore"]$r$::jsonb, $r$therefore$r$, $r$新經理與同事合作良好，因此是受重視的成員，因果關係用 therefore。although、however 表轉折，for example 需舉具體例子。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$______ our office, Mr. James voted against the proposal.$r$, $r$["Representation", "Representative", "Representing", "Representative of"]$r$::jsonb, $r$Representing$r$, $r$Representing 是分詞構句（reduced modifying phrase），修飾 Mr. James。Representation 是名詞，Representative 是指人的名詞，Representative of 需加 the 並用逗點隔開才成立。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$Paychecks ______.$r$, $r$["are twice distributed a month", "twice a month are distributed", "are distributed twice a month", "a month are distributed twice"]$r$::jsonb, $r$are distributed twice a month$r$, $r$表示頻率的副詞片語 twice a month 可放在句尾，語序為 are distributed twice a month。其他選項副詞位置皆錯誤。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$There has been a decline in local ______ national advertising.$r$, $r$["therefore", "so", "but", "and"]$r$::jsonb, $r$and$r$, $r$本地廣告減少，連帶全國廣告也減少，是並列補充關係，用 and。therefore、so 表因果，but 表轉折，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$______ Mrs. Lee was calling her husband's office, he was calling hers.$r$, $r$["While", "Because", "So", "Then"]$r$::jsonb, $r$While$r$, $r$Lee 太太打電話給丈夫辦公室「同時」，他也打給她，表同時用 While。Because、So、Then 皆表因果或先後。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$The CEOs will meet ______ Chicago next month.$r$, $r$["at", "in", "to", "from"]$r$::jsonb, $r$in$r$, $r$城市前用 in。at 用於小地點，to 表方向，from 表來源，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$The award was contested by one of the ______.$r$, $r$["competitors", "competition", "competing", "competitive"]$r$::jsonb, $r$competitors$r$, $r$by one of the 後接複數名詞指人，competitors 正確。competition 是單數名詞，competing、competitive 是形容詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$The ______ was considered final.$r$, $r$["decisive", "decided", "decision", "deciding"]$r$::jsonb, $r$decision$r$, $r$句子的主詞需用名詞 decision。decisive 是形容詞，decided、deciding 是動詞形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$Mr. Wong once lived ______ New Orleans.$r$, $r$["in", "at", "from", "on"]$r$::jsonb, $r$in$r$, $r$城市 New Orleans 前用 in。at 用於小地點，from 表來源，on 用於表面或日期，皆不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$The report focused on the ______ of the study.$r$, $r$["foundlings", "finds", "findings", "found"]$r$::jsonb, $r$findings$r$, $r$findings 意為「研究結果」。foundlings 指被遺棄的嬰兒，finds 是名詞複數（發現物），found 是 find 的過去式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$The staff ______ the office had been burglarized.$r$, $r$["suspicion", "suspense", "suspicious", "suspected"]$r$::jsonb, $r$suspected$r$, $r$員工「懷疑」辦公室被闖入，過去式動詞 suspected 與 staff 搭配。suspicion、suspense 是名詞，suspicious 是形容詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$______ all the references to verify the information.$r$, $r$["Look by", "Look out", "Look up", "Look to"]$r$::jsonb, $r$Look up$r$, $r$查證資料用 look up（在參考資料中查詢）。look by 是忽略，look out 是小心，look to 是依靠。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$Mary is ______ an excellent writer.$r$, $r$["considerate", "considered", "considerable", "considers"]$r$::jsonb, $r$considered$r$, $r$Mary is considered... 是被動語態，considered 正確。considerate、considerable 是形容詞，considers 是主動現在式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$They ______ the launch of their new company only a year ago.$r$, $r$["announce", "are announcing", "have announced", "announced"]$r$::jsonb, $r$announced$r$, $r$a year ago 是明確的過去時間點，用過去簡單式 announced。announce 是現在式，are announcing 是現在進行式，have announced 是現在完成式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$After re-evaluating the proposal, the agency ______ the contract to us.$r$, $r$["awarding", "had awarded", "awarded", "awards"]$r$::jsonb, $r$awarded$r$, $r$經重新評估後，機構把合約「授予」我們，過去簡單式 awarded。awarding 是現在分詞，had awarded 是過去完成式，awards 是現在式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$My supervisor had me ______ the morning taking inventory.$r$, $r$["spend", "to spend", "spent", "spending"]$r$::jsonb, $r$spend$r$, $r$使役動詞 had 後接原形動詞 spend。to spend 是不定詞，spent 是過去式，spending 是現在分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 26
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
-- Test 2 Part 6 短文填空 (sort_order 27)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 2 — Part 6 短文填空$r$, $r$【第 141–143 題】信件
Chandi Akella
Rapid Technology, Inc.
450 Cherry Circle
Detroit, MI 40355

Dear Ms. Akella:

I was interested to read about your company in the online issue of "Technology Today." Perhaps your company's technology can help us.

I own a candy company in Tennessee. We ______ a variety of kinds of candy which are sold all over the USA and in other countries as well. As part of their work, my employees use heavy equipment and move large boxes every day. Sometimes they fall or hurt their backs. As a result, they ______ days of work. Everyone suffers from this situation.

These accidents cost my company a lot of money, and my employees suffer from health problems.

Rapid Technology's "cobots" may help. I understand that a "cobot" is like a robot. However, it is a robot that collaborates—or works with—people. So, you call it a "cobot." Is that correct? I understand that people are ______ when they work with cobots. However, the article I read only discussed cobots at car companies. Could they also be used at a candy company?

We are very interested in cobots, but we are not sure if they would work here. What do you think? Please reply via mail. Thank you.

Best wishes,
Priscilla Parton
Priscilla Parton
President, Prissy's Candies

【第 144–146 題】電子郵件
To: IEP Group All
From: Karin O'Flaherty
Subject: Office procedures

Dear Teachers,

Our new school year is starting. I would like to remind everyone about the rules for using our office during this exciting and busy time. Please review these procedures carefully.

1. Door Code: You need a code to unlock the office door. New teachers, your code will arrive this week.

2. Telephone: Everyone shares the same telephone number. If you answer a call for another teacher, please take a message and leave ______ in the teacher's mailbox.

3. Computers: Please share the computers. Remember to sign ______ after using the computer. For help with the computer, please call Mario at extension 421.

4. Copying: Copying can be very ______, so please make only a few copies.

5. Eating: Please eat in the lunchroom. After eating, throw all trash in the bin. Keep this room clean at all times.

We have some new teachers this semester. They are not yet familiar with our office procedures. Please help these new teachers, and welcome them to our program. Thank you.

Best Wishes,
Karin

Karin O'Flaherty
Program Coordinator

【第 147–149 題】信件
RDA COMPANY
5943 Alton Lane
Irvine, CA 91628

Office Services, Incorporated
Ms. Misato Sakai
1300 Lincoln Lane
San Francisco, CA 94043

Dear Ms. Sakai:

My boss recommended your company as the fastest at shipping office supplies. I work at RDA Company, and we urgently need some supplies. I hope that you can ship these items ______.

We need two large desks, model 156A, one dark brown and the other black. We also need two chairs for the new desks. We would like the colors to ______ the desks, so please send one dark brown and one black chair.

We need one new computer, model ABG439, with a medium-sized, flat-screen monitor. Please ______ two speakers.

We also need ten boxes of white, letter-sized paper.

Please send everything immediately. Our new employees need these supplies as soon as possible. Thank you for your assistance.

Regards,
Naser Abdelwali
Human Resources Director

【第 150–152 題】信件
The Little Tea Room
Blumberg 77
Adlkofen, Germany

Dr. Johannes Spieker
Hinterkirchstrasse 15
Frieburg, Germany

January 7, 20__

Dear Dr. Spieker:

I wanted to write and personally thank you for your kind effort in helping to tend to one of our ______ at our restaurant in her time of need. Briana Hilton, the woman you helped resuscitate on Monday, gave me your name and address when I spoke to her on the phone today. You ______ be glad to know that she is recovering in the hospital and is almost ready to be released.

As it turns out, you assumed correctly that the woman was suffering from a severe and sudden allergic reaction to nuts. She had neglected to inform the waitress that she couldn't eat any food containing nuts. Your skill and presence of mind saved her from suffering a terrible tragedy.

Please bring your family in for a complimentary meal at your earliest convenience so ______ I may thank you in person.

Sincerely,
Henrik Andresen, Manager$r$, $r$hard$r$, 27
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$I own a candy company in Tennessee. We ______ a variety of kinds of candy which are sold all over the USA and in other countries as well.$r$, $r$["consume", "manufacture", "purchase", "desire"]$r$::jsonb, $r$manufacture$r$, $r$糖果公司「製造」糖果，manufacture 正確。consume 是吃或使用，purchase 是購買，desire 是想要。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Sometimes they fall or hurt their backs. As a result, they ______ days of work.$r$, $r$["avoid", "gain", "miss", "save"]$r$::jsonb, $r$miss$r$, $r$員工受傷後會「缺勤」幾天，miss 正確。avoid 是避免（但非因意外），gain 是增加，save 是節省。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$I understand that people are ______ when they work with cobots.$r$, $r$["safer", "more safely", "safety", "more safety"]$r$::jsonb, $r$safer$r$, $r$與 cobot 一起工作時人會「更安全」，需用比較級形容詞 safer。more safely 是副詞，safety、more safety 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$If you answer a call for another teacher, please take a message and leave ______ in the teacher's mailbox.$r$, $r$["them", "her", "his", "it"]$r$::jsonb, $r$it$r$, $r$it 指單數名詞 a message。them 是複數代名詞，her、his 指人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Remember to sign ______ after using the computer.$r$, $r$["in", "up", "out", "to"]$r$::jsonb, $r$out$r$, $r$用完電腦後要「登出」，sign out。sign in、sign up 是使用前做的事，sign to 不能這樣用。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Copying can be very ______, so please make only a few copies.$r$, $r$["costly", "useful", "necessary", "complicated"]$r$::jsonb, $r$costly$r$, $r$影印很「貴」，所以只印少量，costly 正確。useful、necessary、complicated 都不是少印的理由。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$I hope that you can ship these items ______.$r$, $r$["quickly", "quicker", "quickest", "quickness"]$r$::jsonb, $r$quickly$r$, $r$副詞 quickly 修飾希望如何寄送物品。quicker、quickest 是形容詞，quickness 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$We would like the colors to ______ the desks, so please send one dark brown and one black chair.$r$, $r$["contrast with", "differ from", "match", "cover"]$r$::jsonb, $r$match$r$, $r$希望椅子顏色與書桌「相配」，match 正確。contrast with、differ from 是相反意思，cover 不合語意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Please ______ two speakers.$r$, $r$["include", "included", "to include", "will include"]$r$::jsonb, $r$include$r$, $r$Please + 原形動詞 include，是祈使句。included 是過去式，to include 是不定詞，will include 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$I wanted to write and personally thank you for your kind effort in helping to tend to one of our ______ at our restaurant in her time of need.$r$, $r$["doctors", "nurses", "customers", "employees"]$r$::jsonb, $r$customers$r$, $r$需要幫助的是在餐廳用餐的「顧客」，customers 正確。doctors 是信的收件人，nurses 與醫院有關，employees 是服務人員。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$You ______ be glad to know that she is recovering in the hospital and is almost ready to be released.$r$, $r$["had better", "could", "will", "are"]$r$::jsonb, $r$will$r$, $r$告訴對方好消息，未來式 will 正確。had better 表義務，could 表可能，are 不能接原形動詞 be glad。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Please bring your family in for a complimentary meal at your earliest convenience so ______ I may thank you in person.$r$, $r$["that", "thus", "there", "this"]$r$::jsonb, $r$that$r$, $r$so that 表目的（以便我能親自道謝），that 正確。thus、there、this 不能組成 so...片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 27
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
-- Test 2 Part 7 閱讀理解 (sort_order 28)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 2 — Part 7 閱讀理解$r$, $r$【第 153–154 題】徵才廣告
SALES

California-based company seeking to expand its sales overseas is looking for sales professionals to cover territory in the Pacific Rim region. Successful candidates will have a minimum of two years experience in sales, preferably in the clothing industry, as well as a good professional appearance, excellent communication skills, and a college degree. Conversational knowledge of Japanese or Mandarin Chinese and experience traveling or working in Asia are desirable. Job is based in San Francisco but requires one to two weeks a month of travel. We offer an excellent salary and benefits package including health and life insurance, relocation allowance, and professional development opportunities. Send résumé and two letters of reference to: J. M. Schmidt, 150 State Street, San Francisco, CA 94181. Closing date: June 15.

【第 155–157 題】文章
These days, everybody buys computer software. Consumers purchase all kinds of software, from games for the kids to highly sophisticated professional programs and everything in between. Computer software has become part of everybody's daily life, and this is just one more thing adding to an ever-growing problem. The excessive packaging on computer software is joining catchy wrappers, durable plastic and cardboard boxes, plastic jugs, and other types of packaging in the trash. Everything we buy is packaged in one way or another. When we get our purchases home, we unwrap them and throw the packaging in the trash. It then ends up in the nation's garbage dumps. Communities all around the country are struggling with the problem of where to put all this waste. Much of this excessive packaging serves only to make the products more attractive to consumers. It catches the eye but does not really protect the goods from damage. Environmentalists are asking consumers to say "No!" to wasteful packaging practices. Please purchase only those products that come with a minimum of packaging or that are packaged in 100% recycled materials.

【第 158–160 題】圖表
METRO BUS RIDERS
Average Monthly Riders (in thousands)
Commuters (light bars) vs. Students (dark bars)
Jan: Commuters 約441, Students 約443; Feb: 約455, 約460; Mar: 約465, 約456; Apr: 約451, 約469; May: 約452, 約460; Jun: 約475, 約478; Jul: 約493, 約476; Aug: 約463, 約457; Sep: 約465, 約462; Oct: 約467, 約471; Nov: 約453, 約456; Dec: 約434, 約432.
These figures apply to bus trips within the city limits only. City-to-suburb and suburb-to-suburb trips were not included in the study.

【第 161–164 題】報導
The Postal System has announced that postal rates are going up yet again. On the first of the year, the price of a first-class stamp will rise by 8 cents. Express mail and priority mail rates will increase by 20 percent. The rates for third-class mail will also go up, while the special book rate will be entirely eliminated. Special services such as Delivery Confirmation, Return Receipt, and Overnight Delivery will also cost more, and it has even been announced that rental rates on post office mail boxes will increase.

Everybody everywhere will be paying more for postal services next year, but one sector will be particularly hard hit. Direct-marketing companies rely on the postal system to carry out their business. These companies include catalog houses as well as sellers of mailing lists. Postal services account for a significant percentage of their costs.

Direct-marketing companies say the proposed increases in postal rates will hurt their industry and will likely even drive some into bankruptcy. "Our business is carried out almost entirely through the mail," says Esther Bergen, president of Mega Marketers, Inc., one of the largest direct-marketing companies in the country. "Of course these increases will hurt us. They will have a huge effect on the way we do business." Direct-marketing companies rely mostly on third-class mail, which is expected to have rate increases as high as 30 percent. Will this mean less junk mail arriving at your doorstep? "Possibly," says Bergen. "But the more likely outcome is that the smaller companies, which will have more difficulty absorbing the costs of the rate increases, will go under, while the larger companies will stay in business and take over the markets now covered by the smaller companies. There will probably be some increases in prices of mail-order products, but not enough to drive the average consumer away."

【第 165–168 題】說明資訊
1. The One-Call System
In most states, natural gas industry-supported laws require contractors and private landowners to call the local One-Call number before beginning any kind of digging. With forty-eight hours' notice, a pipeline operator will locate the pipeline and mark it clearly. Any damage at all to a pipe—even the slightest scratch—could lead to a leak later on. Whether One-Call has become the law in your state or not, you can help keep pipelines safe by calling the number on the right-of-way markers before you dig.

2. Leak Detection
Most pipelines are operated twenty-four hours a day from a control station, using telephone, satellite, or microwave communications systems. Computers are widely used to monitor conditions along the line every ten to sixty seconds, sounding an alarm if they detect any abnormality or sudden change in pressure. In the event of an alarm, valves can be closed and nearby pipeline crews dispatched within minutes.

3. Emergency Response Preparedness
Although leaks occur infrequently and rarely result in a fire, readiness for any emergency is a crucial responsibility for pipeline companies. Federal and state laws supported by the natural gas industry require pipeline companies and local police and fire departments to maintain a coordinated plan of response and to practice for an emergency by staging drills. These drills and personnel training programs emphasize the need for immediate action and for cooperation between the various rescue agencies and the pipeline company.

4. Public Awareness
The One-Call system, state-of-the-art leak detection equipment, and emergency response procedures have all been put in place with one thing in mind—the safety of you, the public. Please visit the website of the Natural Gas Association to find out more about our safety procedures, tips for using natural gas safely in your home, and information on what to do if you see someone tampering with pipeline right-of-way markers.

【第 169–171 題】使用手冊
TROUBLESHOOTING
If your TV does not work, check the following points:
PICTURE | SOUND | POSSIBLE CAUSES | WHAT TO DO
No picture | Noise | Not properly tuned | Adjust tuning
Picture visible | No sound | Volume control dial turned too low; Earphones inserted | Turn up volume; Disconnect earphones
Picture all white | Sound heard | Brightness control not set correctly | Adjust brightness control
Picture dark or blurred | Sound heard | Brightness control not set correctly | Adjust brightness control

【第 172–174 題】信件
April 23, 20__

China Books, Inc.
23405 San Antonio Ave.
San Fernando, CA 94509

To whom it may concern:

I have just received a "Payment Due" notice from your office. This is the second time I have received such a notice. I don't understand why I have received these notices since I paid for my purchase at the time I placed my order. I enclosed a check in the envelope with the order form. The first time I received a notice, I sent you a photocopy of the canceled check as proof of payment. I am now enclosing, for the second time, a photocopy of both sides of canceled check #535 in the amount of $35.95, which I sent to cover payment for the book In a Modern World, plus shipping and handling costs. Please note that the date on the check is October 13. The information on the back shows that it was endorsed and deposited into your company's bank account on October 23.

Please call me at (415) 555-4856 to acknowledge receipt of this letter. I wish to avoid any further harassment about this payment. Your company is a wonderful source for hard-to-find books about Asia, and I would like to continue doing business with you. As a professor of Asian Studies, I am a frequent buyer of books dealing with all aspects of Asian culture and history and often recommend your store to my students. However, if we cannot resolve this matter quickly, I will have to take my business elsewhere. I sincerely hope that will not be necessary.

Sincerely,
Margaret Tomkins

【第 175–176 題】報導
When personal computers first began showing up in offices around the world, people believed that this business tool would lead to something called the "paperless office." This was hailed as a great advance in business practices.

The "paperless office" theory went something like this: people would store their information on disks and computers instead of using file folders and paper. As a result, paper use would decrease. This was supposed to help preserve natural resources as well as reduce the world's solid-waste disposal problem.

In some ways this theory has played out in practice. In offices everywhere around the world, files and records are increasingly being stored electronically rather than on paper. But the prediction has not proven to be entirely true. Documents are often printed out in part or in their entirety in order to be reviewed or shared with others. Often multiple versions of a document go through the printout stage, thus actually increasing the use of paper for each document rather than reducing it. In addition, computers have made it easier to generate notices and flyers, of which people readily make multiple copies to distribute to as wide an audience as possible. In some ways, computers have made it easier than ever before to use large quantities of paper.

So, while computers have reduced paper use in some areas, they have increased it in others. The issue of felling forests in order to manufacture paper and the question of how to dispose of so much solid waste still remain problematic.

【第 177–180 題】徵才廣告
Public Health
Pakistan

Position Available: Division of Public Health and Clinical Nutrition.
The University of Karachi at Karachi General Hospital (KGH) is recruiting for an assistant clinical professor of medicine for the Division of Public Health and Clinical Nutrition. The candidate will participate in all teaching, clinical, and basic research activities of the division and serve as chief of the public health clinic at KGH. The individual will be expected to develop independently funded clinical research programs dealing with basic public health issues and/or clinical nutrition. Board certification required. Competitive salary in U.S. dollars, airfare, and full board/lodging included. Professional growth and cultural opportunities abound. Send curriculum vitae, summary of clinical research interests, and three letters of reference to Faroque Khan, MD, 572 St. Kilda Road, Sydney 2000, Australia.

【第 181–185 題】訂購單與信件
PURCHASE ORDER
Ship Prepaid—Add all delivery charges on invoice

Fish Market Restaurant
905 North High Street
Baltimore, MD 21002

Tel: (401) 555-5154
Fax: (401) 555-5177

Vendor: Super Seafood Suppliers, 39908 Cold Spring Circle, Baltimore, MD 21117. Tel: (401) 555-0087, Fax: (401) 555-0097
Ship To: Joey Farina, Restaurant Manager, Address above
Reference: Purchase Order 9855
Date: April 9, 20__
Invoice To: Catherine Cox, Accounting Department, Address above
Delivery Date: April 16, 20__

Item | Number | Quantity | Unit Cost | Total Cost
Tuna | S8704T | 200 pounds | $4.00 | $800.00
Lobster | S4399L | 150 pounds | 8.00 | 1200.00
Shrimp | S3280S | 350 pounds | 6.00 | 2100.00
Salmon | S2956A | 300 pounds | 8.00 | 2400.00
Subtotal | | | | 6500.00
Shipping/Handling 5% | | | | 325.00
TOTAL | | | | $6825.00

Prepared by: Joey Farina
Date: April 8, 20__
CC: Accounting Department; Purchasing Department; Receiving Department

April 11, 20__

Mr. Joey Farina
Restaurant Manager
Fish Market Restaurant
905 North High Street
Baltimore, MD 21002

Dear Mr. Farina:

I received your purchase order yesterday, and I need to go over a few items with you. Please call me as soon as you receive this letter. April 16 is coming soon and I have not been able to reach you to discuss the order. Have you received my voicemail messages? We normally need ten days between receiving a purchase order and filling it. You must pay an express service charge of $100 in order to have the order filled by April 16.

I've checked with our suppliers, and we can provide 300 pounds of shrimp and 250 pounds of salmon at the present time. We will provide the remainder as soon after April 16 as possible, if that suits you.

Finally, a correction needs to be made to the shipping/handling fee on the purchase order. Our usual charge for this is twice as much as you assumed. I'm enclosing a revised bill for you. With the express service charge, the change in quantity of shrimp and salmon, and the recalculated shipping/handling fee, your new total comes out to $6,480.

Please call or e-mail me today so that we can discuss your order. Thank you for working with Super Seafood Suppliers.

Sincerely yours,
Sandra James
Sales Manager

【第 186–190 題】傳真與備忘錄
FAX COVER SHEET

TECH INTERNATIONAL
Betlemske namesti 11
198 16 Prague
CZECH REPUBLIC
Tel: (204) 12 44
Fax: (204) 12 45

To: All Board Members
From: Jarek Cichy, Marketing Department
Date: November 30, 20__
Pages: This + 5
Ref: Annual Award

Message:
Please review the attached nomination form for our department's nominee for this year's award. Anezka Novotna is my best staff member and is truly deserving of this honor. I am going to Switzerland next week on business and won't return until December 13. I will be checking my e-mail regularly while I'm gone, so please e-mail me if you have any questions about this nominee.

Memo

To: All department staff
From: Jarek Cichy
Re: Annual party—please attend!

As usual, the Board Members are inviting everyone to their annual Appreciation Party held to show their appreciation of the hard work you have all done during the year. This year, as in past years, the Board Members will give out the Employee of the Year award during the party.

I would like to especially encourage each of you to attend the party since this year's Employee of the Year award will be given to the nominee from our department. In addition to the honor and award she will receive from the Board, we're collecting money to buy her a group gift. If everyone contributes just $10, we can buy her the portable DVD player that she wants. See my assistant, Basia, by Thursday at 4:00 to contribute to the gift. I hope to see you all on December 14 at 5:00 P.M.

【第 191–195 題】廣告與表格
Join our company!
BANGALORE TECHNOLOGY CENTRE (BTC)
Now hiring!

One of the world's top 5 electronics companies
Located in Bangalore, India

Excellent benefits!
Educational assistance, health coverage, free gym membership, paid vacation!
BTC is a great place to work, but don't just take our word for it. Look at the testimony from some of our employees:

"I've worked here for 3 years and it's wonderful. I will work here forever!"
—Manov, Engineering Department

"BTC is the perfect employer. You should apply today."
—Rupal, Marketing Team

"Everyone on the BTC staff is a real team worker, and your supervisors really care about you. It's like one big family."
—Mohan, Accounting Department

Tel: (80) 91 22932001
Fax: (80) 91 22932011
E-mail: btc@btc.com
http: www.btc.com

To learn more, go to our website and fill out the "Request for Information" form.

Request for Information

Learn more about the company called the "Best Technology Company" by the Organization of Computer Engineers.

YES! Send me information about the excellent opportunities at BTC, including the great benefits for employees.

YES! I would like to have a BTC employee contact me.

Name: Bert Roberts
Job: Electrical Engineer
Address: Gulf Harbour Drive, Auckland, New Zealand

Interested in working in: Engineering Department

Tell us something about yourself.
Highest level of education: Master's degree in electrical engineering
Work Experience: 5 years as an electrical engineer at Servitrix, Ltd., Auckland, 2 years as an engineering assistant at R&J Company, Auckland

When you have completed the form, click here.

【第 196–200 題】議程與電子郵件
International Environmental Protection Group (IEPG)
Meeting & Awards Ceremony
Thursday, August 1, 20__ 7:00 P.M.
Place: Room 1, Sofitel Hotel

AGENDA
1. Welcome — Birsen Aksay
2. Fall projects & plans — Ari Tabaku
3. Introduction of Nominating Committee — Kazadi Koite
4. Presentation of award — Jakob Skolnik; Recipient: J. S. Choi, CEO
5. Reception

To: Jakob Skolnik
From: Victoria Williams
Subject: yesterday's awards ceremony

Mr. Skolnik,
We were all concerned about your sudden illness yesterday and hope that you are feeling better today. I know that you will feel reassured to learn that last night's awards ceremony went very well despite your absence. We had Kazadi Koite lead both items 3 and 4, and I am happy to report that he did an excellent job. The CEO of B. J. Technology accepted the award for "most environmentally friendly company" on his company's behalf and expressed great delight on receiving it. The reception was enjoyed by all. We had reserved the room for only three hours, and some guests stayed until the last possible moment. More guests attended than we expected, so we barely had enough room for everyone. Perhaps we should ask for a bigger room next year. Rooms 2 and 3 are also small, but either room 4 or room 6 would be a good size, I think. Even though the ceremony and reception were a great success, I have several other ideas for improvements for next year's ceremony. We can discuss them when you return to work. Please rest well. We hope to see you healthy and back at work soon.
Victoria$r$, $r$hard$r$, 28
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$Who would most likely apply for this job?$r$, $r$["An engineer", "A real estate agent", "A professor", "A clerk in a clothing store"]$r$::jsonb, $r$A clerk in a clothing store$r$, $r$應徵者需有兩年服裝業銷售經驗，服裝店店員最符合。engineer、real estate agent、professor 的經驗與要求不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Which of the following is NOT mentioned as a requirement?$r$, $r$["Good appearance", "Previous experience", "A master's degree", "Good speaking and writing skills"]$r$::jsonb, $r$A master's degree$r$, $r$要求的是 college degree（大學學位），不是 master's degree（碩士學位）。good appearance、previous experience、communication skills 都有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What is this article about?$r$, $r$["Recycling", "Computer software", "The use of garbage dumps", "A problem with packaging"]$r$::jsonb, $r$A problem with packaging$r$, $r$文章主旨是過度包裝造成的問題。Recycling、computer software、garbage dumps 只是文中提到的細節。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$According to the passage, why are products packaged?$r$, $r$["For protection", "For attractiveness", "For ease of consumption", "For environmental safety"]$r$::jsonb, $r$For attractiveness$r$, $r$包裝是為了讓產品「更吸引人」，文中說它並非真的保護商品。For protection 與文意相反，另兩個選項與文意無關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$What happens to most packaging?$r$, $r$["It's recycled.", "It's discarded.", "It's stored on shelves.", "It's redesigned."]$r$::jsonb, $r$It's discarded.$r$, $r$大多數包裝被丟進垃圾桶，最後進垃圾場，It's discarded。It's recycled 是環保人士希望的結果，另兩個選項與文意相反。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$What does this table compare?$r$, $r$["Daily schedules", "Means of transportation", "Monthly ridership", "Riders with drivers"]$r$::jsonb, $r$Monthly ridership$r$, $r$表格比較通勤族與學生的每月乘車人數，Monthly ridership。Daily schedules 未提及，Means of transportation 混淆 bus，Riders with drivers 混淆 drivers/riders。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Which month had the highest number of commuters?$r$, $r$["June", "July", "September", "October"]$r$::jsonb, $r$July$r$, $r$七月通勤族人數最高（約 493,000）。六月是學生人數最高，九月、十月人數較低。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$In which month were the buses used least?$r$, $r$["February", "May", "August", "December"]$r$::jsonb, $r$December$r$, $r$十二月兩類乘客都最少。February、May、August 的人數都較高。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$The word "drive" in paragraph 3, line 2, is closest in meaning to$r$, $r$["force", "operate", "transport", "remove"]$r$::jsonb, $r$force$r$, $r$drive 在此指「迫使」公司破產，force 最接近。operate、transport 是 drive 的另一種意思（駕駛），remove 不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$According to the passage, who will be most affected by this change?$r$, $r$["Direct-marketing companies", "Greeting card manufacturers", "Postal employees", "Stamp collectors"]$r$::jsonb, $r$Direct-marketing companies$r$, $r$直接行銷公司最受影響，因為郵費占其成本很大比例。Greeting card manufacturers、Postal employees、Stamp collectors 文中未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$According to the passage, what rate do most direct-marketing companies use?$r$, $r$["Book rate", "First class", "Third class", "Proposed rate"]$r$::jsonb, $r$Third class$r$, $r$直接行銷公司主要使用 third-class mail。Book rate 與 catalog 混淆，First class 是漲價提到的類別，Proposed rate 是漲幅本身。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$What are the catalog houses in this report?$r$, $r$["Preferred postal clients", "Direct-marketing companies", "Financially stable companies", "First-class mail users"]$r$::jsonb, $r$Direct-marketing companies$r$, $r$catalog house 就是直接行銷公司，透過郵件直接向消費者行銷。Preferred postal clients 混淆 postal rate，Financially stable companies 與破產相反，First-class mail users 與 third-class mail 不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$What is the main focus of this passage?$r$, $r$["Safety", "Personnel training", "Computer monitoring", "Industry-supported laws"]$r$::jsonb, $r$Safety$r$, $r$全文主旨是安全（safety）。Personnel training、Computer monitoring、Industry-supported laws 只是個別段落的內容。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$What is One-Call?$r$, $r$["A telecommunications firm", "An excavating company", "A contractor", "A pipeline detection safety service"]$r$::jsonb, $r$A pipeline detection safety service$r$, $r$One-Call 是人們在挖掘前打電話定位管線的「管線偵測安全服務」。telecommunications firm 混淆 call，excavating company 是打電話的人，contractor 也是打電話的人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$What do rescue agencies and pipeline companies coordinate?$r$, $r$["Leaks", "Drilling", "Emergency readiness", "Microwave communications"]$r$::jsonb, $r$Emergency readiness$r$, $r$救援機構與管線公司協調「緊急應變準備」。Leaks 是要預防的事，Drilling 混淆 pipelines，Microwave communications 是監控方式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$The word "dispatched" in paragraph 2, line 4, is closest in meaning to$r$, $r$["fired", "fixed", "sent", "hired"]$r$::jsonb, $r$sent$r$, $r$dispatched 在此指派人前往，sent 最接近。fired、hired 是人事用語，fixed 是修理管線的人做的事。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$What is this chart used for?$r$, $r$["To determine a problem with a TV", "To pick a TV program", "To compare prices", "To wrap packages"]$r$::jsonb, $r$To determine a problem with a TV$r$, $r$此表用來判斷並解決電視故障問題。To pick a TV program 混淆 TV 與 TV program，另兩個選項未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$What does the manual advise if the picture is all white?$r$, $r$["Turn down the volume", "Adjust the brightness control", "Adjust the tuning", "Disconnect the earphones"]$r$::jsonb, $r$Adjust the brightness control$r$, $r$畫面全白時，WHAT TO DO 欄建議 adjust brightness control。Turn down the volume 是有畫面無聲音時的處理，Adjust the tuning 是無畫面有雜音時，Disconnect the earphones 是有畫面無聲音時。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$When should the tuning be adjusted?$r$, $r$["When there is no picture and no sound", "When there is a picture but no sound", "When the picture is white", "When there is noise but no picture"]$r$::jsonb, $r$When there is noise but no picture$r$, $r$無畫面且有雜音時，原因為未正確調台，應 adjust tuning。其他選項分別對應不同的畫面與聲音組合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$Who owes money?$r$, $r$["No one", "Ms. Tomkins", "China Books", "The author"]$r$::jsonb, $r$No one$r$, $r$沒有人欠錢，因為 Tomkins 女士已經付過款。Ms. Tomkins 已付清，China Books 是寄催款通知的一方，The author 就是 Ms. Tomkins。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$When was the check written?$r$, $r$["April 23", "May 30", "October 13", "October 23"]$r$::jsonb, $r$October 13$r$, $r$支票上的日期是 October 13。April 23 是信的日期，May 30 未提及，October 23 是公司存入支票的日期。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$According to the letter, which of the following is NOT true?$r$, $r$["Ms. Tomkins has paid twice.", "This is Ms. Tomkins' second letter.", "Ms. Tomkins has received two notices.", "The company received the payment."]$r$::jsonb, $r$Ms. Tomkins has paid twice.$r$, $r$錯誤的是「Ms. Tomkins 已付兩次」——她只付了一次，卻收到兩次催款通知。B、C、D 在信中皆屬實。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$What is the report about?$r$, $r$["Selling computers", "Desktop publishing", "The \"paperless office\"", "World problems"]$r$::jsonb, $r$The "paperless office"$r$, $r$報導主題是「無紙辦公室」。Selling computers 混淆 selling 與 using computers，Desktop publishing 只是聯想，World problems 只是提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$What would the "paperless office" have done?$r$, $r$["Preserved resources", "Confused secretaries", "Cut costs", "Improved communication"]$r$::jsonb, $r$Preserved resources$r$, $r$無紙辦公室原本預期減少用紙，進而「保存資源」。Confused secretaries 不是原意，Cut costs、Improved communication 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$In line 2, the word "recruiting" is closest in meaning to$r$, $r$["hiring", "training", "helping", "funding"]$r$::jsonb, $r$hiring$r$, $r$recruiting 在此指「招聘」教授，hiring 最接近。training、helping、funding 是大學可能做的事，但不合上下文。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$Which of the following is part of the job description?$r$, $r$["Giving blood tests", "Supervising research", "Repairing equipment", "Diagnosing patients"]$r$::jsonb, $r$Supervising research$r$, $r$公共衛生診所主管的職責包括 Supervising research。Giving blood tests、Diagnosing patients 過於籠統，Repairing equipment 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$Which of the following is a requirement for employment?$r$, $r$["Pakistani medical license", "Medical board certification", "Clinical nutrition training experience", "Abstracts of published articles"]$r$::jsonb, $r$Medical board certification$r$, $r$要求具備 Medical board certification。Pakistani medical license 未提及，Clinical nutrition training experience 與「發展計畫」混淆，Abstracts 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$Which of the following is NOT necessary to apply?$r$, $r$["Curriculum vitae", "References", "Clinical research summary", "Abstracts of published articles"]$r$::jsonb, $r$Abstracts of published articles$r$, $r$申請不需 Abstracts of published articles。Curriculum vitae、References、Clinical research summary 都是要求的文件。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Where does Joey Farina work?$r$, $r$["At a fish market", "At a seafood restaurant", "At a fish canning factory", "At a seafood supply house"]$r$::jsonb, $r$At a seafood restaurant$r$, $r$Joey Farina 是 Fish Market Restaurant 的經理，At a seafood restaurant。At a fish market 混淆餐廳名稱，fish canning factory 混淆餐廳類型，seafood supply house 是 Sandra James 的公司。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$When does Joey Farina want his order delivered?$r$, $r$["April 8", "April 9", "April 11", "April 16"]$r$::jsonb, $r$April 16$r$, $r$訂單上要求的送貨日期是 April 16。April 8 是準備訂單的日期，April 9 是寄出日期，April 11 是 Sandra James 來信日期。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$How long did it take Joey Farina's letter to reach Sandra James?$r$, $r$["1 day", "2 days", "3 days", "4 days"]$r$::jsonb, $r$1 day$r$, $r$訂單 4 月 9 日寄出，Sandra James 在 4 月 11 日的信中說昨天收到，即 4 月 10 日，相隔 1 天。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$What did Joey Farina forget to include in his purchase order?$r$, $r$["A shipping address", "An order for shrimp and salmon", "An express service charge", "A shipping and handling fee"]$r$::jsonb, $r$An express service charge$r$, $r$訂單上沒有列出 express service charge，Sandra James 說必須付 $100 才能在 4 月 16 日前出貨。shipping address、shrimp and salmon 訂單、shipping and handling fee 都有列在訂單上。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$What is the usual shipping and handling fee charged by Super Seafood Suppliers?$r$, $r$["2%", "2.5%", "5%", "10%"]$r$::jsonb, $r$10%$r$, $r$供應商平常收 10% 運費手續費，是 Joey 假設的 5% 的兩倍。2%、2.5%、5% 皆非正確金額。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$Why did Jarek Cichy send the fax?$r$, $r$["To invite employees to a party", "To recommend someone for an award", "To inform board members of his trip", "To ask for money for a gift"]$r$::jsonb, $r$To recommend someone for an award$r$, $r$傳真是為了推薦一名員工角逐獎項。邀請員工參加派對是備忘錄的目的，告知出差行程只是傳真中提到的事，募款買禮物是備忘錄的內容。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$When will Jarek Cichy return to the office?$r$, $r$["The day before the party", "The day of the party", "Next week", "November 30"]$r$::jsonb, $r$The day before the party$r$, $r$Jarek 在傳真中說 12 月 13 日回辦公室，是 12 月 14 日派對的前一天。The day of the party 與文意相反，Next week 是他出發的時間，November 30 是傳真日期。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$What is the purpose of the party?$r$, $r$["To honor all company staff", "To give an award", "To give out presents", "To celebrate the holidays"]$r$::jsonb, $r$To honor all company staff$r$, $r$備忘錄說董事會每年辦派對是為了感謝全體員工的辛勞。To give an award 是派對上會發生的事，To give out presents 混淆部門禮物，To celebrate the holidays 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$Who will receive an award?$r$, $r$["Basia", "Jarek Cichy", "Anezka Novotna", "A board member"]$r$::jsonb, $r$Anezka Novotna$r$, $r$得獎者是行銷部門的被提名人 Anezka Novotna。Basia 是收禮金的人，Jarek Cichy 是寫信人，A board member 是頒獎人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$Where does Basia work?$r$, $r$["In Switzerland", "On the Board of Directors", "In the Marketing Department", "In the Accounting Department"]$r$::jsonb, $r$In the Marketing Department$r$, $r$Basia 是行銷部門 Jarek Cichy 的助理。Switzerland 是 Jarek 出差地點，Board of Directors 是頒獎單位，Accounting Department 與收禮金混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$What kind of business is BTC?$r$, $r$["A marketing firm", "An accounting firm", "A computer retail store", "An electronics company"]$r$::jsonb, $r$An electronics company$r$, $r$廣告說 BTC 是世界前五大電子公司，An electronics company。Marketing firm、Accounting firm 是廣告中提到的部門，computer retail store 與 electronics 混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$Which of the following benefits is NOT offered by BTC?$r$, $r$["Help paying for school", "Medical insurance", "Time off with pay", "Life insurance"]$r$::jsonb, $r$Life insurance$r$, $r$廣告未提到 Life insurance。Help paying for school 是 educational assistance，Medical insurance 是 health coverage，Time off with pay 是 paid vacation。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$How did Bert Roberts get this form?$r$, $r$["He visited a website.", "Manov sent it to him.", "He wrote to BTC to request it.", "He found it in the newspaper."]$r$::jsonb, $r$He visited a website.$r$, $r$廣告說上網站填寫 Request for Information 表格，He visited a website。Manov 是廣告中的見證人，另兩個選項與文中資訊無關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$How many years of work experience does Bert Roberts have?$r$, $r$["Two", "Three", "Five", "Seven"]$r$::jsonb, $r$Seven$r$, $r$Bert Roberts 在 Servitrix 工作 5 年，在 R&J Company 工作 2 年，共 7 年。Two 是在 R&J 的年數，Three 未提及，Five 是在 Servitrix 的年數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$If Bert Roberts accepts a job with BTC, what will he probably have to do?$r$, $r$["Get a master's degree", "Add his testimony to the company's advertisements", "Move to another country", "Join a gym"]$r$::jsonb, $r$Move to another country$r$, $r$Bert 住在紐西蘭，BTC 在印度，若接受工作很可能要 Move to another country。他已有碩士學位，見證不是新員工的義務，健身房只是福利之一。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$What company does J. S. Choi work for?$r$, $r$["IEPG", "B. J. Technology", "Sofitel Hotels", "Williams Inc."]$r$::jsonb, $r$B. J. Technology$r$, $r$J. S. Choi 代表 B. J. Technology 領獎。IEPG 是頒獎單位，Sofitel Hotels 是典禮地點，Williams Inc. 混淆 Victoria Williams。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$Who presented the award?$r$, $r$["Jakob Skolnik", "Victoria Williams", "Kazadi Koite", "Ari Tabaku"]$r$::jsonb, $r$Kazadi Koite$r$, $r$獎項由 Kazadi Koite 頒發，因為 Jakob Skolnik 生病無法出席。Jakob Skolnik、Ari Tabaku 是議程上的其他人名，Victoria Williams 是寫信人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$In which room was the reception held?$r$, $r$["Room 1", "Room 2", "Room 3", "Room 4"]$r$::jsonb, $r$Room 1$r$, $r$酒會在 Room 1 舉行。Room 2、3、4 是 Victoria 在信中提到的其他房間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$What time did the reception end?$r$, $r$["3:00", "6:00", "7:00", "10:00"]$r$::jsonb, $r$10:00$r$, $r$活動 7:00 開始，房間預訂 3 小時，賓客待到最後一刻，因此 10:00 結束。3:00 是預訂時數，6:00 未提及，7:00 是開始時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$What does Victoria Williams suggest doing next year?$r$, $r$["Asking Jakob Skolnik to present the award", "Using a larger hotel", "Inviting more guests", "Reserving a different room"]$r$::jsonb, $r$Reserving a different room$r$, $r$Victoria 建議明年預訂不同、更大的房間，因為來賓太多。Asking Jakob Skolnik to present 是今年的做法，Using a larger hotel 錯誤（她建議同一家飯店的其他房間），Inviting more guests 與文意相反。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 28
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
-- Test 3 Part 5 單句填空 (sort_order 29)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 3 — Part 5 單句填空$r$, $r$Part 5 單句填空：每題有一個空格，從四個選項中選出最適合填入空格的字詞。第 101–140 題。$r$, $r$hard$r$, 29
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$Mr. Doh ______ clients' phone calls.$r$, $r$["rarely returns", "returns rarely", "has returned rarely", "rarely had returned"]$r$::jsonb, $r$rarely returns$r$, $r$不定頻率副詞（如 rarely）可放在主要動詞之前；其他選項都不是不定頻率副詞的正確位置。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Success depends ______ the efforts of the organization.$r$, $r$["from", "in", "on", "of"]$r$::jsonb, $r$on$r$, $r$depend on 是固定片語動詞；其他介系詞不能接在 depend 後面。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$There has been strong competition; ______, the new company has made great profits.$r$, $r$["instead", "nonetheless", "then", "despite"]$r$::jsonb, $r$nonetheless$r$, $r$nonetheless 是表示意外結果的連接詞，符合句意；instead 表示替代，then 表示順序，despite 表示意外結果但後面必須接名詞片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Ms. Shirih will resign her position as chief ______ officer.$r$, $r$["operator", "operational", "operation", "operating"]$r$::jsonb, $r$operating$r$, $r$operating 是職稱 chief operating officer 的一部分；operator 是指人的名詞，operational 是形容詞但不用於此職稱，operation 是指事物的名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$The weather report predicts it will rain ______ become colder.$r$, $r$["neither", "nor", "and", "either"]$r$::jsonb, $r$and$r$, $r$and 是對等連接詞，可平等連接兩個項目；neither 會排除兩個項目，nor 通常與 neither 配對，either 表示在兩項之間選擇。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$The printer ______ paper.$r$, $r$["ran into", "ran out of", "ran without", "ran over"]$r$::jsonb, $r$ran out of$r$, $r$run out of 意思是「用完、沒有了」；ran into 意思是意外遇到，ran over 意思是超過限度，ran without 則是與 run out of 混淆的錯誤搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$The electricity went out ______ we were making coffee.$r$, $r$["so", "because of", "while", "for"]$r$::jsonb, $r$while$r$, $r$while 是表示同時發生的從屬連接詞；so 與 because of 表示因果，for 表示目的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$______ all the negotiators, Ms. Neos seems the most reliable.$r$, $r$["From", "As", "Of", "But"]$r$::jsonb, $r$Of$r$, $r$of all 表示從一群人中挑出一個；from 表示方向遠離，as 表示相似，but 表示例外。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$The sales division reported a 64 percent drop ______ the last sales period.$r$, $r$["during", "with", "at", "to"]$r$::jsonb, $r$during$r$, $r$during 是表示一段時間的介系詞；with 表示伴隨，at 表示地點，to 表示朝向。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$The company is financially sound; ______, there is no debt.$r$, $r$["in spite of", "for example", "on the other hand", "nevertheless"]$r$::jsonb, $r$for example$r$, $r$for example 表示某項是另一項的例子；in spite of 與 nevertheless 表示意外結果，on the other hand 表示對立的觀點。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Get the invoice ______ upon receipt.$r$, $r$["signature", "sign", "signed", "signing"]$r$::jsonb, $r$signed$r$, $r$發票將由別人簽署，因此用過去分詞；signature 是指已簽好的名字的名詞，sign 與 signing 是不正確的動詞形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$______ time to submit a bid.$r$, $r$["Still there is", "Is there still", "There is still", "They're still is"]$r$::jsonb, $r$There is still$r$, $r$不定頻率副詞可放在 be 動詞之後；其他選項都不是不定頻率副詞的正確位置。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Our future will be ______ on what services we can provide.$r$, $r$["basic", "based", "basing", "base"]$r$::jsonb, $r$based$r$, $r$過去分詞 based 完成 will be based on；basic 是形容詞，basing 是動名詞，base 是現在式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$If there ______ better communication, I would not resign.$r$, $r$["were", "was", "is", "will be"]$r$::jsonb, $r$were$r$, $r$were 是用於非真實條件 if 子句的 be 動詞形式；其他選項都不是非真實條件句的 be 動詞形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$______ the critics and answer their questions.$r$, $r$["Stand in for", "Stand at", "Stand with", "Stand up to"]$r$::jsonb, $r$Stand up to$r$, $r$to stand up to 意思是在他人面前支持某個觀點；stand in for 意思是代替，stand at 表示位置或態度，stand with 意思是與他人結盟支持某個理念。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$By the end of this century, business ______ greatly.$r$, $r$["will be changed", "will have changed", "changes", "changed"]$r$::jsonb, $r$will have changed$r$, $r$未來完成式表示在另一個未來動作之前會發生的未來動作；will be changed 是未來的被動式，changes 是現在式，changed 是過去式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$The ______ market has declined in many parts of the country.$r$, $r$["homing", "housed", "homes", "housing"]$r$::jsonb, $r$housing$r$, $r$housing market 是商業術語；homing 指某種鴿子，housed 是過去分詞，homes 是指事物的名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$______ saving money, you will purchase a reliable product.$r$, $r$["With", "So", "Besides", "Consequently"]$r$::jsonb, $r$Besides$r$, $r$besides 表示額外的支持論點；with 表示伴隨，so 表示因果，consequently 表示結果。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$______ one partner has resigned, others are quitting, too.$r$, $r$["Because", "Although", "If", "Before"]$r$::jsonb, $r$Because$r$, $r$because 表示因果關係；although 表示意外結果，if 是條件句，before 表示時間順序。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$The management makes an assessment ______.$r$, $r$["rarely", "still", "monthly", "already"]$r$::jsonb, $r$monthly$r$, $r$定頻率副詞可放在子句句尾；rarely、still 與 already 都是不定頻率副詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$The chairman said his ______ would continue his strategies.$r$, $r$["successful", "successor", "success", "successive"]$r$::jsonb, $r$successor$r$, $r$successor 意思是在某個職位或角色上接替另一人的人；successful 是形容詞，success 是指事物的名詞，successive 是表示順序的形容詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$This region ______ as the costliest place to do business.$r$, $r$["often is referred", "is often referred", "is referred often to", "is often referred to"]$r$::jsonb, $r$is often referred to$r$, $r$不定頻率副詞可放在助動詞與主要動詞之間；其他選項都不是不定頻率副詞的正確位置。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$Since 1990, our customers ______ with our service.$r$, $r$["are satisfied", "have satisfied", "have been satisfying", "have been satisfied"]$r$::jsonb, $r$have been satisfied$r$, $r$have been satisfied 是現在完成被動式，表示從過去開始並持續到現在的動作；are satisfied 是現在式，have satisfied 是現在完成主動式，have been satisfying 是現在完成進行式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$People either don't have the money ______ they aren't willing to spend it.$r$, $r$["and", "neither", "or", "although"]$r$::jsonb, $r$or$r$, $r$either ... or 是成對連接詞；and、neither 與 although 都不能與 either 配對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$The group is composed ______ five companies.$r$, $r$["in", "of", "up", "from"]$r$::jsonb, $r$of$r$, $r$composed of 是表示組成的固定片語動詞；in、up 與 from 都不能完成這個動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$In order to make more money, Mr. Garcia has decided to ______ a second job.$r$, $r$["take off", "take out", "take from", "take on"]$r$::jsonb, $r$take on$r$, $r$take on 意思是接受挑戰；take off 意思是離開，take out 意思是拿走，take from 意思是不再擁有某人的東西。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$A survey of the ______ shows they are satisfied with their jobs.$r$, $r$["employment", "employs", "employees", "employing"]$r$::jsonb, $r$employees$r$, $r$employees 是指為企業工作的人的名詞；employment 是指事物的名詞，employs 與 employing 是動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$______ the bad location, the management is confident of success.$r$, $r$["Despite", "Since", "With", "As"]$r$::jsonb, $r$Despite$r$, $r$despite 表示意外結果；since 表示因果，with 表示伴隨，as 表示相似。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Company officials must disclose their own ______ affairs.$r$, $r$["finance", "financing", "financial", "financed"]$r$::jsonb, $r$financial$r$, $r$financial 是修飾 affairs 的形容詞；finance 是動詞，financing 是動名詞，financed 是過去分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$The new business has ______ incorporated.$r$, $r$["still", "once", "yet", "already"]$r$::jsonb, $r$already$r$, $r$already 是不定頻率副詞，表示已完成的動作，可放在助動詞與主要動詞之間；still 表示持續的情況，once 是定頻率副詞，yet 表示在指定時間尚未發生的動作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$The manufacturer listed assets ______ liabilities.$r$, $r$["but", "nor", "and", "so"]$r$::jsonb, $r$and$r$, $r$and 是平等連接項目的連接詞；but 表示對比，nor 通常與 neither 配對，so 表示因果。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$The competitor's attempt to ______ the new company was stopped.$r$, $r$["take off", "take over", "take to", "take out"]$r$::jsonb, $r$take over$r$, $r$take over 意思是取得控制權；take off 意思是離開，take to 意思是把某物帶給某人或某地，take out 意思是拿走。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$The new agent has experience ______ not expertise.$r$, $r$["but", "and", "with", "however"]$r$::jsonb, $r$but$r$, $r$but 是表示對比的連接詞；and 平等連接項目，with 表示伴隨，however 表示對比但連接的是子句而非片語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$______ the flight is canceled, the seminar will have to be postponed.$r$, $r$["While", "If", "Although", "Besides"]$r$::jsonb, $r$If$r$, $r$if 可以表示可能發生的情況；while 表示同時發生的動作，although 表示意外結果，besides 是增加一個想法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$The proposal was submitted ______ April 28.$r$, $r$["at", "the", "on", "from"]$r$::jsonb, $r$on$r$, $r$on 用於具體日期；at 表示時間或地點，the 是冠詞，from 僅用於表示時間範圍的上限，如 from April 28 to May 1。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$______ costs have increased dramatically.$r$, $r$["Advertising", "Advertisements", "Advertised", "Advertise"]$r$::jsonb, $r$Advertising$r$, $r$advertising costs 描述提供廣告的成本；advertisements 是指事物的名詞，advertised 指已被刊登廣告的成本，advertise 是動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$Ford Motor Company reported a drop ______ quarterly profits.$r$, $r$["to", "from", "in", "with"]$r$::jsonb, $r$in$r$, $r$a drop in (quarterly) profits 是商業慣用語；to 可能用於表示下降的幅度，from 可能用於表示下降的起點，如 dropped from two million to one million，with 表示伴隨。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$The company was ______ by an immigrant.$r$, $r$["found", "founding", "find", "founded"]$r$::jsonb, $r$founded$r$, $r$founded 意思是建立或創立；found 意思是找到，founding 是形容詞，find 是 find 的簡單式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$Mr. Daley is our most skilled speaker; ______, he is unavailable to give the presentation.$r$, $r$["besides", "nevertheless", "for example", "while"]$r$::jsonb, $r$nevertheless$r$, $r$nevertheless 表示意外結果；besides 增加額外資訊，for example 表示舉例，while 表示同時發生的動作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$Have Ms. Alva ______ a press release immediately.$r$, $r$["writes", "to write", "writing", "write"]$r$::jsonb, $r$write$r$, $r$Ms. Alva 將寫新聞稿，因此用動詞的簡單式；writes 是現在式，to write 是不定詞，writing 是現在分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 29
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
-- Test 3 Part 6 短文填空 (sort_order 30)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 3 — Part 6 短文填空$r$, $r$【第 141–143 題】信件
Office Works
544 Hudson Street
Boston, MA 34602
Tel: (617) 555-7664 Fax: (617) 555-7670

May 10, 20__
Mary Briddock
Banqueting Director
Wynd's Garden Hotel
219 Center Circle
Boston, MA 03299
Dear Ms. Briddock:
Our company, Office Works, is seeking a place to host a banquet. We will honor our top employees at this event, which will include dinner followed by speeches and the presentation of awards.
At the same time we plan to celebrate an ______ to our company. We recently purchased the Office Supply Store, and we are now the region's largest seller of office supplies.
We expect approximately 100 guests. We would like to have our event on Saturday, August 15th. If no room is available for that date, we could consider ______ it on the following Saturday, August 22nd.
Could you please mail me your latest price list, descriptive brochure, and menus? I am interested in learning more about ______ facilities and services.

Thank you.
Lynn Ishii
Events Coordinator

【第 144–146 題】公告
GLOBAL AIRLINES POLICY STATEMENT

Baggage
Each passenger may carry two items onto the plane: one small suitcase and one personal item. The personal item may be a purse, laptop computer, or briefcase.

The items should fit under the seat in front of you or in the overhead bin. These bins fill quickly, so in case of overload, the flight attendant may place your suitcase in the back of the plane.

In addition ______ the two carry-on items, each passenger may check two suitcases to be transported in the airplane's luggage compartment. These suitcases must meet the airline's size limits. ______ baggage charges apply to oversized and additional pieces. These charges must be paid at the time of check-in.

Please ______ a customer service representative if you have questions about this policy.

【第 147–149 題】雜誌文章
Is dentistry the career for you? Today's dentists have many more opportunities than they used to. In the past, a dentist's life was predictable. Most were men who would leave home for a few years to study at a dental school, then return to their hometown, open up an office, and work there their whole life. Most dentists looked forward to this or something similar. Today, dentists are more mobile. Men and women can ______ dental school in different places. Some still return to their hometown to work. Others move on to new cities.

Dentists today may specialize in one or more areas. Two common ones are oral surgery and dental public health. Oral surgery focuses ______ treating diseases and problems through operations. Dental public health concentrates on improving the dental health of a community. For example, these dentists ______ to schools to teach children how to brush their teeth.

Some dentists work only in their specialty areas while others do both general and specialty work.

【第 150–152 題】電子郵件
To: frontoffice1
From: geraldinebennett
Re: Doing our part

Dear Mr. Cobalt:

I'm writing to you to express my concern about Pascal's reputation as a wasteful company. I'm sure you read the recent letter to the editor in the Sydney Daily News regarding our non-recyclable plastic bottles and caps. Since the letter was printed, ______ have received complaints from hundreds of customers who are threatening to boycott our company if we don't change our practices. We have also received flyers from ______ manufacturing companies offering to help us become a more environmentally friendly company. I have looked briefly into some of these options on my own time but would like to ask your permission to do more.

I would like ______ 20 hours of my upcoming workweek to this cause in hopes of coming up with a viable plan for Pascal's future as a company that cares about recycling. I hope you will agree with me that our environment is worth us making an effort. Please respond as soon as possible.

Sincerely,
Geraldine Bennett, Administrative Assistant
Pascal's Pharmaceuticals$r$, $r$hard$r$, 30
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$At the same time we plan to celebrate an ______ to our company.$r$, $r$["addition", "additive", "addend", "addendum"]$r$::jsonb, $r$addition$r$, $r$addition 是指加到某物上的一件東西或一部分；additive 通常指化學品，addend 是算術用語，addendum 是文件的附加部分。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$If no room is available for that date, we could consider ______ it on the following Saturday, August 22nd.$r$, $r$["have", "to have", "having", "will have"]$r$::jsonb, $r$having$r$, $r$consider 後面接動名詞；have 是原形，to have 是不定詞，will have 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$I am interested in learning more about ______ facilities and services.$r$, $r$["my", "our", "your", "their"]$r$::jsonb, $r$your$r$, $r$第二人稱所有格形容詞 your 指信件收件人，也就是飯店的工作人員；my 與 our 是第一人稱，their 是第三人稱。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$In addition ______ the two carry-on items, each passenger may check two suitcases to be transported in the airplane's luggage compartment.$r$, $r$["of", "to", "with", "from"]$r$::jsonb, $r$to$r$, $r$正確的片語是 in addition to；of、with 與 from 都不能正確地與這個片語搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$______ baggage charges apply to oversized and additional pieces.$r$, $r$["Excess", "Excelled", "Excepted", "Executive"]$r$::jsonb, $r$Excess$r$, $r$乘客行李過多（excess）時，必須支付額外費用；excelled、excepted 與 executive 看起來相似，但意思完全不同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Please ______ a customer service representative if you have questions about this policy.$r$, $r$["contact", "contacts", "to contact", "can contact"]$r$::jsonb, $r$contact$r$, $r$這是祈使句，指示讀者有問題時該怎麼做，不需要主詞；contacts 是現在式動詞，to contact 是不定詞，can contact 是情態動詞加動詞，都需要主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Men and women can ______ dental school in different places.$r$, $r$["will attend", "attending", "to attend", "attend"]$r$::jsonb, $r$attend$r$, $r$can 這類情態動詞後面必須接動詞原形；will attend 是未來式，attending 是現在分詞，to attend 是不定詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Oral surgery focuses ______ treating diseases and problems through operations.$r$, $r$["in", "at", "on", "to"]$r$::jsonb, $r$on$r$, $r$focus 後面接介系詞 on；in、at 與 to 都不能接在 focus 後面。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$For example, these dentists ______ to schools to teach children how to brush their teeth.$r$, $r$["go", "went", "had gone", "would go"]$r$::jsonb, $r$go$r$, $r$這句話描述公共衛生牙醫平常或習慣做的事，因此用簡單現在式；went 是簡單過去式，had gone 是過去完成式，would go 是條件式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Since the letter was printed, ______ have received complaints from hundreds of customers who are threatening to boycott our company if we don't change our practices.$r$, $r$["we", "he and I", "they", "your"]$r$::jsonb, $r$we$r$, $r$we 指寫信人與她的同事；he and I 與 they 在此語境沒有意義，your 是所有格形容詞，不能作句子的主詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$We have also received flyers from ______ manufacturing companies offering to help us become a more environmentally friendly company.$r$, $r$["varies", "variety", "various", "variable"]$r$::jsonb, $r$various$r$, $r$various 是形容詞，修飾 manufacturing companies；varies 是現在式動詞，variety 是名詞，variable 是形容詞但意思不符合語境。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$I would like ______ 20 hours of my upcoming workweek to this cause in hopes of coming up with a viable plan for Pascal's future as a company that cares about recycling.$r$, $r$["devote", "devoting", "to devote", "devotion"]$r$::jsonb, $r$to devote$r$, $r$would like 後面接不定詞動詞形式；devote 是現在式動詞，devoting 是現在分詞，devotion 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 30
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
-- Test 3 Part 7 閱讀理解 (sort_order 31)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 3 — Part 7 閱讀理解$r$, $r$【第 153–155 題】傳真
One Devonshire Gardens

7 July, 20__
Fax to: P. Peterman
Fax number: 0101-202-555-1218

Dear Mr. Peterman:

Thank you for your confirmation fax of today. We take great pleasure in confirming your reservation of one superior double room for the evenings of 28 through 30 July. The cost of this room will be £135 a night, inclusive of tax, newspaper, and continental breakfast. The total charge of £405 will be made to the credit card number which you previously provided to us.

I would like to take this opportunity to remind you that we have a fully equipped exercise room, as well as an indoor swimming pool, for the exclusive use of our guests at no extra charge. We also have a restaurant located on the premises at which you may purchase lunch or dinner at your discretion.

Should you require transportation from the airport when you arrive in our city, we can arrange a special airport shuttle for you. Just call the hotel from one of the white courtesy phones located throughout the arrivals terminal. Press 15 to reach the One Devonshire Gardens front desk.

We look forward to welcoming you at One Devonshire Gardens. Please don't hesitate to contact me should you have any questions regarding your reservations or our accommodations.

Yours sincerely,
Debbie Smith
Reservations Manager

【第 156–159 題】求職公告
Seeking: Assistant Controller
• Large downtown law firm is seeking an Assistant Controller for our Accounting Department.
• Basic responsibilities include control of the accounting systems, supervision of a seven-person team, and assisting with the hiring and training of new employees.
• Qualified applicant should have eight years of accounting experience, as well as a minimum of two to three years in a supervisory position. Experience working in a law firm is desirable.
• Education requirements include an undergraduate degree in accounting. CPA is preferred.
• The successful candidate will have the necessary computer skills and be familiar with the most current automated financial systems.
To apply for this position, send a résumé and three letters of reference to:
Annabelle Smythe
Forbes, Lawrence, and Ross
187 Oakland Boulevard
Detroit, MI 41084
Closing date: November 12

【第 160–162 題】信件
Dear Customer,

Congratulations! You have just purchased one of the world's most sophisticated microwave ovens. This appliance has been designed with your convenience in mind. It combines an array of special features with ease of use. State-of-the-art features include a temperature sensor so that you will never again have an overcooked or undercooked meal; a 24-hour timer so that you can prepare your food when you have time and have it ready to eat when you are; an automated defrosting system so that you can prepare frozen food with no extra waiting time; a programmable chime system to let you know when your food is ready; and an automatic self-cleaning system so that your oven is always fresh and ready for use.

All of these features and more are available to you at just the push of a button. It is so simple to use. Each feature is completely explained in this manual. Just follow the step-by-step instructions and you will be cooking delicious meals in no time at all! In addition, recipes for various entrees and desserts are included at the back of the manual to get you started on your new adventures in microwave cooking. This product has been designed to give you many years of trouble-free operation as long as the instructions are followed. If for some reason the product should fail, it is completely guaranteed for one year. A complete explanation of the warranty is included on page 15 of the manual. Additional instructions and recipes are available on our website.

Thank you again for becoming a Kitchen Appliances customer.

Sincerely,
M.S. Fujimoto
President
Kitchen Appliances, Inc.

【第 163–165 題】新聞稿
More than 50,000 electronics retailers and distributors are expected at the McCormick Convention Center in Chicago starting next Saturday. Some 1,300 manufacturers from more than 35 countries will exhibit their latest high-technology equipment, including industrial equipment, office machines, and household appliances. The new products won't appear on retailers' shelves until next fall, but show attendees will be able to purchase them during the show at special prices.
Highlights of the show include the following:
• Demonstrations of robots designed for household use. Watch robots perform everyday household chores. Each day, models from a different group of manufacturers will be shown. Hall of Industry, 3:00–5:00 P.M. daily.
• Talks by product developers representing companies from various countries on topics such as The Impact of Electronic Technology on Business, Future Developments in Technology, How Electronic Technology Will Solve Our Transportation Problems, and more. Call the Convention Center or visit our website for the speaker list. Wilson Auditorium, 7:00 P.M. nightly.
• Musical equipment demonstrations. Show attendees will be able to try out the latest synthesizers, guitars, and other electronic musical equipment. Exhibit Hall A, ongoing.
• Inventors of Tomorrow, a special hands-on workshop for children ages 10–13. Free with the price of admission to the show, but due to space limitations, pre-registration is required. Call the Convention Center or visit our website to register. Saturday and Sunday, 2:00 P.M.
Visit the Convention Center website for a complete schedule of demonstrations, workshops, and special events going on throughout the show.
Tickets are available by calling the Convention Center or through the Convention Center website. Special prices are available for multi-day passes.
Contact us by phone: 800-555-0913 or on the web.
The Summer Consumer Electronics Show will continue through June 5.

【第 166–168 題】節目表
Programming for Sunday, March 26

11:30 A.M.
Ch 4 — Business Review
A review of this week's business news. This week's special guest is international business analyst Marilyn Kim of the McGuire Institute.

1:00 P.M.
Ch 9, 11 — Company Profiles
An in-depth look at significant companies around the world. Featured this week are Limnex, Inc., and Asian Global Industries, two newcomers to the international finance scene.

1:30 P.M.
Ch 4 — Up Front with Politics and Economics
Discussion of the latest political decisions affecting business and finance. Host Richard Lee interviews political analysts and finance experts.

2:00 P.M.
Ch 7, 13 — Business Today
Recent innovations in business. This week we visit with Tina and Luis Gomez, who will share how they built their small family clothing business into an international company.

3:00 P.M.
Ch 4 — World View of Business
News on business around the world, with commentaries by Masafumi Sachimoto and Jacques DeLeon.

4:00 P.M.
Ch 20 — Making Money
Successful personal investing. This week's topic: "How to Take Advantage of the Real Estate Market." Plus, tips for financing your child's college education.

【第 169–170 題】公告
As a national leader with over forty years of experience providing TV, radio, and marketing services to the corporate world, Abingdon can offer you outstanding career opportunities.
We are looking for energetic, creative, and committed professionals to join the Abingdon family. If you are looking for a position in a dynamic and stimulating work environment with plenty of room for professional growth, we want to talk to you.
We are currently seeking applications for computer programmers and software developers. We offer a competitive salary and benefits, excellent working conditions, and a chance to make a difference.
Please visit our booth at the National Career Center Job Fair during the week of October 13–18 to find out about the exciting job opportunities awaiting you at Abingdon.

【第 171–174 題】信件
International Films, Ltd.
124 West Houston St., New York, NY 10012

July 30, 20__

E. Denikos, Inc.
Earos 42
Aghia Paraskevi 15342
Athens, Greece

Dear Mr. Denikos:

I am writing to you at the request of Ms. Evangelia Makestos, who is applying for a position as an assistant in your company.

Ms. Makestos worked for me as an assistant during her summer vacations for the past three years. My colleagues and I found her to be a very competent and reliable employee. Her duties consisted of typing and copying documents, maintaining files, organizing appointment schedules, assisting visitors to the office, and other office tasks as they arose. She was able to handle multiple tasks and to work independently. She always assisted our clients in a knowledgeable, professional, and patient manner. In addition, she developed a high level of ability in the English language during the time she worked and studied in this country. We had hoped to rehire her at our company in a permanent position when she finished her business course here in New York. However, she has decided to go through with her original plan of returning to Greece.

We will miss Ms. Makestos here at International Films, but I am happy to recommend her as a valuable addition to your company staff. Please feel free to contact me at the above address if you have any questions or need further information.

Sincerely,
Elizabeth Hogan, Director
International Films, Ltd.

【第 175–177 題】網路公告
Current Issue (#148, March 20–26)
SPP Archive of back issues
Prospects (SPP Culture & Lifestyle Guide)

Moscow DAILY

Subscription Information
To order an international subscription to the English language edition of the Moscow Daily, please e-mail Vladimir Alekseev, subscription service manager.
Please include your name and address to receive a subscription coupon.

Yes! I want to subscribe to the Moscow Daily and have 5 percent of the subscription rate go to the charity of my choice:
Please check one:
□ Protecting Our Natural Resources Organization
□ Clean Oceans Today Association
□ Saving Endangered Species Society

All subscriptions are honored with a money-back guarantee. The first month's issue is complimentary.
• How to contact us
• More about the Moscow Daily
• How to subscribe to the printed newspaper
• Staff
Return to Moscow Daily web home page
© Moscow Daily. All rights reserved

【第 178–180 題】公告
TWO TYPES OF TRAINING
There are two common forms of employee training—on-the-job training and off-the-job training. On-the-job training is the most widely used and least expensive form of training. It consists of an employee learning from a supervisor or co-worker how to do the job. On-the-job training could be described as an apprenticeship. It is efficient because it is done at the workplace while the employee is fulfilling work duties. As time goes by, the employee becomes more and more skilled at the job and eventually can train other employees in turn.
Off-the-job training is the most expensive form of training. It consists of an employee being sent away from the workplace to a training program where training is provided. It is less efficient because it requires the employee to take time away from work duties. In addition, depending on where the training site is located, travel and accommodation expenses may be incurred. And of course, fees must be paid to the person or organization providing the training.
When deciding which form of training to provide, an employer must consider such things as the availability of staff with necessary skills and time to provide on-the-job training and the types of off-site training available, in addition to the expense. It may well be decided that off-the-job training is worth the cost. While the requirements are different for on-the-job training as compared to off-the-job training, the purpose of both types is the same—to improve employee efficiency and productivity.

【第 181–185 題】電子郵件與目錄
From: Hussein Gitai
To: Olga Montgomery
Subject: Errands for Monday

Olga,

I am out sick today, so there are several errands I'll need you to do for me. I have outlined them below. Please call me at home if this message is not clear.

There are several things to deliver to other floors in the library. All of these items are on my desk, and they must be delivered today. Take the DVDs to Marjorie. At the same time, you can take the black umbrella to the Lost and Found since it's on the same floor. Also, there are some books in Arabic. They go to Level 2. Deliver the biography on Anwar Sadat to Level 3.

I was scheduled to give two presentations today. The first one is a workshop in Room C. Please put a sign on the door saying, "Today's workshop is canceled." I am also scheduled to read a book to the children. Please go to Children's Services and let Adishree know that I can't do it.

Because you are a new employee, I have attached a copy of the library directory to help you find your way around. Thank you again. I hope to recover quickly and see you at work tomorrow.

Hussein

Directory
Audiovisual (DVDs, Videos) — Level 1
Biography — Level 3
Children's Services — Level 5
Fiction — Level 3
Information Desk — Level 1
International Languages — Level 3
Lost and Found Items — Level 1
Music Research Collections — Level 6
Political Science — Level 2
Research Collection, A–M — Level 6
Research Collection, N–Z — Level 6
Security Desk — Level 1
Telephones — Level 1
Workshop Rooms — Level 4

【第 186–190 題】兩封電子郵件
From: Christina van Dijk
To: Heinz Niebaum
Subject: Meeting next week

Dear Heinz,
I am coming to Germany next Wednesday at 10:00 A.M. I will be at our office in Berlin. I am free on Thursday at 9:00 A.M. to go to Potsdam and meet with you. Are you available then?

I'd like to talk about ordering computer systems from your company. Our offices in Utrecht and Tillburg are expanding and need to upgrade their technology. I'd also like to meet with a trainer from your company so that we can work out a training package. Also, could you bring a training manual with you?

Let me know if you need me to bring anything. Also let me know if 9:00 isn't good for you. Maybe we can work something out later in the day.
Christina

From: Heinz Niebaum
To: Christina van Dijk
Subject: Re: Meeting next week

Christina,
I'm delighted that you're coming to Germany. It will be very convenient for us to meet because I will actually be in Potsdam from Tuesday through Friday, so we'll be able to meet at our office there on the day you suggested. The time you suggested is a bit early for me as I will be meeting with our CEO all morning. Are you available to meet at noon? Perhaps we could meet during lunch.

I will bring the materials that you requested. Theodor Eckert, our training supervisor, will join us. It would be helpful if you could bring some of your company's brochures and a copy of the annual report for us. Thank you.
Heinz

【第 191–195 題】信件與採購單
Green Construction Co.
429 Mills Road
Minneapolis, MN 55440-0710
Tel: (763) 555-2100 Fax: (763) 555-2252

July 30, 20__

Sevil Tuncay
Construction Manager
National Bank
349 Taksim Square
Istanbul, Turkey 34400-4488

Dear Ms. Tuncay:

Thank you for contacting us to learn more about our environmentally friendly products. We suggest that you try a sample of our materials first. If you are happy with them, then you can buy more. If your order totals $10,000 or more, then we will reduce your shipping/handling fee by 3%. We prepared a purchase order for you so that you can try a sample of our products.

Our products may seem to cost more up front than other similar products. For example, you pay $200 more for our standard carpet than you would for a similar carpet that is not environmentally friendly. However, you save money in other ways. Because our carpets are made of special materials, they are much easier to clean and maintain.

One motion light is double the price of a regular light. However, motion lights save you money on electricity bills because the light stays on only when people are in the room. Also, the solar panels provide free energy. We suggest that you try the panels in several places on your building.

To buy the materials, please sign the purchase order. You may fax it to us, with your credit card number. We will ship the supplies immediately. Thank you for your business.

Yours truly,
Peter Lindstrom
Product Consultant

PURCHASE ORDER
Ship Prepaid—Add all delivery charges on invoice

National Bank
349 Taksim Square
Istanbul, Turkey 34400-4488

Tel: (212) 555-9890
Fax: (212) 555-9899

Vendor:
Green Construction Co.
429 Mills Road
Minneapolis, MN 55440-0710
Tel: (763) 555-2100
Fax: (763) 555-2252

Ship To: Melike Paksoy, Purchasing Department, Address above
Invoice To: Mert Miller, Accounting Department, Address above

Reference: Purchase Order 22-385-06T
Date: 25 February 20__
Delivery Date: ASAP
Item — Model — Number — Quantity — Unit Cost — Total Cost
C84 — Standard carpet — E569C — 2 — $500.00 — $1000.00
M22 — Motion lights — L230M — 4 — 100.00 — 400.00
S76 — Solar panels — L194S — 4 — 200.00 — 800.00
Subtotal — 2200.00
Shipping/Handling 10% — 220.00
TOTAL — $2420.00

【第 196–200 題】議程與傳真
Central Engineering Company
Board of Directors Meeting
Wednesday, November 15, 20__ 8:30 A.M.–11:30 A.M.
Place: Suite 10
AGENDA
1. Hiring challenges — Jorgen Spelman
2. Management changes — Narelle Dundee
3. Financial report — Madeira Jones
4. Technology upgrades — Jerry Carver

FAX COVER SHEET
CENTRAL ENGINEERING COMPANY
294 Green Street
Brasilia
Brazil
Tel: (55) 61 3420 4015
Fax: (55) 61 3420 4017

To: Ruben Baker
From: Narelle Dundee
Date: November 15, 20__
Pages: 1
Ref: Results of the board meeting
Message:
I hope your business trip is going well. Today's meeting went well for the most part, even though it began 30 minutes late. Jorgen wasn't there at the beginning, so I used his time slot to give my report. Jorgen finally arrived at 9:30 and gave his report. The board members were surprised to hear that job applicants complain about our salary offers. Jerry's report really shocked and upset the board. Fortunately, Madeira's report had the opposite effect. Everyone was happy to hear about our great profits.
The technology upgrades report didn't go so well. Jerry had to leave the meeting before his report because there was an Internet problem in the Electrical Engineering department. Because of this, the presenter for our third agenda item read Jerry's report, and it was a bit confusing. She didn't really know what she was talking about and couldn't answer questions satisfactorily. We decided to ask Jerry to provide written answers to questions raised by board members during the meeting.
Because we started late, we finished a half hour late, but we still had to hurry to finish within the allotted time. We decided to make the next board meeting a half-hour longer to give more time for discussion and questions.$r$, $r$hard$r$, 31
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What kind of room was reserved?$r$, $r$["A single", "A twin", "A double", "A suite"]$r$::jsonb, $r$A double$r$, $r$預訂的是一間 superior double room；single 與 superior double room 混淆，twin 與 double 混淆，suite 則未被提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Which of the following is NOT included in the price of the room?$r$, $r$["Breakfast", "Tax", "A newspaper", "Dinner"]$r$::jsonb, $r$Dinner$r$, $r$晚餐不在房價內；早餐、稅金與報紙都包含在房價內。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$How did Mr. Peterman make a reservation?$r$, $r$["By fax", "Through an agent", "By letter", "In person"]$r$::jsonb, $r$By fax$r$, $r$Peterman 先生以傳真預訂，信中提到「thank you for your confirmation fax」；其他選項都與此相矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What kind of firm is hiring?$r$, $r$["A computer company", "An accounting office", "An advertising agency", "A law firm"]$r$::jsonb, $r$A law firm$r$, $r$招聘的是一間大型律師事務所的會計人員；computer company 與 computer skills 混淆，accounting office 與 accountant 混淆，advertising agency 與 job advertisement 混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Which of the following is NOT mentioned as a qualification?$r$, $r$["Experience as a supervisor", "Familiarity with automated financial systems", "A law degree", "A degree in accounting"]$r$::jsonb, $r$A law degree$r$, $r$法律學位未被列為資格；主管經驗、熟悉自動化財務系統與會計學位都有被提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$What kind of applicant would be most attracted to this job?$r$, $r$["A lawyer", "An accountant", "A computer science major", "A director of human resources"]$r$::jsonb, $r$An accountant$r$, $r$會計人員最可能對會計職位感興趣；lawyer 與 law firm 混淆，computer science major 與 computer skills 混淆，director of human resources 與 supervisory experience 混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$The word "automated" in paragraph 5, line 2, is closest in meaning to$r$, $r$["global", "modern", "common", "mechanical"]$r$::jsonb, $r$mechanical$r$, $r$自動化系統使用機器，因此 mechanical 是正確答案；其他選項都不符合語境。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Where would this letter most likely be found?$r$, $r$["In a microwave manual", "In the mail", "In an advertisement", "In a design store"]$r$::jsonb, $r$In a microwave manual$r$, $r$這封信最可能出現在微波爐手冊中；in the mail 與 in an advertisement 都被「in this manual」否定，design store 與「this product has been designed」混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$The word "sophisticated" in line 2 is closest in meaning to$r$, $r$["popular", "advanced", "dependable", "well-known"]$r$::jsonb, $r$advanced$r$, $r$sophisticated 意思是 advanced；其他選項也可以用來形容微波爐，但意思不同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$What must the user do for trouble-free operation?$r$, $r$["Exchange the product", "Follow instructions", "Purchase another model", "Redesign the kitchen"]$r$::jsonb, $r$Follow instructions$r$, $r$使用者必須遵守手冊中的指示；交換產品與購買另一型號未被提及，redesign the kitchen 與「this product has been designed」混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$What is the main topic of the press release?$r$, $r$["The McCormick Convention Center", "Chicago's convention centers", "Electronics retailers", "The Summer Consumer Electronics Show"]$r$::jsonb, $r$The Summer Consumer Electronics Show$r$, $r$新聞稿是關於 Summer Consumer Electronics Show；McCormick Convention Center 是舉辦地點，Chicago's convention centers 與 McCormick Convention Center 混淆，Electronics retailers 是參加者。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$How many manufacturers are expected?$r$, $r$["1,300", "5,000", "13,000", "50,000"]$r$::jsonb, $r$1,300$r$, $r$將有 1,300 家製造商參展；5,000 未被提及，13,000 是將 13,000 與 1,300 混淆，50,000 是預期參加的零售商與經銷商人數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$What is on display at the Convention Center?$r$, $r$["High-technology products", "Distribution of networks", "Retail outlets", "Shelving samples"]$r$::jsonb, $r$High-technology products$r$, $r$製造商將展出最新的高科技設備；distribution of networks 與 distributors 混淆，retail outlets 與 retailers 混淆，shelving samples 與「products won't appear on retailers' shelves」混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$What do these TV listings feature?$r$, $r$["Concerts", "Business programs", "Travelogues", "Sports events"]$r$::jsonb, $r$Business programs$r$, $r$這些電視節目都是商業節目；Concerts 與 Sports events 未被提及，Travelogues 與 World View 混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$What begins on TV at 2:00 P.M.?$r$, $r$["Business Today", "Company Profiles", "Making Money", "Business Review"]$r$::jsonb, $r$Business Today$r$, $r$Business Today 於下午 2:00 開始；Company Profiles 於 1:00 開始，Making Money 於 4:00 開始，Business Review 於 11:30 開始。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$Which station would someone who has money to invest watch?$r$, $r$["Ch 4", "Ch 7", "Ch 11", "Ch 20"]$r$::jsonb, $r$Ch 20$r$, $r$想投資的人最可能看 Making Money，該節目在 Ch 20；其他頻道播出的節目對投資的幫助較小。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$What type of announcement is this?$r$, $r$["A government proclamation", "A job announcement", "A television listing", "Publicity for the opening of a National Career Center"]$r$::jsonb, $r$A job announcement$r$, $r$這是一則徵才公告；government 與 national 混淆，television listing 與提供電視服務混淆，publicity for the opening of a National Career Center 與 job opportunities 混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Which of the following people would be most interested in this announcement?$r$, $r$["A communications major", "A retired radio announcer", "A production manager", "A computer specialist"]$r$::jsonb, $r$A computer specialist$r$, $r$電腦專家最可能對電腦程式設計與軟體開發職位感興趣；其他選項的人可能對提供電視、廣播與行銷服務的公司有興趣，但不是電腦職缺。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$What is Ms. Makestos probably doing?$r$, $r$["Job hunting", "Quitting her job", "Moving to New York", "Applying to school"]$r$::jsonb, $r$Job hunting$r$, $r$Makestos 女士正在找工作；她目前沒有工作所以不是辭職，她在希臘應徵工作所以不太可能搬到紐約，applying to school 與她暑假期間工作混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$The word "competent" in paragraph 2, line 2, is closest in meaning to$r$, $r$["responsible", "friendly", "skilled", "useful"]$r$::jsonb, $r$skilled$r$, $r$competent 意思是 skilled；responsible 意思是 reliable，而 reliable 已在同一句中提及，friendly 是員工的好品質但推薦信中通常不這樣描述，useful 通常不用來形容員工的品質。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$How long did Ms. Makestos work at International Films?$r$, $r$["One summer", "Three summers", "One year", "Three years"]$r$::jsonb, $r$Three summers$r$, $r$Makestos 女士在過去三年的暑假期間於 International Films 工作；one summer 與 one year 都與「during her summer vacations for the past three years」矛盾，three years 不正確，因為她只在暑假工作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$What kind of letter is this?$r$, $r$["A letter of complaint", "A job inquiry", "A letter of recommendation", "A request for information"]$r$::jsonb, $r$A letter of recommendation$r$, $r$這是一封推薦信；信中對 Makestos 女士的讚美排除了投訴信，job inquiry 與支持她求職的信混淆，request for information 與「contact me if you need further information」混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$Where would this form most likely be seen?$r$, $r$["On a computer monitor", "On a movie screen", "In a phone book", "In a newspaper"]$r$::jsonb, $r$On a computer monitor$r$, $r$這份表格最可能出現在電腦螢幕上；movie screen 與 computer screen 混淆，phone book 與 e-mail address 混淆，In a newspaper 與「Moscow Daily web home page」矛盾，該網頁位於網路上。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$What would happen if the reader were dissatisfied with the newspaper?$r$, $r$["The newspaper would send a complimentary issue.", "The subscription would be extended.", "The reader would be contacted.", "The subscription price would be refunded."]$r$::jsonb, $r$The subscription price would be refunded.$r$, $r$所有訂閱都有退款保證；complimentary issue 無論訂戶是否滿意都會寄送，若訂戶不滿意也不會想延長訂閱，The reader would be contacted 未被提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$Which type of charities does the newspaper support?$r$, $r$["Disadvantaged children", "Disease prevention", "Environmental concerns", "Art and cultural institutions"]$r$::jsonb, $r$Environmental concerns$r$, $r$報社支持處理環境問題的慈善機構；其他選項都未被提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$Which of the following best describes on-the-job training?$r$, $r$["Expensive", "Ineffective", "Common", "Quick"]$r$::jsonb, $r$Common$r$, $r$在職訓練是最常見的訓練形式；expensive 描述的是離職訓練，ineffective 與 efficiency 混淆，quick 未被提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$What is on-the-job training similar to?$r$, $r$["An apprenticeship", "Off-the-job training", "A supervisory position", "A company benefit"]$r$::jsonb, $r$An apprenticeship$r$, $r$在職訓練類似學徒制；off-the-job training 是在職訓練的反面，supervisory position 與員工向主管學習混淆，company benefit 與訓練對員工與公司的益處混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$According to the passage, what is the purpose of training?$r$, $r$["To improve employee efficiency", "To spend excess capital", "To satisfy government requirements", "To please a supervisor"]$r$::jsonb, $r$To improve employee efficiency$r$, $r$訓練的目的是提高員工效率；spend excess capital 與 satisfy government requirements 未被提及，to please a supervisor 是訓練有素員工的結果。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Where does Marjorie work?$r$, $r$["Level 1", "Level 2", "Level 3", "Level 4"]$r$::jsonb, $r$Level 1$r$, $r$Marjorie 可能在視聽部門工作，該部門與失物招領在同一層樓，也就是 Level 1；其他選項都不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$To which department should Olga take the Arabic books?$r$, $r$["Biography", "Fiction", "International Languages", "Political Science"]$r$::jsonb, $r$International Languages$r$, $r$阿拉伯文書籍送到 Level 2，而 Political Science 是該層唯一列出的部門；其他選項都不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$Why should Olga put a sign on a door?$r$, $r$["To help children learn to read", "To tell library users that a workshop location has changed", "To inform people that Hussein can't give a presentation", "To let Adishree know that Hussein is out of the office today"]$r$::jsonb, $r$To inform people that Hussein can't give a presentation$r$, $r$Olga 要掛告示說「Today's workshop is canceled」，因為 Hussein 無法主持；幫助兒童學閱讀與 Hussein 朗讀給兒童聽的約定混淆，workshop location has changed 在文中未提及，通知 Adishree 是 Olga 親自去做的事，不是掛告示。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$Why does Olga need a library directory?$r$, $r$["She hasn't been working at the library for long.", "Several locations have changed recently.", "She has never been in the library before.", "People often get lost in the library."]$r$::jsonb, $r$She hasn't been working at the library for long.$r$, $r$Hussein 附上目錄是因為 Olga 是新員工；其他選項是人們不熟悉圖書館位置的可能原因，但不是正確答案。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$What does Hussein plan to do tomorrow?$r$, $r$["Stay home", "Show Olga around the library", "Return to work", "Read a story to children"]$r$::jsonb, $r$Return to work$r$, $r$Hussein 希望明天回到工作崗位；stay home 是他今天在做的事，show Olga around 與圖書館目錄混淆，read a story to children 是他今天原定要做的事。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$What does Christina want to discuss at the meeting with Heinz?$r$, $r$["Finding train schedules", "Buying computers", "Mailing packages", "Expanding office space"]$r$::jsonb, $r$Buying computers$r$, $r$Christina 想與 Heinz 討論向他的公司訂購電腦；train schedules 是 train 一詞在不同語境的用法，mailing packages 是 package 一詞在不同語境的用法，expanding office space 是 Christina 公司正在發生的事，但不是她想討論的事。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$Where will Heinz and Christina meet?$r$, $r$["Berlin", "Potsdam", "Utrecht", "Tillburg"]$r$::jsonb, $r$Potsdam$r$, $r$他們將在 Heinz 公司位於 Potsdam 的辦公室見面；Berlin 是 Christina 週三所在的地方，Utrecht 與 Tillburg 是 Christina 公司設有辦公室的兩個城市。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$What day will they meet?$r$, $r$["Tuesday", "Wednesday", "Thursday", "Friday"]$r$::jsonb, $r$Thursday$r$, $r$Christina 提議週四見面，Heinz 也同意；Tuesday 是 Heinz 在 Berlin 的第一天，Wednesday 是 Christina 在 Berlin 的第一天，Friday 是 Heinz 在 Berlin 的最後一天。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$Why can't Heinz see Christina at 9:00?$r$, $r$["He will be in another city.", "He has to pick up Mr. Eckert at the train station.", "He will be supervising a training session.", "He has to meet with someone else."]$r$::jsonb, $r$He has to meet with someone else.$r$, $r$Heinz 整個早上要與公司 CEO 開會；He will be in another city 與 e-mail 中提到的其他城市混淆，pick up Mr. Eckert 與 Eckert 先生將從另一城市抵達混淆，supervising a training session 與 Eckert 先生擔任訓練主管的工作混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$What will Heinz bring to the meeting with Christina?$r$, $r$["Some computers", "A training manual", "Some brochures", "An annual report"]$r$::jsonb, $r$A training manual$r$, $r$Christina 請 Heinz 帶訓練手冊，他也同意；computers 是 Heinz 公司銷售的產品，brochures 與 annual report 是 Heinz 請 Christina 帶去的東西。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$Who is the construction manager at the National Bank?$r$, $r$["Sevil Tuncay", "Peter Lindstrom", "Melike Paksoy", "Mert Miller"]$r$::jsonb, $r$Sevil Tuncay$r$, $r$信件是寫給 Sevil Tuncay 的；Peter Lindstrom 在 Green Construction Company 工作，Melike Paksoy 在銀行採購部門工作，Mert Miller 在會計部門工作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$What is special about the products at Green Construction?$r$, $r$["They cost less than other companies' products.", "They don't harm the natural environment.", "They use more electricity than most other products.", "They can be ordered by fax."]$r$::jsonb, $r$They don't harm the natural environment.$r$, $r$Green Construction Company 製造環保產品；They cost less 不正確，因為產品更貴，They use more electricity 不正確，因為產品用電較少，They can be ordered by fax 雖然正確但並不特別，大多數產品都可以用傳真訂購。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$How much does Green Construction charge for shipping on orders over $10,000?$r$, $r$["3%", "7%", "10%", "22%"]$r$::jsonb, $r$7%$r$, $r$公司收取 7%，比平常 10% 的運費少 3%；3% 是從平常運費中扣除的金額，10% 是平常運費，22% 與採購單上的 $220 運費混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$What is the price for a carpet that is not environmentally friendly?$r$, $r$["$200", "$300", "$500", "$700"]$r$::jsonb, $r$$300$r$, $r$價格比 Green Construction Company 收取的 $500 少 $200；$200 是兩種地毯的價差，$500 是環保地毯的價格，$700 比環保地毯貴 $200。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$What is the price of one regular light?$r$, $r$["$40", "$50", "$100", "$400"]$r$::jsonb, $r$$50$r$, $r$價格是 $100 動態感應燈價格的一半；$40 未被提及，$100 是一盞動態感應燈的價格，$400 是採購單上四盞動態感應燈的價格。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$What time did the meeting start?$r$, $r$["8:30", "9:00", "9:30", "11:30"]$r$::jsonb, $r$9:00$r$, $r$會議比預定時間晚 30 分鐘開始；8:30 是預定開始時間，9:30 是 Jorgen Spelman 抵達的時間，11:30 是預定結束時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$What was the topic of the first report given?$r$, $r$["Hiring challenges", "Management changes", "Finances", "Technology"]$r$::jsonb, $r$Management changes$r$, $r$傳真作者 Narelle Dundee 因為 Jorgen Spelman 遲到，先就她的主題 management changes 發言；Hiring challenges 是原定第一個報告的主題，Finances 與 Technology 是後來報告的主題。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$How did people feel about the financial report?$r$, $r$["Dissatisfied", "Confused", "Happy", "Shocked"]$r$::jsonb, $r$Happy$r$, $r$每個人聽到 Madeira Jones 的財務報告都很高興；Dissatisfied 與 Confused 是大家對科技報告的感受，Shocked 是大家對招聘挑戰報告的感受。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$Who spoke about technology upgrades?$r$, $r$["Jerry Carver", "Narelle Dundee", "Madeira Jones", "Jorgen Spelman"]$r$::jsonb, $r$Madeira Jones$r$, $r$第三位報告人也報告了科技升級；Jerry Carver 是原定報告人，Narelle Dundee 是傳真作者，Jorgen Spelman 是招聘挑戰報告人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$How long did the meeting last?$r$, $r$["½ hour", "2½ hours", "3 hours", "3½ hours"]$r$::jsonb, $r$3 hours$r$, $r$會議晚開始、晚結束，但仍持續了預定的三小時；½ hour 是下次會議計畫增加的時間，2½ hours 比預定時間少半小時，3½ hours 是下次會議的長度。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 31
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
-- Test 4 Part 5 單句填空 (sort_order 32)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 4 — Part 5 單句填空$r$, $r$Part 5 單句填空：每題有一個空格，從四個選項中選出最適合填入空格的字詞。第 101–140 題。$r$, $r$hard$r$, 32
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$A ______ firm will help us find software.$r$, $r$["consultation", "consultant", "consulting", "consult"]$r$::jsonb, $r$consulting$r$, $r$「consulting firm」是固定商業術語，指顧問公司。consultation 是名詞「諮詢」（指事物），consultant 是指「顧問」（指人），consult 是動詞，都不能修飾 firm。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$______ Mr. Jeffries to get the job done.$r$, $r$["Count on", "Count from", "Count in", "Count up"]$r$::jsonb, $r$Count on$r$, $r$count on 意為「依賴、指望」，符合句意。count from 是「從……開始數」，count in 是「把……算進去」，count up 是「總計」，皆不合語意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Ms. Nyguen had submitted her résumé before she ______ the position was filled.$r$, $r$["will know", "knows", "has known", "knew"]$r$::jsonb, $r$knew$r$, $r$過去發生的動作之後又發生另一個過去動作，用簡單過去式。will know 是未來式，knows 是現在式，has known 是現在完成式，皆不合時態。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$If Mr. Donna were looking for a permanent job, our recruiter ______ help.$r$, $r$["may", "will", "can", "could"]$r$::jsonb, $r$could$r$, $r$與現在事實相反的假設條件句，結果子句用 could。may、will、can 都不能用於非真實條件句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$The purchaser wanted the equipment ______ by Monday morning.$r$, $r$["delivered", "delivering", "will be delivered", "must be delivered"]$r$::jsonb, $r$delivered$r$, $r$設備由他人送達，用過去分詞作受詞補語。delivering 是現在分詞（主動），will be delivered 與 must be delivered 不能接在 want 後面。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$The company's quarterly earnings were up; the ______ officers felt satisfied.$r$, $r$["nevertheless", "therefore", "however", "for this purpose"]$r$::jsonb, $r$therefore$r$, $r$therefore 表示因果關係（獲利上升，所以主管滿意）。nevertheless 與 however 表示意外結果，for this purpose 表示目的，皆不合邏輯。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$______ substantial layoffs, costs were reduced.$r$, $r$["When", "Because of", "Although", "Since"]$r$::jsonb, $r$Because of$r$, $r$Because of 表示因果關係且後接名詞片語。When 後接子句，Although 表示讓步，Since 後接子句，皆不合句型與語意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Consumer confidence fell ______ April.$r$, $r$["next", "on", "in", "the"]$r$::jsonb, $r$in$r$, $r$月份前用介系詞 in。next 雖可與 month 連用但表示即將到來的未來，on 用於日期，the 不是介系詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Price quotes ______.$r$, $r$["have daily been announced", "have been announced daily", "daily have been announced", "have been daily announced"]$r$::jsonb, $r$have been announced daily$r$, $r$表示明確頻率的副詞 daily 通常置於句尾。其他三個位置皆不恰當。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$The administration allows Thailand ______ Indonesia trade benefits.$r$, $r$["but", "nor", "and so", "and"]$r$::jsonb, $r$and$r$, $r$and 平等地連接兩個項目。but 表示對比，nor 通常與 neither 連用，and so 表示順序或因果。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$The talks will take place ______ Brussels.$r$, $r$["at", "the", "in", "to"]$r$::jsonb, $r$in$r$, $r$城市名稱前表示地點用 in。at 用於特定時間，the 是冠詞不是介系詞，to 表示方向。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Many workers can't use computers; ______, training is required.$r$, $r$["on the whole", "besides", "consequently", "for example"]$r$::jsonb, $r$consequently$r$, $r$consequently 表示因果關係（不會用電腦，所以需要訓練）。on the whole 是總結前文，besides 是補充資訊，for example 是舉例。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Management let the employees ______ at two o'clock.$r$, $r$["leave", "left", "was leaving", "was left"]$r$::jsonb, $r$leave$r$, $r$let 後接原形動詞。left 是過去式，was leaving 是過去進行式，was left 是被動過去式，皆不能用於 let 的句型。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$If our candidates ______ elected, we'll have a strong board.$r$, $r$["are", "were", "have been", "will be"]$r$::jsonb, $r$are$r$, $r$現在或未來可能實現的條件句，if 子句用現在式。were 用於與事實相反的假設，have been 是現在完成式，will be 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$It's important that the clients ______ interested.$r$, $r$["are seeming", "will seem", "is seeming", "seem"]$r$::jsonb, $r$seem$r$, $r$客戶是感到興趣的人，用動詞原形 seem。are seeming 與 is seeming 是進行式，狀態動詞很少用進行式，will seem 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$Find ______ the details and write a report.$r$, $r$["up", "about", "out", "around"]$r$::jsonb, $r$out$r$, $r$find out 是雙詞動詞，意為「查明、發現」。up、about、around 都不能與 find 搭配完成此動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$The meeting ______ going on since eight o'clock this morning.$r$, $r$["has been", "was", "is", "will be"]$r$::jsonb, $r$has been$r$, $r$從過去開始並持續到現在的動作，用現在完成式。was 是過去式，is 是現在式，will be 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$The consultant ______ his business if he had advertised.$r$, $r$["doubled", "will double", "would double", "could have doubled"]$r$::jsonb, $r$could have doubled$r$, $r$過去非真實條件句（if 子句用過去完成式），結果子句用 could have 或 would have 加過去分詞。doubled 是過去式，will double 是未來式，would double 是現在條件式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$Mr. Dalla would like the invoices ______ directly to Milan.$r$, $r$["fax", "faxing", "be faxed", "faxed"]$r$::jsonb, $r$faxed$r$, $r$發票由他人傳真，用過去分詞。fax 是原形，faxing 是現在分詞，be faxed 是被動式（此處應為過去分詞作補語）。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$The members would resign if they ______ asked to do so.$r$, $r$["are", "were", "will be", "would be"]$r$::jsonb, $r$were$r$, $r$非真實條件句的 if 子句中 be 動詞用 were。are 是現在式，will be 是未來式，would be 是條件式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$Ambition, talent, ______ desire are ingredients for success.$r$, $r$["or", "never", "yet", "and"]$r$::jsonb, $r$and$r$, $r$and 平等地連接項目。or 表示選擇，never 與 yet 不是對等連接詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$Only five years ago, there ______ a shortage of computer specialists.$r$, $r$["was", "were", "has been", "have been"]$r$::jsonb, $r$was$r$, $r$需要簡單過去式且與單數主詞 shortage 一致。were 是複數過去式，has been 與 have been 是完成式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$The board reported that more funds ______ for training.$r$, $r$["was given", "could have given", "should be given", "is given"]$r$::jsonb, $r$should be given$r$, $r$should be given 表示意圖或建議。was given 是過去被動且與 funds 數不一致，could have given 需要主動主詞，is given 是現在被動且與 funds 不一致。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$Some employees get their paychecks automatically ______ in their bank accounts.$r$, $r$["deposited", "depositing", "are deposited", "deposit"]$r$::jsonb, $r$deposited$r$, $r$薪水由他人存入，用過去分詞。depositing 是現在分詞，are deposited 是現在被動，deposit 是原形。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$Costs should be cut; ______, the number of staff positions will be reduced.$r$, $r$["however", "therefore", "meanwhile", "but"]$r$::jsonb, $r$therefore$r$, $r$therefore 表示因果或結果。however 表示意外結果，meanwhile 表示同時發生，but 表示對比。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$Office branches are located ______ the metropolitan area.$r$, $r$["on", "at", "about", "throughout"]$r$::jsonb, $r$throughout$r$, $r$throughout 意為「遍及」城市或地區內許多不同地點。on 與 at 可用於街道地址但不用於城市，about 意為「關於」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$The company offers a ______ plan for its workers.$r$, $r$["retirement", "retiring", "retire", "retired"]$r$::jsonb, $r$retirement$r$, $r$retirement plan 是固定商業術語。retiring 是現在分詞，retire 是原形動詞，retired 是過去分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$______ Mr. Hague finished the job interview, he felt relieved.$r$, $r$["While", "Because of", "During", "After"]$r$::jsonb, $r$After$r$, $r$After 表示事件的時間順序。While 表示同時進行，Because of 表示因果且後不接子句，During 表示同時但後接名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Ms. Lopez has ______ learned to create zip files.$r$, $r$["yet", "ever", "already", "certain"]$r$::jsonb, $r$already$r$, $r$already 是副詞，表示動作比預期更早完成。yet 表示時間限制結束，ever 意為「在任何時候」，certain 是形容詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$The paychecks will be delivered ______ they arrive from the accounting department.$r$, $r$["before", "soon", "when", "during"]$r$::jsonb, $r$when$r$, $r$when 表示時間順序，尤其一個動作受另一個動作影響。before 不合邏輯，soon 不是 when 的正確形式，during 後不能接子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$The report outlines the products for the first quarter ______ the year.$r$, $r$["to", "at", "from", "of"]$r$::jsonb, $r$of$r$, $r$of 用來表示部分與整體的關係（一年中的第一季）。to 表示方向，at 用於特定時刻，from 表示來源。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$The benefits package is impressive; ______, the director promotes only from within the company.$r$, $r$["for example", "when", "despite", "nevertheless"]$r$::jsonb, $r$for example$r$, $r$for example 舉出具體例子說明一般陳述。when 表示時間順序，despite 與 nevertheless 表示意外結果。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$This company attempts to make its employees ______ like family.$r$, $r$["feeling", "feels", "felt", "feel"]$r$::jsonb, $r$feel$r$, $r$員工是感到像家人的人，用動詞原形。feeling 是現在分詞，feels 是第三人稱單數，felt 是過去式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$If the bills ______ in five days, the company will seek damages.$r$, $r$["weren't paid", "won't have paid", "aren't paid", "don't pay"]$r$::jsonb, $r$aren't paid$r$, $r$現在真實條件句可在 if 子句用現在被動式。weren't paid 是過去被動，won't have paid 是未來完成被動，don't pay 是主動式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$The bank ______ another branch in Houston within the next year.$r$, $r$["opened", "will be opening", "have opened", "would open"]$r$::jsonb, $r$will be opening$r$, $r$will be opening 表示與 within the next year 一致的未來時間。opened 是過去式，have opened 是現在完成式，would open 是條件式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$Could you have the assistant ______ my office before he leaves today?$r$, $r$["stop off", "stop for", "stop to", "stop by"]$r$::jsonb, $r$stop by$r$, $r$stop by 是雙詞動詞，意為「順道拜訪」。stop off 意為「中途短暫停留」，stop for 意為「為了某個目的而停下」，stop to 意為「停下來以完成某動作」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$The ______ was settled on Saturday.$r$, $r$["dispute", "disputing", "disputable", "disputant"]$r$::jsonb, $r$dispute$r$, $r$dispute 意為「爭論、爭議」。disputing 是動名詞，disputable 是形容詞，disputant 是指參與爭議的人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$Make sure to use an ______ dealer.$r$, $r$["authority", "authorization", "authorized", "authoritarian"]$r$::jsonb, $r$authorized$r$, $r$authorized 是形容詞，意為「經授權的經銷商」。authority 是指人的名詞，authorization 是指事物的名詞，authoritarian 意為「要求絕對服從的」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$The printer apologized for ______ two names on the program.$r$, $r$["leaving for", "leaving out", "leaving to", "leaving from"]$r$::jsonb, $r$leaving out$r$, $r$leave out 是雙詞動詞，意為「遺漏」。leaving for 表示帶著目的地離開，leaving to 意為「遺贈」，leaving from 表示離開某地。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$Mr. Fox ______ the results tomorrow afternoon.$r$, $r$["will be knowing", "will know", "will have known", "is going to be knowing"]$r$::jsonb, $r$will know$r$, $r$需要簡單未來式。will be knowing 與 is going to be knowing 是現在進行式，will have known 是未來完成式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 32
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
-- Test 4 Part 6 短文填空 (sort_order 33)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 4 — Part 6 短文填空$r$, $r$【第 141–143 題】備忘錄
From: Cheryl Milkov
To: Gary Bauers
Re: Vacation tasks

I have approved your request to take a vacation from December 20 to January 3. Please take care of the following before you leave.

1. For safety reasons, ______ all floor heaters and appliances, such as coffeemakers, in your office. Turn off the lights and the computer. Close all windows.

2. Turn in your annual report to me. It should be ______ three and five pages in length. Make sure to make a photocopy for yourself.

3. ______ your timesheet to the payroll office.

4. Ask a co-worker to respond to your urgent phone calls. Leave a message on your voicemail system with your co-worker's phone number and your return date.

5. Add an "out-of-office message" to your e-mail system.

【第 144–146 題】廣告
How would you like to save 50% on a rental car? Contact National Car Rental today!

You pay just half the usual rate on weekend rentals of compact cars. What a deal! But you have to hurry! This special ______ is available only for a short time.

National Car Rental also has luxury cars, trucks, and sports utility vehicles, and all are ______ with air-conditioning, a radio, and a CD player.

With offices at every major airport and in neighborhoods throughout the city, there is always a National Car Rental location close to you. Renting a car from us is easy.

Call now to reserve your ______ and be sure to ask about the 50% discount. Note that this discount does not include insurance and is only available on certain weekends. Just go to our website to find the National Car Rental office closest to you!

【第 147–149 題】備忘錄
From: Jun Oh, Benefits Manager
To: Marcus Mains
Re: Special Retirement Opportunity

Thank you for requesting information about the Early Retirement Program. Please review these requirements. If you qualify, act quickly. Applications are due December 1.

Early Retirement Program

1. Employees must meet these ______:

• Be age 50 with 20 years of employment at this company.
• OR have 25 years of employment at this company (age is not a factor).
(Retirement funds are reduced by 2% for each year that you are under age 55.)

2. ______ employees should apply by December 1, 20__. The retirement program ______ on January 1, 20__.

3. Attend a workshop to learn more. E-mail my office to request the workshop schedule.

【第 150–152 題】小冊子
Checklist for Starting Your Own Business

Are you thinking of starting your own business? Before you come up with a name and register your business, it's important to do a bit of homework. While most people think that starting a business is one of the most difficult things to do, this is actually not true. It is fairly easy to get a business started. The difficult part is keeping a business running, especially for the first few years. ______ off on the right foot is very important, however. This brochure will help you launch your business by following these steps.

Preparation: This section ______ you through the brainstorming process and helps you write a business plan. Learn to start thinking like an entrepreneur.

Hiring: Who can you trust to help you run a business? Here we will discuss the pros and cons of employing family and friends.

Maintaining Control: So you've got your business name and you've hired your staff. Now, you need to let everyone know who is boss and how ______ going to run.

Expanding: You're following the plan and everything is going great. Are you ready to take your business to the next level? It's time to make a profit.$r$, $r$hard$r$, 33
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$For safety reasons, ______ all floor heaters and appliances, such as coffeemakers, in your office.$r$, $r$["unplug", "hook up", "activate", "refurbish"]$r$::jsonb, $r$unplug$r$, $r$出差前拔掉電器插頭較安全，unplug 意為「拔掉插頭」。hook up 是「接上」，activate 是「啟動」，refurbish 是「整修」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$It should be ______ three and five pages in length.$r$, $r$["between", "until", "from", "for"]$r$::jsonb, $r$between$r$, $r$between...and... 用來描述長度範圍。until、from、for 都可描述長度，但不能與 and 連用。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$______ your timesheet to the payroll office.$r$, $r$["Submission", "Submissive", "Submits", "Submit"]$r$::jsonb, $r$Submit$r$, $r$這是祈使句動詞形式，給讀者指示。Submission 是名詞，Submissive 是形容詞，Submits 是第三人稱現在式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$But you have to hurry! This special ______ is available only for a short time.$r$, $r$["celebration", "expansion", "increase", "bargain"]$r$::jsonb, $r$bargain$r$, $r$bargain 意為「便宜貨、特價」。celebration、expansion、increase 都與低價或折扣無關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$National Car Rental also has luxury cars, trucks, and sports utility vehicles, and all are ______ with air-conditioning, a radio, and a CD player.$r$, $r$["equip", "equipped", "equipping", "equipment"]$r$::jsonb, $r$equipped$r$, $r$完成被動語態動詞需用過去分詞。equip 是原形，equipping 是現在分詞，equipment 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Call now to reserve your ______ and be sure to ask about the 50% discount.$r$, $r$["suite", "vehicle", "voucher", "accommodation"]$r$::jsonb, $r$vehicle$r$, $r$租車公司理應預訂車輛。suite、voucher、accommodation 雖可預訂，但不是在租車公司預訂的東西。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Employees must meet these ______:$r$, $r$["requirements", "colleagues", "deadlines", "advisors"]$r$::jsonb, $r$requirements$r$, $r$備忘錄列出參加提前退休計畫的條件 requirements。colleagues、deadlines、advisors 雖然都可能被「符合」，但不符合上下文。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$______ employees should apply by December 1, 20__.$r$, $r$["Interest", "Interests", "Interested", "Interesting"]$r$::jsonb, $r$Interested$r$, $r$Interested 是形容詞，描述員工的感受。Interest 與 Interests 可作名詞或動詞但不能作形容詞，Interesting 描述令人感興趣的事物。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$The retirement program ______ on January 1, 20__.$r$, $r$["began", "will begin", "had begun", "have begun"]$r$::jsonb, $r$will begin$r$, $r$員工應在 12 月 1 日前申請，計畫將於明年 1 月開始。began 是過去式，had begun 是過去完成式，have begun 是現在完成式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$______ off on the right foot is very important, however.$r$, $r$["Start", "Starting", "To start", "You start"]$r$::jsonb, $r$Starting$r$, $r$動名詞作句子的主詞。Start 是現在式動詞，To start 是不定詞，You start 是主詞加動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$This section ______ you through the brainstorming process and helps you write a business plan.$r$, $r$["guides", "controls", "promotes", "translates"]$r$::jsonb, $r$guides$r$, $r$guides 意為「引導、教導」，符合手冊的目的。controls、promotes、translates 都不符合上下文。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Now, you need to let everyone know who is boss and how ______ going to run.$r$, $r$["your operation", "is your operation", "your operation is", "will your operation"]$r$::jsonb, $r$your operation is$r$, $r$這是間接問句，用陳述句語序。your operation 缺少 is，is your operation 與 will your operation 用了問句語序。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 33
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
-- Test 4 Part 7 閱讀理解 (sort_order 34)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 4 — Part 7 閱讀理解$r$, $r$【第 153–155 題】圖表
CROWDING THE PLANET

This chart shows how much the world's population grew between 1900 and 2000, and how much experts believe it will grow by 2025. The numbers are in billions.

1900: 1 billion; 1925: 2 billion; 1950: 2.5 billion; 1975: 4 billion; 2000: 6 billion; 2025: 9 billion.

【第 156–158 題】文章
When a position becomes vacant, finding a new employee with the skill-set and personality that suit the needs of that particular workplace is a challenge that many companies face. First, the company must outline the tasks and responsibilities involved in the position to be filled. A careful analysis of these will help the company define what skills, abilities, and knowledge an employee must have in order to carry out the job successfully. Often it is the process of writing the job description and vacancy announcement that helps the company define the qualities they seek in a new employee.

Once the requirements of the position are defined, the next challenge is to find the person who can meet those requirements. One of the most common ways to locate a qualified person to fill a vacant position is to look within the organization itself. Is anyone currently working for the company who could do the job? This is often the best way to find qualified people. They are already known to the company, have been successful in it, and are familiar with its people, procedures, and policies.

If there is no available person within the company who is qualified to fill the vacancy, then someone must be sought outside the organization. Some of the most common sources of new employees are educational institutions such as high schools, junior colleges, four-year colleges, and universities. Companies also use newspapers and industry association newsletters to help locate job applicants.

【第 159–161 題】公告
Aeronautic Systems, Inc., the Berlin-based company also known as AeroSys, has made an agreement with three of the world's major international airlines to provide a satellite system for voice and data communications, a company spokesperson announced last week. This agreement is a major leap forward for the company, which began operations just three years ago and has now gained the business of three of the airline industry's largest companies.

The agreement with Skyways, Air One, and Travelers International will provide communications between aircraft and on-ground systems for operational control and air-traffic services. The agreement was signed last month, and AeroSys will begin providing services to the airlines before the end of the year.

【第 162–165 題】公告
San Juan Academy has developed a unique approach to dealing with underachieving students. Instead of doling out punishment for incomplete assignments, or assigning extra hours of tutoring for bad grades, the academy provides failing students with a reward. Through the Computers for Success program, San Juan Academy students who fall behind their classmates in reading and mathematics are given their own computers. For nine weeks, the students get to keep a personal computer with a printer and software in their homes. They can work and play with the computer whenever they like and as often as they like.

Is this a prize for being bad in school? "It may look that way to an outsider," says school principal Edna Seymour, "but this approach is actually well-backed up by research. Studies show that students who are computer literate do much better in school. The figures rise for students who actually have a computer at home, and are even higher for students from homes where most of the family members are comfortable using a computer."

Because of this, when a student is given a computer to take home, families are encouraged to get into the act, too. Students in the Computers for Success program are required, together with their parents and siblings, to attend a weekend computer seminar. This way everyone in the family becomes familiar with the use of the computer. This is an investment in the students' educational future. "It is widely accepted that parental involvement makes all the difference in a child's school success," says Principal Seymour. "We are extending that idea to involve families in our computer literacy program. As part of that program, we make it possible for families to buy refurbished computers at an affordable price. Many of our families have already taken advantage of this opportunity. On the whole, we have been very pleased with the Computers for Success program."

【第 166–169 題】文章
We most often think of communication as talking, but it commonly occurs in other forms as well. In addition to words, communication can occur in the form of pictures or through actions.

When we speak or write, we are using words to communicate our ideas and feelings. It is essential for people to use words effectively in order to communicate clearly. Although words may seem straightforward, they are as subject to misinterpretation as any other form of communication.

Pictures can be a quite powerful form of communication. You will understand this if you think of any great work of art. Businesses can successfully use pictures in posters, charts, signs, and packaging. When combining words and pictures, the design should be carefully planned out. The pictures used on posters and charts, as well as in brochures and advertisements, should complement rather than conflict with the words.

Action is an important form of communication that we are often unaware of. As the adage says, "Actions speak louder than words." This medium is most important when dealing face-to-face with employees, colleagues, and clients. A frown, a handshake, a wink, and even silence all have meaning and people will attach significance to these actions. Just as it is important to choose our words carefully, it is also important to be aware of our actions and of how they may be perceived by others.

【第 170–171 題】公告
Responding to the needs of an aging population, Health Network, Inc. of Melbourne and Futura Computing of Perth Amboy have agreed to cooperate in the development of handheld, computerized products to help the elderly monitor their health. It is widely accepted in the health-care field that patients who participate in monitoring their health status enjoy healthier lives. They are more aware of the factors affecting their health and are better-informed participants in making decisions regarding their health care. It is expected that these products will go a long way toward improving the health of senior citizens.

The cost of these products to the individual consumer will be covered under most insurance plans. They will be made available free or at reduced cost to low-income senior citizens who qualify according to government guidelines.

【第 172–173 題】公告
Operation of Detroit's trash incinerator, the largest in the nation, was halted last month, less than a year after it was put into service. The huge plant, which was designed to change waste into energy, had been hailed as an innovative means of putting trash to good use. However, soon after the plan began operating, unhealthy levels of mercury began to be detected in the air around the city. It was soon discovered that the culprit was the new incinerator. Entire neighborhoods were threatened by the toxins being discharged into the air. Environmental officials ordered the plant to be shut down last week. They say it is uncertain when, or even whether, the plant will reopen.

【第 174–177 題】文章
Absenteeism is an ongoing problem in many companies, and the Stummering Corporation was no exception. Absenteeism and late arrival had been issues there for a long time, so management decided to study the problem. During the months of January through June of this year, employee absentee rates and arrival times were monitored. It was discovered that the average employee was showing up for work fifteen minutes late three times a week. In addition, the study showed that the majority of employees were missing a minimum of one day of work per month. Aside from the direct effects this situation was having on productivity, it was also creating a noticeable impact on employee morale. Management knew that this was a serious problem and that something had to be done right away.

Human Resources suggested that management undertake an incentive program. A plan was devised whereby every employee who arrived at work on time every day during the month of August would be eligible for a cash award. Within five days of the announcement, the number of late arrivals had declined to the lowest level the company had ever experienced. The company decided to extend the program so that employees who didn't miss any days of work for the rest of the year (exclusive of approved vacations) would also be eligible for a cash award. As a result, absenteeism declined dramatically. Stummering plans to continue the program into next year and is looking into making it permanent company policy. This successful program could easily be replicated at other companies. It worked for Stummering. It could work for you.

【第 178–180 題】信件
WALTERS CORPORATION
3255 Trenton Avenue, Columbus, OH 43216

November 20, 20__

Mr. Alan Porter
2870 Kenewick Drive
Bloomington, IN 42777

Dear Mr. Porter,

We were pleased to receive your letter and résumé inquiring about the vacant position which we announced in the Journal of Engineering and Business last month. Unfortunately, your letter arrived on my desk several days after the closing date of November 1. We received an overwhelming response to our job announcement. There were over 25 applications from qualified accountants. Although you appear to be well qualified for the position we announced, I am sorry to inform you that we have already hired another applicant. However, we were impressed with your background, and we would like to keep your résumé on file. We anticipate hiring again in the spring or summer of next year. We will inform you when another position that matches your qualifications becomes vacant.

We wish you the best of luck in your job search.

Thank you for your interest in the Walters Corporation.

Sincerely,
John Simons
Director of Human Resources

【第 181–185 題】電話留言表（兩則）
Form 1
DATE: June 19, 20__ TIME: 5:15 P.M.
FOR: (blank)
RECEIVED BY: Lev
CALLER: Marina
PHONE NUMBER: (3272) 43-98-58
MESSAGE: She immediately needs 2 computers, 10 packs of ink cartridges, 5 standard phones, and 2 photocopiers: 1 industrial-sized and 1 personal-sized. She also needs furniture: 2 large wooden desks, 4 small wooden chairs, 1 tall metal filing cabinet, and 1 long metal meeting table. She can wait 7 days for the furniture. Please call her back to confirm fulfillment of this order.
CALL BACK REQUESTED? YES

Form 2
DATE: June 20, 20__ TIME: 9:20 A.M.
FOR: Marina
RECEIVED BY: Konstantin
CALLER: Alonya
PHONE NUMBER: (095) 555-4503
MESSAGE: Most of those items are here in Moscow. There will be a three-day delay on the large copier. Also, she will have to order the table from Almaty, so it will arrive 1 day after your deadline. Let her know if that's OK. Express shipping is possible. She can explain the charges for that if you are interested. Call her back today to order. She's headed to Berlin tomorrow, then on to Paris later in the week, so this has to be taken care of today.
CALL BACK REQUESTED? YES

【第 186–190 題】電子郵件與表格
From: Guillermo Grimaldi
To: Samantha Young
Subject: Survey Results

We have the results of our Preferred Investments Survey. I have attached the "Types of Investments" table.

There is one change on the survey compared to last year. We divided one major category into two parts. The parts are "buildings" and "property." That's why we don't have a number from last year to use as a comparison.

We talked to 1,000 investors between March 1 and March 15. While most of them put their money into a variety of investments, the survey shows that this year there was a greater variety in the type of investment chosen than last year. More people are purchasing each different type of investment. For example, look at the number of mutual fund investors last year (800) as compared to this year (850).

These results will help our company better decide how to sell our investment products. We predict three types of investment will increase in popularity, and they should be heavily advertised over the next year. Also, we predict that three investments will decrease in popularity. We should decide what to do about those. Are you available on Friday morning? Let's discuss the declining investments.

Types of Investments, March 1–15
Investment | Number of Investors (this year) | Number of Investors (last year) | Prediction*
Annuity | 825 | 815 | s
Bonds | 1,000 | 850 | s
Cash | 1,000 | 1,000 | s
Gold | 625 | 600 | d
IRA 900 | 875 | — | d
IRA, Roth | 975 | 900 | u
Mutual Fund | 850 | 800 | s
Real Estate, buildings | 987 | — | d
Real Estate, property | 700 | — | u
Savings | 1,000 | 1,000 | s
Stocks, domestic | 945 | 936 | s
Stocks, international | 965 | 900 | u
*Prediction: d=will go down; s=will stay the same; u=will go up

【第 191–195 題】廣告與電子郵件
THE 20TH ANNUAL HOME ELECTRONICS SHOW
January 20–24

Join us at the Convention Center to see the latest in home electronics. Companies from around the country will display new model stereos, TVs, and sound systems for home use, as well as the latest in home security devices. Don't miss the special domestic robot demonstrations. See robots clean floors, wash dishes, even take out the garbage!

Admission to the show costs $10 for adults, $5 for children ages 5–12. Children under 5 will not be admitted. An extra $3 fee is charged for some special events. These include:

January 21 — Movie: "The Home of Tomorrow"
January 22 — Speaker: Roberta Wilkinson, President of Automation, Inc. Topic: The invention team at Automation, Inc.
January 23 — Demonstration: Home Security Systems
January 24 — Reception with JET Company, the Designers of RoboCleaners

Tickets can be purchased at the Convention Center or online. There is an extra charge of $1 per ticket for online purchases. Buy your tickets today! Last year's show sold out!

From: Mai Itakura
To: Hank Ellmers
Sent: Wednesday, January 19, 20__ 11:12 P.M.
Subject: Schedule a time to go to the show

Hank,
The Home Electronics Show begins tomorrow and lasts through the weekend. Would you like to go with me? Your daughter Emma might enjoy it, too. It would cost just $25 for the three of us.

We can go tomorrow or later in the week if you prefer. There are some special events that you might enjoy, too. That company that you just bought stock in is giving a presentation on January 22. The company's president is speaking. You will probably want to see the security demonstration, too, since you're a police officer.

E-mail or call me today if you're interested. I'll be near the Convention Center tomorrow, so I can pick up the tickets without paying the extra charge. By the way, there is also an extra charge for the special events. You pay it at the time of each event, so you can decide about that later.
Mai

【第 196–200 題】電子郵件（兩封）
From: Ping Lai
To: Gertrude Gerlak
Subject: Retirement party

Hi Gertrude,
Don't forget that Samir's party is tomorrow night at the Lotus Chinese restaurant at 7:00. I'm giving Rae a ride. Let me know today if you want to ride with us. We plan to leave here at 6:15 so we can get to the restaurant on time to put up some decorations before everyone else arrives. I hope you don't mind helping with that. In fact, we would really appreciate your help since you have such an artistic eye. Rae has a card for Samir already, and she is collecting money for a gift. Let her know if you have any ideas for the gift. Thanks.
Ping

From: Gertrude Gerlak
To: Ping Lai
Subject: Re: Retirement party

Hi Ping,
Yes, I need a ride. Thanks for the offer. I went to the Lotus restaurant last month for my birthday. It's a great place. I don't mind leaving here early, and I'm happy to help with the decorations. Alex needs a ride, too, if you have enough room in your car for all of us. Do you need me to buy any decorations? Why don't we leave thirty minutes earlier than you said? That way we're sure to have enough time to do some really nice decorating. I'll be in a meeting tomorrow afternoon, but it should be over well before we have to leave. I think a digital camera would be a great gift. Tell Rae I'll pick one up tomorrow during my lunch hour. I know where I can get a great price on one. She can give me the money later.
Gertrude$r$, $r$hard$r$, 34
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What was the world population in 1950?$r$, $r$["Half a billion", "2 billion", "2.5 billion", "5 billion"]$r$::jsonb, $r$2.5 billion$r$, $r$圖表顯示 1950 年人口為 25 億。Half a billion 與 2.5 billion 易混淆，2 billion 是 1925 年的人口，5 billion 與 2.5 billion 易混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$In what year did the population reach 4 billion?$r$, $r$["1900", "1925", "1950", "1975"]$r$::jsonb, $r$1975$r$, $r$圖表顯示 1975 年人口達到 40 億。1900 年為 10 億，1925 年為 20 億，1950 年為 25 億。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$When was the population under 2 billion?$r$, $r$["In 1900", "In 1925", "In 1950", "In 1975"]$r$::jsonb, $r$In 1900$r$, $r$1900 年人口為 10 億，不到 20 億。1925 年以後人口皆為 20 億以上。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is this article about?$r$, $r$["Reading newspapers", "Hiring employees", "Protecting the organization", "Going to high school"]$r$::jsonb, $r$Hiring employees$r$, $r$文章講的是招聘員工。Reading newspapers 易與在報紙刊登徵才廣告混淆，Protecting the organization 未提及，Going to high school 易與高中是新員工來源混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$What is an example of a common outside source?$r$, $r$["High schools", "Resources within the organization", "Spies", "Temporary employees"]$r$::jsonb, $r$High schools$r$, $r$高中被列為常見的外部新員工來源。Resources within the organization 是內部來源，Spies 易與 high school 發音相近混淆，Temporary employees 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$According to the passage, what do firms use to help locate applicants?$r$, $r$["Yellow pages", "Subway ads", "Newspaper ads", "Word of mouth"]$r$::jsonb, $r$Newspaper ads$r$, $r$文章提到公司也用報紙協助尋找求職者。Yellow pages、Subway ads、Word of mouth 皆未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Where is AeroSys based?$r$, $r$["In London", "In New York", "In Berlin", "In Tokyo"]$r$::jsonb, $r$In Berlin$r$, $r$公告說 AeroSys 是柏林的公司。London、New York、Tokyo 都是大城市但未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$According to the passage, what will be provided by the agreement?$r$, $r$["Aircraft", "A satellite system", "On-ground systems", "Air traffic services"]$r$::jsonb, $r$A satellite system$r$, $r$AeroSys 已簽約提供衛星系統。Aircraft 與 On-ground systems 是將互相通訊的對象，Air traffic services 將使用這些通訊。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Which of the following is NOT a part of this agreement?$r$, $r$["A satellite system", "Communication between aircraft", "A system of voice and data communication", "Ticketing service"]$r$::jsonb, $r$Ticketing service$r$, $r$售票服務未提及。其餘三項皆有提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Which of the following is NOT part of the program?$r$, $r$["Software programs", "A printer", "A personal computer", "Textbooks"]$r$::jsonb, $r$Textbooks$r$, $r$教科書未被列為計畫的一部分。軟體、印表機與個人電腦都有提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$When can students use the computers?$r$, $r$["Only during school time", "On weekends only", "At lunch break", "Anytime they wish"]$r$::jsonb, $r$Anytime they wish$r$, $r$學生可以隨時使用電腦。Only during school time、On weekends only、At lunch break 都與 whenever they like 矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$What are families of the students encouraged to do?$r$, $r$["Become involved", "Be actors", "Drive away", "Donate computers"]$r$::jsonb, $r$Become involved$r$, $r$學生的家庭被鼓勵參與其中。Be actors 混淆了 actors 與片語 get into the act（參與），Drive away 混淆了 away 與 play 的相似發音，Donate computers 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$The word "siblings" in paragraph 3, line 3, is closest in meaning to$r$, $r$["classmates", "brothers and sisters", "teachers", "friends and neighbors"]$r$::jsonb, $r$brothers and sisters$r$, $r$本段談的是讓家庭參與，siblings 是家庭成員。classmates、teachers、friends and neighbors 雖然對學生重要，但不是家庭成員。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$What is the main topic of the article?$r$, $r$["Marketing", "Communication", "Actions", "Businesses"]$r$::jsonb, $r$Communication$r$, $r$文章講的是各種溝通方式。Marketing 與 communication 有關聯，Actions 只是其中一種溝通方式，Businesses 雖有提及但不是主題。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$According to the article, which of the following is used the most?$r$, $r$["Words", "Posters", "Charts", "Telephones"]$r$::jsonb, $r$Words$r$, $r$文字是最常用的溝通形式。Posters、Charts、Telephones 的使用頻率都不及文字。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$The word "medium" in paragraph 4, line 3, is closest in meaning to$r$, $r$["size", "method", "situation", "movement"]$r$::jsonb, $r$method$r$, $r$本段把行動描述為一種溝通方法。size、situation、movement 都不符合上下文。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$Which of the following is NOT given as an example of actions?$r$, $r$["Silence", "A wink", "Television", "A handshake"]$r$::jsonb, $r$Television$r$, $r$電視不是行動的例子。沉默、眨眼與握手都有提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$Who would most likely read this announcement?$r$, $r$["Lawyers", "Health-care professionals", "Word processors", "Teachers"]$r$::jsonb, $r$Health-care professionals$r$, $r$醫療專業人員最可能閱讀這則關於老年人醫療照護的公告。Lawyers 不太可能，Word processors 混淆了文書處理與電腦化產品，Teachers 也不太可能。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$Which of the following could be one of the products?$r$, $r$["Dishwashers", "Calculators", "Blood-pressure monitors", "All-weather gloves"]$r$::jsonb, $r$Blood-pressure monitors$r$, $r$血壓監測器可能是用來監測健康的電腦化產品。Dishwashers 與 Calculators 與醫療照護無關，All-weather gloves 不是電腦化產品。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$According to the passage, why was the plant shut down?$r$, $r$["There was too much trash.", "It was unhealthy.", "It was unable to convert waste into energy.", "It could not be regulated."]$r$::jsonb, $r$It was unhealthy.$r$, $r$工廠被關閉是因為造成不健康的水銀含量。There was too much trash 混淆了太多垃圾與全國最大的垃圾焚化爐，把廢物轉化為能源正是工廠的用途，It could not be regulated 與環保官員下令關閉相矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$What was the function of the plant?$r$, $r$["To collect waste", "To monitor air quality", "To supply Detroit with mercury", "To turn trash into energy"]$r$::jsonb, $r$To turn trash into energy$r$, $r$工廠的功能是把垃圾轉化為能源。收集垃圾是工廠做的事但不是主要功能，監測空氣品質是環保官員的功能，供應水銀是轉化過程的意外結果。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$What was the problem at the Stummering Corporation?$r$, $r$["Management", "Absenteeism", "Low pay", "Unprofessional atmosphere"]$r$::jsonb, $r$Absenteeism$r$, $r$Stummering 公司有缺勤問題。Management 是決定採取行動的人，Low pay 混淆了低薪與現金獎勵，Unprofessional atmosphere 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$How many times was the average employee late?$r$, $r$["Three times a week", "Fifteen times a week", "Three times between January and June", "Fifteen times between January and June"]$r$::jsonb, $r$Three times a week$r$, $r$平均員工每週遲到三次。Fifteen times a week 混淆了每週十五次與遲到十五分鐘，後兩個選項混淆了一月至六月間與每週三次。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$What did employees who were on time receive?$r$, $r$["A vacation", "A cash award", "A promotion", "A new watch"]$r$::jsonb, $r$A cash award$r$, $r$準時的員工可獲得現金獎勵。A vacation 雖有提及但不是獎勵，A promotion 與 A new watch 雖可能是獎勵但未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$The word "replicated" in paragraph 2, line 10, is closest in meaning to$r$, $r$["copied", "enjoyed", "studied", "announced"]$r$::jsonb, $r$copied$r$, $r$replicated 意為「複製」；其他公司可以複製 Stummering 成功的計畫。enjoyed、studied、announced 雖可放入句子，但意思不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$What is the main purpose of the letter?$r$, $r$["To ask for a job", "To reject someone who wanted a job", "To ask for references", "To learn about the Walters Corporation"]$r$::jsonb, $r$To reject someone who wanted a job$r$, $r$這封信是寫來拒絕求職者。To ask for a job 是 Porter 來信的目的，To ask for references 是公司錄取求職者前常問的事，To learn about the Walters Corporation 混淆了了解公司與感謝對公司的興趣。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$What did Mr. Porter include with his letter?$r$, $r$["His résumé", "A report on the Walters Corporation", "A gift for Mr. Simons", "A job announcement"]$r$::jsonb, $r$His résumé$r$, $r$Porter 隨求職信附上履歷。A report on the Walters Corporation 與 A gift for Mr. Simons 未提及，A job announcement 是 Porter 來信的回應對象。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$What is Mr. Porter's profession?$r$, $r$["Director of Human Resources", "Detective", "Accountant", "Administrative Assistant"]$r$::jsonb, $r$Accountant$r$, $r$Porter 是會計師。Director of Human Resources 是 Simons 的職位，Detective 混淆了偵探與 inquiry，Administrative Assistant 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Who is ordering office supplies?$r$, $r$["Lev", "Marina", "Konstantin", "Alonya"]$r$::jsonb, $r$Marina$r$, $r$Marina 是留下第一則留言的來電者，留言中包含訂單。Lev 是接聽留言的人，Konstantin 是接聽第二則留言的人，Alonya 是留下第二則留言的來電者。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$What kind of filing cabinet does the caller want?$r$, $r$["Standard", "Personal-sized", "Wooden", "Metal"]$r$::jsonb, $r$Metal$r$, $r$留言說來電者要一個高大的金屬檔案櫃。Standard 描述的是電話，Personal-sized 描述的是其中一台影印機，Wooden 描述的是書桌與椅子。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$Where are the ink cartridges now?$r$, $r$["Moscow", "Almaty", "Berlin", "Paris"]$r$::jsonb, $r$Moscow$r$, $r$大多數訂購的物品現在都在莫斯科，只有大型影印機與桌子不在。Almaty 是桌子的來源地，Berlin 與 Paris 是 Alonya 本週將前往的地方。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$When will the table arrive?$r$, $r$["In one day", "In two days", "In seven days", "In eight days"]$r$::jsonb, $r$In eight days$r$, $r$桌子將在截止日期後一天送達，根據第一則留言，截止日期是七天後。In one day 混淆了截止日期後一天，In two days 未提及，In seven days 是截止日期本身。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$What will Alonya do tomorrow?$r$, $r$["Call Marina", "Ship the order", "Leave on a trip", "Buy a table"]$r$::jsonb, $r$Leave on a trip$r$, $r$Alonya 明天將前往柏林。Call Marina 是她今天做的事，何時寄送訂單與購買桌子未說明。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$How many investors participated in the survey?$r$, $r$["800", "850", "965", "1,000"]$r$::jsonb, $r$1,000$r$, $r$電子郵件說訪問了 1,000 位投資者。800 是去年共同基金投資者人數，850 是今年共同基金投資者人數，965 是今年國際股票投資者人數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$How many survey participants invested in gold this year?$r$, $r$["600", "625", "900", "875"]$r$::jsonb, $r$625$r$, $r$表格顯示今年投資黃金者為 625 人。600 是去年人數，900 是去年國際股票投資者人數，875 是今年 IRA 900 投資者人數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$Why are three categories on the table missing numbers from last year?$r$, $r$["Nobody invested in those areas last year.", "People lost all their money in those investments.", "Real estate was not divided into two categories last year.", "The survey did not ask about real estate investments."]$r$::jsonb, $r$Real estate was not divided into two categories last year.$r$, $r$電子郵件說明今年把一個主要類別分為 buildings 與 property 兩部分，去年並未如此劃分。其餘選項看似合理但不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$Which types of investment does Mr. Grimaldi want to advertise?$r$, $r$["Bonds, cash, and savings", "Gold, Roth IRAs, and mutual ______ funds", "Annuities, domestic stocks, and real estate", "Roth IRAs, real estate, and international stocks"]$r$::jsonb, $r$Roth IRAs, real estate, and international stocks$r$, $r$Grimaldi 想宣傳預計會上升的投資。其餘選項包含會下跌或持平的投資。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$Which types of investments does Mr. Grimaldi want to discuss with Ms. Young?$r$, $r$["Gold, IRA 900's, and real estate", "International and domestic stocks", "Cash, savings, and bonds", "Mutual funds, Roth IRAs, and annuities"]$r$::jsonb, $r$Gold, IRA 900's, and real estate$r$, $r$Grimaldi 想討論預計會下跌的投資。其餘選項包含會上升或持平的投資。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$What will robots demonstrate at the convention?$r$, $r$["Playing stereos", "Watching TV", "Doing housework", "Operating security systems"]$r$::jsonb, $r$Doing housework$r$, $r$機器人將展示做家事，如清潔地板、洗碗與倒垃圾。其餘選項混淆了會在展覽中展示的電子設備。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$When can convention visitors see a movie?$r$, $r$["January 20", "January 21", "January 22", "January 23"]$r$::jsonb, $r$January 21$r$, $r$電影定於 1 月 21 日放映。1 月 20 日是展覽第一天，1 月 22 日與 1 月 23 日是其他特別活動的日期。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$How old is Emma?$r$, $r$["Younger than five", "Between five and twelve", "Older than twelve", "Eighteen"]$r$::jsonb, $r$Between five and twelve$r$, $r$Mai 說三人的票共 25 美元，也就是兩位成人（Mai 與 Hank）與一位 5 至 12 歲的兒童（Emma）。五歲以下兒童不得入場，超過十二歲者的票價與成人相同。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$In what company does Hank own stock?$r$, $r$["Automation, Inc.", "Home Security Systems", "JET Company", "RoboCleaners"]$r$::jsonb, $r$Automation, Inc.$r$, $r$Mai 說 Hank 持股的公司總裁將發表演說，根據廣告，該公司是 Automation, Inc.。其餘選項是特別活動行程表上提到的其他項目。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$How much extra will Hank pay to see the security demonstration?$r$, $r$["$1.00", "$3.00", "$5.00", "$10.00"]$r$::jsonb, $r$$3.00$r$, $r$保全展示是特別活動，特別活動費用為 3 美元。$1.00 是線上訂票附加費，$5.00 是兒童票價，$10.00 是成人票價。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$Why are Ping and Gertrude going to a restaurant tomorrow?$r$, $r$["For a birthday party", "For a work meeting", "For a retirement party", "For a monthly get-together"]$r$::jsonb, $r$For a retirement party$r$, $r$Ping 的電子郵件主旨是 retirement party。For a birthday party 是 Gertrude 上個月去餐廳的原因，For a work meeting 混淆了 Gertrude 明天下午的會議，For a monthly get-together 混淆了上個月 Gertrude 去餐廳的時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$How many people want to ride with Ping?$r$, $r$["One", "Two", "Three", "Four"]$r$::jsonb, $r$Three$r$, $r$Gertrude、Rae 與 Alex 都想搭 Ping 的車。One、Two、Four 都與正確答案矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$What time does Gertrude want to leave for the party?$r$, $r$["5:45", "6:15", "6:30", "7:00"]$r$::jsonb, $r$5:45$r$, $r$Ping 想在 6:15 出發，Gertrude 想提早三十分鐘。6:15 是 Ping 想出發的時間，6:30 是比派對開始時間提早半小時，7:00 是派對開始時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$Who will receive a digital camera?$r$, $r$["Rae", "Ping", "Alex", "Samir"]$r$::jsonb, $r$Samir$r$, $r$相機是給 Samir 的退休禮物。Rae、Ping、Alex 是電子郵件中提到的其他人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$Why will Rae give money to Gertrude?$r$, $r$["To pay for dinner", "To pay for the gift", "To pay for decorations", "To pay for a ride"]$r$::jsonb, $r$To pay for the gift$r$, $r$Gertrude 將購買禮物，Rae 會把她收集到的錢交給她支付禮物費用。其餘選項是她們將做的其他事，但 Rae 不會為此付錢給 Gertrude。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 34
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
-- Test 5 Part 5 單句填空 (sort_order 35)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 5 — Part 5 單句填空$r$, $r$Part 5 單句填空：每題有一個空格，從四個選項中選出最適合填入空格的字詞。第 101–140 題。$r$, $r$hard$r$, 35
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$Salary increases will not be higher than the cost of ______.$r$, $r$["life", "live", "living", "lived"]$r$::jsonb, $r$living$r$, $r$「cost of living」是固定片語，指生活費用；(A) life 是名詞但不構成此片語，(B) live 是動詞，(D) lived 是過去分詞，均不合文法與慣用語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Feel free to ______ the engineer for more assistance.$r$, $r$["call on", "call to", "call forward", "call at"]$r$::jsonb, $r$call on$r$, $r$「call on」意為拜訪、請求協助，符合請工程師幫忙的語境；(B) call to 意為大聲呼喊以引起注意，(C)(D) 並非正確的雙字動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Mr. Goa ______ the proposal before he looked at the guidelines.$r$, $r$["writes", "had written", "has written", "will write"]$r$::jsonb, $r$had written$r$, $r$提案撰寫發生在「看指南」之前，較早的過去動作用過去完成式 had written；(A) 現在式、(C) 現在完成式、(D) 未來式皆不合時序。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$If the project is a success, the office ______ more help.$r$, $r$["would hire", "hired", "can hire", "could have hired"]$r$::jsonb, $r$can hire$r$, $r$真實條件句現在式條件子句，主要子句可用 can hire 表示可能；(A) would hire 是假設語氣，(B) hired 是過去式，(D) could have hired 表過去未實現。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$The office manager wants the computers ______ by tomorrow.$r$, $r$["will be installed", "installing", "install", "installed"]$r$::jsonb, $r$installed$r$, $r$電腦由別人安裝，須用過去分詞 installed 表被動；(A) will be installed 是未來被動，(B) installing 是現在分詞，(C) install 是原形，均不合句意。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Suggestions were requested; ______, none were offered.$r$, $r$["in spite of", "therefore", "however", "for this purpose"]$r$::jsonb, $r$however$r$, $r$前後句為意外結果，用 however 表示轉折；(A) in spite of 雖表意外，但後面不能直接接主詞加動詞，(B) therefore 表結果，(D) for this purpose 表目的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$______ the workers put in a lot of effort, profits were not high.$r$, $r$["Whatever", "Why", "Even though", "However"]$r$::jsonb, $r$Even though$r$, $r$Even though 引導讓步子句，表示「雖然工人努力，利潤卻不高」；(A) Whatever 意為任何，(B) Why 是疑問詞，(D) However 須置於結果子句開頭，不能引導此子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$Ms. Ravi has already conducted market research ______ two new products.$r$, $r$["around", "from", "on", "near"]$r$::jsonb, $r$on$r$, $r$conduct research on 是固定搭配，介系詞用 on；(A) around 意為大約、圍繞，(B) from 表來源，(D) near 意為接近，均不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Transactions ______.$r$, $r$["have weekly been documented", "have been documented weekly", "weekly have been documented", "have been weekly documented"]$r$::jsonb, $r$have been documented weekly$r$, $r$明確頻率副詞 weekly 應置於句尾，語序為 have been documented weekly；(A)(C)(D) 的副詞位置皆不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Clients are invited to write ______ call for additional information.$r$, $r$["but", "or", "not", "either"]$r$::jsonb, $r$or$r$, $r$write or call 表兩者擇一，用 or；(A) but 表對比，(C) not 不是連接詞，(D) either 須與 or 配對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$An answering machine takes messages ______ Sundays.$r$, $r$["from", "at", "in", "on"]$r$::jsonb, $r$on$r$, $r$星期幾用介系詞 on；(A) from 表來源，(B) at 用於時刻，(C) in 用於月份、年份等，均不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$The solution cannot be determined ______ the problem is identified.$r$, $r$["if", "when", "until", "which"]$r$::jsonb, $r$until$r$, $r$until 表示「直到問題被確認後才能決定」，符合句意；(A) if 表條件，(B) when 表時間關係但邏輯不合，(D) which 是關係代名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$The director had her assistant ______ the memo.$r$, $r$["signing", "signed", "will sign", "sign"]$r$::jsonb, $r$sign$r$, $r$助理是簽署備忘錄的人，用原形動詞 sign；(A) signing 是現在分詞，(B) signed 是過去分詞，(C) will sign 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$If you ______ a touch-tone phone, you won't need an operator.$r$, $r$["had", "are having", "have", "will have"]$r$::jsonb, $r$have$r$, $r$真實條件句現在式，if 子句用現在式 have；(A) had 是過去式，(B) are having 是現在進行式，(D) will have 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$Our company ______ Metro Messenger Service since 1998.$r$, $r$["use", "used", "had used", "has been using"]$r$::jsonb, $r$has been using$r$, $r$自 1998 年持續至今的動作，用現在完成進行式 has been using；(A) use 是現在式，(B) used 是過去式，(C) had used 是過去完成式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$The new employees will ______ during training sessions.$r$, $r$["catch out", "catch on", "catch in", "catch down"]$r$::jsonb, $r$catch on$r$, $r$catch on 意為熟悉、學會，符合新員工在訓練中熟悉工作；(A)(C)(D) 皆非正確的雙字動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$The ______ result will be announced next week.$r$, $r$["finalized", "finally", "finalist", "final"]$r$::jsonb, $r$final$r$, $r$修飾名詞 result 須用形容詞 final；(A) finalized 是動詞，(B) finally 是副詞，(C) finalist 是指人的名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$The financing deal is expected to ______ in a matter of weeks.$r$, $r$["go up", "go out", "go through", "go beyond"]$r$::jsonb, $r$go through$r$, $r$go through 意為完成交易；(A) go up 意為上升，(B) go out 意為離開，(D) go beyond 意為超出。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$The supervisor wants the inventory ______ by next Thursday.$r$, $r$["will be finished", "finish", "finished", "finishing"]$r$::jsonb, $r$finished$r$, $r$庫存由別人盤點完成，用過去分詞 finished 表被動；(A) will be finished 是未來被動，(B) finish 是原形，(D) finishing 是現在分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$I would ask for a special meeting if I ______ her.$r$, $r$["was", "were", "am", "would be"]$r$::jsonb, $r$were$r$, $r$假設語氣 if 子句中 be 動詞用 were；(A) was、(C) am、(D) would be 皆不用於此類 if 子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$The company appreciates not only the president's ambition ______ his ideas.$r$, $r$["or", "but also", "with", "and if"]$r$::jsonb, $r$but also$r$, $r$not only ... but also 是成對連接詞；(A) or、(C) with、(D) and if 皆不能與 not only 配對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$A new collection of programs ______ in the conference room.$r$, $r$["are presenting", "are presented", "present", "is being presented"]$r$::jsonb, $r$is being presented$r$, $r$進行中的被動動作用現在進行被動式 is being presented；(A) are presenting 是主動，(B) are presented 是現在被動，(C) present 是原形。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$The supplier said the department ______ more stock in the future.$r$, $r$["has been ordered", "order", "should order", "ordered"]$r$::jsonb, $r$should order$r$, $r$供應商建議未來多訂貨，用 should order 表建議；(A)(D) 是完成式與過去式，與 in the future 不合，(B) order 是原形。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$Some managers wouldn't let the assistants ______ early yesterday.$r$, $r$["leave", "leaves", "leaving", "left"]$r$::jsonb, $r$leave$r$, $r$助理是提早離開的人，用原形 leave；(B) leaves 是第三人稱單數，(C) leaving 是現在分詞，(D) left 是過去式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$Sales performance has been poor; ______, the store will close soon.$r$, $r$["nevertheless", "therefore", "on the whole", "but"]$r$::jsonb, $r$therefore$r$, $r$業績差導致關店，是因果關係，用 therefore；(A) nevertheless 表轉折，(C) on the whole 表總結，(D) but 表對比。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$Ms. Jacobs is one ______ our best agents.$r$, $r$["from", "by", "of", "than"]$r$::jsonb, $r$of$r$, $r$one of ... 用介系詞 of 表示「其中之一」；(A) from 表來源，(B) by 表方式，(D) than 用於比較。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$Please refer to your personal ______ number.$r$, $r$["identify", "identities", "identification", "identified"]$r$::jsonb, $r$identification$r$, $r$identification number 是固定商業用語，指識別號碼；(A) identify 是動詞，(B) identities 是複數名詞，(D) identified 是過去分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$______ you transfer your account, sign on the dotted line.$r$, $r$["While", "Because", "During", "Before"]$r$::jsonb, $r$Before$r$, $r$轉帳前須先簽名，時間先後關係用 Before；(A) While 表同時，(B) Because 表原因，(C) During 後面不能直接接主詞加動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$No one has turned on the air conditioner ______.$r$, $r$["yet", "never", "already", "soon"]$r$::jsonb, $r$yet$r$, $r$完成句用 yet 置於句尾，表示「至今尚未」；(B) never 是不定頻率副詞，(C) already 用於已完成的動作，(D) soon 表未來。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$Akinori remained calm ______ his anticipation.$r$, $r$["while", "in spite of", "with", "as"]$r$::jsonb, $r$in spite of$r$, $r$in spite of 表「儘管有所期待仍保持冷靜」，符合句意；(A) while 須接子句，(C)(D) 皆為介系詞但語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$All bank branches are open ______ 8:30 A.M. to 4:00 P.M.$r$, $r$["in", "at", "from", "by"]$r$::jsonb, $r$from$r$, $r$from ... to 表示時間範圍的起訖；(A)(B) 表地點，(D) by 表方式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$We need more details, ______, who, when, what, and where.$r$, $r$["for example", "moreover", "however", "accordingly"]$r$::jsonb, $r$for example$r$, $r$for example 引出 who、when 等具體例子；(B) moreover 表補充，(C) however 表轉折，(D) accordingly 表結果。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$My boss gets her messages ______ by a computer.$r$, $r$["take", "takes", "taken", "taking"]$r$::jsonb, $r$taken$r$, $r$by a computer 表被動語態，須用過去分詞 taken；(A) take 是原形，(B) takes 是現在式，(D) taking 是現在分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$If the company ______ in debt, the accountant would be the first to know.$r$, $r$["were", "are", "would be", "will be"]$r$::jsonb, $r$were$r$, $r$假設語氣 if 子句用 were；(B) are 是現在式，(C) would be、(D) will be 不用於此類 if 子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$Who ______ how many offices we have contacted for the survey?$r$, $r$["knows", "know", "is knowing", "are knowing"]$r$::jsonb, $r$knows$r$, $r$Who 作主詞，動詞用第三人稱單數 knows；(B) know 不與 who 單數主詞一致，(C)(D) 進行式極少用於 know 這類狀態動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$There is a rumor that the London office is trying to ______ the Edinburgh office.$r$, $r$["take out", "take away", "take over", "take off"]$r$::jsonb, $r$take over$r$, $r$take over 意為接管、控制，符合倫敦辦公室接管愛丁堡辦公室的傳聞；(A) take out 意為取出，(B) take away 意為帶走，(D) take off 意為起飛、離開。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$Before the meeting, a ______ was held to verify information.$r$, $r$["brief", "briefing", "briefly", "briefed"]$r$::jsonb, $r$briefing$r$, $r$briefing 是名詞，意為簡報會；(A) brief 是形容詞，(C) briefly 是副詞，(D) briefed 是過去式動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$It is not ______ to argue about small details.$r$, $r$["advise", "advice", "advisable", "advised"]$r$::jsonb, $r$advisable$r$, $r$It is not ... to argue 須接形容詞 advisable；(A)(D) 是動詞，(B) advice 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$______ these data before publishing them.$r$, $r$["Verification", "Verify", "Verified", "Verifying"]$r$::jsonb, $r$Verify$r$, $r$祈使句須用原形動詞 Verify；(A) Verification 是名詞，(C) Verified 是過去式，(D) Verifying 是現在分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$Either the product ______ the advertisement should be changed.$r$, $r$["or", "and", "but", "nor"]$r$::jsonb, $r$or$r$, $r$Either ... or 是成對連接詞；(B) and、(C) but、(D) nor 皆不能與 either 配對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 35
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
-- Test 5 Part 6 短文填空 (sort_order 36)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 5 — Part 6 短文填空$r$, $r$【第 141–143 題】信件
The Accounting Firm
P.O. Box 90900
Pretoria
0083 South Africa

Alice Michaels
Michaels Enterprises
190 Church Street
Pretoria
0083 South Africa

Dear Mrs. Michaels, November 7, 20__

I received your e-mail last week, stating that you will not require my services for the upcoming tax year. ______ came as a surprise to me, as I have always provided you with timely service. My records show that your company received a large refund from the government last year.

I understand that you, like many small business owners, ______ to use a do-it-yourself tax kit this year. While this method may seem less expensive because it saves money on an accountant's fees, there are hidden costs. It takes a lot of time to gather all the data needed to prepare your own taxes. My firm, on the other hand, already has this information on file, and we know the best ways to save you money on your taxes.

I hope you will think ______ your decision to forego professional accounting services this year. If you do change your mind about this, I would be more than happy to provide you with the same efficient and accurate service that I have in years past.

Sincerely,
Peter Jones

【第 144–146 題】電子郵件
To: Reiko Ono
From: Junko Lee
Re: Transfer

Hi Reiko,

I heard the news this morning about your transfer. I was sad to learn that you will be moving to the Yokohama warehouse. It seems like half of the staff is leaving for one reason or another. I considered ______, too, but my husband would never agree to it.

If you need any help packing or making arrangements in Yokohama, let me know. I have many relatives in Yokohama if you and your husband need anywhere to stay for a short time ______ you are looking for a new home. Of course, those arrangements may already have been made by the company.

I will miss our conversations in the staff room. You always tell the best stories about your family members, and I feel like I know them personally. I'm sure you will be busy this month, but I'd love to get together for lunch or dinner before you go if you can spare the ______. Tuesdays or Thursdays are the best days for me. If you can't make lunch or dinner, I hope we can at least make one last date for coffee.

Talk to you soon,
Junko

【第 147–149 題】報紙文章
Korea Daily
International Edition

Maple Home and Life Insurance to Cut 1,500 jobs

The oldest insurance agency in Busan is planning to eliminate at least 1,500 jobs by the end of the year. The mass layoff has already ______, with the first 400 people receiving their termination slips last Friday. Maple Home and Life is one of five financial services companies in Korea that has decided to downsize this year. "______ labor costs is the only way we can avoid bankruptcy," said the company's vice-president.

Financial analyst Yoon Kwang-ung says that an unexpected amount of insurance claims due ______ a season of forest fires, occurring in a weakening economy, has caused the mass layoff. But employees are not satisfied with these and other excuses they are hearing in the media. "We want answers. And we won't leave until we get them," said Hwang Woo-suk, who plans to march in a protest outside the insurance office tomorrow.

【第 150–152 題】信件
Challenge Media
40, Rue de Suez
13004 Marseille France

Patrice Lerch
Healthy Cereals, Inc.
9, rue Ronchaux
25000 Besançon France

Dear Ms. Lerch: April 5, 20__

We received your request to ______ with our Marseille newspaper group and are pleased to offer you a full-page spread in three of our papers for the week of April 19. The Marseille Sun is a daily paper with distribution in Marseille and surrounding areas. The Circle and The Marseille Bite are our two local weekly papers. All three of ______ papers cater to middle-class families and business workers.

Challenge Media charges one flat fee for advertising in all three papers. As well as full-page spreads, you can purchase additional 2-inch squares of advertising in our classified section of The Marseille Sun. These options ______ in the price we have quoted you. Please see our website for further information on our classified section (challengemedia.com).

To confirm your order, please call our advertising department at 04.91.88.66. before next Friday.

Thank you for choosing Challenge Media for all of your advertising needs.

Sincerely,
Annie Chateau, Managing Director$r$, $r$hard$r$, 36
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$______ came as a surprise to me, as I have always provided you with timely service.$r$, $r$["Theirs", "These", "Those", "This"]$r$::jsonb, $r$This$r$, $r$This 作代名詞，指 Mrs. Michaels 不再需要服務的「這個決定」；(A) Theirs 是所有格代名詞，無可指的名詞，(B)(C) 是複數代名詞，但此處只需單數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$I understand that you, like many small business owners, ______ to use a do-it-yourself tax kit this year.$r$, $r$["have decide", "have decision", "have decided", "have been decided"]$r$::jsonb, $r$have decided$r$, $r$現在完成式 have decided 表示過去開始、至今仍成立的決定；(A)(B)(D) 皆非正確的動詞形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$I hope you will think ______ your decision to forego professional accounting services this year.$r$, $r$["up", "of", "over", "after"]$r$::jsonb, $r$over$r$, $r$think over 是雙字動詞，意為重新考慮；(A) think up 意為想出新主意，(B) think of 意為想起，(D) think after 無此用法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$I considered ______, too, but my husband would never agree to it.$r$, $r$["transfer", "to transfer", "transferring", "will transfer"]$r$::jsonb, $r$transferring$r$, $r$consider 後接動名詞 transferring；(A) transfer 是原形，(B) to transfer 是不定詞，(D) will transfer 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$I have many relatives in Yokohama if you and your husband need anywhere to stay for a short time ______ you are looking for a new home.$r$, $r$["while", "after", "during", "before"]$r$::jsonb, $r$while$r$, $r$while 引導時間子句，表示「在你們找新家的同時」；(B)(D) 引導的動作發生在不同時間，(C) During 意為同時但不能引導子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$I'd love to get together for lunch or dinner before you go if you can spare the ______.$r$, $r$["food", "place", "guests", "time"]$r$::jsonb, $r$time$r$, $r$spare the time 意為抽出時間；(A) food、(B) place、(C) guests 皆可與聚餐有關，但不符合 spare 的搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$The mass layoff has already ______, with the first 400 people receiving their termination slips last Friday.$r$, $r$["begin", "began", "begun", "beginning"]$r$::jsonb, $r$begun$r$, $r$has already 後接過去分詞 begun 完成現在完成式；(A) begin 是原形，(B) began 是過去式，(D) beginning 是現在分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$"______ labor costs is the only way we can avoid bankruptcy," said the company's vice-president.$r$, $r$["Creating", "Building", "Operating", "Cutting"]$r$::jsonb, $r$Cutting$r$, $r$句意是公司須削減成本以免破產，故選 Cutting；(A) Creating 與 (B) Building 會使句意相反，(C) Operating 易與 operating costs 混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$Financial analyst Yoon Kwang-ung says that an unexpected amount of insurance claims due ______ a season of forest fires, occurring in a weakening economy, has caused the mass layoff.$r$, $r$["to", "from", "at", "in"]$r$::jsonb, $r$to$r$, $r$due to 意為因為；(B) from、(C) at、(D) in 皆不符合語境。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$We received your request to ______ with our Marseille newspaper group and are pleased to offer you a full-page spread in three of our papers for the week of April 19.$r$, $r$["write", "advertise", "photograph", "invest"]$r$::jsonb, $r$advertise$r$, $r$信件主旨是說明如何在報紙上刊登廣告，故選 advertise；(A)(C)(D) 皆與報紙工作有關，但與信件主題無關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$All three of ______ papers cater to middle-class families and business workers.$r$, $r$["these", "theirs", "its", "ours"]$r$::jsonb, $r$these$r$, $r$These 是修飾 papers 的指示形容詞；(B)(C)(D) 是所有格代名詞，不能作修飾語。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$These options ______ in the price we have quoted you.$r$, $r$["don't include", "can't include", "aren't included", "haven't included"]$r$::jsonb, $r$aren't included$r$, $r$主詞 options 接受動作，須用被動語態 aren't included；(A)(B)(D) 皆為主動語態。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 36
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
-- Test 5 Part 7 閱讀理解 (sort_order 37)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 5 — Part 7 閱讀理解$r$, $r$【第 153–156 題】備忘錄
Memorandum

To: Juan Gomez
From: Maria Johnson, Building Engineer
Date: 17 Jan. 20__
Re: Thermostat located in your office

It has come to our attention that the thermostat located in your office is frequently being turned off. Please be aware that although this thermostat is located in your office, it actually controls the temperature on the entire second floor. When it is turned off, it affects not only your office, but all the surrounding offices as well. We ask that you not touch the thermostat. The other second-floor tenants are complaining about the lack of heat in their offices.

If you wish to adjust the temperature in your office at any time, please speak with me or with one of my assistants. We would be happy to help you create an environment that is comfortable for you and your office staff, but please remember that we need to consider the comfort of everyone in the building. Thank you for your cooperation.

【第 157–159 題】廣告
White Shoe Kleen-Kit

White shoes are a handsome addition to any summer wardrobe, but they have always been difficult to keep clean... until now. Wright and Perry, the same company that has been providing you with top quality shoe finishes and other fine shoe care products for years, has developed a solution to the problem of cleaning white shoes. Thorough research and careful testing of trial products have resulted in Kleen-Kit, the fantastic new two-step, two-minute product that will keep YOUR white shoes sparkling white. Our special formula not only cleans your shoes to their whitest, it also protects them from dirt and water and preserves the leather, giving your shoes longer life.

If you own a pair of white shoes, or plan to enjoy that extra sparkle that they can add to your wardrobe, this kit is a must. It solves the problem you have always had... of keeping white shoes white. And, at a price you can afford.

Kleen-Kit sells for only $7 each, or $5 with each shoe order. Kleen-Kit is available at most shoe retail outlets and anywhere shoe-care products are sold.

Not convinced? Ask your local shoe dealer for a free trial sample or request one from our website. Your shoes will be sparkling white in no time!

【第 160–162 題】電子郵件
From: Ms. J. Gibbons
To: All employees
Date: July 17, 20__
Subject: Required hours

All employees are reminded that the Smithon Company observes a 35-hour workweek, normally from 9:00 A.M. to 5:00 P.M., Monday through Friday, with a one-hour lunch period. In addition, after careful consideration and planning, the Smithon Company has recently implemented a flex-time policy. This means that individual employees, with good reason, may establish different work schedules with their supervisor's approval. The employee must explain the reasons for requesting flex-time as well as demonstrate that a variation of work hours will not be detrimental in any way to the work of the other people on that employee's team. Whatever changes may be made to an individual's schedule, 35 hours per week is still expected of all full-time employees.

Flex-time does not mean that an employee can work any hours he or she chooses at any time. In order to make schedule changes under the flex-time policy, an approval form must be submitted to your supervisor two weeks in advance of the proposed schedule change date. The form must be signed and filed by your supervisor before you can start following a new schedule. Forms are available from the Human Resources Office. Employees who adjust their schedule without completing a form and getting formal supervisor approval are subject to loss of pay, even if they work a full 35 hours in a week.

【第 163–167 題】備忘錄
MEMORANDUM

To: All employees
From: George Hendriks, Chief of Security
Date: May 30, 20__
Re: Office Visitors

Employees are reminded that a number of our contracts with clients are of a confidential nature. In order to ensure the maintenance of this confidentiality, visitors will not be allowed within the office area unless they are accompanied by a member of the staff.

Please let your visitors know that they will be asked to sign in at the reception desk when they enter the building. The receptionist will call your office to admit them and give them a visitor's pass. You must come to the reception area and escort your visitors to your office. Unescorted visitors will be asked by security to leave the building.

Thank you for your cooperation with this matter.

【第 168–171 題】文章
Business travelers find that some jobs take them away from home for longer than a few days at a time. Those who find themselves at a new job site for weeks or even months often find it more comfortable and economical to stay at an apartment-hotel rather than a traditional style hotel. The comfort and convenience of these short-term residences are making them more and more popular among frequent business travelers. They provide advantages that more luxurious traditional hotels do not. Apartment-hotels offer both small and full-size apartments that are available to rent on a weekly or monthly basis. Apartments are fully furnished with everything from sofas and writing desks to dishes and silverware. They also usually include cable TV service and Internet access. Best of all, they are run like hotels, with cleaning and linen services, exercise rooms and restaurants, and a desk clerk to take messages and help tenants with questions about the city. In addition, the prices are much more reasonable than the rates normally charged at a traditional hotel. One of the reasons that many apartment-hotels are economically priced is that they are often not found in a city's downtown area. This is not necessarily a disadvantage, however. They are usually conveniently located near public transportation, so the expense of a rental car is not always necessary. In short, apartment-hotels offer a convenient alternative to the business traveler, as they are more cost-effective than traditional hotels and more comfortable than hastily furnished apartments. Many business travelers find that apartment-hotels are as comfortable as it is possible to be away from home.

【第 172–174 題】文章
Surveys have found that wages and benefits are not always the major determining factor for employees who are looking to move between jobs. David Bikowski is a case in point. Last year he was laid off from his production job at a factory where he had worked for close to eight years. After several months of searching for a new job, he found employment at another factory in a nearby town. Although he would earn $100 a week less in the new position than he did at his old one, he took the job. He has a family to support and couldn't afford to stay out of work much longer. Just a few months after starting at his new position, he received an offer to return to his old job at his old salary. Bikowski decided to turn the offer down. Why? Because, he says, he finds that his new workplace is much less stressful than the old one. "We've been able to get by on what I've been earning at Strathmore (his new employer), and I know I'll be getting the usual raises as time goes on," he explains. "And it's better for my family in ways that money can't pay for. I'm more relaxed when I get home, I have better quality time with my kids. That's worth more than money to me." Bikowski represents a growing sentiment among the country's workforce. More and more workers are looking for less stressful lives, sociologists say. Work conditions are often given equal weight with wages and benefits when job decisions are made.

【第 175–178 題】信件
GUESS CONSULTING
121 Market St., New York, NY 10012

J. P. Thompson, Esq.
14, Rue du Mont Blanc
1201 Geneva, Switzerland

Dear Mr. Thompson:

I have enclosed a copy of the evaluation that I was hired to prepare for the project "Improving Employee Performance." You will see that the evaluation is divided into three sections, as we agreed upon in our discussion: Employee Relations, Physical Environment, and Training Opportunities. The appendices include all forms and outlines of other methods used to gather information for the evaluation. I have attempted to present everything in as clear a manner as possible. If, however, you have any questions or desire any additional information, please don't hesitate to contact me.

I have enjoyed working with your law firm on this project and look forward to working with you again in the future.

Sincerely,
Amanda Guess
Consultant

【第 179–180 題】廣告
TRAVELLER

A multi-function watch displaying local time simultaneously in all twenty-four world time zones.

Self-winding, water-resistant, in a combination of stainless steel and 18 kt. gold. Five-year international limited warranty. Intelligently priced. Also available in all 18 kt. gold or all stainless steel.

A tradition of excellence in watches, fine jewelry, and unique gift ideas since 1928.

Paris Jewelers
137 Saint Paul Street, Newport, ME 04064
(207) 555-4600

【第 181–185 題】信件與電子郵件
Health Center
29 Adelaide St. E.
Toronto, Ontario
Canada
M5A 1N0

Vanessa Wendel
1907 Street Notre-Dame
Montreal, Quebec
Canada
H3A 5T8

Dear Ms. Wendel: January 2nd, 20__

I understand that you are in charge of the fundraising events for the Heart and Stroke Research Fund of Central Canada. My colleague, Jessica, suggested that I contact you about getting some brochures for our office. We need information on the half marathon that is taking place in Toronto on the weekend of July 1st–3rd.

When I looked at the Heart and Stroke website, I noticed that your name was among the female runners who finished in the top ten last year. Jessica was surprised to hear that in addition to managing the fundraiser, you also participated in the race. You must be in excellent shape! Are you running this year?

I would appreciate your sending some brochures for the center. I'd like to know more about the race myself. I've been thinking about entering, but I'm not sure if I am ready to run a half marathon. I think I should start with a ten-kilometer run. Currently I run about 20 kilometers each week.

Hope to hear from you soon.

Best Wishes,
Kandy Miller, Front Office Manager

To: Kandy Miller
From: Vanessa Wendel
Subject: Marathon Brochures

Hi Kandy,

Thank you for your letter. It was fun participating in the race last year. At first when my co-workers decided to do the run I wasn't interested. However, within a few weeks of their training I noticed how much more energy they had. That's when I decided to join them. It was a good experience, but unfortunately I will not be running in this year's event. I pulled a muscle in my leg when I was golfing this summer. You should give this run a try, though. It took me about 6 months to train for the half marathon. It will probably take you half of that since you have some running experience already.

I sent some brochures to the Health Center today. Thank you for your support of our cause. Last year we raised $400,000 in Toronto, and this year our goal is to double that amount.

Thanks again,
Vanessa

Vanessa Wendel
Fundraising Supervisor

【第 186–190 題】電子郵件與徵才廣告
To: Katherine Smith
From: Althea Jenkins
Subject: Job opening

Hi Kathy,

I saw this ad today and thought you would be interested. You have exactly the work experience they are looking for, and the office is close to your apartment. That new car you were talking about buying wouldn't be necessary. The position is with a reputable company, too. My cousin Don Wade is the chair of the board. It's too bad you can't make it to my brother's wedding. Don will be there, and I could have introduced you.

If you decide to apply, let me know. I can at least send Don an e-mail and give a personal reference to him for you. He is usually in charge of conducting the interviews.

On the other hand, I haven't heard from you in a few weeks, so maybe you have already found some work. If you do apply, don't forget to attach your résumé after you fill in the online application.

Take care,
Althea

You are reviewing JOB BANK item #334885. To apply to this ad and attach an electronic résumé, click here.

Job Opening
Pharmacy Assistant
Part-time

Harrison's Pharmaceutical Company and Store—Auckland

Job Description:
• Provide clerical support to four pharmacists who have rotating shifts
• Measure, mix, and package prescription drugs*
• Take care of computer inventory and restocking
• Update customer files

Note: This position does not involve patient counseling or taking telephone prescriptions.

Qualifications and requirements:
✓ 2 years' experience under a licensed pharmacist
✓ Pharmacy Assistance License A
✓ Certificate from an accredited Pharmacy Assistant Program

Hours: Monday–Friday 9 A.M.–1 P.M.
Salary: Negotiable
Health Benefits: Not applicable

*Some deliveries may be required. No car is necessary.

How to apply for this job:
Please send a cover letter and résumé to the above JOB BANK number. We will respond within 10 days if we are interested in setting up an interview. Please copy and paste your résumé into the blank file provided. Do not send e-mail attachments.

【第 191–195 題】公告與電話留言
NOTICE

The four parking garages for Mansfield Towers will be closed at various times during the last three weeks of June for cleaning and repainting. Please make alternative arrangements for parking during this period. Make sure to inform the receptionist in the lobby if you are expecting clients from out of town in June. We will issue temporary parking passes for the garage at 5th and Main for our clients. These passes can be purchased for a fee of $2.00 a day during the month of June, but are reserved for regular clients, not employees. There are five spots available for these clients, and these will be assigned on a reservation basis only.

Note: Parking on Green St. or Howe Ave. is strictly prohibited. Cars that are illegally parked will be ticketed and towed. For information about other local parking garages call the city help line at 800-555-9000.

DATE: June 2 TIME: ____ A.M. P.M.
FOR: Niels Henrikson
RECEIVED BY: Dagmar
CALLER: Eva Pederson

MESSAGE: Eva Pederson called this morning. She read a notice in the lobby today, and is concerned about parking for the upcoming conference in mid June. She said that at least 50 potential clients have already committed to the conference and about 30 more have not yet responded to the invitation. She is expecting at least 60 people or more. She wants to know where these people are going to park since the parking garage will be closed. Eva thinks the Calvin St. parking garage is open on the weekends, but it's at least a ten-minute walk to the conference room. This doesn't give a very good first impression considering these may one day be important clients. Call her with any ideas.

CALL BACK REQUESTED? YES NO
URGENT: YES NO

【第 196–200 題】廣告與電子郵件
Taipei Discount Package Deals

You are viewing our online Hotel and Air Packages

Travel valid from September 10 to December 1*

Tokyo Comfort Zone Inn
Room includes:
• Four-star rating
• 1 single bed
• Internet access and satellite television

Location:
Ten-minute walk from Tokyo International Airport
Free shuttle bus available.

Conditions:
From October 2 to 4 there is a black-out period for this deal. No reservations will be taken during this time.

Click here to bookmark this site.
TAIPEI DISCOUNT PACKAGE DEALS
Managed by TP Discount Travel Agency, Ltd.
Travel Agent License No: 22009

To: Geo Friends
From: Kit-ken Lim
Re: Itinerary

To Whom It May Concern,
Below you will find my travel itinerary. Again, I'm sorry that I wasn't able to book my trip for the weekend of the 3rd as you requested. That weekend would have been perfect for me as well. I leave Tokyo at 4 P.M. on the 10th. Unless I hear from you before I leave, I will assume that one of you will meet me at the airport with a sign. I have never been to Tokyo before, so I would prefer not to have to hire a taxi or find my own way to the hotel. I look forward to discussing franchise opportunities and to meeting all of you. I will have my checkbook with me in case we work out a deal right away.
Thank you,
Kit-ken Lim
P.S. I'll be wearing a green hat and a long black coat.

To: Kit-ken Lim
From: Geo Friends
Re: Itinerary

Name: Kit-ken Lim
Departure: Chiang Kai-shek. 9:30 A.M. October 7th
Arrival: Tokyo. 1 P.M. October 7th
Hotel Accommodations: Tokyo Comfort Zone Inn; 3 nights
Style of occupancy: Double
Total cost including taxes: Not applicable.
*Paid in full using air travel points$r$, $r$hard$r$, 37
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What is the problem?$r$, $r$["Someone keeps turning off the thermostat.", "There is no thermostat on the second floor.", "The other tenants want a thermostat.", "The second floor has enough heat."]$r$::jsonb, $r$Someone keeps turning off the thermostat.$r$, $r$問題是 Gomez 辦公室有人一直關掉恆溫器；(B) 錯誤，因辦公室確有恆溫器，(C) 混淆了其他房客抱怨缺熱，(D) 與房客抱怨缺熱矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$When should the thermostat be turned off?$r$, $r$["In the evenings", "When it gets cold out", "Never", "When it gets hot"]$r$::jsonb, $r$Never$r$, $r$備忘錄要求不要碰恆溫器，即永不關掉；(A)(B)(D) 皆為人們通常調整恆溫器的時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$The word "adjust" in paragraph 2, line 1 is closest in meaning to$r$, $r$["pay for", "change", "look at", "open"]$r$::jsonb, $r$change$r$, $r$adjust 意為改變、調整；(A) 易與暖氣費混淆，(C) 是對室溫做的事但不合語境，(D) 不能與 temperature 搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What should Mr. Gomez do?$r$, $r$["Change offices", "Turn off the heat", "Leave the thermostat alone", "Complain to the other tenants"]$r$::jsonb, $r$Leave the thermostat alone$r$, $r$備忘錄主旨是請 Gomez 不要碰恆溫器；(A) 未提及，(B) 是備忘錄禁止的事，(D) 混淆了其他房客抱怨。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$What is this advertisement promoting?$r$, $r$["White shoes", "Shoe cleaner", "Shoe repair", "Company supplies"]$r$::jsonb, $r$Shoe cleaner$r$, $r$廣告推銷的是白鞋清潔組 Kleen-Kit；(A) 是產品清潔的對象，(C) 混淆鞋類修補與鞋類保養，(D) 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$How long does it take to use the kit?$r$, $r$["Two minutes", "Five minutes", "Seven minutes", "Ten minutes"]$r$::jsonb, $r$Two minutes$r$, $r$廣告明言是 two-step, two-minute 產品；(B) 混淆 five minutes 與 five dollars，(C) 混淆 seven minutes 與 seven dollars，(D) 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$What problem does the product solve?$r$, $r$["Improving Wright shoe sales", "Finishing first", "Staying handsome", "Keeping white shoes white"]$r$::jsonb, $r$Keeping white shoes white$r$, $r$Kleen-Kit 讓白鞋保持潔白；(A) 混淆 Wright 與 white，(B) 混淆 finishing 與 finishes，(C) 混淆 staying handsome 與 white shoes are handsome。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$What is the topic of the e-mail?$r$, $r$["Schedules", "Hiring", "Observations", "Lunches"]$r$::jsonb, $r$Schedules$r$, $r$電子郵件討論工作時間表；(B) 未提及，(C) 混淆 observations 與 observes，(D) lunch 只是每日作息的一部分。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$How many hours a week do the employees work?$r$, $r$["17 hours", "25 hours", "35 hours", "40 hours"]$r$::jsonb, $r$35 hours$r$, $r$公司實行 35 小時工作週；(A) 是寫信日期，(B) 混淆 twenty-five 與 thirty-five，(D) 是美國全國標準工時。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$Who must approve any change?$r$, $r$["The employee", "The employee's supervisor", "The human resources director", "The vice-president"]$r$::jsonb, $r$The employee's supervisor$r$, $r$員工可經主管批准調整時間；(A) 與 with their supervisor's approval 矛盾，(C) 可能是 Gibbons 的職位，(D) 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Who will read this memo?$r$, $r$["Clients", "Company employees", "Visitors", "Security staff"]$r$::jsonb, $r$Company employees$r$, $r$備忘錄寄給全體員工；(A) 混淆閱讀備忘錄的客戶與合約客戶，(C) 是備忘錄主題，(D) 是寫備忘錄的人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Why must visitors not be alone?$r$, $r$["They may get lost.", "They have appointments with staff members.", "Company projects are confidential.", "They are special guests."]$r$::jsonb, $r$Company projects are confidential.$r$, $r$訪客不能獨處，因公司與客戶的合約多屬機密；(A) 未提及，(B) 是訪客來訪的原因，(D) 將 visitors 與 guests 聯想在一起。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$What must visitors do when they arrive?$r$, $r$["Call the office they are visiting", "Admit themselves", "Leave before closing", "Sign in"]$r$::jsonb, $r$Sign in$r$, $r$訪客須在接待處簽到；(A) 是接待員會做的事，(B) 不被允許，(C) 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$How will employees know when their visitors have arrived?$r$, $r$["The visitors will call ahead.", "The receptionist will call the employee's office.", "The employee must wait in the reception area.", "The visitor will be sent to the employee's office."]$r$::jsonb, $r$The receptionist will call the employee's office.$r$, $r$接待員會打電話到員工辦公室通知；(A) 與 receptionist will call 矛盾，(C) 須在接待區等候的是訪客而非員工，(D) 員工須親自去接訪客。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$The word "escort" in paragraph 2, line 4, is closest in meaning to$r$, $r$["accompany", "remove", "invite", "hide"]$r$::jsonb, $r$accompany$r$, $r$escort 意為 accompany（陪同）；(B) 意義相反，(C) 雖可能對訪客做但不合語境，(D) 易與 confidentiality 混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$Why are these residences called "apartment-hotels"?$r$, $r$["They have characteristics of apartments and hotels.", "They contain full-sized apartments.", "They look like hotels.", "They have only short-term tenants."]$r$::jsonb, $r$They have characteristics of apartments and hotels.$r$, $r$apartment-hotels 兼具公寓與旅館的特性；(B) 僅適用於公寓，(C) 未提及，(D) 僅適用於旅館。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$Who would be likely to use an apartment-hotel?$r$, $r$["A businessperson on an overnight trip", "A family of tourists", "An engineer on a ten-week project away from home", "A consultant in town for a convention"]$r$::jsonb, $r$An engineer on a ten-week project away from home$r$, $r$出差十週的工程師會使用 apartment-hotel；(A)(B)(D) 皆為短期住宿，較可能住一般旅館。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$What is NOT mentioned as an advantage of apartment-hotels?$r$, $r$["They are furnished.", "They have cleaning service.", "They are centrally located.", "They have a desk clerk on duty."]$r$::jsonb, $r$They are centrally located.$r$, $r$文中提到 apartment-hotels 常不在市中心，故「位於市中心」未被提及為優點；(A)(B)(D) 文中皆有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$How do apartment-hotels compare with standard hotels?$r$, $r$["The rooms are larger.", "They are not as comfortable.", "There are fewer services offered.", "They are less expensive for a long stay."]$r$::jsonb, $r$They are less expensive for a long stay.$r$, $r$apartment-hotels 長住比一般旅館便宜；(A) 混淆 larger 與 longer，(B) 與「更舒適」矛盾，(C) 與「像旅館一樣經營」矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$Why did David Bikowski leave his job?$r$, $r$["He wanted a promotion.", "He was fired.", "He wanted more money.", "He was laid off."]$r$::jsonb, $r$He was laid off.$r$, $r$Bikowski 是被解僱（laid off）；(A) 未提及，(B) 混淆 fired 與 laid off，(C) 與他留在新工作矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$How does Mr. Bikowski's present salary compare to his salary at his previous job?$r$, $r$["It is $100 less a week.", "It is $100 less a month.", "It is $100 more a week.", "It is $100 more a month."]$r$::jsonb, $r$It is $100 less a week.$r$, $r$新工作週薪比舊工作少 100 美元；(B) 混淆 month 與 week，(C) 混淆 more 與 less，(D) 兩者皆混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$According to the article, why did Mr. Bikowski stay at his new job?$r$, $r$["The salary is better.", "The new job is less stressful.", "He has become a supervisor.", "He prefers working close to home."]$r$::jsonb, $r$The new job is less stressful.$r$, $r$他留在新工作是因為新公司壓力小得多；(A) 與新工作少 100 美元矛盾，(C) 未提及，(D) 混淆住家附近與在附近找到新工作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$What is the main purpose of the letter?$r$, $r$["To submit a report", "To inquire about future job possibilities", "To request future projects", "To ensure prompt payment"]$r$::jsonb, $r$To submit a report$r$, $r$信件隨附評估報告；(B) 混淆詢問未來工作機會與期待再次合作，(C) 將未來計畫與再次合作聯想，(D) 將 payment 與 hired 聯想。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$Which of the following would Mr. Thompson like to improve?$r$, $r$["Ms. Guess's writing", "Employee performance", "The salary", "The evaluation"]$r$::jsonb, $r$Employee performance$r$, $r$顧問為 Thompson 準備的報告是關於改善員工表現；(A) 與聘請 Guess 撰寫報告矛盾，(C)(D) 與聘請 Guess Consulting 做專案評估矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$According to the letter, which of the following is NOT true?$r$, $r$["Ms. Guess would like more projects.", "Ms. Guess will discuss her evaluation.", "Ms. Guess is a consultant.", "Ms. Guess didn't complete the project."]$r$::jsonb, $r$Ms. Guess didn't complete the project.$r$, $r$Guess 已完成專案並隨信附上；(A)(B)(C) 文中皆有提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$What is Mr. Thompson's profession?$r$, $r$["Lawyer", "Personnel director", "Consultant", "Landlord"]$r$::jsonb, $r$Lawyer$r$, $r$Thompson 名字後的 Esq. 表示他是律師；(B) 將 personnel director 與員工表現評估聯想，(C) 是 Guess 的職業，(D) 與「我很享受與貴律師事務所合作」矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$How many time zones can be displayed?$r$, $r$["Five", "Twelve", "Eighteen", "Twenty-four"]$r$::jsonb, $r$Twenty-four$r$, $r$廣告明言手錶可同時顯示全部 24 個時區；(A) 混淆 five time zones 與 five-year warranty，(B) 混淆 twelve 與 twenty，(C) 混淆 eighteen time zones 與 eighteen karat。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$How long is the warranty?$r$, $r$["Eighteen months", "Five years", "Eighteen years", "Lifetime"]$r$::jsonb, $r$Five years$r$, $r$提供五年國際有限保固；(A)(C) 混淆 eighteen months/years 與 eighteen karats，(D) 將 lifetime 與 tradition 及 since 1928 聯想。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Why did Miller write this letter?$r$, $r$["To request sponsorship money", "To explain about a fundraiser", "To order some brochures", "To ask for advice about exercise"]$r$::jsonb, $r$To order some brochures$r$, $r$Miller 寫信是為了訂購七月馬拉松的宣傳手冊；(A)(B)(D) 皆與馬拉松討論有關，但不是寫信目的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$How far will participants in the July race have to run?$r$, $r$["A full marathon", "A half marathon", "10 kilometers", "20 kilometers"]$r$::jsonb, $r$A half marathon$r$, $r$七月賽事是半程馬拉松；(A) 混淆全程與半程，(C) 是 Miller 每週跑的距離，(D) 是 Miller 認為自己應嘗試的距離。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$Why isn't Wendel running at this year's event?$r$, $r$["She has a golf engagement.", "She has a sore leg.", "She has low energy.", "She has a running injury."]$r$::jsonb, $r$She has a sore leg.$r$, $r$Wendel 打高爾夫時拉傷腿部肌肉；(A) 混淆她受傷的情境，(C) 混淆同事因跑步而精力充沛，(D) 她的傷來自高爾夫而非跑步。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$If Miller started training immediately, when would she be ready for the run according to Wendel?$r$, $r$["By January", "By March", "In 6 months", "Around July 3rd"]$r$::jsonb, $r$By March$r$, $r$Wendel 訓練花了六個月，Miller 已有跑步經驗約需一半時間，即三個月；信寫於一月，三個月後是三月；(A) 是寫信時間，(C) 是 Wendel 的訓練時間，(D) 是馬拉松日期。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$How much money do they want to raise at the Toronto running event this year?$r$, $r$["$200,000", "$400,000", "$800,000", "$1,200,000"]$r$::jsonb, $r$$800,000$r$, $r$去年募得 400,000 美元，今年目標是加倍，即 800,000 美元；(A) 是去年的一半，(B) 是去年的金額，(D) 是去年的三倍。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$Which is true about Althea's brother?$r$, $r$["He is the chair of a board.", "He is getting married.", "He noticed this ad.", "He needs to find a job."]$r$::jsonb, $r$He is getting married.$r$, $r$Althea 提到「我哥哥的婚禮」；(A) 是關於表哥 Don Wade，(C) 是 Althea 而非哥哥注意到廣告，(D) 是關於 Kathy。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$What is Althea unsure of?$r$, $r$["Whether or not Kathy still needs a job", "When Kathy wants to go back to work", "Where Kathy and her kids live", "Whether or not Wade will be at the wedding"]$r$::jsonb, $r$Whether or not Kathy still needs a job$r$, $r$Althea 寫道「好幾週沒聽到你的消息，或許你已找到工作」；(B) 未提及，(C) Althea 寫明辦公室離 Kathy 公寓很近，(D) Althea 明言 Don Wade 會出席婚禮。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$What does Kathy NOT need in order to apply for this job?$r$, $r$["A Pharmacy Assistant's license.", "A vehicle for making deliveries.", "Experience in a pharmacy.", "A license to work in a pharmacy."]$r$::jsonb, $r$A vehicle for making deliveries.$r$, $r$廣告明言不需汽車；(A)(C)(D) 皆列為廣告中的資格條件。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$Why does Althea think Kathy is suitable for this job?$r$, $r$["Kathy is buying a new car anyway.", "Kathy knows some of the staff members already.", "Kathy has two years' experience working in a pharmacy.", "Kathy only wants to work part time."]$r$::jsonb, $r$Kathy has two years' experience working in a pharmacy.$r$, $r$廣告要求兩年藥局工作經驗，Althea 寫道 Kathy 正好具備；(A) 汽車並非必需，(B) 混淆認識董事會主席，(D) 未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$What advice does Althea give that Kathy must ignore if she wants the job?$r$, $r$["Look at the JOB BANK ad.", "Fill out the online application.", "Attend Althea's brother's wedding.", "Attach her résumé to her e-mail."]$r$::jsonb, $r$Attach her résumé to her e-mail.$r$, $r$廣告要求將履歷複製貼上，勿用電子郵件附件；(A)(B)(C) 皆有助於 Kathy 得到工作。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$Where in Mansfield Towers was this notice posted?$r$, $r$["In the parking garage", "In the lobby", "In the conference room", "In the elevator"]$r$::jsonb, $r$In the lobby$r$, $r$Eva 的電話留言說她在接待大廳看到公告；(A) 是公告主題，(C) 混淆 Eva 籌辦的會議，(D) 是可能張貼公告的地點但未提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$What ideas might Henrikson offer to Pederson if he checks the notice?$r$, $r$["They could call the city for parking advice.", "They could make a reservation with the receptionist.", "They could ask clients not to forget their passes.", "They could each give up an employee pass."]$r$::jsonb, $r$They could call the city for parking advice.$r$, $r$Eva 需要解決停車問題，公告建議撥打市府求助專線查詢停車場資訊；(B) 會議參加者不符合停車預約資格，(C) 會議參加者並非客戶，(D) 員工沒有通行證。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$Why are none of the people attending the conference allowed to park at the 5th and Main garage?$r$, $r$["They didn't make reservations on time.", "They aren't current clients.", "They only have temporary passes.", "They are from out of town."]$r$::jsonb, $r$They aren't current clients.$r$, $r$只有現有客戶才能取得通行證；(A) 他們並非客戶故無法預約，(C) 所有通行證皆為臨時性質，(D) 來自外地反而是取得通行證的條件。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$When is the conference taking place?$r$, $r$["Over a weekend", "The first week of June", "In the middle of July", "In ten minutes"]$r$::jsonb, $r$Over a weekend$r$, $r$Eva 的留言提到週末開放的停車場可供會議參加者使用；(B) 會議在六月中而非六月初，(C) 混淆 July 與 June，(D) 是步行到停車場的時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$How many attendees does Pederson expect at the conference?$r$, $r$["less than 30", "less than 50", "about 60", "over 80"]$r$::jsonb, $r$about 60$r$, $r$留言說 Eva 預計至少 60 人參加；(A) 混淆尚未回覆的 30 人，(B) 混淆已確認的 50 人，(D) 是 30 加 50。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$Why does Lim apologize in his e-mail?$r$, $r$["A black-out period changed his travel plans.", "He was busy on the weekend of the 3rd.", "He forgot to book his return flight.", "It is his first time traveling to Tokyo."]$r$::jsonb, $r$A black-out period changed his travel plans.$r$, $r$旅客提到想在 3 日那個週末旅行，但網站寫明 10 月 2–4 日為 black-out 期間；(B) 與正確答案矛盾，(C) 未提及，(D) 雖為真，但旅客並非為此道歉。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$How does Lim plan to get to the hotel from the airport?$r$, $r$["He will take a shuttle bus.", "He will hire a taxi.", "He will walk the short distance.", "He will be picked up."]$r$::jsonb, $r$He will be picked up.$r$, $r$他說「我會假設有人在機場接我」；(A) 混淆網站提到的接駁巴士，(B) 是他說不想做的事，(C) 混淆網站提到的十分鐘步行。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$What type of travel was booked?$r$, $r$["A business trip", "A vacation", "A group tour", "A study trip"]$r$::jsonb, $r$A business trip$r$, $r$Lim 將討論加盟事宜並可能當場成交，故為商務旅行；(B)(C)(D) 皆與正確答案矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$How does Lim's reservation differ from the original ad?$r$, $r$["He decided to stay in a 4-star hotel.", "He requested a room with a television.", "He switched to a double room.", "He chose a different travel agency."]$r$::jsonb, $r$He switched to a double room.$r$, $r$廣告只提到單人房，Lim 預訂的是雙人房；(A)(B) 描述的皆是廣告與預訂相同的內容，(D) Lim 的預訂是由擁有該網站的旅行社辦理。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$How was this trip paid for?$r$, $r$["With travel points", "With a credit card", "With cash", "With a check"]$r$::jsonb, $r$With travel points$r$, $r$預訂資料寫明以航空旅行點數全額支付；(B)(C)(D) 皆與正確答案矛盾。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 37
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
-- Test 6 Part 5 單句填空 (sort_order 38)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 6 — Part 5 單句填空$r$, $r$Part 5 單句填空：每題有一個空格，從四個選項中選出最適合填入空格的字詞。第 101–140 題。$r$, $r$hard$r$, 38
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$People ______ always willing to switch to a better product.$r$, $r$["is", "are", "be", "being"]$r$::jsonb, $r$are$r$, $r$主詞 People 是複數，需要複數動詞 are。is 是單數，be 是原形，being 是動名詞／現在分詞，都不合文法。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Our new computer program is ______ selling software on the market.$r$, $r$["the fast", "fastest", "faster", "the fastest"]$r$::jsonb, $r$the fastest$r$, $r$最高級比較需要定冠詞 the 加最高級形式。the fast 是原級，fastest 缺 the，faster 是比較級。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Many companies hire consultants to give ______ on special projects.$r$, $r$["advise", "advertise", "advice", "adventure"]$r$::jsonb, $r$advice$r$, $r$這裡需要名詞「建議」，即 advice。advise 和 advertise 是動詞，adventure 是名詞但指「冒險經歷」，語意不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Mr. Lee ______ his vacation after the project is completed.$r$, $r$["will take", "took", "has taken", "taking"]$r$::jsonb, $r$will take$r$, $r$主要動詞 is completed 要求另一動詞用未來式或現在式。took 是過去式，has taken 是現在完成式，taking 是分詞，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$Business travelers usually do paperwork ______ their flights.$r$, $r$["during", "while", "when", "as"]$r$::jsonb, $r$during$r$, $r$during 是介系詞，後接名詞片語 their flights。while、when、as 是連接詞，需接子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$The person ______ prepared this report has a real talent for writing.$r$, $r$["which", "who", "whose", "she"]$r$::jsonb, $r$who$r$, $r$指人的形容詞／限制性關係子句以 who 開頭。which 指事物，whose 表示所有格，she 不是關係代名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$The restaurant will prepare any dish without salt if a guest ______ it.$r$, $r$["will request", "requests", "requested", "request"]$r$::jsonb, $r$requests$r$, $r$真實條件句中，主要子句用未來式，if 子句用現在式。will request 是未來式，requested 是過去式，request 與單數主詞不一致。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$The Jones Company has a reputation for quality ______ service.$r$, $r$["nor", "but", "and", "or"]$r$::jsonb, $r$and$r$, $r$and 是用來連接並列項目的對等連接詞。nor 表示排除，but 表示對比，or 表示選擇，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$The pharmacist needed the doctor ______ the prescription before she filled it.$r$, $r$["verifying", "verified", "verifies", "to verify"]$r$::jsonb, $r$to verify$r$, $r$使役動詞 need 在此需要不定詞 to verify。verifying 是動名詞／現在分詞，verified 是過去式，verifies 是現在式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$The radio advertisements will start airing ______ Friday.$r$, $r$["of", "in", "on", "at"]$r$::jsonb, $r$on$r$, $r$on 是可與星期幾搭配的介系詞。of 表示所有格，in 表示地點，at 表示時間點，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$Effective staff members ______ to instructions.$r$, $r$["always listen carefully", "carefully always listen", "always carefully listen", "listen always carefully"]$r$::jsonb, $r$always listen carefully$r$, $r$不定頻率副詞 always 可放在動詞之前。carefully 放在動詞前修飾不當，always 放在動詞後也不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$Mr. Golino has been worrying too much and ______$r$, $r$["works too hard", "worked too hard", "working too hard", "to work too hard"]$r$::jsonb, $r$working too hard$r$, $r$and 連接的項目形式必須相同，此處第二個動詞須為分詞形式以配合 worrying。works 是現在式，worked 是過去式，to work 是不定詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$Both ______ must be on my desk by 3:00 this afternoon.$r$, $r$["reporter", "reports", "reporting", "report"]$r$::jsonb, $r$reports$r$, $r$主詞須為複數名詞並與複數形容詞 both 一致，即 reports。reporter 是指人，不可能放在桌上；reporting 是分詞；report 是單數名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$______ her innovative advertising ideas, she was not promoted.$r$, $r$["Because of", "Even though", "Although", "Despite"]$r$::jsonb, $r$Despite$r$, $r$Despite 在邏輯上合理，且可接名詞片語。Because of 在邏輯上不合理，Even though 和 Although 後面通常接子句。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$The offices in the Pacific region ______ their meeting for next month.$r$, $r$["have scheduled", "has scheduled", "is scheduling", "schedules"]$r$::jsonb, $r$have scheduled$r$, $r$主詞 offices 是複數，需要複數動詞 have scheduled。has scheduled、is scheduling、schedules 都是單數形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$The ______ participants wanted the meeting to end soon.$r$, $r$["boring", "bores", "bored", "is boring"]$r$::jsonb, $r$bored$r$, $r$參加者是被會議影響的一方，感到無聊，因此需要過去分詞 bored。boring 是現在分詞，bores 是現在式，is boring 是現在進行式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$Ms. Wei returns all her phone calls ______$r$, $r$["rarely", "every day", "never", "always"]$r$::jsonb, $r$every day$r$, $r$定頻率副詞 every day 可出現在句尾。rarely、never、always 是不定頻率副詞，應出現在句中。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$The only room that is large enough is ______ large conference room.$r$, $r$["the", "a", "an", "it"]$r$::jsonb, $r$the$r$, $r$已被限定的名詞通常需要定冠詞 the。a 和 an 是不定冠詞，it 是代名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$The food must be served ______ it is prepared.$r$, $r$["as soon", "as soon as", "soon as", "sooner than"]$r$::jsonb, $r$as soon as$r$, $r$對等比較需要在副詞兩邊都有 as。as soon 和 soon as 只用了一次 as，sooner than 是比較級形式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$Mr. Stein ______ for the day when the phone call came.$r$, $r$["has already left", "already leaves", "already left", "had already left"]$r$::jsonb, $r$had already left$r$, $r$發生在另一過去動作之前的過去動作需要過去完成式 had already left。has already left 是現在完成式，already leaves 是現在式，already left 是過去式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$The restaurant ______ overlooks the river is very popular.$r$, $r$["it", "that", "whose", "who"]$r$::jsonb, $r$that$r$, $r$that 可引導指稱事物的關係子句。it 不是關係代名詞，whose 是所有格關係代名詞，who 指人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$Please take extra soap and towels ______ Room 312.$r$, $r$["at", "of", "to", "in"]$r$::jsonb, $r$to$r$, $r$to 表示朝向某地點的方向。at 和 in 表示地點，of 表示所有格。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$The waitress suggested that we ______ the spicy chicken.$r$, $r$["order", "ordered", "to order", "ordering"]$r$::jsonb, $r$order$r$, $r$suggest 表示由別人做某事時，後面用原形動詞（虛擬語氣）。ordered 是過去式，to order 是不定詞，ordering 是動名詞／現在分詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$The ______ argument caused everyone to vote in favor of the proposal.$r$, $r$["convinced", "convince", "convincing", "to convince"]$r$::jsonb, $r$convincing$r$, $r$當論點是原因（而非結果）時，使用現在分詞 convincing。convinced 是過去式，convince 是現在式，to convince 是不定詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$Although it seems unlikely, ______ sometimes influences business decisions.$r$, $r$["politicians", "politics", "political", "politicize"]$r$::jsonb, $r$politics$r$, $r$句中需要單數名詞 politics。politicians 是複數名詞，political 是形容詞，politicize 是動詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$This long letter will require three ______$r$, $r$["paper", "papers", "sheets of paper", "sheet of paper"]$r$::jsonb, $r$sheets of paper$r$, $r$不可數名詞 paper 需要加上可數單位詞 sheet 才能以可數形式使用，且 three 後面須用複數 sheets。paper 是不可數，papers 僅在指「紙的種類」時才可能，sheet of paper 不是複數。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$The hotel tries to have fresh flowers ______ the lobby.$r$, $r$["out", "of", "to", "in"]$r$::jsonb, $r$in$r$, $r$介系詞 in 表示在某地點之內。out 表示在地點之外，of 表示所有格，to 表示朝向某地點的方向。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$Ms. Dubois is the head of our department of research and ______$r$, $r$["developed", "developing", "development", "develops"]$r$::jsonb, $r$development$r$, $r$and 連接兩個相似項目，research 是名詞，因此需要名詞 development。developed 是過去式或過去分詞，developing 是動名詞／現在分詞，develops 是現在式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Both the TV ads ______ the newspaper ads will be withdrawn.$r$, $r$["and", "also", "but also", "nor"]$r$::jsonb, $r$and$r$, $r$both 常與 and 配對使用。also、but also、nor 都不與 both 配對。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$A company cannot survive if losses are always ______ profits.$r$, $r$["great as", "greater than", "great than", "the greatest"]$r$::jsonb, $r$greater than$r$, $r$兩者之間的比較需要比較級 greater than。great as 是錯誤的對等比較，great than 是錯誤的比較級，the greatest 是最高級。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$Guests may select a single room ______ a suite with a bedroom and office.$r$, $r$["but", "and", "or", "nor"]$r$::jsonb, $r$or$r$, $r$or 表示兩者之間的選擇：單人房或套房。but 表示對比，and 連接項目，nor 排除兩者。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$Ms. Ajai can probably ______ a way for the computer to run the program.$r$, $r$["devote", "desire", "device", "devise"]$r$::jsonb, $r$devise$r$, $r$devise 是動詞，意為「想出、設計出一種方法」。devote 意為「奉獻」，desire 意為「想要」，device 是名詞，意為「裝置（通常指小型機器）」。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$The new desk, ______ was delivered yesterday, looks wonderful in the reception area.$r$, $r$["that", "which", "it", "whose"]$r$::jsonb, $r$which$r$, $r$指稱事物的非限制性關係子句由 which 引導。that 雖指事物，但不能用於非限制性子句；it 不是關係代名詞；whose 表示所有格。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$If Mr. Chi ______ the project, it will be finished on schedule.$r$, $r$["had managed", "has managed", "managing", "manages"]$r$::jsonb, $r$manages$r$, $r$主要子句用未來式時，if 子句需要用簡單現在式 manages。had managed 是過去完成式，has managed 是未來完成式（應為現在完成式），managing 是須與 be 連用的進行式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$The chairwoman urged that we ______ a deal with the competitors.$r$, $r$["making", "to make", "make", "will make"]$r$::jsonb, $r$make$r$, $r$使役動詞 urge 後接名詞子句時需要原形動詞 make。making 是分詞，to make 是不定詞，will make 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$The ______ highways in the area make commuting difficult.$r$, $r$["crowded", "crowding", "crowds", "crowd"]$r$::jsonb, $r$crowded$r$, $r$高速公路是被車潮影響的一方（變得擁擠），因此用過去分詞 crowded。crowding 是現在分詞，crowds 和 crowd 是現在式或名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$The passengers ______ for a long time before they could be seated.$r$, $r$["wished", "wanted", "waited", "went"]$r$::jsonb, $r$waited$r$, $r$在此語境中，只有 waited 是合乎邏輯的過去式動詞。wished、wanted、went 都不合邏輯。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$Ms. Barrios ______ to the convention if she can get time off.$r$, $r$["has gone", "had gone", "will go", "was going"]$r$::jsonb, $r$will go$r$, $r$真實條件句中，if 子句用現在式，其餘子句用現在式或未來式。has gone 是現在完成式，had gone 是過去完成式，was going 是過去進行式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$The manager made his employees ______ the computer training classes.$r$, $r$["attending", "attend", "to attend", "attendance"]$r$::jsonb, $r$attend$r$, $r$使役動詞 make 需要原形動詞 attend。attending 是動名詞／現在分詞，to attend 是不定詞，attendance 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$The meeting will take place ______ 11:00.$r$, $r$["in", "on", "for", "at"]$r$::jsonb, $r$at$r$, $r$介系詞 at 表示特定時間。in 表示地點，on 表示星期幾，for 表示一段時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 38
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
-- Test 6 Part 6 短文填空 (sort_order 39)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 6 — Part 6 短文填空$r$, $r$【第 141–143 題】信件

National Bank of Fernwood
1001 Putnam Avenue
Fernwood, ND 70802

Dear Ms. Kim:

As a valued National Bank of Fernwood customer, you are eligible to apply for the Fernwood Signature credit card. This credit card is available to only a few select customers like you. This credit card has a low ______ rate of only 12 percent and has no annual fee. You cannot afford not to have this card. To apply for the Fernwood Signature credit card, simply fill ______ the enclosed form and bring it into any National Bank of Fernwood branch office. A bank officer will be happy to assist you and start you on the way to using your Fernwood Signature credit card. Or, for an instant over-the-phone decision, call our special line at 888-555-1234. You will find out right away whether your application ______, as well as the size of your credit line.

Whether in person or over the phone, we at the National Bank of Fernwood are always ready to offer you superior service with a friendly smile. Contact us today!

Sincerely,
President, National Bank of Fernwood

【第 144–146 題】電子郵件

To: Peter Marks
From: Maya Cho
Subject: Meeting

Hi Peter,

We have finally decided on a date and time for the meeting. It will be next Thursday afternoon at 2:00 in conference room 4. Please be on time. We plan ______ a number of items and would like to finish by 5:00. My assistant will fax you a copy of the agenda by Tuesday afternoon at the latest. That way you'll have a ______ to look it over. Please let me know if you have any questions or if you would like to make additions to the agenda. I know the process of organizing this meeting has been somewhat complicated, and I appreciate ______ patience. Next time, I hope the arrangements go more smoothly! In any case, I look forward to meeting with you next week.

Maya

【第 147–149 題】廣告

Now Renting
Global Office Towers on Park Boulevard now has several offices ______ for rent. Building amenities include a cafe, post office, and office supply store on the ground floor, as well as a health club with membership discounts for building tenants. We also offer parking for your staff and clients in the garage at low daily and monthly rates. All vacant offices are ______ and sunny and have views of the park. With advantages like these, why rent anywhere else? ______ this opportunity to locate your business at one of the most exclusive addresses in the city. It's more affordable than you think! Call Mark Wotherspoon, building manager, for an appointment today.

【第 150–152 題】文章

Clothing Store to Reopen

Francine's Fashions, which closed its doors last September, announced that it will reopen early next month. The store will host a grand opening on March 5. There will be music and refreshments and a special sale on casual clothing. Store owner Francine Bernard says the newly reopened store will have a totally new look. "We ______ redesigned the entire interior," she explained. "We have a more up-to-date look now that matches the clothing styles we sell." Ms. Bernard says she hopes to attract more professional women to her store. To this end, she will be stocking business ______ as well as evening and weekend wear. By ______ professional women, Ms. Bernard hopes to bring in a clientele that typically is more willing to spend money on clothes. "We want to be seen as a high-end clothing store," she says.$r$, $r$hard$r$, 39
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$This credit card has a low ______ rate of only 12 percent and has no annual fee.$r$, $r$["interest", "interests", "interested", "interesting"]$r$::jsonb, $r$interest$r$, $r$此句中的 interest 是名詞，指貸款的利息費用。interests、interested、interesting 都是錯誤的詞形。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$To apply for the Fernwood Signature credit card, simply fill ______ the enclosed form and bring it into any National Bank of Fernwood branch office.$r$, $r$["over", "up", "out", "through"]$r$::jsonb, $r$out$r$, $r$片語動詞 fill out 意為「填寫表格」。fill up 意為「把容器裝滿」，over 和 through 都不能與 fill 搭配。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$You will find out right away whether your application ______.$r$, $r$["approves", "approved", "is approved", "is approving"]$r$::jsonb, $r$is approved$r$, $r$此處需要被動語態，因為主詞 your application 不是主動者，而是被核准的對象。approves、approved、is approving 都是主動語態。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$We plan ______ a number of items and would like to finish by 5:00.$r$, $r$["discuss", "to discuss", "discussing", "discussion"]$r$::jsonb, $r$to discuss$r$, $r$主要動詞 plan 後面接不定詞動詞 to discuss。discuss 是原形，discussing 是現在分詞，discussion 是名詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$That way you'll have a ______ to look it over.$r$, $r$["change", "charge", "chart", "chance"]$r$::jsonb, $r$chance$r$, $r$Maya 是給 Peter 一個機會（chance）去看議程。change、charge、chart 雖然拼字相近，但在語境中都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$I appreciate ______ patience.$r$, $r$["you", "your", "you're", "you've"]$r$::jsonb, $r$your$r$, $r$your 是所有格形容詞，修飾名詞 patience。you 是主格代名詞，you're 是 you are 的縮寫，you've 是 you have 的縮寫。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$Global Office Towers on Park Boulevard now has several offices ______ for rent.$r$, $r$["available", "awardable", "avertable", "avoidable"]$r$::jsonb, $r$available$r$, $r$available 意為「可供使用、可出租」。awardable、avertable、avoidable 拼字相近，但在語境中都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$All vacant offices are ______ and sunny and have views of the park.$r$, $r$["space", "spaced", "spacious", "spaciously"]$r$::jsonb, $r$spacious$r$, $r$spacious 是形容詞，用來描述辦公室寬敞。space 是名詞，spaced 是過去式動詞，spaciously 是副詞。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$______ this opportunity to locate your business at one of the most exclusive addresses in the city.$r$, $r$["Miss", "Missing", "Not to miss", "Don't miss"]$r$::jsonb, $r$Don't miss$r$, $r$這是否定祈使句，廣告勸人不要錯過這個機會。Miss 是原形動詞，Missing 是動名詞，Not to miss 是否定不定詞，都不合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$"We ______ redesigned the entire interior," she explained.$r$, $r$["is", "are", "has", "have"]$r$::jsonb, $r$have$r$, $r$have 在此用來完成現在完成式 have redesigned。is 與主詞不一致，are 會使 redesigned 變成形容詞，語境不合；has 與主詞不一致。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$To this end, she will be stocking business ______ as well as evening and weekend wear.$r$, $r$["attire", "partner", "associate", "equipment"]$r$::jsonb, $r$attire$r$, $r$Francine's Fashions 是服裝店，attire 意為「服裝」。partner、associate、equipment 都不合語境。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$By ______ professional women, Ms. Bernard hopes to bring in a clientele that typically is more willing to spend money on clothes.$r$, $r$["target", "to target", "targeting", "will target"]$r$::jsonb, $r$targeting$r$, $r$介系詞 by 後面正確接動名詞 targeting。target 是原形，to target 是不定詞，will target 是未來式。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 39
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
-- Test 6 Part 7 閱讀理解 (sort_order 40)
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$reading-test$r$, $r$多益閱讀測驗 6 — Part 7 閱讀理解$r$, $r$【第 153–156 題】備忘錄

MEMO
TO: All employees
FROM: Ron Starsky, Accounting
DATE: March 15, 20__

There has been an unprecedented increase in the amount of taxi fare indicated on the expense accounts of our business travelers. To help keep costs under control, please remember the following guidelines when using taxicabs in an unfamiliar city.

Be sure that the meter is turned on after, not before, you sit down in the cab. Request that you take the most direct route to your destination. Establish an approximate fare to your destination before the driver moves the cab. Always ask the taxicab driver for a receipt showing the driver's name, I.D. number, name of the cab company, destination, and the amount paid for the fare. This will enable us to verify the trip should the fare be disputed.

【第 157–159 題】文章

Busy executives are always looking for more ways to squeeze time into their day. This effort has led them to start work even before they get to their offices at nine with what has become known as the power breakfast. The power breakfast is essentially a meeting between two or more powerful executives who consider themselves too busy to get together at any other time. Restaurants—particularly the ones at large hotels in large cities—go out of their way to accommodate these meetings. Some start serving full breakfasts in their most elegant dining rooms as early as 6:30 A.M., and most require reservations before 9:00 A.M.

【第 160–162 題】文章

Companies that are looking to establish a new headquarters or other facility must consider location very carefully. The match, or lack of it, between the company's requirements and the available human and natural resources in the area can be crucial. A company's future growth and prosperity depends on a successful match of needs and resources.

Different companies, of course, have different needs. Some are looking for a good climate and sound infrastructure, like public transportation, schools, and other facilities for their employees. Others are seeking affordable office space and a large workforce. Still others want a low cost of living and access to cultural or outdoor activities to keep their employees happy. But the one common denominator must be a pro-business attitude in the community. If the citizens do not want commercial enterprises in their neighborhood, a company should consider another location.

【第 163–165 題】信件

Maria Gomez
408 Republic Avenue
Nogales, Mexico

Clothes by Mail Catalog
10 Lake Street
Springfield, Wisconsin 67032
January 12, 20__

To Whom It May Concern:

I am returning a pair of pants, item number 7042, because they did not fit. I would like my credit card, which was used for the original purchase, to be credited with the amount of the sale. I have enclosed the sales slip and credit receipt.

Thank you for your attention.

Sincerely,
Maria Gomez

【第 166–169 題】廣告

If you plan your visit in October, don't miss the Harvest Festival. The festival offers a variety of activities for all age groups and interests. Children will enjoy listening to traditional stories and learning folk dances. Adults will enjoy the antique show and the crafts fair. Other attractions include a celebration of musical heritage and demonstrations of traditional skills such as candle making, butter churning, and bee keeping. The festival is held at the County Fairgrounds, 10 miles outside of town on Highway 64 West. Space is available for you to park your car at the festival at no extra charge. The admission fee of $2 for adults and $1 for children 6 and younger is donated to the Preserve Our History Fund.

【第 170–173 題】文章

Most people give little thought to the pens they write with, especially since the printers in modern homes and offices mean that very few items are handwritten. All too often, people buy a pen based only on looks and wonder why they are not satisfied once they begin to use it. However, buying a pen that you will enjoy is not difficult if you keep a few simple tips in mind.

First of all, a pen should fit comfortably in your hand and be easy to manipulate. The thickness of the pen is the most important characteristic when determining comfort. If you have a small hand and thick fingers, you may be comfortable with a slender pen. If you have a larger hand and thicker fingers, you may prefer a fatter pen. The length of a pen can also influence comfort. A pen that is too long can easily feel top-heavy and unstable as you write.

Next, the writing point of the pen (called a nib on fountain pens) should allow the ink to flow evenly while the pen remains in contact with the paper. This will create a smooth line of writing, with no skips or gaps that indicate an irregular flow of ink within the pen. The point should also be sensitive enough to prevent ink from flowing when the pen is lifted from the paper. A point that does not seal off the flow may leave blots of ink at the end and beginning of each word, as you pick the pen up and put it down again.

Finally, the pen should make a bold, dark line. Fine-line pens may compensate for bad handwriting, but fine, delicate lines do not command attention next to printed text, as, for example, a signature on a printed letter. A broader line, by contrast, gives an impression of confidence and authority.

【第 174–177 題】公告

The Organization of Responsible Executives was founded five years ago to provide support and assistance for member executives who are looking for better ways to solve their problems. ORE concentrates on finding solutions that are environmentally and socially responsible. "If you need suggestions on non-polluting alternatives to chemicals, or want to know the pros and cons of setting up a day care center for your working parent, then we are the group to call," says director David Anderson. "If we don't have the information on hand, we'll find it for you." It is this kind of responsiveness that has made ORE the fastest-growing business organization to come along in years. It provides a one-source solution for executives who are trying help the company without hurting the world.

【第 178–180 題】新聞

News Flash — News Flash — News Flash

Devastating floods along the coast have left many people homeless. People are asked to help by donating food, clothes, furniture, and other supplies to the Assistance Fund. Donations of bottled water are especially needed, since the floods have disrupted the local water supply. In addition, volunteers are needed to travel to the flooded area to help distribute the donations.

【第 181–185 題】兩封信件

Radka Stuchlik
Westmore Corporation
1568 East Binney Drive, Suite 100
Northland, NY 10001

Dear Ms. Stuchlik:

In response to your ad in last Sunday's newspaper, I am interested in applying for the position of office manager at the Westmore Corporation. I am a recent graduate of Northland College, where I majored in business. I plan to continue my studies in the future to get a Master of Business Administration degree, but first I would like to have several years of work experience. While I was a college student, I spent my summer vacations working as an office assistant at the Weston and Smith law firm in Northland. During that time I learned a great deal about how offices are run. I believe my job at Weston and Smith gave me the experience I need to be a top-notch office manager.

I am enclosing my resume and a letter of reference. I look forward to hearing from you.

Sincerely,
Alex Hayes

Weston and Smith
Attorneys-at-Law
January 17, 20__

Radka Stuchlik
Westmore Corporation
1568 East Binney Drive, Suite 100
Northland, NY 10001

Dear Ms. Stuchlik:

This is a letter of reference for Mr. Alex Hayes. Mr. Hayes worked for our firm during the summers while he was a business student at Northland College. He carried out a variety of office duties, including answering the phones, making appointments for clients, photocopying, and keeping track of and ordering supplies. Mr. Hayes brought to this job good organizational skills and an eagerness to learn. He is a responsible and reliable worker. Unfortunately, now that he is ready to work full time, we do not currently have any full-time positions that would suit his skills and goals. We enjoyed having him work here. He would make a fine addition to the staff of any place of business. Please feel free to contact me if you have any questions about Mr. Hayes's work with our firm.

Sincerely,
Georgina Smith

【第 186–190 題】行程表與電子郵件

Travel Itinerary
For: Ms. Mai Chan

July 7
1:15 P.M.—leave New York on Sky Blue Airways flight 210, in-flight lunch and movie
4:30 P.M.—arrive San Francisco

July 7–July 9
Hotel Hacienda, San Francisco

July 10
9:30 A.M.—leave San Francisco on Sky Blue Airways flight 34
11:10 A.M.—arrive Los Angeles

July 10–13
Hightowers Hotel, Los Angeles

July 11
3:30–6:00—Hollywood sightseeing tour with LA Tour Company

July 14
8:45 A.M.—leave Los Angeles on Sky Blue Airways flight 567, in-flight lunch and movie
4:14 P.M.—arrive New York

To: Paul Sommers
From: Mai Chan
Subject: Itinerary

Hi Paul,

I just received the itinerary. Thanks for getting me a room at the Hotel Hacienda. I know how difficult it can be to book rooms there. It's such a popular place. Last time, I had to stay at the Woodrow Suites, and it was very inconvenient. I need to make one change to the itinerary. I have a meeting in San Francisco at 5:00 on the day of my arrival, so I really think I should arrive at least an hour and a half earlier than you have me scheduled for. So please see if you can get me on the next earlier flight. Also, I would like to stay one more day in LA. My work will be done, but I have friends there I would like to visit. So I guess you'll have to change my flight back and reserve my room for another night at the hotel. I appreciate it. Also, please don't forget that Mr. Young Kim from the Seoul office will be here the day after I return from Los Angeles. Please get him a room at the Radcliff Inn for two nights, and arrange for a car for him, too.

Thanks,
Mai

【第 191–195 題】會議議程與電子郵件

Meeting Agenda
Monday, March 15
Conference Room 3
(draft)

9:00–9:30 Marketing goals for the next year — Roberta Giuliani
9:30–10:00 New strategies for the new millennium — Rita Mendes
10:00–10:30 Product development — Tami Tabaku
10:30–10:45 Break
10:45–11:15 Employee training — Peter Clark
11:15–11:45 Financial outlook — Ivan Sokolov

Immediately following the meeting, lunch will be served in the company cafeteria, catered by The Ivy Pot Restaurant.

To: Peter Clark
From: Maria Petras
Subject: Meeting next week

Hi Peter,

Attached is a draft of the agenda for next week's meeting. I'd like to make a few small changes. First, Roberta won't be available since she's leaving for an extended trip to the West Coast day after tomorrow. I was hoping you could take her spot since you know a lot about the subject. I also thought that Ivan should be given a little more time since he will probably have a lot of information to present. I thought we should give him 45 minutes to talk. Then we could still break for lunch at a reasonable hour. I hope these changes meet with your approval. Oh, one more thing: Conference Room 3 won't be available as it turns out, so I've reserved the Board Room instead. I don't think anyone will object to that! I think that's all.

Maria

【第 196–200 題】文章與信件

Development Proposal Accepted

The City Planning Board voted yesterday to approve the proposal by the Windsor Development Corporation to revitalize the downtown business district. This proposal has been the subject of a great deal of controversy over the past several years. "Despite the great disagreement the original proposals excited, I feel we have finally come to a decision that everyone can be happy with," said Shirley Johnson, a long-time member of the Planning Board. According to Ms. Johnson, once the revitalization of the district is completed, more customers will be attracted to downtown stores and higher-paying tenants will occupy the office buildings. "It's a win-win situation," she says. "We will have better places to shop, and retailers and landlords will be able to earn higher profits."

April 15, 20__

Editor
City Times
198 State Street
Riverdale, IN 73407

To the editor:
As a concerned citizen, it was with great dismay that I read in yesterday's City Times about the approval of the proposal by the Windsor Development Corporation to revitalize the downtown business district. While I agree that the business district is in desperate need of revitalization, I cannot agree that the proposal of the Windsor Development Corporation is the best route to take. We have only to look at other examples of its work to understand that this company cares little for anything but profit. The Riverdale Shopping Mall, Windsor's most recent project which opened last October 12, is just one example. It is a terrible eyesore. Our downtown has several beautiful old buildings which the Windsor Corporation proposes to destroy and replace with modern concrete and steel. This will not be a benefit to anyone. I suggest that the City Planning Board seek another development company for this job, one that is willing to preserve historic buildings. This has been done successfully in other cities, which we should look to as examples.

Sincerely yours,
Jules Rothman$r$, $r$hard$r$, 40
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What is this memo about?$r$, $r$["Filling out travel vouchers", "Learning your way around a city", "Traveling safely", "Saving cab costs"]$r$::jsonb, $r$Saving cab costs$r$, $r$這份備忘錄是關於節省計程車費用。其他選項都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Who should pay attention to this memo?$r$, $r$["Company employees", "Taxi drivers", "Accountants", "Cab companies"]$r$::jsonb, $r$Company employees$r$, $r$備忘錄是發給全體員工的。計程車司機和計程車公司不會看到公司內部備忘錄；會計部門是備忘錄的發出單位。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$When should the driver turn on the meter?$r$, $r$["When you hail the cab", "Before you get in the cab", "After you are in the taxi", "After the driver puts bags in the trunk"]$r$::jsonb, $r$After you are in the taxi$r$, $r$備忘錄說計價器應在你坐進計程車之後、而非之前開啟。其他選項與「坐下之後」相牴觸。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Why should employees get a receipt from the driver?$r$, $r$["To prove why they went", "To verify the trip", "To give to the cab company", "To obtain the driver's signature"]$r$::jsonb, $r$To verify the trip$r$, $r$收據是為了在車資有爭議時能核實行程。其他選項都不是收據的目的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 4, $r$What is one way business people get more work out of their day?$r$, $r$["Have breakfast meetings", "Work late", "Hire more assistants", "Move closer to the office"]$r$::jsonb, $r$Have breakfast meetings$r$, $r$他們利用所謂的「power breakfast」開會。其他選項都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 5, $r$Who started this trend?$r$, $r$["People who leave work early", "People who can't cook", "People who had to get to work early", "People who are too busy to meet at other times"]$r$::jsonb, $r$People who are too busy to meet at other times$r$, $r$自認太忙、無法在其他時間見面的高階主管開創了 power breakfast。其他選項都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 6, $r$What is one sign that this has become common?$r$, $r$["Restaurants have begun to serve breakfast.", "Restaurants require reservations for breakfast.", "Restaurants have hired more waiters to serve breakfast.", "Restaurants give wake-up calls."]$r$::jsonb, $r$Restaurants require reservations for breakfast.$r$, $r$有些餐廳要求在早上 9 點前預約早餐。開始供應早餐和多請服務生雖然可能，但文中沒有提到；叫醒服務也沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 7, $r$What must companies look for when choosing a location?$r$, $r$["Abundant natural resources", "The desires of the board", "A match between needs and resources", "A range of different needs"]$r$::jsonb, $r$A match between needs and resources$r$, $r$公司必須尋找自身需求與當地資源之間的契合。豐富的自然資源未必適合每家公司，董事會的意願和多樣需求都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 8, $r$What possible requirement is NOT mentioned in the article?$r$, $r$["Affordable office space", "Tax advantages", "Sound infrastructure", "Climate"]$r$::jsonb, $r$Tax advantages$r$, $r$稅務優惠沒有被提到。平價辦公空間、完善的基礎設施和氣候都有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 9, $r$What is essential for success in all cases?$r$, $r$["Low cost of living", "Access to cultural activities", "A large workforce", "A pro-business attitude"]$r$::jsonb, $r$A pro-business attitude$r$, $r$親商態度是所有情況都不可或缺的。低生活成本、文化活動和龐大勞動力並非每家公司都必需。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 10, $r$How was the original purchase made?$r$, $r$["By credit card", "By check", "In cash", "As a gift"]$r$::jsonb, $r$By credit card$r$, $r$原文說她希望用來購買的信用卡獲得退款，說明原購買是以信用卡付款。其他選項與文中資訊不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 11, $r$What does she request that the company do?$r$, $r$["Deliver the pants", "Refund her money", "Exchange the pants", "Credit her credit card"]$r$::jsonb, $r$Credit her credit card$r$, $r$她要求公司把款項退回她的信用卡。寄送褲子、退現金和換貨都與文中資訊不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 12, $r$The word "slip" in line 4 of the letter is closest in meaning to$r$, $r$["fall", "mistake", "piece of paper", "wrapping material"]$r$::jsonb, $r$piece of paper$r$, $r$在此語境中，slip 是指載有銷售資訊的小紙片。fall 和 mistake 是 slip 的其他意思，但不符合語境；wrapping material 與郵購有關，但不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 13, $r$What does this ad describe?$r$, $r$["A lecture", "A parade", "A school", "A festival"]$r$::jsonb, $r$A festival$r$, $r$廣告描述的是一個豐收節。講座、遊行和學校都與文中資訊不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 13);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 14, $r$What activity is available for children?$r$, $r$["Dancing", "Painting", "Ball playing", "Singing"]$r$::jsonb, $r$Dancing$r$, $r$兒童可以學習民間舞蹈。繪畫、打球和唱歌都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 14);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 15, $r$How does the advertisement assume that people get to the fairgrounds?$r$, $r$["Walking", "Flying", "Taking the subway", "Driving a car"]$r$::jsonb, $r$Driving a car$r$, $r$廣告假設人們會開車前往，因為會場距離城鎮 10 英里，且提供免費停車。考慮到距離，步行不太可能；搭飛機和搭地鐵都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 15);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 16, $r$What happens to the admissions fee?$r$, $r$["It is used to rent the fairgrounds.", "It pays the performers.", "It is donated to charity.", "It pays for supplies."]$r$::jsonb, $r$It is donated to charity.$r$, $r$門票收入捐給 Preserve Our History Fund。其他選項都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 16);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 17, $r$What does this article encourage people to do?$r$, $r$["Write more legibly", "Purchase better printers", "Write more things by hand", "Pay more attention to their pens"]$r$::jsonb, $r$Pay more attention to their pens$r$, $r$文章鼓勵人們多留意自己使用的筆。寫得更清楚是寫什麼而非怎麼寫；文章講的是如何買筆而非買印表機；雖然文中提到很少東西是手寫的，但並未鼓勵人們多寫。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 17);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 18, $r$What is the most important characteristic to consider when determining the comfort of a pen?$r$, $r$["Thickness", "Length", "Weight", "Size"]$r$::jsonb, $r$Thickness$r$, $r$決定舒適度最重要的特徵是筆的粗細。長度雖有提到，但不如粗細重要；重量沒有提到；大小是粗細、長度和重量的組合。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 18);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 19, $r$What might an irregular flow of ink cause?$r$, $r$["Smears", "Skips", "Blots", "Smudges"]$r$::jsonb, $r$Skips$r$, $r$墨水流動不均可能造成斷墨或留白。塗抹沒有提到；墨漬是筆尖無法封住墨水流動的結果；污痕沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 19);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 20, $r$What is an advantage of fine-line pens?$r$, $r$["They are easier to write with.", "They convey confidence and authority.", "They can compensate for bad handwriting.", "They command attention."]$r$::jsonb, $r$They can compensate for bad handwriting.$r$, $r$細字筆的優點是能彌補潦草的字跡。容易書寫沒有提到；傳達自信與權威、引人注目指的是線條粗黑的筆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 20);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 21, $r$Who belongs to ORE?$r$, $r$["Secretaries", "Executives", "Parents", "Researchers"]$r$::jsonb, $r$Executives$r$, $r$ORE 的成員是高階主管。秘書、家長和研究人員都與文中資訊不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 21);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 22, $r$What is the purpose of ORE?$r$, $r$["To provide responsible solutions", "To introduce executives to each other", "To make money for executives", "To arrange mergers"]$r$::jsonb, $r$To provide responsible solutions$r$, $r$ORE 的宗旨是提供負責任的解決方案。介紹高階主管互相認識、為高階主管賺錢、安排合併都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 22);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 23, $r$How long has ORE been operating?$r$, $r$["For one year", "For two years", "For four years", "For five years"]$r$::jsonb, $r$For five years$r$, $r$ORE 是五年前成立的。其他選項都與「五年前」相牴觸。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 23);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 24, $r$What shows that ORE is successful?$r$, $r$["It has large offices.", "It has high profits.", "It has grown fast.", "It has a good director."]$r$::jsonb, $r$It has grown fast.$r$, $r$ORE 成長迅速，顯示它很成功。大型辦公室、高利潤和好主管都沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 24);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 25, $r$What does this news item concern?$r$, $r$["Hazardous roads", "Safety precautions", "Help for flood victims", "Warnings about weather"]$r$::jsonb, $r$Help for flood victims$r$, $r$這則新聞是關於援助水災災民。危險道路、安全預防措施和天氣警告都與文中資訊不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 25);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 26, $r$What kinds of supplies are NOT mentioned?$r$, $r$["Medical supplies", "Food", "Clothing", "Furniture"]$r$::jsonb, $r$Medical supplies$r$, $r$醫療用品沒有被提到。食物、衣服和家具都有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 26);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 27, $r$In addition to supplies, what is needed?$r$, $r$["Teachers", "New bridges", "Places to stay", "Volunteers"]$r$::jsonb, $r$Volunteers$r$, $r$除了物資之外，還需要志工。教師、新橋樑和住宿地點都與文中資訊不符。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 27);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 28, $r$Who is Alex Hayes?$r$, $r$["A recent college graduate", "An assistant professor", "A current business student", "An attorney"]$r$::jsonb, $r$A recent college graduate$r$, $r$Alex Hayes 在信中說他最近從 Northland College 畢業。助理教授與他以前擔任辦公室助理的工作混淆；在校學生是他未來的計畫；律師與他的前雇主事務所相關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 28);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 29, $r$Why did Alex Hayes write the letter to Ms. Stuchlik?$r$, $r$["He plans to get a master's degree.", "He has to order office supplies.", "He needs an attorney.", "He wants a job."]$r$::jsonb, $r$He wants a job.$r$, $r$他寫信是為了應徵辦公室經理的職位。攻讀碩士是他未來的計畫；訂購辦公用品是他以前的工作內容；需要律師與他的前雇主事務所相關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 29);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 30, $r$What did Alex Hayes send with his letter to Ms. Stuchlik?$r$, $r$["A business plan", "A letter from Ms. Smith", "An application form", "A copy of his college degree"]$r$::jsonb, $r$A letter from Ms. Smith$r$, $r$Alex Hayes 在信中說他附上了推薦信，第二封信顯示推薦信是由 Ms. Smith 寫的。商業計畫與他計畫攻讀學位混淆；申請表沒有提到；大學學位影本與他提到的大學和計畫取得的學位混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 30);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 31, $r$Who is Georgina Smith?$r$, $r$["An employee of the Westmore Corporation", "A professor at Northland College", "Alex's former employer", "A friend of Ms. Stuchlik"]$r$::jsonb, $r$Alex's former employer$r$, $r$Georgina Smith 寫了推薦信，因為 Alex 曾在她的律師事務所工作。Westmore Corporation 的員工是 Alex 想成為的對象；Northland College 的教授提到了 Alex 就讀的學校；Ms. Stuchlik 的朋友提到了 Alex 應徵工作的對象。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 31);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 32, $r$What is Ms. Smith's opinion of Alex Hayes?$r$, $r$["He is a good worker.", "He is a top-notch manager.", "He shouldn't work full time.", "He takes too many vacations."]$r$::jsonb, $r$He is a good worker.$r$, $r$Ms. Smith 信件的主旨是 Alex 是個好員工，她可以推薦他工作。「頂尖經理」是 Alex 對自己的描述；她說無法給他全職工作，但並未說他不該全職工作；假期太多與他曾在學校假期為她工作混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 32);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 33, $r$What time does Ms. Chan want to arrive in San Francisco?$r$, $r$["1:15", "3:00", "4:30", "5:00"]$r$::jsonb, $r$3:00$r$, $r$Ms. Chan 原定下午 4:30 抵達舊金山，但她說希望比原定時間提早一個半小時抵達，也就是 3:00。1:15 是她離開紐約的時間，4:30 是原定抵達時間，5:00 是她開會的時間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 33);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 34, $r$What will she do in San Francisco?$r$, $r$["Attend a meeting", "Take a tour", "Read a book", "Visit friends"]$r$::jsonb, $r$Attend a meeting$r$, $r$Ms. Chan 說她在舊金山有個會議。觀光和拜訪朋友是她在洛杉磯要做的事；讀書則與語境中 book 一詞的意思混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 34);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 35, $r$Where will Ms. Chan stay in Los Angeles?$r$, $r$["Hotel Hacienda", "Woodrow Suites", "Hightowers Hotel", "Radcliff Inn"]$r$::jsonb, $r$Hightowers Hotel$r$, $r$行程表顯示她在洛杉磯將住在 Hightowers Hotel。Hotel Hacienda 是她在舊金山的住處，Woodrow Suites 是她以前住過的飯店，Radcliff Inn 是 Mr. Kim 將入住的飯店。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 35);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 36, $r$How many nights will she stay in Los Angeles?$r$, $r$["Two", "Three", "Four", "Five"]$r$::jsonb, $r$Five$r$, $r$行程表顯示她在洛杉磯住四晚，但她說想多住一晚，因此共五晚。其他選項都不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 36);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 37, $r$When will Mr. Kim arrive in New York?$r$, $r$["July 11", "July 14", "July 15", "July 16"]$r$::jsonb, $r$July 16$r$, $r$Ms. Chan 原定 7 月 14 日返回，但她計畫在洛杉磯多住一天，因此 7 月 15 日返回；Mr. Kim 會在隔天抵達。其他選項都不正確。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 37);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 38, $r$What does Maria want Peter to do?$r$, $r$["Reserve another room", "Talk about marketing goals", "Take a trip to the West Coast", "Help Roberta prepare her presentation"]$r$::jsonb, $r$Talk about marketing goals$r$, $r$Roberta 原定談行銷目標，但她將出差，因此 Maria 希望 Peter 代替她發言。預訂另一個房間是 Maria 已經做好的事；去西海岸出差是 Roberta 要做的事；Maria 希望 Peter 親自完整代講，而非協助 Roberta 準備。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 38);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 39, $r$What will Tami talk about?$r$, $r$["Financial outlook", "Employee training", "Product development", "New strategies"]$r$::jsonb, $r$Product development$r$, $r$根據會議議程，Tami 將談產品開發。其他選項是其他人預定要談的主題。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 39);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 40, $r$What time does Maria want the meeting to end?$r$, $r$["11:15", "11:45", "12:00", "12:45"]$r$::jsonb, $r$12:00$r$, $r$會議原定 11:45 結束，Ivan 在最後半小時發言；Maria 希望多給 Ivan 15 分鐘，因此會議將在 12:00 結束。11:15 是 Ivan 發言預定開始的時間，11:45 是預定結束的時間，12:45 沒有提到。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 40);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 41, $r$Where will the meeting take place?$r$, $r$["Conference Room 3", "The company cafeteria", "A restaurant", "The Board Room"]$r$::jsonb, $r$The Board Room$r$, $r$Maria 告訴 Peter，她已預訂董事會議室來取代 3 號會議室。3 號會議室是原定地點；公司餐廳和餐廳與會議結束後供應午餐混淆。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 41);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 42, $r$What did Maria send to Peter?$r$, $r$["A draft of the meeting agenda", "The lunch menu", "A trip itinerary", "Ivan's presentation"]$r$::jsonb, $r$A draft of the meeting agenda$r$, $r$Maria 的電子郵件說會議議程草稿已附上。午餐菜單、出差行程和 Ivan 的簡報都是她在信中提到的事，但她並未附上。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 42);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 43, $r$When did the article appear in the newspaper?$r$, $r$["April 14", "April 15", "October 11", "October 12"]$r$::jsonb, $r$April 14$r$, $r$Rothman 先生的信日期為 4 月 15 日，他在信中說他在昨天的報紙上讀到這篇文章，因此文章刊登於 4 月 14 日。4 月 15 日是信的日期，10 月 11 日是商場開幕前一天，10 月 12 日是商場開幕日。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 43);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 44, $r$Who is Shirley Johnson?$r$, $r$["A concerned citizen", "The editor of the City Times", "A member of the City Planning Board", "The director of the Windsor Development Corporation"]$r$::jsonb, $r$A member of the City Planning Board$r$, $r$文章說 Ms. Johnson 是城市規劃委員會的成員。「關心的市民」是 Rothman 先生對自己的描述；編輯是 Rothman 先生寫信的對象；Windsor Development Corporation 的董事提到了負責市中心更新計畫的公司。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 44);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 45, $r$Why does Ms. Johnson like the proposal?$r$, $r$["It will be completed quickly.", "Office space will be less expensive.", "Building owners will earn more money.", "The Windsor Corporation will make a huge profit."]$r$::jsonb, $r$Building owners will earn more money.$r$, $r$文章引述 Ms. Johnson 的話說，房東將能賺取更高的利潤。快速完成沒有提到；雖然提到辦公室，但沒有提到費用；Windsor Corporation 賺取巨額利潤與 Rothman 先生說該公司只關心利潤有關。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 45);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 46, $r$Why did Jules Rothman write the letter?$r$, $r$["He doesn't approve of the proposal.", "He wants to help the Windsor Corporation.", "He is interested in the City Shopping Mall.", "He doesn't want the downtown to be revitalized."]$r$::jsonb, $r$He doesn't approve of the proposal.$r$, $r$信件的主旨是 Rothman 先生不喜歡 Windsor Development Corporation 的工作。想幫助該公司與正確答案相反；他說他不喜歡那座商場；他說雖然同意商業區亟需更新，但不同意該提案。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 46);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 47, $r$What does Jules Rothman like?$r$, $r$["Modern offices", "Old buildings", "Shopping malls", "Concrete buildings"]$r$::jsonb, $r$Old buildings$r$, $r$Rothman 先生不喜歡 Windsor Development Corporation，因為它摧毀老建築，他說城市應該仿效其他成功保存歷史建築的城市。現代辦公室和混凝土建築是該公司計畫建造的，也是他抗議的原因；他提到的那座商場是他不喜歡的。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 40
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 47);
