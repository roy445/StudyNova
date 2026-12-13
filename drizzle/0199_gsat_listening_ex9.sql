-- 高中英語聽力測驗試題示例 9（高中英語聽力測驗試題示例 9）：
-- 40 questions (single 36, multiple-pick-2 4), 16 questions need a picture (Q1-8 + any chart/outline).
-- Source: Wei's files 09.pdf (paper), 9.pdf (reference answers), _______9_12_cyne.mp3 (audio, 2599 sec).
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
-- GRADE SCALE (from the key): A = 34+ correct; B = 25–33 correct; C = 12–24 correct; F = fewer than 12 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 34.00 題以上（含）, B 25.00 題以上（含）, C 12.00 題以上（含）, F 未滿 12.00 題）
-- IDEMPOTENCY: set guarded on (zone, part, sort_order); questions ON CONFLICT (set_id, q_index) DO NOTHING.
--   Safe to rerun; second run changes nothing. Run the audio UPDATE only after the Blob upload.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a pH scale (Acidic – Neutral – Alkaline); (B) a “My Plate” food guide divided into Fruits, Grains, Vegetables and Protein; (C) a “Swimming Lessons” poster with a girl swimming; (D) a water tank with floating and sinking objects (a rubber duck, a toy truck and other items).
-- FLAG: Option B is a composite of embedded graphics plus vector text/diagram lines; the image is a crop of the rendered page.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a pizza cut into 2 slices; (B) a pizza cut into 6 slices; (C) a pizza cut into 8 slices; (D) a pizza cut into 10 slices.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a single “World Histories” movie ticket (Theater: 2, Seat: D12, Date: 12/25/2023, Price: $350); (B) a fan of “World Histories” movie tickets; (C) a “World History” book; (D) a fan of “World Histories” books.
-- FLAG: Option B is a fan of several ticket images placed rotated; the image is a crop of the rendered page.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) cosmetics and makeup (brushes, eyeshadow, lipstick); (B) jewelry (necklaces and earrings); (C) a bottle of “ENERGY Vitamin D-3 5,000 IU”; (D) pairs of high-heel shoes.
-- FLAG: The four options are spoken in the audio, not printed in the paper; choose the two that match the picture.
-- FLAG: The four options are spoken in the audio, not printed in the paper; choose the two that match the picture.
-- FLAG: The four options are spoken in the audio, not printed in the paper; choose the two that match the picture.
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
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex9-q37-40-outline.jpg.

-- Listening set (one row per example).
INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order, segments, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, $r$gsat$r$, $r$1$r$, $r$高中英語聽力測驗試題示例 9$r$, $r$高中英語聽力測驗試題示例 9（試卷文字版；播音內容在音檔中）

【圖片聽解】
第1題：第1題（四幅圖片）
(A) gsat-ex9-q1-a.jpg
(B) gsat-ex9-q1-b.jpg
(C) gsat-ex9-q1-c.jpg
(D) gsat-ex9-q1-d.jpg
第2題：第2題（四幅圖片）
(A) gsat-ex9-q2-a.jpg
(B) gsat-ex9-q2-b.jpg
(C) gsat-ex9-q2-c.jpg
(D) gsat-ex9-q2-d.jpg
第3題：第3題（四幅圖片）
(A) gsat-ex9-q3-a.jpg
(B) gsat-ex9-q3-b.jpg
(C) gsat-ex9-q3-c.jpg
(D) gsat-ex9-q3-d.jpg
第4題：第4題（四幅圖片）
(A) gsat-ex9-q4-a.jpg
(B) gsat-ex9-q4-b.jpg
(C) gsat-ex9-q4-c.jpg
(D) gsat-ex9-q4-d.jpg
第5題：第5題（Picture 5：a woman wearing a disguise (fake nose, glasses and moustache) with a butterfly）
第6題：第6題（Picture 6：four cushions/pillows on a bed）
第7題：第7題（Picture 7：a book cover: “A COLLECTION OF POEMS (1955 – 2015) ON HISTORIC SITES IN TAIWAN, Edited by Nan Nan, Wise Publishing Company, 2016”）
第8題：第8題（Picture 8：“Number of Active Social Media Users in Lion City (1995 – 2020)”, a line chart）

