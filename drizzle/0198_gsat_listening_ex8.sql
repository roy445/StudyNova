-- 高中英語聽力測驗試題示例 8（高中英語聽力測驗試題示例 8）：
-- 40 questions (single 36, multiple-pick-2 4), 16 questions need a picture (Q1-8 + any chart/outline).
-- Source: Wei's files 08.pdf (paper), 8-____01.pdf (reference answers), ______8_11_uy9e.mp3 (audio, 2610 sec).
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
-- GRADE SCALE (from the key): A = 36+ correct; B = 27–35 correct; C = 13–26 correct; F = fewer than 13 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 36.00 題以上（含）, B 27.00 題以上（含）, C 13.00 題以上（含）, F 未滿 13.00 題）
-- IDEMPOTENCY: set guarded on (zone, part, sort_order); questions ON CONFLICT (set_id, q_index) DO NOTHING.
--   Safe to rerun; second run changes nothing. Run the audio UPDATE only after the Blob upload.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a library/bookstore with bookshelves and armchairs; (B) a kitchen with an island and stools; (C) a café with tables and chairs by a window; (D) a classroom with desks and chairs.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a teacup on a saucer; (B) a mug printed “You are my cup of tea”; (C) a mug printed “I Love Latte”; (D) a teacup next to a round “I LOVE TEA” coaster.
-- FLAG: Option D is a composite of two embedded images (a teacup and an “I LOVE TEA” coaster) plus the printed frame; the image is a crop of the rendered page.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) cars racing on a track; (B) cyclists racing on a track; (C) horses racing with jockeys; (D) skiers racing down a slope.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a “City Center Hotel Guest Elevator” directory (Rooftop – Pool; 7F – Fitness Center; 4F – Café; 3F – Restaurant; 2F – Meeting Room/Business Center); (B) a “City Center Hotel Guest Elevator” directory (Rooftop – Fitness Center; 7F – Pool; 4F – Café; 3F – Restaurant; 2F – Meeting Room/Business Center); (C) a “City Center Hotel Guest Elevator” directory (Rooftop – Pool; 7F – Fitness Center; 4F – Meeting Room/Business Center; 3F – Restaurant; 2F – Café); (D) a “City Center Hotel Guest Elevator” directory (Rooftop – Fitness Center; 7F – Pool; 4F – Meeting Room/Business Center; 3F – Restaurant; 2F – Café).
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
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart/outline above is the material to use while listening; it is also saved as gsat-ex8-q37-40-outline.jpg.

-- Listening set (one row per example).
INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order, segments, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, $r$gsat$r$, $r$1$r$, $r$高中英語聽力測驗試題示例 8$r$, $r$高中英語聽力測驗試題示例 8（試卷文字版；播音內容在音檔中）

【圖片聽解】
第1題：第1題（四幅圖片）
(A) gsat-ex8-q1-a.jpg
(B) gsat-ex8-q1-b.jpg
(C) gsat-ex8-q1-c.jpg
(D) gsat-ex8-q1-d.jpg
第2題：第2題（四幅圖片）
(A) gsat-ex8-q2-a.jpg
(B) gsat-ex8-q2-b.jpg
(C) gsat-ex8-q2-c.jpg
(D) gsat-ex8-q2-d.jpg
第3題：第3題（四幅圖片）
(A) gsat-ex8-q3-a.jpg
(B) gsat-ex8-q3-b.jpg
(C) gsat-ex8-q3-c.jpg
(D) gsat-ex8-q3-d.jpg
第4題：第4題（四幅圖片）
(A) gsat-ex8-q4-a.jpg
(B) gsat-ex8-q4-b.jpg
(C) gsat-ex8-q4-c.jpg
(D) gsat-ex8-q4-d.jpg
第5題：第5題（Picture 5：an astronaut on the moon, with a second astronaut and a child in a toy lunar rover）
第6題：第6題（Picture 6：an arched stone bridge over water with boats and a waterside building）
第7題：第7題（Picture 7：“David’s Schedule Last Week”, a schedule table for Monday and Tuesday）
第8題：第8題（Picture 8：“Average Age of Taiwanese People Getting Married 2013–2020”, a line chart for men and women）

