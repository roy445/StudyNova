-- 0231 mock 113_e2 part 3/3 — run in numeric order; statement-safe split; re-run safe.


-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
Travel is a right that everyone should be able to enjoy, whether they are disabled or not. To allow everyone to experience our amazing world, we need to make travel accessible to all. While some disabilities are noticeable, others are not. Airports in North America and Europe are now taking steps to help travelers with invisible disabilities feel less stressed and anxious.

A new program in these airports aims to assist travelers with invisible disabilities like dementia, Alzheimer’s, brain injuries, autism, and mild cognitive impairment. As part of this program, sunflower lanyards are given to these travelers to identify their memory or sensory needs. Some airports also provide quiet rooms, noise-cancelling headphones, and support from airline staff.

This initiative began at London’s Gatwick Airport in 2016, where discreet lanyards were introduced for passengers with invisible disabilities to show they might need extra help or time while traveling. The Hidden Disabilities Sunflower lanyard program started by Gatwick Airport is now used in over 200 airports worldwide.

The aim of the Sunflower lanyard is to give people with hidden disabilities the confidence to travel independently, knowing they will get the support they need at every part of their journey — from the terminal to boarding, during the flight, and upon arrival. There is a false belief that people with disabilities do not want to or cannot travel. In reality, they do and they can. The lanyards inform airport staff that these travelers might need more attention, patience, or help.

