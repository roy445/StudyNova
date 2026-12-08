-- TOEIC listening sets (original content written for StudyNova; workplace/business contexts).
-- Zone: toeic. Part 1: photo description (text description, no image).
-- Part 2: question-response (3 options). Part 3: conversations. Part 4: talks.
-- The listening_sets / listening_questions tables are created by migration 0147
-- (canonical schema); this file contains INSERTs only and must run after 0147.
-- All statements are idempotent (ON CONFLICT DO NOTHING).

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('be775fb6-e039-401b-b780-c59f4033b5f1', 'toeic', '1', '辦公室白板討論', 'In a bright modern office, two colleagues are standing in front of a large whiteboard, discussing a chart together. The whiteboard shows a colorful bar chart and several circles drawn in blue and green ink. A woman in a gray blazer is pointing at the tallest bar on the graph with her right hand. She is looking at her colleague as she explains the numbers on the whiteboard chart. The man beside her is holding a whiteboard marker in his hand and listening carefully. He is wearing a light blue shirt and nodding as she speaks. Next to the whiteboard, there is a long table with two open laptops on it. The laptop screens are lit, and several printed pages are spread out beside them. A green plant in a white pot is standing on the floor next to the tall window. Bright sunlight is coming through the window and falling across the office floor. A small stack of documents is lying on the table near the laptops. The papers are neatly arranged, and a pen is lying on top of them.', '', 'easy', 1)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4b19c6e6-ad44-470d-b1dc-734a293468ad', id, 1, 'Which statement best describes the photo?', '["Two people are discussing a chart on a whiteboard.","Two people are eating lunch in a cafeteria.","Two people are repairing a broken computer.","Two people are leaving the office for the day."]'::jsonb, 'Two people are discussing a chart on a whiteboard.', '照片中兩人站在白板前討論圖表，符合第一個選項。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd7180b64-b50d-40f8-a2f2-6341674cc62c', id, 2, 'Which statement best describes the photo?', '["A woman is pointing at a graph on the whiteboard.","A woman is writing a letter at her desk.","A woman is talking on the telephone.","A woman is carrying a box of files."]'::jsonb, 'A woman is pointing at a graph on the whiteboard.', '照片中的女士正用手指著白板上的圖表。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e05473c5-1004-47fe-8230-5cb690f59741', id, 3, 'Which statement best describes the photo?', '["A man is holding a whiteboard marker.","A man is holding a cup of coffee.","A man is holding a mobile phone.","A man is holding a suitcase."]'::jsonb, 'A man is holding a whiteboard marker.', '照片中的男士手裡拿著一支白板筆。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '586fc802-0b8e-43dc-a65f-479b0e555c7c', id, 4, 'Which statement best describes the photo?', '["There are two open laptops on the table.","There are two printers on the table.","There are two telephones on the table.","There are two bags on the table."]'::jsonb, 'There are two open laptops on the table.', '桌上放著兩台打開的筆記型電腦。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3a85da01-7cd2-494d-bede-e8f6a3eb16af', id, 5, 'Which statement best describes the photo?', '["A plant is standing next to the window.","A plant is standing on the whiteboard.","A plant is standing in the hallway.","A plant is standing under the table."]'::jsonb, 'A plant is standing next to the window.', '綠色植物放在窗邊。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd93d1434-3eb2-47d6-934f-9c7292ede4f5', id, 6, 'Which statement best describes the photo?', '["Some documents are lying on the table.","Some documents are hanging on the wall.","Some documents are lying on the floor.","Some documents are inside a drawer."]'::jsonb, 'Some documents are lying on the table.', '幾份文件放在桌上。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('2ba32fec-842e-42c4-b5ee-dd82931c6b0f', 'toeic', '1', '機場大廳', 'In a busy airport terminal, several travelers are walking across the hall, pulling suitcases behind them. The hall is wide and bright, with large signs hanging from the ceiling. A woman in a dark coat is standing in front of a large departure board, looking up at the flight information. The board shows rows of flight numbers, times, and gate numbers in bright letters. Next to her, a man in a suit is lifting a large suitcase onto a metal luggage cart. He is holding the handle of the suitcase with both hands. In the background, several travelers are waiting in line at a check-in counter. A staff member behind the counter is helping the first person in the line with their ticket. The woman is holding a mobile phone in her left hand while she reads the board. She is comparing the time on her phone with the departure time on the screen. Several backpacks are lying on the floor near a row of seats, next to an open tote bag. The bags belong to travelers who are sitting nearby, waiting for their flights.', '', 'easy', 2)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '5851ede3-4491-49de-ba7d-74393d193b7c', id, 1, 'Which statement best describes the photo?', '["Travelers are walking through an airport terminal.","Travelers are waiting at a bus stop.","Travelers are boarding a train.","Travelers are checking into a hotel."]'::jsonb, 'Travelers are walking through an airport terminal.', '照片場景是機場大廳，旅客拉著行李箱走路。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e22227b7-13d3-4456-80c9-af8b8670d7d3', id, 2, 'Which statement best describes the photo?', '["A woman is looking up at a departure board.","A woman is buying a ticket at a counter.","A woman is sleeping on a bench.","A woman is reading a newspaper."]'::jsonb, 'A woman is looking up at a departure board.', '女士站在出發看板前抬頭看航班資訊。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '739caf5b-5efd-4b00-8e3d-8c8c3bcc5574', id, 3, 'Which statement best describes the photo?', '["A man is putting a suitcase on a luggage cart.","A man is taking a suitcase off a bus.","A man is opening a suitcase on the floor.","A man is carrying a suitcase up the stairs."]'::jsonb, 'A man is putting a suitcase on a luggage cart.', '男士正把大行李箱放上行李推車。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '8ef33cdc-7be7-4781-ab08-b9e78cb36239', id, 4, 'Which statement best describes the photo?', '["Some people are waiting in line at a check-in counter.","Some people are waiting in line at a bank.","Some people are waiting in line at a restaurant.","Some people are waiting in line at a cinema."]'::jsonb, 'Some people are waiting in line at a check-in counter.', '幾位旅客正在服務櫃檯前排隊辦理登機手續。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '43c5ddbc-d675-42ce-9d95-9beb79216281', id, 5, 'Which statement best describes the photo?', '["A woman is holding a mobile phone.","A woman is holding a boarding pass.","A woman is holding a cup of tea.","A woman is holding a camera."]'::jsonb, 'A woman is holding a mobile phone.', '女士手裡拿著手機。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '5e8b4ad7-dc75-4dba-a615-161aa636761a', id, 6, 'Which statement best describes the photo?', '["Several backpacks are lying on the floor.","Several backpacks are hanging on the wall.","Several backpacks are sitting on chairs.","Several backpacks are inside a taxi."]'::jsonb, 'Several backpacks are lying on the floor.', '地上放著幾個背包和手提袋。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('a79a182d-34e3-48d9-817c-c8b8e02843f8', 'toeic', '1', '倉庫盤點', 'In a large warehouse, a worker is standing in front of a tall shelf, checking the goods stored there. The warehouse is spacious, with rows of high shelves stretching into the distance. The worker is wearing a yellow safety helmet and a dark blue work vest. He is looking up at the top shelf as he counts the items. In his left hand, the worker is holding a clipboard with a checklist attached to it. He is writing down numbers as he compares the list with the goods on the shelf. The shelves around him are filled with cardboard boxes, and each box has a white label stuck on its front. The boxes are stacked in neat rows, one on top of another. A yellow forklift is parked in the wide aisle between the shelves. Its forks are lowered to the floor, and no one is sitting in the driver seat. On a wooden pallet nearby, several boxes of newly delivered goods are stacked in a pile. The pallet is sitting on the floor at the end of the aisle, ready to be moved.', '', 'medium', 3)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3f90a858-da62-4a2c-9ab3-92907492069a', id, 1, 'Which statement best describes the photo?', '["A worker is checking goods on shelves in a warehouse.","A worker is building a house.","A worker is cleaning an office.","A worker is driving a delivery truck."]'::jsonb, 'A worker is checking goods on shelves in a warehouse.', '照片中的工人在倉庫貨架前核對貨物。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '0890e579-3c72-40c4-a31f-7fe88696fd4b', id, 2, 'Which statement best describes the photo?', '["The worker is wearing a safety helmet.","The worker is wearing a raincoat.","The worker is wearing a suit and tie.","The worker is wearing a chef''s hat."]'::jsonb, 'The worker is wearing a safety helmet.', '工人戴著安全帽。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '5f8e171f-7792-4213-a122-1266ca93fd13', id, 3, 'Which statement best describes the photo?', '["The worker is holding a clipboard.","The worker is holding a hammer.","The worker is holding a paintbrush.","The worker is holding a shopping bag."]'::jsonb, 'The worker is holding a clipboard.', '工人手裡拿著寫字板核對貨物。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd1fbfd8a-d98e-4e27-a927-41850065a7fa', id, 4, 'Which statement best describes the photo?', '["The shelves are filled with labeled boxes.","The shelves are filled with books.","The shelves are filled with clothes.","The shelves are completely empty."]'::jsonb, 'The shelves are filled with labeled boxes.', '貨架上整齊堆著貼有標籤的紙箱。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '2ea6fa19-3d78-4b07-be05-cd23526d594b', id, 5, 'Which statement best describes the photo?', '["A forklift is parked in the aisle.","A forklift is parked outside the building.","A forklift is lifting a car.","A forklift is being repaired."]'::jsonb, 'A forklift is parked in the aisle.', '一台堆高機停在走道上。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '73a93413-0377-4d19-af2a-ae63d5a033ec', id, 6, 'Which statement best describes the photo?', '["Some boxes are stacked on a wooden pallet.","Some boxes are stacked on a dining table.","Some boxes are stacked on a bus.","Some boxes are stacked in a garden."]'::jsonb, 'Some boxes are stacked on a wooden pallet.', '木棧板上放著幾箱剛送到的商品。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('34502df5-c73c-45d6-af35-03aeab186ecf', 'toeic', '1', '咖啡廳裡的工作', 'In a cozy coffee shop, several customers are sitting at small wooden tables, talking and relaxing. Soft music is playing, and the smell of fresh coffee fills the air. A young woman is sitting at a table by the window, working on her laptop. The sunlight is falling on her keyboard as she types. A cup of coffee is sitting on the table in front of the woman, next to an open notebook and a pen. Steam is rising slowly from the hot coffee. Behind the counter, a barista in a black apron is pouring hot milk into a coffee cup. He is holding a small metal jug in one hand and watching the cup carefully. Cakes and slices of bread are displayed in a glass case beside the counter. The pastries are arranged in neat rows on white plates. Near the door, a chalkboard is leaning against the wall, and it lists the specials for today in white chalk. A small drawing of a coffee cup is sketched at the top of the board.', '', 'medium', 4)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'cc0d938e-c638-493e-a656-bfa9e2ef5d3b', id, 1, 'Which statement best describes the photo?', '["People are sitting at tables in a coffee shop.","People are sitting in a classroom.","People are sitting in a hospital waiting room.","People are sitting on a train."]'::jsonb, 'People are sitting at tables in a coffee shop.', '照片場景是咖啡廳，客人坐在桌子旁。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'eb31061f-2821-4ce6-941f-407eb5a113e8', id, 2, 'Which statement best describes the photo?', '["A woman is working on a laptop by the window.","A woman is washing dishes in a kitchen.","A woman is reading a book in a library.","A woman is paying at a cash register."]'::jsonb, 'A woman is working on a laptop by the window.', '年輕女子靠窗用筆記型電腦工作。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '028710c6-3291-46c7-aac2-d9d75ecfd792', id, 3, 'Which statement best describes the photo?', '["A cup of coffee is sitting on the woman''s table.","A cup of coffee is sitting on the floor.","A cup of coffee is sitting on the counter.","A cup of coffee is sitting in a bag."]'::jsonb, 'A cup of coffee is sitting on the woman''s table.', '女子的桌上放著一杯咖啡和筆記本。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'a81c4da8-ec21-4248-aba4-aabea90af1a2', id, 4, 'Which statement best describes the photo?', '["A barista is pouring milk into a cup behind the counter.","A barista is cleaning a table.","A barista is taking an order at a table.","A barista is closing the shop."]'::jsonb, 'A barista is pouring milk into a cup behind the counter.', '咖啡師在櫃檯後把熱牛奶倒入咖啡杯。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'ab62a2d9-a744-42a7-a06c-3f48bcfb66e7', id, 5, 'Which statement best describes the photo?', '["Cakes and bread are displayed in a glass case.","Cakes and bread are displayed on the floor.","Cakes and bread are displayed in a window of a bookstore.","Cakes and bread are displayed on a bus."]'::jsonb, 'Cakes and bread are displayed in a glass case.', '玻璃展示櫃裡擺著蛋糕和麵包。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e3c38a72-c905-4295-99cb-a2c33a020c9c', id, 6, 'Which statement best describes the photo?', '["A chalkboard near the door lists today''s specials.","A chalkboard near the door lists train times.","A chalkboard near the door lists hotel prices.","A chalkboard near the door is blank."]'::jsonb, 'A chalkboard near the door lists today''s specials.', '門口的黑板寫著今日特餐。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('5c09a5cd-5894-48f4-8a89-e9f823b3fd3a', 'toeic', '1', '會議簡報', 'In a large conference room, a man in a dark suit is standing in front of a projection screen, giving a presentation to an audience. He is explaining the sales results of the company for the last quarter. The screen behind him shows a colorful pie chart and several lines of text. The largest slice of the pie chart is colored blue and marked with a percentage. The speaker is holding a small presentation remote in his right hand. He is pressing a button on the remote to move to the next slide. About ten people in the audience are sitting in rows in front of him, and most of them are taking notes in their notebooks. Their pens are moving quickly as they write down the key numbers. One woman in the audience, sitting in the second row, has raised her hand, as if she wants to ask a question. She is looking at the speaker and waiting for him to notice her. On the long conference table in front of the audience, there are several bottles of water, paper cups, and piles of printed handouts. A projector at the back of the room is running quietly.', '', 'hard', 5)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b6a974db-33f5-4c7e-bffd-26f3b5e578be', id, 1, 'Which statement best describes the photo?', '["A man is giving a presentation to an audience.","A man is watching a film in a cinema.","A man is teaching children in a school.","A man is fixing a projector."]'::jsonb, 'A man is giving a presentation to an audience.', '男士站在投影螢幕前向聽眾說明銷售數字。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b1bad4ef-75fb-4322-acb6-8b06ef571011', id, 2, 'Which statement best describes the photo?', '["The screen shows a pie chart and some text.","The screen shows a weather forecast.","The screen shows a football match.","The screen is turned off."]'::jsonb, 'The screen shows a pie chart and some text.', '螢幕上顯示圓餅圖和幾行文字。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd3141a07-3b8e-49f5-a3f8-08273acd08ef', id, 3, 'Which statement best describes the photo?', '["The speaker is holding a presentation remote.","The speaker is holding a microphone.","The speaker is holding a book.","The speaker is holding a camera."]'::jsonb, 'The speaker is holding a presentation remote.', '男士手裡拿著簡報筆。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4b1bf69d-7bf5-4778-b221-c468595f4715', id, 4, 'Which statement best describes the photo?', '["Most of the audience members are taking notes.","Most of the audience members are sleeping.","Most of the audience members are eating lunch.","Most of the audience members are leaving the room."]'::jsonb, 'Most of the audience members are taking notes.', '大多數聽眾正在筆記本上寫字。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '8144b18c-4e86-4003-9a87-94cbfb7bbb03', id, 5, 'Which statement best describes the photo?', '["A woman in the audience has raised her hand.","A woman in the audience has stood up to leave.","A woman in the audience is answering a phone call.","A woman in the audience is holding a baby."]'::jsonb, 'A woman in the audience has raised her hand.', '有一位女士舉起了手，似乎想提問。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '79ad7b14-6b19-44d0-8203-43c022d48f00', id, 6, 'Which statement best describes the photo?', '["Bottles of water and handouts are on the conference table.","Bottles of water and handouts are on the floor.","Bottles of water and handouts are in a bag.","Bottles of water and handouts are on a bookshelf."]'::jsonb, 'Bottles of water and handouts are on the conference table.', '會議桌上放著礦泉水、紙杯和講義。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('3dd0fc00-7a76-40aa-8aeb-5bd29ce08503', 'toeic', '1', '飯店櫃檯', 'In the lobby of a large hotel, a receptionist is standing behind the front desk, handing a key card to a guest who has just arrived. The receptionist is smiling as she holds out the small white card. The guest is wearing a dark suit, and a black suitcase and a brown briefcase are standing on the floor next to him. He has just put down his bags to take the key card. A vase of fresh flowers is sitting on the reception counter, next to a small bell. The flowers are white and yellow, and they brighten the whole desk. Across the lobby, a traveler is sitting on a comfortable sofa, reading a newspaper. A low coffee table is placed in front of the sofa, with a few magazines on it. A large landscape painting is hanging on the wall behind the sofas. The painting shows green mountains, a blue lake, and a small wooden house. There is a computer and a telephone on the reception counter, beside the vase of flowers. The receptionist uses the computer to check room availability for arriving guests.', '', 'medium', 6)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3e5ff408-f784-4d49-8c1e-6144333d6a74', id, 1, 'Which statement best describes the photo?', '["A receptionist is handing a key card to a guest.","A receptionist is handing a menu to a guest.","A receptionist is handing a ticket to a guest.","A receptionist is handing a map to a guest."]'::jsonb, 'A receptionist is handing a key card to a guest.', '櫃檯人員正把房卡遞給剛抵達的客人。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b225d262-13a8-45a0-ae0b-846dcd2542e2', id, 2, 'Which statement best describes the photo?', '["A suitcase and a briefcase are standing next to the guest.","A suitcase and a briefcase are standing outside the hotel.","A suitcase and a briefcase are standing on the counter.","A suitcase and a briefcase are standing in an elevator."]'::jsonb, 'A suitcase and a briefcase are standing next to the guest.', '客人旁邊放著黑色行李箱和公事包。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'f2954835-96dd-4927-842f-e87f4e7beb3d', id, 3, 'Which statement best describes the photo?', '["A vase of fresh flowers is sitting on the reception counter.","A vase of fresh flowers is sitting on the floor.","A vase of fresh flowers is sitting on a sofa.","A vase of fresh flowers is sitting in a taxi."]'::jsonb, 'A vase of fresh flowers is sitting on the reception counter.', '櫃檯上放著插有鮮花的花瓶。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '59eeb153-66a8-433a-b9f6-374dc57c6944', id, 4, 'Which statement best describes the photo?', '["A traveler is sitting on a sofa reading a newspaper.","A traveler is sitting on a sofa watching television.","A traveler is sitting on a sofa eating breakfast.","A traveler is sitting on a sofa talking on the phone."]'::jsonb, 'A traveler is sitting on a sofa reading a newspaper.', '一位旅客坐在沙發上看報紙。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'cb84c889-045c-4fcb-88e6-da115a3b1ef6', id, 5, 'Which statement best describes the photo?', '["A large landscape painting is hanging on the wall.","A large landscape painting is hanging on the door.","A large landscape painting is leaning against a sofa.","A large landscape painting is lying on the floor."]'::jsonb, 'A large landscape painting is hanging on the wall.', '牆上掛著一幅大型風景畫。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd31a48fe-e86f-4338-8223-fa199b07b087', id, 6, 'Which statement best describes the photo?', '["There is a computer and a telephone on the counter.","There is a computer and a telephone on the sofa.","There is a computer and a telephone in the garden.","There is a computer and a telephone in the guest''s bag."]'::jsonb, 'There is a computer and a telephone on the counter.', '櫃檯上放著一台電腦和一部電話。' FROM listening_sets WHERE zone = 'toeic' AND part = '1' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('8b14b9dc-0902-45da-ae59-d017c90ff5f0', 'toeic', '2', '辦公室日常', '請聽問題，選出最適合的回答。
1. Has the meeting been moved to Friday?
2. Could you send me the report by noon?
3. Who is in charge of the new project?
4. Where did you put the keys to the storage room?
5. Would you like coffee or tea?', '', 'easy', 1)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '9b0410e0-f782-478c-87fa-eed198062a2f', id, 1, 'Has the meeting been moved to Friday?', '["Yes, it starts at ten on Friday morning.","No, I don''t like meetings.","The meeting room is on the third floor."]'::jsonb, 'Yes, it starts at ten on Friday morning.', '問題問會議是否改到星期五，回答確認時間最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '7aa2ded7-848e-470a-914d-0423e3951581', id, 2, 'Could you send me the report by noon?', '["Of course, I will email it to you this morning.","The report is on my desk.","I read the report yesterday."]'::jsonb, 'Of course, I will email it to you this morning.', '請求在中午前寄出報告，答應並說明會寄 email 最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3461625d-83a9-4133-9a8c-d60b3212164a', id, 3, 'Who is in charge of the new project?', '["Ms. Lin from the marketing team.","The project starts next month.","We have a new office."]'::jsonb, 'Ms. Lin from the marketing team.', '問題問負責人是誰，回答說出人名最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '6caa9b7a-ed89-4406-b5c8-dcdac6de779e', id, 4, 'Where did you put the keys to the storage room?', '["In the top drawer of my desk.","The storage room is very large.","I lost my keys last year."]'::jsonb, 'In the top drawer of my desk.', '問題問鑰匙放在哪裡，回答地點最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4dbdd703-dc05-4167-ac60-152379d4edfa', id, 5, 'Would you like coffee or tea?', '["Tea, please, with a little sugar.","I drink water every day.","Coffee is my favorite drink."]'::jsonb, 'Tea, please, with a little sugar.', '二選一的問題，回答選茶並補充細節最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('b94f0fe2-26cd-4e2d-9e62-8b61ef1807d5', 'toeic', '2', '客戶與訂單', '請聽問題，選出最適合的回答。
1. When will the shipment arrive?
2. How many copies do you need?
3. Did the client approve the new design?
4. Can we extend the deadline by two days?
5. What is the total cost of the order?', '', 'easy', 2)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '1ff48ea1-98ec-47b5-878e-ae482c5b186e', id, 1, 'When will the shipment arrive?', '["It should arrive on Thursday morning.","The shipment is very heavy.","We sent it by truck."]'::jsonb, 'It should arrive on Thursday morning.', '問題問何時到貨，回答時間最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'cc176292-6f91-439d-9fb3-66d02d6ae69e', id, 2, 'How many copies do you need?', '["Please print fifty copies.","The copies are on the desk.","I need a copy machine."]'::jsonb, 'Please print fifty copies.', '問題問需要幾份，回答數量最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '0e0b850d-18b8-495c-8132-f837d32ba9c9', id, 3, 'Did the client approve the new design?', '["Yes, they loved it and asked us to start production.","The design is very colorful.","Our client works in Taipei."]'::jsonb, 'Yes, they loved it and asked us to start production.', '問題問客戶是否核准設計，回答確認並補充後續最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '74b28931-769c-471c-b0d1-9963960538f1', id, 4, 'Can we extend the deadline by two days?', '["I think that should be fine. Let me check with the manager.","The deadline is very important.","We always meet our deadlines."]'::jsonb, 'I think that should be fine. Let me check with the manager.', '問題問能否延期兩天，回答表示應該可以並會確認最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '6596d12f-d898-4a0d-9a43-0028e3eb4b5b', id, 5, 'What is the total cost of the order?', '["It comes to twelve thousand dollars.","The order was placed yesterday.","We have many orders this month."]'::jsonb, 'It comes to twelve thousand dollars.', '問題問訂單總金額，回答金額最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('ac56bf0b-b563-4648-9c43-369418fc0449', 'toeic', '2', '差旅安排', '請聽問題，選出最適合的回答。
1. What time does the flight leave?
2. Have you booked a hotel in Taipei?
3. Do you need a ride to the airport?
4. How long will you stay in Singapore?
5. Did you remember your passport?', '', 'medium', 3)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b3889d85-dc48-4eb7-8a5f-4e6a0153efc8', id, 1, 'What time does the flight leave?', '["It leaves at seven forty-five in the morning.","The flight is very comfortable.","I like to fly in the morning."]'::jsonb, 'It leaves at seven forty-five in the morning.', '問題問班機幾點起飛，回答時間最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'fea5e9ba-fada-4b28-97b5-28eab9d70058', id, 2, 'Have you booked a hotel in Taipei?', '["Yes, I booked a room near the office.","Taipei is a beautiful city.","I travel to Taipei often."]'::jsonb, 'Yes, I booked a room near the office.', '問題問是否訂好飯店，回答確認並說明地點最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'c8e4f0cb-c86e-4fb5-92d8-4f4fb5f70568', id, 3, 'Do you need a ride to the airport?', '["Yes, please. That would be a great help.","The airport is very busy today.","I took a taxi last time."]'::jsonb, 'Yes, please. That would be a great help.', '問題問是否需要接送，回答接受幫助最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '534a6658-2ec3-4947-82cb-dfdb65561ec4', id, 4, 'How long will you stay in Singapore?', '["For three nights, and then I will fly home.","Singapore is very hot in summer.","I stayed in Singapore last year."]'::jsonb, 'For three nights, and then I will fly home.', '問題問停留多久，回答天數最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'dce5cf8e-629b-4b17-88d6-e69189599990', id, 5, 'Did you remember your passport?', '["Yes, it is in my bag already.","My passport photo is old.","I need a new passport soon."]'::jsonb, 'Yes, it is in my bag already.', '問題問是否帶了護照，回答確認已放在包裡最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('eedc5f93-c056-476d-b38e-a30ec464f92a', 'toeic', '2', '會議與日程', '請聽問題，選出最適合的回答。
1. Are you free tomorrow morning?
2. Why was the meeting cancelled?
3. Who will take notes today?
4. Should we invite the marketing team?
5. What time does the workshop start?', '', 'medium', 4)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '759380c4-e44e-4ac4-a1d3-7c34d8a055ce', id, 1, 'Are you free tomorrow morning?', '["Yes, I am free until eleven.","Tomorrow is Tuesday.","I like mornings."]'::jsonb, 'Yes, I am free until eleven.', '問題問明早是否有空，回答有空到幾點最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '27989bfe-56e7-47dc-872d-5a64ac70cc23', id, 2, 'Why was the meeting cancelled?', '["Because the manager is sick today.","The meeting room is large.","Meetings are usually on Mondays."]'::jsonb, 'Because the manager is sick today.', '問題問取消原因，回答原因最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4e3e46a0-0e2a-4b01-94aa-10b3b9505c98', id, 3, 'Who will take notes today?', '["I will do it. I have my notebook ready.","The notes are on the table.","We took notes last week."]'::jsonb, 'I will do it. I have my notebook ready.', '問題問誰做紀錄，回答自願擔任最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'ae3a69ea-a1c4-44d5-a1e9-efde9fc7e33a', id, 4, 'Should we invite the marketing team?', '["Yes, their ideas would be very helpful.","The marketing team works on the fifth floor.","We invited them last year."]'::jsonb, 'Yes, their ideas would be very helpful.', '問題問是否邀請行銷團隊，回答贊成並說明理由最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '7aab8a92-0bdb-4844-8f76-9c86a595c187', id, 5, 'What time does the workshop start?', '["It starts at two o''clock in the afternoon.","The workshop is very useful.","We hold workshops every month."]'::jsonb, 'It starts at two o''clock in the afternoon.', '問題問研討會幾點開始，回答時間最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('aec71b31-0117-49ca-b772-4e88535bd785', 'toeic', '2', '辦公設備與支援', '請聽問題，選出最適合的回答。
1. Is the printer working now?
2. Can you help me set up my new laptop?
3. Where is the nearest post office?
4. How do I access the shared drive?
5. Did IT fix the network problem?', '', 'hard', 5)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '9165b699-5675-4c24-9894-81fbc25a552d', id, 1, 'Is the printer working now?', '["Not yet. The technician is still looking at it.","The printer is next to the window.","I printed the report yesterday."]'::jsonb, 'Not yet. The technician is still looking at it.', '問題問印表機是否修好，回答還沒修好最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '682c8097-b772-472d-82fc-36376d61d693', id, 2, 'Can you help me set up my new laptop?', '["Sure, bring it over and I will take a look.","My laptop is brand new.","Laptops are very expensive now."]'::jsonb, 'Sure, bring it over and I will take a look.', '請求協助設定筆電，答應幫忙最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b23430ea-e635-4f9d-8adc-7fd894eea87f', id, 3, 'Where is the nearest post office?', '["It is just across the street from the bank.","The post office opens at nine.","I went to the post office yesterday."]'::jsonb, 'It is just across the street from the bank.', '問題問最近的郵局在哪裡，回答地點最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'fd36f4a9-bb0a-45a9-a6e1-658fd8fc1ba2', id, 4, 'How do I access the shared drive?', '["Log in with your work email and click on the drive icon.","The shared drive is very large.","I use the shared drive every day."]'::jsonb, 'Log in with your work email and click on the drive icon.', '問題問如何使用共用硬碟，回答操作步驟最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3492add6-ed7b-4313-932c-fcf9d927fd19', id, 5, 'Did IT fix the network problem?', '["Yes, everything is working again now.","The network is very slow today.","IT works on the second floor."]'::jsonb, 'Yes, everything is working again now.', '問題問資訊部門是否修好網路，回答確認已修好最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('cf964780-e842-4b62-91a6-f9d20d221510', 'toeic', '2', '活動與公告', '請聽問題，選出最適合的回答。
1. When is the company picnic?
2. Who is organizing the training session?
3. Do we need to bring anything to the event?
4. Has the new policy been announced yet?
5. Where will the award ceremony be held?', '', 'hard', 6)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '26d30db3-f190-4336-90a8-8ffccea9dfbd', id, 1, 'When is the company picnic?', '["It is scheduled for Saturday, June 14th.","The picnic was a lot of fun.","We have a picnic every year."]'::jsonb, 'It is scheduled for Saturday, June 14th.', '問題問公司野餐何時舉行，回答日期最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '7545127e-4a07-4bfd-be0e-32defd04964b', id, 2, 'Who is organizing the training session?', '["Ms. Huang from Human Resources is in charge.","The training session is very popular.","Training sessions are held monthly."]'::jsonb, 'Ms. Huang from Human Resources is in charge.', '問題問誰負責籌辦培訓，回答人名最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '7e71ff68-c18e-4189-addd-4ec46cbbe89f', id, 3, 'Do we need to bring anything to the event?', '["Just bring yourself. Food and drinks will be provided.","The event starts at noon.","Many people will attend the event."]'::jsonb, 'Just bring yourself. Food and drinks will be provided.', '問題問是否需要攜帶物品，回答不用帶最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '59fa8b79-647a-4ae6-9a16-79d9f26395af', id, 4, 'Has the new policy been announced yet?', '["Yes, the manager sent an email about it this morning.","The new policy is very strict.","Policies change every year."]'::jsonb, 'Yes, the manager sent an email about it this morning.', '問題問新政策是否已公告，回答確認並說明方式最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b6a8792d-4425-469a-8487-81b1f98bba51', id, 5, 'Where will the award ceremony be held?', '["In the main hall on the tenth floor.","The award ceremony is very important.","We hold the ceremony every December."]'::jsonb, 'In the main hall on the tenth floor.', '問題問頒獎典禮在哪裡舉行，回答地點最適合。' FROM listening_sets WHERE zone = 'toeic' AND part = '2' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('77e5c22d-f81f-429c-950b-fb6e2fe03b53', 'toeic', '3', '會議改期與訂單', 'Conversation 1
Ms. Chen: Good morning, David. I need to move our meeting with the client. Something urgent came up.
Mr. Wang: Of course. When would you like to reschedule it? The client is free on Thursday afternoon or Friday morning.
Ms. Chen: Friday morning works better for me. Can we meet at ten o''clock in the small conference room?
Mr. Wang: That should be fine. I will send an email to the client and book the room right away.
Ms. Chen: Thank you. Please also prepare the sales figures for the first quarter. The client will want to see them.
Mr. Wang: No problem. I will have everything ready by Thursday.

Conversation 2
Ms. Lin: Hello, this is Grace Lin from Bright Office Supplies. I am calling about order number 4521.
Mr. Park: Yes, Ms. Lin. How can I help you?
Ms. Lin: We received only half of the chairs we ordered. Twenty chairs are missing, and we need them before next Monday.
Mr. Park: I am very sorry about that. It looks like the second truck was delayed by bad weather. It should arrive tomorrow morning.
Ms. Lin: That is good to hear. Could you please call me as soon as the chairs arrive?
Mr. Park: Certainly. I will call you first thing tomorrow.

Conversation 3
Mr. Lee: Anna, have you looked at the budget for the new advertising campaign?
Ms. Wu: Yes, I have. We have fifty thousand dollars for the whole year, but we have already spent thirty thousand in the first six months.
Mr. Lee: That is more than I expected. Where did most of the money go?
Ms. Wu: Most of it went to online ads and the spring trade show. The trade show alone cost twelve thousand dollars.
Mr. Lee: I see. Then we need to be careful for the rest of the year. Let us cut the magazine ads and focus on social media.
Ms. Wu: Good idea. Social media costs less, and we can reach more young customers that way.', '', 'easy', 1)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4679794b-48ff-4d79-8f4e-3ef627b81537', id, 1, 'According to Conversation 1, when will the meeting with the client take place?', '["Friday morning at ten o''clock","Thursday afternoon at three o''clock","Monday morning at nine o''clock","Wednesday afternoon at two o''clock"]'::jsonb, 'Friday morning at ten o''clock', '對話中決定改到星期五早上十點，在小會議室舉行。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd58d2442-fd2f-4496-9e83-7f30bbe22222', id, 2, 'According to Conversation 1, what will Mr. Wang prepare?', '["The sales figures for the first quarter","A new contract for the client","A list of new products","The minutes of the last meeting"]'::jsonb, 'The sales figures for the first quarter', '陳女士請他準備第一季的銷售數字。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'ee00d3f1-f59d-4f68-8717-3afc0dc67c13', id, 3, 'According to Conversation 1, where will the meeting be held?', '["In the small conference room","In the client''s office","In the large meeting hall","In a restaurant"]'::jsonb, 'In the small conference room', '對話中提到在小會議室見面。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd4481d26-bde8-43eb-9b37-20e52809eb05', id, 4, 'According to Conversation 2, what is the problem with order number 4521?', '["Twenty chairs are missing","The chairs are the wrong color","The chairs arrived too early","The order was sent to the wrong address"]'::jsonb, 'Twenty chairs are missing', '林女士說只收到一半的椅子，少了二十張。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '2fa50d58-c261-403a-a128-a7a08660f16b', id, 5, 'According to Conversation 2, why was the delivery delayed?', '["The second truck was delayed by bad weather","The warehouse was closed for a holiday","The driver got lost on the way","The factory ran out of materials"]'::jsonb, 'The second truck was delayed by bad weather', '朴先生說第二輛卡車因天氣不好而延誤。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'f9e15d5c-2e04-476c-8330-3ff0a3c6fe1b', id, 6, 'According to Conversation 2, what will Mr. Park do tomorrow?', '["Call Ms. Lin as soon as the chairs arrive","Send a new bill to Ms. Lin","Visit the customer''s office","Cancel the rest of the order"]'::jsonb, 'Call Ms. Lin as soon as the chairs arrive', '朴先生答應椅子一到就馬上打電話給林女士。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4a0f2d5c-1bcd-45e4-a87d-ddf4ac38e5bf', id, 7, 'According to Conversation 3, how much of the advertising budget has been spent?', '["Thirty thousand dollars","Twelve thousand dollars","Fifty thousand dollars","Twenty thousand dollars"]'::jsonb, 'Thirty thousand dollars', '全年預算五萬美元，上半年已花了三萬美元。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '43c40850-aa1b-40af-924e-7fe6b8d7b00c', id, 8, 'According to Conversation 3, what cost twelve thousand dollars?', '["The spring trade show","The online ads","The magazine ads","The social media campaign"]'::jsonb, 'The spring trade show', '春季貿易展覽會花了一萬兩千美元。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '72439748-7e43-4494-944a-6dc82834e556', id, 9, 'According to Conversation 3, what will the company do for the rest of the year?', '["Cut the magazine ads and focus on social media","Spend more money on trade shows","Stop all advertising","Hire a new advertising manager"]'::jsonb, 'Cut the magazine ads and focus on social media', '李先生決定取消雜誌廣告，改以社群媒體為主。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('6479b13b-e1e1-4949-a7db-138e6345cad0', 'toeic', '3', '差旅與新人入職', 'Conversation 1
Ms. Ho: Hi, Tom. I need to plan my business trip to Hong Kong next month. Can you help me?
Mr. Chen: Sure. When are you planning to go?
Ms. Ho: I need to be there for the trade fair on the 18th, so I would like to fly out on the 16th and return on the 20th.
Mr. Chen: Let me check the flights. There is a morning flight at 8:30 and an evening flight at 6:15. Which do you prefer?
Ms. Ho: The morning flight, please. And could you book a hotel near the convention center?
Mr. Chen: Of course. I will send you the details by email this afternoon.

Conversation 2
Mr. Huang: Welcome to our company, Kevin. I am Peter Huang from Human Resources. Today I will show you around the office.
Mr. Liu: Thank you, Mr. Huang. I am very excited to start.
Mr. Huang: First, here is your employee card. You will need it to enter the building. Your desk is on the fourth floor, next to the sales team.
Mr. Liu: Great. When does the training program start?
Mr. Huang: It starts tomorrow at nine o''clock in the training room. The program lasts for two weeks.
Mr. Liu: That sounds good. Is there anything I should prepare?
Mr. Huang: Just bring your ID card and a notebook. We will provide everything else.

Conversation 3
Ms. Yang: Mark, have you heard about the office move?
Mr. Lin: Yes, I heard we are moving to the new building on Nanjing Road next month. Is that right?
Ms. Yang: That is right. The move will take place over the weekend of the 12th, so we will not lose any working days.
Mr. Lin: That is good news. Will we have bigger offices there?
Ms. Yang: Yes, the new office is much larger. Each team will have its own meeting room, and there will be a new lunchroom on the top floor.
Mr. Lin: Wonderful. Do we need to pack our own things?
Ms. Yang: Yes, please pack your personal items by Friday the 11th. The moving company will handle the desks and computers.', '', 'easy', 2)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'a5a64f15-3622-4b3d-942b-c2fdbdc1b9e3', id, 1, 'According to Conversation 1, when does Ms. Ho want to fly to Hong Kong?', '["On the 16th","On the 18th","On the 20th","On the 15th"]'::jsonb, 'On the 16th', '何女士想在 16 日出發，18 日參加貿易展。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '412dcaf2-954a-436f-829a-d478f97fd6ab', id, 2, 'According to Conversation 1, which flight does Ms. Ho prefer?', '["The morning flight at 8:30","The evening flight at 6:15","The afternoon flight at 2:00","The night flight at 11:00"]'::jsonb, 'The morning flight at 8:30', '她選擇早上 8 點半的班機。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '95b08ee8-6335-4b3b-8687-7b23318155ee', id, 3, 'According to Conversation 1, what else does Ms. Ho ask Mr. Chen to do?', '["Book a hotel near the convention center","Rent a car at the airport","Change her return ticket","Buy tickets for the trade fair"]'::jsonb, 'Book a hotel near the convention center', '她請陳先生訂會議中心附近的飯店。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '29c8aa3a-3440-4cd0-a379-ac763450527a', id, 4, 'According to Conversation 2, what does Mr. Liu need to enter the building?', '["An employee card","A key to the office","A password","A visitor pass"]'::jsonb, 'An employee card', '黃先生給他員工卡，進大樓需要用到。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'a2428688-eed4-4aea-bd96-366a538ccfc9', id, 5, 'According to Conversation 2, when does the training program start?', '["Tomorrow at nine o''clock","Today at two o''clock","Next Monday at ten o''clock","In two weeks"]'::jsonb, 'Tomorrow at nine o''clock', '培訓課程明天早上九點在培訓室開始。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '2b2ca2b3-b89f-4d1e-8d54-5e560acf87a0', id, 6, 'According to Conversation 2, what should Mr. Liu bring?', '["His ID card and a notebook","His laptop and a camera","His lunch and a water bottle","His contract and a pen"]'::jsonb, 'His ID card and a notebook', '黃先生說只要帶身分證和筆記本，其他公司會提供。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '0a69bd2b-676a-4704-816e-81fe1629ba17', id, 7, 'According to Conversation 3, when will the office move take place?', '["Over the weekend of the 12th","On the first day of next month","During the spring holiday","At the end of this week"]'::jsonb, 'Over the weekend of the 12th', '搬遷將在 12 日那個週末進行，不會影響工作日。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '6de04630-8023-447d-8541-5c5269f7807a', id, 8, 'According to Conversation 3, what will the new office have?', '["A meeting room for each team and a new lunchroom","A swimming pool and a gym","A library and a movie room","A parking lot for visitors only"]'::jsonb, 'A meeting room for each team and a new lunchroom', '新辦公室每組都有自己的會議室，頂樓還有新的午餐室。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e5f93759-4711-4f82-bb3f-dce0ae53b234', id, 9, 'According to Conversation 3, what should employees do by Friday the 11th?', '["Pack their personal items","Clean the new office","Move the desks and computers","Hand in their employee cards"]'::jsonb, 'Pack their personal items', '員工要在 11 日星期五前打包好個人物品，搬家公司負責桌椅電腦。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('63b20b82-b3bc-4eb9-b3b5-a1311e672a9b', 'toeic', '3', '客戶服務與行銷', 'Conversation 1
Ms. Chen: Good afternoon, customer service. This is Lisa Chen. How may I help you?
Mr. Brown: Hello, I bought a coffee machine from your store last week, but it stopped working yesterday.
Ms. Chen: I am sorry to hear that. Do you still have the receipt?
Mr. Brown: Yes, I have it here. I bought it on the 5th of this month.
Ms. Chen: Good. Since it is still under warranty, we can repair it for free, or we can replace it with a new one.
Mr. Brown: I would prefer a replacement, please. I need it for my office.
Ms. Chen: No problem. Please bring the machine and the receipt to our store, and we will exchange it right away.

Conversation 2
Mr. Smith: Hi, Julia. The customer wants to return thirty boxes of paper. They say the paper is the wrong size.
Ms. Lee: That is strange. We always double-check the order before shipping. Did they order A4 or letter size?
Mr. Smith: They ordered A4, but they received letter size instead. I think the warehouse made a mistake.
Ms. Lee: I see. Please tell the customer we will pick up the wrong boxes tomorrow and send the correct ones the same day.
Mr. Smith: Should we also offer them a discount on their next order?
Ms. Lee: Yes, that is a good idea. A ten percent discount should make them happy.

Conversation 3
Mr. Davis: Emma, what do you think about the new marketing campaign for our sports shoes?
Ms. White: I think we should focus on young people. Most of our customers are between eighteen and thirty years old.
Mr. Davis: I agree. Where should we advertise?
Ms. White: Social media is the best choice. We can also work with popular video creators who talk about sports.
Mr. Davis: That sounds expensive. Do we have enough money in the budget?
Ms. White: Yes, we saved money by canceling the TV ads last month. We can use that money for the online campaign.
Mr. Davis: Excellent. Can you prepare a plan by next Wednesday?
Ms. White: Sure, I will have it ready by then.', '', 'medium', 3)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e4bc84b2-1a30-4b4d-91e3-a3c2f2aa3fc7', id, 1, 'According to Conversation 1, what is wrong with Mr. Brown''s coffee machine?', '["It stopped working","It is the wrong color","It arrived too late","It is too expensive"]'::jsonb, 'It stopped working', '布朗先生說咖啡機昨天停止運作了。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b1fb6c7f-a7a7-402d-b5ae-6ad8a21b13be', id, 2, 'According to Conversation 1, what does Ms. Chen offer to do?', '["Repair it for free or replace it with a new one","Give him his money back in cash","Send a technician to his home","Offer him a different brand"]'::jsonb, 'Repair it for free or replace it with a new one', '因為還在保固期內，可以免費維修或換新。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '85bea0b8-28c0-49af-aa7f-77d797adf5e2', id, 3, 'According to Conversation 1, what should Mr. Brown bring to the store?', '["The machine and the receipt","The box and the manual only","His ID card and a photo","The warranty card only"]'::jsonb, 'The machine and the receipt', '陳女士請他把機器和收據帶到店裡更換。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'dfaaa3d0-69fa-43fa-8eeb-7ae9628ba7dd', id, 4, 'According to Conversation 2, why does the customer want to return the paper?', '["They received the wrong size","The paper is damaged","The price was too high","They ordered too much"]'::jsonb, 'They received the wrong size', '客戶訂 A4 卻收到 letter 尺寸。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '892291dd-5daa-4a03-ada0-e7c2cc84af91', id, 5, 'According to Conversation 2, what will the company do tomorrow?', '["Pick up the wrong boxes and send the correct ones","Call the customer to apologize only","Close the warehouse for a day","Send a new bill to the customer"]'::jsonb, 'Pick up the wrong boxes and send the correct ones', '公司明天會收回錯誤的紙箱，當天寄出正確尺寸。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3d0cfed3-0c03-48ac-ade5-5c92f18633ac', id, 6, 'According to Conversation 2, what discount will the customer get?', '["Ten percent off their next order","Fifty percent off their next order","Free shipping for one year","A free box of paper"]'::jsonb, 'Ten percent off their next order', '李女士提議下次訂單打九折。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '10b1402b-e9d8-43d7-ae2a-71f8756f8080', id, 7, 'According to Conversation 3, who are the main customers for the sports shoes?', '["Young people between eighteen and thirty","Children under twelve","Business people over fifty","Professional athletes only"]'::jsonb, 'Young people between eighteen and thirty', '主要顧客是十八到三十歲的年輕人。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b7b4e267-98e9-436f-b3da-35eea988a868', id, 8, 'According to Conversation 3, how will the company pay for the online campaign?', '["With money saved by canceling TV ads","By borrowing money from the bank","By raising the price of the shoes","With money from a new investor"]'::jsonb, 'With money saved by canceling TV ads', '上個月取消電視廣告省下的錢可用於線上活動。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '24218c4d-4613-478f-ad9c-2d3215baefcb', id, 9, 'According to Conversation 3, when will Ms. White prepare the plan?', '["By next Wednesday","By tomorrow morning","By the end of the month","By next Friday"]'::jsonb, 'By next Wednesday', '懷特女士答應下星期三前準備好計畫。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('cd25bd0f-27c6-4f74-b8f9-b93e7d4cf75f', 'toeic', '3', '面試與供應商', 'Conversation 1
Ms. Wu: Good morning, Mr. Taylor. Thank you for coming in today. Please have a seat.
Mr. Taylor: Good morning. Thank you for inviting me.
Ms. Wu: I see from your resume that you worked for a trading company for five years. What did you do there?
Mr. Taylor: I was a sales manager. I handled more than twenty clients and helped increase sales by thirty percent.
Ms. Wu: That is impressive. Why do you want to leave your current job?
Mr. Taylor: I am looking for a new challenge. Your company is growing fast, and I would love to be part of it.
Ms. Wu: Well, we will call you next week to let you know our decision.

Conversation 2
Mr. Kim: Hello, Ms. Lopez. Thank you for meeting with me today. We need to talk about the price of the parts you supply to us.
Ms. Lopez: Hello, Mr. Kim. I understand prices are a concern, but our costs have gone up this year.
Mr. Kim: I know, but we order more than ten thousand parts every month. Could you give us a better price for such a large order?
Ms. Lopez: Let me think. If you increase your order to fifteen thousand parts, I can offer you a five percent discount.
Mr. Kim: That sounds fair. Can we also extend the payment period from thirty days to forty-five days?
Ms. Lopez: I think we can agree to that. I will send you the new contract tomorrow.

Conversation 3
Ms. Chen: Hi, James. The new computer system will be installed this weekend. Have you told everyone in the office?
Mr. Lee: Yes, I sent an email to all staff yesterday. The system will be down from Saturday morning until Sunday evening.
Ms. Chen: Good. Will people need training on the new system?
Mr. Lee: Yes, the training sessions will start next Monday. Each session lasts two hours, and everyone must attend one.
Ms. Chen: That is a good plan. What about the old files? Will they be moved to the new system?
Mr. Lee: Yes, the IT team will move all the files on Friday night, before the installation begins.', '', 'medium', 4)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e648f11c-98db-48a6-94c2-a2a6513af4f2', id, 1, 'According to Conversation 1, what did Mr. Taylor do at the trading company?', '["He was a sales manager","He was an accountant","He was a delivery driver","He was a computer engineer"]'::jsonb, 'He was a sales manager', '泰勒先生在貿易公司擔任業務經理。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'f3da515d-96c6-46eb-88ed-a108d6449444', id, 2, 'According to Conversation 1, what did Mr. Taylor achieve?', '["He helped increase sales by thirty percent","He opened a new branch office","He reduced costs by fifty percent","He hired twenty new workers"]'::jsonb, 'He helped increase sales by thirty percent', '他負責二十多位客戶，並協助業績成長三成。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '55ee8ed2-1fe5-4a8f-b161-22d7f4f67da7', id, 3, 'According to Conversation 1, why does Mr. Taylor want a new job?', '["He is looking for a new challenge","His company is closing down","He wants to move to another country","He is unhappy with his salary"]'::jsonb, 'He is looking for a new challenge', '他說想尋求新的挑戰，也欣賞這家公司快速成長。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3153dab5-f888-4c11-8115-9e97cd1b1b32', id, 4, 'According to Conversation 2, what discount does Ms. Lopez offer?', '["Five percent if the order increases to fifteen thousand parts","Ten percent on all orders","Five percent on the first order only","Fifteen percent if they pay in cash"]'::jsonb, 'Five percent if the order increases to fifteen thousand parts', '若訂單增至一萬五千個零件，可享五％折扣。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'ad028e2e-1b1c-4d18-96fd-5599f9969924', id, 5, 'According to Conversation 2, what does Mr. Kim ask for besides a discount?', '["To extend the payment period to forty-five days","To get free delivery for one year","To change the delivery address","To cancel the current contract"]'::jsonb, 'To extend the payment period to forty-five days', '金先生還要求把付款期限從三十天延長到四十五天。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '659a5a2c-6bb8-40ed-bc25-122db527d548', id, 6, 'According to Conversation 2, when will Ms. Lopez send the new contract?', '["Tomorrow","Next week","At the end of the month","In two days"]'::jsonb, 'Tomorrow', '羅培茲女士說明天會寄出新合約。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'bc66868e-be26-4eaa-b8e1-812f0bb5c4d3', id, 7, 'According to Conversation 3, when will the computer system be down?', '["From Saturday morning until Sunday evening","From Friday night until Monday morning","All of next week","From Sunday morning until Monday evening"]'::jsonb, 'From Saturday morning until Sunday evening', '系統將從星期六早上停機到星期日晚上。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '5d1919f5-f408-4ad5-80cc-3ef2493d748b', id, 8, 'According to Conversation 3, how long does each training session last?', '["Two hours","One hour","Three hours","Half a day"]'::jsonb, 'Two hours', '每場培訓兩小時，每個人都必須參加一場。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'dd93c628-474b-4dae-917c-0ce29aa78b2a', id, 9, 'According to Conversation 3, when will the old files be moved?', '["On Friday night","On Saturday morning","On Monday morning","After the training sessions"]'::jsonb, 'On Friday night', '資訊團隊將在星期五晚上安裝開始前移轉所有舊檔案。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('0d8af3bf-9fe1-4390-a762-05e5d46937a2', 'toeic', '3', '培訓與展覽', 'Conversation 1
Mr. Chen: Good afternoon, Sarah. I hear you are interested in our leadership training course. Is that right?
Ms. Lin: Yes, I am. I have been a team leader for one year, and I want to improve my skills.
Mr. Chen: That is a great idea. The course starts on the 5th of next month and runs for six weeks. Classes meet every Tuesday and Thursday evening.
Ms. Lin: That schedule works for me. How much does the course cost?
Mr. Chen: The full price is eight hundred dollars, but our company will pay half of it for employees who complete the course.
Ms. Lin: That is very generous. How do I sign up?
Mr. Chen: Just fill out the form on our website. The deadline is the 25th of this month.

Conversation 2
Ms. Wang: Hi, Alex. The trade show in Shanghai is only three weeks away. Are we ready?
Mr. Brown: Almost. We have booked our booth and printed the brochures, but we still need to ship the product samples.
Ms. Wang: When will the samples be ready?
Mr. Brown: The factory will finish them by Friday. Then we can send them by express delivery, and they should arrive in five days.
Ms. Wang: Good. Have you decided who will work at the booth?
Mr. Brown: Yes, you and I will be there, along with two people from the sales team. We need to wear our company uniforms.
Ms. Wang: No problem. I will also prepare a short presentation about our new products.

Conversation 3
Ms. Liu: Good morning, Mr. Park. I need some help with my travel expenses from last month.
Mr. Park: Of course. What seems to be the problem?
Ms. Liu: I submitted my receipts two weeks ago, but I have not received the money yet.
Mr. Park: Let me check. Ah, I see the problem. You forgot to sign the form, so the finance department could not process it.
Ms. Liu: Oh, I am sorry. Can I sign it now?
Mr. Park: Yes, please sign here. I will send it to finance today, and you should get the money within five working days.', '', 'hard', 5)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '818fd884-f399-42bd-8faf-243e10944061', id, 1, 'According to Conversation 1, how long does the leadership training course last?', '["Six weeks","One year","Three months","Two weeks"]'::jsonb, 'Six weeks', '課程下個月 5 日開始，為期六週。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '31507e19-6516-42ef-a6c7-617907c145b7', id, 2, 'According to Conversation 1, when do classes meet?', '["Every Tuesday and Thursday evening","Every Monday morning","Every Saturday afternoon","Every day at noon"]'::jsonb, 'Every Tuesday and Thursday evening', '課程在每週二和週四晚上上課。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3cfe0ecf-3a00-4e90-9190-7dafd32aae06', id, 3, 'According to Conversation 1, how much will Ms. Lin pay if she completes the course?', '["Four hundred dollars","Eight hundred dollars","Two hundred dollars","Nothing"]'::jsonb, 'Four hundred dollars', '全額八百美元，完成課程的員工公司負擔一半。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '1e8ccdef-9faa-4390-9ded-915e28b0f900', id, 4, 'According to Conversation 2, what still needs to be done for the trade show?', '["Ship the product samples","Book the booth","Print the brochures","Hire new staff"]'::jsonb, 'Ship the product samples', '攤位已訂、型錄已印好，只剩寄送產品樣品。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '47b70d48-82df-49fd-989e-91b7682e4f0f', id, 5, 'According to Conversation 2, how long will the express delivery take?', '["Five days","Three weeks","Two days","One week"]'::jsonb, 'Five days', '樣品星期五完成，以快遞寄出約五天會到。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3ea220a8-4732-4055-8528-0babac49d4a6', id, 6, 'According to Conversation 2, who will work at the booth?', '["Ms. Wang, Mr. Brown, and two people from the sales team","Only Mr. Brown","The factory workers","Four people from the marketing team"]'::jsonb, 'Ms. Wang, Mr. Brown, and two people from the sales team', '王女士、布朗先生和兩位業務團隊成員會在攤位工作。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '1accff35-8aa4-4343-aca9-e8984b397a21', id, 7, 'According to Conversation 3, why has Ms. Liu not received her money yet?', '["She forgot to sign the form","She lost her receipts","The finance department is closed","She submitted the wrong form"]'::jsonb, 'She forgot to sign the form', '她忘了在表格上簽名，財務部門無法處理。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'ee33c0c0-ff52-4811-9e4f-dddba978a4c5', id, 8, 'According to Conversation 3, when did Ms. Liu submit her receipts?', '["Two weeks ago","Last month","Yesterday","Five days ago"]'::jsonb, 'Two weeks ago', '她兩週前提交了收據。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'da35417b-48b0-491c-85d1-f19023a12f94', id, 9, 'According to Conversation 3, when should Ms. Liu get the money?', '["Within five working days","Within two weeks","Tomorrow morning","At the end of the month"]'::jsonb, 'Within five working days', '簽名後今天送交財務部，五個工作天內可收到款項。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('b3b3f088-0757-453c-b1bf-0684b09f2a4c', 'toeic', '3', '專案進度與考核', 'Conversation 1
Ms. Lin: Hi, Kevin. Can you give me an update on the new website project?
Mr. Chen: Sure. We finished the design last week, and we are now working on the main pages. About seventy percent of the work is done.
Ms. Lin: That is good progress. Will we finish on time?
Mr. Chen: I think so. The deadline is the 30th, and we should be ready by the 25th if everything goes well.
Ms. Lin: What about the online payment system? That part is very important.
Mr. Chen: We are testing it this week. So far, we have found only two small problems, and both are easy to fix.
Ms. Lin: Excellent. Please send me a written report by Friday.

Conversation 2
Mr. Wang: Good morning, Ms. Chang. I am calling about the lease for our office on Zhongshan Road.
Ms. Chang: Good morning, Mr. Wang. The current lease ends in three months, on March 31st. Would you like to renew it?
Mr. Wang: Yes, we would, but the rent has gone up a lot in the past two years. Could we discuss the price?
Ms. Chang: I understand. If you sign a three-year lease, the owner can keep the rent at the current level for the first year.
Mr. Wang: That sounds reasonable. Can we also add ten more parking spaces?
Ms. Chang: I will check with the owner and call you back tomorrow.

Conversation 3
Mr. Lin: Thank you for coming in, Julia. It is time for your annual review. Overall, your work this year has been excellent.
Ms. Wu: Thank you, Mr. Lin. I have really enjoyed working on the new product line.
Mr. Lin: Your sales numbers are the best on the team, and your customers always give you high marks. There is just one area to improve.
Ms. Wu: What is that?
Mr. Lin: Your monthly reports are sometimes late. If you can send them on time, everything will be perfect.
Ms. Wu: I understand. I will set a reminder on my calendar so I do not forget.
Mr. Lin: Good. We would also like to offer you a five percent raise starting next month.', '', 'hard', 6)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '412dfd2a-b569-4de7-a8b7-cb1850776d30', id, 1, 'According to Conversation 1, how much of the website project is done?', '["About seventy percent","About fifty percent","About ninety percent","About thirty percent"]'::jsonb, 'About seventy percent', '網站專案已完成約七成。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '67e373bf-51a4-4e9b-9249-4b0819afadc7', id, 2, 'According to Conversation 1, when is the deadline for the project?', '["The 30th","The 25th","Friday","The end of next month"]'::jsonb, 'The 30th', '專案截止日是 30 日，預計 25 日可完成。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4757663c-f9b3-40b9-b2b7-6c5b80252fb0', id, 3, 'According to Conversation 1, what is the team testing this week?', '["The online payment system","The website design","The email system","The new computers"]'::jsonb, 'The online payment system', '團隊本週正在測試線上付款系統。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '5266c590-f4d3-4d7e-9834-4a9a75cc88dc', id, 4, 'According to Conversation 2, when does the current office lease end?', '["On March 31st","In three weeks","At the end of this year","On January 31st"]'::jsonb, 'On March 31st', '目前租約三個月後到期，也就是 3 月 31 日。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd5723df7-e02e-4883-a3c0-3c5cf2724653', id, 5, 'According to Conversation 2, what does the owner offer for a three-year lease?', '["To keep the rent at the current level for the first year","To lower the rent by ten percent","To give them free parking for a year","To pay for the office repairs"]'::jsonb, 'To keep the rent at the current level for the first year', '若簽三年租約，第一年租金維持現有水準。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e5801718-eb3f-472e-b1cb-56ec8a11968b', id, 6, 'According to Conversation 2, what else does Mr. Wang ask for?', '["Ten more parking spaces","A bigger meeting room","A new air conditioner","A longer lunch break"]'::jsonb, 'Ten more parking spaces', '王先生還要求增加十個停車位。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'fe3e4e3c-903a-4c14-b05d-11b4f58ea9a6', id, 7, 'According to Conversation 3, what does Mr. Lin praise about Ms. Wu?', '["Her sales numbers are the best on the team","Her reports are always on time","Her English is excellent","Her designs are very creative"]'::jsonb, 'Her sales numbers are the best on the team', '林先生稱讚她的銷售數字是團隊最佳，客戶評價也很高。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '6462a9f9-ae75-455b-be54-c3488e0f44e2', id, 8, 'According to Conversation 3, what does Ms. Wu need to improve?', '["Sending her monthly reports on time","Answering customer phone calls","Working with other teams","Learning new computer skills"]'::jsonb, 'Sending her monthly reports on time', '她唯一的待改進之處是月報有時會遲交。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '55540dc6-747c-41f7-ae92-5d85f70fb4a1', id, 9, 'According to Conversation 3, what will Ms. Wu receive starting next month?', '["A five percent raise","A promotion to manager","Two extra weeks of vacation","A new company car"]'::jsonb, 'A five percent raise', '公司將從下個月起給她加薪五％。' FROM listening_sets WHERE zone = 'toeic' AND part = '3' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('96d99164-c533-40ea-a235-c5150424e4b9', 'toeic', '4', '機場與公司公告', 'Talk 1
Good morning, ladies and gentlemen. This is the final boarding call for flight BR 238 to Tokyo. Passengers are requested to proceed to gate 12 immediately. Please have your boarding pass and passport ready. The flight will depart in fifteen minutes. We would like to remind you that large bags must be stored in the overhead bins. Passengers traveling with small children may board early with the help of our ground staff. Please note that check-in for this flight closed thirty minutes ago, so passengers who have not yet checked in should speak to the staff at the service desk. Duty-free shops near gate 10 will remain open until the flight departs. Thank you for flying with us, and have a pleasant journey.

Talk 2
Good morning, everyone, and welcome to our company''s tenth anniversary celebration. Ten years ago, we started with just five employees in a small office. Today, we have more than three hundred people working in four cities. This success belongs to all of you. To celebrate, we have planned a special lunch today, followed by games and prizes in the afternoon. Please join us in the main hall at noon. In the morning, we will also present awards to employees who have worked here for more than five years. There will be a photo exhibition in the lobby showing how our offices have changed over the years. We have also invited some of our first customers to join us for lunch and share their memories. Please remember to wear your name badge so that colleagues from other offices can recognize you easily. Thank you for your hard work and dedication.

Talk 3
Hello, Mr. Johnson. This is Maria Garcia from Bright Travel Agency. I am calling about your trip to London next week. I have good news: I was able to change your return flight to an earlier time, as you requested. Your new flight leaves London at 10:20 in the morning and arrives in Taipei at 6:45 in the evening. I have sent the new ticket to your email. If you have any questions, please call me at 555-0134. I have also confirmed your hotel in London. You will stay at the Grand Plaza Hotel for four nights, and breakfast is included in the price. The hotel is only a short walk from the conference center, so you will not need to take a taxi. Your travel insurance documents are ready as well, and I have attached them to the same email. Please check everything carefully and let me know if anything needs to be changed. Thank you, and have a great trip.', '', 'easy', 1)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '6cc66adf-7c54-45bb-ad9b-2d1472cee8fe', id, 1, 'According to Talk 1, which flight is being announced?', '["Flight BR 238 to Tokyo","Flight BR 238 to Taipei","Flight BR 283 to Tokyo","Flight BR 238 to London"]'::jsonb, 'Flight BR 238 to Tokyo', '廣播是飛往東京的 BR 238 班機最後登機通知。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3dc77c35-5a75-4a42-811a-3cd8e4a8160a', id, 2, 'According to Talk 1, where should passengers go?', '["To gate 12","To gate 21","To the check-in counter","To the baggage claim area"]'::jsonb, 'To gate 12', '請旅客立即前往 12 號登機門。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'efa735e5-2e24-4b23-bb88-527c6628adac', id, 3, 'According to Talk 1, what should passengers have ready?', '["Their boarding pass and passport","Their hotel reservation","Their travel insurance","Their credit card"]'::jsonb, 'Their boarding pass and passport', '請旅客準備好登機證和護照。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '70718b6e-f5ec-4184-9df9-5604d9cc6db6', id, 4, 'According to Talk 2, how many employees did the company have ten years ago?', '["Five","Fifty","Three hundred","Ten"]'::jsonb, 'Five', '十年前公司只有五名員工，在一間小辦公室起步。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4d828a2d-2a8f-49e2-9824-a2d43c6939c3', id, 5, 'According to Talk 2, how many people work for the company today?', '["More than three hundred","About one hundred","Exactly fifty","More than one thousand"]'::jsonb, 'More than three hundred', '現在有三百多人在四個城市工作。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4e49fc8c-32ab-40de-84ca-f4bde65bb7f5', id, 6, 'According to Talk 2, what is planned for today?', '["A special lunch followed by games and prizes","A meeting with new clients","A training course for new staff","A visit to the new office"]'::jsonb, 'A special lunch followed by games and prizes', '今天中午有特別午餐，下午有遊戲和獎品。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '996f3cad-da3c-4dab-ab4c-0a31e4a5f39e', id, 7, 'According to Talk 3, what did Ms. Garcia do for Mr. Johnson?', '["Changed his return flight to an earlier time","Booked a hotel in London","Canceled his trip to London","Changed his flight to a later time"]'::jsonb, 'Changed his return flight to an earlier time', '她已依要求把回程班機改到較早的時間。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '59aef669-6c7d-43ee-b00b-9cb02de958b8', id, 8, 'According to Talk 3, when does the new flight arrive in Taipei?', '["At 6:45 in the evening","At 10:20 in the morning","At 8:30 in the morning","At 9:15 in the evening"]'::jsonb, 'At 6:45 in the evening', '新班機早上 10 點 20 分從倫敦出發，晚上 6 點 45 分抵達台北。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '619a9c53-db55-4238-a646-1b158934a1e5', id, 9, 'According to Talk 3, how did Ms. Garcia send the new ticket?', '["By email","By post","By fax","By text message"]'::jsonb, 'By email', '她已把新機票寄到他的電子信箱。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 1
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('e2038b81-68f6-4141-9362-1a49cec585f1', 'toeic', '4', '展覽與培訓', 'Talk 1
Good afternoon, everyone, and welcome to the opening of our spring design exhibition. This year, more than forty young designers from twelve countries are showing their work here. You will see furniture, lighting, and home decorations that use recycled materials. The exhibition is open every day from ten in the morning until six in the evening, and admission is free. Please feel free to take photos, but do not touch the exhibits. Many of the designers will be here in person this weekend to talk about their work and answer your questions. There is also a small shop near the exit where you can buy postcards and books about the designs on display. Guided tours in English leave every hour from the information desk, and tours in Chinese are available in the afternoon. School groups are welcome, but please book your visit at least one week in advance. Enjoy your visit.

Talk 2
Welcome to our new employee training program. Over the next two weeks, you will learn about our company, our products, and our customers. Each morning, you will attend classes in the training room on the second floor. In the afternoons, you will work with experienced team members and practice what you have learned. At the end of the program, you will take a short test. If you pass, you will receive a certificate and start working with your team. Your training manager will give you a schedule on the first morning, along with a map of the building and a list of important phone numbers. Lunch is provided in the staff restaurant from noon until one o''clock, and coffee and tea are available in the training room all day. If you have any questions during the program, please speak to your trainer or send an email to the training team. Good luck, everyone.

Talk 3
Attention, hotel guests. This is a reminder that check-out time is eleven o''clock in the morning. If you need more time, please contact the front desk before ten o''clock, and we will be happy to extend your stay until one o''clock for a small fee. Breakfast is served in the restaurant on the first floor from six thirty until ten. Free shuttle buses to the airport leave every thirty minutes, starting at seven in the morning. We hope you have enjoyed your stay with us. If you would like a late check-out after one o''clock, please speak to the front desk, and we will do our best to help, although an extra charge may apply. Luggage storage is free for all guests, so you can leave your bags with us and enjoy the city before your flight. Our restaurant also serves lunch from eleven thirty until two thirty if you would like to eat before you leave. Thank you once again for staying with us, and we hope to welcome you back very soon.', '', 'easy', 2)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b48b1fad-a9e8-4e91-9870-dc7703da08db', id, 1, 'According to Talk 1, how many designers are showing their work?', '["More than forty","Exactly twelve","About twenty","More than one hundred"]'::jsonb, 'More than forty', '來自十二個國家的四十多位年輕設計師參展。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '2b504565-0e3c-4d9d-8d78-5e818c2e5c40', id, 2, 'According to Talk 1, what materials do the exhibits use?', '["Recycled materials","Gold and silver","Glass and steel only","Plastic and paper"]'::jsonb, 'Recycled materials', '展品使用回收材料製成，包含家具、燈具和居家裝飾。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'c86c41dc-1b01-4aa7-902a-a8a46e2137f4', id, 3, 'According to Talk 1, what are visitors asked not to do?', '["Touch the exhibits","Take photos","Visit in the evening","Bring children"]'::jsonb, 'Touch the exhibits', '可以拍照，但請勿觸摸展品。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'bc74eaff-c5c6-4a0c-bb49-3153fdd9e135', id, 4, 'According to Talk 2, where are the morning classes held?', '["In the training room on the second floor","In the main hall on the first floor","In the library","Online from home"]'::jsonb, 'In the training room on the second floor', '每天早上在二樓培訓室上課。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '84340fe1-6b5a-471f-b0b1-a89ef01a51f0', id, 5, 'According to Talk 2, what happens in the afternoons?', '["Trainees work with experienced team members","Trainees take a test","Trainees visit other offices","Trainees have free time"]'::jsonb, 'Trainees work with experienced team members', '下午學員與資深同事一起工作，練習所學內容。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e269a7bc-fcf7-4910-87a4-033d39f3f659', id, 6, 'According to Talk 2, what will trainees receive if they pass the test?', '["A certificate","A pay raise","A new computer","A free lunch"]'::jsonb, 'A certificate', '通過測驗可獲得證書，然後開始與團隊工作。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'fa9b18c7-14e2-428a-a42c-91d647b7fa4e', id, 7, 'According to Talk 3, what time is check-out?', '["Eleven o''clock in the morning","Ten o''clock in the morning","One o''clock in the afternoon","Noon"]'::jsonb, 'Eleven o''clock in the morning', '退房時間是早上十一點。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '145d5cc9-1046-465f-b661-a9a7519f121d', id, 8, 'According to Talk 3, until what time can guests extend their stay?', '["Until one o''clock","Until three o''clock","Until six o''clock","Until midnight"]'::jsonb, 'Until one o''clock', '提前聯繫櫃檯可延住到下午一點，需付少量費用。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'da921297-2c86-4862-b2af-8ae1b9482005', id, 9, 'According to Talk 3, how often do the airport shuttle buses leave?', '["Every thirty minutes","Every hour","Every fifteen minutes","Every two hours"]'::jsonb, 'Every thirty minutes', '機場接駁車每三十分鐘一班，從早上七點開始。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 2
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('ef389d1d-e8e0-424b-8239-1ea7fbee2cfc', 'toeic', '4', '產品發表與通知', 'Talk 1
Good evening, everyone. Thank you for coming to the launch of our new smartphone, the Nova X. This phone has a larger screen, a longer battery life, and a camera that takes clear photos even in low light. The Nova X will be available in stores starting next Monday, and the price is 18,000 dollars. For the first month, customers who buy the phone will receive a free protective case and a pair of wireless earphones. Thank you for your support. The phone also comes with a new fast charger that can fill the battery to eighty percent in just thirty minutes. Our design team spent two years developing the camera, and we believe it is the best camera we have ever made. The Nova X is available in three colors: midnight black, ocean blue, and pearl white. You can try the phone yourself at the display tables, and our staff will be happy to answer any questions you have. Please visit our display area after the presentation.

Talk 2
Good morning, everyone. This is a message from the building management office. The elevators in Tower B will be out of service this Saturday from 9 a.m. to 5 p.m. for regular maintenance. During this time, please use the elevators in Tower A or take the stairs. We apologize for any inconvenience this may cause. If you have any questions, please call the management office at extension 2210. The work will include a safety check of all cables and doors, as well as cleaning of the elevator cars. If you need to move heavy items on Saturday, please contact the management office before Friday so that we can arrange help for you. We expect the elevators to return to normal service by five o''clock in the evening, and we will send a message as soon as the work is finished. Thank you for your understanding.

Talk 3
Hi, David. This is Susan from Pacific Parts. I am calling about the order you placed last Tuesday. Unfortunately, the warehouse is out of stock on the item you need, and the next shipment will not arrive until the 22nd. I have two options for you. We can wait for the new shipment, or I can send you a similar item from a different brand at the same price. Please call me back at 555-0178 and let me know what you would like to do. The similar item is made by a different company, but it has the same size and quality, and many of our customers are very happy with it. If you choose to wait, I will call you as soon as the new shipment arrives and arrange delivery for the next day. Either way, there will be no extra charge for delivery. Please think about it and call me back when you have decided. I will be in the office until six o''clock this evening. Thank you.', '', 'medium', 3)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3c6121f5-8034-4ca8-8769-e6cfac6ca460', id, 1, 'According to Talk 1, what is special about the Nova X camera?', '["It takes clear photos even in low light","It can record videos in 3D","It has a built-in printer","It works underwater"]'::jsonb, 'It takes clear photos even in low light', 'Nova X 的相機即使在低光源下也能拍出清晰照片。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '8707fc7e-8bd9-4db5-aeaf-97515b5a64d3', id, 2, 'According to Talk 1, when will the Nova X be available in stores?', '["Starting next Monday","Starting tomorrow","Starting next month","Starting today"]'::jsonb, 'Starting next Monday', 'Nova X 從下星期一開始在商店販售。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'f1ac62ed-0b3d-4cfd-af69-b230968cb9c4', id, 3, 'According to Talk 1, what will customers receive for free in the first month?', '["A protective case and wireless earphones","A free phone charger only","A one-year warranty extension","A free tablet"]'::jsonb, 'A protective case and wireless earphones', '首月購買可免費獲得保護殼和無線耳機。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'fd334193-1a3d-4777-854f-82c19356b742', id, 4, 'According to Talk 2, when will the elevators in Tower B be out of service?', '["This Saturday from 9 a.m. to 5 p.m.","This Sunday from 9 a.m. to 5 p.m.","Next Monday all day","Every day this week"]'::jsonb, 'This Saturday from 9 a.m. to 5 p.m.', 'B 棟電梯本週六早上九點到下午五點停用維修。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '750c6cff-3eef-4e3f-b666-008fa816faaa', id, 5, 'According to Talk 2, what should people do during the maintenance?', '["Use the elevators in Tower A or take the stairs","Stay at home all day","Use the service elevator only","Wait in the lobby"]'::jsonb, 'Use the elevators in Tower A or take the stairs', '維修期間請使用 A 棟電梯或走樓梯。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'b117caaa-e8c3-46a1-8108-8668a87ae800', id, 6, 'According to Talk 2, what number should people call with questions?', '["Extension 2210","Extension 5555","Extension 110","Extension 2010"]'::jsonb, 'Extension 2210', '有問題請撥分機 2210 聯繫管理辦公室。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'bf96be43-e26b-45cf-bfa6-6641413cebe1', id, 7, 'According to Talk 3, what is the problem with David''s order?', '["The warehouse is out of stock on the item","The order was sent to the wrong address","The price of the item went up","The order was canceled by mistake"]'::jsonb, 'The warehouse is out of stock on the item', '倉庫缺貨，下批貨要到 22 日才會到。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'fcfc217c-0319-41bd-84e5-58ea846d8c01', id, 8, 'According to Talk 3, when will the next shipment arrive?', '["On the 22nd","On Tuesday","Next Monday","In two months"]'::jsonb, 'On the 22nd', '下一批貨要到 22 日才會到貨。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '9f7b8e88-d648-492a-835c-10bfdd1b0033', id, 9, 'According to Talk 3, what is one option Susan offers?', '["Send a similar item from a different brand at the same price","Give David a full refund right away","Deliver the item by express for free","Cancel the order and close his account"]'::jsonb, 'Send a similar item from a different brand at the same price', '她提供兩個選項：等新貨，或以相同價格寄送其他品牌的類似商品。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 3
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('b4a739da-f8a8-4c51-82c1-eb5ea369180d', 'toeic', '4', '會議與研討會', 'Talk 1
Good morning, everyone. Thank you for coming to today''s meeting. We have three items on the agenda. First, we will review last month''s sales results. Second, we will discuss the plan for the new product launch in September. Finally, we will talk about the budget for the holiday advertising campaign. Each item should take about thirty minutes, so we expect to finish by noon. Please turn off your mobile phones. Before we begin, I would like to welcome our two new colleagues, Sara and James, who joined the sales team this month. After the meeting, I will send the minutes to everyone by email, and the action points will be listed at the end of the message. If you cannot stay until the end, please let me know now so that we can cover your items first. Let us begin.

Talk 2
Welcome to the International Business Conference. Over the next three days, speakers from more than twenty countries will share their ideas on trade, technology, and the future of work. This morning, Professor Green from London will give the opening speech in the main hall at nine o''clock. After lunch, there will be small group discussions in rooms 201 to 205. Please check the program book for details. We hope you enjoy the conference and make many useful contacts. The conference dinner will be held tomorrow evening at the Grand Hotel, and all participants are invited to attend. Please remember to wear your name badge at all times, as it also serves as your lunch ticket. Free wireless internet is available throughout the conference center, and the password is printed on the back of your program book. If you need any help, our volunteers in blue shirts will be happy to assist you.

Talk 3
Hello, everyone. I am pleased to announce that our company will organize a two-day trip to Sun Moon Lake for all employees next month. We will leave the office at eight o''clock on Saturday morning, October 12th, and return on Sunday evening. The company will pay for transportation, hotel rooms, and meals. Please sign up at the reception desk before September 30th. If you have any questions, please contact Ms. Wu in Human Resources. We look forward to a wonderful weekend together. On Saturday afternoon, we will visit the famous lake and take a boat ride, and in the evening we will have a barbecue dinner by the water. On Sunday morning, you can choose to go hiking in the mountains or visit the local market with a guide. Please bring comfortable shoes, a light jacket, and sunscreen. If it rains, we will change the outdoor activities to indoor games at the hotel.', '', 'medium', 4)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'e6a51f1a-742d-4d35-a3bb-62a3a07e4e22', id, 1, 'According to Talk 1, what is the first item on the agenda?', '["Reviewing last month''s sales results","Discussing the new product launch","Talking about the holiday advertising budget","Introducing new employees"]'::jsonb, 'Reviewing last month''s sales results', '會議第一項議程是檢討上個月的銷售業績。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '71daf04f-622a-4c89-afb5-1efeefbe730a', id, 2, 'According to Talk 1, when is the new product launch planned?', '["In September","In December","Next month","In June"]'::jsonb, 'In September', '第二項議程討論九月的新產品發表計畫。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'a12aadd3-a6c7-4da8-b58d-cfe33e582a2b', id, 3, 'According to Talk 1, when does the speaker expect the meeting to finish?', '["By noon","By ten o''clock","By three o''clock","By five o''clock"]'::jsonb, 'By noon', '每項議程約三十分鐘，預計中午前結束。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '3dd47fa7-59b6-4e3c-b549-c99a730d044f', id, 4, 'According to Talk 2, how many countries are the speakers from?', '["More than twenty","Exactly twelve","About ten","More than fifty"]'::jsonb, 'More than twenty', '講者來自二十多個國家。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '82c54df4-9f7b-46aa-a64b-5c1d733e0f20', id, 5, 'According to Talk 2, who will give the opening speech?', '["Professor Green from London","Professor Green from New York","Dr. Brown from Paris","Ms. White from Tokyo"]'::jsonb, 'Professor Green from London', '倫敦的格林教授將在主廳發表開幕演說。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '155eb87e-94a5-4d00-b069-6dfe24712dd0', id, 6, 'According to Talk 2, where will the small group discussions be held?', '["In rooms 201 to 205","In the main hall","In the hotel restaurant","Online"]'::jsonb, 'In rooms 201 to 205', '午餐後小組討論在 201 至 205 號房舉行。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd360c1a4-84fb-4f2f-b3b3-23c870ca326b', id, 7, 'According to Talk 3, where is the company trip going?', '["To Sun Moon Lake","To the beach","To Taipei 101","To a mountain resort in Japan"]'::jsonb, 'To Sun Moon Lake', '公司下個月將舉辦日月潭兩日遊。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '33381bfb-37da-4d02-802e-7b2dde40bb4f', id, 8, 'According to Talk 3, what will the company pay for?', '["Transportation, hotel rooms, and meals","Transportation only","Hotel rooms only","Meals and shopping"]'::jsonb, 'Transportation, hotel rooms, and meals', '公司負擔交通、住宿和餐費。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '410636f9-2c40-48a1-834b-3570d9016d9b', id, 9, 'According to Talk 3, what is the deadline to sign up?', '["September 30th","October 12th","October 1st","September 15th"]'::jsonb, 'September 30th', '請在 9 月 30 日前到接待櫃檯報名。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 4
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('2cd3f7bc-c447-4f6e-9210-5e8706b3bbad', 'toeic', '4', '開幕與課程介紹', 'Talk 1
Ladies and gentlemen, welcome to the grand opening of our new store in the city center. To celebrate, everything in the store is twenty percent off today only. We also have free gifts for the first one hundred customers. Our new store is open from nine in the morning until ten at night, seven days a week. You will find the latest fashions for men, women, and children on three floors. Our friendly staff are here to help you. On the second floor, you will find a children''s area with a small play corner, so parents can shop while their children play safely nearby. We also offer free gift wrapping for all purchases made today, and our staff at the service desk can help you with exchanges or returns at any time. Please follow the signs to the elevators at the back of the store. Remember that the first floor is for women''s fashion, the second floor is for men and children, and the top floor is for home goods. Please enjoy shopping with us today.

Talk 2
Hello, and welcome to English for Business, our new online course. This course has twelve lessons, and each lesson takes about one hour to complete. You will practice writing emails, making phone calls, and giving presentations in English. You can study at your own pace, and you can repeat any lesson as many times as you like. At the end of the course, you will take a final test. Students who pass will receive a certificate. Registration is open now, and the course starts on the first of next month. Each lesson also includes a short quiz to help you check your progress, and you can download a worksheet to practice the key phrases at home. Your teacher will give you feedback on your writing within two days, and you can ask questions in the discussion forum at any time. Many of our past students have told us that the course helped them feel more confident when speaking with foreign clients, and we hope you will have the same experience.

Talk 3
Good afternoon, students, and welcome to our career fair. Today, more than sixty companies are here to meet you. You can talk to company representatives, learn about job openings, and leave your resume at their booths. Remember to dress professionally and bring several copies of your resume. At three o''clock, there will be a special talk in Room A about how to succeed in job interviews. The fair ends at five o''clock. We wish you the best of luck in your job search. Some companies will also hold short interviews at their booths today, so if you are interested in a job, please ask the representative about the next steps. There is a free resume review service at booth 12, where experienced advisors can help you improve your resume in just fifteen minutes. Please remember to thank each representative you speak with and to ask for their business card so you can follow up after the fair.', '', 'hard', 5)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4151e244-5140-405d-8177-03bf213d82a6', id, 1, 'According to Talk 1, how much is the discount today?', '["Twenty percent off","Fifty percent off","Ten percent off","Thirty percent off"]'::jsonb, 'Twenty percent off', '開幕當天全店八折，僅限今天。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'bbea38c8-8c50-42c3-acc4-7903d3c6aef8', id, 2, 'According to Talk 1, who will receive free gifts?', '["The first one hundred customers","All customers today","Only children","Only new members"]'::jsonb, 'The first one hundred customers', '前一百名顧客可獲得免費禮品。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'd2feb6da-6bb6-4e6e-8df8-34580ea1a598', id, 3, 'According to Talk 1, what are the store hours?', '["From nine in the morning until ten at night","From eight in the morning until nine at night","From ten in the morning until eight at night","From nine in the morning until six in the evening"]'::jsonb, 'From nine in the morning until ten at night', '新店每天早上九點營業到晚上十點。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '25dad9e5-2433-4a42-88f9-2e3addab2ebd', id, 4, 'According to Talk 2, how many lessons does the course have?', '["Twelve","Ten","Twenty","Six"]'::jsonb, 'Twelve', '線上商務英語課程共有十二課。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '07fbcac5-d41a-494e-820a-dfcd99bf420c', id, 5, 'According to Talk 2, what will students practice?', '["Writing emails, making phone calls, and giving presentations","Reading novels and writing stories","Taking photos and making videos","Cooking and traveling abroad"]'::jsonb, 'Writing emails, making phone calls, and giving presentations', '課程練習寫 email、打電話和用英語簡報。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '4f043f6f-c50b-4812-ba8c-75d7a4a61537', id, 6, 'According to Talk 2, when does the course start?', '["On the first of next month","Tomorrow","Next week","In three months"]'::jsonb, 'On the first of next month', '課程下個月一日開始，現已開放報名。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'deac40ea-f2fa-4f7b-8bbe-3b1143698986', id, 7, 'According to Talk 3, how many companies are at the career fair?', '["More than sixty","Exactly fifty","About thirty","More than one hundred"]'::jsonb, 'More than sixty', '今天有六十多家公司參加就業博覽會。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '6dba6e30-03ad-416d-aa71-91795fbfd6ca', id, 8, 'According to Talk 3, what should students bring?', '["Several copies of their resume","Their textbooks","Their student ID cards only","A laptop computer"]'::jsonb, 'Several copies of their resume', '請著正式服裝並攜帶多份履歷。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '9de94fa8-66ee-452f-9795-d055e4136e95', id, 9, 'According to Talk 3, what happens at three o''clock?', '["A special talk about how to succeed in job interviews","The fair ends","A lunch break","A prize drawing"]'::jsonb, 'A special talk about how to succeed in job interviews', '下午三點在 A 室有面試成功技巧特別講座。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 5
ON CONFLICT (set_id, q_index) DO NOTHING;

INSERT INTO listening_sets (id, zone, part, title, script, audio_url, difficulty, sort_order)
VALUES ('28736b1e-7ee0-403a-a354-0a60309506a1', 'toeic', '4', '年度報告與安全演習', 'Talk 1
Good morning, shareholders. Thank you for attending our annual meeting. This year, our company earned a profit of 120 million dollars, an increase of fifteen percent from last year. Our sales grew in all three regions, with the strongest growth in Asia. Next year, we plan to open ten new stores and hire two hundred new employees. We will also invest more money in online sales and customer service. Thank you for your continued trust and support. Our online sales grew by twenty percent, which was faster than we expected, and we now have more than fifty thousand registered online customers. We also opened a new customer service center this year, and waiting times for phone calls have fallen by half. The board will now present the full financial report, and after that, we will be happy to answer your questions about the company''s plans for the coming year.

Talk 2
Attention, all staff. This is a fire safety announcement. Next Tuesday, we will hold a fire drill for the entire building. When you hear the alarm at 10 a.m., please leave your desk immediately and walk to the nearest stairway. Do not use the elevators. Go to the meeting point in the parking lot and wait for further instructions. The drill should take about twenty minutes. Please do not bring your bags or personal items with you. Staff on the top three floors should use the east stairway, while staff on the lower floors should use the west stairway near the main entrance. Once you reach the parking lot, please find your team leader and stand with your group so that we can check that everyone is safe. After the drill, you may return to your desk, and normal work will continue for the rest of the day. Thank you for your cooperation.

Talk 3
Good evening, everyone. On behalf of Bright Electronics, I would like to thank you, our valued customers, for fifteen years of support. When we opened our first store, we had only three employees. Today, we serve thousands of customers every month. Your trust has helped us grow, and we promise to keep offering high-quality products at fair prices. As a small thank-you, all customers will receive a ten percent discount this weekend. We look forward to serving you for many more years. We have also added a new repair service this year, so if anything you buy from us ever breaks, our technicians will fix it quickly and at a low cost. Our online store is now open as well, and you can order from home and have your purchase delivered the next day. We hope you will visit us again soon, and please tell your friends about our store. Thank you again for fifteen wonderful years.', '', 'hard', 6)
ON CONFLICT (zone, part, sort_order) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '8add9665-58a4-4b2a-9fde-28f36d8a367b', id, 1, 'According to Talk 1, how much profit did the company earn this year?', '["120 million dollars","15 million dollars","200 million dollars","12 million dollars"]'::jsonb, '120 million dollars', '公司今年獲利一億兩千萬美元，較去年成長十五％。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '480cfe4a-e215-4b0f-9af0-22f299046017', id, 2, 'According to Talk 1, which region had the strongest sales growth?', '["Asia","Europe","North America","South America"]'::jsonb, 'Asia', '三個地區銷售都成長，其中亞洲成長最強勁。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '35960645-0a20-414c-b8bb-6b34a43f4e00', id, 3, 'According to Talk 1, what does the company plan to do next year?', '["Open ten new stores and hire two hundred new employees","Close ten stores","Move the head office to another country","Stop selling online"]'::jsonb, 'Open ten new stores and hire two hundred new employees', '明年計畫開十間新店並聘用兩百名新員工。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'bc2a8eb5-7781-45e4-be14-8ce7e3c47b96', id, 4, 'According to Talk 2, when will the fire drill be held?', '["Next Tuesday at 10 a.m.","This Friday at 10 a.m.","Next Monday at 9 a.m.","Tomorrow at 2 p.m."]'::jsonb, 'Next Tuesday at 10 a.m.', '消防演習將於下星期二早上十點警鈴響起時舉行。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '9ac2f6a9-868d-4936-9c1f-47fa732c3ed2', id, 5, 'According to Talk 2, what should staff do when they hear the alarm?', '["Leave their desk and walk to the nearest stairway","Take the elevator to the ground floor","Stay at their desk and wait","Go to the meeting room on the top floor"]'::jsonb, 'Leave their desk and walk to the nearest stairway', '聽到警鈴應立即離開座位，走最近的樓梯，勿搭電梯。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '7cf7876f-8b14-4c31-b7c8-0a53a7656d3e', id, 6, 'According to Talk 2, where is the meeting point?', '["In the parking lot","In the main lobby","On the roof","In the cafeteria"]'::jsonb, 'In the parking lot', '集合點在停車場，演習約二十分鐘。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '9607c372-312b-4868-b935-f6266010688e', id, 7, 'According to Talk 3, how long has Bright Electronics been serving customers?', '["For fifteen years","For ten years","For three years","For twenty years"]'::jsonb, 'For fifteen years', 'Bright Electronics 感謝顧客十五年來的支持。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT '1a4bd854-8b38-491c-a321-acd57a527a9b', id, 8, 'According to Talk 3, how many employees did the company have when it opened its first store?', '["Three","Fifteen","Thirty","Three hundred"]'::jsonb, 'Three', '開第一家店時只有三名員工。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
INSERT INTO listening_questions (id, set_id, q_index, question, options, answer, explanation)
SELECT 'f54a7092-3f95-4ea7-93ce-94acf351b74f', id, 9, 'According to Talk 3, what discount will customers receive this weekend?', '["Ten percent","Fifteen percent","Twenty percent","Five percent"]'::jsonb, 'Ten percent', '本週末所有顧客可享九折優惠。' FROM listening_sets WHERE zone = 'toeic' AND part = '4' AND sort_order = 6
ON CONFLICT (set_id, q_index) DO NOTHING;
