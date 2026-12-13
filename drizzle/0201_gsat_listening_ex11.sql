-- 高中英語聽力測驗試題示例 11（高中英語聽力測驗試題示例 11）：
-- 40 questions (single 36, multiple-pick-2 4), 16 questions need a picture (Q1-8 + any chart/outline).
-- Source: Wei's files 11--04b42152.pdf (paper), 11-.pdf (reference answers), ____11__1__14_g6hv.mp3 (audio, 2625 sec).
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
-- GRADE SCALE (from the key): A = 35+ correct; B = 25.5–34.5 correct; C = 11–25 correct; F = fewer than 11 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 35.00 題以上（含）, B 25.50 題以上（含）, C 11.00 題以上（含）, F 未滿 11.00 題）
-- IDEMPOTENCY: set guarded on (zone, part, sort_order); questions ON CONFLICT (set_id, q_index) DO NOTHING.
--   Safe to rerun; second run changes nothing. Run the audio UPDATE only after the Blob upload.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a right-arrow sign; (B) a no-left-turn sign; (C) a no-entry sign (a white bar in a circle); (D) a no-U-turn sign.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a currency exchange counter (“CURRENCY EXCHANGE, BUY SELL”); (B) a pharmacy counter (“Pharmacy”); (C) an airline check-in counter (“AIRWAYS”); (D) a hotel reception desk with clocks for Tokyo, London, Taipei and New York.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a revolver with bullets; (B) an apple and a bunch of bananas; (C) firecrackers; (D) a watch and a necklace.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a book titled “Introduction to Western Organization”; (B) a book titled “Introduction to Social Structure”; (C) a book titled “Introduction to European Literature”; (D) a book titled “Introduction to Asian Cultures”.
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
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex11-q37-40-outline.jpg.

-- Listening set (one row per example).
INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order, segments, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, $r$gsat$r$, $r$1$r$, $r$高中英語聽力測驗試題示例 11$r$, $r$高中英語聽力測驗試題示例 11（試卷文字版；播音內容在音檔中）

【圖片聽解】
第1題：第1題（四幅圖片）
(A) gsat-ex11-q1-a.jpg
(B) gsat-ex11-q1-b.jpg
(C) gsat-ex11-q1-c.jpg
(D) gsat-ex11-q1-d.jpg
第2題：第2題（四幅圖片）
(A) gsat-ex11-q2-a.jpg
(B) gsat-ex11-q2-b.jpg
(C) gsat-ex11-q2-c.jpg
(D) gsat-ex11-q2-d.jpg
第3題：第3題（四幅圖片）
(A) gsat-ex11-q3-a.jpg
(B) gsat-ex11-q3-b.jpg
(C) gsat-ex11-q3-c.jpg
(D) gsat-ex11-q3-d.jpg
第4題：第4題（四幅圖片）
(A) gsat-ex11-q4-a.jpg
(B) gsat-ex11-q4-b.jpg
(C) gsat-ex11-q4-c.jpg
(D) gsat-ex11-q4-d.jpg
第5題：第5題（Picture 5：a bird feeding nestlings in a nest）
第6題：第6題（Picture 6：a museum hall with Egyptian statues and visitors）
第7題：第7題（Picture 7：a slide: “Embarrassing Situations for Students during Online Classes” (#1 Family members always check on me. #2 I have a poor Internet connection. #3 Everyone in class can see my room. #4 I do not look good on the screen.)）
第8題：第8題（Picture 8：“Time Spent on Mobile Apps by Youngsters”, a bar chart (Social Media, Gaming, Lifestyle, Finance)）

【對答】
第9題：第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) We’d better take our raincoats.
(B) I have to wait another two hours.
(C) It’s so crowded here this afternoon.
(D) It all depends on how she’s feeling.
第10題：第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Just let go of my cat.
(B) There’s no parking here.
(C) Tell your dog to be quiet.
(D) I don’t think they get along.
第11題：第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) You’re right. I need your help.
(B) Sure, please fill out this form first.
(C) No, I can’t. I’ve missed the deadline.
(D) Sorry, the student dorm is already full.
第12題：第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Sure, I know a great Italian restaurant.
(B) I hate to say no, but I can’t have visitors.
(C) Sorry, I don’t have time to go over it tonight.
(D) I’d love to, but I have an online meeting to attend.
第13題：第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) May I borrow it after you are done?
(B) I’ll see what I can do about the book.
(C) Would you please finish writing the book?
(D) I’ll help you carry the books to the library.
第14題：第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) I don’t like water sports.
(B) My mom doesn’t like flowers.
(C) No, thanks. My brother will do it for me.
(D) Yes, please. I really should drink more water.
第15題：第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) No, I was thinking about flying home soon.
(B) Yes, it’s beautiful over there in the summer.
(C) It’s OK, but I wouldn’t really recommend it.
(D) Well, it all depends on when you want to travel.
第16題：第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Honestly, I like them both.
(B) Trust me. You look perfect.
(C) This address is near a green space.
(D) Blue cheese is my favorite dressing.

