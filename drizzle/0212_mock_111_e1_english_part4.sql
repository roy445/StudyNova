-- 0212 mock 111_e1 part 4/4 — run in numeric order; statement-safe split; re-run safe.


-- Q50 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 全國模擬考第一次英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
法國禁止多種水果及蔬菜以塑膠包裝，希望能終結過度包裝的問題。$r$, $r$[]$r$::jsonb, $r$["France bans many kinds of fruits and vegetables from having any plastic wrapping, hoping to put an end to the problem of overpackaging."]$r$::jsonb, $r$France bans many kinds of fruits and vegetables from having any plastic wrapping, hoping to put an end to the problem of overpackaging.$r$, $r${"paperNumber":50,"paper":"111 全國模擬考第一次英文","source":"mock-111-e1","group":"中譯英","section":"中譯英","referenceAnswer":"France bans many kinds of fruits and vegetables from having any plastic wrapping, hoping to put an end to the problem of overpackaging.","maxPoints":4,"alternates":["France forbids many kinds of fruits and vegetables from having any plastic wrapping, hoping to end the problem of overpackaging.","France bans plastic wrapping used on many kinds of fruits and vegetables, hoping to put an end to the problem of overpackaging.","France forbids plastic wrapping used on many kinds of fruits and vegetables, hoping to end the problem of overpackaging."]}$r$::jsonb, $r$b06108c5dbbd1091d6e67521feb949ae087a59c3c6060bfe16d66e9566a9c1a6$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b06108c5dbbd1091d6e67521feb949ae087a59c3c6060bfe16d66e9566a9c1a6$r$);

-- Q51 (中譯英)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 全國模擬考第一次英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$中譯英$r$, $r$$r$, $r$uploaded_exam_paper$r$, 180, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$將以下中文句子譯成正確、通順、達意的英文：
一項民意調查也指出，將近六成的英國人對於超市無法提供更多可重複使用或無包裝的產品感到失望與沮喪。$r$, $r$[]$r$::jsonb, $r$["A poll also indicates that nearly 60 percent of the British people are disappointed and frustrated that supermarkets fail to provide more reusable or packaging-free products."]$r$::jsonb, $r$A poll also indicates that nearly 60 percent of the British people are disappointed and frustrated that supermarkets fail to provide more reusable or packaging-free products.$r$, $r${"paperNumber":51,"paper":"111 全國模擬考第一次英文","source":"mock-111-e1","group":"中譯英","section":"中譯英","referenceAnswer":"A poll also indicates that nearly 60 percent of the British people are disappointed and frustrated that supermarkets fail to provide more reusable or packaging-free products.","maxPoints":4,"alternates":["A poll also indicates that nearly 60 percent of the British people are disappointed and depressed that supermarkets are unable to offer more reusable or packaging-free products.","A poll also indicates that nearly 60 percent of the British people are disappointed and frustrated that supermarkets are unable to provide more reusable or packaging-free products."]}$r$::jsonb, $r$c40818b9879402e17c8b639429ba0d18a192c2fe4bb493c43c6c9e9c90fb28b9$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c40818b9879402e17c8b639429ba0d18a192c2fe4bb493c43c6c9e9c90fb28b9$r$);

-- Q52 (英文作文)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$111 全國模擬考第一次英文$r$, $r$英文$r$, $r$模擬考英文$r$, $r$英文作文$r$, $r$$r$, $r$uploaded_exam_paper$r$, 600, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$essay$r$, $r$依提示寫一篇英文作文，文長至少 120 個單詞（words）。

