-- 明倫高中 111-2 期末考 英文（高一，111 學年度第 2 學期，期末考／三段）：
-- 50 single-choice + 36 fill questions, target_score 100.
-- Source: Wei's own paper (臺北市立明倫高級中學 111學年度 第2學期
-- 期末考 高一英文科試題卷[A]，考試範圍：龍騰版第二冊 L7-L9+Review3；LIVE
-- 5/5~6/16；英文字彙中級 III-10~III-13，【試題共 5 頁】，共 8 頁 PDF：試題
-- 5 頁 + 參考答案 1 頁 + 空白 2 頁）。題目、選項與題組文章逐字轉錄自試卷原文，
-- 未改寫、未改述、未生成任何題目；答案取自本卷自己的參考答案（PDF p.7）。
-- 解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高一 下學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」).
-- The ChatGPT passage (Q40-42) is the paper's most prominent topic and gives
-- the SQL slug (chatgpt). School/year/scope live only in this header comment
-- and in question metadata (provenance), never in the title.
--
-- GRADE: 1 (高一， header 高一英文科試題卷）. Grade IS in the SQL:
-- formal_scope.grade = 1 and question_banks.grade = "1".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in this SQL:
-- formal_scope.semester = 2 (jsonb, no migration needed; /exam-hubs/available
-- already returns formalScope). Recorded also in the transcription JSONs
-- ("semester": "下學期") and transcription.md. NOT in question_banks (that
-- would need an endpoint change).
-- 段：期末考 = 三段.
--
-- SCORE: target 100. The paper's section weights assign 2 points per question
-- in sections IV and V (IV Discourse Structure 12% / 6 questions, V Reading
-- Comprehension 8% / 4 questions), and the key page labels Q68 explicitly as
-- 混合題-選擇 2%, so Q58-68 are 2 pts each. Q69 is 2 pts (1 pt per blank, key
-- page: 混合題一手寫 2% 每格 1 分） and Q85-86 are 2 pts each (1 pt per blank,
-- key page: 引導式翻譯 4% 每格 1 分）. Everything else is 1 pt. Check: I 10 +
-- II 29 + III 18 + IV 12 + V 8 + Q68 2 + Q69 2 + spelling 15 + guided 4 = 100,
-- exactly the paper's total. This paper has NO translation question, so all 100
-- points are auto-scored. Time limit: 86 x 60 = 5160 seconds.
--
-- IMAGES: the [B] headphones passage has a waveform figure (Amplitude /
-- Wavelength labels), and Q67's options are four wave diagrams. Crops live in
-- this paper's work dir; Wei uploads them to public/:
--   english-1112-final-q66-waveform.png (attached to Q66 metadata.images),
--   english-1112-final-q67-a.png ... -d.png (attached to Q67 metadata.images).
-- Q67's options are text descriptions of the four diagrams. Until the files are
-- uploaded, the img tags render nothing (no broken layout).
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 85 for Q86). now() is
-- constant inside one transaction,
-- so without the offset all 86 rows would tie and ORDER BY created_at (the
-- /exam-hubs/:id/questions endpoint) could return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role = 'owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   Q1-10 Vocabulary: 10 single; Q11-39 Cloze Test: 29 single
--   (11-19 eponyms 9, 20-29 TED 10, 30-39 ban-doh wedding banquet 10);
--   Q40-57 Passage Completion 文意選填： 18 — INCLUDED as type "fill", 1 blank
--   each, 1 pt each, with metadata.wordBank (the group's printed option list:
--   40-42 ChatGPT 4, 43-45 probiotics 4, 46-49 astronauts 5, 50-53 circadian
--   clock 5, 54-57 Yingge ceramics 5); Q58-63 Discourse Structure: 6 single
--   (58-60 Japan, 61-63 Festa Junina) at 2 pts each — the sentence options are
--   stored as the question's options; Q64-68 Reading Comprehension: 4 single
--   (64-65 Pyramus/Thisbe, 66-67 noise-canceling headphones, 68 colored noise)
--   at 2 pts each + Q69 table-copying fill (2 blanks, 2 pts, 1 pt per blank);
--   Q70-84 Vocabulary (spelling): 15 — INCLUDED as type "fill", 1 blank each,
--   1 pt each, letter hints in metadata.blanks[0].hint; Q85-86 Guided
--   Translation 引導式翻譯： 2 — INCLUDED as type "fill", 2 blanks each, 2 pts
--   each (1 pt per blank).
-- TOTAL in this SQL: 86 questions (50 single + 36 fill + 0 translation),
-- 1 hub, 1 bank. TOTAL paper questions: 86 (all in SQL now; nothing held).
--
-- ANSWER-KEY COVERAGE: all 86 key entries read from the paper's own key
-- (PDF p.7 參考答案 [A], rotated -90 deg, re-read upright); none guessed.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every blank-filling answer code
-- exists in its group option bank; every spelling hint matches its answer;
-- Q69/Q85/Q86 blank answers match answers.json. Six key letters contradict
-- semantic intuition and were taken from the key verbatim (the key is
-- authoritative): Q25 C (feeling inspired, not "and entertaining"), Q26 D
-- (with, not "to"), Q33 A (Set up, not "Setting up"), Q37 C (originated,
-- not "was originated"), Q51 E (impact, not "limit"), Q52 B (linked, not
-- "urge"). Q85-1 accepts the key's parenthesised "(that)" as optional
-- ("is reported that" / "is reported"); Q85-2 and Q86-2 each accept two
-- key-listed alternatives (OR). The separate answer-key file
-- (1112________-.pdf) is a DIFFERENT paper — the complete 111-2 G2 (二年級）
-- midterm, NOT a key for this paper — so it was NOT used as a source here
-- (its p.1 answer sheet is copied into this work dir's pages/ for the record).
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q18's stem prints the same number
-- twice: "had become __18__ popular for the company __18__ stop the spread".
-- (2) Q68 option (B) prints "Only white noise is has been proven to increase
-- the quality of sleep." (key B; the passage's 2021 study supports white noise
-- for sleep quality, while brown noise's claim is unproven). (3) Q69's stem is
-- the printed table (Examples row first, then Features row), so its blanks are
-- stored in stem order [69-2 "heavy rainfall", 69-1 "louder lower
-- frequencies"] (the numbers are reversed relative to the key's 69(1)/69(2)
-- order). (4) The "Word Bank" gloss after the headphones passage
-- (particle/ambient/trough/subtract with Chinese glosses) is a vocabulary gloss,
-- NOT a fill-in word bank, so it is kept in the passage text and NOT stored as
-- metadata.wordBank. (5) "sushi terrorism" (Japan passage) and "well-noted
-- platform of TED" are printed verbatim, kept as-is. (6) Q67's four wave
-- diagrams were cropped from p-4; the diagram for option (A) is the out-of-phase
-- pair (peaks aligned with troughs) — the key says A. (7) PDF pp.6 and p.8
-- are blank scan pages.
--
-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$高一 下學期 第三次段考 專屬題庫$r$, $r$明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2$r$, $r$exam$r$, $r${"examHubId": "015c0f69-dd8c-4776-801a-7b9cd8b49bf2"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2$r$);

-- Exam hub (published, any school, grade 1, 期末考）
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$015c0f69-dd8c-4776-801a-7b9cd8b49bf2$r$::uuid, $r$高一 下學期 第三次段考$r$, $r$senior$r$, $r$$r$, 1, $r$期末考$r$, 100, NULL, NULL, $r$published$r$, $r$高一 下學期 第三次段考：86 題（50 題單選題＋36 題填充題），自動計分滿分 100 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "期末考", "semester": 2, "chapters": ["龍騰版第二冊 L7-L9+Review3", "LIVE 5/5~6/16", "英文字彙中級 III-10~III-13"], "units": [], "vocabularyRange": ["III-10~III-13"], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 5160}$r$::jsonb, $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$015c0f69-dd8c-4776-801a-7b9cd8b49bf2$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Though Stan is not a Japanese ______ speaker, he speaks Japanese quite well.$r$, $r$["native", "reliable", "casual", "democratic"]$r$::jsonb, $r$["native"]$r$::jsonb, $r$正確答案：(A)native。$r$, $r${"paperNumber": 1, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$5c95edbfcfa46fe37e632d63b508309ea7f7b61e2a399916e86dd06e705c2508$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5c95edbfcfa46fe37e632d63b508309ea7f7b61e2a399916e86dd06e705c2508$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$As the hunter made some sounds, the deer sensed him and ______ into the forest in a second.$r$, $r$["wept", "fainted", "vanished", "exploded"]$r$::jsonb, $r$["vanished"]$r$::jsonb, $r$正確答案：(C)vanished。$r$, $r${"paperNumber": 2, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$3ce6f62f77a4b324c0045eb1f0bb38170782006f21c9117b65c542e9edb66bf5$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3ce6f62f77a4b324c0045eb1f0bb38170782006f21c9117b65c542e9edb66bf5$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The cookies are perfectly baked. They are ______ on the outside but soft in the middle.$r$, $r$["eager", "crispy", "bare", "opposite"]$r$::jsonb, $r$["crispy"]$r$::jsonb, $r$正確答案：(B)crispy。$r$, $r${"paperNumber": 3, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$63d38407389625b7a45a94f688eef5c6df32bd1e625568b7d192210e78f68b08$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$63d38407389625b7a45a94f688eef5c6df32bd1e625568b7d192210e78f68b08$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Due to the sudden heavy rain, the basketball games have been ______ until next Monday.$r$, $r$["interrupted", "separated", "investigated", "postponed"]$r$::jsonb, $r$["postponed"]$r$::jsonb, $r$正確答案：(D)postponed。$r$, $r${"paperNumber": 4, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$0f11ee65cc5232291e78d26bd58a9e4ddd1d657c3fe583eb8d81df92a501bd0a$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0f11ee65cc5232291e78d26bd58a9e4ddd1d657c3fe583eb8d81df92a501bd0a$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The police ______ the man who was seen wandering around the house before it was on fire.$r$, $r$["charmed", "traced", "squeezed", "represented"]$r$::jsonb, $r$["traced"]$r$::jsonb, $r$正確答案：(B)traced。$r$, $r${"paperNumber": 5, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$32ff766a65ab21be14881a74f101a3bb513a4ad1692a07a8a0a968fd1e36844d$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$32ff766a65ab21be14881a74f101a3bb513a4ad1692a07a8a0a968fd1e36844d$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A large percentage of the land in Hualien is used for ______, so there are very few factories.$r$, $r$["agriculture", "poverty", "process", "announcement"]$r$::jsonb, $r$["agriculture"]$r$::jsonb, $r$正確答案：(A)agriculture。$r$, $r${"paperNumber": 6, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$152d0fcc2f45c260d7919d63e2e06fde160b82facba41647fe446679a3364d43$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$152d0fcc2f45c260d7919d63e2e06fde160b82facba41647fe446679a3364d43$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$For those who are sensitive to sounds, ______ are essential when they need to sleep on an overnight flight.$r$, $r$["continents", "budgets", "cigarettes", "earplugs"]$r$::jsonb, $r$["earplugs"]$r$::jsonb, $r$正確答案：(D)earplugs。$r$, $r${"paperNumber": 7, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$878a8d82cb5f2ee6fc2a36fac111ece08f9b8f3ba645d67c3dcbb126e045e750$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$878a8d82cb5f2ee6fc2a36fac111ece08f9b8f3ba645d67c3dcbb126e045e750$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Lucy looked quite nervous when explaining why she was late; no wonder Kevin strongly ______ that she was lying to him.$r$, $r$["bragged", "pretended", "suspected", "requested"]$r$::jsonb, $r$["suspected"]$r$::jsonb, $r$正確答案：(C)suspected。$r$, $r${"paperNumber": 8, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$e841d81eb80aec53073e5662e33048f7099c7c982c3bc77bb2cf2d6205e1ad8b$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e841d81eb80aec53073e5662e33048f7099c7c982c3bc77bb2cf2d6205e1ad8b$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Susan tends to be ______ when she joins a new group, but she will open up her mind soon.$r$, $r$["vivid", "reserved", "precious", "swollen"]$r$::jsonb, $r$["reserved"]$r$::jsonb, $r$正確答案：(B)reserved。$r$, $r${"paperNumber": 9, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$ae1f5e653e1c0c77c2101e707c62650f07b761b05a563e789c53e83865860004$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ae1f5e653e1c0c77c2101e707c62650f07b761b05a563e789c53e83865860004$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$While the presidents of the two countries refuse to communicate on the surface, the ______ play an important role as a go-between to pass on messages.$r$, $r$["roosters", "portraits", "leathers", "ambassadors"]$r$::jsonb, $r$["ambassadors"]$r$::jsonb, $r$正確答案：(D)ambassadors。$r$, $r${"paperNumber": 10, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final"}$r$::jsonb, $r$b907aef978ffd094f6fe0bbaedde4ac2062365de5a0775438ed4d4cb7e2c80a0$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b907aef978ffd094f6fe0bbaedde4ac2062365de5a0775438ed4d4cb7e2c80a0$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

Do you notice that Google is __11__ a verb rather than a noun?$r$, $r$["used as", "used to", "using", "used by"]$r$::jsonb, $r$["used as"]$r$::jsonb, $r$正確答案：(A)used as。$r$, $r${"paperNumber": 11, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$a7bb90333203c1ef515ac8dc140997708b1fccac8d385d525ff53a8432b92b7b$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a7bb90333203c1ef515ac8dc140997708b1fccac8d385d525ff53a8432b92b7b$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous.$r$, $r$["be devoted to", "think up", "start out", "take on"]$r$::jsonb, $r$["take on"]$r$::jsonb, $r$正確答案：(D)take on。$r$, $r${"paperNumber": 12, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$6b001bfccaa14843828de1f8cf04cc38ab3cdb3cfd7dac20cae7434d95f78424$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6b001bfccaa14843828de1f8cf04cc38ab3cdb3cfd7dac20cae7434d95f78424$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

Photoshop is an example of the __13__ eponyms.$r$, $r$["product-base", "product-based", "product-basing", "base-on-product"]$r$::jsonb, $r$["product-based"]$r$::jsonb, $r$正確答案：(B)product-based。$r$, $r${"paperNumber": 13, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$d86000eec2633f1205b1746b62503a202ac49c6c307a03f2c2f1acce1a9f1256$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d86000eec2633f1205b1746b62503a202ac49c6c307a03f2c2f1acce1a9f1256$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

It is the name of a software program __14__ the tools to make change to an image on a computer.$r$, $r$["feature", "features", "featured", "featuring"]$r$::jsonb, $r$["featuring"]$r$::jsonb, $r$正確答案：(D)featuring。$r$, $r${"paperNumber": 14, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$d098b5ec22ef56063069488f0b51ab58e54b60bf93b7f531ce46713e3196f792$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d098b5ec22ef56063069488f0b51ab58e54b60bf93b7f531ce46713e3196f792$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

__15__ it hit the market in 1987, it has been enormously popular among designers and photographers.$r$, $r$["When", "Before", "Since", "Because"]$r$::jsonb, $r$["Since"]$r$::jsonb, $r$正確答案：(C)Since。$r$, $r${"paperNumber": 15, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$188e94e487c8ea01a2cc4f1fe9ceebf35d35660561d1260b2f7dbd4a37e998b3$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$188e94e487c8ea01a2cc4f1fe9ceebf35d35660561d1260b2f7dbd4a37e998b3$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

As a result, Photoshop quickly bore a new and more __16__ meaning of editing images.$r$, $r$["digital", "general", "multiple", "increasing"]$r$::jsonb, $r$["general"]$r$::jsonb, $r$正確答案：(B)general。$r$, $r${"paperNumber": 16, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$f7e45f557281894a9b4ba0b5313786c44a1908a00f237ae8454f171b07ad97a7$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f7e45f557281894a9b4ba0b5313786c44a1908a00f237ae8454f171b07ad97a7$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

People started to say, "__17__ your picture looks in the beginning, just Photoshop it."$r$, $r$["No matter", "Whenever", "No matter how", "Whatever"]$r$::jsonb, $r$["No matter how"]$r$::jsonb, $r$正確答案：(C)No matter how。$r$, $r${"paperNumber": 17, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$6f96274d7b28f00c3f9369c189daa301ea63b0b4650dfaca0b203544e1eab199$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6f96274d7b28f00c3f9369c189daa301ea63b0b4650dfaca0b203544e1eab199$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage.$r$, $r$["too...to", "so...that", "both...and", "not only...but"]$r$::jsonb, $r$["too...to"]$r$::jsonb, $r$正確答案：(A)too...to。$r$, $r${"paperNumber": 18, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$61777df1f74a779b0be1a668fefeb7f2f1a2165af9be8ace0737201210fbfa9d$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$61777df1f74a779b0be1a668fefeb7f2f1a2165af9be8ace0737201210fbfa9d$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-19 題】
"You can google it!" is what you may hear when people want you to search for information online by yourself. Do you notice that Google is __11__ a verb rather than a noun? In fact, it is common in languages that names of a person or a company will __12__ new meanings or even different parts of speech if too famous. Among other examples are Photoshop and paparazzi. Photoshop is an example of the __13__ eponyms. It is the name of a software program __14__ the tools to make change to an image on a computer. __15__ it hit the market in 1987, it has been enormously popular among designers and photographers. As a result, Photoshop quickly bore a new and more __16__ meaning of editing images. People started to say, "__17__ your picture looks in the beginning, just Photoshop it." Though the company was not happy about this eponym, it had become __18__ popular for the company __18__ stop the spread of the usage. As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives. The word actually comes from the name of a character in an Italian movie.

As for paparazzi, it refers to photographers who __19__ famous people to dig up secrets of their private lives.$r$, $r$["chase", "found", "occupy", "arrange"]$r$::jsonb, $r$["chase"]$r$::jsonb, $r$正確答案：(A)chase。$r$, $r${"paperNumber": 19, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "11-19"}$r$::jsonb, $r$3cc76b36b7b13eda8bdaa90c7743d2ef92128a3080edb2d21ba0b6db7ab386f6$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3cc76b36b7b13eda8bdaa90c7743d2ef92128a3080edb2d21ba0b6db7ab386f6$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

__20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise.$r$, $r$["As", "With", "Through", "Throughout"]$r$::jsonb, $r$["With"]$r$::jsonb, $r$正確答案：(B)With。$r$, $r${"paperNumber": 20, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$7b0b63a8e28c187ef341b3d782f44055b03fc840ee52a53c8c503f06b86b9897$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7b0b63a8e28c187ef341b3d782f44055b03fc840ee52a53c8c503f06b86b9897$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

__21__ clear that TED has put considerable efforts into spreading great ideas.$r$, $r$["It is", "That is", "What is", "Whether it is"]$r$::jsonb, $r$["It is"]$r$::jsonb, $r$正確答案：(A)It is。$r$, $r${"paperNumber": 21, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$4079238770463a5372e54f8164e23701c61f0955f4dfd99b920ad8e09ba19911$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4079238770463a5372e54f8164e23701c61f0955f4dfd99b920ad8e09ba19911$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

__22__, the collection of TED Talk videos grows week by week.$r$, $r$["At present", "Later on", "Without permission", "In the beginning"]$r$::jsonb, $r$["At present"]$r$::jsonb, $r$正確答案：(A)At present。$r$, $r${"paperNumber": 22, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$55a5c2bb14b979c5f503296a4cb46288971d72df687e28b2c4b624030c5d6849$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$55a5c2bb14b979c5f503296a4cb46288971d72df687e28b2c4b624030c5d6849$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

This foundation regularly invites brilliant thinkers from __23__ fields.$r$, $r$["a sense of", "a species of", "a minority of", "a range of"]$r$::jsonb, $r$["a range of"]$r$::jsonb, $r$正確答案：(D)a range of。$r$, $r${"paperNumber": 23, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$dd9730250e7d07472e3e723ccd642ffd5157047e4dd12318d933d96dc76bb102$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dd9730250e7d07472e3e723ccd642ffd5157047e4dd12318d933d96dc76bb102$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

Some talks focus on education, others discuss business issues and __24__ explore advances in medicine.$r$, $r$["another", "others", "still others", "the others"]$r$::jsonb, $r$["still others"]$r$::jsonb, $r$正確答案：(C)still others。$r$, $r${"paperNumber": 24, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$24e94494e2404282a4f9a543143ff3d0435011be891682aabe20547f822fd8d5$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$24e94494e2404282a4f9a543143ff3d0435011be891682aabe20547f822fd8d5$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

Those talks always leave viewers __25__, which in turn makes TED even more popular and influential.$r$, $r$["feel inspired", "feel inspiring", "feeling inspired", "feeling inspiring"]$r$::jsonb, $r$["feeling inspired"]$r$::jsonb, $r$正確答案：(C)feeling inspired。$r$, $r${"paperNumber": 25, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$9042aef116afbe559b10adf3523f4d9f77ce1651b1131567f7c2d440a61e498e$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9042aef116afbe559b10adf3523f4d9f77ce1651b1131567f7c2d440a61e498e$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture.$r$, $r$["for", "to", "on", "with"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(D)with。$r$, $r${"paperNumber": 26, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$80ad6e7b3d86c03aa91b433fc527f6291b08f69cfde9933d7273c5f3cd239d95$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$80ad6e7b3d86c03aa91b433fc527f6291b08f69cfde9933d7273c5f3cd239d95$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975.$r$, $r$["how", "such", "what", "that"]$r$::jsonb, $r$["how"]$r$::jsonb, $r$正確答案：(A)how。$r$, $r${"paperNumber": 27, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$cef62ce69c5abf380bd632a6da0b6b1f54ba6cec44718266a5438f9ca4f33514$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cef62ce69c5abf380bd632a6da0b6b1f54ba6cec44718266a5438f9ca4f33514$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

__28__, he tried to persuade people to believe the importance of disease control.$r$, $r$["However", "Instead", "Therefore", "Besides"]$r$::jsonb, $r$["Instead"]$r$::jsonb, $r$正確答案：(B)Instead。$r$, $r${"paperNumber": 28, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$d6c205da6a02aa79792da572553ca5b0b39c6165692f954a00246284eafe3d5d$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d6c205da6a02aa79792da572553ca5b0b39c6165692f954a00246284eafe3d5d$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 20-29 題】
About 50,000 talks have been uploaded onto the well-noted platform of TED since 2007. __20__ so many videos on TED, people who long to gain information or enjoy entertainment see TED as a paradise. __21__ clear that TED has put considerable efforts into spreading great ideas. __22__, the collection of TED Talk videos grows week by week. This foundation regularly invites brilliant thinkers from __23__ fields. Some talks focus on education, others discuss business issues and __24__ explore advances in medicine. Those talks always leave viewers __25__, which in turn makes TED even more popular and influential. One of the famous TED speakers is Bill Gates. Gates shared his keen insight and sufficient evidence __26__ the audience during his lecture. Yet, he didn't talk about __27__ the previous setbacks in life led him to start Microsoft with his friend Paul Allen in 1975. __28__, he tried to persuade people to believe the importance of disease control. Over the years, TED Talks has kept broadening countless people's __29__. You shall give it a try now.

Over the years, TED Talks has kept broadening countless people's __29__.$r$, $r$["series", "celebrities", "horizons", "blockbusters"]$r$::jsonb, $r$["horizons"]$r$::jsonb, $r$正確答案：(C)horizons。$r$, $r${"paperNumber": 29, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "20-29"}$r$::jsonb, $r$3c029977cc62e484d49f5df4ddf15f9d3f277be68b8694cab4c423e24255e06a$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3c029977cc62e484d49f5df4ddf15f9d3f277be68b8694cab4c423e24255e06a$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung.$r$, $r$["to", "by", "for", "from"]$r$::jsonb, $r$["to"]$r$::jsonb, $r$正確答案：(A)to。$r$, $r${"paperNumber": 30, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$af0121f1ad444c6beeb7c1400ebc020220884989339d5f479b0910f46d77cf1a$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$af0121f1ad444c6beeb7c1400ebc020220884989339d5f479b0910f46d77cf1a$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

__31__ arriving at Kaohsiung station, he was greeted by his passionate classmate.$r$, $r$["In", "Upon", "Not until", "As soon as"]$r$::jsonb, $r$["Upon"]$r$::jsonb, $r$正確答案：(B)Upon。$r$, $r${"paperNumber": 31, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$2ae6c662abd77f613f8e42bf44cdc07e9fb824b69fbe360b4f315fd38d2f0442$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ae6c662abd77f613f8e42bf44cdc07e9fb824b69fbe360b4f315fd38d2f0442$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

Here in Taiwan, __32__, a wedding banquet is held outdoors in the street.$r$, $r$["after all", "as a result", "in the long run", "on the other hand"]$r$::jsonb, $r$["on the other hand"]$r$::jsonb, $r$正確答案：(D)on the other hand。$r$, $r${"paperNumber": 32, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$0711857fb994f274fcd4e3fd199660e518b5b9de9b518c9d7deaf32f3f643160$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0711857fb994f274fcd4e3fd199660e518b5b9de9b518c9d7deaf32f3f643160$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

__33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street.$r$, $r$["Set up", "Setting up", "Once setting up", "A tent was set up"]$r$::jsonb, $r$["Set up"]$r$::jsonb, $r$正確答案：(A)Set up。$r$, $r${"paperNumber": 33, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$d5156533f25870146dad77d2c2d35d2af5ffa5ec91f01ff80d22f5fe2fb3a577$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d5156533f25870146dad77d2c2d35d2af5ffa5ec91f01ff80d22f5fe2fb3a577$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

"Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance.$r$, $r$["no", "neither", "none", "all"]$r$::jsonb, $r$["none"]$r$::jsonb, $r$正確答案：(C)none。$r$, $r${"paperNumber": 34, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$cb7de8d2193012fcd14e1e401f035ca80799ce1d95684081b93f4a1fcd451a7a$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb7de8d2193012fcd14e1e401f035ca80799ce1d95684081b93f4a1fcd451a7a$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food.$r$, $r$["aliens", "platters", "shelters", "assistants"]$r$::jsonb, $r$["assistants"]$r$::jsonb, $r$正確答案：(D)assistants。$r$, $r${"paperNumber": 35, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$258182dd0077faea57fd8f5f4b8ee8d20f99660c58fbac8e6652cda0fe5c4fa3$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$258182dd0077faea57fd8f5f4b8ee8d20f99660c58fbac8e6652cda0fe5c4fa3$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder.$r$, $r$["except for", "such as", "thanks to", "in exchange for"]$r$::jsonb, $r$["such as"]$r$::jsonb, $r$正確答案：(B)such as。$r$, $r${"paperNumber": 36, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$cc54ca41c1cd8e0a1e7aa571370e85b836efefd632784eccec16c366e375edf1$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cc54ca41c1cd8e0a1e7aa571370e85b836efefd632784eccec16c366e375edf1$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

He was told that this tradition __37__ in the countryside.$r$, $r$["has originated", "originating", "originated", "was originated"]$r$::jsonb, $r$["originated"]$r$::jsonb, $r$正確答案：(C)originated。$r$, $r${"paperNumber": 37, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$975292cf9f5da1e92d70f88b21c2cf36a32fbce9eaed7dcd356edacc8be87420$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$975292cf9f5da1e92d70f88b21c2cf36a32fbce9eaed7dcd356edacc8be87420$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

In old times, people living in the same area would __38__ on important occasions.$r$, $r$["work up", "pack up", "hand out", "help out"]$r$::jsonb, $r$["help out"]$r$::jsonb, $r$正確答案：(D)help out。$r$, $r${"paperNumber": 38, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$47f8bda16240a7bf74a87de7623a3fb27a67d29621a196d93102af078632055c$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$47f8bda16240a7bf74a87de7623a3fb27a67d29621a196d93102af078632055c$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-39 題】
What will impress a foreign tourist first visiting Taiwan most? Joe, an American student studying in Taiwan, experienced culture shock when he was invited __30__ a wedding banquet held by Mei-Huei's family in Kaohsiung. He took the bus to the beautiful harbor city. __31__ arriving at Kaohsiung station, he was greeted by his passionate classmate. After a 30-minute ride on the scooter, he found himself at the site of the banquet. In the United States, a wedding banquet is usually given at an indoor banquet hall. Here in Taiwan, __32__, a wedding banquet is held outdoors in the street. The scene in front of him was amazing. __33__ as a canopy for the roadside banquet, a huge tent which was as large as a basketball court stretched over half the street. "Is this acceptable?!" Joe asked himself, but __34__ of the people passing by showed any sign of care or annoyance. He cast his eye over the end of the tent and saw cooks and __35__ being busy preparing food. "That's an open-air kitchen!" He couldn't help but exclaim. Mei-Huei told him that this type of wedding banquet is called "ban-doh" in Taiwanese and that ban-doh took place when people celebrated for important events __36__ the birthday of an elder. He was told that this tradition __37__ in the countryside. In old times, people living in the same area would __38__ on important occasions. For example, some might provide tables and chairs __39__ others would help cook food. Now, the way people hold ban-doh is different, but it still creates a spirit of gathering together to have a good time, which Joe sees as the most precious cultural asset in Taiwan.

For example, some might provide tables and chairs __39__ others would help cook food.$r$, $r$["for", "while", "though", "because"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(B)while。$r$, $r${"paperNumber": 39, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "30-39"}$r$::jsonb, $r$785df48a6fc87c0034edcab063e482f3990f8c86ee549ddbf275bb6c7a496bd5$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$785df48a6fc87c0034edcab063e482f3990f8c86ee549ddbf275bb6c7a496bd5$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 40-42 題】
ChatGPT, an artificial intelligence (AI) chatbot developed by OpenAI, was initially released in December 2022. Now, it has ＿＿＿＿ worldwide attention. The most impressive part of ChatGPT is the conversational applications. But what does "Chat" and "GPT" stand for? "Chat" means it can function as a chatbot and "GPT" is an abbreviation of Generative Prelearned Transformer, a type of large language model (LLM), which means ChatGPT __41__ a large database of human languages and produces responses that resemble human-made ones. Up to now, some find it __42__, but even more see it as an incredible product. Whether you like it or not, ChatGPT signals the coming of a new generation.$r$, $r$[]$r$::jsonb, $r$["attracted"]$r$::jsonb, $r$正確答案：attracted。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["attracted"]}], "wordBank": ["(A) analyzes", "(B) isolated", "(C) attracted", "(D) horrifying"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$9a98e427eca026eda0ec40bd53a89070c19cf2f4082289eff4e57d0a602e5bc5$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9a98e427eca026eda0ec40bd53a89070c19cf2f4082289eff4e57d0a602e5bc5$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 40-42 題】
ChatGPT, an artificial intelligence (AI) chatbot developed by OpenAI, was initially released in December 2022. Now, it has __40__ worldwide attention. The most impressive part of ChatGPT is the conversational applications. But what does "Chat" and "GPT" stand for? "Chat" means it can function as a chatbot and "GPT" is an abbreviation of Generative Prelearned Transformer, a type of large language model (LLM), which means ChatGPT ＿＿＿＿ a large database of human languages and produces responses that resemble human-made ones. Up to now, some find it __42__, but even more see it as an incredible product. Whether you like it or not, ChatGPT signals the coming of a new generation.$r$, $r$[]$r$::jsonb, $r$["analyzes"]$r$::jsonb, $r$正確答案：analyzes。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["analyzes"]}], "wordBank": ["(A) analyzes", "(B) isolated", "(C) attracted", "(D) horrifying"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$6d8beb9a38e66519ff8c6bffc8dc0b76843e24015a6f75ee46eef00614597f68$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6d8beb9a38e66519ff8c6bffc8dc0b76843e24015a6f75ee46eef00614597f68$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 40-42 題】
ChatGPT, an artificial intelligence (AI) chatbot developed by OpenAI, was initially released in December 2022. Now, it has __40__ worldwide attention. The most impressive part of ChatGPT is the conversational applications. But what does "Chat" and "GPT" stand for? "Chat" means it can function as a chatbot and "GPT" is an abbreviation of Generative Prelearned Transformer, a type of large language model (LLM), which means ChatGPT __41__ a large database of human languages and produces responses that resemble human-made ones. Up to now, some find it ＿＿＿＿, but even more see it as an incredible product. Whether you like it or not, ChatGPT signals the coming of a new generation.$r$, $r$[]$r$::jsonb, $r$["horrifying"]$r$::jsonb, $r$正確答案：horrifying。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["horrifying"]}], "wordBank": ["(A) analyzes", "(B) isolated", "(C) attracted", "(D) horrifying"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$ddb68a3440dca50549f210a1dc247dceb939f5ae5017a72bfdb998c5acf085ed$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ddb68a3440dca50549f210a1dc247dceb939f5ae5017a72bfdb998c5acf085ed$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 43-45 題】
Not all bacteria are bad. The good bacteria are known as probiotics. They are consumed in food or supplements. They are believed to have a wealth of benefits, including improving mood ＿＿＿＿ and fighting off infections. However, there is never lack of conflicting information about probiotics. For example, many people falsely believe that the more strains of bacteria a supplement has, the better it works. Since everyone's body is unique, there is no cure-all treatment. Thus, some __44__ may be necessary to discover what works for each person. So far, studies have proven that people with chronic digestive issues __45__ report feeling relief after taking probiotic supplements on a regular basis. But the results of other medical conditions are mixed.$r$, $r$[]$r$::jsonb, $r$["disorders"]$r$::jsonb, $r$正確答案：disorders。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["disorders"]}], "wordBank": ["(A) trial and error", "(B) disorders", "(C) consistently", "(D) complicated"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$2be8abc28f5a1b3643559286d789f629d306df5f4a8551f820c3c5bef60fb4eb$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2be8abc28f5a1b3643559286d789f629d306df5f4a8551f820c3c5bef60fb4eb$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 43-45 題】
Not all bacteria are bad. The good bacteria are known as probiotics. They are consumed in food or supplements. They are believed to have a wealth of benefits, including improving mood __43__ and fighting off infections. However, there is never lack of conflicting information about probiotics. For example, many people falsely believe that the more strains of bacteria a supplement has, the better it works. Since everyone's body is unique, there is no cure-all treatment. Thus, some ＿＿＿＿ may be necessary to discover what works for each person. So far, studies have proven that people with chronic digestive issues __45__ report feeling relief after taking probiotic supplements on a regular basis. But the results of other medical conditions are mixed.$r$, $r$[]$r$::jsonb, $r$["trial and error"]$r$::jsonb, $r$正確答案：trial and error。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["trial and error"]}], "wordBank": ["(A) trial and error", "(B) disorders", "(C) consistently", "(D) complicated"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$b9c5d6b3aa4f6c7e8525073e8072920c961f87865e01a7fb91ed451597cdf0a6$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b9c5d6b3aa4f6c7e8525073e8072920c961f87865e01a7fb91ed451597cdf0a6$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 43-45 題】
Not all bacteria are bad. The good bacteria are known as probiotics. They are consumed in food or supplements. They are believed to have a wealth of benefits, including improving mood __43__ and fighting off infections. However, there is never lack of conflicting information about probiotics. For example, many people falsely believe that the more strains of bacteria a supplement has, the better it works. Since everyone's body is unique, there is no cure-all treatment. Thus, some __44__ may be necessary to discover what works for each person. So far, studies have proven that people with chronic digestive issues ＿＿＿＿ report feeling relief after taking probiotic supplements on a regular basis. But the results of other medical conditions are mixed.$r$, $r$[]$r$::jsonb, $r$["consistently"]$r$::jsonb, $r$正確答案：consistently。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["consistently"]}], "wordBank": ["(A) trial and error", "(B) disorders", "(C) consistently", "(D) complicated"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$6e3ce820b5bab33cd5f3c9b578877b5b3e842e384105adbaab655ce29a31029e$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6e3ce820b5bab33cd5f3c9b578877b5b3e842e384105adbaab655ce29a31029e$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-49 題】
Compared with how people down on the ground live their lives, the lives astronauts live in outer space are filled with challenges. First of all, they need to live with the ＿＿＿＿ close to zero. Under such conditions, everything floats. Thus, magnets must be fixed onto all objects so that objects can remain __47__ to certain places. Besides, their muscles will decrease in size. Working out routinely can help __48__ muscle strength. When it comes to the most special challenge up in outer space, it must be the sleep schedule. Since the station they are working on __49__ the Earth about sixteen times a day, hardly can they sleep at night and wake up at sunrise. Though the conditions are tough, the experiences are absolutely out of this world.$r$, $r$[]$r$::jsonb, $r$["gravity"]$r$::jsonb, $r$正確答案：gravity。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["gravity"]}], "wordBank": ["(A) maintain", "(B) liquid", "(C) gravity", "(D) stuck", "(E) circles"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$d595aae63603d9d4c4b4ad90df4878397de18ee143f324cf7e7d7d8ccb101848$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d595aae63603d9d4c4b4ad90df4878397de18ee143f324cf7e7d7d8ccb101848$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-49 題】
Compared with how people down on the ground live their lives, the lives astronauts live in outer space are filled with challenges. First of all, they need to live with the __46__ close to zero. Under such conditions, everything floats. Thus, magnets must be fixed onto all objects so that objects can remain ＿＿＿＿ to certain places. Besides, their muscles will decrease in size. Working out routinely can help __48__ muscle strength. When it comes to the most special challenge up in outer space, it must be the sleep schedule. Since the station they are working on __49__ the Earth about sixteen times a day, hardly can they sleep at night and wake up at sunrise. Though the conditions are tough, the experiences are absolutely out of this world.$r$, $r$[]$r$::jsonb, $r$["stuck"]$r$::jsonb, $r$正確答案：stuck。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["stuck"]}], "wordBank": ["(A) maintain", "(B) liquid", "(C) gravity", "(D) stuck", "(E) circles"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$42623028c3fc995e746e139b65d1b581ddb3bd11c132c22414a392e5a39c7a37$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$42623028c3fc995e746e139b65d1b581ddb3bd11c132c22414a392e5a39c7a37$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-49 題】
Compared with how people down on the ground live their lives, the lives astronauts live in outer space are filled with challenges. First of all, they need to live with the __46__ close to zero. Under such conditions, everything floats. Thus, magnets must be fixed onto all objects so that objects can remain __47__ to certain places. Besides, their muscles will decrease in size. Working out routinely can help ＿＿＿＿ muscle strength. When it comes to the most special challenge up in outer space, it must be the sleep schedule. Since the station they are working on __49__ the Earth about sixteen times a day, hardly can they sleep at night and wake up at sunrise. Though the conditions are tough, the experiences are absolutely out of this world.$r$, $r$[]$r$::jsonb, $r$["maintain"]$r$::jsonb, $r$正確答案：maintain。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["maintain"]}], "wordBank": ["(A) maintain", "(B) liquid", "(C) gravity", "(D) stuck", "(E) circles"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$2771522ee0d2ba301102f847bcd355b12f9aa665cf533f63c59347f210468c87$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2771522ee0d2ba301102f847bcd355b12f9aa665cf533f63c59347f210468c87$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-49 題】
Compared with how people down on the ground live their lives, the lives astronauts live in outer space are filled with challenges. First of all, they need to live with the __46__ close to zero. Under such conditions, everything floats. Thus, magnets must be fixed onto all objects so that objects can remain __47__ to certain places. Besides, their muscles will decrease in size. Working out routinely can help __48__ muscle strength. When it comes to the most special challenge up in outer space, it must be the sleep schedule. Since the station they are working on ＿＿＿＿ the Earth about sixteen times a day, hardly can they sleep at night and wake up at sunrise. Though the conditions are tough, the experiences are absolutely out of this world.$r$, $r$[]$r$::jsonb, $r$["circles"]$r$::jsonb, $r$正確答案：circles。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["circles"]}], "wordBank": ["(A) maintain", "(B) liquid", "(C) gravity", "(D) stuck", "(E) circles"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$020dc3ea367d601e91caef43620141dbc1d46d4eccbfa31bd64a25ee0646beae$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$020dc3ea367d601e91caef43620141dbc1d46d4eccbfa31bd64a25ee0646beae$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 50-53 題】
Feeling tired all the time? To deal with this problem, you need to know your circadian clock. The circadian clock, also known as the biological clock, is our natural timing device, which is strongly related to the environmental cues such as light and dark, ＿＿＿＿ hormone levels to affect how tired or energetic you feel. Some factors can __51__ your circadian clock: getting too little sleep, change of time zones, and eating close to bedtime. Scientists have __52__ disruptions of our circadian clock to severe health problems. Among the solutions are resisting the __53__ to sleep in, taking exercise regularly, and never napping after 3 p.m. For the sake of your health, follow the above instructions closely.$r$, $r$[]$r$::jsonb, $r$["adjusting"]$r$::jsonb, $r$正確答案：adjusting。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["adjusting"]}], "wordBank": ["(A) adjusting", "(B) linked", "(C) limit", "(D) urge", "(E) impact"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$9e6f92efa4e98fdd71b0fcc08a73e65b499d76de8df57724c9f27e0aaa73cb1c$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9e6f92efa4e98fdd71b0fcc08a73e65b499d76de8df57724c9f27e0aaa73cb1c$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 50-53 題】
Feeling tired all the time? To deal with this problem, you need to know your circadian clock. The circadian clock, also known as the biological clock, is our natural timing device, which is strongly related to the environmental cues such as light and dark, __50__ hormone levels to affect how tired or energetic you feel. Some factors can ＿＿＿＿ your circadian clock: getting too little sleep, change of time zones, and eating close to bedtime. Scientists have __52__ disruptions of our circadian clock to severe health problems. Among the solutions are resisting the __53__ to sleep in, taking exercise regularly, and never napping after 3 p.m. For the sake of your health, follow the above instructions closely.$r$, $r$[]$r$::jsonb, $r$["impact"]$r$::jsonb, $r$正確答案：impact。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["impact"]}], "wordBank": ["(A) adjusting", "(B) linked", "(C) limit", "(D) urge", "(E) impact"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$337c2e3f26dd9440fda90403b8141added453738c5fd1eca2705b4836969e897$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$337c2e3f26dd9440fda90403b8141added453738c5fd1eca2705b4836969e897$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 50-53 題】
Feeling tired all the time? To deal with this problem, you need to know your circadian clock. The circadian clock, also known as the biological clock, is our natural timing device, which is strongly related to the environmental cues such as light and dark, __50__ hormone levels to affect how tired or energetic you feel. Some factors can __51__ your circadian clock: getting too little sleep, change of time zones, and eating close to bedtime. Scientists have ＿＿＿＿ disruptions of our circadian clock to severe health problems. Among the solutions are resisting the __53__ to sleep in, taking exercise regularly, and never napping after 3 p.m. For the sake of your health, follow the above instructions closely.$r$, $r$[]$r$::jsonb, $r$["linked"]$r$::jsonb, $r$正確答案：linked。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["linked"]}], "wordBank": ["(A) adjusting", "(B) linked", "(C) limit", "(D) urge", "(E) impact"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$c1ce01757cd1f3e0d24b67f1bb21d8cc447c3ca4b23f8d86e387c03258100080$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c1ce01757cd1f3e0d24b67f1bb21d8cc447c3ca4b23f8d86e387c03258100080$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 50-53 題】
Feeling tired all the time? To deal with this problem, you need to know your circadian clock. The circadian clock, also known as the biological clock, is our natural timing device, which is strongly related to the environmental cues such as light and dark, __50__ hormone levels to affect how tired or energetic you feel. Some factors can __51__ your circadian clock: getting too little sleep, change of time zones, and eating close to bedtime. Scientists have __52__ disruptions of our circadian clock to severe health problems. Among the solutions are resisting the ＿＿＿＿ to sleep in, taking exercise regularly, and never napping after 3 p.m. For the sake of your health, follow the above instructions closely.$r$, $r$[]$r$::jsonb, $r$["urge"]$r$::jsonb, $r$正確答案：urge。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["urge"]}], "wordBank": ["(A) adjusting", "(B) linked", "(C) limit", "(D) urge", "(E) impact"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$9680fc0b4f9881711bb2c806907ccfc823f59e0cb97f17a0d509fff0b0703cc6$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9680fc0b4f9881711bb2c806907ccfc823f59e0cb97f17a0d509fff0b0703cc6$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-57 題】
Yingge is the heart of ceramic industry in Taiwan. It is also famous for a ceramics museum that is committed to the ＿＿＿＿ of ceramics in Taiwan. Opened in 2000, Yingge Ceramics Museum features an extensive collection of works of ceramics and pottery. The __55__ design as well as the interactive displays guides visitors into the world of ceramics. It is fair to say that visitors can learn about nearly all __56__ of ceramics. Such a world-class __57__ shall never be missed by visitors. If you have a chance to visit Yingge, please be there.$r$, $r$[]$r$::jsonb, $r$["preservation"]$r$::jsonb, $r$正確答案：preservation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["preservation"]}], "wordBank": ["(A) sightseeing", "(B) aspects", "(C) facility", "(D) imaginative", "(E) preservation"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$321a86b10f125935b04f163c9a7d8ad72c2a68f7e7b245b47189198e4b5d4bcf$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$321a86b10f125935b04f163c9a7d8ad72c2a68f7e7b245b47189198e4b5d4bcf$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-57 題】
Yingge is the heart of ceramic industry in Taiwan. It is also famous for a ceramics museum that is committed to the __54__ of ceramics in Taiwan. Opened in 2000, Yingge Ceramics Museum features an extensive collection of works of ceramics and pottery. The ＿＿＿＿ design as well as the interactive displays guides visitors into the world of ceramics. It is fair to say that visitors can learn about nearly all __56__ of ceramics. Such a world-class __57__ shall never be missed by visitors. If you have a chance to visit Yingge, please be there.$r$, $r$[]$r$::jsonb, $r$["imaginative"]$r$::jsonb, $r$正確答案：imaginative。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["imaginative"]}], "wordBank": ["(A) sightseeing", "(B) aspects", "(C) facility", "(D) imaginative", "(E) preservation"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$bde26ed2bceeb9d75b8e1a7e2162687caa32e5656d27075cd4ceb5fa1a855007$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bde26ed2bceeb9d75b8e1a7e2162687caa32e5656d27075cd4ceb5fa1a855007$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-57 題】
Yingge is the heart of ceramic industry in Taiwan. It is also famous for a ceramics museum that is committed to the __54__ of ceramics in Taiwan. Opened in 2000, Yingge Ceramics Museum features an extensive collection of works of ceramics and pottery. The __55__ design as well as the interactive displays guides visitors into the world of ceramics. It is fair to say that visitors can learn about nearly all ＿＿＿＿ of ceramics. Such a world-class __57__ shall never be missed by visitors. If you have a chance to visit Yingge, please be there.$r$, $r$[]$r$::jsonb, $r$["aspects"]$r$::jsonb, $r$正確答案：aspects。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["aspects"]}], "wordBank": ["(A) sightseeing", "(B) aspects", "(C) facility", "(D) imaginative", "(E) preservation"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$8477f677138d5dbd6371edf86c2a1fe575bb5c8a94eed0be582311ef720ffc92$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8477f677138d5dbd6371edf86c2a1fe575bb5c8a94eed0be582311ef720ffc92$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-57 題】
Yingge is the heart of ceramic industry in Taiwan. It is also famous for a ceramics museum that is committed to the __54__ of ceramics in Taiwan. Opened in 2000, Yingge Ceramics Museum features an extensive collection of works of ceramics and pottery. The __55__ design as well as the interactive displays guides visitors into the world of ceramics. It is fair to say that visitors can learn about nearly all __56__ of ceramics. Such a world-class ＿＿＿＿ shall never be missed by visitors. If you have a chance to visit Yingge, please be there.$r$, $r$[]$r$::jsonb, $r$["facility"]$r$::jsonb, $r$正確答案：facility。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["facility"]}], "wordBank": ["(A) sightseeing", "(B) aspects", "(C) facility", "(D) imaginative", "(E) preservation"], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$972c3bb47f717e386d55aca9219555ff8247a397a34b845ffdb150758fcfa9d8$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$972c3bb47f717e386d55aca9219555ff8247a397a34b845ffdb150758fcfa9d8$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-60 題】
Japan's traditional cultures, mind-blowing landscapes and delicious foods make it the top travel destination. Speaking of Japanese food, sushi and the conveyor-belt sushi restaurants are blessings for food lovers. Conveyor-belt sushi restaurants are characterized by a conveyor belt that winds through the dining space. While plates of various kinds of sushi are carried around, __58__. Though the "sushi terrorism" that happened months ago gave conveyor-belt sushi restaurants a severe blow, they may make a comeback soon. Speaking of Japanese stunning landscapes, the Tateyama Kurobe Alpine Route provides spectacular scenery for visitors. The route is popular with elders and youngsters alike as __59__. Every year in early spring, machines carve through the thick snow and create the famous snow walls with the height of up to 20 meters. From September to October, __60__, which paints the mountains in brilliant colors of red, yellow and orange. Whether visitors love magnificent scenery or delicious foods, Japan never lets them down.

While plates of various kinds of sushi are carried around, __58__.$r$, $r$["the mountain range is bursting with fall foliage", "it is seen as one of Japan's three sacred mountains", "all customers need to do is take the one they want as it travels by", "it offers challenging hikes as well as relaxing walks"]$r$::jsonb, $r$["all customers need to do is take the one they want as it travels by"]$r$::jsonb, $r$正確答案：(C)all customers need to do is take the one they want as it travels by。$r$, $r${"paperNumber": 58, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "58-60"}$r$::jsonb, $r$7be30af220c2f54f4bc413c8e1000949954b937a9c955d21568756fdc774d9cd$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7be30af220c2f54f4bc413c8e1000949954b937a9c955d21568756fdc774d9cd$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-60 題】
Japan's traditional cultures, mind-blowing landscapes and delicious foods make it the top travel destination. Speaking of Japanese food, sushi and the conveyor-belt sushi restaurants are blessings for food lovers. Conveyor-belt sushi restaurants are characterized by a conveyor belt that winds through the dining space. While plates of various kinds of sushi are carried around, __58__. Though the "sushi terrorism" that happened months ago gave conveyor-belt sushi restaurants a severe blow, they may make a comeback soon. Speaking of Japanese stunning landscapes, the Tateyama Kurobe Alpine Route provides spectacular scenery for visitors. The route is popular with elders and youngsters alike as __59__. Every year in early spring, machines carve through the thick snow and create the famous snow walls with the height of up to 20 meters. From September to October, __60__, which paints the mountains in brilliant colors of red, yellow and orange. Whether visitors love magnificent scenery or delicious foods, Japan never lets them down.

The route is popular with elders and youngsters alike as __59__.$r$, $r$["the mountain range is bursting with fall foliage", "it is seen as one of Japan's three sacred mountains", "all customers need to do is take the one they want as it travels by", "it offers challenging hikes as well as relaxing walks"]$r$::jsonb, $r$["it offers challenging hikes as well as relaxing walks"]$r$::jsonb, $r$正確答案：(D)it offers challenging hikes as well as relaxing walks。$r$, $r${"paperNumber": 59, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "58-60"}$r$::jsonb, $r$ed35d6b23ef55e12c4871244021c1460c2f104629ce6f4c7558e8c06c2b0ff44$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ed35d6b23ef55e12c4871244021c1460c2f104629ce6f4c7558e8c06c2b0ff44$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-60 題】
Japan's traditional cultures, mind-blowing landscapes and delicious foods make it the top travel destination. Speaking of Japanese food, sushi and the conveyor-belt sushi restaurants are blessings for food lovers. Conveyor-belt sushi restaurants are characterized by a conveyor belt that winds through the dining space. While plates of various kinds of sushi are carried around, __58__. Though the "sushi terrorism" that happened months ago gave conveyor-belt sushi restaurants a severe blow, they may make a comeback soon. Speaking of Japanese stunning landscapes, the Tateyama Kurobe Alpine Route provides spectacular scenery for visitors. The route is popular with elders and youngsters alike as __59__. Every year in early spring, machines carve through the thick snow and create the famous snow walls with the height of up to 20 meters. From September to October, __60__, which paints the mountains in brilliant colors of red, yellow and orange. Whether visitors love magnificent scenery or delicious foods, Japan never lets them down.

From September to October, __60__, which paints the mountains in brilliant colors of red, yellow and orange.$r$, $r$["the mountain range is bursting with fall foliage", "it is seen as one of Japan's three sacred mountains", "all customers need to do is take the one they want as it travels by", "it offers challenging hikes as well as relaxing walks"]$r$::jsonb, $r$["the mountain range is bursting with fall foliage"]$r$::jsonb, $r$正確答案：(A)the mountain range is bursting with fall foliage。$r$, $r${"paperNumber": 60, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "58-60"}$r$::jsonb, $r$1f0904838756d9054ab5a646bb7320d42670970834113834b8125b83b5e100f6$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1f0904838756d9054ab5a646bb7320d42670970834113834b8125b83b5e100f6$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-63 題】
The Carnival of Brazil is the largest festival that takes place in February. The second largest festival is Festa Junina, which is held in June. Though less famous, the atmosphere is as festive. __61__. Portugal is a Catholic country. Not surprisingly, it holds many parties to honor important saints. As many saints were born in June, a series of religious events were held to celebrate their births. __62__. Over hundreds of years, this Portuguese festival was influenced by local cultural factors. For example, in northern Brazil, the rainy season stops in June, and people hold this festival to show gratitude for rain. Nowadays, Festa Junina is a celebration of rural life. People will dance quadrilha, a kind of square dance. __63__. Like any other kind of festival music, it is cheerful and lively.

Though less famous, the atmosphere is as festive. __61__.$r$, $r$["The music is usually played with accordions and triangles", "As a result, Festa Junina, meaning June Festival, was born", "That said, visitors should be aware that the most authentic Junina celebrations are held in small towns", "Once colonized by the Portuguese, this event has much to do with Portuguese religion and culture"]$r$::jsonb, $r$["Once colonized by the Portuguese, this event has much to do with Portuguese religion and culture"]$r$::jsonb, $r$正確答案：(D)Once colonized by the Portuguese, this event has much to do with Portuguese religion and culture。$r$, $r${"paperNumber": 61, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "61-63"}$r$::jsonb, $r$ecf3f754cbe5d83140562fcfe92ec28742fc2ac4df1656d991e0b671980d6859$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ecf3f754cbe5d83140562fcfe92ec28742fc2ac4df1656d991e0b671980d6859$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-63 題】
The Carnival of Brazil is the largest festival that takes place in February. The second largest festival is Festa Junina, which is held in June. Though less famous, the atmosphere is as festive. __61__. Portugal is a Catholic country. Not surprisingly, it holds many parties to honor important saints. As many saints were born in June, a series of religious events were held to celebrate their births. __62__. Over hundreds of years, this Portuguese festival was influenced by local cultural factors. For example, in northern Brazil, the rainy season stops in June, and people hold this festival to show gratitude for rain. Nowadays, Festa Junina is a celebration of rural life. People will dance quadrilha, a kind of square dance. __63__. Like any other kind of festival music, it is cheerful and lively.

As many saints were born in June, a series of religious events were held to celebrate their births. __62__.$r$, $r$["The music is usually played with accordions and triangles", "As a result, Festa Junina, meaning June Festival, was born", "That said, visitors should be aware that the most authentic Junina celebrations are held in small towns", "Once colonized by the Portuguese, this event has much to do with Portuguese religion and culture"]$r$::jsonb, $r$["As a result, Festa Junina, meaning June Festival, was born"]$r$::jsonb, $r$正確答案：(B)As a result, Festa Junina, meaning June Festival, was born。$r$, $r${"paperNumber": 62, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "61-63"}$r$::jsonb, $r$9bd53e8cd4688d42ff233ee763c534355a3ef6e50194748116777dded1c1a783$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9bd53e8cd4688d42ff233ee763c534355a3ef6e50194748116777dded1c1a783$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-63 題】
The Carnival of Brazil is the largest festival that takes place in February. The second largest festival is Festa Junina, which is held in June. Though less famous, the atmosphere is as festive. __61__. Portugal is a Catholic country. Not surprisingly, it holds many parties to honor important saints. As many saints were born in June, a series of religious events were held to celebrate their births. __62__. Over hundreds of years, this Portuguese festival was influenced by local cultural factors. For example, in northern Brazil, the rainy season stops in June, and people hold this festival to show gratitude for rain. Nowadays, Festa Junina is a celebration of rural life. People will dance quadrilha, a kind of square dance. __63__. Like any other kind of festival music, it is cheerful and lively.

People will dance quadrilha, a kind of square dance. __63__.$r$, $r$["The music is usually played with accordions and triangles", "As a result, Festa Junina, meaning June Festival, was born", "That said, visitors should be aware that the most authentic Junina celebrations are held in small towns", "Once colonized by the Portuguese, this event has much to do with Portuguese religion and culture"]$r$::jsonb, $r$["The music is usually played with accordions and triangles"]$r$::jsonb, $r$正確答案：(A)The music is usually played with accordions and triangles。$r$, $r${"paperNumber": 63, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "61-63"}$r$::jsonb, $r$99d50186cd350294789545673d0e17fe6e060ad56ee0e74c7b1f3ac0846a94bf$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$99d50186cd350294789545673d0e17fe6e060ad56ee0e74c7b1f3ac0846a94bf$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-65 題】
This is a story about why mulberries are dark red. A long time ago in ancient Babylon, when mulberries were still white, there lived a handsome young man, Pyramus, and a beautiful young woman, Thisbe. They grew up as neighbors but they fell in love as they got older and wanted to get married. However, their families had become enemies, and Pyramus and Thisbe were not allowed to even speak to each other, much less get married. The only communication they had was through subtle looks whenever they saw each other outside. One day, the lovers discovered a crack in the thick wall that separated their houses, so they were at least free to whisper words of love to one another through the crack. One morning, they decided to run away at night. They agreed to meet up at a tall mulberry tree beside a cool stream. That night, Thisbe arrived first. She saw a lioness approaching the stream. Fearing for her life, Thisbe ran away and hid in a cave, but she dropped her cloak as she fled. The lioness lapped up water from the stream, and it tore at Thisbe's cloak with its bloody jaws before moving on. When Pyramus arrived and saw the bloodstained cloak, he was thinking Thisbe had been killed. Heartbroken, he took out his sword and drove it deep into his side. His blood sprayed onto the tree and colored the white mulberries a dark red. Thisbe emerged and saw Pyramus lying on the ground. She rushed to his side, and as she lifted his head, he opened his eyes and gave her one last smile before he died. Deeply saddened, Thisbe took the sword and stabbed it through her own heart. When their families found them, they buried Pyramus and Thisbe together. From then on, the color of ripe mulberries was forever changed from a pale white to a deep, dark red.

What caused Pyramus and Thisbe to stay away from each other?$r$, $r$["The crack that was found in the wall.", "The lioness that approached the stream.", "The bad relationship between their families.", "The religion that forbade girls to interact with boys."]$r$::jsonb, $r$["The bad relationship between their families."]$r$::jsonb, $r$正確答案：(C)The bad relationship between their families.。$r$, $r${"paperNumber": 64, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "64-65"}$r$::jsonb, $r$1791ac88bed0d636347480d2cf772617ff6199df5b6918c2d398478c9d71dbe8$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1791ac88bed0d636347480d2cf772617ff6199df5b6918c2d398478c9d71dbe8$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 64-65 題】
This is a story about why mulberries are dark red. A long time ago in ancient Babylon, when mulberries were still white, there lived a handsome young man, Pyramus, and a beautiful young woman, Thisbe. They grew up as neighbors but they fell in love as they got older and wanted to get married. However, their families had become enemies, and Pyramus and Thisbe were not allowed to even speak to each other, much less get married. The only communication they had was through subtle looks whenever they saw each other outside. One day, the lovers discovered a crack in the thick wall that separated their houses, so they were at least free to whisper words of love to one another through the crack. One morning, they decided to run away at night. They agreed to meet up at a tall mulberry tree beside a cool stream. That night, Thisbe arrived first. She saw a lioness approaching the stream. Fearing for her life, Thisbe ran away and hid in a cave, but she dropped her cloak as she fled. The lioness lapped up water from the stream, and it tore at Thisbe's cloak with its bloody jaws before moving on. When Pyramus arrived and saw the bloodstained cloak, he was thinking Thisbe had been killed. Heartbroken, he took out his sword and drove it deep into his side. His blood sprayed onto the tree and colored the white mulberries a dark red. Thisbe emerged and saw Pyramus lying on the ground. She rushed to his side, and as she lifted his head, he opened his eyes and gave her one last smile before he died. Deeply saddened, Thisbe took the sword and stabbed it through her own heart. When their families found them, they buried Pyramus and Thisbe together. From then on, the color of ripe mulberries was forever changed from a pale white to a deep, dark red.

Which of the following information is NOT mentioned in the story?$r$, $r$["The place where the story took place.", "The reason why Pyramus was late for the meeting.", "The thing that Thisbe dropped when she was fleeing.", "The time when Pyramus and Thisbe planned to run away."]$r$::jsonb, $r$["The reason why Pyramus was late for the meeting."]$r$::jsonb, $r$正確答案：(B)The reason why Pyramus was late for the meeting.。$r$, $r${"paperNumber": 65, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "64-65"}$r$::jsonb, $r$199ab5ad57225ae2a850627ab76f869b997a4fe23b4ee4088169de2198b51c64$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$199ab5ad57225ae2a850627ab76f869b997a4fe23b4ee4088169de2198b51c64$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 66-67 題】
If you're a commuter or want to listen to your music anywhere other than a soundproofed room, there is no better upgrade you can get than noise canceling headphones. Plenty of companies have tried their hand at active noise canceling (ANC) headphones, and a few have become quite good. But how do noise canceling headphones work? To understand how to cancel noise, it's important to know what it is. Sound as you hear it is really just the compression and decompression of the particles¹ in the medium in it flows through. Imagine sound as a ripple moving through the air. Those moving particles lead to very slight, rapid changes in air pressure. We call the measure of these changes in air pressure amplitude. Your ears and brain detect and translate those changes in pressure as sound. If you sketch the amplitude over time, you end up with something like the waveform pictured above. The larger the amplitude, the louder the sound. The faster the changes, the higher the pitch. Your headphones cancel ambient² noise by using a trick called "phase inversion" to create "anti-noise." The concept is simple, but it's tricky to get right. If you were to take two identical waves and line them up with each other, matching up the peaks and troughs³, the two waves are said to be "in-phase," which when summed results in an even larger wave (louder sound). But what happens if you delay one of the waves by exactly one-half wavelength, matching up the troughs with the peaks of the other? The two waves are then said to be "out of phase" and subtract⁴ from one another as the positive pressures of one wave are acting against the negative pressures of the other, and vice versa. Think of it as trying to add one and subtract one. You're just left with zero. This is the basic physics behind noise cancellation and how noise canceling headphones work. Online source: www.soundguys.com
Word Bank 1. particle (n)粒子 2. ambient (a)周圍的 3. trough (n)低谷 4. subtract (v)減去

What is the purpose of the second paragraph?$r$, $r$["To illustrate the cause of ripples on the water.", "To advocate the importance of noise cancelation.", "To tell readers how noise canceling headphones work.", "To explain to readers the concept about sounds."]$r$::jsonb, $r$["To explain to readers the concept about sounds."]$r$::jsonb, $r$正確答案：(D)To explain to readers the concept about sounds.。$r$, $r${"paperNumber": 66, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "66-67", "images": [{"src": "/english-1112-final-q66-waveform.png", "alt": "第 66 題圖：聲音波形圖（標示 Amplitude 振幅與 Wavelength 波長）"}]}$r$::jsonb, $r$795fadd5773186933429c62a1420b40671b6599633d9a3657bf538e08cf04701$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$795fadd5773186933429c62a1420b40671b6599633d9a3657bf538e08cf04701$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 66-67 題】
If you're a commuter or want to listen to your music anywhere other than a soundproofed room, there is no better upgrade you can get than noise canceling headphones. Plenty of companies have tried their hand at active noise canceling (ANC) headphones, and a few have become quite good. But how do noise canceling headphones work? To understand how to cancel noise, it's important to know what it is. Sound as you hear it is really just the compression and decompression of the particles¹ in the medium in it flows through. Imagine sound as a ripple moving through the air. Those moving particles lead to very slight, rapid changes in air pressure. We call the measure of these changes in air pressure amplitude. Your ears and brain detect and translate those changes in pressure as sound. If you sketch the amplitude over time, you end up with something like the waveform pictured above. The larger the amplitude, the louder the sound. The faster the changes, the higher the pitch. Your headphones cancel ambient² noise by using a trick called "phase inversion" to create "anti-noise." The concept is simple, but it's tricky to get right. If you were to take two identical waves and line them up with each other, matching up the peaks and troughs³, the two waves are said to be "in-phase," which when summed results in an even larger wave (louder sound). But what happens if you delay one of the waves by exactly one-half wavelength, matching up the troughs with the peaks of the other? The two waves are then said to be "out of phase" and subtract⁴ from one another as the positive pressures of one wave are acting against the negative pressures of the other, and vice versa. Think of it as trying to add one and subtract one. You're just left with zero. This is the basic physics behind noise cancellation and how noise canceling headphones work. Online source: www.soundguys.com
Word Bank 1. particle (n)粒子 2. ambient (a)周圍的 3. trough (n)低谷 4. subtract (v)減去

Which of the following pictures best portrays "out of phase"?$r$, $r$["Two sine waves that are mirror images of each other: the peaks of one wave align with the troughs of the other", "Two sine waves offset by part of a wavelength, overlapping on a grid", "Two sine waves nearly in phase, one slightly ahead of the other", "Two identical sine waves in phase, one drawn above the other, peaks aligned"]$r$::jsonb, $r$["Two sine waves that are mirror images of each other: the peaks of one wave align with the troughs of the other"]$r$::jsonb, $r$正確答案：(A)Two sine waves that are mirror images of each other: the peaks of one wave align with the troughs of the other。$r$, $r${"paperNumber": 67, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "66-67", "images": [{"src": "/english-1112-final-q67-a.png", "alt": "第 67 題圖 (A)：兩個正弦波互為鏡像，波峰對波谷"}, {"src": "/english-1112-final-q67-b.png", "alt": "第 67 題圖 (B)：兩個正弦波相位偏移部分波長，在格線上重疊"}, {"src": "/english-1112-final-q67-c.png", "alt": "第 67 題圖 (C)：兩個正弦波幾乎同相，一個略超前"}, {"src": "/english-1112-final-q67-d.png", "alt": "第 67 題圖 (D)：兩個相同的正弦波同相，上下並列，波峰對齊"}]}$r$::jsonb, $r$8a8002b3fcb7f1829713f3051e6b6d32294ca6ca97eba3dae710a0f9a1b0db8b$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8a8002b3fcb7f1829713f3051e6b6d32294ca6ca97eba3dae710a0f9a1b0db8b$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 68-69 題】
Colored noise refers to noise that typically consists of a wide scope of frequencies but has stronger intensity within a narrow band of frequencies. The most widely mentioned colored noise is white noise. Like how white light can be made by putting all the other colors of light on the spectrum together, white noise has equal power across all frequencies. Radio static and the gently running water are daily examples of white noise. Pink noise is like white noise, but it has louder lower frequencies. The sound of a medium rainfall is often compared to pink noise. Brown noise has the most pronounced low frequencies and thus presents a deep tone. Heavy rainfall and a roaring river are examples from nature resembling brown noise. The one with louder higher frequencies is violet noise, which sounds like a hiss. Apparently, we are living in an environment filled with different colored noises. Is there any effect noise has on humans? A study conducted in 2021 indicated that people who were deeply bothered by loud environmental noises reported having improved sleep quality when white noise was played. Brown noise is said to have the most positive effect on quality of sleep, but no research has proven this claim. Pink noise, however, is proven to improve memory of vocabulary while people are in their sleep. Its effect on sleep quality has not been measured, though.

According to this passage, which of the following statements is supported by scientific evidence?$r$, $r$["Pink noise improves memory of vocabulary when played in a noisy environment.", "Only white noise is has been proven to increase the quality of sleep.", "Brown noise and white noise both effectively make sleep quality better.", "White noise has a long-term positive effect on memory of vocabulary."]$r$::jsonb, $r$["Only white noise is has been proven to increase the quality of sleep."]$r$::jsonb, $r$正確答案：(B)Only white noise is has been proven to increase the quality of sleep.。$r$, $r${"paperNumber": 68, "paper": "明倫高中 111 學年度第 2 學期期末考 高一英文科試題卷", "source": "minglun-111-2-final", "group": "68-69"}$r$::jsonb, $r$259280b8265d505d162aa372344dc942a7c9fb066c11e58e61169fc752636d79$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$259280b8265d505d162aa372344dc942a7c9fb066c11e58e61169fc752636d79$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Complete the table by copying the exact words used in this passage. *此題作答於答案卷
| Noise Type | pink noise | white noise | violet noise | brown noise |
| Examples | a medium rainfall | radio static and the gently running water | a hiss | 69(2) ＿＿＿＿ (1%) and a roaring river |
| Features | 69(1) ＿＿＿＿ (1%) | equal power across frequencies | louder higher frequencies | most pronounced low frequencies |$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：69-2 heavy rainfall；69-1 louder lower frequencies。$r$, $r${"blanks": [{"answers": ["heavy rainfall"], "hint": "69-2", "points": 1}, {"answers": ["louder lower frequencies"], "hint": "69-1", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$d73f882aa1afb661f6caa6c0654f1e5a3ed0e9824a805126df259ff2567b1ce0$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d73f882aa1afb661f6caa6c0654f1e5a3ed0e9824a805126df259ff2567b1ce0$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$After Jennifer felt dizzy and had a high fever for two days, she saw a doctor and ＿＿＿＿ medical advice.$r$, $r$[]$r$::jsonb, $r$["sought"]$r$::jsonb, $r$正確答案：sought。$r$, $r${"blanks": [{"hint": "s____t", "points": 1, "answers": ["sought"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$09ceb1726eecbcce55b22633ab937d628ee9c7423b354fcc8a1baa6de5124427$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$09ceb1726eecbcce55b22633ab937d628ee9c7423b354fcc8a1baa6de5124427$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The most effective way to lose weight is to ＿＿＿＿ exercise with diets. Only exercising more won't be of great help.$r$, $r$[]$r$::jsonb, $r$["combine"]$r$::jsonb, $r$正確答案：combine。$r$, $r${"blanks": [{"hint": "c____ne", "points": 1, "answers": ["combine"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$d868655834d7126d3cb070d7ad14efafc8341878b59996107e8394ced9e8af00$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d868655834d7126d3cb070d7ad14efafc8341878b59996107e8394ced9e8af00$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Regarding the school lunch policy, our school doesn't offer students single-use boxes. Please use your own ＿＿＿＿ to carry food.$r$, $r$[]$r$::jsonb, $r$["containers"]$r$::jsonb, $r$正確答案：containers。$r$, $r${"blanks": [{"hint": "c_______rs", "points": 1, "answers": ["containers"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$00d5e00e0a2284c19f106bd3bda170000ef986217b43bd8f3fa9195481eda6f4$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$00d5e00e0a2284c19f106bd3bda170000ef986217b43bd8f3fa9195481eda6f4$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Painkillers like aspirin can only give ＿＿＿＿ pain relief. They won't rid you of the pain forever.$r$, $r$[]$r$::jsonb, $r$["temporary"]$r$::jsonb, $r$正確答案：temporary。$r$, $r${"blanks": [{"hint": "t_______y", "points": 1, "answers": ["temporary"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$35c1aa8dd9083eb67d4f4ff934796000751399b26a7ac784df08f0fdfb08c9d5$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$35c1aa8dd9083eb67d4f4ff934796000751399b26a7ac784df08f0fdfb08c9d5$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Sitting for too long is harmful to your body in ＿＿＿＿ ways, for example, increased blood pressure, blood sugar and body fat, to name just a few.$r$, $r$[]$r$::jsonb, $r$["numerous"]$r$::jsonb, $r$正確答案：numerous。$r$, $r${"blanks": [{"hint": "n______s", "points": 1, "answers": ["numerous"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$accf1c8c2a060ea0df3c134ad72493de2707b2acd9e3078cfc695f505390174c$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$accf1c8c2a060ea0df3c134ad72493de2707b2acd9e3078cfc695f505390174c$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$English borrows many words from other languages. For example, telescope is ＿＿＿＿ from Greek.$r$, $r$[]$r$::jsonb, $r$["derived"]$r$::jsonb, $r$正確答案：derived。$r$, $r${"blanks": [{"hint": "d___ved", "points": 1, "answers": ["derived"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$c2774f13f977ea49c6c254712514844de35a663b6fde0abd0feee07fe87e8688$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c2774f13f977ea49c6c254712514844de35a663b6fde0abd0feee07fe87e8688$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Rather than walk in a hurry, Gina and Laura ＿＿＿＿ down the streets in a relaxed way, chatting and laughing.$r$, $r$[]$r$::jsonb, $r$["strolled"]$r$::jsonb, $r$正確答案：strolled。$r$, $r${"blanks": [{"hint": "s____led", "points": 1, "answers": ["strolled"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$d9677e03ba06f63212bb56abdedab5fa346276dd2e8ea39dc997b9cf512fb34d$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d9677e03ba06f63212bb56abdedab5fa346276dd2e8ea39dc997b9cf512fb34d$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$All motor ＿＿＿＿, including cars, trucks and buses, are not allowed to enter this night market zone after 5 p.m.$r$, $r$[]$r$::jsonb, $r$["vehicles"]$r$::jsonb, $r$正確答案：vehicles。$r$, $r${"blanks": [{"hint": "v____les", "points": 1, "answers": ["vehicles"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$0b50560780480cfc0774a6a781a1b49300cac9106644ce8598d09e48046ceba0$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b50560780480cfc0774a6a781a1b49300cac9106644ce8598d09e48046ceba0$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The AI (artificial intelligence) ＿＿＿＿ behind ChatGPT is credited to a number of software engineers.$r$, $r$[]$r$::jsonb, $r$["technology"]$r$::jsonb, $r$正確答案：technology。$r$, $r${"blanks": [{"hint": "t________y", "points": 1, "answers": ["technology"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$d0cb61d15fbd595966690e3ba0dc564cb85cf6f18440c573fe2066215b58cdf5$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d0cb61d15fbd595966690e3ba0dc564cb85cf6f18440c573fe2066215b58cdf5$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Little Lillian always watches a trash truck in ＿＿＿＿. She seems very interested in it.$r$, $r$[]$r$::jsonb, $r$["fascination"]$r$::jsonb, $r$正確答案：fascination。$r$, $r${"blanks": [{"hint": "f_________n", "points": 1, "answers": ["fascination"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$308ff3ffd784e16bff229e80e72d2bcb88008ce0e5f6a6e295a0761b00a1b237$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$308ff3ffd784e16bff229e80e72d2bcb88008ce0e5f6a6e295a0761b00a1b237$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$To increase more profits, the company not only needs to keep the ＿＿＿＿ customers but also needs to attract new ones.$r$, $r$[]$r$::jsonb, $r$["existing"]$r$::jsonb, $r$正確答案：existing。$r$, $r${"blanks": [{"hint": "e______g", "points": 1, "answers": ["existing"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$1aa3205119d0a14af8411f0e08554e4ce54e1419c41abe9694ee264ff0142d52$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1aa3205119d0a14af8411f0e08554e4ce54e1419c41abe9694ee264ff0142d52$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Carl is going to move into a new house located in a quiet ＿＿＿＿, in which there are many trees and a library.$r$, $r$[]$r$::jsonb, $r$["neighborhood"]$r$::jsonb, $r$正確答案：neighborhood。$r$, $r${"blanks": [{"hint": "n__________d", "points": 1, "answers": ["neighborhood"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$bb53011b26a9d6d5f18a25903a81d88d49fff59f3dc37c4e627a2a0d23112e70$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bb53011b26a9d6d5f18a25903a81d88d49fff59f3dc37c4e627a2a0d23112e70$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The taxi driver took an ＿＿＿＿ way to the airport after he learned that the major road was blocked.$r$, $r$[]$r$::jsonb, $r$["alternative"]$r$::jsonb, $r$正確答案：alternative。$r$, $r${"blanks": [{"hint": "a________ve", "points": 1, "answers": ["alternative"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$359561394adb9b420e19a42a8f81595b297abcb9fd99be49368c782fd0f42268$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$359561394adb9b420e19a42a8f81595b297abcb9fd99be49368c782fd0f42268$r$);

-- Q83
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$If you study ＿＿＿＿ at university, you will get familiar with famous thinkers such as Confucius and Plato*, which enables you to think critically and deeper. *Plato(n)柏拉圖$r$, $r$[]$r$::jsonb, $r$["philosophy"]$r$::jsonb, $r$正確答案：philosophy。$r$, $r${"blanks": [{"hint": "p________y", "points": 1, "answers": ["philosophy"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$679fd2b74de1ff356a54f10146f7aed91811282b3dccfd3908d6cc1844df4736$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$679fd2b74de1ff356a54f10146f7aed91811282b3dccfd3908d6cc1844df4736$r$);

-- Q84
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Judging from the unnatural light and color, the photo posted on Instagram must have been ＿＿＿＿ on an app.$r$, $r$[]$r$::jsonb, $r$["modified"]$r$::jsonb, $r$正確答案：modified。$r$, $r${"blanks": [{"hint": "m____ied", "points": 1, "answers": ["modified"]}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$1be2a488419bd36f5ce4db4f4de5428ffab6ee01ddaf68ebf377829cf2742b5b$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1be2a488419bd36f5ce4db4f4de5428ffab6ee01ddaf68ebf377829cf2742b5b$r$);

-- Q85
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$據報導，蘋果公司即將在今年推出名為 Vision Pro 的新產品。
It (85-1) ＿＿＿＿ Apple Inc. is going to (85-2) ＿＿＿＿ called Vision Pro this year.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：85-1 is reported that；85-2 launch a new product。$r$, $r${"blanks": [{"answers": ["is reported that", "is reported"], "hint": "85-1", "points": 1}, {"answers": ["launch a new product", "release a new product"], "hint": "85-2", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$3b7af1c193494a8a6fa9337bbdc3d9011020667f094620e211b73082f4cff8c6$r$, now() + (84 * interval '1 second'), now() + (84 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3b7af1c193494a8a6fa9337bbdc3d9011020667f094620e211b73082f4cff8c6$r$);

-- Q86
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 L7-L9+Review3；LIVE 5/5~6/16；英文字彙中級 III-10~III-13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$蘋果執行長 Tim Cook 表示，很抱歉他們讓果粉(Apple fans)久等了，但他保證 Vision Pro 是值得等待的。
Tim Cook, the CEO of Apple Inc., states that they are sorry for (86-1) ＿＿＿＿ for so long but he promises that Vision Pro is (86-2) ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：86-1 keeping Apple fans waiting；86-2 worth waiting for。$r$, $r${"blanks": [{"answers": ["keeping Apple fans waiting"], "hint": "86-1", "points": 1}, {"answers": ["worth waiting for", "worth the wait"], "hint": "86-2", "points": 1}], "paperNumber": "111-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$f9178e73daac97840b7d37b5057aa03d69dba910472d5edbd9a04db4fa243891$r$, now() + (85 * interval '1 second'), now() + (85 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f9178e73daac97840b7d37b5057aa03d69dba910472d5edbd9a04db4fa243891$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5c95edbfcfa46fe37e632d63b508309ea7f7b61e2a399916e86dd06e705c2508$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3ce6f62f77a4b324c0045eb1f0bb38170782006f21c9117b65c542e9edb66bf5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$63d38407389625b7a45a94f688eef5c6df32bd1e625568b7d192210e78f68b08$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0f11ee65cc5232291e78d26bd58a9e4ddd1d657c3fe583eb8d81df92a501bd0a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$32ff766a65ab21be14881a74f101a3bb513a4ad1692a07a8a0a968fd1e36844d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$152d0fcc2f45c260d7919d63e2e06fde160b82facba41647fe446679a3364d43$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$878a8d82cb5f2ee6fc2a36fac111ece08f9b8f3ba645d67c3dcbb126e045e750$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e841d81eb80aec53073e5662e33048f7099c7c982c3bc77bb2cf2d6205e1ad8b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae1f5e653e1c0c77c2101e707c62650f07b761b05a563e789c53e83865860004$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b907aef978ffd094f6fe0bbaedde4ac2062365de5a0775438ed4d4cb7e2c80a0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a7bb90333203c1ef515ac8dc140997708b1fccac8d385d525ff53a8432b92b7b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6b001bfccaa14843828de1f8cf04cc38ab3cdb3cfd7dac20cae7434d95f78424$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d86000eec2633f1205b1746b62503a202ac49c6c307a03f2c2f1acce1a9f1256$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d098b5ec22ef56063069488f0b51ab58e54b60bf93b7f531ce46713e3196f792$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$188e94e487c8ea01a2cc4f1fe9ceebf35d35660561d1260b2f7dbd4a37e998b3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f7e45f557281894a9b4ba0b5313786c44a1908a00f237ae8454f171b07ad97a7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6f96274d7b28f00c3f9369c189daa301ea63b0b4650dfaca0b203544e1eab199$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$61777df1f74a779b0be1a668fefeb7f2f1a2165af9be8ace0737201210fbfa9d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3cc76b36b7b13eda8bdaa90c7743d2ef92128a3080edb2d21ba0b6db7ab386f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7b0b63a8e28c187ef341b3d782f44055b03fc840ee52a53c8c503f06b86b9897$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4079238770463a5372e54f8164e23701c61f0955f4dfd99b920ad8e09ba19911$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$55a5c2bb14b979c5f503296a4cb46288971d72df687e28b2c4b624030c5d6849$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dd9730250e7d07472e3e723ccd642ffd5157047e4dd12318d933d96dc76bb102$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$24e94494e2404282a4f9a543143ff3d0435011be891682aabe20547f822fd8d5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9042aef116afbe559b10adf3523f4d9f77ce1651b1131567f7c2d440a61e498e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$80ad6e7b3d86c03aa91b433fc527f6291b08f69cfde9933d7273c5f3cd239d95$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cef62ce69c5abf380bd632a6da0b6b1f54ba6cec44718266a5438f9ca4f33514$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d6c205da6a02aa79792da572553ca5b0b39c6165692f954a00246284eafe3d5d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3c029977cc62e484d49f5df4ddf15f9d3f277be68b8694cab4c423e24255e06a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$af0121f1ad444c6beeb7c1400ebc020220884989339d5f479b0910f46d77cf1a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ae6c662abd77f613f8e42bf44cdc07e9fb824b69fbe360b4f315fd38d2f0442$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0711857fb994f274fcd4e3fd199660e518b5b9de9b518c9d7deaf32f3f643160$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d5156533f25870146dad77d2c2d35d2af5ffa5ec91f01ff80d22f5fe2fb3a577$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb7de8d2193012fcd14e1e401f035ca80799ce1d95684081b93f4a1fcd451a7a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$258182dd0077faea57fd8f5f4b8ee8d20f99660c58fbac8e6652cda0fe5c4fa3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cc54ca41c1cd8e0a1e7aa571370e85b836efefd632784eccec16c366e375edf1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$975292cf9f5da1e92d70f88b21c2cf36a32fbce9eaed7dcd356edacc8be87420$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$47f8bda16240a7bf74a87de7623a3fb27a67d29621a196d93102af078632055c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$785df48a6fc87c0034edcab063e482f3990f8c86ee549ddbf275bb6c7a496bd5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9a98e427eca026eda0ec40bd53a89070c19cf2f4082289eff4e57d0a602e5bc5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6d8beb9a38e66519ff8c6bffc8dc0b76843e24015a6f75ee46eef00614597f68$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ddb68a3440dca50549f210a1dc247dceb939f5ae5017a72bfdb998c5acf085ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2be8abc28f5a1b3643559286d789f629d306df5f4a8551f820c3c5bef60fb4eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b9c5d6b3aa4f6c7e8525073e8072920c961f87865e01a7fb91ed451597cdf0a6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6e3ce820b5bab33cd5f3c9b578877b5b3e842e384105adbaab655ce29a31029e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d595aae63603d9d4c4b4ad90df4878397de18ee143f324cf7e7d7d8ccb101848$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42623028c3fc995e746e139b65d1b581ddb3bd11c132c22414a392e5a39c7a37$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2771522ee0d2ba301102f847bcd355b12f9aa665cf533f63c59347f210468c87$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$020dc3ea367d601e91caef43620141dbc1d46d4eccbfa31bd64a25ee0646beae$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e6f92efa4e98fdd71b0fcc08a73e65b499d76de8df57724c9f27e0aaa73cb1c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$337c2e3f26dd9440fda90403b8141added453738c5fd1eca2705b4836969e897$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c1ce01757cd1f3e0d24b67f1bb21d8cc447c3ca4b23f8d86e387c03258100080$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9680fc0b4f9881711bb2c806907ccfc823f59e0cb97f17a0d509fff0b0703cc6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$321a86b10f125935b04f163c9a7d8ad72c2a68f7e7b245b47189198e4b5d4bcf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bde26ed2bceeb9d75b8e1a7e2162687caa32e5656d27075cd4ceb5fa1a855007$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8477f677138d5dbd6371edf86c2a1fe575bb5c8a94eed0be582311ef720ffc92$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$972c3bb47f717e386d55aca9219555ff8247a397a34b845ffdb150758fcfa9d8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7be30af220c2f54f4bc413c8e1000949954b937a9c955d21568756fdc774d9cd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ed35d6b23ef55e12c4871244021c1460c2f104629ce6f4c7558e8c06c2b0ff44$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1f0904838756d9054ab5a646bb7320d42670970834113834b8125b83b5e100f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ecf3f754cbe5d83140562fcfe92ec28742fc2ac4df1656d991e0b671980d6859$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9bd53e8cd4688d42ff233ee763c534355a3ef6e50194748116777dded1c1a783$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99d50186cd350294789545673d0e17fe6e060ad56ee0e74c7b1f3ac0846a94bf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1791ac88bed0d636347480d2cf772617ff6199df5b6918c2d398478c9d71dbe8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$199ab5ad57225ae2a850627ab76f869b997a4fe23b4ee4088169de2198b51c64$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$795fadd5773186933429c62a1420b40671b6599633d9a3657bf538e08cf04701$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8a8002b3fcb7f1829713f3051e6b6d32294ca6ca97eba3dae710a0f9a1b0db8b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$259280b8265d505d162aa372344dc942a7c9fb066c11e58e61169fc752636d79$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d73f882aa1afb661f6caa6c0654f1e5a3ed0e9824a805126df259ff2567b1ce0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$09ceb1726eecbcce55b22633ab937d628ee9c7423b354fcc8a1baa6de5124427$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d868655834d7126d3cb070d7ad14efafc8341878b59996107e8394ced9e8af00$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$00d5e00e0a2284c19f106bd3bda170000ef986217b43bd8f3fa9195481eda6f4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$35c1aa8dd9083eb67d4f4ff934796000751399b26a7ac784df08f0fdfb08c9d5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$accf1c8c2a060ea0df3c134ad72493de2707b2acd9e3078cfc695f505390174c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c2774f13f977ea49c6c254712514844de35a663b6fde0abd0feee07fe87e8688$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d9677e03ba06f63212bb56abdedab5fa346276dd2e8ea39dc997b9cf512fb34d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b50560780480cfc0774a6a781a1b49300cac9106644ce8598d09e48046ceba0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d0cb61d15fbd595966690e3ba0dc564cb85cf6f18440c573fe2066215b58cdf5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$308ff3ffd784e16bff229e80e72d2bcb88008ce0e5f6a6e295a0761b00a1b237$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1aa3205119d0a14af8411f0e08554e4ce54e1419c41abe9694ee264ff0142d52$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bb53011b26a9d6d5f18a25903a81d88d49fff59f3dc37c4e627a2a0d23112e70$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$359561394adb9b420e19a42a8f81595b297abcb9fd99be49368c782fd0f42268$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$679fd2b74de1ff356a54f10146f7aed91811282b3dccfd3908d6cc1844df4736$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1be2a488419bd36f5ce4db4f4de5428ffab6ee01ddaf68ebf377829cf2742b5b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3b7af1c193494a8a6fa9337bbdc3d9011020667f094620e211b73082f4cff8c6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$003d2b5c-8fcc-47a6-bc2c-306e197ba886$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:015c0f69-dd8c-4776-801a-7b9cd8b49bf2", "source": "minglun-111-2-final"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f9178e73daac97840b7d37b5057aa03d69dba910472d5edbd9a04db4fa243891$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5c95edbfcfa46fe37e632d63b508309ea7f7b61e2a399916e86dd06e705c2508$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3ce6f62f77a4b324c0045eb1f0bb38170782006f21c9117b65c542e9edb66bf5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$63d38407389625b7a45a94f688eef5c6df32bd1e625568b7d192210e78f68b08$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0f11ee65cc5232291e78d26bd58a9e4ddd1d657c3fe583eb8d81df92a501bd0a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$32ff766a65ab21be14881a74f101a3bb513a4ad1692a07a8a0a968fd1e36844d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$152d0fcc2f45c260d7919d63e2e06fde160b82facba41647fe446679a3364d43$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$878a8d82cb5f2ee6fc2a36fac111ece08f9b8f3ba645d67c3dcbb126e045e750$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e841d81eb80aec53073e5662e33048f7099c7c982c3bc77bb2cf2d6205e1ad8b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae1f5e653e1c0c77c2101e707c62650f07b761b05a563e789c53e83865860004$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b907aef978ffd094f6fe0bbaedde4ac2062365de5a0775438ed4d4cb7e2c80a0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a7bb90333203c1ef515ac8dc140997708b1fccac8d385d525ff53a8432b92b7b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6b001bfccaa14843828de1f8cf04cc38ab3cdb3cfd7dac20cae7434d95f78424$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d86000eec2633f1205b1746b62503a202ac49c6c307a03f2c2f1acce1a9f1256$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d098b5ec22ef56063069488f0b51ab58e54b60bf93b7f531ce46713e3196f792$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$188e94e487c8ea01a2cc4f1fe9ceebf35d35660561d1260b2f7dbd4a37e998b3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f7e45f557281894a9b4ba0b5313786c44a1908a00f237ae8454f171b07ad97a7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6f96274d7b28f00c3f9369c189daa301ea63b0b4650dfaca0b203544e1eab199$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$61777df1f74a779b0be1a668fefeb7f2f1a2165af9be8ace0737201210fbfa9d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3cc76b36b7b13eda8bdaa90c7743d2ef92128a3080edb2d21ba0b6db7ab386f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7b0b63a8e28c187ef341b3d782f44055b03fc840ee52a53c8c503f06b86b9897$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4079238770463a5372e54f8164e23701c61f0955f4dfd99b920ad8e09ba19911$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$55a5c2bb14b979c5f503296a4cb46288971d72df687e28b2c4b624030c5d6849$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dd9730250e7d07472e3e723ccd642ffd5157047e4dd12318d933d96dc76bb102$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$24e94494e2404282a4f9a543143ff3d0435011be891682aabe20547f822fd8d5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9042aef116afbe559b10adf3523f4d9f77ce1651b1131567f7c2d440a61e498e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$80ad6e7b3d86c03aa91b433fc527f6291b08f69cfde9933d7273c5f3cd239d95$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cef62ce69c5abf380bd632a6da0b6b1f54ba6cec44718266a5438f9ca4f33514$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d6c205da6a02aa79792da572553ca5b0b39c6165692f954a00246284eafe3d5d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3c029977cc62e484d49f5df4ddf15f9d3f277be68b8694cab4c423e24255e06a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$af0121f1ad444c6beeb7c1400ebc020220884989339d5f479b0910f46d77cf1a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ae6c662abd77f613f8e42bf44cdc07e9fb824b69fbe360b4f315fd38d2f0442$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0711857fb994f274fcd4e3fd199660e518b5b9de9b518c9d7deaf32f3f643160$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d5156533f25870146dad77d2c2d35d2af5ffa5ec91f01ff80d22f5fe2fb3a577$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb7de8d2193012fcd14e1e401f035ca80799ce1d95684081b93f4a1fcd451a7a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$258182dd0077faea57fd8f5f4b8ee8d20f99660c58fbac8e6652cda0fe5c4fa3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cc54ca41c1cd8e0a1e7aa571370e85b836efefd632784eccec16c366e375edf1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$975292cf9f5da1e92d70f88b21c2cf36a32fbce9eaed7dcd356edacc8be87420$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$47f8bda16240a7bf74a87de7623a3fb27a67d29621a196d93102af078632055c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$785df48a6fc87c0034edcab063e482f3990f8c86ee549ddbf275bb6c7a496bd5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9a98e427eca026eda0ec40bd53a89070c19cf2f4082289eff4e57d0a602e5bc5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6d8beb9a38e66519ff8c6bffc8dc0b76843e24015a6f75ee46eef00614597f68$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ddb68a3440dca50549f210a1dc247dceb939f5ae5017a72bfdb998c5acf085ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2be8abc28f5a1b3643559286d789f629d306df5f4a8551f820c3c5bef60fb4eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b9c5d6b3aa4f6c7e8525073e8072920c961f87865e01a7fb91ed451597cdf0a6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6e3ce820b5bab33cd5f3c9b578877b5b3e842e384105adbaab655ce29a31029e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d595aae63603d9d4c4b4ad90df4878397de18ee143f324cf7e7d7d8ccb101848$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42623028c3fc995e746e139b65d1b581ddb3bd11c132c22414a392e5a39c7a37$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2771522ee0d2ba301102f847bcd355b12f9aa665cf533f63c59347f210468c87$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$020dc3ea367d601e91caef43620141dbc1d46d4eccbfa31bd64a25ee0646beae$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e6f92efa4e98fdd71b0fcc08a73e65b499d76de8df57724c9f27e0aaa73cb1c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$337c2e3f26dd9440fda90403b8141added453738c5fd1eca2705b4836969e897$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c1ce01757cd1f3e0d24b67f1bb21d8cc447c3ca4b23f8d86e387c03258100080$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9680fc0b4f9881711bb2c806907ccfc823f59e0cb97f17a0d509fff0b0703cc6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$321a86b10f125935b04f163c9a7d8ad72c2a68f7e7b245b47189198e4b5d4bcf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bde26ed2bceeb9d75b8e1a7e2162687caa32e5656d27075cd4ceb5fa1a855007$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8477f677138d5dbd6371edf86c2a1fe575bb5c8a94eed0be582311ef720ffc92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$972c3bb47f717e386d55aca9219555ff8247a397a34b845ffdb150758fcfa9d8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7be30af220c2f54f4bc413c8e1000949954b937a9c955d21568756fdc774d9cd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ed35d6b23ef55e12c4871244021c1460c2f104629ce6f4c7558e8c06c2b0ff44$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1f0904838756d9054ab5a646bb7320d42670970834113834b8125b83b5e100f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ecf3f754cbe5d83140562fcfe92ec28742fc2ac4df1656d991e0b671980d6859$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9bd53e8cd4688d42ff233ee763c534355a3ef6e50194748116777dded1c1a783$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99d50186cd350294789545673d0e17fe6e060ad56ee0e74c7b1f3ac0846a94bf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1791ac88bed0d636347480d2cf772617ff6199df5b6918c2d398478c9d71dbe8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$199ab5ad57225ae2a850627ab76f869b997a4fe23b4ee4088169de2198b51c64$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$795fadd5773186933429c62a1420b40671b6599633d9a3657bf538e08cf04701$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8a8002b3fcb7f1829713f3051e6b6d32294ca6ca97eba3dae710a0f9a1b0db8b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 68, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$259280b8265d505d162aa372344dc942a7c9fb066c11e58e61169fc752636d79$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 69, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d73f882aa1afb661f6caa6c0654f1e5a3ed0e9824a805126df259ff2567b1ce0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 70, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$09ceb1726eecbcce55b22633ab937d628ee9c7423b354fcc8a1baa6de5124427$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 71, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d868655834d7126d3cb070d7ad14efafc8341878b59996107e8394ced9e8af00$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 72, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$00d5e00e0a2284c19f106bd3bda170000ef986217b43bd8f3fa9195481eda6f4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 73, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$35c1aa8dd9083eb67d4f4ff934796000751399b26a7ac784df08f0fdfb08c9d5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 74, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$accf1c8c2a060ea0df3c134ad72493de2707b2acd9e3078cfc695f505390174c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 75, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c2774f13f977ea49c6c254712514844de35a663b6fde0abd0feee07fe87e8688$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 76, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d9677e03ba06f63212bb56abdedab5fa346276dd2e8ea39dc997b9cf512fb34d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 77, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b50560780480cfc0774a6a781a1b49300cac9106644ce8598d09e48046ceba0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 78, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d0cb61d15fbd595966690e3ba0dc564cb85cf6f18440c573fe2066215b58cdf5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 79, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$308ff3ffd784e16bff229e80e72d2bcb88008ce0e5f6a6e295a0761b00a1b237$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 80, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1aa3205119d0a14af8411f0e08554e4ce54e1419c41abe9694ee264ff0142d52$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 81, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bb53011b26a9d6d5f18a25903a81d88d49fff59f3dc37c4e627a2a0d23112e70$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 82, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$359561394adb9b420e19a42a8f81595b297abcb9fd99be49368c782fd0f42268$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 83, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$679fd2b74de1ff356a54f10146f7aed91811282b3dccfd3908d6cc1844df4736$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 84, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1be2a488419bd36f5ce4db4f4de5428ffab6ee01ddaf68ebf377829cf2742b5b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 85, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3b7af1c193494a8a6fa9337bbdc3d9011020667f094620e211b73082f4cff8c6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-2 期末考 英文$r$, $r${"paperNumber": 86, "source": "minglun-111-2-final"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f9178e73daac97840b7d37b5057aa03d69dba910472d5edbd9a04db4fa243891$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