【簡短對話】
第17題：第17題（簡短對話）
(A) Flying an airplane.
(B) Directing the traffic.
(C) Driving an automobile.
(D) Handling an emergency.
第18題：第18題（簡短對話）
(A) Take her shoes off.
(B) Wear her shoes inside.
(C) Go buy Japanese shoes.
(D) Wear more comfortable shoes.
第19題：第19題（簡短對話）
(A) The soup is homemade.
(B) The man is a great cook.
(C) The man is not very hungry.
(D) The woman is eager to try the soup.
第20題：第20題（簡短對話）
(A) Call Mr. Williams later.
(B) Make an excuse for him.
(C) Take a client out for lunch.
(D) Avoid giving him a new client.
第21題：第21題（簡短對話；第21、22題為題組）
(A) Her son.
(B) Her father.
(C) Her daughter.
(D) Her husband.
第22題：第22題（簡短對話；第21、22題為題組）
(A) She will buy another green teapot.
(B) She will tell her husband the truth.
(C) She does not mind losing the teapot.
(D) She does not love her husband much.
第23題：第23題（簡短對話；第23、24題為題組）
(A) He is going to open a new bakery in Tainan.
(B) He is not confident that his business idea will succeed.
(C) He has lost his interest in opening his own baking school.
(D) He will not seek professional assistance at a business school.
第24題：第24題（簡短對話；第23、24題為題組）
(A) Design courses for his baking school.
(B) Find a good location for his business.
(C) Attend classes on business management.
(D) Talk to his customers about creative baking.

【短文聽解】
第25題：第25、26題為題組（請先閱讀試題）
According to the talk, which of the following is true about the speaker?
(A) She is almost 20.
(B) She has just turned 19.
(C) She is going to be 19 soon.
(D) She has been 19 for six months.
第26題：第25、26題為題組（請先閱讀試題）
According to the talk, why didn’t the speaker go to Korea with her friends?
(A) She was not feeling well.
(B) A member of her family died.
(C) Her friends canceled the trip.
(D) She lost an important document.
第27題：第27、28題為題組（請先閱讀試題）
Which of the following is NOT discussed in the talk?
(A) How to apply sunscreen properly.
(B) How to store sunscreen products.
(C) How to wash off sunscreen after swimming.
(D) How to take good care of your skin in the sun.
第28題：第27、28題為題組（請先閱讀試題）
According to the talk, how often should you apply sunscreen?
(A) The more often, the better protected.
(B) About once every two to three hours.
(C) Depending on the quality of the sunscreen.
(D) More often than once every two to three hours.
第29題：第29、30題為題組（請先閱讀試題）
What is this talk mainly about?
(A) The proper daily amount of salt.
(B) The right kind of food for children.
(C) A new variety of salt on the market.
(D) A study about sleep done in the UK.
第30題：第29、30題為題組（請先閱讀試題）
According to the talk, which of the following is true?
(A) British people care a lot about their health and diet.
(B) Elderly people should avoid drinking water before bed.
(C) The study is about individuals eating too much junk food.
(D) Adults should not consume more than 6 grams of salt a day.
第31題：第31、32題為題組（請先閱讀試題）
Who is most likely the target audience of the talk?
(A) People who want to design footwear.
(B) People who want to appear in movies.
(C) People who want to make more money.
(D) People who want to look more fashionable.
第32題：第31、32題為題組（請先閱讀試題）
Which of the following is NOT suggested by the speaker?
(A) Put on a hat.
(B) Try the wrong shoes.
(C) Wear a pair of high heels.
(D) Mix big things with small things.