【對答】
第9題：第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Oh! I’m terribly sorry.
(B) Yes. Can I have the key?
(C) No. I’m going to the park.
(D) Great! It’s a two-way street.
第10題：第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) But I thought you liked the job.
(B) Well, I think you could be right.
(C) Sorry, you shouldn’t have asked.
(D) You’d better go before it gets dark.
第11題：第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Well, I only like plain pizza.
(B) Sure, my friends all like your pizza.
(C) Wow! This recipe is simply amazing.
(D) Gee! Pineapple pizza is the most popular.
第12題：第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) No, she wouldn’t like that flavor.
(B) Gee, she shouldn’t have said that.
(C) Well, I’m afraid you just missed her.
(D) Sure, I happen to know her favorite food.
第13題：第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Yes, I ordered an extra-large coke.
(B) Sure, I do exercise on a regular basis.
(C) Don’t worry! You’ll get what you want.
(D) Just relax! I know you don’t like chicken.
第14題：第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Yeah, she sure has come a long way.
(B) Sadly, she’ll have to give up her dream.
(C) Sure, she gets along with her classmates.
(D) Certainly, she’ll be back to school next year.
第15題：第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Really? They should have shut down the borders.
(B) How come? I never supported this new regulation.
(C) How sad! Home is supposed to be the safest place.
(D) Indeed! The police have managed to reduce crime.
第16題：第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) I need to take a rain check.
(B) We could certainly use some rain.
(C) This rainy season is way too long.
(D) I really don’t like these rain boots.

【簡短對話】
第17題：第17題（簡短對話）
(A) She will pay back $100.
(B) She will lend the man $50.
(C) She will come back on Friday.
(D) She will buy herself a sandwich.
第18題：第18題（簡短對話）
(A) The man will travel to the U.S. soon.
(B) The man is dying to eat Korean food.
(C) The woman will sing and eat with the man.
(D) The woman will be cooking noodles for the man.
第19題：第19題（簡短對話）
(A) She hates action movies.
(B) She missed the movie she liked.
(C) The man forgot the movie tickets.
(D) The man took her to a war movie.
第20題：第20題（簡短對話）
(A) Trying to see a dentist.
(B) Getting his eyes checked.
(C) Making an emergency call.
(D) Getting advice from his coach.
第21題：第21題（簡短對話；第21、22題為題組）
(A) Sending an office email.
(B) Making new company policy.
(C) Cleaning up a company office.
(D) Wearing casual clothes to work.
第22題：第22題（簡短對話；第21、22題為題組）
(A) The man will send out an office email.
(B) The woman will collect recycled things.
(C) The man does not like the company policy.
(D) The woman does not want to do any dirty work.
第23題：第23題（簡短對話；第23、24題為題組）
(A) It will be held in a fancy restaurant.
(B) It is scheduled for Saturday evening.
(C) The woman does not want to take part.
(D) The man is planning it with his brothers.
第24題：第24題（簡短對話；第23、24題為題組）
(A) He had a stupid argument with his family.
(B) His brothers have not talked to him for weeks.
(C) Whether or not both of his brothers should be invited.
(D) Whether or not the woman will get along with his family.

【短文聽解】
第25題：第25、26題為題組（請先閱讀試題）
What is this talk mainly about?
(A) A text message from the past.
(B) A beautiful memory for a lifetime.
(C) A decision to make for the long run.
(D) A relationship from beginning to end.
第26題：第25、26題為題組（請先閱讀試題）
Which of the following is NOT mentioned in the talk?
(A) Finding love again.
(B) Sending little presents.
(C) Getting tired of the routine.
(D) Having some disagreements.
第27題：第27、28題為題組（請先閱讀試題）
What is this talk mainly about?
(A) Guidelines for parents to promote sportsmanship among their children.
(B) Principles to help young students improve their athletic performance.
(C) Guidelines for schools to practice fair treatment among their students.
(D) Principles to help sports players respect their coaches and game officials.
第28題：第27、28題為題組（請先閱讀試題）
Which of the following is NOT mentioned in the talk?
(A) Parents should not use alcohol or tobacco during children’s sports activities.
(B) Schools should support and show respect to team coaches and game officials.
(C) Players should treat each other fairly during their sports activities and games.
(D) Children should learn that fun and fair play are more important than winning.
第29題：第29、30題為題組（請先閱讀試題）
Which of the following is mentioned as a benefit of the suggestion made in the talk?
(A) It would give students a better future.
(B) It would make students more confident.
(C) It would not cost schools a lot of money.
(D) It would not take teachers too much time.
第30題：第29、30題為題組（請先閱讀試題）
According to the talk, which of the following best describes the speaker’s opinion about teaching more statistics?
(A) Statistics are used every day and can be fun.
(B) It makes students smarter and more employable.
(C) The digital world is about trends and predictions.
(D) It helps people improve their performance in all fields.
第31題：第31、32題為題組（請先閱讀試題）
According to the talk, what is one fixed idea about education many people have?
(A) School classes should last longer than an hour.
(B) Books can better help people learn than computers.
(C) Students should not use mobile phones during class.
(D) Students learn best when they are out in the real world.
第32題：第31、32題為題組（請先閱讀試題）
According to the talk, what is one question about education some schools are asking themselves?
(A) Would children benefit more from homeschooling?
(B) Would longer classes be more effective for learning?
(C) Should more technical subjects be taught at school?
(D) Should schools stop giving traditional examinations?

