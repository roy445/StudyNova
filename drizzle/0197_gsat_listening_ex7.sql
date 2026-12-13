-- 高中英語聽力測驗試題示例 7（高中英語聽力測驗試題示例 7）：
-- 40 questions (single 36, multiple-pick-2 4), 16 questions need a picture (Q1-8 + any chart/outline).
-- Source: Wei's files 07-.pdf (paper), 7-.pdf (reference answers), 7-.mp3 (audio, 2598 sec).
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
-- FLAG: Option pictures (verified by viewing the extracted images): (A) Green Clean Shampoo bottle; (B) Green Clean Facial Foam tube; (C) Green Clean laundry detergent bottle; (D) Green Clean Tooth Powder jar.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): (A) a waterfall; (B) a city view through trees; (C) stone steps on a trail; (D) a playground slide and climbing wall.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Option pictures (verified by viewing the extracted images): National Museum “Egyptian Mummies” posters, Sep 15 - Nov 30, Tickets on Sale — (A) 30% off thru Oct 31; (B) 40% off thru Oct 31; (C) 30% off thru Oct 30; (D) 40% off thru Oct 30.
-- FLAG: The spoken question is in the audio only; the paper prints only the four pictures.
-- FLAG: Each option is a pair of products with percentages (Regular / Sugar-free): (A) Coca-Cola cans, 80% / 60%; (B) Lipton Pesca Tea cans, 60% / 80%; (C) Airwaves and Wrigley’s Doublemint gum, 60% / 80%; (D) GO Energy and HYP protein bars, 80% / 60%. Because each option is a composite of two product photos plus printed percentages and labels, the option images are crops of the printed page (verified by viewing) rather than single extracted images.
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
-- FLAG: The printed chart above (Perfect Pet Questionnaire) is the outline to use while listening; it is also saved as gsat-ex7-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart above (Perfect Pet Questionnaire) is the outline to use while listening; it is also saved as gsat-ex7-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart above (Perfect Pet Questionnaire) is the outline to use while listening; it is also saved as gsat-ex7-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed chart above (Perfect Pet Questionnaire) is the outline to use while listening; it is also saved as gsat-ex7-q33-36-chart.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed outline above (Tony’s Tabata Training Center) is the outline to use while listening; it is also saved as gsat-ex7-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed outline above (Tony’s Tabata Training Center) is the outline to use while listening; it is also saved as gsat-ex7-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed outline above (Tony’s Tabata Training Center) is the outline to use while listening; it is also saved as gsat-ex7-q37-40-outline.jpg.
-- FLAG: The question itself is spoken in the audio only; it is not printed in the paper.
-- FLAG: The printed outline above (Tony’s Tabata Training Center) is the outline to use while listening; it is also saved as gsat-ex7-q37-40-outline.jpg.

-- Listening set (one row per example).
INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order, segments, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, $r$gsat$r$, $r$1$r$, $r$高中英語聽力測驗試題示例 7$r$, $r$高中英語聽力測驗試題示例 7（試卷文字版；播音內容在音檔中）

【圖片聽解】
第1題：第1題（四幅圖片）
(A) gsat-ex7-q1-a.jpg
(B) gsat-ex7-q1-b.jpg
(C) gsat-ex7-q1-c.jpg
(D) gsat-ex7-q1-d.jpg
第2題：第2題（四幅圖片）
(A) gsat-ex7-q2-a.jpg
(B) gsat-ex7-q2-b.jpg
(C) gsat-ex7-q2-c.jpg
(D) gsat-ex7-q2-d.jpg
第3題：第3題（四幅圖片）
(A) gsat-ex7-q3-a.jpg
(B) gsat-ex7-q3-b.jpg
(C) gsat-ex7-q3-c.jpg
(D) gsat-ex7-q3-d.jpg
第4題：第4題（四幅圖片）
(A) gsat-ex7-q4-a.png
(B) gsat-ex7-q4-b.png
(C) gsat-ex7-q4-c.png
(D) gsat-ex7-q4-d.png
第5題：第5題（Picture 5：舞台上表演的樂團，台下有觀眾）
第6題：第6題（Picture 6：教室／集會場景，張貼禁菸標誌）
第7題：第7題（Picture 7：長條圖「The Top Five Dream Jobs（A survey conducted at St. John’s College）」，Shop Owner 93、Scientist 80、Lawyer 75、Artist 60、Pilot 50）
第8題：第8題（Picture 8：航班出發看板「Flight Departures」，Current Time: 18:05）