【對答】
第9題：第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Sorry, but I’m not thirsty right now.
(B) Sorry, could I have my coffee black?
(C) Sorry, we only sell instant coffee here.
(D) Sorry, but could you please do that outside?
第10題：第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) But that leather jacket is so nice.
(B) Oh no! I forgot my wallet at home.
(C) I agree! It’s really pricey for a wallet.
(D) I think it’s better to leave it outside.
第11題：第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) They should be taken after meals.
(B) You should have taken your doctor’s advice.
(C) The yellow ones should be taken with caution.
(D) These pills should be taken with plenty of water.
第12題：第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Don’t be so crazy about video games.
(B) Stop getting yourself so tired from work.
(C) You should have gotten up earlier for work.
(D) You’d better complain about it before it gets worse.
第13題：第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) But I don’t think I was invited.
(B) But heavy rain is in the forecast.
(C) I can help you take it to the park.
(D) I recommend that you apply for it.
第14題：第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Thanks, but I’d rather stand.
(B) Yes, I’m feeling a little lonely.
(C) No, I need to write a long essay.
(D) Sorry, I can’t see why you need the seat.
第15題：第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) No wonder it’s still open.
(B) It’s hard to park in the dark.
(C) I guess it closes at midnight.
(D) You can’t park your car here.
第16題：第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Consider moving out of this apartment if you have a choice.
(B) It’s not at the moment, but the owner is willing to install one.
(C) It’s pretty cool that your apartment building has a huge basement.
(D) The department store is good, but it’s too expensive to shop there.

【簡短對話】
第17題：第17題（簡短對話）
(A) The woman will play tennis with the man this weekend.
(B) The woman wants to prepare herself to face a challenge.
(C) The man thinks climbing Jade Mountain is too dangerous.
(D) The man will climb the mountain with the woman next month.
第18題：第18題（簡短對話）
(A) Doctor and patient.
(B) Driver and passenger.
(C) Police officer and witness.
(D) Interviewer and job seeker.
第19題：第19題（簡短對話）
(A) Whether the man is doing something illegal.
(B) Whether the man will give her some advice.
(C) How the man will get back to the United States.
(D) How they can get the government’s permission.
第20題：第20題（簡短對話）
(A) He slept well last night.
(B) He killed something in his biology class.
(C) He is having a hard time in one of his classes.
(D) He is asking the teacher for help with the report.
第21題：第21題（簡短對話；第21、22題為題組）
(A) Police officer and witness.
(B) Hotel receptionist and guest.
(C) City-tour bus driver and tourist.
(D) Customer service staff and passenger.
第22題：第22題（簡短對話；第21、22題為題組）
(A) Take her home.
(B) Pick her up later.
(C) Get her lost item back.
(D) Give her the driver’s name.
第23題：第23題（簡短對話；第23、24題為題組）
(A) He has a problem with the service.
(B) The Commonwealth Bank is better.
(C) The bank needs more business days.
(D) He is moving away from Hong Kong.
第24題：第24題（簡短對話；第23、24題為題組）
(A) Only ten minutes.
(B) Less than one week.
(C) About ten working days.
(D) Approximately one month.

【短文聽解】
第25題：第25、26題為題組（請先閱讀試題）
What is this report mainly about?
(A) Ways to encourage children to exercise.
(B) Danger of playing in an open field for children.
(C) Success in helping children control their weight.
(D) Reasons to grow fruits and vegetables by children.
第26題：第25、26題為題組（請先閱讀試題）
At the end of the report, what is mentioned about the number of children who eat healthily?
(A) It has been cut in half.
(B) It has gone up slightly.
(C) It has suffered a slight decrease.
(D) It has increased by more than half.
第27題：第27、28題為題組（請先閱讀試題）
What is the talk mainly about?
(A) Tips for doing volunteer work.
(B) A unique volunteer experience.
(C) Becoming a Buddhist in Myanmar.
(D) Introducing the beauty of Myanmar.
第28題：第27、28題為題組（請先閱讀試題）
Which of the following is NOT mentioned by the speaker about Myanmar?
(A) The food is sour and spicy.
(B) Buddhism is the main religion.
(C) There are beautiful places to visit.
(D) Local people enjoy different lifestyles.
第29題：第29、30題為題組（請先閱讀試題）
According to the report, who takes the PISA tests?
(A) Only 15-year-old students.
(B) Only high-achieving students.
(C) Only high school students in Asia and Europe.
(D) Only top-ranked students from 25 selected countries.
第30題：第29、30題為題組（請先閱讀試題）
According to the report, which of the following is true about the PISA test results in 2015?
(A) Singapore achieved the top rank in math.
(B) American students ranked high in science.
(C) No Asian countries got into the top ten in reading.
(D) The top five countries in science were all in Europe.
第31題：第31、32題為題組（請先閱讀試題）
According to the talk, how were the top children’s books selected?
(A) By surveying book critics.
(B) Based on a vote of publishers.
(C) Based on the speaker’s opinion.
(D) By asking authors of children’s books.
第32題：第31、32題為題組（請先閱讀試題）
According to the talk, which of the following is true about the top three children’s books?
(A) Charlotte’s Web turns out to be the third best book.
(B) Where The Wild Things Are is the best book of all time.
(C) The best book describes a friendship between a spider and a pig.
(D) The second best book is about a boy sent to bed without any dinner.

