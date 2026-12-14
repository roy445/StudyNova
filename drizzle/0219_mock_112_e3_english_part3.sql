-- StudyNova mock SQL 0219: 112-E3 part 3/4. Run in number order 0209-0231 in Neon. Re-run safe.
-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$閱讀測驗$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 43-46 題】
Sperm whales are giants of the deep sea. As the largest toothed predators on Earth, they are widely known for their distinctive shape—a large, block-shaped forehead that makes up about one-quarter to one-third of their body length, a relatively small jaw that contains its cone-shaped teeth, and a single blowhole that is located on the left side of the front of their enormous head.

Sperm whales derived their name in the 18th century. During this time, commercial whalers made a significant discovery: the head of the sperm whale contained an enormous organ filled with a white liquid. The whalers mistook the fluid for the whale’s sperm and thus named the species “sperm whale.”

The white liquid, spermaceti, helps the whales make sounds for echolocation. However, it is also the presence of it that led to the misery of sperm whales. Because of spermaceti’s great value in applications in oil lamps, lubricants, and candles, from 1800 to 1987, sperm whales were relentlessly pursued by the whaling industry. Thousands of them were hunted, which nearly destroyed all sperm whale populations. It was not until the International Whaling Commission implemented a hunting moratorium that the sperm whale finally gained protection from such exploitation.

While whaling is no longer a major threat, sperm whales now face another threat from human activity—entanglement in fishing gear. Once a sperm whale becomes entangled in fishing gear, it may swim long distances dragging attached equipment, resulting in exhaustion and stress. In a worse situation, the entanglement may severely restrict the whale’s freedom of movement, which hinders its ability to dive and catch food, leading to malnutrition and weight loss. In the worst situation, this may cause the whale to fail to reach the surface to breathe. As a result, it may drown.

Which of the following is the closest in meaning to the word “entangled” in the last paragraph?$r$, $r$["be tied up","be turned down","be brought in","be flipped over"]$r$::jsonb, $r$["be tied up"]$r$::jsonb, $r$正確答案：(A)be tied up。
解析：以下哪一個選項和最後一段所出現的「entangled」在字意上最相近？(A)被捆綁 (B)被拒絕 (C)被帶進來 (D)被快速翻動。$r$, $r${"paperNumber":46,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"43-46","section":"閱讀測驗"}$r$::jsonb, $r$8c2f337cdcf7c5b4c40dc37666b1afe99ad24a88c6a9e448590996a8474081d4$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c2f337cdcf7c5b4c40dc37666b1afe99ad24a88c6a9e448590996a8474081d4$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 47-50 題】
Around 12,000 years ago, with the rise of settled agricultural communities, humanity began actively utilizing natural resources in large amounts. However, as the occurrence of a series of recent disasters—from the coronavirus pandemic to America’s deadliest wildfire in a century—has clearly demonstrated, human activities seem to have gone too far. Our interference with the natural world has increased the likelihood of transforming human activities into tragedy. We created the Anthropocene, and now we are witnessing the negative consequences of the Anthropocene.

So, what exactly is the Anthropocene? The Anthropocene, an epoch marked by the profound impact of human activities on Earth’s ecosystems, signifies a dramatic change in the relationship between humanity and nature. Coined in 2000 by Nobel laureate Paul Crutzen, the term combines “anthropos,” the Greek word for “human,” with “-cene,” the suffix used for geological epochs. Crutzen believed that humans have a huge responsibility as caretakers of Earth. He thought it was high time for a name change to reflect our role. In 2007, he also talked about the “great acceleration,” which means the growing effects of human actions on the planet since the mid-20th century.

To reinforce the idea of human beings being the major harm to Earth, a few months after Crutzen introduced the term, he collaborated with an American biologist, Eugene Stoermer, to further develop the concept in an article centered around the Anthropocene in the International Geosphere-Biosphere Programme’s newsletter. They strongly argued that humanity had entered an unprecedented phase in the history of our planet, with humans becoming the primary driving force behind global changes. According to them, “without a major catastrophe, such as an asteroid impact or nuclear war, humankind would remain a major geological force for many millennia.” At this point, the impact of the thought-provoking term was still quite underestimated. But the concept took flight. Scholars from various fields start to offer distinct perspectives on the Anthropocene. Geologists examine stratigraphic evidence to pinpoint the geological markers of this epoch. Ecologists study the ecological consequences of human actions, such as biodiversity loss and climate change. Social scientists delve into the socioeconomic factors that drive these transformations, while philosophers reflect on the moral and ethical dimensions of our role as planetary stewards.

