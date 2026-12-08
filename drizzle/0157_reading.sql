-- Reading passages + comprehension questions for the IELTS / TOEIC zones.
-- All passages and questions are ORIGINAL StudyNova content written for this
-- feature. They are NOT copied from official IELTS / TOEIC materials or any
-- other site. Scores are raw counts only; nothing here converts to a band or
-- TOEIC score. Non-official: not affiliated with British Council / IDP /
-- Cambridge (IELTS) or ETS (TOEIC).
-- Idempotent: CREATE TABLE IF NOT EXISTS + inserts guarded by the natural keys
-- (zone, sort_order) for passages and (passage_id, q_index) for questions.

CREATE TABLE IF NOT EXISTS "reading_passages" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "zone" text NOT NULL, -- 'ielts' | 'toeic'
  "category" text NOT NULL, -- ielts: 'academic' | 'general'; toeic: 'workplace' | 'business'
  "title" text NOT NULL,
  "passage" text NOT NULL,
  "difficulty" text NOT NULL DEFAULT 'normal',
  "sort_order" integer NOT NULL DEFAULT 0,
  "created_at" timestamptz NOT NULL DEFAULT now(),
  "updated_at" timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "reading_passages_zone_order_uq" ON "reading_passages" ("zone", "sort_order");

CREATE TABLE IF NOT EXISTS "reading_questions" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "passage_id" uuid NOT NULL REFERENCES "reading_passages"("id") ON DELETE CASCADE,
  "q_index" integer NOT NULL,
  "question" text NOT NULL,
  "options" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "answer" text NOT NULL,
  "explanation" text NOT NULL DEFAULT ''
);
CREATE UNIQUE INDEX IF NOT EXISTS "reading_questions_passage_q_uq" ON "reading_questions" ("passage_id", "q_index");
CREATE INDEX IF NOT EXISTS "reading_questions_passage_idx" ON "reading_questions" ("passage_id");

