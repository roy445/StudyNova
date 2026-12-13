-- 高中英語聽力測驗試題示例 10（高中英語聽力測驗試題示例 10）：
-- 40 questions (single 36, multiple-pick-2 4), 16 questions need a picture (Q1-8 + any chart/outline).
-- Source: Wei's files 10-ad4984d1.pdf (paper), 10.pdf (reference answers), ____10__1__13_ouvn.mp3 (audio, 2653 sec).
-- Official CEEC listening example, provided for practice (Wei 2026-12-13). Questions/options transcribed verbatim; answers only from the reference key.
-- ZONE: listening_sets.zone = 'gsat' (new zone; the admin IELTS/TOEIC routes stay ielts/toeic-only). part '1', sort_order = example number.
-- AUDIO: the full-test mp3 is NOT in this SQL. Wei uploads it to the private Vercel Blob store (dashboard),
--   then runs the UPDATE at the bottom of this file with the Blob URL. Until then audio_url is NULL and the
--   player shows an honest '音檔尚未上傳' state — the questions still work. The app streams the Blob URL
--   server-side through /api/audio/gsat-listening (signed, Range-capable); the Blob URL never reaches clients.
-- PICTURES: Q1-4 option pictures + Q5-8 question pictures (+ any Part 5 chart) are public files the UI resolves
--   by convention /listening-gsat-ex{n}-q{n}-{a|b|c|d}.jpg and /listening-gsat-ex{n}-q{n}.jpg (see the image zip Wei
--   uploads to public/). A missing file hides silently; nothing here references a picture that was not extracted.
-- Q5-8: the four options are SPOKEN (not printed). Stored with options=[] and type 'multiple'; the UI offers a
--   pick-2 control (A-D) and the answer is the two letters (e.g. 'AB'), scored by exact string match.
-- GRADE SCALE (from the key): A = 35+ correct; B = 26.5–34.5 correct; C = 13–26 correct; F = fewer than 13 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 35.00 題以上（含）, B 26.50 題以上（含）, C 13.00 題以上（含）, F 未滿 13.00 題）
-- IDEMPOTENCY: set guarded on (zone, part, sort_order); questions ON CONFLICT (set_id, q_index) DO NOTHING.
--   Safe to rerun; second run changes nothing. Run the audio UPDATE only after the Blob upload.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a cat standing on its hind legs reaching for a butterfly; (B) a dog jumping for a ball; (C) a cat lying down; (D) a small poodle wearing a bib.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a classroom lecture with students at desks; (B) a video-call grid with nine participants; (C) an aerobics/gym class with women exercising; (D) a group of students in discussion around a table.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a supermarket cashier at a checkout counter; (B) a gas station attendant filling a car; (C) a bank counter with customers and staff; (D) a gamer wearing headphones at computer screens.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a “BARTON MACHINERY” business card with a wavy border (address top left, company name in the middle, “Marvin Shellford, Sales Representative” bottom right); (B) a “BARTON MACHINERY” business card with a plain border (address top left, “Marvin Shellford, Sales Representative” in the middle, company name at the bottom); (C) a “BARTON MACHINERY” business card with a wavy border (company name top left, “Marvin Shellford, Sales Representative” middle right, address bottom left); (D) a “BARTON MACHINERY” business card with a plain border (address top left, company name in the middle, “Marvin Shellford, Sales Representative” bottom right).
-- FLAG: The four options are spoken in the audio, not printed in the paper; choose the two that match the picture.
-- FLAG: The four options are spoken in the audio, not printed in the paper; choose the two that match the picture.
-- FLAG: The four options are spoken in the audio, not printed in the paper; choose the two that match the picture.
-- FLAG: The poster image plus the vector WHEN/WHERE/TICKETS labels; the image is a crop of the rendered page.
-- FLAG: The four options are spoken in the audio, not printed in the paper; choose the two that match the picture.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed options are the possible answers to the spoken question; the question wording itself is in the audio only.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q33-36-chart.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q33-36-chart.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q33-36-chart.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q33-36-chart.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q37-40-outline.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q37-40-outline.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q37-40-outline.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex10-q37-40-outline.jpg.
-- FLAG: Chart/outline is vector text in the PDF, not a single embedded image; questionImage is a crop of the rendered page.