In conclusion, the concept of the Anthropocene serves as a testament to our planet’s susceptibility to human activities. It emphasizes the urgent need for collaboration involving different fields to address the multifaceted challenges posed by this epoch. Recognizing our responsibility, we must strive for sustainability, environmental stewardship, and holistic approaches that harmonize human progress with the preservation of Earth’s ecosystems. Only through collective action can we forge a path towards a more resilient and harmonious future for all life on our shared planet.

As mentioned in the passage, we human beings are the creators of the Anthropocene, and now we are experiencing the harmful outcomes of our own creation. What are the negative consequences mentioned in this passage?（多選題，2 分）$r$, $r$["An uncontrolled fire that spreads rapidly and uncontrollably across vegetation, typically in forested or wildland areas.","A situation where a popular tourist destination becomes overwhelmed with an excessive number of visitors.","The decline in the variety and abundance of different species in a specific habitat or on a global scale.","A global outbreak of a disease that affects a large number of people across multiple countries or continents.","An unequal distribution or disproportionality of individuals between genders within a specific context, such as a population, workforce, or social setting.","An economic downturn or contraction characterized by a significant decline in economic activity across multiple sectors of an economy."]$r$::jsonb, $r$["An uncontrolled fire that spreads rapidly and uncontrollably across vegetation, typically in forested or wildland areas.","The decline in the variety and abundance of different species in a specific habitat or on a global scale.","A global outbreak of a disease that affects a large number of people across multiple countries or continents."]$r$::jsonb, $r$正確答案：(A)、(C)、(D)。
解析：如文章所述，人類是人類世的創造者，然而現在我們正在承擔我們自己創造的後果。這篇文章中提到的負面後果有哪些？(A)此選項為「野火 wildfire」之定義：在林地或野外地區迅速且無法控制地蔓延的不受控火災。(B)此選項為「過度旅遊 overtourism」之定義：一個受歡迎的旅遊目的地因過多遊客而不堪重負的情況。(C)此選項為「生物多樣性流失 biodiversity loss」之定義：物種在特定棲息地或全球範圍內多樣性和豐富度的下降。(D)此選項為「大流行病 pandemic」之定義：影響多個國家或大陸上大量人口的全球性疾病爆發。(E)此選項為「男女性別比例不均 gender imbalance」之定義：在特定背景下（如人口、勞動力市場或社會環境）性別間個體的不平等分布或不相稱。(F)此選項為「經濟蕭條 recession」之定義：經濟活動在多個經濟環節中顯著下降的經濟衰退或收縮。選項(A)「野火」與(D)「大流行病」在文章第一段被提及；(C)「生物多樣性流失」在第三段被提及。其餘選項未被文章提及。$r$, $r${"paperNumber":47,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"47-50","section":"混合題","pickCount":3}$r$::jsonb, $r$f26171a15fde139fd95f4ef65b51d4c8a69abeca3fe76ec50a2d142113050c96$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f26171a15fde139fd95f4ef65b51d4c8a69abeca3fe76ec50a2d142113050c96$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 4, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-50 題】
Around 12,000 years ago, with the rise of settled agricultural communities, humanity began actively utilizing natural resources in large amounts. However, as the occurrence of a series of recent disasters—from the coronavirus pandemic to America’s deadliest wildfire in a century—has clearly demonstrated, human activities seem to have gone too far. Our interference with the natural world has increased the likelihood of transforming human activities into tragedy. We created the Anthropocene, and now we are witnessing the negative consequences of the Anthropocene.