CREATE TABLE IF NOT EXISTS "reading_attempts" (
  "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
  "passage_id" uuid NOT NULL REFERENCES "reading_passages"("id") ON DELETE CASCADE,
  "score" integer NOT NULL,
  "total" integer NOT NULL,
  "answers" jsonb NOT NULL DEFAULT '[]'::jsonb,
  "mode" text NOT NULL DEFAULT 'practice', -- 'training' | 'exam' | 'relaxed' (old rows keep 'practice')
  "created_at" timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS "reading_attempts_user_idx" ON "reading_attempts" ("user_id", "created_at");

INSERT INTO feature_permissions (feature, label, category, enabled, pro_only, free_daily_limit, pro_daily_limit, monthly_limit, nova_cost) VALUES
  ('ielts_reading', '雅思閱讀練習', '考試與段考', true, false, 30, -1, -1, 0),
  ('toeic_reading', '多益閱讀練習', '考試與段考', true, false, 30, -1, -1, 0)
ON CONFLICT (feature) DO NOTHING;

-- ielts #1: The Hidden Life of City Trees
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$academic$r$, $r$The Hidden Life of City Trees$r$, $r$Walk down any busy street in summer and you will feel the difference that trees make. The air under a large tree can be several degrees cooler than the air on bare pavement a few metres away. Trees cool a city in two ways. First, their leaves block sunlight before it can heat the ground. Second, they release water vapour through tiny openings in their leaves, a process called transpiration, which works much like sweating does for humans.

Yet city trees live difficult lives. Their roots grow in small pits of soil surrounded by concrete, so they often cannot find enough water or nutrients. Road salt in winter and hot, dry air in summer add to the stress. As a result, the average street tree lives for only about twenty years, while the same species in a forest may live for more than a century.

Some cities are now giving trees more room. Instead of a narrow hole in the pavement, new plantings sit in long trenches of loose soil shared by several trees, allowing roots to spread and rainwater to soak in. Early results suggest these trees grow faster, live longer, and cool their streets more effectively. A tree, it turns out, is not street decoration. It is part of the city's cooling system, and it works best when it is treated as such.$r$, $r$normal$r$, 1
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$According to the passage, trees cool a city mainly by$r$, $r$["blocking sunlight and releasing water vapour", "absorbing carbon dioxide from cars", "reflecting heat back into the sky", "producing shade only at midday"]$r$::jsonb, $r$blocking sunlight and releasing water vapour$r$, $r$文章提到樹木透過遮擋陽光和蒸散作用（釋放水氣）來降溫。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$The word “transpiration” in the passage is closest in meaning to$r$, $r$["the growth of new leaves", "the release of water vapour from leaves", "the absorption of sunlight", "the fall of leaves in autumn"]$r$::jsonb, $r$the release of water vapour from leaves$r$, $r$文中解釋 transpiration 是葉片釋放水氣的過程，類似人類流汗。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Why do street trees usually live much shorter lives than forest trees?$r$, $r$["They are planted in soil that is too rich in nutrients.", "Their roots have limited space, water and nutrients.", "They receive too much rainwater in cities.", "They are cut down to make room for new buildings."]$r$::jsonb, $r$Their roots have limited space, water and nutrients.$r$, $r$文中指出路樹根部生長空間小，難以取得足夠水分與養分，加上鹽害與乾熱，壽命較短。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is the main idea of the final paragraph?$r$, $r$["Cities should plant fewer trees to save money.", "Giving trees more soil helps them live longer and cool streets better.", "Concrete pavements are the best place to plant trees.", "Forest trees are more beautiful than street trees."]$r$::jsonb, $r$Giving trees more soil helps them live longer and cool streets better.$r$, $r$最後一段指出改用寬敞的土壤溝槽種植後，樹木生長更快、壽命更長、降溫效果更好。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #2: Why We Forget Names
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$academic$r$, $r$Why We Forget Names$r$, $r$Almost everyone has had the same embarrassing moment: you meet someone you know well, you recognise their face at once, and yet their name simply will not come. Psychologists call this the tip-of-the-tongue state, and it tells us something important about how memory works. A name is not stored together with a face. The face, the voice, and the name are kept in different parts of the brain, and recalling a name means rebuilding the connection between them in a fraction of a second.

Names are especially easy to lose because they are arbitrary. If you meet a baker called Mr Baker, the word “baker” gives you a picture, a smell, and a job to hold on to. But most names carry no meaning at all, so there is nothing for the memory to grip. Research also shows that we pay less attention to names than to faces. In a first meeting we are busy listening, smiling, and deciding what to say next, and the name slips past almost unnoticed.

The good news is that forgetting a name rarely means a memory problem. It usually means the link was weak from the start. Repeating the name aloud, connecting it to something familiar, or simply asking again all strengthen the connection. The next time you forget a name, you are not losing your memory. You are watching it work exactly as it was designed to.$r$, $r$normal$r$, 2
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What does the tip-of-the-tongue state show about memory?$r$, $r$["Names and faces are stored in different parts of the brain.", "Faces are harder to remember than names.", "Memory disappears completely as people age.", "The brain stores every detail of a meeting."]$r$::jsonb, $r$Names and faces are stored in different parts of the brain.$r$, $r$文章指出臉孔、聲音與名字儲存在腦部不同區域，回想名字需要重建連結。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Why are names harder to remember than words like “baker”?$r$, $r$["Names are usually too long to pronounce.", "Names have no meaning for the memory to hold on to.", "Names change every time we meet someone.", "Names are stored in the same place as faces."]$r$::jsonb, $r$Names have no meaning for the memory to hold on to.$r$, $r$文中以 Mr Baker 為例：有意義的詞能提供畫面與聯想，多數名字則沒有意義可依附。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$According to the passage, people often fail to remember a name because$r$, $r$["they do not pay enough attention when they first hear it.", "they meet too many people in one day.", "they are too embarrassed to ask again.", "they have a serious memory illness."]$r$::jsonb, $r$they do not pay enough attention when they first hear it.$r$, $r$文章指出初次見面時我們忙於聆聽與應對，名字幾乎沒被留意。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What does the writer suggest doing when you meet someone new?$r$, $r$["Avoid using their name until you are sure of it.", "Repeat the name aloud or connect it to something familiar.", "Write the name down in secret during the conversation.", "Ask the person to change their name to something easier."]$r$::jsonb, $r$Repeat the name aloud or connect it to something familiar.$r$, $r$最後一段建議大聲重複名字、與熟悉事物連結，或直接再問一次，以強化連結。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #3: The Rise of Vertical Farms
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$academic$r$, $r$The Rise of Vertical Farms$r$, $r$In a warehouse on the edge of Singapore, lettuce grows in towers six metres high. There is no soil and no sunlight. Instead, the roots sit in a thin film of nutrient-rich water, and rows of pink LED lights switch on and off to mimic dawn and dusk. This is a vertical farm, and its supporters say it may change how cities feed themselves.

The attraction is efficiency. Because crops grow in stacked layers, a vertical farm can produce far more food per square metre than a field. It uses up to ninety-five percent less water, since the water is collected and reused rather than lost into the ground. No pesticides are needed, because the sealed building keeps insects out. And because the farm sits inside the city it serves, a head of lettuce may travel only a few kilometres to the shop, instead of crossing a continent.

There are, however, serious limits. The LED lights and the pumps that circulate water and air use a great deal of electricity, so the farm's carbon footprint depends heavily on where that power comes from. At present, only fast-growing, high-value crops such as leafy greens and herbs make economic sense; nobody has yet grown cheap staples such as rice or wheat profitably indoors. Critics also note that a vertical farm is a factory, and a power cut or a pump failure can destroy a whole crop in a single day.

For now, vertical farms are best understood as a complement to traditional farming, not a replacement. They are most useful in crowded cities and dry regions where land and water are scarce. Whether they can ever feed the world remains an open question, but they have already shown that a farm no longer has to be a field.$r$, $r$hard$r$, 3
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What is the main purpose of the LED lights in a vertical farm?$r$, $r$["To keep insects away from the plants.", "To mimic dawn and dusk for the crops.", "To heat the building in winter.", "To dry the lettuce before it is sold."]$r$::jsonb, $r$To mimic dawn and dusk for the crops.$r$, $r$文章開頭說明粉紅色 LED 燈開關模擬黎明與黃昏。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$According to the passage, vertical farms save water because$r$, $r$["they grow crops that need very little water.", "the water is collected and reused.", "they are built near rivers.", "rainwater falls through the roof."]$r$::jsonb, $r$the water is collected and reused.$r$, $r$文中指出用水量可減少高達 95%，因為水會回收再利用而非滲入地下。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What is a major limitation of vertical farming at present?$r$, $r$["It uses a great deal of electricity and only suits certain crops.", "It requires large areas of flat farmland.", "It depends on pesticides to protect the plants.", "It produces food that cannot be transported."]$r$::jsonb, $r$It uses a great deal of electricity and only suits certain crops.$r$, $r$文章指出燈光與水泵耗電量大，且目前只有葉菜類等高價值作物具經濟效益。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is the writer's overall conclusion?$r$, $r$["Vertical farms will soon replace all traditional farms.", "Vertical farms are a useful addition to traditional farming in some places.", "Vertical farms are too expensive ever to be useful.", "Vertical farms should only be built in Singapore."]$r$::jsonb, $r$Vertical farms are a useful addition to traditional farming in some places.$r$, $r$結論指出垂直農場是傳統農業的補充，尤其適合擁擠城市與缺水地區，而非取代品。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #4: How Coral Reefs Recover
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$academic$r$, $r$How Coral Reefs Recover$r$, $r$A coral reef that has been bleached white by hot water looks dead, and in some cases it is. But in others, colour slowly returns over the following months, polyp by polyp, as if the reef were waking up. Scientists studying this recovery have found that it depends less on the coral itself than on the community around it.

A reef is not a single organism but a crowded neighbourhood. The coral animal provides a limestone home; tiny algae living inside its tissue provide food through photosynthesis. When the water gets too warm, the coral expels the algae, loses its colour, and begins to starve. Recovery requires the algae to return, but that can only happen if the surrounding water is clean and the reef's grazers are still present. Parrotfish and sea urchins eat the seaweed that would otherwise smother young corals, keeping space clear for new growth.

Recent research has also shown that not all corals are equally vulnerable. Some colonies host algae that tolerate warmer water, and their offspring inherit that tolerance. On reefs where fishing is controlled and pollution is limited, these tougher corals can reseed damaged areas within a decade. Where the surrounding sea is overfished or polluted, recovery may take far longer, or never happen at all.

The lesson is that saving a reef means protecting the whole system around it. A coral cannot recover alone, and neither can the fish, the algae, or the clean water it depends on. Protecting one part of the reef, scientists now argue, is only useful if the rest of the neighbourhood is protected too.$r$, $r$hard$r$, 4
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What causes a coral to lose its colour when the water gets too warm?$r$, $r$["The coral animal dies immediately.", "The coral expels the algae living inside it.", "The limestone home dissolves in the heat.", "Seaweed covers the coral and blocks the light."]$r$::jsonb, $r$The coral expels the algae living inside it.$r$, $r$文章指出水溫過高時珊瑚會排出體內的藻類，因而失去顏色並開始挨餓。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What role do parrotfish and sea urchins play in recovery?$r$, $r$["They carry young corals to new areas.", "They eat seaweed that would smother young corals.", "They bring algae back to the bleached coral.", "They cool the water around the reef."]$r$::jsonb, $r$They eat seaweed that would smother young corals.$r$, $r$文中說明鸚哥魚與海膽會吃掉海藻，為新生珊瑚清出空間。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$According to the passage, recovery is faster where$r$, $r$["fishing is controlled and pollution is limited.", "the water is warmest all year round.", "there are no fish on the reef at all.", "tourists visit the reef every day."]$r$::jsonb, $r$fishing is controlled and pollution is limited.$r$, $r$文章指出在漁業受控、污染有限的礁區，較耐熱的珊瑚能在十年內重新生長。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is the main message of the passage?$r$, $r$["Coral reefs recover by themselves without any help.", "Saving a reef requires protecting the whole system around it.", "All corals are equally vulnerable to warm water.", "Bleached reefs can never recover their colour."]$r$::jsonb, $r$Saving a reef requires protecting the whole system around it.$r$, $r$結論強調拯救珊瑚礁必須保護整個系統，而非只保護珊瑚本身。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #5: The History of the Bicycle
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$academic$r$, $r$The History of the Bicycle$r$, $r$The bicycle is so familiar today that it is hard to imagine a time when it seemed absurd. Yet when the first two-wheeled machines appeared in the early nineteenth century, they had no pedals at all. Riders pushed themselves along with their feet, like children on a scooter, and the machines were mostly a rich man's toy.

The pedal arrived in the 1860s, fitted to the front wheel, and the bicycle suddenly became practical. It was still uncomfortable, though. The front wheel grew enormous so that one turn of the pedals would carry the rider further, and riders sat high above the ground. Falling from such a height was dangerous, and the machines were known, with good reason, as “ordinary” bicycles only after safer designs appeared.

The safety bicycle of the 1880s changed everything. It had two wheels of the same size, a chain driving the rear wheel, and, soon after, air-filled tyres. Suddenly cycling was safe, fast, and cheap enough for ordinary workers. In many cities, the bicycle became the first form of personal transport that most people could afford, and it gave women in particular a new freedom to travel alone.

The car later pushed the bicycle to the margins in many countries, but it never disappeared. Today, as cities struggle with traffic and pollution, the bicycle is returning to the centre of urban life, this time with electric assistance. A machine once dismissed as a toy has become, once again, a serious answer to a serious problem.$r$, $r$normal$r$, 5
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What did the earliest bicycles lack?$r$, $r$["Wheels.", "Pedals.", "Handlebars.", "A metal frame."]$r$::jsonb, $r$Pedals.$r$, $r$文章開頭指出最早的雙輪車完全沒有踏板，騎乘者用腳推行。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Why did the front wheel of early pedal bicycles grow so large?$r$, $r$["To make the bicycle look more impressive.", "So that one turn of the pedals would carry the rider further.", "To protect the rider when falling off.", "To make room for a bigger seat."]$r$::jsonb, $r$So that one turn of the pedals would carry the rider further.$r$, $r$文中說明前輪加大是為了讓踩一圈踏板能走更遠。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What made the safety bicycle of the 1880s different?$r$, $r$["It had two wheels of the same size and a chain driving the rear wheel.", "It was powered by a small engine.", "It had only one wheel.", "It was made entirely of wood."]$r$::jsonb, $r$It had two wheels of the same size and a chain driving the rear wheel.$r$, $r$文章指出安全腳踏車有兩個相同大小的車輪，並以鏈條驅動後輪。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$According to the passage, the bicycle was especially important for women because$r$, $r$["it was cheaper than a horse.", "it gave them a new freedom to travel alone.", "it was the only transport allowed for women.", "it helped them find work in bicycle factories."]$r$::jsonb, $r$it gave them a new freedom to travel alone.$r$, $r$文中提到腳踏車讓女性獲得獨自出行的新自由。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #6: Sleep and the Teenage Brain
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$academic$r$, $r$Sleep and the Teenage Brain$r$, $r$Parents of teenagers often complain that their children cannot get up in the morning, and scientists now say the parents may be blaming the wrong thing. During adolescence, the body's internal clock shifts. Melatonin, the hormone that signals sleepiness, is released about two hours later in teenagers than in adults, so a teenager's brain is genuinely not ready for sleep at ten o'clock, and genuinely not ready to wake at six.

This shift collides with the school day. A teenager who falls asleep at midnight and must rise at six gets only six hours of sleep, well below the eight to ten hours that research suggests adolescents need. The cost is measurable: shorter sleep is linked to poorer concentration, weaker memory, and lower mood. In one study, students who regularly slept less than seven hours scored noticeably worse on attention tests the following morning.

Some schools have responded by starting later. When a school district in the United States moved its start time from 7:30 to 8:30 in the morning, students gained on average almost an hour of sleep, and rates of lateness and daytime sleepiness fell. Exam results did not fall, and in some subjects they improved. The change cost the district almost nothing.

The evidence points to a simple conclusion: the problem is not lazy teenagers but a timetable built for adult biology. Adjusting school hours to match the teenage brain is one of the cheapest and most effective improvements a school can make.$r$, $r$hard$r$, 6
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$According to the passage, why do teenagers struggle to fall asleep early?$r$, $r$["They drink too much coffee in the evening.", "Their melatonin is released about two hours later than in adults.", "They are too excited by their phones to sleep.", "Their brains need less sleep than adults' brains."]$r$::jsonb, $r$Their melatonin is released about two hours later than in adults.$r$, $r$文章指出青少年的褪黑激素比成人晚約兩小時分泌，因此晚上十點大腦尚未準備入睡。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$How much sleep do adolescents need, according to research in the passage?$r$, $r$["Four to five hours.", "Six hours.", "Eight to ten hours.", "Twelve hours."]$r$::jsonb, $r$Eight to ten hours.$r$, $r$文中提到研究建議青少年需要八到十小時睡眠。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What happened when one school district started classes an hour later?$r$, $r$["Exam results fell sharply.", "Students gained almost an hour of sleep and were late less often.", "Parents complained about the change.", "The school had to hire more teachers."]$r$::jsonb, $r$Students gained almost an hour of sleep and were late less often.$r$, $r$文章指出改為 8:30 上課後，學生平均多睡近一小時，遲到與白天嗜睡減少。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is the writer's main conclusion?$r$, $r$["Teenagers are naturally lazy in the morning.", "School timetables should match teenage biology.", "Teenagers should go to bed at ten o'clock.", "Schools should start even earlier than 7:30."]$r$::jsonb, $r$School timetables should match teenage biology.$r$, $r$結論指出問題不在懶惰，而是課表配合成人作息，調整上課時間是最便宜有效的改善方式。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #7: Notice: Maple Street Community Hall Renovation
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$general$r$, $r$Notice: Maple Street Community Hall Renovation$r$, $r$MAPLE STREET COMMUNITY HALL — NOTICE TO ALL RESIDENTS

The Community Hall will be closed for renovation from Monday 12 May to Friday 30 May. During this period, all regular classes and meetings normally held in the Hall will move to the Library Meeting Room on Oak Avenue. The Library Meeting Room is smaller, so please arrive on time; late arrivals may not be able to join if the room is full.

The renovation will include a new roof, improved heating, and step-free access at the main entrance. The work is being carried out by Hall & Sons Builders, who will be on site from 8 a.m. to 5 p.m. on weekdays. There will be some noise during the day, and we apologise for any inconvenience.

All classes will return to the Community Hall on Monday 2 June. The Hall Committee would like to thank residents for their patience and for the donations that made this work possible. If you have any questions, please contact Mrs Patel at the Hall Office, telephone 01432 778 901, or email hall@maplestreet.org.$r$, $r$normal$r$, 7
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$When will the Community Hall be closed?$r$, $r$["From 12 May to 30 May.", "From 2 June to 30 June.", "From 8 a.m. to 5 p.m. every day.", "For the whole summer."]$r$::jsonb, $r$From 12 May to 30 May.$r$, $r$公告指出活動中心將於 5 月 12 日至 5 月 30 日關閉整修。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Where will regular classes meet during the renovation?$r$, $r$["In the Library Meeting Room on Oak Avenue.", "In the Hall Office.", "At Mrs Patel's house.", "Classes will be cancelled until June."]$r$::jsonb, $r$In the Library Meeting Room on Oak Avenue.$r$, $r$公告說明整修期間所有常態課程與會議改至橡樹大道圖書館會議室。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What should people do if they arrive late at the Library Meeting Room?$r$, $r$["They can join the class online instead.", "They may not be able to join because the room is smaller.", "They should wait in the Community Hall.", "They will be given a seat in the front row."]$r$::jsonb, $r$They may not be able to join because the room is smaller.$r$, $r$公告提醒圖書館會議室較小，遲到者若房間已滿可能無法參加。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$When will classes return to the Community Hall?$r$, $r$["On Monday 2 June.", "On Friday 30 May.", "On Monday 12 May.", "As soon as the roof is finished."]$r$::jsonb, $r$On Monday 2 June.$r$, $r$公告指出所有課程將於 6 月 2 日星期一回到活動中心。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #8: Renting Your First Flat
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$general$r$, $r$Renting Your First Flat$r$, $r$Finding your first flat to rent can feel exciting and stressful at the same time. Before you start looking, it is worth deciding how much you can afford. Most advisers suggest spending no more than one third of your monthly income on rent. Remember to include other costs, such as heating, electricity, and internet, which may not be included in the rent.

When you visit a flat, look carefully. Turn on the taps to check the water pressure, open the windows to see if they close properly, and look for damp patches on the walls, especially in the bathroom. Ask the landlord who is responsible for repairs, and how quickly problems are usually fixed. Take photographs of any damage you notice, so that you are not blamed for it later.

Before you sign anything, read the tenancy agreement in full. It should state the monthly rent, the deposit, how long the tenancy lasts, and how much notice you must give before moving out. A deposit is usually equal to one month's rent, and in many countries the landlord must protect it in an official scheme. If any part of the agreement is unclear, ask for an explanation in writing. A careful hour spent reading the agreement can save months of argument later.$r$, $r$normal$r$, 8
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$How much of your monthly income should you spend on rent, according to advisers?$r$, $r$["No more than one third.", "At least one half.", "Exactly one quarter.", "As much as you like."]$r$::jsonb, $r$No more than one third.$r$, $r$文章指出多數顧問建議租金不超過月收入的三分之一。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Why should you take photographs when you visit a flat?$r$, $r$["To show your friends the flat.", "So that you are not blamed for damage later.", "To help the landlord sell the flat.", "To check the water pressure."]$r$::jsonb, $r$So that you are not blamed for damage later.$r$, $r$文中建議拍下損壞處的照片，以免日後被歸咎。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What should a tenancy agreement state?$r$, $r$["The names of all the neighbours.", "The monthly rent, the deposit, the length of the tenancy, and the notice period.", "The colour of the walls.", "The landlord's favourite restaurant."]$r$::jsonb, $r$The monthly rent, the deposit, the length of the tenancy, and the notice period.$r$, $r$文章列出租賃契約應載明月租、押金、租期與搬離前須提前通知的時間。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is the writer's main advice in the final paragraph?$r$, $r$["Sign the agreement as quickly as possible.", "Read the tenancy agreement in full before signing.", "Never pay a deposit.", "Always rent a flat without visiting it first."]$r$::jsonb, $r$Read the tenancy agreement in full before signing.$r$, $r$最後一段強調簽約前應完整閱讀租約，不清楚處要求書面說明。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #9: The Library's New Rules
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$general$r$, $r$The Library's New Rules$r$, $r$Dear Library Members,

From 1 September, Riverside Library will introduce a new set of rules to make the library more pleasant for everyone.

First, the quiet study area on the second floor will become a silent zone. Talking, including quiet conversation, will not be allowed there. Group study should take place in the group rooms on the ground floor, which can be booked at the front desk.

Second, food will no longer be allowed anywhere in the library. Drinks with lids, such as water bottles and takeaway coffee cups, are still permitted, but open cups and cans are not. This change follows several complaints about crumbs and spills damaging books.

Third, the loan period for new books will change from three weeks to two weeks, so that more members can enjoy popular titles. You may still renew a book once, either online or at the front desk, if nobody else has reserved it.

We hope these changes will improve your visits. If you have comments, please speak to a member of staff or email us at riverside@library.org. Thank you for your understanding.

Riverside Library Team$r$, $r$normal$r$, 9
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What will change in the quiet study area on the second floor?$r$, $r$["It will become a silent zone where talking is not allowed.", "It will be closed for renovation.", "It will become a group study area.", "It will open only in the evenings."]$r$::jsonb, $r$It will become a silent zone where talking is not allowed.$r$, $r$公告指出二樓安靜自修區將改為寂靜區，連輕聲交談也不允許。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Where should group study take place?$r$, $r$["In the group rooms on the ground floor.", "In the quiet study area.", "In the car park.", "Outside the library."]$r$::jsonb, $r$In the group rooms on the ground floor.$r$, $r$文中說明小組討論應使用一樓小組討論室，可於櫃台預約。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What kind of drinks will still be allowed in the library?$r$, $r$["Open cups and cans.", "Drinks with lids, such as water bottles.", "Alcoholic drinks.", "No drinks at all."]$r$::jsonb, $r$Drinks with lids, such as water bottles.$r$, $r$公告指出有蓋飲料（如水壺與外帶咖啡杯）仍可攜入，開口杯罐則不行。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$How long will the loan period for new books be after the change?$r$, $r$["Three weeks.", "Two weeks.", "One week.", "Four weeks."]$r$::jsonb, $r$Two weeks.$r$, $r$公告指出新書借期將由三週改為兩週。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #10: Planning a Walking Tour
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$general$r$, $r$Planning a Walking Tour$r$, $r$The Old Town Walking Tour is the best way to see the city in a single morning. The tour begins at 9 a.m. outside the Cathedral, where your guide will be waiting with a blue umbrella. Please arrive by 8:50 a.m., as the tour leaves on time and latecomers cannot be collected along the route.

The walk lasts about two and a half hours and covers roughly four kilometres, mostly on flat ground. There are two short breaks: one at the Market Square, where you can buy coffee and pastries, and one at the Riverside Gardens. Comfortable shoes are essential, and in summer we recommend a hat and a bottle of water.

The tour finishes at the Castle Hill viewpoint, which offers the best view in the city. From there, buses 4 and 7 return to the Cathedral in about fifteen minutes. The tour costs £12 for adults and £6 for children under twelve. Tickets can be bought online or from the Tourist Information Office, but booking in advance is recommended, especially on Saturdays, when the tour is often full.$r$, $r$normal$r$, 10
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$Where does the walking tour begin?$r$, $r$["Outside the Cathedral.", "At the Market Square.", "At the Castle Hill viewpoint.", "At the Tourist Information Office."]$r$::jsonb, $r$Outside the Cathedral.$r$, $r$文章指出導覽於上午 9 點在大教堂外集合，導遊會拿著藍色雨傘等候。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$How long does the walk last?$r$, $r$["About two and a half hours.", "About four hours.", "About fifteen minutes.", "About one hour."]$r$::jsonb, $r$About two and a half hours.$r$, $r$文中說明步行約兩個半小時，全程約四公里。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Where can walkers buy coffee and pastries?$r$, $r$["At the Market Square.", "At the Castle Hill viewpoint.", "At the Cathedral.", "On the bus."]$r$::jsonb, $r$At the Market Square.$r$, $r$文章提到在市場廣場有短暫休息，可購買咖啡與糕點。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is recommended on Saturdays?$r$, $r$["Booking in advance.", "Arriving without a ticket.", "Wearing a hat.", "Taking bus 4."]$r$::jsonb, $r$Booking in advance.$r$, $r$文末建議提前預訂，尤其星期六導覽經常客滿。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #11: A Guide to the Local Market
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$general$r$, $r$A Guide to the Local Market$r$, $r$Greenfield Market has been held every Saturday morning for more than eighty years, and it remains one of the liveliest places in town. Around sixty stalls fill the market square, selling everything from fresh bread and local cheese to handmade soap and second-hand books.

If you arrive early, before nine o'clock, you will find the best choice of vegetables, but the market is quieter after eleven, when many sellers begin to reduce their prices. Bargaining is not expected at the food stalls, but sellers of clothes and antiques are usually happy to discuss the price, especially near closing time.

The market is partly covered, so it stays open in light rain, but it closes entirely if heavy rain or strong winds are forecast. Dogs are welcome if they are kept on a lead. There is no car park at the market itself; the nearest car park is on Station Road, a five-minute walk away.

Whether you come to shop, to eat, or simply to enjoy the atmosphere, Greenfield Market offers something for everyone. Many visitors say it is the friendliest place in town, and after one visit it is easy to see why.$r$, $r$normal$r$, 11
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$How many stalls are there at Greenfield Market?$r$, $r$["Around sixty.", "Around eighty.", "Around forty.", "Around one hundred."]$r$::jsonb, $r$Around sixty.$r$, $r$文章指出市集廣場約有六十個攤位。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$When is the best time to find the best choice of vegetables?$r$, $r$["Before nine o'clock.", "After eleven o'clock.", "At closing time.", "On Sunday morning."]$r$::jsonb, $r$Before nine o'clock.$r$, $r$文中說明九點前到達可挑到最好的蔬菜。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Where is bargaining usually acceptable?$r$, $r$["At the food stalls.", "With sellers of clothes and antiques.", "At the bread stalls.", "Nowhere in the market."]$r$::jsonb, $r$With sellers of clothes and antiques.$r$, $r$文章指出食物攤位不議價，但衣物與古董攤販通常願意商議價格。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Where is the nearest car park?$r$, $r$["On Station Road.", "At the market itself.", "Behind the Cathedral.", "On Market Square."]$r$::jsonb, $r$On Station Road.$r$, $r$文末說明市集本身沒有停車場，最近的停車場在車站路，步行五分鐘。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- ielts #12: Writing a Complaint Email
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$ielts$r$, $r$general$r$, $r$Writing a Complaint Email$r$, $r$A complaint email is far more likely to get a result if it is polite, clear, and specific. Start with a short description of the problem and the date it happened. For example, instead of writing “Your service is terrible,” write “On Tuesday 4 March, my order arrived two days late and one item was missing.” The company can then investigate the exact order.

Next, explain what you would like the company to do. Ask for a replacement, a refund, or an apology — but choose one main request, not all three at once. If you ask for too many things, the person reading your email may not know where to start.

Keep the email short. One or two paragraphs are usually enough, and a long, angry message is easy to ignore. End by giving the company a reasonable time to reply, such as ten working days, and include your order number and a telephone number so they can contact you.

Finally, keep a copy of your email and any reply. If the company does not respond within the time you gave, you can send a polite reminder, or contact a consumer advice service. A calm, well-organised complaint is much harder to dismiss than an angry one.$r$, $r$normal$r$, 12
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$ielts$r$ AND sort_order = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What should a complaint email start with?$r$, $r$["A short description of the problem and the date it happened.", "A demand for a full refund.", "A long list of everything wrong with the company.", "An apology for complaining."]$r$::jsonb, $r$A short description of the problem and the date it happened.$r$, $r$文章建議開頭簡短描述問題與發生日期，例如訂單遲到兩天且缺件。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What should you do when asking the company to act?$r$, $r$["Ask for a replacement, a refund, and an apology all at once.", "Choose one main request.", "Ask for nothing and wait.", "Ask the company to close down."]$r$::jsonb, $r$Choose one main request.$r$, $r$文中建議選擇一項主要訴求，而非同時要求多項，以免對方不知從何著手。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$How long should you give the company to reply?$r$, $r$["One day.", "Ten working days.", "Six months.", "No time at all."]$r$::jsonb, $r$Ten working days.$r$, $r$文章建議給予合理的回覆時間，例如十個工作天。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What should you keep after sending the complaint?$r$, $r$["A copy of your email and any reply.", "The company's telephone number only.", "Your order number only.", "Nothing — the company keeps everything."]$r$::jsonb, $r$A copy of your email and any reply.$r$, $r$文末建議保留信件與回覆副本，以便未獲回應時可禮貌提醒或尋求消費者諮詢。$r$
FROM reading_passages p WHERE p.zone = $r$ielts$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #1: Memo: A New Shift Schedule
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$workplace$r$, $r$Memo: A New Shift Schedule$r$, $r$To: All Warehouse Staff
From: Karen Doyle, Operations Manager
Date: 14 April
Subject: New shift schedule from 5 May

From Monday 5 May, the warehouse will move to a new shift schedule. The morning shift will run from 6 a.m. to 2 p.m., and the afternoon shift from 2 p.m. to 10 p.m. The night shift will remain unchanged, from 10 p.m. to 6 a.m.

The change is being made because our largest client has moved its delivery time to early morning, and we need more staff on site before 8 a.m. Staff who currently work the afternoon shift will be asked to choose between the new morning and afternoon shifts. Please give your preference to your team leader by Friday 25 April. We will do our best to meet everyone's first choice, but this cannot be guaranteed.

Overtime will continue to be paid at the usual rate for any hours worked beyond your normal shift. If you have any questions about the new schedule, please speak to your team leader or contact me directly at k.doyle@harborlogistics.com.$r$, $r$normal$r$, 1
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$When will the new shift schedule begin?$r$, $r$["On Monday 5 May.", "On Friday 25 April.", "On Monday 14 April.", "On 10 p.m. every night."]$r$::jsonb, $r$On Monday 5 May.$r$, $r$備忘錄指出倉庫將自 5 月 5 日星期一起實施新班表。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What time will the new morning shift run?$r$, $r$["From 6 a.m. to 2 p.m.", "From 2 p.m. to 10 p.m.", "From 10 p.m. to 6 a.m.", "From 8 a.m. to 4 p.m."]$r$::jsonb, $r$From 6 a.m. to 2 p.m.$r$, $r$文中說明早班為上午 6 點至下午 2 點。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Why is the schedule changing?$r$, $r$["Because the night shift asked for shorter hours.", "Because the largest client moved its delivery time to early morning.", "Because the warehouse is closing at night.", "Because staff requested a new schedule."]$r$::jsonb, $r$Because the largest client moved its delivery time to early morning.$r$, $r$備忘錄說明最大客戶將送貨時間改為清晨，因此早上 8 點前需要更多人力。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What must afternoon shift staff do by 25 April?$r$, $r$["Give their shift preference to their team leader.", "Start working the morning shift.", "Send an email to the client.", "Apply for overtime pay."]$r$::jsonb, $r$Give their shift preference to their team leader.$r$, $r$文中要求現任午班員工於 4 月 25 日星期五前向組長提出班別偏好。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 1
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #2: Office Safety Reminder
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$workplace$r$, $r$Office Safety Reminder$r$, $r$All staff are reminded that the fire drill will take place on Thursday at 10:30 a.m. When the alarm sounds, please stop work immediately, close your office door, and walk — do not run — to the nearest stairwell. Do not use the lifts under any circumstances. Once outside, gather at the assembly point in the car park behind the building, where your floor warden will take a roll call.

Please note that the stairwell on the east side of the building is currently closed for repairs. Staff on the third and fourth floors should use the west stairwell instead. A map of the escape routes is posted beside every lift and in the staff kitchen on each floor.

New employees who joined in the last month should make sure they know the location of their nearest fire exit and the identity of their floor warden. If you are unsure, please ask your manager before Thursday. The drill should take no more than fifteen minutes, and normal work will resume as soon as the all-clear is given.$r$, $r$normal$r$, 2
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$When will the fire drill take place?$r$, $r$["On Thursday at 10:30 a.m.", "On Monday at 8 a.m.", "On Friday at 3 p.m.", "Every day at noon."]$r$::jsonb, $r$On Thursday at 10:30 a.m.$r$, $r$公告指出消防演習將於星期四上午 10:30 舉行。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What should staff do when the alarm sounds?$r$, $r$["Run to the nearest lift.", "Stop work, close the door, and walk to the nearest stairwell.", "Finish their work and then leave.", "Wait in their office for instructions."]$r$::jsonb, $r$Stop work, close the door, and walk to the nearest stairwell.$r$, $r$文中要求警鈴響起時立即停工、關門、步行至最近樓梯間，切勿使用電梯。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Which stairwell should staff on the third and fourth floors use?$r$, $r$["The west stairwell.", "The east stairwell.", "The lift.", "The car park entrance."]$r$::jsonb, $r$The west stairwell.$r$, $r$公告說明東側樓梯間整修關閉，三、四樓員工應改走西側樓梯間。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Where should staff gather after leaving the building?$r$, $r$["At the assembly point in the car park behind the building.", "In the staff kitchen.", "Beside the lifts.", "In front of the main entrance."]$r$::jsonb, $r$At the assembly point in the car park behind the building.$r$, $r$文中指出疏散後應至建築後方停車場集合點，由樓層管理員點名。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 2
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #3: Email: Introducing the New Inventory System
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$workplace$r$, $r$Email: Introducing the New Inventory System$r$, $r$Dear Team,

From next month, we will begin using a new inventory system called StockTrack. The system will replace the paper forms we currently use to record incoming and outgoing goods. Every item in the warehouse will be given a barcode, and staff will scan items in and out with a handheld device.

Training sessions will be held on 6 and 7 May in the training room. Each session lasts two hours, and all warehouse staff must attend one of them. Please sign up for your preferred session by replying to this email before 30 April. If you cannot attend either session, please contact me so we can arrange an alternative.

StockTrack should save us a great deal of time. At present, checking stock levels takes two members of staff almost a full day each week. With the new system, the same check will take less than an hour, and the information will always be up to date.

Thank you for your cooperation. If you have any questions, please do not hesitate to ask.

Best regards,
David Chen
Warehouse Supervisor$r$, $r$normal$r$, 3
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 3);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What will StockTrack replace?$r$, $r$["The paper forms used to record goods.", "The handheld scanning devices.", "The warehouse itself.", "The training room."]$r$::jsonb, $r$The paper forms used to record goods.$r$, $r$信中說明新系統將取代目前用來記錄貨物進出的紙本表單。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$When will the training sessions be held?$r$, $r$["On 6 and 7 May.", "On 30 April.", "Next year.", "Every Monday."]$r$::jsonb, $r$On 6 and 7 May.$r$, $r$信中指出訓練課程將於 5 月 6 日與 7 日在訓練室舉行。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What must staff do before 30 April?$r$, $r$["Sign up for a training session by replying to the email.", "Start using StockTrack immediately.", "Buy a handheld device.", "Check all the stock levels."]$r$::jsonb, $r$Sign up for a training session by replying to the email.$r$, $r$文中要求員工於 4 月 30 日前回信報名其中一場訓練。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$How will StockTrack improve stock checking?$r$, $r$["It will take less than an hour instead of almost a full day.", "It will remove the need for barcodes.", "It will allow staff to work from home.", "It will make the warehouse bigger."]$r$::jsonb, $r$It will take less than an hour instead of almost a full day.$r$, $r$信中說明目前盤點需兩名員工近一整天，新系統不到一小時即可完成。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 3
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #4: Meeting Notes: Product Launch
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$workplace$r$, $r$Meeting Notes: Product Launch$r$, $r$Product Launch Meeting — 10 March, 2 p.m., Conference Room B
Attendees: Mia Torres (Marketing), James Park (Sales), Lena Fischer (Design), Omar Haddad (Production)