-- Listening set (one row per example).
INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order, segments, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, $r$gsat$r$, $r$1$r$, $r$高中英語聽力測驗試題示例 10$r$, $r$高中英語聽力測驗試題示例 10（試卷文字版；播音內容在音檔中）

【圖片聽解】
第1題：第1題（四幅圖片）
(A) gsat-ex10-q1-a.jpg
(B) gsat-ex10-q1-b.jpg
(C) gsat-ex10-q1-c.jpg
(D) gsat-ex10-q1-d.jpg
第2題：第2題（四幅圖片）
(A) gsat-ex10-q2-a.jpg
(B) gsat-ex10-q2-b.jpg
(C) gsat-ex10-q2-c.jpg
(D) gsat-ex10-q2-d.jpg
第3題：第3題（四幅圖片）
(A) gsat-ex10-q3-a.jpg
(B) gsat-ex10-q3-b.jpg
(C) gsat-ex10-q3-c.jpg
(D) gsat-ex10-q3-d.jpg
第4題：第4題（四幅圖片）
(A) gsat-ex10-q4-a.jpg
(B) gsat-ex10-q4-b.jpg
(C) gsat-ex10-q4-c.jpg
(D) gsat-ex10-q4-d.jpg
第5題：第5題（Picture 5：a woman feeding a baby in a high chair）
第6題：第6題（Picture 6：a tow truck towing a white car on a street）
第7題：第7題（Picture 7：a poster: “WORKSHOP: BUILD YOUR OWN BUSINESS — WHEN: May 12th 6 p.m. – 8 p.m. WHERE: Grand Meeting Hall TICKETS: Early Bird – $60, At the Door – $80”）
第8題：第8題（Picture 8：“Monthly Mobile App Usage by Age”, a bar chart (65+: 51 hrs; 55–64: 69 hrs; 45–54: 76 hrs; 35–44: 94 hrs; 25–34: 102 hrs; 18–24: 112 hrs)）

【對答】
第9題：第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) I called twice, but nobody answered.
(B) He kept complaining about it all night.
(C) Someone called earlier, but I missed it.
(D) We should get a quiet dog like our neighbor’s.
第10題：第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Yes, I think we’d better go home.
(B) It looks like we need a new home.
(C) We could just bring our umbrellas with us.
(D) No, I don’t have to stay up late every night.
第11題：第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) That’s awfully kind of you.
(B) No, I wouldn’t go if I were you.
(C) Our plane will be landing shortly.
(D) Sorry, I don’t have any cash on me.
第12題：第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) I didn’t like it either, actually.
(B) You should have your own fan club.
(C) I talked to the film critics, eventually.
(D) You might want to rewrite the ending.
第13題：第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) I’ll visit you if you don’t mind.
(B) Any seat in the front row is fine.
(C) Anytime you consider to be convenient.
(D) Whenever you like, I’m home all the time.
第14題：第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Sure, I’ll heat it up in a few minutes.
(B) Yes. There will be enough for everyone.
(C) Not really. I think it tastes just fine as it is.
(D) Well, not everyone likes black pepper though.
第15題：第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) You’re more than welcome to join our class.
(B) The basketball club meets Friday afternoons.
(C) I’d love to, but I’m not very good at baseball.
(D) Thanks for asking me, but I already have plans.
第16題：第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) There isn’t enough storage space in the shop.
(B) Well, the supply won’t come in until tomorrow.
(C) Look, the recipe shows how to make a cherry pie.
(D) The shop has all kinds of seeds to grow cherry trees.