So, what exactly is the Anthropocene? The Anthropocene, an epoch marked by the profound impact of human activities on Earth’s ecosystems, signifies a dramatic change in the relationship between humanity and nature. Coined in 2000 by Nobel laureate Paul Crutzen, the term combines “anthropos,” the Greek word for “human,” with “-cene,” the suffix used for geological epochs. Crutzen believed that humans have a huge responsibility as caretakers of Earth. He thought it was high time for a name change to reflect our role. In 2007, he also talked about the “great acceleration,” which means the growing effects of human actions on the planet since the mid-20th century.

To reinforce the idea of human beings being the major harm to Earth, a few months after Crutzen introduced the term, he collaborated with an American biologist, Eugene Stoermer, to further develop the concept in an article centered around the Anthropocene in the International Geosphere-Biosphere Programme’s newsletter. They strongly argued that humanity had entered an unprecedented phase in the history of our planet, with humans becoming the primary driving force behind global changes. According to them, “without a major catastrophe, such as an asteroid impact or nuclear war, humankind would remain a major geological force for many millennia.” At this point, the impact of the thought-provoking term was still quite underestimated. But the concept took flight. Scholars from various fields start to offer distinct perspectives on the Anthropocene. Geologists examine stratigraphic evidence to pinpoint the geological markers of this epoch. Ecologists study the ecological consequences of human actions, such as biodiversity loss and climate change. Social scientists delve into the socioeconomic factors that drive these transformations, while philosophers reflect on the moral and ethical dimensions of our role as planetary stewards.

In conclusion, the concept of the Anthropocene serves as a testament to our planet’s susceptibility to human activities. It emphasizes the urgent need for collaboration involving different fields to address the multifaceted challenges posed by this epoch. Recognizing our responsibility, we must strive for sustainability, environmental stewardship, and holistic approaches that harmonize human progress with the preservation of Earth’s ecosystems. Only through collective action can we forge a path towards a more resilient and harmonious future for all life on our shared planet.

請根據選文內容，從文章中選出兩個單詞（word），填入下列文句中的空格，並視語法需要作適當的字形變化，使句子語意完整、語法正確，且符合全文文意。（簡答，4 分）
The notion of the Anthropocene highlights our planet’s vulnerability to human activities and emphasizes the imperative of collaborative efforts across disciplines to confront the complex challenges presented by this epoch. Acknowledging our responsibility, we must endeavor to adopt ＿＿＿＿(1) practices, foster environmental stewardship, and embrace holistic approaches that safeguard and ＿＿＿＿(2) Earth’s ecosystems while promoting human progress. Only through such comprehensive action can we forge a path that ensures the long-term preservation of our shared planet’s delicate balance.$r$, $r$[]$r$::jsonb, $r$["sustainable","preserve"]$r$::jsonb, $r$滿分參考答案：(1) sustainable；(2) preserve。
解析：此題改寫自文章最後一段，根據文意，我們必須體認到我們的責任，努力追求可持續的實踐、環境管理和與地球生態系統保育相協調的方法，對應到文中 Recognizing our responsibility, we must strive for sustainability, environmental stewardship, and holistic approaches that harmonize human progress with the preservation of Earth’s ecosystems. 第一格以 sustainable practices 代換 sustainability，故第一格為「sustainable 持續的；永續的」。… embrace holistic approaches that safeguard and ______ Earth’s ecosystems while promoting human progress. 對應到文章 … holistic approaches that harmonize human progress with the preservation of Earth’s ecosystems.，故第二格對應 preservation，惟須配合上下文更改為動詞 preserve。評分原則：每小題 2 分，各小題須全對才給分，共 4 分。$r$, $r${"paperNumber":48,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"47-50","section":"混合題","blanks":[["sustainable"],["preserve"]]}$r$::jsonb, $r$ed128b0c0df4b9db02297a763a5faee3ab913982963dc190c801f252b5488ad4$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ed128b0c0df4b9db02297a763a5faee3ab913982963dc190c801f252b5488ad4$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 47-50 題】
Around 12,000 years ago, with the rise of settled agricultural communities, humanity began actively utilizing natural resources in large amounts. However, as the occurrence of a series of recent disasters—from the coronavirus pandemic to America’s deadliest wildfire in a century—has clearly demonstrated, human activities seem to have gone too far. Our interference with the natural world has increased the likelihood of transforming human activities into tragedy. We created the Anthropocene, and now we are witnessing the negative consequences of the Anthropocene.