Which of the following best describes the author’s attitude toward sunflower lanyards?$r$, $r$["Sarcastic.","Critical.","Positive.","Entertaining."]$r$::jsonb, $r$["Positive."]$r$::jsonb, $r$正確答案：(C)Positive.。
解析：正面。$r$, $r${"paperNumber":46,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$c0e2dc962ed614d94ed43a6f0578341f2d714720d453a2e912d12c5f109ef7df$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c0e2dc962ed614d94ed43a6f0578341f2d714720d453a2e912d12c5f109ef7df$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Preserving embryos and young creatures as fossils is very unusual because their tiny skeletons are easily scattered or destroyed before they can turn into fossils. However, marine animals like ichthyosaurs have a better chance of being preserved because they lived in environments where erosion was less likely. Still, successful fossilization depended on factors like slow decomposition of soft tissues, fewer scavengers, calm waters, and rapid burying process.

Chinese scientists have found fossils of ichthyosaurs dating back about 250 million years in South Majiashan, China. An ichthyosaur mother was found carrying at least three offspring. One is under the mother’s body. The second is halfway out of the birth canal, making this fossil unique. The third is still inside her, waiting to be born. A more abundant fossil finding is located in dark, oily marine rocks in Holzmaden, Germany. There, thousands of well-preserved fossils dating back about 190 million years have been discovered, including ichthyosaurs, fish, and other sea creatures. What’s remarkable is that many of these ichthyosaurs contain preserved embryos. These embryos, found in various layers of the rock, suggest that the area was a favored spot for ichthyosaurs to give birth over time. The embryos are quite developed, with well-formed paddles, and one is even found in the birth canal. Additionally, there are many fossils of newborns measuring between 20 and 30 inches long.

The quality of ichthyosaur fossil preservation in Holzmaden is outstanding. However, scientists are puzzled by the abundance of pregnant ichthyosaurs and young ones found there, especially considering their rarity elsewhere. This question remains intriguing, and researchers have yet to provide a definitive answer.

下列簡短敘述摘記上方文章重點。請從文章中找出最適當的單詞（word）填入下列句子空格中，並視句型結構需要做適當的字形變化，使句子語意完整、語法正確，並符合全文文意。每格限填一個單詞（word）。（填充，4 分）
The passage notes that marine animals, like ichthyosaurs, had a higher chance of preservation when the breakdown of their soft tissues occurred ＿＿＿＿, and their remains were buried 48.$r$, $r$[]$r$::jsonb, $r$["slowly"]$r$::jsonb, $r$滿分參考答案：slowly。
解析：軟組織緩慢地腐爛。評分原則：每題 2 分；大小寫、拼字錯誤均不給分。$r$, $r${"paperNumber":47,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"47-50","section":"混合題","blanks":[["slowly"]]}$r$::jsonb, $r$81f5bdea9b47345de35b6f34f63bbc9fd63bee181320a50aa3e0f47fa6e6bdf3$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$81f5bdea9b47345de35b6f34f63bbc9fd63bee181320a50aa3e0f47fa6e6bdf3$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Preserving embryos and young creatures as fossils is very unusual because their tiny skeletons are easily scattered or destroyed before they can turn into fossils. However, marine animals like ichthyosaurs have a better chance of being preserved because they lived in environments where erosion was less likely. Still, successful fossilization depended on factors like slow decomposition of soft tissues, fewer scavengers, calm waters, and rapid burying process.

Chinese scientists have found fossils of ichthyosaurs dating back about 250 million years in South Majiashan, China. An ichthyosaur mother was found carrying at least three offspring. One is under the mother’s body. The second is halfway out of the birth canal, making this fossil unique. The third is still inside her, waiting to be born. A more abundant fossil finding is located in dark, oily marine rocks in Holzmaden, Germany. There, thousands of well-preserved fossils dating back about 190 million years have been discovered, including ichthyosaurs, fish, and other sea creatures. What’s remarkable is that many of these ichthyosaurs contain preserved embryos. These embryos, found in various layers of the rock, suggest that the area was a favored spot for ichthyosaurs to give birth over time. The embryos are quite developed, with well-formed paddles, and one is even found in the birth canal. Additionally, there are many fossils of newborns measuring between 20 and 30 inches long.

The quality of ichthyosaur fossil preservation in Holzmaden is outstanding. However, scientists are puzzled by the abundance of pregnant ichthyosaurs and young ones found there, especially considering their rarity elsewhere. This question remains intriguing, and researchers have yet to provide a definitive answer.

下列簡短敘述摘記上方文章重點。請從文章中找出最適當的單詞（word）填入下列句子空格中，並視句型結構需要做適當的字形變化，使句子語意完整、語法正確，並符合全文文意。每格限填一個單詞（word）。（填充，4 分）
The passage notes that marine animals, like ichthyosaurs, had a higher chance of preservation when the breakdown of their soft tissues occurred 47, and their remains were buried ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["rapidly"]$r$::jsonb, $r$滿分參考答案：rapidly。
解析：遺體被快速地埋葬。評分原則：每題 2 分；大小寫、拼字錯誤均不給分。$r$, $r${"paperNumber":48,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"47-50","section":"混合題","blanks":[["rapidly"]]}$r$::jsonb, $r$6bc5b4136eb36a35bc9bf510877051a1849eb1c8574d689f4b751c9b73a6574a$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6bc5b4136eb36a35bc9bf510877051a1849eb1c8574d689f4b751c9b73a6574a$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 47-50 題】
Preserving embryos and young creatures as fossils is very unusual because their tiny skeletons are easily scattered or destroyed before they can turn into fossils. However, marine animals like ichthyosaurs have a better chance of being preserved because they lived in environments where erosion was less likely. Still, successful fossilization depended on factors like slow decomposition of soft tissues, fewer scavengers, calm waters, and rapid burying process.

Chinese scientists have found fossils of ichthyosaurs dating back about 250 million years in South Majiashan, China. An ichthyosaur mother was found carrying at least three offspring. One is under the mother’s body. The second is halfway out of the birth canal, making this fossil unique. The third is still inside her, waiting to be born. A more abundant fossil finding is located in dark, oily marine rocks in Holzmaden, Germany. There, thousands of well-preserved fossils dating back about 190 million years have been discovered, including ichthyosaurs, fish, and other sea creatures. What’s remarkable is that many of these ichthyosaurs contain preserved embryos. These embryos, found in various layers of the rock, suggest that the area was a favored spot for ichthyosaurs to give birth over time. The embryos are quite developed, with well-formed paddles, and one is even found in the birth canal. Additionally, there are many fossils of newborns measuring between 20 and 30 inches long.

The quality of ichthyosaur fossil preservation in Holzmaden is outstanding. However, scientists are puzzled by the abundance of pregnant ichthyosaurs and young ones found there, especially considering their rarity elsewhere. This question remains intriguing, and researchers have yet to provide a definitive answer.

From (A) to (F) below, choose the ONES that are true of the fossil deposits mentioned in the passage.（多選題，4 分）$r$, $r$["Ichthyosaurs lived in freshwater environments.","Holzmaden yields thousands of well-preserved fossils.","The embryos found are poorly developed.","Holzmaden’s fossils are mainly male ichthyosaurs.","Ichthyosaurs lived in environments less prone to erosion.","Young ichthyosaurs are common in fossil sites worldwide."]$r$::jsonb, $r$["Holzmaden yields thousands of well-preserved fossils.","Ichthyosaurs lived in environments less prone to erosion."]$r$::jsonb, $r$正確答案：(B)Holzmaden yields thousands of well-preserved fossils.、(E)Ichthyosaurs lived in environments less prone to erosion。$r$, $r${"paperNumber":49,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"47-50","section":"混合題","pickCount":2}$r$::jsonb, $r$7e7ef19eda64d214c8d871bda969f3aef091cee7a0040379282c75f72d8098a4$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e7ef19eda64d214c8d871bda969f3aef091cee7a0040379282c75f72d8098a4$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Preserving embryos and young creatures as fossils is very unusual because their tiny skeletons are easily scattered or destroyed before they can turn into fossils. However, marine animals like ichthyosaurs have a better chance of being preserved because they lived in environments where erosion was less likely. Still, successful fossilization depended on factors like slow decomposition of soft tissues, fewer scavengers, calm waters, and rapid burying process.

Chinese scientists have found fossils of ichthyosaurs dating back about 250 million years in South Majiashan, China. An ichthyosaur mother was found carrying at least three offspring. One is under the mother’s body. The second is halfway out of the birth canal, making this fossil unique. The third is still inside her, waiting to be born. A more abundant fossil finding is located in dark, oily marine rocks in Holzmaden, Germany. There, thousands of well-preserved fossils dating back about 190 million years have been discovered, including ichthyosaurs, fish, and other sea creatures. What’s remarkable is that many of these ichthyosaurs contain preserved embryos. These embryos, found in various layers of the rock, suggest that the area was a favored spot for ichthyosaurs to give birth over time. The embryos are quite developed, with well-formed paddles, and one is even found in the birth canal. Additionally, there are many fossils of newborns measuring between 20 and 30 inches long.

The quality of ichthyosaur fossil preservation in Holzmaden is outstanding. However, scientists are puzzled by the abundance of pregnant ichthyosaurs and young ones found there, especially considering their rarity elsewhere. This question remains intriguing, and researchers have yet to provide a definitive answer.

Which noun phrase in the passage means “the channel through which a baby animal passes in order to be born naturally”?（簡答，2 分）

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["birth canal"]$r$::jsonb, $r$滿分參考答案：birth canal。
解析：產道。評分原則：每題 2 分；拼字或答案錯誤均不給分。$r$, $r${"paperNumber":50,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"47-50","section":"混合題","blanks":[["birth canal"]]}$r$::jsonb, $r$4e2c81c6fc12fab541ae048363a780c8bc5294f5b493bfb055a281c33085c767$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e2c81c6fc12fab541ae048363a780c8bc5294f5b493bfb055a281c33085c767$r$);