【對答】
第9題：第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Yes, it’s my pleasure.
(B) Yes. Please come with me.
(C) Yes, thank you for staying with us.
(D) Yes. I’d like to book a room for two.
第10題：第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) That’s terrible. I’ll keep it in my locker.
(B) That’s awful! Has he reported it to the police?
(C) That’s great. We can get a discount with our student IDs.
(D) That’s a job well done. Shouldn’t we give him credit for that?
第11題：第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Why not watch a good comedy?
(B) I can watch movies with my friends.
(C) Are you a cheerleader for the football team?
(D) I heard the store on the corner closed down.
第12題：第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Sorry, I should have turned it off.
(B) Great! I’ll ring you as soon as I can.
(C) Gee! I can’t believe the battery is dead.
(D) Well, I don’t think I’ll ever forgive you.
第13題：第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) No problem. I’m free after 5:30 every day.
(B) Sure. It was my pleasure to be of assistance.
(C) Never mind. Dinner will be ready in a minute.
(D) Right. Don’t put off your assignment until tomorrow.
第14題：第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Sorry, I’m new here.
(B) Yes, I bought them yesterday.
(C) Great, I’m glad you like them.
(D) No, I don’t see a public phone nearby.
第15題：第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) My teacher has high expectations of me.
(B) Only if you promise me this is the last time.
(C) I’d be more than happy to take Matt home.
(D) I don’t think I’ll ever please my math teacher.
第16題：第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）
(A) Maybe it’s just your imagination.
(B) We need to create a win-win situation.
(C) Of course. The ceremony was a success.
(D) I’m not surprised. Many people felt the same way.

【簡短對話】
第17題：第17題（簡短對話）
(A) How to handle a problem.
(B) How to cheer up a friend.
(C) How to make adults happy.
(D) How to improve parenting skills.
第18題：第18題（簡短對話）
(A) Excited.
(B) Worried.
(C) Annoyed.
(D) Relieved.
第19題：第19題（簡短對話）
(A) Get work experience.
(B) Apply for a tough job.
(C) Make wise career choices.
(D) Fill out college applications.
第20題：第20題（簡短對話）
(A) Its beautiful gardens.
(B) Its great variety of plants.
(C) The smelly fish in the garden.
(D) The largest flower in the world.
第21題：第21題（簡短對話；第21、22題為題組）
(A) He is old.
(B) He is wealthy.
(C) He does not like cooking.
(D) He does not like Christmas.
第22題：第22題（簡短對話；第21、22題為題組）
(A) An expensive gift.
(B) Everything he needs.
(C) A unique experience.
(D) Solving all his problems.
第23題：第23題（簡短對話；第23、24題為題組）
(A) Potential damage to the ocean.
(B) Scientists who study outer space.
(C) Flying rocks in space hitting the Earth.
(D) The public’s worries about the future of the planet.
第24題：第24題（簡短對話；第23、24題為題組）
(A) Every 10 years.
(B) Every 26 years.
(C) Every 100 years.
(D) Every 2,000 years.

【短文聽解】
第25題：第25、26題為題組（請先閱讀試題）
What is NOT mentioned as a reason why the speaker likes cooking?
(A) He can be a creative cook.
(B) He finds pleasure in cooking.
(C) He can invite friends over for dinner.
(D) He can explore different cooking styles.
第26題：第25、26題為題組（請先閱讀試題）
According to the talk, what does the speaker think about washing dishes?
(A) It is relaxing.
(B) It is a house chore.
(C) It is as fun as cooking.
(D) It is like an experiment.
第27題：第27、28題為題組（請先閱讀試題）
What claim is made at the beginning of this talk?
(A) Personality tests are losing their popularity.
(B) Personality tests have become very accurate.
(C) Most people have taken at least one personality test.
(D) Almost everyone is interested in learning about their own personality.
第28題：第27、28題為題組（請先閱讀試題）
According to the talk, what does choosing red roses in the personality test mean?
(A) You love your boyfriend or girlfriend.
(B) You expect your relationship to end soon.
(C) You expect to give more in relationships.
(D) You give too much to your boyfriend or girlfriend.
第29題：第29、30題為題組（請先閱讀試題）
What is the report mainly about?
(A) Preventing diseases in plants.
(B) Growing plants in the right season.
(C) Removing fallen leaves on the ground.
(D) Cutting parts of a plant to make it healthier.
第30題：第29、30題為題組（請先閱讀試題）
According to Dr. Welsh, which of the following is true?
(A) Nature knows best about pruning.
(B) Pruning is necessary all year round.
(C) The best time for pruning is late spring.
(D) Fertilizers should be used after pruning.
第31題：第31、32題為題組（請先閱讀試題）
What is the story mainly about?
(A) Falling asleep on an airplane.
(B) A once-in-a-lifetime job offer.
(C) A scared-to-death flying experience.
(D) The dangers of working as a flight attendant.
第32題：第31、32題為題組（請先閱讀試題）
According to the story, which of the following happened during the incident?
(A) The flight attendants were crying for help.
(B) The plane was flying over the Pacific Ocean.
(C) The guy next to the speaker was sound asleep.
(D) The plane fell several times in the middle of the night.