So, what exactly is the Anthropocene? The Anthropocene, an epoch marked by the profound impact of human activities on Earth’s ecosystems, signifies a dramatic change in the relationship between humanity and nature. Coined in 2000 by Nobel laureate Paul Crutzen, the term combines “anthropos,” the Greek word for “human,” with “-cene,” the suffix used for geological epochs. Crutzen believed that humans have a huge responsibility as caretakers of Earth. He thought it was high time for a name change to reflect our role. In 2007, he also talked about the “great acceleration,” which means the growing effects of human actions on the planet since the mid-20th century.

To reinforce the idea of human beings being the major harm to Earth, a few months after Crutzen introduced the term, he collaborated with an American biologist, Eugene Stoermer, to further develop the concept in an article centered around the Anthropocene in the International Geosphere-Biosphere Programme’s newsletter. They strongly argued that humanity had entered an unprecedented phase in the history of our planet, with humans becoming the primary driving force behind global changes. According to them, “without a major catastrophe, such as an asteroid impact or nuclear war, humankind would remain a major geological force for many millennia.” At this point, the impact of the thought-provoking term was still quite underestimated. But the concept took flight. Scholars from various fields start to offer distinct perspectives on the Anthropocene. Geologists examine stratigraphic evidence to pinpoint the geological markers of this epoch. Ecologists study the ecological consequences of human actions, such as biodiversity loss and climate change. Social scientists delve into the socioeconomic factors that drive these transformations, while philosophers reflect on the moral and ethical dimensions of our role as planetary stewards.

In conclusion, the concept of the Anthropocene serves as a testament to our planet’s susceptibility to human activities. It emphasizes the urgent need for collaboration involving different fields to address the multifaceted challenges posed by this epoch. Recognizing our responsibility, we must strive for sustainability, environmental stewardship, and holistic approaches that harmonize human progress with the preservation of Earth’s ecosystems. Only through collective action can we forge a path towards a more resilient and harmonious future for all life on our shared planet.

Which of the following is closest in meaning to “took flight” in the third paragraph?（單選題，2 分）$r$, $r$["volunteered","decreased","soared","dived"]$r$::jsonb, $r$["soared"]$r$::jsonb, $r$正確答案：(C)soared。
解析：原句文意為「然而，這個概念卻開始傳播起來」，選項中只有(C)選項「soared」適合搭配主詞 the concept，表「概念傳播開來」。(A)選項表「自願做…」；(B)選項表「下降；減少」；(D)選項表「潛水」。$r$, $r${"paperNumber":49,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"47-50","section":"混合題"}$r$::jsonb, $r$21a10f910599f311902e5c8b61e3acd781b3308593c9fc3cc87b6fde04a01e34$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$21a10f910599f311902e5c8b61e3acd781b3308593c9fc3cc87b6fde04a01e34$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$混合題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 47-50 題】
Around 12,000 years ago, with the rise of settled agricultural communities, humanity began actively utilizing natural resources in large amounts. However, as the occurrence of a series of recent disasters—from the coronavirus pandemic to America’s deadliest wildfire in a century—has clearly demonstrated, human activities seem to have gone too far. Our interference with the natural world has increased the likelihood of transforming human activities into tragedy. We created the Anthropocene, and now we are witnessing the negative consequences of the Anthropocene.

So, what exactly is the Anthropocene? The Anthropocene, an epoch marked by the profound impact of human activities on Earth’s ecosystems, signifies a dramatic change in the relationship between humanity and nature. Coined in 2000 by Nobel laureate Paul Crutzen, the term combines “anthropos,” the Greek word for “human,” with “-cene,” the suffix used for geological epochs. Crutzen believed that humans have a huge responsibility as caretakers of Earth. He thought it was high time for a name change to reflect our role. In 2007, he also talked about the “great acceleration,” which means the growing effects of human actions on the planet since the mid-20th century.