【長篇聽解】
第33題：第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______
(A) The man does not know what topic to choose.
(B) The woman is experienced in teaching writing.
(C) The woman knows the man’s strengths in writing.
(D) The man does not know what certain terms mean.
第34題：第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______
(A) It is a complete sentence.
(B) It is not an original sentence.
(C) It does not include an opinion.
(D) It has little to do with the topic.
第35題：第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______
(A) The weather was good.
(B) He went camping with friends.
(C) He did not have any homework.
(D) He had a great summer vacation.
第36題：第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______
(A) Getting a good grade.
(B) Adding a closing sentence.
(C) His writing being original.
(D) His vacation lasting longer.
第37題：第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems
(A) On a medical podcast.
(B) On a YouTube channel.
(C) On a live radio program.
(D) On a television commercial.
第38題：第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems
(A) Why fatty fish is nutritious.
(B) Why Vitamin D is important.
(C) How to get enough Vitamin D.
(D) How to increase exposure to sunshine.
第39題：第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems
(A) Beef.
(B) Salmon.
(C) Red beans.
(D) Mushrooms.
第40題：第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems
(A) Too much Vitamin D can lead to kidney problems.
(B) Teenagers can take in as much Vitamin D as they want.
(C) People over 70 need less Vitamin D than younger people.
(D) People should be exposed to sunshine at least 30 minutes every day.$r$, NULL, $r$normal$r$, 11, NULL::jsonb, $r${"example":11,"audioDurationSec":2625,"audioFile":"____11__1__14_g6hv.mp3","gradeScale":"A = 35+ correct; B = 25.5–34.5 correct; C = 11–25 correct; F = fewer than 11 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 35.00 題以上（含）, B 25.50 題以上（含）, C 11.00 題以上（含）, F 未滿 11.00 題）"}$r$::jsonb
WHERE NOT EXISTS (SELECT 1 FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 11);