【長篇聽解】
第33題：第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______
(A) Printing Request Form.
(B) Shipping Request Form.
(C) Book Purchase Request Form.
(D) Interlibrary Loan Request Form.
第34題：第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______
(A) He did not pay the shipping fee.
(B) He did not have a school account.
(C) He did not sign his name on the form.
(D) He did not provide his credit card number.
第35題：第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______
(A) This Tuesday.
(B) This Friday.
(C) Next Monday.
(D) Next Thursday.
第36題：第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______
(A) The shipping service is free for students.
(B) It takes five days to submit request forms.
(C) Book materials can be renewed for five days.
(D) People can check the status of their requests.
第37題：第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______
(A) Working from home is a tradition in Japan.
(B) 1,000 Japanese workers responded to the survey.
(C) Japanese lack the technology needed to work from home.
(D) Saving travel time is the main reason for telecommuting.
第38題：第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______
(A) Less stressful.
(B) More energetic.
(C) More time with their family.
(D) Less tension with coworkers.
第39題：第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______
(A) There is not enough space at home.
(B) There is more work to do at home.
(C) There is no social time with their coworkers.
(D) There is too much pressure from their employers.
第40題：第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______
(A) Worried.
(B) Protective.
(C) Uncertain.
(D) Optimistic.$r$, NULL, $r$normal$r$, 9, NULL::jsonb, $r${"example":9,"audioDurationSec":2599,"audioFile":"_______9_12_cyne.mp3","gradeScale":"A = 34+ correct; B = 25–33 correct; C = 12–24 correct; F = fewer than 12 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 34.00 題以上（含）, B 25.00 題以上（含）, C 12.00 題以上（含）, F 未滿 12.00 題）"}$r$::jsonb
WHERE NOT EXISTS (SELECT 1 FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 9);