Mia opened the meeting by confirming that the launch date for the Nova X headphones is 15 June. All marketing materials, including the website, posters, and the launch video, must be ready by 1 June for final approval.

James reported that pre-orders have already reached 4,000 units, well above the target of 2,500. He suggested increasing the first production run from 10,000 to 15,000 units, and Omar agreed that this is possible if the order for parts is placed by 20 March.

Lena presented the final packaging design. The group agreed to use the blue box rather than the black one, as it stands out more on shop shelves. Lena will send the final files to the printer by 25 March.

The next meeting will be held on 7 April at 2 p.m. to review progress.$r$, $r$normal$r$, 4
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 4);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$When is the launch date for the Nova X headphones?$r$, $r$["15 June.", "1 June.", "10 March.", "7 April."]$r$::jsonb, $r$15 June.$r$, $r$會議記錄確認 Nova X 耳機上市日期為 6 月 15 日。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$How many pre-orders have been received?$r$, $r$["4,000 units.", "2,500 units.", "10,000 units.", "15,000 units."]$r$::jsonb, $r$4,000 units.$r$, $r$文中指出預購已達 4,000 台，遠高於 2,500 台目標。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What did the group decide about the packaging?$r$, $r$["To use the blue box rather than the black one.", "To use the black box rather than the blue one.", "To remove the packaging completely.", "To delay the packaging decision."]$r$::jsonb, $r$To use the blue box rather than the black one.$r$, $r$會議決定採用藍色包裝盒而非黑色，因為在貨架上更顯眼。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$When will the next meeting be held?$r$, $r$["On 7 April at 2 p.m.", "On 25 March.", "On 20 March.", "On 1 June."]$r$::jsonb, $r$On 7 April at 2 p.m.$r$, $r$記錄末尾指出下次會議為 4 月 7 日下午 2 點，將檢視進度。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 4
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #5: Email: Requesting Annual Leave
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$workplace$r$, $r$Email: Requesting Annual Leave$r$, $r$Dear Mr Thompson,

