-- 0223 mock 112_g1 part 3/4 — run in numeric order; statement-safe split; re-run safe.


-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 35-38 題】
Welcome to Japan, a land where the magic of spring unfolds in a breathtaking symphony of cherry blossoms, renowned as sakura. Close your eyes and envision yourself meandering through tree-lined paths, as delicate petals gracefully descend, greeting you with blushing tones of pink. There are over 200 sakura varieties in Japan, and each one is an extraordinary marvel that demands awe and admiration.

At the forefront of this captivating floral display stands the Somei Yoshino, the most renowned sakura variety that comprises eighty percent of all sakura trees in Japan. Each flower consists of five tiny petals, which is the typical shape of a traditional sakura flower. They start to bloom in early March, only to shed their ephemeral beauty within a fleeting week. The green leaves emerge thereafter, symbolizing nature’s ongoing cycle.

For a more vibrant spectacle, await the arrival of Yaezakura. Unfolding its magnificence a few weeks subsequent to the Somei Yoshino, this variety showcases a true masterpiece of nature, boasting more than six petals per flower, ranging from 10 to 50 in number. These Yaezakura trees, with a lifespan of 300 years, enchant from mid-April to May, offering a captivating sight that leaves an indelible impression.

Immerse yourself in the picturesque beauty of Shidare Zakura, the weeping cherry trees, perfect for those seeking an engaging setting. Adorned with gracefully drooping branches, they evoke a unique aesthetic form, making them the beloved flower of Kyoto Prefecture. From late March to the early days of April, their delicate blooms paint a dreamlike atmosphere, capturing the hearts of all who are fortunate enough to witness this spectacle.

Even if your journey falls within the earlier months of spring, fear not, for the Kawazu-zakura, also known as “winter cherry blossoms,” provide a splendid opportunity to indulge in the beauty of sakura as early as February. Each sakura type possesses a distinct charm and beauty. So, should you find yourself in Japan during springtime, surrender to the enchanting allure of these magical trees, for their ephemeral grace is an experience that will forever linger in your heart.

During art class, Sarah created a drawing that portrayed cherry blossoms. Which specific cherry blossom was she attempting to depict?$r$, $r$["Yaezakura.","Shidare Zakura.","Kawazu-zakura.","Somei Yoshino."]$r$::jsonb, $r$["Shidare Zakura."]$r$::jsonb, $r$正確答案：(B)Shidare Zakura.。
解析：在藝術課上，莎拉創作了一幅描繪櫻花的畫作。她試圖描繪的是哪一種櫻花？(A)八重櫻。(B)枝垂櫻。(C)河津櫻。(D)染井吉野櫻。$r$, $r${"paperNumber":38,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"35-38","section":"閱讀測驗","images":[{"src":"/mock-112-g1-q38.jpg","alt":"Sarah 所繪的櫻花樹（枝條下垂）"}]}$r$::jsonb, $r$b701099a6bc787578793882a184238f23a37fe685843d1573abd67a326ae3ffe$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b701099a6bc787578793882a184238f23a37fe685843d1573abd67a326ae3ffe$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Imagine being unable to wash your clothes or hair because you can’t afford laundry detergent or shampoo. Imagine sharing a toothbrush with other family members or staying away from your friends because of not having soap or period products. This is the reality for an estimated 2.3 billion people in the world. The high cost of living combined with limited financial resources leaves many individuals and families struggling to afford basic hygiene products. However, most of us are unaware hygiene poverty exists and do not understand the devastating impact it can have on people’s physical and mental well-being.

One of the immediate consequences of hygiene poverty is the adverse impact on personal hygiene and health. When individuals cannot afford items like sanitary products, they are forced to resort to unsanitary alternatives or reuse items, which can lead to infections and health issues. Moreover, the lack of access to hygiene essentials contributes to low self-esteem and a sense of shame, causing psychological distress and obstructing social interactions. ■① Children are particularly vulnerable to the effects of hygiene poverty. Without access to clean diapers, soap, and adequate sanitary facilities, their health and well-being are compromised. ■② Additionally, the absence of proper hygiene practices can hinder their educational opportunities, as they may miss school due to embarrassment or health-related issues. This perpetuates a cycle of poverty and limited prospects for a better future.

To combat hygiene poverty, collective action is essential. Charitable organizations and non-government organizations play a crucial role in providing hygiene kits and support to those in need. By partnering with local communities, they can distribute essential hygiene products, raise awareness, and offer educational programs on hygiene practices. ■③ Individuals can contribute to tackling hygiene poverty by supporting local initiatives, donating hygiene products, or volunteering their time and skills. ■④ Advocacy is also crucial to creating a general understanding of the issue so that hygiene poverty is recognized and actively combated.