【長篇聽解】
第33題：第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.
(A) For a few days.
(B) Ever since they first met.
(C) They last talked about it yesterday.
(D) They have never discussed it until now.
第34題：第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.
(A) To keep them company.
(B) To play with their children.
(C) To show their responsibility.
(D) To help them guard the house.
第35題：第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.
(A) They prefer to have a large pet.
(B) They will take good care of their pet.
(C) They will spend $60 a month on their pet.
(D) They both had pets when they were younger.
第36題：第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.
(A) Any pet is good for the couple.
(B) The couple should not keep a pet.
(C) A rabbit will be a good choice for the couple.
(D) It shows that a dog is a good match for the couple.
第37題：第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________
(A) To promote a new diet plan.
(B) To advertise a workout method.
(C) To discuss the pros and cons of Tabata.
(D) To compare different kinds of sports moves.
第38題：第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________
(A) From its inventor.
(B) From a move in skating.
(C) From an Olympic athlete.
(D) From its short-term effect.
第39題：第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________
(A) It improves memory.
(B) It increases energy levels.
(C) It relieves stress and anxiety.
(D) It burns calories and builds muscles.
第40題：第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________
(A) Jumping.
(B) Running.
(C) Lifting weights.
(D) Doing push-ups.$r$, NULL, $r$normal$r$, 7, NULL::jsonb, $r${"example":7,"audioDurationSec":2598,"audioFile":"7-.mp3","gradeScale":"A = 36+ correct; B = 27–35 correct; C = 13–26 correct; F = fewer than 13 correct (applies to this paper only; 等級說明 from the reference-answer PDF: A 答對題數 36.00 題以上（含）, B 27.00 題以上（含）, C 13.00 題以上（含）, F 未滿 13.00 題）"}$r$::jsonb
WHERE NOT EXISTS (SELECT 1 FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 7);