【長篇聽解】
第33題：第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.
(A) She thinks it is time to make a plan.
(B) She wants to create a new lifestyle.
(C) She thinks that summer is too long.
(D) She wants to get the man to join her.
第34題：第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.
(A) Think more positively.
(B) Talk to parents more.
(C) Drink more bubble tea.
(D) Eat more fruits and vegetables.
第35題：第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.
(A) Read books.
(B) Go shopping.
(C) Share things she enjoys.
(D) Go for a walk with them.
第36題：第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.
(A) Make a to-do list.
(B) Rearrange furniture.
(C) Talk to their parents.
(D) Throw away useless stuff.
第37題：第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.
(A) Energy-efficient home appliances.
(B) Reasons for saving energy and water.
(C) Using hot running water to wash dishes.
(D) Being eco-friendly when washing dishes.
第38題：第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.
(A) Washing dishes by hand will save more water.
(B) Using a dishwasher can save 230 hours of time.
(C) Using a dishwasher reduces water consumption by 72%.
(D) Washing dishes by hand and with hot water is most eco-friendly.
第39題：第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.
(A) Soak your dishes before rinsing them.
(B) Try washing your dishes in hot water.
(C) Fill your dishwasher before using it.
(D) Rinse your dishes before washing them.
第40題：第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.
(A) Unsure.
(B) Neutral.
(C) Negative.
(D) Encouraging.$r$, NULL, $r$normal$r$, 8, NULL::jsonb, $r${"example":8,"audioDurationSec":2610,"audioFile":"______8_11_uy9e.mp3","gradeScale":"A = 36+ correct; B = 27–35 correct; C = 13–26 correct; F = fewer than 13 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 36.00 題以上（含）, B 27.00 題以上（含）, C 13.00 題以上（含）, F 未滿 13.00 題）"}$r$::jsonb
WHERE NOT EXISTS (SELECT 1 FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 8);