-- Q1 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 1, $r$第1題（四幅圖片）$r$, $r$["/gsat-ex11-q1-a.jpg","/gsat-ex11-q1-b.jpg","/gsat-ex11-q1-c.jpg","/gsat-ex11-q1-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q2 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 2, $r$第2題（四幅圖片）$r$, $r$["/gsat-ex11-q2-a.jpg","/gsat-ex11-q2-b.jpg","/gsat-ex11-q2-c.jpg","/gsat-ex11-q2-d.jpg"]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q3 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 3, $r$第3題（四幅圖片）$r$, $r$["/gsat-ex11-q3-a.jpg","/gsat-ex11-q3-b.jpg","/gsat-ex11-q3-c.jpg","/gsat-ex11-q3-d.jpg"]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q4 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 4, $r$第4題（四幅圖片）$r$, $r$["/gsat-ex11-q4-a.jpg","/gsat-ex11-q4-b.jpg","/gsat-ex11-q4-c.jpg","/gsat-ex11-q4-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q5 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 5, $r$第5題（Picture 5：a bird feeding nestlings in a nest）$r$, $r$[]$r$::jsonb, $r$AC$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex11-q5.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q6 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 6, $r$第6題（Picture 6：a museum hall with Egyptian statues and visitors）$r$, $r$[]$r$::jsonb, $r$BD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex11-q6.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q7 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 7, $r$第7題（Picture 7：a slide: “Embarrassing Situations for Students during Online Classes” (#1 Family members always check on me. #2 I have a poor Internet connection. #3 Everyone in class can see my room. #4 I do not look good on the screen.)）$r$, $r$[]$r$::jsonb, $r$AD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex11-q7.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q8 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 8, $r$第8題（Picture 8：“Time Spent on Mobile Apps by Youngsters”, a bar chart (Social Media, Gaming, Lifestyle, Finance)）$r$, $r$[]$r$::jsonb, $r$AD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex11-q8.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q9 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 9, $r$第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["We’d better take our raincoats.","I have to wait another two hours.","It’s so crowded here this afternoon.","It all depends on how she’s feeling."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q10 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 10, $r$第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Just let go of my cat.","There’s no parking here.","Tell your dog to be quiet.","I don’t think they get along."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q11 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 11, $r$第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["You’re right. I need your help.","Sure, please fill out this form first.","No, I can’t. I’ve missed the deadline.","Sorry, the student dorm is already full."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q12 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 12, $r$第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Sure, I know a great Italian restaurant.","I hate to say no, but I can’t have visitors.","Sorry, I don’t have time to go over it tonight.","I’d love to, but I have an online meeting to attend."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q13 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 13, $r$第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["May I borrow it after you are done?","I’ll see what I can do about the book.","Would you please finish writing the book?","I’ll help you carry the books to the library."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q14 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 14, $r$第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["I don’t like water sports.","My mom doesn’t like flowers.","No, thanks. My brother will do it for me.","Yes, please. I really should drink more water."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q15 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 15, $r$第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["No, I was thinking about flying home soon.","Yes, it’s beautiful over there in the summer.","It’s OK, but I wouldn’t really recommend it.","Well, it all depends on when you want to travel."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q16 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 16, $r$第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Honestly, I like them both.","Trust me. You look perfect.","This address is near a green space.","Blue cheese is my favorite dressing."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q17 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 17, $r$第17題（簡短對話）$r$, $r$["Flying an airplane.","Directing the traffic.","Driving an automobile.","Handling an emergency."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q18 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 18, $r$第18題（簡短對話）$r$, $r$["Take her shoes off.","Wear her shoes inside.","Go buy Japanese shoes.","Wear more comfortable shoes."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q19 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 19, $r$第19題（簡短對話）$r$, $r$["The soup is homemade.","The man is a great cook.","The man is not very hungry.","The woman is eager to try the soup."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q20 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 20, $r$第20題（簡短對話）$r$, $r$["Call Mr. Williams later.","Make an excuse for him.","Take a client out for lunch.","Avoid giving him a new client."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q21 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 21, $r$第21題（簡短對話；第21、22題為題組）$r$, $r$["Her son.","Her father.","Her daughter.","Her husband."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q22 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 22, $r$第22題（簡短對話；第21、22題為題組）$r$, $r$["She will buy another green teapot.","She will tell her husband the truth.","She does not mind losing the teapot.","She does not love her husband much."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q23 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 23, $r$第23題（簡短對話；第23、24題為題組）$r$, $r$["He is going to open a new bakery in Tainan.","He is not confident that his business idea will succeed.","He has lost his interest in opening his own baking school.","He will not seek professional assistance at a business school."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q24 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 24, $r$第24題（簡短對話；第23、24題為題組）$r$, $r$["Design courses for his baking school.","Find a good location for his business.","Attend classes on business management.","Talk to his customers about creative baking."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q25 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 25, $r$第25、26題為題組（請先閱讀試題）
According to the talk, which of the following is true about the speaker?$r$, $r$["She is almost 20.","She has just turned 19.","She is going to be 19 soon.","She has been 19 for six months."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q26 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 26, $r$第25、26題為題組（請先閱讀試題）
According to the talk, why didn’t the speaker go to Korea with her friends?$r$, $r$["She was not feeling well.","A member of her family died.","Her friends canceled the trip.","She lost an important document."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q27 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 27, $r$第27、28題為題組（請先閱讀試題）
Which of the following is NOT discussed in the talk?$r$, $r$["How to apply sunscreen properly.","How to store sunscreen products.","How to wash off sunscreen after swimming.","How to take good care of your skin in the sun."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q28 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 28, $r$第27、28題為題組（請先閱讀試題）
According to the talk, how often should you apply sunscreen?$r$, $r$["The more often, the better protected.","About once every two to three hours.","Depending on the quality of the sunscreen.","More often than once every two to three hours."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q29 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 29, $r$第29、30題為題組（請先閱讀試題）
What is this talk mainly about?$r$, $r$["The proper daily amount of salt.","The right kind of food for children.","A new variety of salt on the market.","A study about sleep done in the UK."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q30 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 30, $r$第29、30題為題組（請先閱讀試題）
According to the talk, which of the following is true?$r$, $r$["British people care a lot about their health and diet.","Elderly people should avoid drinking water before bed.","The study is about individuals eating too much junk food.","Adults should not consume more than 6 grams of salt a day."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q31 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 31, $r$第31、32題為題組（請先閱讀試題）
Who is most likely the target audience of the talk?$r$, $r$["People who want to design footwear.","People who want to appear in movies.","People who want to make more money.","People who want to look more fashionable."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q32 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 32, $r$第31、32題為題組（請先閱讀試題）
Which of the following is NOT suggested by the speaker?$r$, $r$["Put on a hat.","Try the wrong shoes.","Wear a pair of high heels.","Mix big things with small things."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q33 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 33, $r$第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______$r$, $r$["The man does not know what topic to choose.","The woman is experienced in teaching writing.","The woman knows the man’s strengths in writing.","The man does not know what certain terms mean."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q34 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 34, $r$第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______$r$, $r$["It is a complete sentence.","It is not an original sentence.","It does not include an opinion.","It has little to do with the topic."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q35 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 35, $r$第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______$r$, $r$["The weather was good.","He went camping with friends.","He did not have any homework.","He had a great summer vacation."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q36 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 36, $r$第33至36題為題組（請先閱讀大綱或訊息，以及各題選項）
My Summer Vacation
Topic Sentence: ______
#1 The weather was ______
#2 ______
#3 ______
Concluding Sentence: I wish ______$r$, $r$["Getting a good grade.","Adding a closing sentence.","His writing being original.","His vacation lasting longer."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q37 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 37, $r$第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems$r$, $r$["On a medical podcast.","On a YouTube channel.","On a live radio program.","On a television commercial."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q38 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 38, $r$第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems$r$, $r$["Why fatty fish is nutritious.","Why Vitamin D is important.","How to get enough Vitamin D.","How to increase exposure to sunshine."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q39 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 39, $r$第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems$r$, $r$["Beef.","Salmon.","Red beans.","Mushrooms."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q40 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid, 40, $r$第37至40題為題組（請先閱讀大綱或訊息，以及各題選項）
Notes on “Health for Teens”
Sources of Vitamin D
• Exposure to the sun: ______ minutes, 3 times a week
• Food: Fatty ______; 3 ounces of ______; 450 international units (IU)
• Other sources: egg yolks, ______, liver, and ______
Proper amount of Vitamin D
• For people ages 1-70: ______ IU
• For people over 70: ______ IU
Problems with too much Vitamin D
• Thirst, vomiting, and ______ problems$r$, $r$["Too much Vitamin D can lead to kidney problems.","Teenagers can take in as much Vitamin D as they want.","People over 70 need less Vitamin D than younger people.","People should be exposed to sunshine at least 30 minutes every day."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex11-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- AUDIO UPLOAD (Wei, browser step — run ONLY after uploading the mp3 to the private Vercel Blob store):
-- 1. Vercel dashboard → Storage → Blob → upload ____11__1__14_g6hv.mp3
-- 2. Copy the Blob URL it returns (https://....public.blob.vercel-storage.com/....mp3)
-- 3. Run this UPDATE with that URL in place of 'BLOB_URL_HERE':
-- UPDATE listening_sets SET audio_url = 'BLOB_URL_HERE' WHERE zone = 'gsat' AND part = '1' AND sort_order = 11;

-- Verification (read-only): expect 1 set and 40 questions for this example.
SELECT (SELECT count(*) FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 11) AS sets, (SELECT count(*) FROM listening_questions WHERE set_id = $r$63b4181c-bac3-55ee-995b-278e197cd19a$r$::uuid) AS questions;