Hygiene poverty is a serious problem that has a significant impact on the lives of billions of people. The consequences of hygiene poverty can be far-reaching, impacting both physical and mental health. It is only through collective efforts that we can ensure everyone has access to the basic hygiene products they need to stay healthy and well.

What is the main idea of the article?$r$, $r$["What charitable organizations have done in dealing with hygiene poverty.","Why children are more vulnerable to the consequences of hygiene poverty.","How hygiene poverty lessens individuals’ educational and working chances.","How the price rise of basic necessities affects one’s physical and mental health."]$r$::jsonb, $r$["How the price rise of basic necessities affects one’s physical and mental health."]$r$::jsonb, $r$正確答案：(D)How the price rise of basic necessities affects one’s physical and mental health.。
解析：這篇文章的主旨是什麼？(A)慈善組織在解決衛生貧困方面做了哪些工作。(B)為什麼兒童更容易受到衛生貧困的影響。(C)衛生貧困如何減少個人的教育和工作機會。(D)生活必需品價格上漲如何影響人們的身心健康。$r$, $r${"paperNumber":39,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$34e48516b523cf85da8c309700e1fd00ba0a602c846596696e87776a695777b7$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$34e48516b523cf85da8c309700e1fd00ba0a602c846596696e87776a695777b7$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Imagine being unable to wash your clothes or hair because you can’t afford laundry detergent or shampoo. Imagine sharing a toothbrush with other family members or staying away from your friends because of not having soap or period products. This is the reality for an estimated 2.3 billion people in the world. The high cost of living combined with limited financial resources leaves many individuals and families struggling to afford basic hygiene products. However, most of us are unaware hygiene poverty exists and do not understand the devastating impact it can have on people’s physical and mental well-being.

One of the immediate consequences of hygiene poverty is the adverse impact on personal hygiene and health. When individuals cannot afford items like sanitary products, they are forced to resort to unsanitary alternatives or reuse items, which can lead to infections and health issues. Moreover, the lack of access to hygiene essentials contributes to low self-esteem and a sense of shame, causing psychological distress and obstructing social interactions. ■① Children are particularly vulnerable to the effects of hygiene poverty. Without access to clean diapers, soap, and adequate sanitary facilities, their health and well-being are compromised. ■② Additionally, the absence of proper hygiene practices can hinder their educational opportunities, as they may miss school due to embarrassment or health-related issues. This perpetuates a cycle of poverty and limited prospects for a better future.

To combat hygiene poverty, collective action is essential. Charitable organizations and non-government organizations play a crucial role in providing hygiene kits and support to those in need. By partnering with local communities, they can distribute essential hygiene products, raise awareness, and offer educational programs on hygiene practices. ■③ Individuals can contribute to tackling hygiene poverty by supporting local initiatives, donating hygiene products, or volunteering their time and skills. ■④ Advocacy is also crucial to creating a general understanding of the issue so that hygiene poverty is recognized and actively combated.

Hygiene poverty is a serious problem that has a significant impact on the lives of billions of people. The consequences of hygiene poverty can be far-reaching, impacting both physical and mental health. It is only through collective efforts that we can ensure everyone has access to the basic hygiene products they need to stay healthy and well.

Which of the following is closest in meaning to “perpetuate” in the second paragraph?$r$, $r$["Reverse.","Continue.","Weaken.","Finish."]$r$::jsonb, $r$["Continue."]$r$::jsonb, $r$正確答案：(B)Continue.。
解析：以下單字何者與第二段中「perpetuate」的含義最接近？(A)反轉。(B)繼續。(C)削弱。(D)完成。$r$, $r${"paperNumber":40,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$4232414f2db8f2e94acc2493ed50e535261098f64c9caeba102262a29d09daa2$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4232414f2db8f2e94acc2493ed50e535261098f64c9caeba102262a29d09daa2$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Imagine being unable to wash your clothes or hair because you can’t afford laundry detergent or shampoo. Imagine sharing a toothbrush with other family members or staying away from your friends because of not having soap or period products. This is the reality for an estimated 2.3 billion people in the world. The high cost of living combined with limited financial resources leaves many individuals and families struggling to afford basic hygiene products. However, most of us are unaware hygiene poverty exists and do not understand the devastating impact it can have on people’s physical and mental well-being.

One of the immediate consequences of hygiene poverty is the adverse impact on personal hygiene and health. When individuals cannot afford items like sanitary products, they are forced to resort to unsanitary alternatives or reuse items, which can lead to infections and health issues. Moreover, the lack of access to hygiene essentials contributes to low self-esteem and a sense of shame, causing psychological distress and obstructing social interactions. ■① Children are particularly vulnerable to the effects of hygiene poverty. Without access to clean diapers, soap, and adequate sanitary facilities, their health and well-being are compromised. ■② Additionally, the absence of proper hygiene practices can hinder their educational opportunities, as they may miss school due to embarrassment or health-related issues. This perpetuates a cycle of poverty and limited prospects for a better future.

To combat hygiene poverty, collective action is essential. Charitable organizations and non-government organizations play a crucial role in providing hygiene kits and support to those in need. By partnering with local communities, they can distribute essential hygiene products, raise awareness, and offer educational programs on hygiene practices. ■③ Individuals can contribute to tackling hygiene poverty by supporting local initiatives, donating hygiene products, or volunteering their time and skills. ■④ Advocacy is also crucial to creating a general understanding of the issue so that hygiene poverty is recognized and actively combated.

Hygiene poverty is a serious problem that has a significant impact on the lives of billions of people. The consequences of hygiene poverty can be far-reaching, impacting both physical and mental health. It is only through collective efforts that we can ensure everyone has access to the basic hygiene products they need to stay healthy and well.

Examine blocks ①～④ in the passage and indicate at which block the following sentence could be inserted into the passage: “For example, at Woyiraboya CarePoint in Ethiopia, children recently received body soap, hand soap, laundry detergent, and hair oil to take home.”$r$, $r$["①","②","③","④"]$r$::jsonb, $r$["③"]$r$::jsonb, $r$正確答案：(C)③。
解析：查閱文章中的①～④，並指出在哪個方塊中可以插入以下句子：「例如，在衣索比亞的 Woyiraboya CarePoint，兒童最近收到了沐浴乳、洗手乳、洗衣粉還有髮油帶回家。」$r$, $r${"paperNumber":41,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$c1d8da43fdda462a3fa32f2b4488d8c9de6c667b50593d756b5c13a125ba9994$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c1d8da43fdda462a3fa32f2b4488d8c9de6c667b50593d756b5c13a125ba9994$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 39-42 題】
Imagine being unable to wash your clothes or hair because you can’t afford laundry detergent or shampoo. Imagine sharing a toothbrush with other family members or staying away from your friends because of not having soap or period products. This is the reality for an estimated 2.3 billion people in the world. The high cost of living combined with limited financial resources leaves many individuals and families struggling to afford basic hygiene products. However, most of us are unaware hygiene poverty exists and do not understand the devastating impact it can have on people’s physical and mental well-being.

One of the immediate consequences of hygiene poverty is the adverse impact on personal hygiene and health. When individuals cannot afford items like sanitary products, they are forced to resort to unsanitary alternatives or reuse items, which can lead to infections and health issues. Moreover, the lack of access to hygiene essentials contributes to low self-esteem and a sense of shame, causing psychological distress and obstructing social interactions. ■① Children are particularly vulnerable to the effects of hygiene poverty. Without access to clean diapers, soap, and adequate sanitary facilities, their health and well-being are compromised. ■② Additionally, the absence of proper hygiene practices can hinder their educational opportunities, as they may miss school due to embarrassment or health-related issues. This perpetuates a cycle of poverty and limited prospects for a better future.

To combat hygiene poverty, collective action is essential. Charitable organizations and non-government organizations play a crucial role in providing hygiene kits and support to those in need. By partnering with local communities, they can distribute essential hygiene products, raise awareness, and offer educational programs on hygiene practices. ■③ Individuals can contribute to tackling hygiene poverty by supporting local initiatives, donating hygiene products, or volunteering their time and skills. ■④ Advocacy is also crucial to creating a general understanding of the issue so that hygiene poverty is recognized and actively combated.

Hygiene poverty is a serious problem that has a significant impact on the lives of billions of people. The consequences of hygiene poverty can be far-reaching, impacting both physical and mental health. It is only through collective efforts that we can ensure everyone has access to the basic hygiene products they need to stay healthy and well.

How is the article organized to present information about hygiene poverty?$r$, $r$["Order and Sequence.","Cause and effect.","Compare and contrast.","Problem and solution."]$r$::jsonb, $r$["Problem and solution."]$r$::jsonb, $r$正確答案：(D)Problem and solution.。
解析：文章如何組織來呈現有關衛生貧困的訊息？(A)順序。(B)因果關係。(C)相同與相異。(D)問題與解決方法。$r$, $r${"paperNumber":42,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"39-42","section":"閱讀測驗"}$r$::jsonb, $r$58421bf49b5ba09e2f0a6f0610801909430f7126d62838a9890fdeb242100556$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$58421bf49b5ba09e2f0a6f0610801909430f7126d62838a9890fdeb242100556$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
All species of plants have their own ways to survive. They multiply or reproduce mainly through pollination. Pollination commonly occurs through the wind blowing, through insects carrying the pollen from plant to plant or through self-pollination. A primitive plant called a cycad is pollinated by insects named thrips and the way by which it attracts bugs is very special and unique.

Known as “living fossils” because of their primitive structure, cycads have been around since some 290 to 250 million years ago. Cycads’ seeds are exposed on the surface rather than enclosed. A cycad’s main trunk is usually underground, with its leaves sticking up above ground situated around a single cone. The color of the cone changes from greenish to yellow as it matures. The scales of the cone start to open during pollination, when they spread to leave tiny spaces in between the scales.

Scientists previously believed that cycads were pollinated by wind blowing pollen from male cones to female cones. But later, the theory was overturned because the space was too small to successfully pollinate. Then they discovered the thrips, a real cycad pollinator. This is how it works: cycads reproduce through the pollination carried out by the thrips activity. Cycads have a pollination period, during which male cones have the unique ability to raise their temperatures at midnight each day to emit a substantial odor known as beta-myrcene. When increasing to toxic level, the odor is lethal to the thrips and thus drives them away from the male cones with pollen stuck to their bodies. As the dawn approaches, the plants cool down and emit much lower levels of beta-myrcene, which again attracts the thrips and the pollen they carry away back to the plants, especially to the female cones. In the process, the thrips effectively remove pollen from the male cones and leave it in the female cones and the successful pollination is completed.

Scientists believe that plants have evolved by producing chemical defenses in order to drive away animals that would eat them. Over centuries, cycads have refined the functions they are capable of to become a sustainable species. That is why cycads have existed over a timeline of more than 250 million years.

What is the main purpose of the passage?$r$, $r$["To show the complex process of the cycad’s evolution.","To reveal the long-term mystery of the cycad’s structure.","To explain how the cycad reproduces through pollination.","To demonstrate special or different pollinators of the cycad."]$r$::jsonb, $r$["To explain how the cycad reproduces through pollination."]$r$::jsonb, $r$正確答案：(C)To explain how the cycad reproduces through pollination.。
解析：下列何者為這篇文章的主旨？(A)解釋蘇鐵進化的複雜過程。(B)揭示蘇鐵結構的長期謎團。(C)解釋蘇鐵如何透過授粉繁殖。(D)展示蘇鐵的特殊或不同傳粉者。$r$, $r${"paperNumber":43,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$c2dbacaad94c902e83efcece2085aa8a64fe0bff75c17434846a2d420e4bdfec$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c2dbacaad94c902e83efcece2085aa8a64fe0bff75c17434846a2d420e4bdfec$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
All species of plants have their own ways to survive. They multiply or reproduce mainly through pollination. Pollination commonly occurs through the wind blowing, through insects carrying the pollen from plant to plant or through self-pollination. A primitive plant called a cycad is pollinated by insects named thrips and the way by which it attracts bugs is very special and unique.

Known as “living fossils” because of their primitive structure, cycads have been around since some 290 to 250 million years ago. Cycads’ seeds are exposed on the surface rather than enclosed. A cycad’s main trunk is usually underground, with its leaves sticking up above ground situated around a single cone. The color of the cone changes from greenish to yellow as it matures. The scales of the cone start to open during pollination, when they spread to leave tiny spaces in between the scales.

Scientists previously believed that cycads were pollinated by wind blowing pollen from male cones to female cones. But later, the theory was overturned because the space was too small to successfully pollinate. Then they discovered the thrips, a real cycad pollinator. This is how it works: cycads reproduce through the pollination carried out by the thrips activity. Cycads have a pollination period, during which male cones have the unique ability to raise their temperatures at midnight each day to emit a substantial odor known as beta-myrcene. When increasing to toxic level, the odor is lethal to the thrips and thus drives them away from the male cones with pollen stuck to their bodies. As the dawn approaches, the plants cool down and emit much lower levels of beta-myrcene, which again attracts the thrips and the pollen they carry away back to the plants, especially to the female cones. In the process, the thrips effectively remove pollen from the male cones and leave it in the female cones and the successful pollination is completed.

Scientists believe that plants have evolved by producing chemical defenses in order to drive away animals that would eat them. Over centuries, cycads have refined the functions they are capable of to become a sustainable species. That is why cycads have existed over a timeline of more than 250 million years.

According to the passage, what role does the thrips play in the cycad’s reproduction?$r$, $r$["A prey.","A shelter.","A medium.","A predator."]$r$::jsonb, $r$["A medium."]$r$::jsonb, $r$正確答案：(C)A medium.。
解析：根據本文，薊馬在蘇鐵植物的繁殖中扮演什麼角色？(A)獵物。(B)庇護所。(C)媒介。(D)捕食者。$r$, $r${"paperNumber":44,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$46cb02cd00a5215d3a3c6c8d6c67a1175aa07fef5d26d71892a8a54b55b23f31$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$46cb02cd00a5215d3a3c6c8d6c67a1175aa07fef5d26d71892a8a54b55b23f31$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
All species of plants have their own ways to survive. They multiply or reproduce mainly through pollination. Pollination commonly occurs through the wind blowing, through insects carrying the pollen from plant to plant or through self-pollination. A primitive plant called a cycad is pollinated by insects named thrips and the way by which it attracts bugs is very special and unique.

Known as “living fossils” because of their primitive structure, cycads have been around since some 290 to 250 million years ago. Cycads’ seeds are exposed on the surface rather than enclosed. A cycad’s main trunk is usually underground, with its leaves sticking up above ground situated around a single cone. The color of the cone changes from greenish to yellow as it matures. The scales of the cone start to open during pollination, when they spread to leave tiny spaces in between the scales.

Scientists previously believed that cycads were pollinated by wind blowing pollen from male cones to female cones. But later, the theory was overturned because the space was too small to successfully pollinate. Then they discovered the thrips, a real cycad pollinator. This is how it works: cycads reproduce through the pollination carried out by the thrips activity. Cycads have a pollination period, during which male cones have the unique ability to raise their temperatures at midnight each day to emit a substantial odor known as beta-myrcene. When increasing to toxic level, the odor is lethal to the thrips and thus drives them away from the male cones with pollen stuck to their bodies. As the dawn approaches, the plants cool down and emit much lower levels of beta-myrcene, which again attracts the thrips and the pollen they carry away back to the plants, especially to the female cones. In the process, the thrips effectively remove pollen from the male cones and leave it in the female cones and the successful pollination is completed.

Scientists believe that plants have evolved by producing chemical defenses in order to drive away animals that would eat them. Over centuries, cycads have refined the functions they are capable of to become a sustainable species. That is why cycads have existed over a timeline of more than 250 million years.

Which of the following is a part of the cycad’s evolution?$r$, $r$["The cycad emits poison during pollination.","The cycad attracts thrips during pollination.","The cycad becomes warm during maturation.","The cycad changes its color during maturation."]$r$::jsonb, $r$["The cycad emits poison during pollination."]$r$::jsonb, $r$正確答案：(A)The cycad emits poison during pollination.。
解析：以下何者是蘇鐵進化的一部分？(A)蘇鐵在授粉期間釋放毒物。(B)蘇鐵在授粉期間吸引薊馬。(C)蘇鐵在成熟過程中變得溫暖。(D)蘇鐵在成熟過程中會改變顏色。$r$, $r${"paperNumber":45,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$6b81063065cfc87011be253c1797e5506ea1156b4ca118e383ceaad164b71c3d$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6b81063065cfc87011be253c1797e5506ea1156b4ca118e383ceaad164b71c3d$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
All species of plants have their own ways to survive. They multiply or reproduce mainly through pollination. Pollination commonly occurs through the wind blowing, through insects carrying the pollen from plant to plant or through self-pollination. A primitive plant called a cycad is pollinated by insects named thrips and the way by which it attracts bugs is very special and unique.

Known as “living fossils” because of their primitive structure, cycads have been around since some 290 to 250 million years ago. Cycads’ seeds are exposed on the surface rather than enclosed. A cycad’s main trunk is usually underground, with its leaves sticking up above ground situated around a single cone. The color of the cone changes from greenish to yellow as it matures. The scales of the cone start to open during pollination, when they spread to leave tiny spaces in between the scales.

Scientists previously believed that cycads were pollinated by wind blowing pollen from male cones to female cones. But later, the theory was overturned because the space was too small to successfully pollinate. Then they discovered the thrips, a real cycad pollinator. This is how it works: cycads reproduce through the pollination carried out by the thrips activity. Cycads have a pollination period, during which male cones have the unique ability to raise their temperatures at midnight each day to emit a substantial odor known as beta-myrcene. When increasing to toxic level, the odor is lethal to the thrips and thus drives them away from the male cones with pollen stuck to their bodies. As the dawn approaches, the plants cool down and emit much lower levels of beta-myrcene, which again attracts the thrips and the pollen they carry away back to the plants, especially to the female cones. In the process, the thrips effectively remove pollen from the male cones and leave it in the female cones and the successful pollination is completed.

Scientists believe that plants have evolved by producing chemical defenses in order to drive away animals that would eat them. Over centuries, cycads have refined the functions they are capable of to become a sustainable species. That is why cycads have existed over a timeline of more than 250 million years.

Based on the passage, which of the following statements is true?$r$, $r$["The seeds of a cycad are hidden in the leaves to avoid thrips.","Thrips usually go from male cycads to female ones to pollinate.","The simple structure of the cycad has helped itself survive attacks.","The smell from beta-myrcene attracts thrips to help with pollination."]$r$::jsonb, $r$["Thrips usually go from male cycads to female ones to pollinate."]$r$::jsonb, $r$正確答案：(B)Thrips usually go from male cycads to female ones to pollinate.。
解析：根據這篇文章，下列何者敘述正確？(A)蘇鐵的種子隱藏在葉子中以避免薊馬。(B)薊馬通常從雄性蘇鐵植物到雌性蘇鐵植物進行授粉。(C)蘇鐵的簡單結構幫助其在攻擊中倖存下來。(D)β-月桂烯的氣味會吸引薊馬來幫助授粉。$r$, $r${"paperNumber":46,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$b1f87ee2823d0776e3334c54ae5c0ca5020f481cdb588e6593ab983652fdeb11$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b1f87ee2823d0776e3334c54ae5c0ca5020f481cdb588e6593ab983652fdeb11$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 47-50 題】
Jeff
2021.12.31
“I’m still trying to get rid of the unpleasant feelings in my life. I think 2022 will be an upgrade on 2021, but I still don’t want to do anything. I will continue to ‘lie flat’. I enjoy this state.”

Jeff
2021.10.10
“I enjoyed my trip in Vietnam so much! I met a group of relaxed elderly men today in a park. I was deeply inspired by their ethos: Lying flat is a state of mind – that is, I feel that many things are not worthy of my attention and energy.”

Jeff
2020.08.31
“The company I worked for downsized and I got fired. It’s time to take a break and travel.”

Jeff
2020.05.14
“The COVID-19 Pandemic is devastating. Maybe working overtime and making money should not be my priorities in life.”

Jeff
2019.08.30
“I met my artist friend Ken today. It surprised me that he could live such a fulfilling life with little money.”

The concept of “lying flat,” or “tang ping” in Chinese, has gained popularity since 2021. It emerged in China as a response to societal pressures and the fast-paced, competitive nature of modern life. The younger generation has been facing intense work pressure, soaring housing costs, and limited job opportunities, leading to widespread disappointment. This movement has gained particular traction among younger professionals within China’s technology industry, where the prevailing “996” schedule expects employees to work from 9 a.m. – 9 p.m. for 6 days a week. The impact of the pandemic has further contributed to apathy and exhaustion among people. They literally just want to lie down with a book, or sit and watch some TV, rather than keep the momentum going by working hard. This means that while the COVID pandemic might be abating, the tang ping movement is not. However, this attitude has consequential effects on both individuals and society as a whole. While it provides momentary relief from societal pressures, it can curb personal growth, innovation, and economic development. Additionally, it poses challenges to China’s long-term sustainability and prosperity, as it limits ambition and productivity.

The idea of people doing nothing is particularly jarring for Chinese authorities, as it reflects a sort of silent rebellion that cannot easily be suppressed. Controlling protests in the streets is one thing, but getting millions of individuals out of their beds and forcing them to engage in society is entirely different. As a growing number of China’s youths push back against China’s labor expectations, the loss of productivity will restrict China’s competitive edge across many of China’s most sensitive sectors—including retail and technology—which have historically been notorious for promoting the intensive “996” schedule. So it’s little wonder that President Xi Jinping and the rest of China’s leadership are so intent on stamping out this lying-flat ethos that has become such an outsized threat.

The following are some responses from Jeff’s friends. Whose response shares the same idea in Jeff’s posts about “lying flat”?（多選題，4 分）

Jeff’s Post
(A) Kate Hsieh: While your decision to ‘lie flat’ may provide short-term relief, it’s important to remember the value of hard work and its contribution to personal growth and success.
(B) William Lee: Your decision to ‘lie flat’ is understandable. It’s important to prioritize our well-being and find fulfillment outside of work.
(C) Edward Chen: Your choice to do nothing may delay your long-term prospects and limit your opportunities for personal and professional development.
(D) Sophie Lu: Instead of ‘lying flat,’ it’s more productive to explore alternative approaches, such as time management strategies or pursuing passions outside of work, to achieve a better balance.
(E) Philip Lin: I admire your courage to break away from the work-centered lifestyle. It takes self-awareness to recognize the need for a change.
(F) Anne Chou: Rather than ‘lying flat,’ individuals should focus on finding ways to improve their work-life balance and seek fulfillment through meaningful and productive activities.$r$, $r$["Kate Hsieh","William Lee","Edward Chen","Sophie Lu","Philip Lin","Anne Chou"]$r$::jsonb, $r$["William Lee","Philip Lin"]$r$::jsonb, $r$正確答案：(B)William Lee、(E)Philip Lin。
解析：以下是 Jeff 朋友的一些回應。誰的回答和 Jeff 關於「躺平」的貼文想法相同？(A) Kate Hsieh：雖然「躺平」的決定可能帶來短期的緩解，但重要的是要記住努力工作的價值及其對個人成長和成功的貢獻。(B) William Lee：你「躺平」的決定是可以理解的。優先考慮我們的福祉並在工作之外找到滿足感非常重要。(C) Edward Chen：你選擇不採取任何行動可能耽擱你的前途，並限制你個人和職業發展的機會。(D) Sophie Lu：與其「躺平」，不如探索其他方法，例如時間管理策略或追求工作之外的興趣，以實現更好的平衡，這樣會更有效。(E) Philip Lin：我欽佩你擺脫以工作為中心的生活方式的勇氣。這需要自我意識來意識到改變的必要性。(F) Anne Chou：個人應專注於尋找改善工作與生活平衡的方法，並透過有意義和富有成效的活動尋求滿足感，而不是「躺平」。此題可以依據臉書貼文得知 Jeff 對躺平主義的認識以及對其正面的肯定，因此 William 與 Philip 的回應與 Jeff 的想法相同。$r$, $r${"paperNumber":47,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"47-50","section":"混合題","pickCount":2}$r$::jsonb, $r$4798452233fa848f48b0250fbc9ed694115deb6b13e5d3c931fe2a275195172a$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4798452233fa848f48b0250fbc9ed694115deb6b13e5d3c931fe2a275195172a$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Jeff
2021.12.31
“I’m still trying to get rid of the unpleasant feelings in my life. I think 2022 will be an upgrade on 2021, but I still don’t want to do anything. I will continue to ‘lie flat’. I enjoy this state.”

Jeff
2021.10.10
“I enjoyed my trip in Vietnam so much! I met a group of relaxed elderly men today in a park. I was deeply inspired by their ethos: Lying flat is a state of mind – that is, I feel that many things are not worthy of my attention and energy.”

Jeff
2020.08.31
“The company I worked for downsized and I got fired. It’s time to take a break and travel.”

Jeff
2020.05.14
“The COVID-19 Pandemic is devastating. Maybe working overtime and making money should not be my priorities in life.”

Jeff
2019.08.30
“I met my artist friend Ken today. It surprised me that he could live such a fulfilling life with little money.”

The concept of “lying flat,” or “tang ping” in Chinese, has gained popularity since 2021. It emerged in China as a response to societal pressures and the fast-paced, competitive nature of modern life. The younger generation has been facing intense work pressure, soaring housing costs, and limited job opportunities, leading to widespread disappointment. This movement has gained particular traction among younger professionals within China’s technology industry, where the prevailing “996” schedule expects employees to work from 9 a.m. – 9 p.m. for 6 days a week. The impact of the pandemic has further contributed to apathy and exhaustion among people. They literally just want to lie down with a book, or sit and watch some TV, rather than keep the momentum going by working hard. This means that while the COVID pandemic might be abating, the tang ping movement is not. However, this attitude has consequential effects on both individuals and society as a whole. While it provides momentary relief from societal pressures, it can curb personal growth, innovation, and economic development. Additionally, it poses challenges to China’s long-term sustainability and prosperity, as it limits ambition and productivity.

The idea of people doing nothing is particularly jarring for Chinese authorities, as it reflects a sort of silent rebellion that cannot easily be suppressed. Controlling protests in the streets is one thing, but getting millions of individuals out of their beds and forcing them to engage in society is entirely different. As a growing number of China’s youths push back against China’s labor expectations, the loss of productivity will restrict China’s competitive edge across many of China’s most sensitive sectors—including retail and technology—which have historically been notorious for promoting the intensive “996” schedule. So it’s little wonder that President Xi Jinping and the rest of China’s leadership are so intent on stamping out this lying-flat ethos that has become such an outsized threat.

【第四十八題】
48.-49. 請從文章中找出最適當的單詞（word）填入下列句子空格中，並視語法需要做適當的字形變化。每格限填一個單詞（word）。（填充，4 分）
The “lying flat” concept in China has gained popularity as a response to societal pressures and the competitive nature of modern life. The younger generation, facing intense work pressure, soaring housing costs, and limited job opportunities, has become ＿＿＿＿ at the competitive society. This movement, particularly prevalent in the technology industry with its demanding “996” schedule, reflects a desire to resist and escape the relentless pursuit of success. However, it raises concerns about 49 personal growth and economic development.$r$, $r$[]$r$::jsonb, $r$["disappointed"]$r$::jsonb, $r$滿分參考答案：disappointed。
解析：作為對社會壓力和現代生活競爭本質的回應，「躺平」的概念在中國愈來愈受歡迎。年輕一代面臨巨大的工作壓力、飆升的住房成本和有限的就業機會，對競爭激烈的社會感到失望。短文中得知空格在談年輕一代對社會現象的感受，因此從第一段中選擇名詞 disappointment 做變化以合乎文法。評分原則：每題 2 分，單字須全對才給分，共 4 分。$r$, $r${"paperNumber":48,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"47-50","section":"混合題","blanks":[["disappointed"]]}$r$::jsonb, $r$d2bae30771a08c48f4f21a2d821078f4a0657569ef7f96dada89915132eef10b$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2bae30771a08c48f4f21a2d821078f4a0657569ef7f96dada89915132eef10b$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Jeff
2021.12.31
“I’m still trying to get rid of the unpleasant feelings in my life. I think 2022 will be an upgrade on 2021, but I still don’t want to do anything. I will continue to ‘lie flat’. I enjoy this state.”

Jeff
2021.10.10
“I enjoyed my trip in Vietnam so much! I met a group of relaxed elderly men today in a park. I was deeply inspired by their ethos: Lying flat is a state of mind – that is, I feel that many things are not worthy of my attention and energy.”

Jeff
2020.08.31
“The company I worked for downsized and I got fired. It’s time to take a break and travel.”

Jeff
2020.05.14
“The COVID-19 Pandemic is devastating. Maybe working overtime and making money should not be my priorities in life.”

Jeff
2019.08.30
“I met my artist friend Ken today. It surprised me that he could live such a fulfilling life with little money.”

The concept of “lying flat,” or “tang ping” in Chinese, has gained popularity since 2021. It emerged in China as a response to societal pressures and the fast-paced, competitive nature of modern life. The younger generation has been facing intense work pressure, soaring housing costs, and limited job opportunities, leading to widespread disappointment. This movement has gained particular traction among younger professionals within China’s technology industry, where the prevailing “996” schedule expects employees to work from 9 a.m. – 9 p.m. for 6 days a week. The impact of the pandemic has further contributed to apathy and exhaustion among people. They literally just want to lie down with a book, or sit and watch some TV, rather than keep the momentum going by working hard. This means that while the COVID pandemic might be abating, the tang ping movement is not. However, this attitude has consequential effects on both individuals and society as a whole. While it provides momentary relief from societal pressures, it can curb personal growth, innovation, and economic development. Additionally, it poses challenges to China’s long-term sustainability and prosperity, as it limits ambition and productivity.

The idea of people doing nothing is particularly jarring for Chinese authorities, as it reflects a sort of silent rebellion that cannot easily be suppressed. Controlling protests in the streets is one thing, but getting millions of individuals out of their beds and forcing them to engage in society is entirely different. As a growing number of China’s youths push back against China’s labor expectations, the loss of productivity will restrict China’s competitive edge across many of China’s most sensitive sectors—including retail and technology—which have historically been notorious for promoting the intensive “996” schedule. So it’s little wonder that President Xi Jinping and the rest of China’s leadership are so intent on stamping out this lying-flat ethos that has become such an outsized threat.

【第四十九題】
48.-49. 請從文章中找出最適當的單詞（word）填入下列句子空格中，並視語法需要做適當的字形變化。每格限填一個單詞（word）。（填充，4 分）
The “lying flat” concept in China has gained popularity as a response to societal pressures and the competitive nature of modern life. The younger generation, facing intense work pressure, soaring housing costs, and limited job opportunities, has become 48 at the competitive society. This movement, particularly prevalent in the technology industry with its demanding “996” schedule, reflects a desire to resist and escape the relentless pursuit of success. However, it raises concerns about ＿＿＿＿ personal growth and economic development.$r$, $r$[]$r$::jsonb, $r$["curbing"]$r$::jsonb, $r$滿分參考答案：curbing。
解析：然而，它引發了人們對抑制個人成長和經濟發展的擔憂。短文最後提及躺平主義對社會的影響，亦可從文章第一段最後選擇動詞 curb 做分詞變化以合乎文法。評分原則：每題 2 分，單字須全對才給分，共 4 分。$r$, $r${"paperNumber":49,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"47-50","section":"混合題","blanks":[["curbing"]]}$r$::jsonb, $r$96411b0c05894fad222f7a00fed19f8afd3446dbaa18e8a3cbddb9b4227cfa5f$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$96411b0c05894fad222f7a00fed19f8afd3446dbaa18e8a3cbddb9b4227cfa5f$r$);