I am writing to request annual leave from Monday 18 August to Friday 29 August. During this period, I plan to visit my family overseas. I have checked the team calendar, and no other member of our team is on leave during those two weeks.

Before I leave, I will finish the quarterly sales report, which is due on 15 August. I will also prepare a handover note for Sarah, who has kindly agreed to handle any urgent customer enquiries while I am away. My current projects are all on schedule, and I do not expect any delays as a result of my absence.

I have 12 days of annual leave remaining this year, and this request is for 10 working days. Please let me know if the dates are acceptable, or if you would like to discuss an alternative.

Thank you for your consideration.

Kind regards,
Emma Wilson
Customer Service Assistant$r$, $r$normal$r$, 5
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 5);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$When does Emma want to take annual leave?$r$, $r$["From 18 August to 29 August.", "From 15 August to 18 August.", "For the whole month of August.", "For 12 days in July."]$r$::jsonb, $r$From 18 August to 29 August.$r$, $r$信中申請 8 月 18 日星期一至 8 月 29 日星期五的年假。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What will Emma finish before she leaves?$r$, $r$["The quarterly sales report.", "A new customer database.", "Her training course.", "The team calendar."]$r$::jsonb, $r$The quarterly sales report.$r$, $r$文中說明休假前將完成 8 月 15 日到期的季度銷售報告。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Who will handle urgent customer enquiries while Emma is away?$r$, $r$["Sarah.", "Mr Thompson.", "Her family.", "Nobody."]$r$::jsonb, $r$Sarah.$r$, $r$信中提到 Sarah 已同意在她休假期間處理緊急客戶詢問。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$How many days of annual leave does Emma have remaining this year?$r$, $r$["12 days.", "10 days.", "29 days.", "18 days."]$r$::jsonb, $r$12 days.$r$, $r$文中指出她今年尚餘 12 天年假，本次申請 10 個工作天。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 5
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #6: The Break Room Survey
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$workplace$r$, $r$The Break Room Survey$r$, $r$Last month, we asked all employees to complete a short survey about the staff break room. A total of 214 people replied, and the results have now been reviewed by the Facilities Team.