【簡短對話】
第17題：第17題（簡短對話）
(A) Take a bus.
(B) Take a train.
(C) Travel by plane.
(D) Drive Aunt Sally’s car.
第18題：第18題（簡短對話）
(A) He did not understand her culture.
(B) He did not show up at the meeting.
(C) He gave the woman some pressure.
(D) He thought he was late for the meeting.
第19題：第19題（簡短對話）
(A) In a bakery.
(B) In a kitchen.
(C) At a fish market.
(D) At a gas station.
第20題：第20題（簡短對話）
(A) To get off work on time.
(B) To move on with other work.
(C) To meet with her clients on time.
(D) To avoid getting in trouble at work.
第21題：第21題（簡短對話；第21、22題為題組）
(A) She has just bought a lot of school stuff.
(B) She has not cleaned it out for a long time.
(C) She is going on a long trip with her brother.
(D) She is not willing to give away her winter coat.
第22題：第22題（簡短對話；第21、22題為題組）
(A) She totally forgot about it.
(B) She failed her science class.
(C) Her brother wanted to read it.
(D) Her mother forgot to put it away.
第23題：第23題（簡短對話；第23、24題為題組）
(A) To learn Swedish.
(B) To improve his English.
(C) To pursue graduate studies.
(D) To study international relations.
第24題：第24題（簡短對話；第23、24題為題組）
(A) The woman used to study in England.
(B) The man has not sent out his application.
(C) The woman has not decided where to study.
(D) The man used to study in Canada and the U.S.

【短文聽解】
第25題：第25、26題為題組（請先閱讀試題）
According to the talk, which of the following is NOT true about the speaker?
(A) He had a stomachache.
(B) He went to see a doctor.
(C) He stayed in bed for two entire days.
(D) He went for a walk when he felt better.
第26題：第25、26題為題組（請先閱讀試題）
What does the speaker imply at the end of the talk?
(A) He should have stayed in bed resting longer.
(B) He simply wants to forget this boring weekend.
(C) His positive way of thinking surprised his doctor.
(D) His experience made him better appreciate the world.
第27題：第27、28題為題組（請先閱讀試題）
What is the talk mainly about?
(A) Strategies to make customers curious.
(B) Responsibilities of a reliable salesperson.
(C) Tips for becoming an outstanding salesperson.
(D) Importance of promoting a company’s reputation.
第28題：第27、28題為題組（請先閱讀試題）
Which of the following is NOT mentioned in the talk?
(A) Having keen observation.
(B) Being a trustworthy person.
(C) Drawing customers’ attention.
(D) Offering a variety of products.
第29題：第29、30題為題組（請先閱讀試題）
According to the speaker, which is the best way to start running?
(A) By going for walks first.
(B) By doing it three times a week.
(C) By consulting your trainer first.
(D) By running for fifteen minutes a day.
第30題：第29、30題為題組（請先閱讀試題）
What advice is given at the end of the talk?
(A) Run for five minutes at a time.
(B) Try not to go over your limit.
(C) Do not run before you can walk.
(D) Maintain a regular running schedule.
第31題：第31、32題為題組（請先閱讀試題）
What is this talk mainly about?
(A) Business customs in different countries.
(B) Different ways men and women greet others.
(C) The custom of kissing on the cheek as greeting.
(D) The reason why men kiss each other on the cheek.
第32題：第31、32題為題組（請先閱讀試題）
According to the talk, which of the following is true?
(A) Men exchange kisses with women in Saudi Arabia.
(B) Men do not kiss other men on the cheek in Türkiye.
(C) Women often kiss other women in greeting in South Europe.
(D) Women cannot kiss their friends in business situations in France.