To reinforce the idea of human beings being the major harm to Earth, a few months after Crutzen introduced the term, he collaborated with an American biologist, Eugene Stoermer, to further develop the concept in an article centered around the Anthropocene in the International Geosphere-Biosphere Programme’s newsletter. They strongly argued that humanity had entered an unprecedented phase in the history of our planet, with humans becoming the primary driving force behind global changes. According to them, “without a major catastrophe, such as an asteroid impact or nuclear war, humankind would remain a major geological force for many millennia.” At this point, the impact of the thought-provoking term was still quite underestimated. But the concept took flight. Scholars from various fields start to offer distinct perspectives on the Anthropocene. Geologists examine stratigraphic evidence to pinpoint the geological markers of this epoch. Ecologists study the ecological consequences of human actions, such as biodiversity loss and climate change. Social scientists delve into the socioeconomic factors that drive these transformations, while philosophers reflect on the moral and ethical dimensions of our role as planetary stewards.

In conclusion, the concept of the Anthropocene serves as a testament to our planet’s susceptibility to human activities. It emphasizes the urgent need for collaboration involving different fields to address the multifaceted challenges posed by this epoch. Recognizing our responsibility, we must strive for sustainability, environmental stewardship, and holistic approaches that harmonize human progress with the preservation of Earth’s ecosystems. Only through collective action can we forge a path towards a more resilient and harmonious future for all life on our shared planet.

Which of the following best describes the term “the Anthropocene”?（單選題，2 分）$r$, $r$["A geological epoch characterized by the impact of human activities on Earth’s ecosystems.","A phenomenon that fosters interdisciplinary cooperation and technological progress.","A catastrophic event caused by an asteroid impact or nuclear war.","A newsletter article written by Paul Crutzen and Eugene Stoermer."]$r$::jsonb, $r$["A geological epoch characterized by the impact of human activities on Earth’s ecosystems."]$r$::jsonb, $r$正確答案：(A)A geological epoch characterized by the impact of human activities on Earth’s ecosystems.。
解析：下列哪個敘述最符合「人類世」的定義？(A)一種地質年代，其特徵為人類活動對地球生態系統的影響。(B)一種促進各領域合作和技術進步的現象。(C)一種由小行星撞擊或核戰引起的災難事件。(D)一篇由 Paul Crutzen 和 Eugene Stoermer 撰寫的新聞通訊文章。根據文章第二段內容，人類世是一個以人類活動對地球生態系統的深遠影響為特徵的時代，故答案應為(A)。$r$, $r${"paperNumber":50,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"47-50","section":"混合題"}$r$::jsonb, $r$30750140db08495e5b0b5f1881ac65cc392a2d84a12e74d71ca919b72b15f21b$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$30750140db08495e5b0b5f1881ac65cc392a2d84a12e74d71ca919b72b15f21b$r$);

-- Q51 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
因應全球暖化和空汙嚴重的議題，近期世界各國都宣布能源節約的目標。$r$, $r$[]$r$::jsonb, $r$["In response to issues of global warming and serious air pollution, countries worldwide have announced their goals of energy conservation recently."]$r$::jsonb, $r$In response to issues of global warming and serious air pollution, countries worldwide have announced their goals of energy conservation recently.$r$, $r${"paperNumber":51,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"中譯英","section":"中譯英","referenceAnswer":"In response to issues of global warming and serious air pollution, countries worldwide have announced their goals of energy conservation recently.","maxPoints":4}$r$::jsonb, $r$07534f8593155817f67430f4123ad3302f1e798f101e9cbe8a2e07aad119f0a5$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07534f8593155817f67430f4123ad3302f1e798f101e9cbe8a2e07aad119f0a5$r$);

-- Q52 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
為達到能源節約的要求，各車廠都致力於電動車的發展。$r$, $r$[]$r$::jsonb, $r$["To meet the demand for energy conservation, all car manufacturers are dedicated to the development of electric vehicles."]$r$::jsonb, $r$To meet the demand for energy conservation, all car manufacturers are dedicated to the development of electric vehicles.$r$, $r${"paperNumber":52,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"中譯英","section":"中譯英","referenceAnswer":"To meet the demand for energy conservation, all car manufacturers are dedicated to the development of electric vehicles.","maxPoints":4,"alternates":["To meet the demand for energy conservation, all car manufacturers are dedicated to the development of electric cars."]}$r$::jsonb, $r$3c3a2a7e449144b53172d9e6686c29c9bcf7118166aad9c8dea215bc7e7585b1$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3c3a2a7e449144b53172d9e6686c29c9bcf7118166aad9c8dea215bc7e7585b1$r$);