Overall, most staff are happy with the break room. Eighty-two percent said the room is clean and comfortable, and seventy percent said they use it at least three times a week. However, the survey also showed two clear problems. The first is the coffee machine, which breaks down frequently; forty percent of respondents said it had not worked at least once in the past month. The second is seating: at lunchtime, the room is often full, and staff must eat at their desks instead.

In response, we will take two steps. A new coffee machine will be installed next week, and eight additional chairs will be added to the room by the end of the month. We will also introduce a simple booking system for the two microwaves at lunchtime, so that waiting times are shorter.

Thank you to everyone who completed the survey. We will repeat it in six months to see whether these changes have helped.$r$, $r$normal$r$, 6
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 6);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$How many people completed the break room survey?$r$, $r$["214 people.", "82 people.", "70 people.", "40 people."]$r$::jsonb, $r$214 people.$r$, $r$文章指出共有 214 人回覆此次休息室問卷。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What percentage of staff said the room is clean and comfortable?$r$, $r$["Eighty-two percent.", "Seventy percent.", "Forty percent.", "Fifty percent."]$r$::jsonb, $r$Eighty-two percent.$r$, $r$文中指出 82% 的員工認為休息室乾淨舒適。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What was one of the two problems found by the survey?$r$, $r$["The coffee machine breaks down frequently.", "The room is too cold.", "There are no microwaves.", "Staff never use the room."]$r$::jsonb, $r$The coffee machine breaks down frequently.$r$, $r$問卷發現的兩個問題之一是咖啡機經常故障，40% 受訪者表示過去一個月至少遇過一次無法使用。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What will the Facilities Team do about seating?$r$, $r$["Add eight additional chairs by the end of the month.", "Remove all the chairs.", "Close the break room at lunchtime.", "Ask staff to bring their own chairs."]$r$::jsonb, $r$Add eight additional chairs by the end of the month.$r$, $r$文末說明將於月底前增設八張椅子，並安裝新咖啡機。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 6
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #7: Quarterly Sales Report
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$business$r$, $r$Quarterly Sales Report$r$, $r$Sales Report — First Quarter