【長篇聽解】
第33題：第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______
(A) Watching a video on YouTube.
(B) Creating a program on YouTube.
(C) Posting a recording on YouTube.
(D) Taking an exercise class on YouTube.
第34題：第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______
(A) The eight measures are about lung health.
(B) Staying up late helps improve brain function.
(C) Getting enough sleep helps the body to recover.
(D) Seven to nine hours of exercise a day is good for health.
第35題：第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______
(A) She is a heavy smoker.
(B) She likes to cook for herself.
(C) She goes to the gym regularly.
(D) She is concerned about her weight.
第36題：第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______
(A) Go for a workout.
(B) Design a weight loss plan.
(C) Change their eating habits.
(D) Join the American Heart Association.
第37題：第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______
(A) It is a regular show on weekdays.
(B) It provides information on parenting.
(C) The host will call listeners to give away free books.
(D) The host will talk about the importance of school education.
第38題：第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______
(A) Becoming new parents.
(B) Children’s development.
(C) Children’s mental health.
(D) Coaching children’s sports.
第39題：第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______
(A) Social skills.
(B) Memory skills.
(C) Academic skills.
(D) Language skills.
第40題：第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______
(A) Playing chess.
(B) Reading books.
(C) Playing soccer.
(D) Practicing the violin.$r$, NULL, $r$normal$r$, 10, NULL::jsonb, $r${"example":10,"audioDurationSec":2653,"audioFile":"____10__1__13_ouvn.mp3","gradeScale":"A = 35+ correct; B = 26.5–34.5 correct; C = 13–26 correct; F = fewer than 13 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 35.00 題以上（含）, B 26.50 題以上（含）, C 13.00 題以上（含）, F 未滿 13.00 題）"}$r$::jsonb
WHERE NOT EXISTS (SELECT 1 FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 10);