-- Q1 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 1, $r$第1題（四幅圖片）$r$, $r$["/gsat-ex7-q1-a.jpg","/gsat-ex7-q1-b.jpg","/gsat-ex7-q1-c.jpg","/gsat-ex7-q1-d.jpg"]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q2 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 2, $r$第2題（四幅圖片）$r$, $r$["/gsat-ex7-q2-a.jpg","/gsat-ex7-q2-b.jpg","/gsat-ex7-q2-c.jpg","/gsat-ex7-q2-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q3 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 3, $r$第3題（四幅圖片）$r$, $r$["/gsat-ex7-q3-a.jpg","/gsat-ex7-q3-b.jpg","/gsat-ex7-q3-c.jpg","/gsat-ex7-q3-d.jpg"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q4 (圖片聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 4, $r$第4題（四幅圖片）$r$, $r$["/gsat-ex7-q4-a.png","/gsat-ex7-q4-b.png","/gsat-ex7-q4-c.png","/gsat-ex7-q4-d.png"]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"圖片聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q5 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 5, $r$第5題（Picture 5：舞台上表演的樂團，台下有觀眾）$r$, $r$[]$r$::jsonb, $r$AB$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex7-q5.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q6 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 6, $r$第6題（Picture 6：教室／集會場景，張貼禁菸標誌）$r$, $r$[]$r$::jsonb, $r$AB$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex7-q6.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q7 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 7, $r$第7題（Picture 7：長條圖「The Top Five Dream Jobs（A survey conducted at St. John’s College）」，Shop Owner 93、Scientist 80、Lawyer 75、Artist 60、Pilot 50）$r$, $r$[]$r$::jsonb, $r$AD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex7-q7.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q8 (圖片聽解, multiple)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 8, $r$第8題（Picture 8：航班出發看板「Flight Departures」，Current Time: 18:05）$r$, $r$[]$r$::jsonb, $r$BD$r$, $r$$r$, $r${"part":"圖片聽解","type":"multiple","questionImage":"/gsat-ex7-q8.jpg","optionsSpoken":true}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q9 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 9, $r$第9題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Yes, it’s my pleasure.","Yes. Please come with me.","Yes, thank you for staying with us.","Yes. I’d like to book a room for two."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q10 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 10, $r$第10題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["That’s terrible. I’ll keep it in my locker.","That’s awful! Has he reported it to the police?","That’s great. We can get a discount with our student IDs.","That’s a job well done. Shouldn’t we give him credit for that?"]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q11 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 11, $r$第11題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Why not watch a good comedy?","I can watch movies with my friends.","Are you a cheerleader for the football team?","I heard the store on the corner closed down."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q12 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 12, $r$第12題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Sorry, I should have turned it off.","Great! I’ll ring you as soon as I can.","Gee! I can’t believe the battery is dead.","Well, I don’t think I’ll ever forgive you."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q13 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 13, $r$第13題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["No problem. I’m free after 5:30 every day.","Sure. It was my pleasure to be of assistance.","Never mind. Dinner will be ready in a minute.","Right. Don’t put off your assignment until tomorrow."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q14 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 14, $r$第14題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Sorry, I’m new here.","Yes, I bought them yesterday.","Great, I’m glad you like them.","No, I don’t see a public phone nearby."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q15 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 15, $r$第15題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["My teacher has high expectations of me.","Only if you promise me this is the last time.","I’d be more than happy to take Matt home.","I don’t think I’ll ever please my math teacher."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q16 (對答, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 16, $r$第16題（對答；請聽語音內容，從四個選項中選出一個最適當的回應）$r$, $r$["Maybe it’s just your imagination.","We need to create a win-win situation.","Of course. The ceremony was a success.","I’m not surprised. Many people felt the same way."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"對答","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q17 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 17, $r$第17題（簡短對話）$r$, $r$["How to handle a problem.","How to cheer up a friend.","How to make adults happy.","How to improve parenting skills."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q18 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 18, $r$第18題（簡短對話）$r$, $r$["Excited.","Worried.","Annoyed.","Relieved."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q19 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 19, $r$第19題（簡短對話）$r$, $r$["Get work experience.","Apply for a tough job.","Make wise career choices.","Fill out college applications."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q20 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 20, $r$第20題（簡短對話）$r$, $r$["Its beautiful gardens.","Its great variety of plants.","The smelly fish in the garden.","The largest flower in the world."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q21 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 21, $r$第21題（簡短對話；第21、22題為題組）$r$, $r$["He is old.","He is wealthy.","He does not like cooking.","He does not like Christmas."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q22 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 22, $r$第22題（簡短對話；第21、22題為題組）$r$, $r$["An expensive gift.","Everything he needs.","A unique experience.","Solving all his problems."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q23 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 23, $r$第23題（簡短對話；第23、24題為題組）$r$, $r$["Potential damage to the ocean.","Scientists who study outer space.","Flying rocks in space hitting the Earth.","The public’s worries about the future of the planet."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q24 (簡短對話, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 24, $r$第24題（簡短對話；第23、24題為題組）$r$, $r$["Every 10 years.","Every 26 years.","Every 100 years.","Every 2,000 years."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"簡短對話","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q25 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 25, $r$第25、26題為題組（請先閱讀試題）
What is NOT mentioned as a reason why the speaker likes cooking?$r$, $r$["He can be a creative cook.","He finds pleasure in cooking.","He can invite friends over for dinner.","He can explore different cooking styles."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q26 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 26, $r$第25、26題為題組（請先閱讀試題）
According to the talk, what does the speaker think about washing dishes?$r$, $r$["It is relaxing.","It is a house chore.","It is as fun as cooking.","It is like an experiment."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q27 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 27, $r$第27、28題為題組（請先閱讀試題）
What claim is made at the beginning of this talk?$r$, $r$["Personality tests are losing their popularity.","Personality tests have become very accurate.","Most people have taken at least one personality test.","Almost everyone is interested in learning about their own personality."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q28 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 28, $r$第27、28題為題組（請先閱讀試題）
According to the talk, what does choosing red roses in the personality test mean?$r$, $r$["You love your boyfriend or girlfriend.","You expect your relationship to end soon.","You expect to give more in relationships.","You give too much to your boyfriend or girlfriend."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q29 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 29, $r$第29、30題為題組（請先閱讀試題）
What is the report mainly about?$r$, $r$["Preventing diseases in plants.","Growing plants in the right season.","Removing fallen leaves on the ground.","Cutting parts of a plant to make it healthier."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q30 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 30, $r$第29、30題為題組（請先閱讀試題）
According to Dr. Welsh, which of the following is true?$r$, $r$["Nature knows best about pruning.","Pruning is necessary all year round.","The best time for pruning is late spring.","Fertilizers should be used after pruning."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q31 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 31, $r$第31、32題為題組（請先閱讀試題）
What is the story mainly about?$r$, $r$["Falling asleep on an airplane.","A once-in-a-lifetime job offer.","A scared-to-death flying experience.","The dangers of working as a flight attendant."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q32 (短文聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 32, $r$第31、32題為題組（請先閱讀試題）
According to the story, which of the following happened during the incident?$r$, $r$["The flight attendants were crying for help.","The plane was flying over the Pacific Ocean.","The guy next to the speaker was sound asleep.","The plane fell several times in the middle of the night."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"短文聽解","type":"single"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q33 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 33, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.$r$, $r$["For a few days.","Ever since they first met.","They last talked about it yesterday.","They have never discussed it until now."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q34 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 34, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.$r$, $r$["To keep them company.","To play with their children.","To show their responsibility.","To help them guard the house."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q35 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 35, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.$r$, $r$["They prefer to have a large pet.","They will take good care of their pet.","They will spend $60 a month on their pet.","They both had pets when they were younger."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q36 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 36, $r$第33至36題為題組（請先閱讀圖表及各題選項）
Perfect Pet Questionnaire
1. What do you want a pet for?
□ To become more responsible. □ To have a companion. □ To show off to people.
2. Have you ever had a pet?
□ Never. □ Currently have one. □ Used to have one.
3. What size of pets do you want to have?
□ Small. □ Medium. □ Large.
4. How much are you willing to spend on your pet per month?
□ $25 - $59. □ $60 - $100. □ More than $100.
5. How often will you take your pet to the vet?
□ Never. □ Every few months. □ As often as I need to.
6. How responsible will you be toward your pet?
□ 40%. □ 70%. □ 100%.$r$, $r$["Any pet is good for the couple.","The couple should not keep a pet.","A rabbit will be a good choice for the couple.","It shows that a dog is a good match for the couple."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q33-36-chart.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q37 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 37, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________$r$, $r$["To promote a new diet plan.","To advertise a workout method.","To discuss the pros and cons of Tabata.","To compare different kinds of sports moves."]$r$::jsonb, $r$B$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q38 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 38, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________$r$, $r$["From its inventor.","From a move in skating.","From an Olympic athlete.","From its short-term effect."]$r$::jsonb, $r$A$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q39 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 39, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________$r$, $r$["It improves memory.","It increases energy levels.","It relieves stress and anxiety.","It burns calories and builds muscles."]$r$::jsonb, $r$D$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- Q40 (長篇聽解, single)
INSERT INTO listening_questions (set_id, q_index, question, options, answer, explanation, metadata)
SELECT $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid, 40, $r$第37至40題為題組（請先閱讀大綱及各題選項）
Tony’s Tabata Training Center
Most Effective Workout for Fat Loss!
Definition & History
• High-intensity interval training (HIIT)
• Developed by __________ for Olympic speed skaters
Features
• 4-minute workout
• Health benefits: __________
• Work out hard 20 seconds → Rest 10 seconds → Repeat __________ times
Popular Moves
• __________
• Mountain climbers
• Jumping
• Squats
• __________$r$, $r$["Jumping.","Running.","Lifting weights.","Doing push-ups."]$r$::jsonb, $r$C$r$, $r$$r$, $r${"part":"長篇聽解","type":"single","questionImage":"/gsat-ex7-q37-40-outline.jpg"}$r$::jsonb
ON CONFLICT (set_id, q_index) DO NOTHING;

-- AUDIO UPLOAD (Wei, browser step — run ONLY after uploading the mp3 to the private Vercel Blob store):
-- 1. Vercel dashboard → Storage → Blob → upload 7-.mp3
-- 2. Copy the Blob URL it returns (https://....public.blob.vercel-storage.com/....mp3)
-- 3. Run this UPDATE with that URL in place of 'BLOB_URL_HERE':
-- UPDATE listening_sets SET audio_url = 'BLOB_URL_HERE' WHERE zone = 'gsat' AND part = '1' AND sort_order = 7;

-- Verification (read-only): expect 1 set and 40 questions for this example.
SELECT (SELECT count(*) FROM listening_sets WHERE zone = $r$gsat$r$ AND part = $r$1$r$ AND sort_order = 7) AS sets, (SELECT count(*) FROM listening_questions WHERE set_id = $r$1a63525f-face-5700-9bcd-fcb55630d903$r$::uuid) AS questions;