Total sales for the first quarter reached $4.2 million, an increase of 8% compared with the same period last year. The strongest growth came from the Asia-Pacific region, where sales rose by 18%, driven largely by demand for our new home-office range. Sales in Europe grew by 5%, while sales in North America remained flat.

Online sales continue to grow faster than sales in physical stores. Online orders accounted for 46% of total sales this quarter, up from 38% a year ago. The company plans to invest a further $500,000 in the online store during the second quarter, including a faster checkout and a wider delivery network.

One area of concern is the supply chain. Delivery times from our main supplier increased by an average of four days during the quarter, and two large orders were delayed by more than a week. The purchasing team is now in discussion with a second supplier, and we expect a decision by the end of May.

Overall, the quarter was positive, but the board has asked managers to keep a close watch on costs. Marketing spending rose by 12% in the quarter, and the board would like this to return to last year's level by the fourth quarter.$r$, $r$hard$r$, 7
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 7);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What were total sales for the first quarter?$r$, $r$["$4.2 million.", "$5 million.", "$500,000.", "$4.2 billion."]$r$::jsonb, $r$$4.2 million.$r$, $r$報告指出第一季總銷售額達 420 萬美元，較去年同期成長 8%。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Which region showed the strongest growth?$r$, $r$["Asia-Pacific.", "Europe.", "North America.", "South America."]$r$::jsonb, $r$Asia-Pacific.$r$, $r$文中指出亞太地區成長最強勁，上升 18%，主要受新居家辦公系列需求帶動。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What percentage of total sales came from online orders?$r$, $r$["46%.", "38%.", "18%.", "8%."]$r$::jsonb, $r$46%.$r$, $r$報告指出線上訂單占本季總銷售額 46%，高於一年前的 38%。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What is the board concerned about?$r$, $r$["Marketing spending, which rose by 12%.", "Online sales growing too fast.", "Sales in Asia-Pacific.", "The new home-office range."]$r$::jsonb, $r$Marketing spending, which rose by 12%.$r$, $r$文末指出董事會希望行銷支出恢復到去年水準，該支出本季上升 12%。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 7
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #8: A Partnership Proposal
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$business$r$, $r$A Partnership Proposal$r$, $r$Dear Ms Nakamura,

