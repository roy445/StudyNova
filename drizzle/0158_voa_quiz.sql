-- VOA daily listening comprehension quizzes (0158).
-- 3 ORIGINAL multiple-choice questions per VOA story (14 stories = 42 questions).
-- The questions refer to each story's topic and facts; they do not reproduce
-- VOA text. Answers are checked server-side; clients only receive options.
-- Idempotent: CREATE TABLE IF NOT EXISTS + inserts guarded by (story_id, q_index),
-- resolved through voa_stories.source_url (story ids are random UUIDs, so the
-- join key is the source URL seeded by migration 0152). Stories without a quiz
-- row simply show no quiz; the quiz is optional per story.

CREATE TABLE IF NOT EXISTS "voa_quiz_questions" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "story_id" uuid NOT NULL REFERENCES "voa_stories"("id") ON DELETE CASCADE,
  "q_index" integer NOT NULL,
  "question" text NOT NULL,
  "options" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "answer" text NOT NULL,
  "explanation" text NOT NULL DEFAULT ''
);
CREATE UNIQUE INDEX IF NOT EXISTS "voa_quiz_questions_story_q_uq" ON "voa_quiz_questions" ("story_id", "q_index");
CREATE INDEX IF NOT EXISTS "voa_quiz_questions_story_idx" ON "voa_quiz_questions" ("story_id");

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$According to the story, when did the first spacecraft land on the Moon?$r$, $r$["In 1966.", "In 1957.", "In 1969.", "In 1975."]$r$::jsonb, $r$In 1966.$r$, $r$故事開頭提到第一艘太空船於 1966 年登陸月球。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/a-short-history-of-spacecraft-landings-on-the-moon/8001341.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$What was special about the Soviet Union's Luna 9?$r$, $r$["It was the first spacecraft to carry out a soft landing on the Moon.", "It was the first spacecraft to orbit the Moon.", "It carried the first astronauts to the Moon.", "It was the first spacecraft to leave the solar system."]$r$::jsonb, $r$It was the first spacecraft to carry out a soft landing on the Moon.$r$, $r$故事指出 Luna 9 是第一艘在月球軟著陸的太空船。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/a-short-history-of-spacecraft-landings-on-the-moon/8001341.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$What did Luna 9 send back to Earth?$r$, $r$["Photographic data from the Moon's surface.", "Samples of Moon rock.", "Live video of the landing.", "A message from its crew."]$r$::jsonb, $r$Photographic data from the Moon's surface.$r$, $r$故事提到 Luna 9 首次將月球表面的照片資料傳回地球。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/a-short-history-of-spacecraft-landings-on-the-moon/8001341.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$How does NASA describe Robert Goddard?$r$, $r$["The father of modern rocket propulsion.", "The first man on the Moon.", "The inventor of the airplane.", "The founder of NASA."]$r$::jsonb, $r$The father of modern rocket propulsion.$r$, $r$故事引用 NASA 對 Goddard 的稱呼：現代火箭推進之父。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/american-inventors-rocket-scientist-robert-goddard/7979682.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$What did people in the early 1900s think about space travel?$r$, $r$["It seemed like a dream.", "It was already common.", "It was against the law.", "It was only for children."]$r$::jsonb, $r$It seemed like a dream.$r$, $r$故事開頭指出 1900 年代初期太空旅行看似夢想。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/american-inventors-rocket-scientist-robert-goddard/7979682.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$What kind of fuel powered many of Goddard's rockets?$r$, $r$["Solid fuels.", "Solar power.", "Electricity from batteries.", "Steam."]$r$::jsonb, $r$Solid fuels.$r$, $r$故事提到 Goddard 研發並發射了多枚以固體燃料為動力的火箭。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/american-inventors-rocket-scientist-robert-goddard/7979682.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What is the name of Toyota's new research center?$r$, $r$["Woven City.", "Smart City.", "Toyota Town.", "Future City."]$r$::jsonb, $r$Woven City.$r$, $r$故事指出該研究中心名為 Woven City，位於靜岡縣裾野市附近。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/japan-s-toyota-builds-a-city-like-center-to-test-robotics-ai/7987758.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$What is the center built to test?$r$, $r$["Robotics, artificial intelligence and autonomous vehicle technologies.", "Electric bicycles and scooters only.", "New car colours and designs.", "High-speed trains."]$r$::jsonb, $r$Robotics, artificial intelligence and autonomous vehicle technologies.$r$, $r$故事開頭說明中心用於測試機器人、人工智慧與自動駕駛技術。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/japan-s-toyota-builds-a-city-like-center-to-test-robotics-ai/7987758.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$How did a Toyota executive describe the center's purpose?$r$, $r$["As a test course for mobility.", "As a smart city for 10,000 people.", "As a new car factory.", "As a holiday resort."]$r$::jsonb, $r$As a test course for mobility.$r$, $r$文中引述 Toyota 高層說法：中心並非智慧城市，而是行動技術的測試場。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/japan-s-toyota-builds-a-city-like-center-to-test-robotics-ai/7987758.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What is the name of the asteroid discussed in the story?$r$, $r$["Asteroid 2024 YR4.", "Asteroid Bennu.", "Asteroid Apophis.", "Asteroid Ryugu."]$r$::jsonb, $r$Asteroid 2024 YR4.$r$, $r$故事提到小行星 2024 YR4 可能於 2032 年撞擊地球。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/methods-for-protecting-earth-against-an-asteroid-strike/7989189.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$What was NASA's estimated chance that the asteroid would hit Earth in 2032?$r$, $r$["3.1 percent.", "31 percent.", "0.3 percent.", "13 percent."]$r$::jsonb, $r$3.1 percent.$r$, $r$故事引用 NASA 估計：2024 YR4 於 2032 年 12 月 22 日撞擊地球的機率為 3.1%。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/methods-for-protecting-earth-against-an-asteroid-strike/7989189.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$What kind of object could destroy a whole city, according to the story?$r$, $r$["A large asteroid.", "A small meteor.", "A comet's tail.", "A satellite."]$r$::jsonb, $r$A large asteroid.$r$, $r$故事開頭指出一顆足以摧毀整座城市的大型天體撞擊地球的機率非常小。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/methods-for-protecting-earth-against-an-asteroid-strike/7989189.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What mineral might explain why Mars looks red?$r$, $r$["Ferrihydrite.", "Quartz.", "Diamond.", "Limestone."]$r$::jsonb, $r$Ferrihydrite.$r$, $r$故事指出科學家認為一種名為 ferrihydrite 的礦物使火星看起來呈紅色。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/new-discovery-could-explain-what-gives-mars-its-red-color/7990107.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$What kind of mineral is ferrihydrite?$r$, $r$["An iron oxide mineral.", "A type of ice.", "A volcanic gas.", "A kind of sand."]$r$::jsonb, $r$An iron oxide mineral.$r$, $r$文中將 ferrihydrite 描述為一種氧化鐵礦物。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/new-discovery-could-explain-what-gives-mars-its-red-color/7990107.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$What does the discovery suggest about Mars in the past?$r$, $r$["The planet might have held a large supply of liquid water.", "The planet was once covered in forests.", "The planet had no water at all.", "The planet was once part of Earth."]$r$::jsonb, $r$The planet might have held a large supply of liquid water.$r$, $r$故事指出在火星發現大量該礦物，支持火星過去可能擁有大量液態水的證據。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/new-discovery-could-explain-what-gives-mars-its-red-color/7990107.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What is the name of the private lander that landed on the Moon?$r$, $r$["Blue Ghost.", "Luna 9.", "Apollo 11.", "Firefly One."]$r$::jsonb, $r$Blue Ghost.$r$, $r$故事指出名為 Blue Ghost 的登陸器成功登陸月球。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/private-lander-carrying-nasa-experiments-lands-on-the-moon/7998600.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$Which company built the Blue Ghost lander?$r$, $r$["Firefly Aerospace.", "NASA.", "Toyota.", "SpaceX."]$r$::jsonb, $r$Firefly Aerospace.$r$, $r$文中說明 Blue Ghost 由美國 Firefly Aerospace 公司建造。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/private-lander-carrying-nasa-experiments-lands-on-the-moon/7998600.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$Where did the spacecraft touch down?$r$, $r$["On Mare Crisium, on the Moon's near side.", "On the far side of the Moon.", "Near the Moon's south pole.", "In the Sea of Tranquility."]$r$::jsonb, $r$On Mare Crisium, on the Moon's near side.$r$, $r$故事指出太空船於 3 月 2 日降落在月球正面（面向地球的一側）的危海。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/private-lander-carrying-nasa-experiments-lands-on-the-moon/7998600.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$How many ancient wood pieces were discovered in Denmark?$r$, $r$["45 pieces.", "30 pieces.", "15 pieces.", "100 pieces."]$r$::jsonb, $r$45 pieces.$r$, $r$故事指出在丹麥 Aars 鎮的建築工地發現了 45 塊古代木材。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/scientists-discover-stonehenge-like-circle-in-denmark/7990025.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$What shape did the wood pieces form?$r$, $r$["A circle about 30 meters across.", "A straight line.", "A square.", "A triangle."]$r$::jsonb, $r$A circle about 30 meters across.$r$, $r$文中說明木材排列成直徑約 30 公尺的圓形。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/scientists-discover-stonehenge-like-circle-in-denmark/7990025.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$What famous structure might the builders have been linked to?$r$, $r$["Britain's Stonehenge.", "The Great Wall of China.", "The Pyramids of Egypt.", "The Eiffel Tower."]$r$::jsonb, $r$Britain's Stonehenge.$r$, $r$研究人員推測放置木材的人可能與建造英國巨石陣的群體有關聯。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/scientists-discover-stonehenge-like-circle-in-denmark/7990025.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What did the new study identify?$r$, $r$["A protein found only in people that may have helped early humans develop speech.", "A new language spoken in Africa.", "A medicine that improves speech.", "A fossil of the first human."]$r$::jsonb, $r$A protein found only in people that may have helped early humans develop speech.$r$, $r$故事指出研究發現一種僅存於人類的蛋白質，可能幫助早期人類發展口語溝通。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/scientists-link-gene-to-human-speech/7985890.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$Where were the study's findings published?$r$, $r$["In the journal Nature Communications.", "In the New York Times.", "In a children's book.", "On the radio."]$r$::jsonb, $r$In the journal Nature Communications.$r$, $r$文中提到研究結果發表於《自然通訊》期刊。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/scientists-link-gene-to-human-speech/7985890.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$Why was the new speaking ability important for early humans' survival?$r$, $r$["It let them share information, organize activities and pass down knowledge.", "It let them run faster.", "It made them stronger than animals.", "It helped them see in the dark."]$r$::jsonb, $r$It let them share information, organize activities and pass down knowledge.$r$, $r$故事指出語言讓人類得以分享資訊、組織活動並傳承知識，成為相對於尼安德塔人等的優勢。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/scientists-link-gene-to-human-speech/7985890.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$When will the next ice age likely begin, according to the study?$r$, $r$["In about 11,000 years.", "In about 100 years.", "In about 1,000 years.", "Next year."]$r$::jsonb, $r$In about 11,000 years.$r$, $r$故事開頭指出下一個冰河期可能在約 11,000 年後開始，除非排放改變自然循環的影響。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/study-shows-how-earth-s-orbit-affects-ice-ages/7997495.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$Which Serbian scientist developed a theory about Earth's cycles and climate?$r$, $r$["Milutin Milankovitch.", "Nikola Tesla.", "Albert Einstein.", "Charles Darwin."]$r$::jsonb, $r$Milutin Milankovitch.$r$, $r$文中提到塞爾維亞科學家 Milutin Milankovitch 約一百年前提出地球運行週期影響長期氣候的理論。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/study-shows-how-earth-s-orbit-affects-ice-ages/7997495.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$What is an ice age?$r$, $r$["A period of reduced temperatures when ice covers large areas of the world.", "A period when the Earth stops moving.", "A winter that lasts for one year.", "A time when all the oceans freeze completely."]$r$::jsonb, $r$A period of reduced temperatures when ice covers large areas of the world.$r$, $r$故事解釋冰河期是氣溫降低、冰雪覆蓋南北廣大地區的時期。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/study-shows-how-earth-s-orbit-affects-ice-ages/7997495.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$How many major planets form the parade in the evening sky?$r$, $r$["Seven.", "Four.", "Five.", "Nine."]$r$::jsonb, $r$Seven.$r$, $r$故事開頭指出七大行星在二月底於傍晚天空形成排列。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/the-planets-gather-for-a-show-in-the-evening-sky-/7989321.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$How many of the planets are not visible to the unaided eye?$r$, $r$["Two.", "One.", "Five.", "All seven."]$r$::jsonb, $r$Two.$r$, $r$文中說明其中兩顆行星肉眼看不見，但七顆行星都在太陽的同一側。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/the-planets-gather-for-a-show-in-the-evening-sky-/7989321.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$How often does a parade of four or five visible planets happen?$r$, $r$["Every few years.", "Every night.", "Once every hundred years.", "Never."]$r$::jsonb, $r$Every few years.$r$, $r$故事引用 NASA 的說法：四至五顆肉眼可見行星的排列每幾年發生一次。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/the-planets-gather-for-a-show-in-the-evening-sky-/7989321.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What will the total lunar eclipse make the Moon look like?$r$, $r$["Reddish in color.", "Bright blue.", "Completely invisible.", "Larger than usual."]$r$::jsonb, $r$Reddish in color.$r$, $r$故事指出月全食將使月球在西半球呈現紅色。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/total-lunar-eclipse-to-turn-moon-red/8005741.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$When does a lunar eclipse happen?$r$, $r$["When the Sun, Earth, and Moon line up, with Earth between the Sun and Moon.", "When the Moon moves between the Sun and Earth.", "When the Earth stops turning.", "When the Sun goes behind a cloud."]$r$::jsonb, $r$When the Sun, Earth, and Moon line up, with Earth between the Sun and Moon.$r$, $r$文中解釋月食發生於日、地、月排列成直線、地球位於太陽與月球之間時，地球影子投射在月球上。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/total-lunar-eclipse-to-turn-moon-red/8005741.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$Where will the eclipse be best seen?$r$, $r$["In North America and South America.", "Only in Asia.", "Only in Australia.", "Only in Africa."]$r$::jsonb, $r$In North America and South America.$r$, $r$故事指出最佳觀賞地點為北美洲與南美洲，非洲與歐洲部分地區也可短暫看到。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/total-lunar-eclipse-to-turn-moon-red/8005741.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What did the Wright brothers prove was possible?$r$, $r$["Flight without the aid of gas-filled balloons.", "Flight to the Moon.", "Flight without wings.", "Flight faster than sound."]$r$::jsonb, $r$Flight without the aid of gas-filled balloons.$r$, $r$故事開頭指出萊特兄弟證明了不靠充氣氣球也能飛行。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/wilbur-and-orville-wright-the-first-airplane/7998765.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$When was Wilbur Wright born?$r$, $r$["In 1867.", "In 1871.", "In 1903.", "In 1857."]$r$::jsonb, $r$In 1867.$r$, $r$文中提到 Wilbur Wright 於 1867 年出生於印第安納州梅爾維爾附近。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/wilbur-and-orville-wright-the-first-airplane/7998765.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$What earlier experiments gave the brothers ideas for their flying machine?$r$, $r$["A toy helicopter, kites, the printing machine and bicycles.", "Trains and steamboats.", "Telephones and radios.", "Cameras and telescopes."]$r$::jsonb, $r$A toy helicopter, kites, the printing machine and bicycles.$r$, $r$故事指出兄弟從玩具直升機、風箏、印刷機與腳踏車等早期實驗中獲得設計靈感。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/wilbur-and-orville-wright-the-first-airplane/7998765.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$Who does Pete meet at the beginning of the lesson?$r$, $r$["Anna.", "Jonathan.", "Professor Bot.", "Mark."]$r$::jsonb, $r$Anna.$r$, $r$故事開頭 Pete 問道：Hi! Are you Anna? 兩人初次見面。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/lets-learn-english-lesson-one/3111026.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$How do you spell Anna's name?$r$, $r$["A-N-N-A.", "A-N-A.", "A-N-N-A-H.", "H-A-N-N-A."]$r$::jsonb, $r$A-N-N-A.$r$, $r$對話中 Anna 糾正拼法：不是 A-N-A，而是 A-N-N-A。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/lets-learn-english-lesson-one/3111026.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$Where is Anna's new apartment?$r$, $r$["At 1400 Irving Street.", "At 1400 Main Street.", "In the library.", "Next to the school."]$r$::jsonb, $r$At 1400 Irving Street.$r$, $r$對話結尾提到歡迎來到 Irving 街 1400 號，Anna 說那是她的新公寓。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/lets-learn-english-lesson-one/3111026.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 0, $r$What does Anna wonder about the important meeting?$r$, $r$["She wonders if everyone is getting a raise.", "She wonders if she is fired.", "She wonders if the meeting is cancelled.", "She wonders if it is her birthday."]$r$::jsonb, $r$She wonders if everyone is getting a raise.$r$, $r$故事中 Anna 收到重要會議通知後猜想：也許大家都要加薪了！$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/lets-learn-english-level-2-lesson1/3960391.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 0);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 1, $r$What have people in the building been talking about?$r$, $r$["Budget cuts.", "A holiday party.", "New computers.", "A sports game."]$r$::jsonb, $r$Budget cuts.$r$, $r$Jonathan 告訴 Anna，大家在談論預算刪減，消息來自會計部的 Mark。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/lets-learn-english-level-2-lesson1/3960391.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 1);
INSERT INTO voa_quiz_questions (story_id, q_index, question, options, answer, explanation)
SELECT s.id, 2, $r$Who told Jonathan about the budget cuts?$r$, $r$["Mark in Accounting.", "Professor Bot.", "Anna.", "The boss."]$r$::jsonb, $r$Mark in Accounting.$r$, $r$對話中 Jonathan 說是會計部的 Mark 在談論預算刪減。$r$
FROM voa_stories s WHERE s.source_url = $r$https://learningenglish.voanews.com/a/lets-learn-english-level-2-lesson1/3960391.html$r$
AND NOT EXISTS (SELECT 1 FROM voa_quiz_questions qq WHERE qq.story_id = s.id AND qq.q_index = 2);

-- Verification: 42 quiz questions across 14 stories (3 per story).
SELECT 'voa_quiz_questions', count(*) FROM voa_quiz_questions
UNION ALL SELECT 'voa_stories_with_quiz', count(DISTINCT story_id) FROM voa_quiz_questions;