-- Q1 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 1, $r$第1題（四幅圖片）$r$, $r$["/gsat-ex10-q1-a.jpg","/gsat-ex10-q1-b.jpg","/gsat-ex10-q1-c.jpg","/gsat-ex10-q1-d.jpg"]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q2 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 2, $r$第2題（四幅圖片）$r$, $r$["/gsat-ex10-q2-a.jpg","/gsat-ex10-q2-b.jpg","/gsat-ex10-q2-c.jpg","/gsat-ex10-q2-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q3 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 3, $r$第3題（四幅圖片）$r$, $r$["/gsat-ex10-q3-a.jpg","/gsat-ex10-q3-b.jpg","/gsat-ex10-q3-c.jpg","/gsat-ex10-q3-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q4 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 4, $r$第4題（四幅圖片）$r$, $r$["/gsat-ex10-q4-a.jpg","/gsat-ex10-q4-b.jpg","/gsat-ex10-q4-c.jpg","/gsat-ex10-q4-d.jpg"]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q5 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 5, $r$第5題（Picture 5：a woman feeding a baby in a high chair）$r$, $r$[]$r$::jsonb, $r$BD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex10-q5.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q6 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 6, $r$第6題（Picture 6：a tow truck towing a white car on a street）$r$, $r$[]$r$::jsonb, $r$CD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex10-q6.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q7 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 7, $r$第7題（Picture 7：a poster: “WORKSHOP: BUILD YOUR OWN BUSINESS — WHEN: May 12th 6 p.m. – 8 p.m. WHERE: Grand Meeting Hall TICKETS: Early Bird – $60, At the Door – $80”）$r$, $r$[]$r$::jsonb, $r$AB$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex10-q7.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q8 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 8, $r$第8題（Picture 8：“Monthly Mobile App Usage by Age”, a bar chart (65+: 51 hrs; 55–64: 69 hrs; 45–54: 76 hrs; 35–44: 94 hrs; 25–34: 102 hrs; 18–24: 112 hrs)）$r$, $r$[]$r$::jsonb, $r$AD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex10-q8.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q9 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 9, $r$第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["I called twice, but nobody answered.","He kept complaining about it all night.","Someone called earlier, but I missed it.","We should get a quiet dog like our neighbor’s."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q10 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 10, $r$第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Yes, I think we’d better go home.","It looks like we need a new home.","We could just bring our umbrellas with us.","No, I don’t have to stay up late every night."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q11 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 11, $r$第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["That’s awfully kind of you.","No, I wouldn’t go if I were you.","Our plane will be landing shortly.","Sorry, I don’t have any cash on me."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q12 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 12, $r$第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["I didn’t like it either, actually.","You should have your own fan club.","I talked to the film critics, eventually.","You might want to rewrite the ending."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q13 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 13, $r$第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["I’ll visit you if you don’t mind.","Any seat in the front row is fine.","Anytime you consider to be convenient.","Whenever you like, I’m home all the time."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q14 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 14, $r$第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Sure, I’ll heat it up in a few minutes.","Yes. There will be enough for everyone.","Not really. I think it tastes just fine as it is.","Well, not everyone likes black pepper though."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q15 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 15, $r$第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["You’re more than welcome to join our class.","The basketball club meets Friday afternoons.","I’d love to, but I’m not very good at baseball.","Thanks for asking me, but I already have plans."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q16 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 16, $r$第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["There isn’t enough storage space in the shop.","Well, the supply won’t come in until tomorrow.","Look, the recipe shows how to make a cherry pie.","The shop has all kinds of seeds to grow cherry trees."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q17 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 17, $r$第17題（簡短對話）$r$, $r$["Take a bus.","Take a train.","Travel by plane.","Drive Aunt Sally’s car."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q18 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 18, $r$第18題（簡短對話）$r$, $r$["He did not understand her culture.","He did not show up at the meeting.","He gave the woman some pressure.","He thought he was late for the meeting."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q19 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 19, $r$第19題（簡短對話）$r$, $r$["In a bakery.","In a kitchen.","At a fish market.","At a gas station."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q20 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 20, $r$第20題（簡短對話）$r$, $r$["To get off work on time.","To move on with other work.","To meet with her clients on time.","To avoid getting in trouble at work."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q21 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 21, $r$第21題（簡短對話；第21、22題為題組）$r$, $r$["She has just bought a lot of school stuff.","She has not cleaned it out for a long time.","She is going on a long trip with her brother.","She is not willing to give away her winter coat."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q22 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 22, $r$第22題（簡短對話；第21、22題為題組）$r$, $r$["She totally forgot about it.","She failed her science class.","Her brother wanted to read it.","Her mother forgot to put it away."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q23 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 23, $r$第23題（簡短對話；第23、24題為題組）$r$, $r$["To learn Swedish.","To improve his English.","To pursue graduate studies.","To study international relations."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q24 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 24, $r$第24題（簡短對話；第23、24題為題組）$r$, $r$["The woman used to study in England.","The man has not sent out his application.","The woman has not decided where to study.","The man used to study in Canada and the U.S."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q25 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 25, $r$第25、26題為題組（請先閱讀試題）
According to the talk, which of the following is NOT true about the speaker?$r$, $r$["He had a stomachache.","He went to see a doctor.","He stayed in bed for two entire days.","He went for a walk when he felt better."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q26 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 26, $r$第25、26題為題組（請先閱讀試題）
What does the speaker imply at the end of the talk?$r$, $r$["He should have stayed in bed resting longer.","He simply wants to forget this boring weekend.","His positive way of thinking surprised his doctor.","His experience made him better appreciate the world."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q27 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 27, $r$第27、28題為題組（請先閱讀試題）
What is the talk mainly about?$r$, $r$["Strategies to make customers curious.","Responsibilities of a reliable salesperson.","Tips for becoming an outstanding salesperson.","Importance of promoting a company’s reputation."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q28 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 28, $r$第27、28題為題組（請先閱讀試題）
Which of the following is NOT mentioned in the talk?$r$, $r$["Having keen observation.","Being a trustworthy person.","Drawing customers’ attention.","Offering a variety of products."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q29 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 29, $r$第29、30題為題組（請先閱讀試題）
According to the speaker, which is the best way to start running?$r$, $r$["By going for walks first.","By doing it three times a week.","By consulting your trainer first.","By running for fifteen minutes a day."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q30 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 30, $r$第29、30題為題組（請先閱讀試題）
What advice is given at the end of the talk?$r$, $r$["Run for five minutes at a time.","Try not to go over your limit.","Do not run before you can walk.","Maintain a regular running schedule."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q31 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 31, $r$第31、32題為題組（請先閱讀試題）
What is this talk mainly about?$r$, $r$["Business customs in different countries.","Different ways men and women greet others.","The custom of kissing on the cheek as greeting.","The reason why men kiss each other on the cheek."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q32 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 32, $r$第31、32題為題組（請先閱讀試題）
According to the talk, which of the following is true?$r$, $r$["Men exchange kisses with women in Saudi Arabia.","Men do not kiss other men on the cheek in Türkiye.","Women often kiss other women in greeting in South Europe.","Women cannot kiss their friends in business situations in France."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q33 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 33, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______$r$, $r$["Watching a video on YouTube.","Creating a program on YouTube.","Posting a recording on YouTube.","Taking an exercise class on YouTube."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q34 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 34, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______$r$, $r$["The eight measures are about lung health.","Staying up late helps improve brain function.","Getting enough sleep helps the body to recover.","Seven to nine hours of exercise a day is good for health."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q35 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 35, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______$r$, $r$["She is a heavy smoker.","She likes to cook for herself.","She goes to the gym regularly.","She is concerned about her weight."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q36 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 36, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Life’s Essential 8 (YouTube video screenshot)
Health Behaviors: Sleep ______; Eat ______; Exercise ______; Don’t smoke
Health Factors: Control ______; Control cholesterol; Manage ______; Manage ______$r$, $r$["Go for a workout.","Design a weight loss plan.","Change their eating habits.","Join the American Heart Association."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q37 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 37, $r$第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______$r$, $r$["It is a regular show on weekdays.","It provides information on parenting.","The host will call listeners to give away free books.","The host will talk about the importance of school education."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q38 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 38, $r$第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______$r$, $r$["Becoming new parents.","Children’s development.","Children’s mental health.","Coaching children’s sports."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q39 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 39, $r$第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______$r$, $r$["Social skills.","Memory skills.","Academic skills.","Language skills."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q40 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid, 40, $r$第37至40題為題組（請先閱讀圖表及各題選項）
Name of program: Parenting 101
Date: October 19th
The show is on: ☐Mon ☐Tue ☐Wed ☐Thu ☐Fri ☐Sat ☐Sun
Title of the book: Easier, Happier Parents
Author of the book: Susan Chen; expert on children’s learning and behavior
Gift: ______
This book is about ______
Activities help kids: • learn through play; • develop physically; • grow stronger and ______; • form friendships, build confidence, and learn ______$r$, $r$["Playing chess.","Reading books.","Playing soccer.","Practicing the violin."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex10-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- AUDIO UPLOAD (Wei, browser step — run ONLY after uploading the mp3 to the private Vercel Blob store):
-- 1. Vercel dashboard → Storage → Blob → upload ____10__1__13_ouvn.mp3
-- 2. Copy the Blob URL it returns (https://....public.blob.vercel-storage.com/....mp3)
-- 3. Run this UPDATE with that URL in place of 'BLOB_URL_HERE':
-- UPDATE listening_sets SET audio_url = 'BLOB_URL_HERE' WHERE zone = 'gsat' AND part = '1' AND sort_order = 10;

-- Verification (read-only): expect 1 set and 40 questions for this example.
SELECT (SELECT count(*) FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 10) AS sets, (SELECT count(*) FROM listening_questions WHERE set_id = $r$a6538846-8913-5815-af99-aa84181580fe$r$::uuid) AS questions;