Thank you for meeting with us last week to discuss a possible partnership between Bright Foods and Sakura Distribution. We were very pleased to learn about your company's strong network of retailers across Japan, and we believe our products would be a good fit for your customers.

As discussed, we propose the following arrangement. Bright Foods would supply Sakura Distribution with our full range of organic snacks, beginning with an initial order of 5,000 units. Sakura Distribution would handle storage, delivery, and customer service within Japan. In return, we would offer an exclusive distribution agreement for two years, meaning that no other distributor in Japan would carry our products during that period.

We suggest a trial period of six months, after which both sides would review sales figures and decide whether to continue. During the trial, our team would provide marketing support, including translated packaging and promotional materials for the Japanese market.

We would be delighted to discuss this proposal further. Please let us know a convenient time for a video call next week. We look forward to hearing from you.

Yours sincerely,
Robert Hughes
International Sales Director, Bright Foods$r$, $r$hard$r$, 8
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 8);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$What does Bright Foods want Sakura Distribution to handle in Japan?$r$, $r$["Storage, delivery, and customer service.", "Product design and manufacturing.", "Marketing in Europe.", "Hiring new staff for Bright Foods."]$r$::jsonb, $r$Storage, delivery, and customer service.$r$, $r$提案指出 Sakura 將負責日本境內的倉儲、配送與客服。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What is the initial order proposed by Bright Foods?$r$, $r$["5,000 units.", "2,000 units.", "500 units.", "50,000 units."]$r$::jsonb, $r$5,000 units.$r$, $r$信中提議首批訂單為 5,000 件有機零食。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What does the exclusive distribution agreement mean?$r$, $r$["No other distributor in Japan would carry Bright Foods products for two years.", "Sakura must sell only Bright Foods products forever.", "Bright Foods will not sell in any other country.", "The agreement lasts for six months only."]$r$::jsonb, $r$No other distributor in Japan would carry Bright Foods products for two years.$r$, $r$文中說明兩年獨家經銷期間，日本沒有其他經銷商可販售其產品。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$How long is the proposed trial period?$r$, $r$["Six months.", "Two years.", "One month.", "One year."]$r$::jsonb, $r$Six months.$r$, $r$提案建議試行期六個月，之後雙方檢視銷售數據再決定是否繼續。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 8
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #9: Customer Feedback Summary
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$business$r$, $r$Customer Feedback Summary$r$, $r$Customer Feedback Summary — March

In March, our customer service team received 1,240 emails from customers. Of these, 860 were general enquiries, 260 were complaints, and 120 were suggestions for improvement. The number of complaints fell by 15% compared with February, which suggests that the recent changes to our delivery service are working.

The most common complaint was about late deliveries, mentioned in 90 emails. The second most common was about damaged packaging, mentioned in 55 emails. Both issues have been passed to the Logistics Team, which is now checking packaging materials and delivery routes.

Customers also made many positive comments. The most praised feature was our new website, with 180 customers saying it is easier to use than the old one. Several customers also praised the helpfulness of our support staff, and one customer wrote that the support team “solved my problem in less than ten minutes.”

Next month, we will send a short satisfaction survey to all customers who contacted us in March. The results will be shared with all department heads at the May meeting.$r$, $r$normal$r$, 9
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 9);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$How many emails did the customer service team receive in March?$r$, $r$["1,240 emails.", "860 emails.", "260 emails.", "120 emails."]$r$::jsonb, $r$1,240 emails.$r$, $r$摘要指出三月份客服團隊共收到 1,240 封客戶來信。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What was the most common complaint?$r$, $r$["Late deliveries.", "Damaged packaging.", "The new website.", "Rude support staff."]$r$::jsonb, $r$Late deliveries.$r$, $r$文中指出最常見的投訴是延遲送貨，共 90 封來信提及。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What did customers praise most?$r$, $r$["The new website.", "The delivery speed.", "The product prices.", "The packaging."]$r$::jsonb, $r$The new website.$r$, $r$文中指出最受好評的是新網站，180 位客戶表示比舊版更容易使用。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What will happen next month?$r$, $r$["A satisfaction survey will be sent to customers who contacted the team in March.", "The customer service team will close.", "All complaints will be ignored.", "The website will be changed again."]$r$::jsonb, $r$A satisfaction survey will be sent to customers who contacted the team in March.$r$, $r$文末說明下個月將向三月來信的客戶寄送滿意度問卷。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 9
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #10: Announcement: Opening a Branch in Kaohsiung
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$business$r$, $r$Announcement: Opening a Branch in Kaohsiung$r$, $r$We are pleased to announce the opening of our new branch office in Kaohsiung on 1 September. The office, located on the 12th floor of the Harbour Tower, will be our second office in Taiwan, after our Taipei headquarters.

The Kaohsiung branch will initially employ 25 people, including sales representatives, customer service staff, and technicians. We plan to increase this to 40 people within two years, as the business in southern Taiwan continues to grow.

The new office will allow us to serve our customers in the south more quickly. At present, technicians travelling from Taipei need at least three hours to reach a customer in Kaohsiung. With a local team in place, most visits will be possible on the same day a request is received.

