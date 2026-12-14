-- StudyNova mock SQL 0223: 112-G1 part 3/4. Run in number order 0209-0231 in Neon. Re-run safe.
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

-- Q50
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

Which phrase in the last paragraph of the article means “to get rid of something that is wrong or harmful”?（簡答，2 分）

＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["stamp out"]$r$::jsonb, $r$滿分參考答案：(to) stamp out。
解析：文章最後一段中的哪個片語意思是「擺脫錯誤或有害的東西」？文章最後一段提到愈來愈多的中國年輕人抵制中國政府對勞動力的期望，進而造成生產力的損失，也限制中國在許多行業的競爭優勢。因此，習近平和中國其他領導階層如此熱衷於消除這種已經成為巨大威脅的平庸風氣。可推知 (to) stamp out 這個片語意為「擺脫錯誤或有害的東西」。評分原則：2 分答案正確，語意完整；1 分答案不完整或不完全正確，或因拼字錯誤造成語意不清者；0 分空白、答案錯誤，或與答案無關之文字。$r$, $r${"paperNumber":50,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"47-50","section":"混合題","blanks":[["stamp out","to stamp out"]]}$r$::jsonb, $r$081b2924f52c9aa26796e2d9a2687fb92c569b1e183cdf2e784ea0e84e392b0a$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$081b2924f52c9aa26796e2d9a2687fb92c569b1e183cdf2e784ea0e84e392b0a$r$);

-- Q51 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
愈來愈多青少年意識到，在社群網路上的負面訊息已經造成他們嚴重的心理負擔。$r$, $r$[]$r$::jsonb, $r$["A growing number of teenagers are aware that the negative news on social media has become a serious mental burden for them."]$r$::jsonb, $r$A growing number of teenagers are aware that the negative news on social media has become a serious mental burden for them.$r$, $r${"paperNumber":51,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"中譯英","section":"中譯英","referenceAnswer":"A growing number of teenagers are aware that the negative news on social media has become a serious mental burden for them.","maxPoints":4,"alternates":["More and more teenagers are conscious that the negative news on social media has become a severe mental burden.","An increasing number of teenagers realize that the negative news on social media has become an overwhelming mental burden for them."]}$r$::jsonb, $r$b3fbd099bec51b613b762376c560360be7b44267324321b723f6806509b9b0f8$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b3fbd099bec51b613b762376c560360be7b44267324321b723f6806509b9b0f8$r$);

-- Q52 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
然而，就算閱讀那些留言會導致憂鬱，他們就是會忍不住看那些傷人的評論。$r$, $r$[]$r$::jsonb, $r$["However, even if reading those messages would lead to depression, they cannot help but look at those hurtful remarks."]$r$::jsonb, $r$However, even if reading those messages would lead to depression, they cannot help but look at those hurtful remarks.$r$, $r${"paperNumber":52,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"中譯英","section":"中譯英","referenceAnswer":"However, even if reading those messages would lead to depression, they cannot help but look at those hurtful remarks.","maxPoints":4,"alternates":["But, even if reading those messages would cause depression, they cannot help but read those hateful remarks.","Nevertheless, even if reading those messages would give rise to depression, they cannot help but look at those abusive remarks."]}$r$::jsonb, $r$5101b8ae02b0b19decb41a74b5b161e9f11285449088c5fdc5734f03a110d7e3$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5101b8ae02b0b19decb41a74b5b161e9f11285449088c5fdc5734f03a110d7e3$r$);

-- Q53 (英文作文)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$112 臺中區第一次聯合複習考試英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少 120 個單詞（words）。