-- Q1 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 1, $r$第1題（四幅圖片）$r$, $r$["/gsat-ex9-q1-a.jpg","/gsat-ex9-q1-b.jpg","/gsat-ex9-q1-c.jpg","/gsat-ex9-q1-d.jpg"]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q2 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 2, $r$第2題（四幅圖片）$r$, $r$["/gsat-ex9-q2-a.jpg","/gsat-ex9-q2-b.jpg","/gsat-ex9-q2-c.jpg","/gsat-ex9-q2-d.jpg"]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q3 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 3, $r$第3題（四幅圖片）$r$, $r$["/gsat-ex9-q3-a.jpg","/gsat-ex9-q3-b.jpg","/gsat-ex9-q3-c.jpg","/gsat-ex9-q3-d.jpg"]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q4 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 4, $r$第4題（四幅圖片）$r$, $r$["/gsat-ex9-q4-a.jpg","/gsat-ex9-q4-b.jpg","/gsat-ex9-q4-c.jpg","/gsat-ex9-q4-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q5 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 5, $r$第5題（Picture 5：a woman wearing a disguise (fake nose, glasses and moustache) with a butterfly）$r$, $r$[]$r$::jsonb, $r$BD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex9-q5.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q6 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 6, $r$第6題（Picture 6：four cushions/pillows on a bed）$r$, $r$[]$r$::jsonb, $r$AD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex9-q6.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q7 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 7, $r$第7題（Picture 7：a book cover: “A COLLECTION OF POEMS (1955 – 2015) ON HISTORIC SITES IN TAIWAN, Edited by Nan Nan, Wise Publishing Company, 2016”）$r$, $r$[]$r$::jsonb, $r$CD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex9-q7.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q8 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 8, $r$第8題（Picture 8：“Number of Active Social Media Users in Lion City (1995 – 2020)”, a line chart）$r$, $r$[]$r$::jsonb, $r$AD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex9-q8.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q9 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 9, $r$第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Oh! I’m terribly sorry.","Yes. Can I have the key?","No. I’m going to the park.","Great! It’s a two-way street."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q10 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 10, $r$第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["But I thought you liked the job.","Well, I think you could be right.","Sorry, you shouldn’t have asked.","You’d better go before it gets dark."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q11 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 11, $r$第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Well, I only like plain pizza.","Sure, my friends all like your pizza.","Wow! This recipe is simply amazing.","Gee! Pineapple pizza is the most popular."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q12 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 12, $r$第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["No, she wouldn’t like that flavor.","Gee, she shouldn’t have said that.","Well, I’m afraid you just missed her.","Sure, I happen to know her favorite food."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q13 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 13, $r$第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Yes, I ordered an extra-large coke.","Sure, I do exercise on a regular basis.","Don’t worry! You’ll get what you want.","Just relax! I know you don’t like chicken."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q14 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 14, $r$第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Yeah, she sure has come a long way.","Sadly, she’ll have to give up her dream.","Sure, she gets along with her classmates.","Certainly, she’ll be back to school next year."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q15 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 15, $r$第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Really? They should have shut down the borders.","How come? I never supported this new regulation.","How sad! Home is supposed to be the safest place.","Indeed! The police have managed to reduce crime."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q16 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 16, $r$第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["I need to take a rain check.","We could certainly use some rain.","This rainy season is way too long.","I really don’t like these rain boots."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q17 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 17, $r$第17題（簡短對話）$r$, $r$["She will pay back $100.","She will lend the man $50.","She will come back on Friday.","She will buy herself a sandwich."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q18 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 18, $r$第18題（簡短對話）$r$, $r$["The man will travel to the U.S. soon.","The man is dying to eat Korean food.","The woman will sing and eat with the man.","The woman will be cooking noodles for the man."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q19 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 19, $r$第19題（簡短對話）$r$, $r$["She hates action movies.","She missed the movie she liked.","The man forgot the movie tickets.","The man took her to a war movie."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q20 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 20, $r$第20題（簡短對話）$r$, $r$["Trying to see a dentist.","Getting his eyes checked.","Making an emergency call.","Getting advice from his coach."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q21 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 21, $r$第21題（簡短對話；第21、22題為題組）$r$, $r$["Sending an office email.","Making new company policy.","Cleaning up a company office.","Wearing casual clothes to work."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q22 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 22, $r$第22題（簡短對話；第21、22題為題組）$r$, $r$["The man will send out an office email.","The woman will collect recycled things.","The man does not like the company policy.","The woman does not want to do any dirty work."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q23 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 23, $r$第23題（簡短對話；第23、24題為題組）$r$, $r$["It will be held in a fancy restaurant.","It is scheduled for Saturday evening.","The woman does not want to take part.","The man is planning it with his brothers."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q24 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 24, $r$第24題（簡短對話；第23、24題為題組）$r$, $r$["He had a stupid argument with his family.","His brothers have not talked to him for weeks.","Whether or not both of his brothers should be invited.","Whether or not the woman will get along with his family."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q25 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 25, $r$第25、26題為題組（請先閱讀試題）
What is this talk mainly about?$r$, $r$["A text message from the past.","A beautiful memory for a lifetime.","A decision to make for the long run.","A relationship from beginning to end."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q26 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 26, $r$第25、26題為題組（請先閱讀試題）
Which of the following is NOT mentioned in the talk?$r$, $r$["Finding love again.","Sending little presents.","Getting tired of the routine.","Having some disagreements."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q27 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 27, $r$第27、28題為題組（請先閱讀試題）
What is this talk mainly about?$r$, $r$["Guidelines for parents to promote sportsmanship among their children.","Principles to help young students improve their athletic performance.","Guidelines for schools to practice fair treatment among their students.","Principles to help sports players respect their coaches and game officials."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q28 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 28, $r$第27、28題為題組（請先閱讀試題）
Which of the following is NOT mentioned in the talk?$r$, $r$["Parents should not use alcohol or tobacco during children’s sports activities.","Schools should support and show respect to team coaches and game officials.","Players should treat each other fairly during their sports activities and games.","Children should learn that fun and fair play are more important than winning."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q29 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 29, $r$第29、30題為題組（請先閱讀試題）
Which of the following is mentioned as a benefit of the suggestion made in the talk?$r$, $r$["It would give students a better future.","It would make students more confident.","It would not cost schools a lot of money.","It would not take teachers too much time."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q30 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 30, $r$第29、30題為題組（請先閱讀試題）
According to the talk, which of the following best describes the speaker’s opinion about teaching more statistics?$r$, $r$["Statistics are used every day and can be fun.","It makes students smarter and more employable.","The digital world is about trends and predictions.","It helps people improve their performance in all fields."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q31 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 31, $r$第31、32題為題組（請先閱讀試題）
According to the talk, what is one fixed idea about education many people have?$r$, $r$["School classes should last longer than an hour.","Books can better help people learn than computers.","Students should not use mobile phones during class.","Students learn best when they are out in the real world."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q32 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 32, $r$第31、32題為題組（請先閱讀試題）
According to the talk, what is one question about education some schools are asking themselves?$r$, $r$["Would children benefit more from homeschooling?","Would longer classes be more effective for learning?","Should more technical subjects be taught at school?","Should schools stop giving traditional examinations?"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q33 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 33, $r$第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______$r$, $r$["Printing Request Form.","Shipping Request Form.","Book Purchase Request Form.","Interlibrary Loan Request Form."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q34 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 34, $r$第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______$r$, $r$["He did not pay the shipping fee.","He did not have a school account.","He did not sign his name on the form.","He did not provide his credit card number."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q35 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 35, $r$第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______$r$, $r$["This Tuesday.","This Friday.","Next Monday.","Next Thursday."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q36 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 36, $r$第33至36題為題組（請先閱讀圖表及各題選項）
______ Request Form
Name / Email: Victor Carlos / vc1998@uds.edu
Shipping fee: $______  ☐ Credit Card  ☐ Cash
Estimated delivery date: ______
Note: Items will be kept for ______
Copyright Declaration: “I will only use this book for research purposes or private study and will not make a copy for any other use.”
Signature: ______$r$, $r$["The shipping service is free for students.","It takes five days to submit request forms.","Book materials can be renewed for five days.","People can check the status of their requests."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q37 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 37, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______$r$, $r$["Working from home is a tradition in Japan.","1,000 Japanese workers responded to the survey.","Japanese lack the technology needed to work from home.","Saving travel time is the main reason for telecommuting."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q38 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 38, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______$r$, $r$["Less stressful.","More energetic.","More time with their family.","Less tension with coworkers."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q39 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 39, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______$r$, $r$["There is not enough space at home.","There is more work to do at home.","There is no social time with their coworkers.","There is too much pressure from their employers."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q40 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid, 40, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Telecommuting
• Also known as working from home
• Common in the U.S.
• Not ______
• More frequent now due to ______
• A survey: Number of responses: ______; Employees aged: 20-69
Results:
Advantages: • ______; • More time for ______; • More ______
Disadvantages: • Lack of ______; • Hard to concentrate at home; • Unable to ______$r$, $r$["Worried.","Protective.","Uncertain.","Optimistic."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex9-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- AUDIO UPLOAD (Wei, browser step — run ONLY after uploading the mp3 to the private Vercel Blob store):
-- 1. Vercel dashboard → Storage → Blob → upload _______9_12_cyne.mp3
-- 2. Copy the Blob URL it returns (https://....public.blob.vercel-storage.com/....mp3)
-- 3. Run this UPDATE with that URL in place of 'BLOB_URL_HERE':
-- UPDATE listening_sets SET audio_url = 'BLOB_URL_HERE' WHERE zone = 'gsat' AND part = '1' AND sort_order = 9;

-- Verification (read-only): expect 1 set and 40 questions for this example.
SELECT (SELECT count(*) FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 9) AS sets, (SELECT count(*) FROM listening_questions WHERE set_id = $r$23ddba18-a594-5768-8a36-4596bd8eba17$r$::uuid) AS questions;