Recruitment for the new branch begins on 1 June. Interested candidates should send their CV and a covering letter to careers@meridiantech.com. Further details about the available positions will be published on our website next week.$r$, $r$normal$r$, 10
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 10);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$When will the new branch office open?$r$, $r$["On 1 September.", "On 1 June.", "On 12 September.", "Next week."]$r$::jsonb, $r$On 1 September.$r$, $r$公告指出高雄分公司將於 9 月 1 日開幕。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$Where will the Kaohsiung branch be located?$r$, $r$["On the 12th floor of the Harbour Tower.", "In the Taipei headquarters.", "On the ground floor of Harbour Tower.", "In southern Taiwan's airport."]$r$::jsonb, $r$On the 12th floor of the Harbour Tower.$r$, $r$文中說明辦公室位於港灣大廈 12 樓。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$How many people will the branch employ at first?$r$, $r$["25 people.", "40 people.", "12 people.", "15 people."]$r$::jsonb, $r$25 people.$r$, $r$公告指出分公司初期將聘用 25 人，兩年內計畫增至 40 人。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$When does recruitment for the new branch begin?$r$, $r$["On 1 June.", "On 1 September.", "Next week.", "Immediately."]$r$::jsonb, $r$On 1 June.$r$, $r$文末說明招募將於 6 月 1 日開始，應徵者須寄送履歷與求職信。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 10
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #11: Memo: Revising the Refund Policy
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$business$r$, $r$Memo: Revising the Refund Policy$r$, $r$To: All Store Managers
From: Head Office — Customer Service Department
Date: 22 May
Subject: Revised refund policy, effective 1 July

From 1 July, our refund policy will change as follows. Customers may return most products within 30 days of purchase for a full refund, provided the product is unused and in its original packaging. This extends the current period of 14 days.

There are two important exceptions. First, sale items marked “final sale” cannot be returned under any circumstances. Second, personal items such as swimwear and earrings cannot be returned for hygiene reasons, unless they are faulty.

The process for handling refunds will also change. Staff should no longer offer a replacement item first; instead, they should ask the customer whether they would prefer a refund or an exchange. Refunds will be made to the original method of payment, and may take up to five working days to appear in the customer's account.

Please make sure all staff in your store are familiar with the new policy before 1 July. A short training video will be sent to all stores next week, and a printed summary will be included with the June staff newsletter.$r$, $r$hard$r$, 11
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 11);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$From what date will the new refund policy take effect?$r$, $r$["1 July.", "22 May.", "1 June.", "30 days after purchase."]$r$::jsonb, $r$1 July.$r$, $r$備忘錄指出新退貨政策將自 7 月 1 日起生效。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$How long will customers have to return most products under the new policy?$r$, $r$["30 days.", "14 days.", "5 working days.", "7 days."]$r$::jsonb, $r$30 days.$r$, $r$文中說明多數商品可在購買後 30 天內退貨並全額退款，較現行 14 天延長。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$Which items cannot be returned?$r$, $r$["Sale items marked “final sale” and personal items such as swimwear.", "All clothing items.", "Faulty products.", "Products in original packaging."]$r$::jsonb, $r$Sale items marked “final sale” and personal items such as swimwear.$r$, $r$公告列出兩項例外：標示最終特價的商品一律不可退換，泳裝、耳環等個人用品基於衛生理由亦不可退（瑕疵品除外）。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$What should staff ask the customer first when handling a return?$r$, $r$["Whether they would prefer a refund or an exchange.", "Whether they want a replacement item.", "Whether they have a receipt.", "Whether they will shop here again."]$r$::jsonb, $r$Whether they would prefer a refund or an exchange.$r$, $r$文中說明員工不應先提供換貨，而應詢問顧客希望退款或換貨。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 11
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- toeic #12: Choosing a New Supplier
INSERT INTO reading_passages (zone, category, title, passage, difficulty, sort_order)
SELECT $r$toeic$r$, $r$business$r$, $r$Choosing a New Supplier$r$, $r$From: Alan Brooks <a.brooks@northgate.com>
To: Priya Sharma <p.sharma@northgate.com>
Subject: Choosing a new supplier for office paper

Hi Priya,

As requested, I have compared the three suppliers who submitted quotes for our office paper contract. Here is a summary:

Delta Paper offers the lowest price at $28 per box, but their delivery time is five working days, and they require a minimum order of 100 boxes. They also charge a delivery fee of $40 per order.

Prime Office Supplies charges $32 per box, delivers within two working days, and has no minimum order. There is no delivery fee, and they offer a free trial of their recycled paper range.

Value Paper Co. charges $30 per box, delivers within three working days, and requires a minimum order of 50 boxes. Delivery is free for orders over 80 boxes, but smaller orders carry a $25 fee.

In my view, Prime Office Supplies is the best choice. Although their price per box is the highest, their fast delivery and lack of a minimum order give us the most flexibility, especially when we need paper urgently. I recommend that we sign a one-year contract with them.

Best regards,
Alan$r$, $r$hard$r$, 12
WHERE NOT EXISTS (SELECT 1 FROM reading_passages WHERE zone = $r$toeic$r$ AND sort_order = 12);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 0, $r$Which supplier offers the lowest price per box?$r$, $r$["Delta Paper, at $28 per box.", "Prime Office Supplies, at $32 per box.", "Value Paper Co., at $30 per box.", "Northgate, at $25 per box."]$r$::jsonb, $r$Delta Paper, at $28 per box.$r$, $r$信中指出 Delta Paper 每箱 28 美元，價格最低。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 0);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 1, $r$What is the delivery time for Prime Office Supplies?$r$, $r$["Within two working days.", "Within five working days.", "Within three working days.", "Within one week."]$r$::jsonb, $r$Within two working days.$r$, $r$文中說明 Prime Office Supplies 兩日內送達，且無最低訂購量與運費。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 1);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 2, $r$What is the minimum order for Value Paper Co.?$r$, $r$["50 boxes.", "100 boxes.", "80 boxes.", "No minimum order."]$r$::jsonb, $r$50 boxes.$r$, $r$信中指出 Value Paper Co. 最低訂購量為 50 箱，80 箱以上免運費。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 2);
INSERT INTO reading_questions (passage_id, q_index, question, options, answer, explanation)
SELECT p.id, 3, $r$Which supplier does Alan recommend, and why?$r$, $r$["Prime Office Supplies, because of fast delivery and flexibility.", "Delta Paper, because it is the cheapest.", "Value Paper Co., because of the free delivery.", "None — he suggests waiting."]$r$::jsonb, $r$Prime Office Supplies, because of fast delivery and flexibility.$r$, $r$信末建議選擇 Prime，雖然單價最高，但送貨快且無最低訂購量，最具彈性。$r$
FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 12
AND NOT EXISTS (SELECT 1 FROM reading_questions rq WHERE rq.passage_id = p.id AND rq.q_index = 3);

-- Verification: 12 passages + 48 questions per zone, 24 passages + 96 questions total.
SELECT 'reading_passages:ielts', count(*) FROM reading_passages WHERE zone = 'ielts'
UNION ALL SELECT 'reading_passages:toeic', count(*) FROM reading_passages WHERE zone = 'toeic'
UNION ALL SELECT 'reading_questions:ielts', count(*) FROM reading_questions rq JOIN reading_passages p ON p.id = rq.passage_id WHERE p.zone = 'ielts'
UNION ALL SELECT 'reading_questions:toeic', count(*) FROM reading_questions rq JOIN reading_passages p ON p.id = rq.passage_id WHERE p.zone = 'toeic'
UNION ALL SELECT 'feature_permissions:reading', count(*) FROM feature_permissions WHERE feature IN ('ielts_reading', 'toeic_reading');