提示：近期 AI 聊天機器人程式（AI chatbot）如 ChatGPT、Google Bard...等席捲全球，不僅可以模擬人類的語言行為，也可以回答各種不同類型的問題。如今，更是有不少師生將 AI 聊天機器人運用在教學與學習上。請以此為題，寫一篇英文作文，文分兩段。第一段描述 AI 聊天機器人在學習上可能的運用，第二段說明你認為學生可不可以使用 AI 聊天機器人協助完成報告或作業？請說明你的看法與原因。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":53,"paper":"112 臺中區第一次聯合複習考試英文","source":"mock-112-g1","group":"英文作文","section":"英文作文","maxPoints":20,"rubric":"本大題總分 20 分，採整體式評分，分為五等級：特優（19～20 分）、優（15～18 分）、可（10～14 分）、差（5～9 分）、劣（0～4 分），閱卷委員於閱讀完考生試卷後，初步決定一個分數，再以各分項評分標準（詳見表一）檢閱是否符合此分數。另外，字數明顯不足，扣 1 分。未分段，扣 1 分；寫多段，不扣分。分項指標：內容（主題（句）清楚切題，並有具體、完整的相關細節支持）、組織（重點分明，有開頭、發展、結尾，前後連貫，轉承語使用得當）、文法、句構（全文幾無文法、格式、標點錯誤，文句結構富變化）、字彙、拼字（用字精確、得宜，且幾無拼字、大小寫錯誤）。文不對題或沒寫者，其他各項均以零分計算。","imagePrompt":"AI 聊天機器人（AI chatbot）在學習上的運用，以及學生可否使用 AI 聊天機器人協助完成報告或作業"}$r$::jsonb, $r$b4d58d856a46024206afbcaf60b37ab508296d6a283181cbf2d8e9f439537c92$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b4d58d856a46024206afbcaf60b37ab508296d6a283181cbf2d8e9f439537c92$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$16e5481e76cf59292897443fe276ceccbdb64f9e84667dd5469c2e248a4dfe53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":1,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$16e5481e76cf59292897443fe276ceccbdb64f9e84667dd5469c2e248a4dfe53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7af75975717307a82d3a72e3f56a6eaf73fd3acc1a4a8231084b4cc5f42993ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":2,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7af75975717307a82d3a72e3f56a6eaf73fd3acc1a4a8231084b4cc5f42993ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9440c9aee10b9f30b1590f79c28575f20961f558987bd8363dd5960c36c1140d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":3,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9440c9aee10b9f30b1590f79c28575f20961f558987bd8363dd5960c36c1140d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$00191562641e17523f2f6d715a06d0a42aee12f571cef7facfe9b709b9cdf03e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":4,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$00191562641e17523f2f6d715a06d0a42aee12f571cef7facfe9b709b9cdf03e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7df44ca26795dc1f68c226b6f7152b48d2a19788e44ac706a26bc2b1e66998f8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":5,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7df44ca26795dc1f68c226b6f7152b48d2a19788e44ac706a26bc2b1e66998f8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$020939ac2cb5f524980fb15d78521ccb83e40ec5ea078b47eac809e9ec67a511$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":6,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$020939ac2cb5f524980fb15d78521ccb83e40ec5ea078b47eac809e9ec67a511$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$25cd25c5573d2bd4819d9082ee7aa997487130ee2948254d602f8f65b223935d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":7,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$25cd25c5573d2bd4819d9082ee7aa997487130ee2948254d602f8f65b223935d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6747bc21f219055b8d4eab671c6908ce883ca125c40fa63bc4de3a16257816e6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":8,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6747bc21f219055b8d4eab671c6908ce883ca125c40fa63bc4de3a16257816e6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c8066c4b95d0746d7f1c175fefde12314c0f1fc4bafe0bb16eb2ebb9639fbdb0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":9,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c8066c4b95d0746d7f1c175fefde12314c0f1fc4bafe0bb16eb2ebb9639fbdb0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$392309ba3ad62a59a490146bfaff6b1b78c2eb318009405ac0ca405b71e85301$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":10,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$392309ba3ad62a59a490146bfaff6b1b78c2eb318009405ac0ca405b71e85301$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1397f73cfbbb3634a188bae09981f3db319b2d34ea9f487b07093e926dc3bb7e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":11,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1397f73cfbbb3634a188bae09981f3db319b2d34ea9f487b07093e926dc3bb7e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b9779b9c5c724364b8f56276c22a910c398b6f50afe500a8a215bb1a507f923e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":12,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b9779b9c5c724364b8f56276c22a910c398b6f50afe500a8a215bb1a507f923e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$babd6b6825bde5ef1fca05ccbfb2ca50824b5721963d61d74950869cb7b358fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":13,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$babd6b6825bde5ef1fca05ccbfb2ca50824b5721963d61d74950869cb7b358fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$92a9c803b973e65ecc0e537338aab6ed0f9035a8cdb19ca75ae2acb3958a622b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":14,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$92a9c803b973e65ecc0e537338aab6ed0f9035a8cdb19ca75ae2acb3958a622b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3a67a2ff908b99af0892f662f7c0c249a81a7f1247c34abfb97ad38e4fbc81cf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":15,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3a67a2ff908b99af0892f662f7c0c249a81a7f1247c34abfb97ad38e4fbc81cf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f78f3a2cb06ed1a4392d9cb88ad3065975bd1a47eef527aef740f6d7df975905$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":16,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f78f3a2cb06ed1a4392d9cb88ad3065975bd1a47eef527aef740f6d7df975905$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4fbc31ad22103e1920ea92b53572449932a80ac9dc1be5094e0a0beec66c2374$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":17,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4fbc31ad22103e1920ea92b53572449932a80ac9dc1be5094e0a0beec66c2374$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5356d993aca1ee1862065f38e9765a7971754d633f20409492d6785f85aa59d6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":18,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5356d993aca1ee1862065f38e9765a7971754d633f20409492d6785f85aa59d6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5495f2106a10d7cfc6588b497495e6b2dbeed651821f1fe8b8ef6f84cec30405$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":19,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5495f2106a10d7cfc6588b497495e6b2dbeed651821f1fe8b8ef6f84cec30405$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4a99770470ce76c9dd94afe0dd6e57edafc8b0d859a8a00bfc3e4c156e9eac74$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":20,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4a99770470ce76c9dd94afe0dd6e57edafc8b0d859a8a00bfc3e4c156e9eac74$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3ce9fc159d7b6109b986295f10b360f3c30b5c04267bd633b9779359398e6de4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":21,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3ce9fc159d7b6109b986295f10b360f3c30b5c04267bd633b9779359398e6de4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ad51bc6e963ce05937218f2973481056c2bb8f98ca4ad1cbcd1d4f14476f51bc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":22,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ad51bc6e963ce05937218f2973481056c2bb8f98ca4ad1cbcd1d4f14476f51bc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$90d980e08c7e36796d2c893c8ed0922b58341b04e663d8999d7753ee5f1d8fef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":23,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$90d980e08c7e36796d2c893c8ed0922b58341b04e663d8999d7753ee5f1d8fef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9ad1e89696df687cf6b8d14de3a66a108ed258eb44f37b3069a15a517c6eedf7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":24,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9ad1e89696df687cf6b8d14de3a66a108ed258eb44f37b3069a15a517c6eedf7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a720e5bb615984010318b7b03822f7f17e6db6f600cb2bead5e3b6a0217b33bf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":25,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a720e5bb615984010318b7b03822f7f17e6db6f600cb2bead5e3b6a0217b33bf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e644a79e6c19c615a39cbebb8987cf3d9c825125c0fb2587e86e33b10ad954d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":26,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e644a79e6c19c615a39cbebb8987cf3d9c825125c0fb2587e86e33b10ad954d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$34bdfc4a09fe1cd07e560420ece228fa41d08cf213a08e8bc7d3cb38dd4d4622$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":27,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$34bdfc4a09fe1cd07e560420ece228fa41d08cf213a08e8bc7d3cb38dd4d4622$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10c6cc1186fd5cd82ac3f6313724cddbc2dab42f2094df108551a2dbf031f415$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":28,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10c6cc1186fd5cd82ac3f6313724cddbc2dab42f2094df108551a2dbf031f415$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf4ced37709c466e2adac90b10384b3e230bf253bfd58e4c7311766ec0d5b17a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":29,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf4ced37709c466e2adac90b10384b3e230bf253bfd58e4c7311766ec0d5b17a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c855d670031a5c54fd0bfa8e80d77e3a74d1104337edd1f00d46eeb249ccd388$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":30,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c855d670031a5c54fd0bfa8e80d77e3a74d1104337edd1f00d46eeb249ccd388$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$50740e9700dc23ee60c2c587571de6e39c806c34e8cf668fab0f023e68107cdc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":31,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$50740e9700dc23ee60c2c587571de6e39c806c34e8cf668fab0f023e68107cdc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9cf8dcea911723e91a6d2c67806ad06d5628c13fe363a7debdd7b92e02835d60$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":32,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9cf8dcea911723e91a6d2c67806ad06d5628c13fe363a7debdd7b92e02835d60$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6e7fa894a87d2ef3aea10517c7434a64c7885aaca6b3a8015942183ba7126770$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":33,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6e7fa894a87d2ef3aea10517c7434a64c7885aaca6b3a8015942183ba7126770$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$231fd146a8ff25f141a72de10fc76dcf75a86f07a8a0665689625e743353a745$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":34,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$231fd146a8ff25f141a72de10fc76dcf75a86f07a8a0665689625e743353a745$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8b511db0c687642506e1536197b0ef6bb85579d05bd0797c48aaeee69bc4917c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":35,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8b511db0c687642506e1536197b0ef6bb85579d05bd0797c48aaeee69bc4917c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d41f1e031e973add8edcb9ec0c943836351f9372326122833abafbded22e15ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":36,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d41f1e031e973add8edcb9ec0c943836351f9372326122833abafbded22e15ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$37dff675a105b2f54823f7394f19d09e2e1d8f62baec94be53ba2e287ad92f98$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":37,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$37dff675a105b2f54823f7394f19d09e2e1d8f62baec94be53ba2e287ad92f98$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b701099a6bc787578793882a184238f23a37fe685843d1573abd67a326ae3ffe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":38,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b701099a6bc787578793882a184238f23a37fe685843d1573abd67a326ae3ffe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$34e48516b523cf85da8c309700e1fd00ba0a602c846596696e87776a695777b7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":39,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$34e48516b523cf85da8c309700e1fd00ba0a602c846596696e87776a695777b7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4232414f2db8f2e94acc2493ed50e535261098f64c9caeba102262a29d09daa2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":40,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4232414f2db8f2e94acc2493ed50e535261098f64c9caeba102262a29d09daa2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c1d8da43fdda462a3fa32f2b4488d8c9de6c667b50593d756b5c13a125ba9994$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":41,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c1d8da43fdda462a3fa32f2b4488d8c9de6c667b50593d756b5c13a125ba9994$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$58421bf49b5ba09e2f0a6f0610801909430f7126d62838a9890fdeb242100556$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$112 臺中區第一次聯合複習考試英文$r$, $r${"paperNumber":42,"source":"mock-112-g1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$58421bf49b5ba09e2f0a6f0610801909430f7126d62838a9890fdeb242100556$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$887ad321-5371-5be0-9a7b-34f57cad0728$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:9311d0fa-b580-5851-ac31-ad62f9dbb075","source":"mock-112-g1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c2dbacaad94c902e83efcece2085aa8a64fe0bff75c17434846a2d420e4bdfec$r$
ON CONFLICT DO NOTHING;