-- Q1 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 1, $r$第1題（四幅圖片）$r$, $r$["/gsat-ex8-q1-a.jpg","/gsat-ex8-q1-b.jpg","/gsat-ex8-q1-c.jpg","/gsat-ex8-q1-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q2 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 2, $r$第2題（四幅圖片）$r$, $r$["/gsat-ex8-q2-a.jpg","/gsat-ex8-q2-b.jpg","/gsat-ex8-q2-c.jpg","/gsat-ex8-q2-d.jpg"]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q3 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 3, $r$第3題（四幅圖片）$r$, $r$["/gsat-ex8-q3-a.jpg","/gsat-ex8-q3-b.jpg","/gsat-ex8-q3-c.jpg","/gsat-ex8-q3-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q4 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 4, $r$第4題（四幅圖片）$r$, $r$["/gsat-ex8-q4-a.jpg","/gsat-ex8-q4-b.jpg","/gsat-ex8-q4-c.jpg","/gsat-ex8-q4-d.jpg"]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q5 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 5, $r$第5題（Picture 5：an astronaut on the moon, with a second astronaut and a child in a toy lunar rover）$r$, $r$[]$r$::jsonb, $r$BD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex8-q5.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q6 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 6, $r$第6題（Picture 6：an arched stone bridge over water with boats and a waterside building）$r$, $r$[]$r$::jsonb, $r$AB$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex8-q6.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q7 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 7, $r$第7題（Picture 7：“David’s Schedule Last Week”, a schedule table for Monday and Tuesday）$r$, $r$[]$r$::jsonb, $r$AC$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex8-q7.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q8 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 8, $r$第8題（Picture 8：“Average Age of Taiwanese People Getting Married 2013–2020”, a line chart for men and women）$r$, $r$[]$r$::jsonb, $r$AB$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex8-q8.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q9 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 9, $r$第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Sorry, but I’m not thirsty right now.","Sorry, could I have my coffee black?","Sorry, we only sell instant coffee here.","Sorry, but could you please do that outside?"]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q10 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 10, $r$第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["But that leather jacket is so nice.","Oh no! I forgot my wallet at home.","I agree! It’s really pricey for a wallet.","I think it’s better to leave it outside."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q11 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 11, $r$第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["They should be taken after meals.","You should have taken your doctor’s advice.","The yellow ones should be taken with caution.","These pills should be taken with plenty of water."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q12 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 12, $r$第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Don’t be so crazy about video games.","Stop getting yourself so tired from work.","You should have gotten up earlier for work.","You’d better complain about it before it gets worse."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q13 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 13, $r$第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["But I don’t think I was invited.","But heavy rain is in the forecast.","I can help you take it to the park.","I recommend that you apply for it."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q14 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 14, $r$第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Thanks, but I’d rather stand.","Yes, I’m feeling a little lonely.","No, I need to write a long essay.","Sorry, I can’t see why you need the seat."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q15 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 15, $r$第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["No wonder it’s still open.","It’s hard to park in the dark.","I guess it closes at midnight.","You can’t park your car here."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q16 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 16, $r$第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Consider moving out of this apartment if you have a choice.","It’s not at the moment, but the owner is willing to install one.","It’s pretty cool that your apartment building has a huge basement.","The department store is good, but it’s too expensive to shop there."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q17 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 17, $r$第17題（簡短對話）$r$, $r$["The woman will play tennis with the man this weekend.","The woman wants to prepare herself to face a challenge.","The man thinks climbing Jade Mountain is too dangerous.","The man will climb the mountain with the woman next month."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q18 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 18, $r$第18題（簡短對話）$r$, $r$["Doctor and patient.","Driver and passenger.","Police officer and witness.","Interviewer and job seeker."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q19 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 19, $r$第19題（簡短對話）$r$, $r$["Whether the man is doing something illegal.","Whether the man will give her some advice.","How the man will get back to the United States.","How they can get the government’s permission."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q20 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 20, $r$第20題（簡短對話）$r$, $r$["He slept well last night.","He killed something in his biology class.","He is having a hard time in one of his classes.","He is asking the teacher for help with the report."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q21 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 21, $r$第21題（簡短對話；第21、22題為題組）$r$, $r$["Police officer and witness.","Hotel receptionist and guest.","City-tour bus driver and tourist.","Customer service staff and passenger."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q22 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 22, $r$第22題（簡短對話；第21、22題為題組）$r$, $r$["Take her home.","Pick her up later.","Get her lost item back.","Give her the driver’s name."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q23 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 23, $r$第23題（簡短對話；第23、24題為題組）$r$, $r$["He has a problem with the service.","The Commonwealth Bank is better.","The bank needs more business days.","He is moving away from Hong Kong."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q24 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 24, $r$第24題（簡短對話；第23、24題為題組）$r$, $r$["Only ten minutes.","Less than one week.","About ten working days.","Approximately one month."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q25 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 25, $r$第25、26題為題組（請先閱讀試題）
What is this report mainly about?$r$, $r$["Ways to encourage children to exercise.","Danger of playing in an open field for children.","Success in helping children control their weight.","Reasons to grow fruits and vegetables by children."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q26 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 26, $r$第25、26題為題組（請先閱讀試題）
At the end of the report, what is mentioned about the number of children who eat healthily?$r$, $r$["It has been cut in half.","It has gone up slightly.","It has suffered a slight decrease.","It has increased by more than half."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q27 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 27, $r$第27、28題為題組（請先閱讀試題）
What is the talk mainly about?$r$, $r$["Tips for doing volunteer work.","A unique volunteer experience.","Becoming a Buddhist in Myanmar.","Introducing the beauty of Myanmar."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q28 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 28, $r$第27、28題為題組（請先閱讀試題）
Which of the following is NOT mentioned by the speaker about Myanmar?$r$, $r$["The food is sour and spicy.","Buddhism is the main religion.","There are beautiful places to visit.","Local people enjoy different lifestyles."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q29 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 29, $r$第29、30題為題組（請先閱讀試題）
According to the report, who takes the PISA tests?$r$, $r$["Only 15-year-old students.","Only high-achieving students.","Only high school students in Asia and Europe.","Only top-ranked students from 25 selected countries."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q30 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 30, $r$第29、30題為題組（請先閱讀試題）
According to the report, which of the following is true about the PISA test results in 2015?$r$, $r$["Singapore achieved the top rank in math.","American students ranked high in science.","No Asian countries got into the top ten in reading.","The top five countries in science were all in Europe."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q31 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 31, $r$第31、32題為題組（請先閱讀試題）
According to the talk, how were the top children’s books selected?$r$, $r$["By surveying book critics.","Based on a vote of publishers.","Based on the speaker’s opinion.","By asking authors of children’s books."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q32 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 32, $r$第31、32題為題組（請先閱讀試題）
According to the talk, which of the following is true about the top three children’s books?$r$, $r$["Charlotte’s Web turns out to be the third best book.","Where The Wild Things Are is the best book of all time.","The best book describes a friendship between a spider and a pig.","The second best book is about a boy sent to bed without any dinner."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q33 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 33, $r$第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.$r$, $r$["She thinks it is time to make a plan.","She wants to create a new lifestyle.","She thinks that summer is too long.","She wants to get the man to join her."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q34 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 34, $r$第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.$r$, $r$["Think more positively.","Talk to parents more.","Drink more bubble tea.","Eat more fruits and vegetables."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q35 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 35, $r$第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.$r$, $r$["Read books.","Go shopping.","Share things she enjoys.","Go for a walk with them."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q36 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 36, $r$第33至36題為題組（請先閱讀圖表及各題選項）
THINGS TO START DOING IN SUMMER
Female: Drink more water; Go for a walk every day; Think ______; Enjoy little things; ______ things (and stop buying stuff).
Male: Eat more ______; Go to bed earlier; ______; Talk to ______ twice a week; Clean up bedroom.$r$, $r$["Make a to-do list.","Rearrange furniture.","Talk to their parents.","Throw away useless stuff."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q37 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 37, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.$r$, $r$["Energy-efficient home appliances.","Reasons for saving energy and water.","Using hot running water to wash dishes.","Being eco-friendly when washing dishes."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q38 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 38, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.$r$, $r$["Washing dishes by hand will save more water.","Using a dishwasher can save 230 hours of time.","Using a dishwasher reduces water consumption by 72%.","Washing dishes by hand and with hot water is most eco-friendly."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q39 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 39, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.$r$, $r$["Soak your dishes before rinsing them.","Try washing your dishes in hot water.","Fill your dishwasher before using it.","Rinse your dishes before washing them."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q40 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid, 40, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Outline — My Notes
1. Using a dishwasher: save 5,000 gallons of water; save ______ of personal time; reduce ______ by ______.
2. Washing dishes by hand: leave dishes to soak; soaking can cut about 666 kg of ______; try not to use ______.$r$, $r$["Unsure.","Neutral.","Negative.","Encouraging."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex8-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- AUDIO UPLOAD (Wei, browser step — run ONLY after uploading the mp3 to the private Vercel Blob store):
-- 1. Vercel dashboard → Storage → Blob → upload ______8_11_uy9e.mp3
-- 2. Copy the Blob URL it returns (https://....public.blob.vercel-storage.com/....mp3)
-- 3. Run this UPDATE with that URL in place of 'BLOB_URL_HERE':
-- UPDATE listening_sets SET audio_url = 'BLOB_URL_HERE' WHERE zone = 'gsat' AND part = '1' AND sort_order = 8;

-- Verification (read-only): expect 1 set and 40 questions for this example.
SELECT (SELECT count(*) FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 8) AS sets, (SELECT count(*) FROM listening_questions WHERE set_id = $r$f70d2db7-cea2-5c37-a9ea-18716db6f57b$r$::uuid) AS questions;