-- Q53 (英文作文)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 新竹區聯合模擬考英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少 120 個單詞（words）。

提示：下面圖片所呈現的 2 個場景是假期出遊的熱門選項，請依自己的喜好選擇，寫一篇英文作文，文長約 120 個單詞。文分兩段，第一段描述兩張圖片中所呈現的場景；第二段則說明自己會選擇哪一個旅遊場景並說明理由。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"112 新竹區聯合模擬考英文","source":"mock-112-e3","group":"英文作文","section":"英文作文","maxPoints":20,"rubric":"本大題總分 20 分，採整體式評分，分為五等級：特優（19～20 分）、優（15～18 分）、可（10～14 分）、差（5～9 分）、劣（0～4 分），閱卷委員於閱讀完考生試卷後，初步決定一個分數，再以各分項評分標準檢閱是否符合此分數。另外，字數明顯不足，扣 1 分。未分段，扣 1 分；寫多段，不扣分。分項指標：內容（主題（句）清楚切題，並有具體、完整的相關細節支持）、組織（重點分明，有開頭、發展、結尾，前後連貫，轉承語使用得當）、文法、句構（全文幾無文法、格式、標點錯誤，文句結構富變化）、字彙、拼字（用字精確、得宜，且幾無拼字、大小寫錯誤）。文不對題或沒有寫者，其他各項均以零分計算。","imagePrompt":"假期出遊的熱門選項：圖 A 遊樂園場景、圖 B 野餐場景（圖片見題目附圖）","images":[{"src":"/mock-112-e3-essay.jpg","alt":"圖 A 遊樂園與圖 B 樹下野餐場景"}]}$r$::jsonb, $r$0e85aa36c12280947d6453809817d2e461fba6703b196f9f09de9581c67c99c3$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0e85aa36c12280947d6453809817d2e461fba6703b196f9f09de9581c67c99c3$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$879f049a924186acaa5c92f6310af2cac3867d03ac6e60deb4163239116631b0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":1,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$879f049a924186acaa5c92f6310af2cac3867d03ac6e60deb4163239116631b0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$328774df0d5e0623f47a3a9993314bd57e4d3bbaed7b24effd3cd505c530a22b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":2,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$328774df0d5e0623f47a3a9993314bd57e4d3bbaed7b24effd3cd505c530a22b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ade9841aa79cdb38cb43bb434661729ccb79d0706da58e67f8195e831c1ca6db$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":3,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ade9841aa79cdb38cb43bb434661729ccb79d0706da58e67f8195e831c1ca6db$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6f14655c82643fc40cc988d2f7cbb4f340526af788e1590d4babd7c66865ae4f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":4,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6f14655c82643fc40cc988d2f7cbb4f340526af788e1590d4babd7c66865ae4f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c98bdc1d7926f3a11d8e9336a795fa4f699480c42527662f7da143b9629e9b96$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":5,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c98bdc1d7926f3a11d8e9336a795fa4f699480c42527662f7da143b9629e9b96$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$afbece7d8667269991e672f44f5312b93c336f2bb9887df2a8f203f0283b67bf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":6,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$afbece7d8667269991e672f44f5312b93c336f2bb9887df2a8f203f0283b67bf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6fa42954b67ddaccf0b86db59ab9ce3d21d834240ef5ce0159fa2a3f6fd30e3f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":7,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6fa42954b67ddaccf0b86db59ab9ce3d21d834240ef5ce0159fa2a3f6fd30e3f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cc3e20d7f4a0f77adfcfed1d6d213763c74a8408d8c7c36ac98fb51177eab906$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":8,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cc3e20d7f4a0f77adfcfed1d6d213763c74a8408d8c7c36ac98fb51177eab906$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$15a2b71c5a1f242f0ea76a1403c11de97dee7ca6e796a159b34e6fe13bb06dde$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":9,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$15a2b71c5a1f242f0ea76a1403c11de97dee7ca6e796a159b34e6fe13bb06dde$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$093dc52092abc2dbbf41ad7b1239fc88988826addc417f98c2653345e26bd2fc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":10,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$093dc52092abc2dbbf41ad7b1239fc88988826addc417f98c2653345e26bd2fc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f31fcd594f13df549866d4d939a5c4944b2e0dd33d067fe882fa507e6cd7eb82$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":11,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f31fcd594f13df549866d4d939a5c4944b2e0dd33d067fe882fa507e6cd7eb82$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4b5607ec7e0ef1309477f3d7ef73593f270f437988e1fa617c0acdc5e2ee6c1a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":12,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4b5607ec7e0ef1309477f3d7ef73593f270f437988e1fa617c0acdc5e2ee6c1a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5be9e4bd86c50940222e161263a0e8b0e2d4d0a58e9895a045562382f10fe138$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":13,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5be9e4bd86c50940222e161263a0e8b0e2d4d0a58e9895a045562382f10fe138$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a763583a99cafe82a874263281d247936847144a54c1e6dcffdea807f7311681$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":14,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a763583a99cafe82a874263281d247936847144a54c1e6dcffdea807f7311681$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3393aae66e1a6816f8cd4ea7b3be8cd1962c4276303b5db5c9c9e0a01f09b287$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":15,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3393aae66e1a6816f8cd4ea7b3be8cd1962c4276303b5db5c9c9e0a01f09b287$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b6332f40b6fe26393d8bdb6be440b8ba80ef0c641e7c9d8202c59415cbd189ba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":16,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b6332f40b6fe26393d8bdb6be440b8ba80ef0c641e7c9d8202c59415cbd189ba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$445f196c392d1e0c16e20510d05676fcc83898f3cfb79ec249f1131648e8d03b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":17,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$445f196c392d1e0c16e20510d05676fcc83898f3cfb79ec249f1131648e8d03b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10cb81e105e0f36ba4ad09f7b76402664f8408716ea82aafcb1fa1de5c4d3952$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":18,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10cb81e105e0f36ba4ad09f7b76402664f8408716ea82aafcb1fa1de5c4d3952$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$74ed97fb986712472bfc3aa9e2c0b26b8a6b813720c605b06e2643093e702f08$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":19,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$74ed97fb986712472bfc3aa9e2c0b26b8a6b813720c605b06e2643093e702f08$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$18d6f8d7e3b8206a1db7a11a335c6a8c24c36c17d8b42149b37f688d9330a31b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":20,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$18d6f8d7e3b8206a1db7a11a335c6a8c24c36c17d8b42149b37f688d9330a31b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$430683f7e6354b19106b8e977ebc11cf8b09e3ddcf17ee7486a9826a69e6200f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":21,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$430683f7e6354b19106b8e977ebc11cf8b09e3ddcf17ee7486a9826a69e6200f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$266f42c33e0bcccb23e7f181be8529cb5b943b4382ae316bd6e7d918459ed145$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":22,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$266f42c33e0bcccb23e7f181be8529cb5b943b4382ae316bd6e7d918459ed145$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d7cd40410c6d7f828e2500fdd312c2d0f6b14ff3be832b039a9938d639ba9a5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":23,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d7cd40410c6d7f828e2500fdd312c2d0f6b14ff3be832b039a9938d639ba9a5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$445b209cb1d611f6c69b6ab42884b4b6ce5e2049bde92c1874069ff6ce0d237f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":24,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$445b209cb1d611f6c69b6ab42884b4b6ce5e2049bde92c1874069ff6ce0d237f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2adf34d2c140a6213a6dcf03bbfccb4cb40c26f82dfd56a71188721619a2d928$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":25,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2adf34d2c140a6213a6dcf03bbfccb4cb40c26f82dfd56a71188721619a2d928$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fc91dd98e5b99dc7d073f4d215f86fcd938270f7bbeca7c7cdfd7fb6b4786ea0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":26,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fc91dd98e5b99dc7d073f4d215f86fcd938270f7bbeca7c7cdfd7fb6b4786ea0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e20326aec212e91608de027335891dac3c75737e400cd1f5550191525ee9b47b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":27,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e20326aec212e91608de027335891dac3c75737e400cd1f5550191525ee9b47b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2c0b6f74d64f46f207068095f8c67a37a4d6aa20323b46c80b0166a5ed76101d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":28,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2c0b6f74d64f46f207068095f8c67a37a4d6aa20323b46c80b0166a5ed76101d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$96af2bc8e78313babd4388f66866a534316e414ac61d05ae34bc8e044e2e9974$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":29,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$96af2bc8e78313babd4388f66866a534316e414ac61d05ae34bc8e044e2e9974$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d5d415cda11be303e450c07e1a13e8c03d7a73348e38e6838f4a28c8ba493ca6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":30,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d5d415cda11be303e450c07e1a13e8c03d7a73348e38e6838f4a28c8ba493ca6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ba0172d4a69771ec873d70137e7f69d5f2aae5586485b9ba6c42ee265f4e4a2c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":31,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ba0172d4a69771ec873d70137e7f69d5f2aae5586485b9ba6c42ee265f4e4a2c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9eda4c2dcf20fb20f32b4f7d49c0f1ba49e2f299d5f08a3c0e886e5a5ea51b91$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":32,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9eda4c2dcf20fb20f32b4f7d49c0f1ba49e2f299d5f08a3c0e886e5a5ea51b91$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$374d9ef04606ea0a10af0b6525c45cb1b54fcac221529bf39198acf6b8997e81$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":33,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$374d9ef04606ea0a10af0b6525c45cb1b54fcac221529bf39198acf6b8997e81$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$23df4efcd0824c8f341003ca975fc504ca7619c385b6f76b8059e580054034d8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":34,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$23df4efcd0824c8f341003ca975fc504ca7619c385b6f76b8059e580054034d8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c96f34db5b5efd57d9982c566f47c38377e36176e5af0b67b221f43f613b1da$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":35,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c96f34db5b5efd57d9982c566f47c38377e36176e5af0b67b221f43f613b1da$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99499f337d4f4e57832e4030cde8591a874209eb5fb7ee2bd678c760d30b94ef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":36,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99499f337d4f4e57832e4030cde8591a874209eb5fb7ee2bd678c760d30b94ef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dab384c1fa28f71801e9bda2b25628c2a9b656ab0bbb4ca9b12cff60a9ba35cb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":37,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dab384c1fa28f71801e9bda2b25628c2a9b656ab0bbb4ca9b12cff60a9ba35cb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99b1ec6da56e70b2ca3c23744b962136483a0190d856edd71ecddcc8b16f9fb1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":38,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99b1ec6da56e70b2ca3c23744b962136483a0190d856edd71ecddcc8b16f9fb1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$59e50f1181531d96f18d2a556f8fca8535f22907c609973c65b527c2b012441c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":39,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$59e50f1181531d96f18d2a556f8fca8535f22907c609973c65b527c2b012441c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8fb3cf91d1853756c6db6c9ef3bd58208903f58c05407a7caa02bd4905c539d7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":40,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8fb3cf91d1853756c6db6c9ef3bd58208903f58c05407a7caa02bd4905c539d7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99d8b7ccc065a2c371ff60fb22c71763d523dc5b454b23a34b41b0d912e635e4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":41,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99d8b7ccc065a2c371ff60fb22c71763d523dc5b454b23a34b41b0d912e635e4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca0d2fcd22d62e1a89ca922f253e7f027a729a8a342a64f627b7f77b4fc3d68f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 新竹區聯合模擬考英文$r$, $r${"paperNumber":42,"source":"mock-112-e3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca0d2fcd22d62e1a89ca922f253e7f027a729a8a342a64f627b7f77b4fc3d68f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fcbc58b-350b-5e4d-90ce-7b32a0669d07$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:b2c3dd79-15af-5707-b629-f351cd4f1357","source":"mock-112-e3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d2fe29963a372d22e081cc6d271801f670821122ce33184975ddd1925684fe2$r$
ON CONFLICT DO NOTHING;