提示：食物損耗（food loss）問題是目前世界各國都亟待解決的議題。食物浪費泛指從生產、食品加工、零售到消費端的食物耗損及浪費。下圖所呈現的是不同地區造成食物耗損的來源組成及比例。請以食物損耗問題為主題寫一篇英文作文，文分兩段。第一段描述下圖所呈現的現象，第二段請提出你認為政府單位以及你自身能減少食物耗損或剩食的可行方式。$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$作文不計分，請對照評分原則自評。$r$, $r${"paperNumber":52,"paper":"111 全國模擬考第一次英文","source":"mock-111-e1","group":"英文作文","section":"英文作文","maxPoints":20,"rubric":"本大題總分 20 分，採整體式評分，分為五等級：特優（19～20 分）、優（15～18 分）、可（10～14 分）、差（5～9 分）、劣（0～4 分），閱卷委員於閱讀完考生試卷後，初步決定一個分數，再以各分項評分標準檢閱是否符合此分數。另外，字數明顯不足，扣 1 分。未分段，扣 1 分；寫多段，不扣分。分項指標：內容（優：主題（句）清楚切題，並有具體、完整的相關細節支持，5～4 分；可：主題不夠清楚或突顯，部分相關敘述發展不全，3 分；差：主題不明，大部分相關敘述發展不全或與主題無關，2～1 分；劣：文不對題或沒寫，其他各項均以零分計算，0 分）、組織（優：重點分明，有開頭、發展、結尾，前後連貫，轉承語使用得當，5～4 分；可：重點安排不妥，前後發展比例與轉承語使用欠妥，3 分；差：重點不明、前後不連貫，2～1 分；劣：全文毫無組織或未按提示寫作，0 分）、文法、句構（優：全文幾無文法、格式、標點錯誤，文句結構富變化，5～4 分；可：文法、格式、標點錯誤少，且未影響文意之表達，3 分；差：文法、格式、標點錯誤多，且明顯影響文意之表達，2～1 分；劣：全文文法錯誤嚴重，導致文意不明，0 分）、字彙、拼字（優：用字精確、得宜，且幾無拼字、大小寫錯誤，5～4 分；可：字詞單調、重複，用字偶有不當，少許拼字、大小寫錯誤，但不影響文意之表達，3 分；差：用字、拼字、大小寫錯誤多，明顯影響文意之表達，2～1 分；劣：只寫出或抄襲與題意有關的零碎字詞，0 分）。","imagePrompt":"不同地區（North America, Oceania／Europe／South and Southeast Asia／Sub-Saharan Africa）造成食物耗損的來源組成及比例堆疊長條圖：Consumption、Retail and Market、Processing、Handling and Storage、Production（圖片見題目附圖）","images":[{"src":"/mock-111-e1-essay.jpg","alt":"不同地區食物耗損來源組成及比例圖"}]}$r$::jsonb, $r$34c3806fe44ebfc816de7ddfa61eed493cabed801a92428017f25e80216d75ea$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$34c3806fe44ebfc816de7ddfa61eed493cabed801a92428017f25e80216d75ea$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4fed1c22472c3f60c31de9f86e16964814ac030126238ebe825ce08e6ffa333c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":1,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4fed1c22472c3f60c31de9f86e16964814ac030126238ebe825ce08e6ffa333c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a1491c1adc596a870f4665e03370930b1d5637c55c35136ce67d1f1f09c3e86f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":2,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a1491c1adc596a870f4665e03370930b1d5637c55c35136ce67d1f1f09c3e86f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9ae4f6bc0ab7f1a380e93be23080af29430e0adabfc85810940b83907d8cb326$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":3,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9ae4f6bc0ab7f1a380e93be23080af29430e0adabfc85810940b83907d8cb326$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8599c2bcefb492ea718946c3acfa987e863d545afb81d58627cee64f55a4db9e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":4,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8599c2bcefb492ea718946c3acfa987e863d545afb81d58627cee64f55a4db9e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2c3b88b34af094185f029a16bd6c7d128a168768def6a7cb1430e4a602c2b70e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":5,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2c3b88b34af094185f029a16bd6c7d128a168768def6a7cb1430e4a602c2b70e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a50a13de8db9c2c7ba2455092099bae777f568588c90dd88efb12df35fa0ab96$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":6,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a50a13de8db9c2c7ba2455092099bae777f568588c90dd88efb12df35fa0ab96$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1545f60302bb0c2ee5ac4038c0586bd497573c4a39489861e41f2693e07233eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":7,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1545f60302bb0c2ee5ac4038c0586bd497573c4a39489861e41f2693e07233eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b46f8ef4dae953900c0ffac228a2aea47db5b6e0389325d16577e658e508cdaa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":8,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b46f8ef4dae953900c0ffac228a2aea47db5b6e0389325d16577e658e508cdaa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da4418a91e0e2a50ec74e9b4d0022fa75caef1e183ec68bca12da0bca7b2707e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":9,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da4418a91e0e2a50ec74e9b4d0022fa75caef1e183ec68bca12da0bca7b2707e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f58825b7dd9e179c338aac012e4c4db748f1affbe0f4a83948052cb42249335b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":10,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f58825b7dd9e179c338aac012e4c4db748f1affbe0f4a83948052cb42249335b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$199d9ed0edceaac97d4169b79ec41c33d2d538bea79736c6bca0f4f33c195beb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":11,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$199d9ed0edceaac97d4169b79ec41c33d2d538bea79736c6bca0f4f33c195beb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$431900fe11a7a600d5ce2406649fdb1d1adc5662cad957302bc7df2ed8fab866$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":12,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$431900fe11a7a600d5ce2406649fdb1d1adc5662cad957302bc7df2ed8fab866$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$55ba468f7e5d2d98f7c56321e04106befd24bebfdd086e6c6e054bd2e4bf53a2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":13,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$55ba468f7e5d2d98f7c56321e04106befd24bebfdd086e6c6e054bd2e4bf53a2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99dd24865f9fb4abb99323ede0022f30315c99f3d2a31e578cb1adad8c8b637c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":14,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99dd24865f9fb4abb99323ede0022f30315c99f3d2a31e578cb1adad8c8b637c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dc6ce32593070d26c5a7a7da50dc59e449a10e975a600ac2dc8f1e42e131b989$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":15,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dc6ce32593070d26c5a7a7da50dc59e449a10e975a600ac2dc8f1e42e131b989$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a7efa4a2244c89b3353e2a0d61b644314d53c3345fc9aa6a489a16a40d722209$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":16,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a7efa4a2244c89b3353e2a0d61b644314d53c3345fc9aa6a489a16a40d722209$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d43327d3dee2fe33a97d8a165088486c75ddd78dec06905d9e562c08ee9c4bfa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":17,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d43327d3dee2fe33a97d8a165088486c75ddd78dec06905d9e562c08ee9c4bfa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5a354edb6088022aa9e331255841b60b0b9d2d7467466999c63b12455d429de1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":18,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5a354edb6088022aa9e331255841b60b0b9d2d7467466999c63b12455d429de1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d9af43dcd05ede937e52d8f8d614ee51be2d268a6c5f12ac1b3143af2d34314f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":19,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d9af43dcd05ede937e52d8f8d614ee51be2d268a6c5f12ac1b3143af2d34314f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b9f9a646e3bfe6bb67ea64099b8ca59195f20bae734b525b82ca4f142bd964b4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":20,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b9f9a646e3bfe6bb67ea64099b8ca59195f20bae734b525b82ca4f142bd964b4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4278837c444259823320b183967cfbee3e2cef6af4a763ab9c172b674fe7a64b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":21,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4278837c444259823320b183967cfbee3e2cef6af4a763ab9c172b674fe7a64b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a6ba71eec8156239b69f10f118efa070dcb2a8c1fc7b23e168b6fbd994869bc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":22,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a6ba71eec8156239b69f10f118efa070dcb2a8c1fc7b23e168b6fbd994869bc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f130324e89ed6a9bf5789e8bd9406dff5c03d82c2bfe190ba953f437df35eb23$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":23,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f130324e89ed6a9bf5789e8bd9406dff5c03d82c2bfe190ba953f437df35eb23$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$694aed86c90cd1c9f8a11fa62284fbae98c94d821726cf05b067ed0679b61353$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":24,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$694aed86c90cd1c9f8a11fa62284fbae98c94d821726cf05b067ed0679b61353$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de905f5afe73736cd91a1cc6fcd37b3e3e90f1f62c8bbed4057895de89567f86$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":25,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de905f5afe73736cd91a1cc6fcd37b3e3e90f1f62c8bbed4057895de89567f86$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$478ee8ad95d99d6a083283e583c577a4f6659d8b82049ac0cd1b2fefa48ecc5c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":26,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$478ee8ad95d99d6a083283e583c577a4f6659d8b82049ac0cd1b2fefa48ecc5c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9d2c02bc17ae822c0d5786b1a3be9cb094cfdb30b868255f2fd1c1cce8c3af07$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":27,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9d2c02bc17ae822c0d5786b1a3be9cb094cfdb30b868255f2fd1c1cce8c3af07$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8240dbf48dd8c0d04f49b076eec5af8e17849d7e40c5076a7f4aa3d9e3c8f30b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":28,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8240dbf48dd8c0d04f49b076eec5af8e17849d7e40c5076a7f4aa3d9e3c8f30b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4858f662af2098c3089bc05c9051e8281362c760c7fa990cc50028e2948ce7ef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":29,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4858f662af2098c3089bc05c9051e8281362c760c7fa990cc50028e2948ce7ef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$031d7910dcb14c640fc6355373c67a54a8ce2ee310e6ef659d19bddd1baa9620$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":30,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$031d7910dcb14c640fc6355373c67a54a8ce2ee310e6ef659d19bddd1baa9620$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dd27c733a257b26ab3dbafde220ea35468155c2b12688f2811e3a891e45e3e64$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":31,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dd27c733a257b26ab3dbafde220ea35468155c2b12688f2811e3a891e45e3e64$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$58f1a135c9f1e61297ff4e3eb2954a986304e1e8bb880f704a35f5a9d5c41550$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":32,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$58f1a135c9f1e61297ff4e3eb2954a986304e1e8bb880f704a35f5a9d5c41550$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fc8c1e454e0b57b7008e3e88d26334c5975e86f4364c3208fc73e84a98bc0225$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":33,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fc8c1e454e0b57b7008e3e88d26334c5975e86f4364c3208fc73e84a98bc0225$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b6e8cc954c14a02454c920af7d991c80de4086c2dd57c805f32ddb1d724841d8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":34,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b6e8cc954c14a02454c920af7d991c80de4086c2dd57c805f32ddb1d724841d8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f13a479d401109d4663d85f2c08590bf13d5110c67f1d3b54d76d8a7aab3903f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":35,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f13a479d401109d4663d85f2c08590bf13d5110c67f1d3b54d76d8a7aab3903f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$801b8aadcfca1f22bae5a2c8b61b462f717370520d5cf38cb54b9a4d0a18f427$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":36,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$801b8aadcfca1f22bae5a2c8b61b462f717370520d5cf38cb54b9a4d0a18f427$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$afd8fe3eabd682f56d99bca27cf844a0494265dfce24a90a5eb0ca92391ef82d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":37,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$afd8fe3eabd682f56d99bca27cf844a0494265dfce24a90a5eb0ca92391ef82d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$14436017dcda15f30ba4b69bc2b867a35537eda5da9e88fbc069c30f0f3d36c7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":38,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$14436017dcda15f30ba4b69bc2b867a35537eda5da9e88fbc069c30f0f3d36c7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b0c2fc08908d7e38392abcea38289acc84eb48a7d5a6b5bdd8cab2e3f92fd12d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":39,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b0c2fc08908d7e38392abcea38289acc84eb48a7d5a6b5bdd8cab2e3f92fd12d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1bdb6ab73abbbb0a30bcfe09e258c04d8dd850a49d74b0c858cd879a5bee496e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":40,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1bdb6ab73abbbb0a30bcfe09e258c04d8dd850a49d74b0c858cd879a5bee496e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$220f26188ffb7595e1f749f7d0dcef94b6e6b3d145488fdcdf9fd35680fd9b80$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":41,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$220f26188ffb7595e1f749f7d0dcef94b6e6b3d145488fdcdf9fd35680fd9b80$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8962a0c58962ce3363719a21034f3ad48b059cbc61a8ca1369751834bbd2184$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":42,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8962a0c58962ce3363719a21034f3ad48b059cbc61a8ca1369751834bbd2184$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f4acd1af922567786172f2d36ce68806cfda5ed6cf2273fb98c2b73b975f078c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":43,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f4acd1af922567786172f2d36ce68806cfda5ed6cf2273fb98c2b73b975f078c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ed67bb0321dcee2d78997efa1052233bc62ee4f1dcd5aeaa31685f2bdca721ac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":44,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ed67bb0321dcee2d78997efa1052233bc62ee4f1dcd5aeaa31685f2bdca721ac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d0bdb29ff57bc30329a82f11f3ed03940179b3ccbd1d78b06887bd0fdc302f75$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":45,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d0bdb29ff57bc30329a82f11f3ed03940179b3ccbd1d78b06887bd0fdc302f75$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dab98211d0cfa71630bd25de078cc2b6f7089f2d5caba54b7cf67946c72d0508$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":46,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dab98211d0cfa71630bd25de078cc2b6f7089f2d5caba54b7cf67946c72d0508$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f7ae38ed9607ceb21591d0bc6d0a1ed6ed73d3dba4292eb83f66807d8f18f083$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":47,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f7ae38ed9607ceb21591d0bc6d0a1ed6ed73d3dba4292eb83f66807d8f18f083$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e6e62b99d1af1cb22ae78f5cd66285dcf7ad9cf76c8671a9df40947f45f5d274$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":47,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e6e62b99d1af1cb22ae78f5cd66285dcf7ad9cf76c8671a9df40947f45f5d274$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$96bfd799a92d6f74856328cc832ff98233808013aab05c7e0af4ecc56f1d3db3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":48,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$96bfd799a92d6f74856328cc832ff98233808013aab05c7e0af4ecc56f1d3db3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$97b470bb488c540d0f6c4a85854d32d8286fec8a174099b732700ea1185022af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":49,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$97b470bb488c540d0f6c4a85854d32d8286fec8a174099b732700ea1185022af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b06108c5dbbd1091d6e67521feb949ae087a59c3c6060bfe16d66e9566a9c1a6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":50,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b06108c5dbbd1091d6e67521feb949ae087a59c3c6060bfe16d66e9566a9c1a6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c40818b9879402e17c8b639429ba0d18a192c2fe4bb493c43c6c9e9c90fb28b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":51,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c40818b9879402e17c8b639429ba0d18a192c2fe4bb493c43c6c9e9c90fb28b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid, q.id, $r$included$r$, $r${"scope":"exam:279dcf00-e895-51e1-aa30-f05c54196cf7","source":"mock-111-e1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$34c3806fe44ebfc816de7ddfa61eed493cabed801a92428017f25e80216d75ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$111 全國模擬考第一次英文$r$, $r${"paperNumber":52,"source":"mock-111-e1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$34c3806fe44ebfc816de7ddfa61eed493cabed801a92428017f25e80216d75ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

-- Verification (read-only): expect 1 hub (published), 1 bank, 53 memberships.
SELECT (SELECT count(*) FROM exam_hubs WHERE id = $r$279dcf00-e895-51e1-aa30-f05c54196cf7$r$::uuid) AS hubs, (SELECT count(*) FROM question_banks WHERE scope = $r$exam:279dcf00-e895-51e1-aa30-f05c54196cf7$r$) AS banks, (SELECT count(*) FROM question_bank_memberships WHERE bank_id = $r$2db9b62b-07a5-5409-bbe4-e05513873b84$r$::uuid) AS memberships;

-- Publish (Wei approved publishing complete mocks; upload images to public/ first):
UPDATE exam_hubs SET status = 'published' WHERE id = $r$279dcf00-e895-51e1-aa30-f05c54196cf7$r$::uuid;