-- Q51 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
因應臺灣人口老化問題，政府已經提供長照服務以減少家庭的負擔。$r$, $r$[]$r$::jsonb, $r$["In response to the aging population problem in Taiwan, the government has provided long-term care services to reduce the burden on families."]$r$::jsonb, $r$In response to the aging population problem in Taiwan, the government has provided long-term care services to reduce the burden on families.$r$, $r${"paperNumber":51,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"中譯英","section":"中譯英","referenceAnswer":"In response to the aging population problem in Taiwan, the government has provided long-term care services to reduce the burden on families.","maxPoints":4,"alternates":["Responding to the problem of aging population in Taiwan, the government has offered long-term care services in order to reduce the burden on families.","In response to the aging population problem in Taiwan, the government has offered long-term care services so as to reduce the burden on families."]}$r$::jsonb, $r$176a69c05eefe9268f6b56ca4472236a14a35ba8011f80f6d970251f2810ed86$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$176a69c05eefe9268f6b56ca4472236a14a35ba8011f80f6d970251f2810ed86$r$);

-- Q52 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
當年長者不再能獨立生活時，他們需要各式各樣的服務選項在日常生活中協助他們。$r$, $r$[]$r$::jsonb, $r$["When the elderly are no longer able to live independently, they need a variety of service options to help them in their daily lives."]$r$::jsonb, $r$When the elderly are no longer able to live independently, they need a variety of service options to help them in their daily lives.$r$, $r${"paperNumber":52,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"中譯英","section":"中譯英","referenceAnswer":"When the elderly are no longer able to live independently, they need a variety of service options to help them in their daily lives.","maxPoints":4,"alternates":["When the old people are not capable of living independently anymore, they require various service choices to assist them in their everyday lives.","When the elders are no longer able to live independently, they need various service options to help them in their daily lives."]}$r$::jsonb, $r$c2c45833f9358ad9e62ac0c5b14250c5e68538e29d3d736e6d92e6e4ab6d9b22$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c2c45833f9358ad9e62ac0c5b14250c5e68538e29d3d736e6d92e6e4ab6d9b22$r$);

-- Q53 (英文作文)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$113 北北基模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少 120 個單詞（words）。

提示：下圖為 2024 年年初高雄「黃色小鴨」觀光熱潮的新聞圖片，請根據此圖片寫一篇英文作文。第一段描述圖片裡的內容，包含人、地、物及活動等……。第二段說明像「黃色小鴨」此類的藝術創作對城市形象及觀光旅遊的影響。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"113 北北基模擬考英文","source":"mock-113-e2","group":"英文作文","section":"英文作文","maxPoints":20,"rubric":"本大題總分 20 分，採整體式評分，分為五等級：特優（19～20 分）、優（15～18 分）、可（10～14 分）、差（5～9 分）、劣（0～4 分）。字數明顯不足，扣 1 分。未分段，扣 1 分；寫多段，不扣分。分項指標：內容（主題清楚切題，並有具體、完整的相關細節支持）、組織（重點分明，有開頭、發展、結尾，前後連貫，轉承語使用得當）、文法、句構（全文幾無文法、格式、標點錯誤，文句結構富變化）、字彙、拼字（用字精確、得宜，且幾無拼字、大小寫錯誤）。文不對題或沒寫者，其他各項均以零分計算。","imagePrompt":"2024 年年初高雄「黃色小鴨」觀光熱潮的新聞圖片（圖片見題目附圖）","images":[{"src":"/mock-113-e2-essay.jpg","alt":"高雄黃色小鴨觀光熱潮圖片"}]}$r$::jsonb, $r$af13d5e096fe27594c70f4553fbe7207ddf70f6149cee95655ba6d924bb333b2$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$af13d5e096fe27594c70f4553fbe7207ddf70f6149cee95655ba6d924bb333b2$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$30b08cc8e85b332c085f9ebb10b7ab83fdb72166bbe031ff2cf6db5206df61ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":1,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$30b08cc8e85b332c085f9ebb10b7ab83fdb72166bbe031ff2cf6db5206df61ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67c1e52066063aba80fdbe2c27b45a5bc7b9f5788d7833b13c4ea1ff435129c6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":2,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67c1e52066063aba80fdbe2c27b45a5bc7b9f5788d7833b13c4ea1ff435129c6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42f8582e987377c4284e63f3f8a0791512fa26b9579bbcc7e2c3a8cb1f1df55c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":3,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42f8582e987377c4284e63f3f8a0791512fa26b9579bbcc7e2c3a8cb1f1df55c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$900e3fac52538ba4a22ca642bfb5bf20b207b9101e61f4a039a240e5d9409510$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":4,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$900e3fac52538ba4a22ca642bfb5bf20b207b9101e61f4a039a240e5d9409510$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78fa865695236b9bbbc721b752a0182988a9545c3d6a79cc88ac5ad38accad38$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":5,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78fa865695236b9bbbc721b752a0182988a9545c3d6a79cc88ac5ad38accad38$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$395101a05a915d2038e836f0d2dcc7c0628f61fd583dfd619f65a0663c3ae1a4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":6,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$395101a05a915d2038e836f0d2dcc7c0628f61fd583dfd619f65a0663c3ae1a4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fdd080287f3d5453c47c73f2d37c3a17bd5e01371371db06765e6bb2d5a41ef4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":7,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fdd080287f3d5453c47c73f2d37c3a17bd5e01371371db06765e6bb2d5a41ef4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d60c1506133fa91aa009dcf00681cf713d086a4bc8983665309e537e44edaa0b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":8,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d60c1506133fa91aa009dcf00681cf713d086a4bc8983665309e537e44edaa0b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$602554ec2873f49e526c2c89231a8b036731b2933a044bcdef6b8cf4e1e6f1d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":9,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$602554ec2873f49e526c2c89231a8b036731b2933a044bcdef6b8cf4e1e6f1d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$90fa0a3d3e50f4fcd6eaadaa6051239d05725ce0e3fd577c466255fb343f1836$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":10,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$90fa0a3d3e50f4fcd6eaadaa6051239d05725ce0e3fd577c466255fb343f1836$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c9701749a3eade0913ab67d29f01f7ac3670673e80d67f6480721c5696ae020$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":11,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c9701749a3eade0913ab67d29f01f7ac3670673e80d67f6480721c5696ae020$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2446fa843996818f7e3b92b7e15adcbe7ab0ce08f84f8b2ed750079429b06a0c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":12,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2446fa843996818f7e3b92b7e15adcbe7ab0ce08f84f8b2ed750079429b06a0c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$53e47121d3d984427a806d5bb27d3f3ae15251cba2d4294aa3b08fa7d091efe1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":13,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$53e47121d3d984427a806d5bb27d3f3ae15251cba2d4294aa3b08fa7d091efe1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d3edde989ebadd7791df7501dd0f3b634c009c3968455234906566de2e18ce7a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":14,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d3edde989ebadd7791df7501dd0f3b634c009c3968455234906566de2e18ce7a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$765e5a184a2bce3e271f4b9fe37a6b9b47904882f4fd304b49b01731764ba11d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":15,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$765e5a184a2bce3e271f4b9fe37a6b9b47904882f4fd304b49b01731764ba11d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$29354f28b28264fc24683a5cd60ddc21375461bd7eb3dcc8a435b32772b7d282$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":16,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$29354f28b28264fc24683a5cd60ddc21375461bd7eb3dcc8a435b32772b7d282$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fe0d01637693e860d26ef4f95ace1d5f73fc06c43241ba300b2d822fa70177bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":17,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fe0d01637693e860d26ef4f95ace1d5f73fc06c43241ba300b2d822fa70177bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$abdb90c9f5a7534f20a5abc639ccfc7db0974e27c05847831b7b7eaa65c6851c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":18,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$abdb90c9f5a7534f20a5abc639ccfc7db0974e27c05847831b7b7eaa65c6851c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e8db968a63ce62e2e93f9a6790a5b761bb2d966f4603092be25afa9755ce06e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":19,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e8db968a63ce62e2e93f9a6790a5b761bb2d966f4603092be25afa9755ce06e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eaea2fa0d2ac3c9983972036be5916dcdc7825202cf56a5d1fd6908da7ef0daa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":20,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eaea2fa0d2ac3c9983972036be5916dcdc7825202cf56a5d1fd6908da7ef0daa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f901ad25af888cf68628a15d30b26260d3cfdeafd0d80e3671fbb0a6273d4b0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":21,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f901ad25af888cf68628a15d30b26260d3cfdeafd0d80e3671fbb0a6273d4b0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7dcc332e789ca3607156f69688b5ed81affeb3797686c815cf8ccad7a62c4704$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":22,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7dcc332e789ca3607156f69688b5ed81affeb3797686c815cf8ccad7a62c4704$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6fbf566740c530fe1d8b16ea32c57c890ac94df5eb698ca14d283729c9cb9ed2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":23,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6fbf566740c530fe1d8b16ea32c57c890ac94df5eb698ca14d283729c9cb9ed2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b184acf9bc46747ceaca6272742c2780355626b01cf81d95bb8951f018a8f24b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":24,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b184acf9bc46747ceaca6272742c2780355626b01cf81d95bb8951f018a8f24b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0fb0b53ba582bf293e284dc788e314b9ada52cadd9f3206982fca4c58d092007$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":25,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0fb0b53ba582bf293e284dc788e314b9ada52cadd9f3206982fca4c58d092007$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1d92959a7fe1bf01f5453cc83760f1abaf65eec3db82d98f77dc2c390246a5d2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":26,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1d92959a7fe1bf01f5453cc83760f1abaf65eec3db82d98f77dc2c390246a5d2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c7feb0c85c2c851ec4880aeea117ca5498248cff157ac54f1f43a87ddcb192ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":27,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c7feb0c85c2c851ec4880aeea117ca5498248cff157ac54f1f43a87ddcb192ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$08643140285c8afe7bbcbce36899ab7366130d6b5de6bf6a46cd5098efdde84e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":28,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$08643140285c8afe7bbcbce36899ab7366130d6b5de6bf6a46cd5098efdde84e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$194e508a842b8a19b289981f99434927c03686e6a2b7bd7eec596847ab4c9419$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":29,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$194e508a842b8a19b289981f99434927c03686e6a2b7bd7eec596847ab4c9419$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$20aae1058395bf69e47fcd9e1344f654a47311ca59b94d310175018d1958839e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":30,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$20aae1058395bf69e47fcd9e1344f654a47311ca59b94d310175018d1958839e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$11238b24f9277c98dda15128ebbf11a02ad0e6d223c736ec0a0255e08ae449ac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":31,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$11238b24f9277c98dda15128ebbf11a02ad0e6d223c736ec0a0255e08ae449ac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$008d728f74078fdc010ddf88779f4925fc86fbad0dae6c299b107bdc7bba1f70$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":32,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$008d728f74078fdc010ddf88779f4925fc86fbad0dae6c299b107bdc7bba1f70$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a3e2ae4bbd26eba03e7e380160d20f7edd1b42ba8650d83d442d69e158261e28$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":33,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a3e2ae4bbd26eba03e7e380160d20f7edd1b42ba8650d83d442d69e158261e28$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$54b7e5eea3167891020c506011bc22c431bf40fe23dc2db2ac37740ffe4c685b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":34,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$54b7e5eea3167891020c506011bc22c431bf40fe23dc2db2ac37740ffe4c685b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f1f838de0b99b88124cbe6f24afb8e4364baf8a26f3ac6d9b75629b2fcd24f3a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":35,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f1f838de0b99b88124cbe6f24afb8e4364baf8a26f3ac6d9b75629b2fcd24f3a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$39421767431672e7090dd3623367f745181572650d2a51d7f73cb394fbf281d4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":36,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$39421767431672e7090dd3623367f745181572650d2a51d7f73cb394fbf281d4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e14f862cf8890971146345646e3fe77f3c4c7eb4c5b8d68f0bb276f19afbc0a1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":37,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e14f862cf8890971146345646e3fe77f3c4c7eb4c5b8d68f0bb276f19afbc0a1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$affc3867b6e2fb2e57abf353126c07f2df822fffcbe955721d3767dfa932639e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":38,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$affc3867b6e2fb2e57abf353126c07f2df822fffcbe955721d3767dfa932639e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$db8033b0ddd4eb8c9d67ed3a887a0da0c8cea1bbdf636fd36ebf20ee15ba4aec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":39,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$db8033b0ddd4eb8c9d67ed3a887a0da0c8cea1bbdf636fd36ebf20ee15ba4aec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c65b853382647ab841796ae251004a9db2a8aa7ebec9536ab07345293a22f61a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":40,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c65b853382647ab841796ae251004a9db2a8aa7ebec9536ab07345293a22f61a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e05cb0a2c71b7e4348432b53b8b558119f6c1a486822f0f2419eb678633ccd2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":41,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e05cb0a2c71b7e4348432b53b8b558119f6c1a486822f0f2419eb678633ccd2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8b6949560acfb22b1a2baa87e7329e4cc77924745a2955811b5842fe2bde1171$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":42,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8b6949560acfb22b1a2baa87e7329e4cc77924745a2955811b5842fe2bde1171$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f11894016644d4e24f07c6ccd37de6640011b4ff24e8908401f2a476e3fca378$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":43,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f11894016644d4e24f07c6ccd37de6640011b4ff24e8908401f2a476e3fca378$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$afbc858fa21f466997e33f66201c5fd17f74b1ebff1d15fd9ea24983e6db6322$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":44,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$afbc858fa21f466997e33f66201c5fd17f74b1ebff1d15fd9ea24983e6db6322$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e00c1ba86ab659d2f161e3f9095997eda8d3c218726e2818c0c45f3ac972e45$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":45,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e00c1ba86ab659d2f161e3f9095997eda8d3c218726e2818c0c45f3ac972e45$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c0e2dc962ed614d94ed43a6f0578341f2d714720d453a2e912d12c5f109ef7df$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":46,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c0e2dc962ed614d94ed43a6f0578341f2d714720d453a2e912d12c5f109ef7df$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$81f5bdea9b47345de35b6f34f63bbc9fd63bee181320a50aa3e0f47fa6e6bdf3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":47,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$81f5bdea9b47345de35b6f34f63bbc9fd63bee181320a50aa3e0f47fa6e6bdf3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6bc5b4136eb36a35bc9bf510877051a1849eb1c8574d689f4b751c9b73a6574a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":48,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6bc5b4136eb36a35bc9bf510877051a1849eb1c8574d689f4b751c9b73a6574a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e7ef19eda64d214c8d871bda969f3aef091cee7a0040379282c75f72d8098a4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":49,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e7ef19eda64d214c8d871bda969f3aef091cee7a0040379282c75f72d8098a4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e2c81c6fc12fab541ae048363a780c8bc5294f5b493bfb055a281c33085c767$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":50,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e2c81c6fc12fab541ae048363a780c8bc5294f5b493bfb055a281c33085c767$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$176a69c05eefe9268f6b56ca4472236a14a35ba8011f80f6d970251f2810ed86$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":51,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$176a69c05eefe9268f6b56ca4472236a14a35ba8011f80f6d970251f2810ed86$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c2c45833f9358ad9e62ac0c5b14250c5e68538e29d3d736e6d92e6e4ab6d9b22$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":52,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c2c45833f9358ad9e62ac0c5b14250c5e68538e29d3d736e6d92e6e4ab6d9b22$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:6161decf-63b9-552b-84f2-45c61099a109","source":"mock-113-e2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$af13d5e096fe27594c70f4553fbe7207ddf70f6149cee95655ba6d924bb333b2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$113 北北基模擬考英文$r$, $r${"paperNumber":53,"source":"mock-113-e2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$af13d5e096fe27594c70f4553fbe7207ddf70f6149cee95655ba6d924bb333b2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub (published), 1 bank, 53 memberships.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$6161decf-63b9-552b-84f2-45c61099a109$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:6161decf-63b9-552b-84f2-45c61099a109$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$13b4b657-0ae3-5a99-892f-953b91c7ae79$r$::uuid) AS memberships;

-- Publish (Wei approved publishing complete mocks; upload images to public/ first):
UPDATE exam_hubs SET status = 'published' WHERE id = $r$6161decf-63b9-552b-84f2-45c61099a109$r$::uuid;
