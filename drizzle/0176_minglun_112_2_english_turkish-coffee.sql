-- 明倫高中 112-2 第一次期中考 英文（高一，112 學年度第 2 學期，一段）：
-- 50 single-choice + 29 fill + 1 multiple + 2 translation questions.
-- Source: Wei's own paper (臺北市立明倫高級中學 112學年度 一年級第一次期中考
-- 英文科試題卷 第2學期，範圍：課本L1-L3、Review 1、Live雜誌二月Week2-4及
-- 三月Week 1，共 5 頁試題 + 答案 1 頁 + 空白 2 頁 = 8 頁 PDF）。題目、選項與
-- 題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目；答案取自 PDF
-- 第 7 頁答案表（已逐題核對：單選答案字母皆對應其選項，填充答案皆對應其題組
-- 選項銀行或拼字提示，翻譯參考答案逐字照抄答案卷）。解析僅為最簡事實：正確
-- 選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高一 下學期 第一次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The most prominent topic is the Turkish coffee integrated section (Q65-68);
-- the SQL slug is turkish-coffee. School/year/scope live only in this header
-- comment and in question metadata (provenance), never in the title.
--
-- GRADE: 1 (高一， header 一年級英文科試題卷）. Grade IS in the SQL:
-- formal_scope.grade = 1 and question_banks.grade = "1".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in this SQL:
-- formal_scope.semester = 2 (jsonb, no migration needed; /exam-hubs/available
-- already returns formalScope). Recorded also in the transcription JSONs
-- ("semester": "下學期") and transcription.md. NOT in question_banks (that
-- would need an endpoint change). 段：第一次期中考 = 一段。
--
-- SCORE: Q1-64 1 pt each (64); Q65-68 2 pts each per the key page ("65.-68 每題
-- 2 分，第 68 題錯一個答案扣 1 分") (8); Q69-80 1 pt each (12); translations
-- Q81-82 0 pts auto (maxPoints 4 each, AI-graded). target_score = 84.
-- Q68's per-wrong-answer -1 partial credit is NOT representable in the current
-- multiple scorer (all-or-nothing); stored as multiple, 2 pts, pickCount 3.
-- The paper's section weights (I 10% + II 30% + III 16% + IV 8% + V 8% +
-- VI 8% = 80% Part I; Part II 20%) are NOT converted to any other scale.
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure.
-- Nothing for Wei to upload.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 81 for Q82). now() is constant
-- inside one transaction, so without the offset all rows would tie and ORDER BY
-- created_at (the /exam-hubs/:id/questions endpoint) could return them out of
-- paper order.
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
--   Q1-10 Vocabulary: 10; Q11-40 Cloze: 30 (11-17 Derek Redmond 7, 18-20
--   sportsmanship 3, 21-30 Mammon and the Archer 10, 31-36 inflight meals 6,
--   37-40 umami 4); Q41-56 Blank-filling: 16 (41-45 Jolly Roger 5, 46-50
--   Shenkeng Old Street 5, 51-56 chinchilla 6) — INCLUDED as type "fill",
--   1 blank each, 1 pt each, with metadata.wordBank from the printed banks;
--   Q57-60 Discourse Structure: 4 (Camel and the Djinn); Q61-64 Reading
--   Comprehension: 4 (Della and Jim / The Gift of the Magi); Q65-68 Integrated:
--   4 (Turkish coffee: Q65 fill 2 pts, Q66-67 single 2 pts, Q68 multiple AEF
--   2 pts); Q69-80 Vocabulary spelling: 12 (69-72 definitions + passage,
--   73-80 sentences) — INCLUDED as type "fill", 1 blank each, 1 pt each,
--   letter hints in metadata.blanks[i].hint; Q81-82 Translation: 2 —
--   INCLUDED as type "translation", 0 pts, maxPoints 4 each, referenceAnswer
--   verbatim from the key.
-- TOTAL in this SQL: 82 questions (50 single + 29 fill + 1 multiple +
-- 2 translation), 1 hub, 1 bank. TOTAL paper questions: 82 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: all 82 key entries read from the paper's PDF p.7
-- answer page; none guessed. Q51's key entry is the two-letter code AB
-- (dense); Q68's is AEF; Q65's is the word "symbol"; Q81's three phrase
-- answers and Q82's four-segment reference answer are copied verbatim.
-- Cross-check (this generator, fail-loud): every single-choice answer letter
-- exists in that question's options; every blank-filling answer code exists
-- in its group option bank; every spelling word matches its letter hint.
-- Semantic spot-checks pass: e.g. Q1 B (permitted), Q13 C (falling), Q17 A
-- (admired), Q25 B (dropped), Q33 A (does), Q51 AB (dense), Q52 A (absorb),
-- Q57 D, Q58 C, Q59 B, Q60 A (Camel discourse), Q61 C, Q62 B, Q63 D, Q64 B,
-- Q65 symbol, Q66 D, Q67 B, Q68 AEF, Q69 strengthen, Q70 immediately,
-- Q71 succeeded, Q72 pride, Q77 distinguish, Q80 indicates.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) The answer-key page header says
-- 「112 學年度 第一學期」 while the paper header says 第2學期 — the key
-- header is a print error; semester is 2 per the paper header and the task.
-- (2) Q63 option (3) reads "Della bursts out trying over the gift Jim bought
-- her." — printed verbatim (the passage says "bursts into tears"); likely a
-- typo for "crying". (3) Q65 stem reads "showing in Turkish's life" —
-- printed verbatim. (4) Q15 option (B) is printed ",which" and Q19 option (A)
-- ",who" / (C) ",which" — leading commas kept verbatim. (5) Q27 stem reads
-- "made it to express his feelings" — printed verbatim. (6) Q28 option (C) is
-- ", it" and (D) ", which" — kept verbatim. (7) Q82's key uses "/" to mark
-- 1-pt segments; the referenceAnswer joins them into one sentence (see
-- transcription.md). (8) Q81's key gives three phrase answers with alternates
-- ("as/so", "studying/on studies"); stored joined with " / ".

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$高一 下學期 第一次段考 專屬題庫$r$, $r$臺北市立明倫高級中學 112學年度 一年級第一次期中考英文科試題卷 第2學期：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:6af2c3f2-3dcc-489e-908e-8b761afec575$r$, $r$exam$r$, $r${"examHubId": "6af2c3f2-3dcc-489e-908e-8b761afec575"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:6af2c3f2-3dcc-489e-908e-8b761afec575$r$);

-- Exam hub (published, any school, grade 1, first midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$6af2c3f2-3dcc-489e-908e-8b761afec575$r$::uuid, $r$高一 下學期 第一次段考$r$, $r$senior$r$, $r$$r$, 1, $r$第一次期中考$r$, 84, NULL, NULL, $r$published$r$, $r$高一 下學期 第一次段考：82 題（50 題單選題＋29 題填充題＋1 題多選題＋2 題翻譯），自動計分滿分 84 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "第一次期中考", "semester": 2, "chapters": ["課本 L1-L3", "Review 1", "Live雜誌二月 Week 2-4", "Live雜誌三月 Week 1"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 4920}$r$::jsonb, $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$6af2c3f2-3dcc-489e-908e-8b761afec575$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Beverage stores aren't __________ to provide plastic straws. Any violation of the new policy could result in heavy fines.$r$, $r$["proposed", "permitted", "preserved", "pursued"]$r$::jsonb, $r$["permitted"]$r$::jsonb, $r$正確答案：(B)permitted。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$4f38cda3e27ae3a189fc820447601bb658041aaf1efdd259c53e82f197b8db64$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4f38cda3e27ae3a189fc820447601bb658041aaf1efdd259c53e82f197b8db64$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$My date invited me to stay over as she had a __________ room, but I refused her, finding it awkward to stay overnight with someone I'm not familiar with.$r$, $r$["spare", "memorable", "previous", "religious"]$r$::jsonb, $r$["spare"]$r$::jsonb, $r$正確答案：(A)spare。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$e4b7175d4a939a079e1ad677b9281dbb46534c623c8261f1b49f2fab76a3e228$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e4b7175d4a939a079e1ad677b9281dbb46534c623c8261f1b49f2fab76a3e228$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Nowadays, the daily expenses in Taiwan are __________ high due to inflation that has got worse in recent years.$r$, $r$["roughly", "lushly", "mysteriously", "incredibly"]$r$::jsonb, $r$["incredibly"]$r$::jsonb, $r$正確答案：(D)incredibly。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$09b15e9b0706372e1ae2d82ec2499fdb24872d047a47148054a6fb822a1da1cf$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$09b15e9b0706372e1ae2d82ec2499fdb24872d047a47148054a6fb822a1da1cf$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Parents in Asia like to __________ about their kids' academic performance, which might cause great pressure on them.$r$, $r$["represent", "align", "boast", "declare"]$r$::jsonb, $r$["boast"]$r$::jsonb, $r$正確答案：(C)boast。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$eb86ab3e6510cdf7576c5b3bc40065b08cccf290ae4bfd0b930a241c846fcccf$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eb86ab3e6510cdf7576c5b3bc40065b08cccf290ae4bfd0b930a241c846fcccf$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$This family tradition can __________ the late 19th century, when my great grandfather moved to Taiwan from Northern China.$r$, $r$["refer to", "lead to", "add up to", "date back to"]$r$::jsonb, $r$["date back to"]$r$::jsonb, $r$正確答案：(D)date back to。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$d9e62247b30b28e812d01a885052ee037c8716a77894d574a33c73524f634b8d$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d9e62247b30b28e812d01a885052ee037c8716a77894d574a33c73524f634b8d$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$You had better check with your airline for the baggage __________ so that you won't be charged for excess weight.$r$, $r$["allowance", "inconvenience", "priority", "recipe"]$r$::jsonb, $r$["allowance"]$r$::jsonb, $r$正確答案：(A)allowance。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$7dad84feceaa43298b30f633b36ffc25dfb2b3ff3e6ac62b3b02da8b8bb91560$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7dad84feceaa43298b30f633b36ffc25dfb2b3ff3e6ac62b3b02da8b8bb91560$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Three months after the couple got married, fierce arguments started to __________ because they disagreed on many issues in life.$r$, $r$["toss", "arise", "orbit", "skip"]$r$::jsonb, $r$["arise"]$r$::jsonb, $r$正確答案：(B)arise。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$3b70e7a91773a836d1fe5ef937e7ca9700d1db3f93ee0e4788684ddc9f9e9cff$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3b70e7a91773a836d1fe5ef937e7ca9700d1db3f93ee0e4788684ddc9f9e9cff$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$That special manner of speaking is __________ to Robertson. No one would use as many difficult words in daily conversations as he does.$r$, $r$["divisible", "complicated", "portable", "peculiar"]$r$::jsonb, $r$["peculiar"]$r$::jsonb, $r$正確答案：(D)peculiar。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$9b7e6445cfa6e4e19b37de0e155fb4ff14a4834dd322373e76d4e69ec27bdea2$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b7e6445cfa6e4e19b37de0e155fb4ff14a4834dd322373e76d4e69ec27bdea2$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$When you travel in a foreign country where people speak a different language, making good use of hand __________ will make communication easier.$r$, $r$["consequences", "chambers", "contrasts", "gestures"]$r$::jsonb, $r$["gestures"]$r$::jsonb, $r$正確答案：(D)gestures。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$650e209e136f8db29b8d25e2f9baa75af00d9130980b9a292a23a899513094f4$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$650e209e136f8db29b8d25e2f9baa75af00d9130980b9a292a23a899513094f4$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The military rebels __________ that they won't launch another attack after they have made a ceasefire deal with the local government.$r$, $r$["accomplish", "distribute", "guarantee", "extend"]$r$::jsonb, $r$["guarantee"]$r$::jsonb, $r$正確答案：(C)guarantee。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$822428bc31d130a2fa83712aac9b3add716fb0e59d6e3763503fa6e5a73f778c$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$822428bc31d130a2fa83712aac9b3add716fb0e59d6e3763503fa6e5a73f778c$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
As the race began with a loud noise, everyone's eyes were on Derek Redmond, a strong competitor expected to win. After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.

As he ran the first quarter of the race, he felt very hopeful. He started running faster, feeling the goal getting closer with every step. __12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn. Thousands in the stadium watched him __13__ to the ground. __14__ this challenge, Redmond's spirit remained unbroken. Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement. Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.

This event went beyond just a race, symbolizing true sportsmanship and determination. The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.

After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.$r$, $r$["because", "as", "refer to", "due to"]$r$::jsonb, $r$["due to"]$r$::jsonb, $r$正確答案：(D)due to。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "11-17"}$r$::jsonb, $r$b0f918a6c9e5f9f6c79c66d2fff86aba49a3ba9ba35b3d29d9c340ac77cb020b$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b0f918a6c9e5f9f6c79c66d2fff86aba49a3ba9ba35b3d29d9c340ac77cb020b$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
As the race began with a loud noise, everyone's eyes were on Derek Redmond, a strong competitor expected to win. After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.

As he ran the first quarter of the race, he felt very hopeful. He started running faster, feeling the goal getting closer with every step. __12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn. Thousands in the stadium watched him __13__ to the ground. __14__ this challenge, Redmond's spirit remained unbroken. Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement. Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.

This event went beyond just a race, symbolizing true sportsmanship and determination. The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.

__12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn.$r$, $r$["Therefore", "However", "Moreover", "Otherwise"]$r$::jsonb, $r$["However"]$r$::jsonb, $r$正確答案：(B)However。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "11-17"}$r$::jsonb, $r$b5ffd4e6389fd8b329227fadc04454b342b1e39a32b9a03b02bd1e0cafe3f53e$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b5ffd4e6389fd8b329227fadc04454b342b1e39a32b9a03b02bd1e0cafe3f53e$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
As the race began with a loud noise, everyone's eyes were on Derek Redmond, a strong competitor expected to win. After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.

As he ran the first quarter of the race, he felt very hopeful. He started running faster, feeling the goal getting closer with every step. __12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn. Thousands in the stadium watched him __13__ to the ground. __14__ this challenge, Redmond's spirit remained unbroken. Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement. Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.

This event went beyond just a race, symbolizing true sportsmanship and determination. The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.

Thousands in the stadium watched him __13__ to the ground.$r$, $r$["fell", "full", "falling", "filled"]$r$::jsonb, $r$["falling"]$r$::jsonb, $r$正確答案：(C)falling。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "11-17"}$r$::jsonb, $r$c9034e28bb0dde821a6c1765d2ee3f5980cd126a4b57c2a6f632832346740ce5$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c9034e28bb0dde821a6c1765d2ee3f5980cd126a4b57c2a6f632832346740ce5$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
As the race began with a loud noise, everyone's eyes were on Derek Redmond, a strong competitor expected to win. After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.

As he ran the first quarter of the race, he felt very hopeful. He started running faster, feeling the goal getting closer with every step. __12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn. Thousands in the stadium watched him __13__ to the ground. __14__ this challenge, Redmond's spirit remained unbroken. Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement. Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.

This event went beyond just a race, symbolizing true sportsmanship and determination. The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.

__14__ this challenge, Redmond's spirit remained unbroken.$r$, $r$["As to", "But for", "In spite of", "In regard to"]$r$::jsonb, $r$["In spite of"]$r$::jsonb, $r$正確答案：(C)In spite of。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "11-17"}$r$::jsonb, $r$3993670a5bfff0c19b9582d4400b7647eeede57da2f711c8aac7278c82f502ea$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3993670a5bfff0c19b9582d4400b7647eeede57da2f711c8aac7278c82f502ea$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
As the race began with a loud noise, everyone's eyes were on Derek Redmond, a strong competitor expected to win. After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.

As he ran the first quarter of the race, he felt very hopeful. He started running faster, feeling the goal getting closer with every step. __12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn. Thousands in the stadium watched him __13__ to the ground. __14__ this challenge, Redmond's spirit remained unbroken. Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement. Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.

This event went beyond just a race, symbolizing true sportsmanship and determination. The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.

Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement.$r$, $r$["that", ",which", "where", "what"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(A)that。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "11-17"}$r$::jsonb, $r$231b259bce15795a62cc9d92161fcc623eaa7902c3c088d57c12025383ccc24e$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$231b259bce15795a62cc9d92161fcc623eaa7902c3c088d57c12025383ccc24e$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
As the race began with a loud noise, everyone's eyes were on Derek Redmond, a strong competitor expected to win. After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.

As he ran the first quarter of the race, he felt very hopeful. He started running faster, feeling the goal getting closer with every step. __12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn. Thousands in the stadium watched him __13__ to the ground. __14__ this challenge, Redmond's spirit remained unbroken. Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement. Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.

This event went beyond just a race, symbolizing true sportsmanship and determination. The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.

Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.$r$, $r$["engaged", "normal", "painful", "emotional"]$r$::jsonb, $r$["emotional"]$r$::jsonb, $r$正確答案：(D)emotional。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "11-17"}$r$::jsonb, $r$bab99c67c866fa4c66b3d58dc6d09ee95d1166585c5883e4df81a987c9e8c334$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bab99c67c866fa4c66b3d58dc6d09ee95d1166585c5883e4df81a987c9e8c334$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
As the race began with a loud noise, everyone's eyes were on Derek Redmond, a strong competitor expected to win. After a forced absence from the previous Olympics __11__ injury, Redmond was eager to demonstrate his talent and dedication.

As he ran the first quarter of the race, he felt very hopeful. He started running faster, feeling the goal getting closer with every step. __12__, at the 100-meter mark, he felt a sharp pain in his leg—his right hamstring was torn. Thousands in the stadium watched him __13__ to the ground. __14__ this challenge, Redmond's spirit remained unbroken. Determined to finish the thing __15__ he started, he kept going despite the pain, supported by his father's encouragement. Finally, they reached the finish line together, displaying determination and affection in challenging circumstances, deeply impacting the __16__ spectators.

This event went beyond just a race, symbolizing true sportsmanship and determination. The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.

The world __17__ not the win, but Redmond's refusal to give up in the face of tough challenges.$r$, $r$["admired", "affected", "compared", "explained"]$r$::jsonb, $r$["admired"]$r$::jsonb, $r$正確答案：(A)admired。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "11-17"}$r$::jsonb, $r$82cabb06f64539cee478d03ecca060eb949ceff0003d10c58ae07fc179db3a14$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$82cabb06f64539cee478d03ecca060eb949ceff0003d10c58ae07fc179db3a14$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-20 題】
In the world of sports, there is something more important than just winning: sportsmanship. It's about fairness, respect, and honesty, which are crucial both on and off the field.

Sportsmanship is not just about following the rules; it is also about treating opponents with respect, __18__ the result. It is about being kind when you win and handling losses with humility.

Sportsmanship creates a sense of friendship among players, __19__ respect and admiration grow.

A key part of sportsmanship is __20__ play. It means competing honestly, following the rules, and respecting the decisions made by referees. It ensures that the result of a game is based on skill and effort, not cheating.

Sportsmanship is not just about following the rules; it is also about treating opponents with respect, __18__ the result.$r$, $r$["regardless of", "because of", "instead of", "in contrast"]$r$::jsonb, $r$["regardless of"]$r$::jsonb, $r$正確答案：(A)regardless of。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "18-20"}$r$::jsonb, $r$9e4fb584f605f123c5de8e23573433d2e787408950fea50dadd40db9995425f1$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9e4fb584f605f123c5de8e23573433d2e787408950fea50dadd40db9995425f1$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-20 題】
In the world of sports, there is something more important than just winning: sportsmanship. It's about fairness, respect, and honesty, which are crucial both on and off the field.

Sportsmanship is not just about following the rules; it is also about treating opponents with respect, __18__ the result. It is about being kind when you win and handling losses with humility.

Sportsmanship creates a sense of friendship among players, __19__ respect and admiration grow.

A key part of sportsmanship is __20__ play. It means competing honestly, following the rules, and respecting the decisions made by referees. It ensures that the result of a game is based on skill and effort, not cheating.

Sportsmanship creates a sense of friendship among players, __19__ respect and admiration grow.$r$, $r$[",who", ",where", ",which", "what"]$r$::jsonb, $r$[",where"]$r$::jsonb, $r$正確答案：(B),where。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "18-20"}$r$::jsonb, $r$90983a6826b5db1db5b63a8aee59a506d0f0862735825bb1a93003e76d07fb77$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$90983a6826b5db1db5b63a8aee59a506d0f0862735825bb1a93003e76d07fb77$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-20 題】
In the world of sports, there is something more important than just winning: sportsmanship. It's about fairness, respect, and honesty, which are crucial both on and off the field.

Sportsmanship is not just about following the rules; it is also about treating opponents with respect, __18__ the result. It is about being kind when you win and handling losses with humility.

Sportsmanship creates a sense of friendship among players, __19__ respect and admiration grow.

A key part of sportsmanship is __20__ play. It means competing honestly, following the rules, and respecting the decisions made by referees. It ensures that the result of a game is based on skill and effort, not cheating.

A key part of sportsmanship is __20__ play.$r$, $r$["competitive", "meaningful", "responsible", "fair"]$r$::jsonb, $r$["fair"]$r$::jsonb, $r$正確答案：(D)fair。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "18-20"}$r$::jsonb, $r$f5c2f122bb76901c350950c75268771b1f3918adbcb6b1da1e65ab83ece91ef9$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f5c2f122bb76901c350950c75268771b1f3918adbcb6b1da1e65ab83ece91ef9$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

It may have something to do with a person's life experience, values and __21__ they were raised.$r$, $r$["what", "how", "which", "whom"]$r$::jsonb, $r$["how"]$r$::jsonb, $r$正確答案：(B)how。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$75456be8bc0e58bb0833a3e9e6f73c01c715b4a2ef944375faf16555a67effe8$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$75456be8bc0e58bb0833a3e9e6f73c01c715b4a2ef944375faf16555a67effe8$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

A millionaire Anthony had a dispute with his son Richard about __22__ money could buy time.$r$, $r$["that", "which", "how", "whether"]$r$::jsonb, $r$["whether"]$r$::jsonb, $r$正確答案：(D)whether。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$cb0b32c7cdeafe7d22ab7958bdbf3a72cbe5887d0a060b567409b416965643f4$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb0b32c7cdeafe7d22ab7958bdbf3a72cbe5887d0a060b567409b416965643f4$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love.$r$, $r$["had", "been having", "had in", "been in"]$r$::jsonb, $r$["been in"]$r$::jsonb, $r$正確答案：(D)been in。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$575af991ae22ce82b2164c1827d969c276e65e4f3de268181f175044a9b3e814$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$575af991ae22ce82b2164c1827d969c276e65e4f3de268181f175044a9b3e814$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement.$r$, $r$["to", "of", "with", "for"]$r$::jsonb, $r$["to"]$r$::jsonb, $r$正確答案：(A)to。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$210744df50d4377075387ef273534351903f1e24bb06173734cf12854a42917b$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$210744df50d4377075387ef273534351903f1e24bb06173734cf12854a42917b$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck.$r$, $r$["obtained", "dropped", "measured", "purchased"]$r$::jsonb, $r$["dropped"]$r$::jsonb, $r$正確答案：(B)dropped。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$6ab1c54bac9ab98c3fde5d87d0e747d3a8d14f83391f014ed8b73880596f127a$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6ab1c54bac9ab98c3fde5d87d0e747d3a8d14f83391f014ed8b73880596f127a$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

After he spent time finding the lost ring, their cab was __26__ by a traffic jam.$r$, $r$["run over", "bumped into", "cut off", "called off"]$r$::jsonb, $r$["cut off"]$r$::jsonb, $r$正確答案：(C)cut off。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$1b8b5af104530f1ba4597d7ebeaca1ca8db5844b6315e6905d9a86a1396e6090$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1b8b5af104530f1ba4597d7ebeaca1ca8db5844b6315e6905d9a86a1396e6090$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved.$r$, $r$["that", "which", "what", "how"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(A)that。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$c2ad601ddda5d898ccf67836096150bfde4b764763ed74c23165ea341a1e91b4$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c2ad601ddda5d898ccf67836096150bfde4b764763ed74c23165ea341a1e91b4$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint.$r$, $r$["that", "which", ", it", ", which"]$r$::jsonb, $r$[", which"]$r$::jsonb, $r$正確答案：(D), which。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$e4d04628daf95874a670964413a1a6a8cec4426ed938736d31f348b04e5a20af$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e4d04628daf95874a670964413a1a6a8cec4426ed938736d31f348b04e5a20af$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

__29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam.$r$, $r$["Furthermore", "Nevertheless", "For example", "Therefore"]$r$::jsonb, $r$["Nevertheless"]$r$::jsonb, $r$正確答案：(B)Nevertheless。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$bdc55977a5bf3bac92b391943804f174906e0a21ba7cd376ea365c4ddf34bb0b$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bdc55977a5bf3bac92b391943804f174906e0a21ba7cd376ea365c4ddf34bb0b$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
The belief that money makes the mare go varies from person to person. It may have something to do with a person's life experience, values and __21__ they were raised. In the story Mammon and the Archer, written by O. Henry, a millionaire Anthony had a dispute with his son Richard about __22__ money could buy time. Richard had __23__ a bad mood recently, for he was in love with a girl, but had had no chance to declare his love. Anthony told him that money could be the solution __24__ all his troubles despite Richard's disagreement. When Richard and the girl were on their way to a theater in a cab, he accidentally __25__ a ring which his aunt gave him for good luck. After he spent time finding the lost ring, their cab was __26__ by a traffic jam. It was during this traffic jam __27__ Richard showed the girl his ring and made it to express his feelings and propose to his beloved. At this point, it seemed that love beat money in terms of solving issues __28__ favored the son's viewpoint. __29__, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'

Nevertheless, by the end of the story, an unexpected man showed up at their house and reported __30__ he had paid the drivers and policemen to create the traffic jam. Then, the question goes, 'Was it love or money that solved troubles?'$r$, $r$["how much", "how often", "how long", "how far"]$r$::jsonb, $r$["how much"]$r$::jsonb, $r$正確答案：(A)how much。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "21-30"}$r$::jsonb, $r$4e7b6c431f00b4ce11c14ac102f45346cceb9515fcdd29c6def3c4394d496ed3$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e7b6c431f00b4ce11c14ac102f45346cceb9515fcdd29c6def3c4394d496ed3$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-36 題】
Do you enjoy inflight meals served inside the plane? Most of us would shake our heads and disapprove. Then, have you ever wondered __31__ airplane food tastes so bad? Research has shown that there are actual scientific reasons behind it. On account of the lower humidity and air pressure at high altitudes, your tongue is not as sensitive __32__ it is on the ground. In addition, your nose can become so blocked that it cannot help you differentiate one taste from another like it normally __33__. And your tongue and nose are not the only problems! __34__, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste. Many airlines have thought of __36__ solutions as applying more spices to their meals or providing passengers with nasal sprays to clear their noses. The airlines are trying, so if you don't enjoy your in-flight meal, remember it's not entirely their fault!

Then, have you ever wondered __31__ airplane food tastes so bad?$r$, $r$["that", "if", "why", "how"]$r$::jsonb, $r$["why"]$r$::jsonb, $r$正確答案：(C)why。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "31-36"}$r$::jsonb, $r$4938f21dd8b7d570a95d503eed4d967dab8145bea0701a56b3d73ef109ceaf4f$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4938f21dd8b7d570a95d503eed4d967dab8145bea0701a56b3d73ef109ceaf4f$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-36 題】
Do you enjoy inflight meals served inside the plane? Most of us would shake our heads and disapprove. Then, have you ever wondered __31__ airplane food tastes so bad? Research has shown that there are actual scientific reasons behind it. On account of the lower humidity and air pressure at high altitudes, your tongue is not as sensitive __32__ it is on the ground. In addition, your nose can become so blocked that it cannot help you differentiate one taste from another like it normally __33__. And your tongue and nose are not the only problems! __34__, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste. Many airlines have thought of __36__ solutions as applying more spices to their meals or providing passengers with nasal sprays to clear their noses. The airlines are trying, so if you don't enjoy your in-flight meal, remember it's not entirely their fault!

On account of the lower humidity and air pressure at high altitudes, your tongue is not as sensitive __32__ it is on the ground.$r$, $r$["to", "as", "for", "into"]$r$::jsonb, $r$["as"]$r$::jsonb, $r$正確答案：(B)as。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "31-36"}$r$::jsonb, $r$164acbe6d67683b46aa772968bdc4a0216a3a29ae94b59d10b17313ec782e599$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$164acbe6d67683b46aa772968bdc4a0216a3a29ae94b59d10b17313ec782e599$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-36 題】
Do you enjoy inflight meals served inside the plane? Most of us would shake our heads and disapprove. Then, have you ever wondered __31__ airplane food tastes so bad? Research has shown that there are actual scientific reasons behind it. On account of the lower humidity and air pressure at high altitudes, your tongue is not as sensitive __32__ it is on the ground. In addition, your nose can become so blocked that it cannot help you differentiate one taste from another like it normally __33__. And your tongue and nose are not the only problems! __34__, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste. Many airlines have thought of __36__ solutions as applying more spices to their meals or providing passengers with nasal sprays to clear their noses. The airlines are trying, so if you don't enjoy your in-flight meal, remember it's not entirely their fault!

In addition, your nose can become so blocked that it cannot help you differentiate one taste from another like it normally __33__.$r$, $r$["does", "is", "will", "has"]$r$::jsonb, $r$["does"]$r$::jsonb, $r$正確答案：(A)does。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "31-36"}$r$::jsonb, $r$31656a4d77cece21f97dfa75b6628851d311b28dc392febcd1b3af9b29cef772$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31656a4d77cece21f97dfa75b6628851d311b28dc392febcd1b3af9b29cef772$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-36 題】
Do you enjoy inflight meals served inside the plane? Most of us would shake our heads and disapprove. Then, have you ever wondered __31__ airplane food tastes so bad? Research has shown that there are actual scientific reasons behind it. On account of the lower humidity and air pressure at high altitudes, your tongue is not as sensitive __32__ it is on the ground. In addition, your nose can become so blocked that it cannot help you differentiate one taste from another like it normally __33__. And your tongue and nose are not the only problems! __34__, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste. Many airlines have thought of __36__ solutions as applying more spices to their meals or providing passengers with nasal sprays to clear their noses. The airlines are trying, so if you don't enjoy your in-flight meal, remember it's not entirely their fault!

__34__, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste.$r$, $r$["For a start", "In fact", "As a result", "All of a sudden"]$r$::jsonb, $r$["In fact"]$r$::jsonb, $r$正確答案：(B)In fact。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "31-36"}$r$::jsonb, $r$47278d94d49163ab905e585ff2a55a8a6cec92d878cd3f0c8b16621ab38aa72f$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$47278d94d49163ab905e585ff2a55a8a6cec92d878cd3f0c8b16621ab38aa72f$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-36 題】
Do you enjoy inflight meals served inside the plane? Most of us would shake our heads and disapprove. Then, have you ever wondered __31__ airplane food tastes so bad? Research has shown that there are actual scientific reasons behind it. On account of the lower humidity and air pressure at high altitudes, your tongue is not as sensitive __32__ it is on the ground. In addition, your nose can become so blocked that it cannot help you differentiate one taste from another like it normally __33__. And your tongue and nose are not the only problems! __34__, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste. Many airlines have thought of __36__ solutions as applying more spices to their meals or providing passengers with nasal sprays to clear their noses. The airlines are trying, so if you don't enjoy your in-flight meal, remember it's not entirely their fault!

In fact, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste.$r$, $r$["provide", "direct", "assure", "distract"]$r$::jsonb, $r$["distract"]$r$::jsonb, $r$正確答案：(D)distract。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "31-36"}$r$::jsonb, $r$c10ff1f4970ec578b81835720066c1e3ecb348bd1aab21cfa71bfc9f89eadfad$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c10ff1f4970ec578b81835720066c1e3ecb348bd1aab21cfa71bfc9f89eadfad$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-36 題】
Do you enjoy inflight meals served inside the plane? Most of us would shake our heads and disapprove. Then, have you ever wondered __31__ airplane food tastes so bad? Research has shown that there are actual scientific reasons behind it. On account of the lower humidity and air pressure at high altitudes, your tongue is not as sensitive __32__ it is on the ground. In addition, your nose can become so blocked that it cannot help you differentiate one taste from another like it normally __33__. And your tongue and nose are not the only problems! __34__, even the noisy environment of an airplane can __35__ you from your meal and affect your sense of taste. Many airlines have thought of __36__ solutions as applying more spices to their meals or providing passengers with nasal sprays to clear their noses. The airlines are trying, so if you don't enjoy your in-flight meal, remember it's not entirely their fault!

Many airlines have thought of __36__ solutions as applying more spices to their meals or providing passengers with nasal sprays to clear their noses.$r$, $r$["as", "like", "such", "by"]$r$::jsonb, $r$["such"]$r$::jsonb, $r$正確答案：(C)such。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "31-36"}$r$::jsonb, $r$ac9589d6bc22b0c6500b3cc40e3afe551c1dd2809eb6193dc4ce0bea4d18aee4$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ac9589d6bc22b0c6500b3cc40e3afe551c1dd2809eb6193dc4ce0bea4d18aee4$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
In the past, scientists thought there were only four main tastes: sweet, salty, sour, and bitter. However, studies now show that there is a fifth taste, called umami. Humans have known and loved foods with the umami __37__ for thousands of years. Foods like mushrooms, soy sauce, and cheese are umami-rich. Umami was first identified scientifically by Japanese professor Kikunae Ikeda in 1908. Ikeda found that the taste of fish and seaweed soup was __38__ other dishes. It couldn't be described as sweet, salty, sour, or bitter, so he came up with the idea that there must be a fifth taste. His tests accurately identified something called glutamate that was responsible for umami. So what ingredients can make your meals richer in umami? Try adding tomatoes, which are high in umami, __39__ hot soup. Also look out for pasta recipes that include Parmesan cheese. The result will leave a very __40__ taste in your mouth. Umami has always been in our foods, but now that you know about it, you may enjoy it even more!

Humans have known and loved foods with the umami __37__ for thousands of years.$r$, $r$["recipe", "flavor", "ingredient", "topping"]$r$::jsonb, $r$["flavor"]$r$::jsonb, $r$正確答案：(B)flavor。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "37-40"}$r$::jsonb, $r$5c0c7f7a93f589349ae810fcf6745530971612a88c88fc1c5c552438d6b4c1ca$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5c0c7f7a93f589349ae810fcf6745530971612a88c88fc1c5c552438d6b4c1ca$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
In the past, scientists thought there were only four main tastes: sweet, salty, sour, and bitter. However, studies now show that there is a fifth taste, called umami. Humans have known and loved foods with the umami __37__ for thousands of years. Foods like mushrooms, soy sauce, and cheese are umami-rich. Umami was first identified scientifically by Japanese professor Kikunae Ikeda in 1908. Ikeda found that the taste of fish and seaweed soup was __38__ other dishes. It couldn't be described as sweet, salty, sour, or bitter, so he came up with the idea that there must be a fifth taste. His tests accurately identified something called glutamate that was responsible for umami. So what ingredients can make your meals richer in umami? Try adding tomatoes, which are high in umami, __39__ hot soup. Also look out for pasta recipes that include Parmesan cheese. The result will leave a very __40__ taste in your mouth. Umami has always been in our foods, but now that you know about it, you may enjoy it even more!

Ikeda found that the taste of fish and seaweed soup was __38__ other dishes.$r$, $r$["different from", "similar to", "affected by", "the same as"]$r$::jsonb, $r$["different from"]$r$::jsonb, $r$正確答案：(A)different from。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "37-40"}$r$::jsonb, $r$ee42f6b64b1f322ef7efbb43be5886143e767b4287dd1cd95c990feec0499f51$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ee42f6b64b1f322ef7efbb43be5886143e767b4287dd1cd95c990feec0499f51$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
In the past, scientists thought there were only four main tastes: sweet, salty, sour, and bitter. However, studies now show that there is a fifth taste, called umami. Humans have known and loved foods with the umami __37__ for thousands of years. Foods like mushrooms, soy sauce, and cheese are umami-rich. Umami was first identified scientifically by Japanese professor Kikunae Ikeda in 1908. Ikeda found that the taste of fish and seaweed soup was __38__ other dishes. It couldn't be described as sweet, salty, sour, or bitter, so he came up with the idea that there must be a fifth taste. His tests accurately identified something called glutamate that was responsible for umami. So what ingredients can make your meals richer in umami? Try adding tomatoes, which are high in umami, __39__ hot soup. Also look out for pasta recipes that include Parmesan cheese. The result will leave a very __40__ taste in your mouth. Umami has always been in our foods, but now that you know about it, you may enjoy it even more!

Try adding tomatoes, which are high in umami, __39__ hot soup.$r$, $r$["like", "as", "to", "with"]$r$::jsonb, $r$["to"]$r$::jsonb, $r$正確答案：(C)to。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "37-40"}$r$::jsonb, $r$43290bdd5c49fcdb0493b8ce30e2570ba2a6ba730c1125c288afdbfa841e089a$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$43290bdd5c49fcdb0493b8ce30e2570ba2a6ba730c1125c288afdbfa841e089a$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
In the past, scientists thought there were only four main tastes: sweet, salty, sour, and bitter. However, studies now show that there is a fifth taste, called umami. Humans have known and loved foods with the umami __37__ for thousands of years. Foods like mushrooms, soy sauce, and cheese are umami-rich. Umami was first identified scientifically by Japanese professor Kikunae Ikeda in 1908. Ikeda found that the taste of fish and seaweed soup was __38__ other dishes. It couldn't be described as sweet, salty, sour, or bitter, so he came up with the idea that there must be a fifth taste. His tests accurately identified something called glutamate that was responsible for umami. So what ingredients can make your meals richer in umami? Try adding tomatoes, which are high in umami, __39__ hot soup. Also look out for pasta recipes that include Parmesan cheese. The result will leave a very __40__ taste in your mouth. Umami has always been in our foods, but now that you know about it, you may enjoy it even more!

The result will leave a very __40__ taste in your mouth.$r$, $r$["pleasant", "bland", "delighting", "odorous"]$r$::jsonb, $r$["pleasant"]$r$::jsonb, $r$正確答案：(A)pleasant。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "37-40"}$r$::jsonb, $r$bb3161c6db4f6f7edbab363f859bb7e2e229c2c56c35253ea92ac38d4673deb4$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bb3161c6db4f6f7edbab363f859bb7e2e229c2c56c35253ea92ac38d4673deb4$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Speaking of pirates, many people will picture the Jolly Roger. With a skull resting on a pair of crossed bones, the flag has had a terrifying __41__ for over three centuries. During the early eighteenth century, pirate ships had either red or black flags. If a ship had a red flag, it meant that the pirates __42__ to kill anybody they crossed paths with. On the other hand, if a ship had a black flag, they might have been willing to show __43__. That means sailors might have a chance to stay alive. Although the most famous version of the Jolly Roger is on a black flag, many people believe the red flags gave it its name. French sailors often called them joli rouge, or "pretty red." Over time, this became the name Jolly Roger. During that period, the classic Jolly Roger design usually __44__ a skull and crossed bones, but some pirates had their own versions, which sometimes included __45__ or hourglasses. Despite the differences, all Jolly Rogers were designed for one common reason: to fill sailors with fear.

With a skull resting on a pair of crossed bones, the flag has had a terrifying ＿＿＿＿ for over three centuries.$r$, $r$[]$r$::jsonb, $r$["reputation"]$r$::jsonb, $r$正確答案：reputation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["reputation"]}], "wordBank": ["(A) reputation", "(B) mercy", "(C) featured", "(D) sword", "(E) intended"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$75bb904276534f7288496a48dc2de128bb94dd71266381be6d2cddf0965289e8$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$75bb904276534f7288496a48dc2de128bb94dd71266381be6d2cddf0965289e8$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Speaking of pirates, many people will picture the Jolly Roger. With a skull resting on a pair of crossed bones, the flag has had a terrifying __41__ for over three centuries. During the early eighteenth century, pirate ships had either red or black flags. If a ship had a red flag, it meant that the pirates __42__ to kill anybody they crossed paths with. On the other hand, if a ship had a black flag, they might have been willing to show __43__. That means sailors might have a chance to stay alive. Although the most famous version of the Jolly Roger is on a black flag, many people believe the red flags gave it its name. French sailors often called them joli rouge, or "pretty red." Over time, this became the name Jolly Roger. During that period, the classic Jolly Roger design usually __44__ a skull and crossed bones, but some pirates had their own versions, which sometimes included __45__ or hourglasses. Despite the differences, all Jolly Rogers were designed for one common reason: to fill sailors with fear.

If a ship had a red flag, it meant that the pirates ＿＿＿＿ to kill anybody they crossed paths with.$r$, $r$[]$r$::jsonb, $r$["intended"]$r$::jsonb, $r$正確答案：intended。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["intended"]}], "wordBank": ["(A) reputation", "(B) mercy", "(C) featured", "(D) sword", "(E) intended"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$bf9b73e9c0d153d9f1c486ffb3581cd626a7c2835203c1c9deb1bb01b02495c6$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bf9b73e9c0d153d9f1c486ffb3581cd626a7c2835203c1c9deb1bb01b02495c6$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Speaking of pirates, many people will picture the Jolly Roger. With a skull resting on a pair of crossed bones, the flag has had a terrifying __41__ for over three centuries. During the early eighteenth century, pirate ships had either red or black flags. If a ship had a red flag, it meant that the pirates __42__ to kill anybody they crossed paths with. On the other hand, if a ship had a black flag, they might have been willing to show __43__. That means sailors might have a chance to stay alive. Although the most famous version of the Jolly Roger is on a black flag, many people believe the red flags gave it its name. French sailors often called them joli rouge, or "pretty red." Over time, this became the name Jolly Roger. During that period, the classic Jolly Roger design usually __44__ a skull and crossed bones, but some pirates had their own versions, which sometimes included __45__ or hourglasses. Despite the differences, all Jolly Rogers were designed for one common reason: to fill sailors with fear.

On the other hand, if a ship had a black flag, they might have been willing to show ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["mercy"]$r$::jsonb, $r$正確答案：mercy。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["mercy"]}], "wordBank": ["(A) reputation", "(B) mercy", "(C) featured", "(D) sword", "(E) intended"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$f8d7aa3d2544483b12e2b7cc31d9026b89e883c5be0579c78f88e2b4f68a48d9$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f8d7aa3d2544483b12e2b7cc31d9026b89e883c5be0579c78f88e2b4f68a48d9$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Speaking of pirates, many people will picture the Jolly Roger. With a skull resting on a pair of crossed bones, the flag has had a terrifying __41__ for over three centuries. During the early eighteenth century, pirate ships had either red or black flags. If a ship had a red flag, it meant that the pirates __42__ to kill anybody they crossed paths with. On the other hand, if a ship had a black flag, they might have been willing to show __43__. That means sailors might have a chance to stay alive. Although the most famous version of the Jolly Roger is on a black flag, many people believe the red flags gave it its name. French sailors often called them joli rouge, or "pretty red." Over time, this became the name Jolly Roger. During that period, the classic Jolly Roger design usually __44__ a skull and crossed bones, but some pirates had their own versions, which sometimes included __45__ or hourglasses. Despite the differences, all Jolly Rogers were designed for one common reason: to fill sailors with fear.

During that period, the classic Jolly Roger design usually ＿＿＿＿ a skull and crossed bones, but some pirates had their own versions, which sometimes included sword or hourglasses.$r$, $r$[]$r$::jsonb, $r$["featured"]$r$::jsonb, $r$正確答案：featured。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["featured"]}], "wordBank": ["(A) reputation", "(B) mercy", "(C) featured", "(D) sword", "(E) intended"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$b94f0000c43dfc67ece7885ac67995460b242bab53c670dee9f80d8389e76475$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b94f0000c43dfc67ece7885ac67995460b242bab53c670dee9f80d8389e76475$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-45 題】
Speaking of pirates, many people will picture the Jolly Roger. With a skull resting on a pair of crossed bones, the flag has had a terrifying __41__ for over three centuries. During the early eighteenth century, pirate ships had either red or black flags. If a ship had a red flag, it meant that the pirates __42__ to kill anybody they crossed paths with. On the other hand, if a ship had a black flag, they might have been willing to show __43__. That means sailors might have a chance to stay alive. Although the most famous version of the Jolly Roger is on a black flag, many people believe the red flags gave it its name. French sailors often called them joli rouge, or "pretty red." Over time, this became the name Jolly Roger. During that period, the classic Jolly Roger design usually __44__ a skull and crossed bones, but some pirates had their own versions, which sometimes included __45__ or hourglasses. Despite the differences, all Jolly Rogers were designed for one common reason: to fill sailors with fear.

During that period, the classic Jolly Roger design usually featured a skull and crossed bones, but some pirates had their own versions, which sometimes included ＿＿＿＿ or hourglasses.$r$, $r$[]$r$::jsonb, $r$["sword"]$r$::jsonb, $r$正確答案：sword。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["sword"]}], "wordBank": ["(A) reputation", "(B) mercy", "(C) featured", "(D) sword", "(E) intended"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "41-45"}$r$::jsonb, $r$5478f13798105ffaa5a459ee11a92ab5bedb7dd83857938b604afc980332a6ce$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5478f13798105ffaa5a459ee11a92ab5bedb7dd83857938b604afc980332a6ce$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
Located not too far from Taipei's modern financial district, Shenkeng Old Street is a jewel from Taiwan's past. With a history __46__ the 19th century, it was once central to the Taiwanese tea trade. Its narrow streets __47__ many original brick buildings, the structures of which allow the place to keep its old-fashioned character. __48__ its historic buildings, Shenkeng Old Street is most famous for being the "Tofu Capital of Taiwan." There are various tofu dishes you can get there, from boiled tofu to tofu ice cream. If tofu is not for you, you can enjoy other local favorites such as black pork, bamboo shoots, taro balls, and peanut brittle. While __49__ Shenkeng Old Street, be sure to explore one of its traditional grocery stores. The classic toys and candies in the stores not only __50__ you of the past but also make great souvenirs to remember your visit to this unique location of Taiwan's history.

With a history ＿＿＿＿ the 19th century, it was once central to the Taiwanese tea trade.$r$, $r$[]$r$::jsonb, $r$["traced back to"]$r$::jsonb, $r$正確答案：traced back to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["traced back to"]}], "wordBank": ["(A) aside from", "(B) retain", "(C) wandering along", "(D) traced back to", "(E) remind"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$2983ec2fded9654ecc32eb37381cd597c83f9100890a4fa84ff9243df55670c6$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2983ec2fded9654ecc32eb37381cd597c83f9100890a4fa84ff9243df55670c6$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
Located not too far from Taipei's modern financial district, Shenkeng Old Street is a jewel from Taiwan's past. With a history __46__ the 19th century, it was once central to the Taiwanese tea trade. Its narrow streets __47__ many original brick buildings, the structures of which allow the place to keep its old-fashioned character. __48__ its historic buildings, Shenkeng Old Street is most famous for being the "Tofu Capital of Taiwan." There are various tofu dishes you can get there, from boiled tofu to tofu ice cream. If tofu is not for you, you can enjoy other local favorites such as black pork, bamboo shoots, taro balls, and peanut brittle. While __49__ Shenkeng Old Street, be sure to explore one of its traditional grocery stores. The classic toys and candies in the stores not only __50__ you of the past but also make great souvenirs to remember your visit to this unique location of Taiwan's history.

Its narrow streets ＿＿＿＿ many original brick buildings, the structures of which allow the place to keep its old-fashioned character.$r$, $r$[]$r$::jsonb, $r$["retain"]$r$::jsonb, $r$正確答案：retain。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["retain"]}], "wordBank": ["(A) aside from", "(B) retain", "(C) wandering along", "(D) traced back to", "(E) remind"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$7b379205bdf47e681dcc61c1aae8021ceabe78ebaa15a4f4345ed367dafdb33b$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7b379205bdf47e681dcc61c1aae8021ceabe78ebaa15a4f4345ed367dafdb33b$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
Located not too far from Taipei's modern financial district, Shenkeng Old Street is a jewel from Taiwan's past. With a history __46__ the 19th century, it was once central to the Taiwanese tea trade. Its narrow streets __47__ many original brick buildings, the structures of which allow the place to keep its old-fashioned character. __48__ its historic buildings, Shenkeng Old Street is most famous for being the "Tofu Capital of Taiwan." There are various tofu dishes you can get there, from boiled tofu to tofu ice cream. If tofu is not for you, you can enjoy other local favorites such as black pork, bamboo shoots, taro balls, and peanut brittle. While __49__ Shenkeng Old Street, be sure to explore one of its traditional grocery stores. The classic toys and candies in the stores not only __50__ you of the past but also make great souvenirs to remember your visit to this unique location of Taiwan's history.

＿＿＿＿ its historic buildings, Shenkeng Old Street is most famous for being the "Tofu Capital of Taiwan."$r$, $r$[]$r$::jsonb, $r$["aside from"]$r$::jsonb, $r$正確答案：aside from。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["aside from"]}], "wordBank": ["(A) aside from", "(B) retain", "(C) wandering along", "(D) traced back to", "(E) remind"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$4f3be4fc08de64caa612c2205e67cdd6a54905a90cce24ec209c8a4966af3dcd$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4f3be4fc08de64caa612c2205e67cdd6a54905a90cce24ec209c8a4966af3dcd$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
Located not too far from Taipei's modern financial district, Shenkeng Old Street is a jewel from Taiwan's past. With a history __46__ the 19th century, it was once central to the Taiwanese tea trade. Its narrow streets __47__ many original brick buildings, the structures of which allow the place to keep its old-fashioned character. __48__ its historic buildings, Shenkeng Old Street is most famous for being the "Tofu Capital of Taiwan." There are various tofu dishes you can get there, from boiled tofu to tofu ice cream. If tofu is not for you, you can enjoy other local favorites such as black pork, bamboo shoots, taro balls, and peanut brittle. While __49__ Shenkeng Old Street, be sure to explore one of its traditional grocery stores. The classic toys and candies in the stores not only __50__ you of the past but also make great souvenirs to remember your visit to this unique location of Taiwan's history.

While ＿＿＿＿ Shenkeng Old Street, be sure to explore one of its traditional grocery stores.$r$, $r$[]$r$::jsonb, $r$["wandering along"]$r$::jsonb, $r$正確答案：wandering along。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["wandering along"]}], "wordBank": ["(A) aside from", "(B) retain", "(C) wandering along", "(D) traced back to", "(E) remind"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$1ce3161e90df897fe5fea79c4d7b9d77d21fa64d261e541c7b75fc2b952e7314$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1ce3161e90df897fe5fea79c4d7b9d77d21fa64d261e541c7b75fc2b952e7314$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 46-50 題】
Located not too far from Taipei's modern financial district, Shenkeng Old Street is a jewel from Taiwan's past. With a history __46__ the 19th century, it was once central to the Taiwanese tea trade. Its narrow streets __47__ many original brick buildings, the structures of which allow the place to keep its old-fashioned character. __48__ its historic buildings, Shenkeng Old Street is most famous for being the "Tofu Capital of Taiwan." There are various tofu dishes you can get there, from boiled tofu to tofu ice cream. If tofu is not for you, you can enjoy other local favorites such as black pork, bamboo shoots, taro balls, and peanut brittle. While __49__ Shenkeng Old Street, be sure to explore one of its traditional grocery stores. The classic toys and candies in the stores not only __50__ you of the past but also make great souvenirs to remember your visit to this unique location of Taiwan's history.

The classic toys and candies in the stores not only ＿＿＿＿ you of the past but also make great souvenirs to remember your visit to this unique location of Taiwan's history.$r$, $r$[]$r$::jsonb, $r$["remind"]$r$::jsonb, $r$正確答案：remind。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["remind"]}], "wordBank": ["(A) aside from", "(B) retain", "(C) wandering along", "(D) traced back to", "(E) remind"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "46-50"}$r$::jsonb, $r$a5b94ceab1a9b9ea1f9633a07743ecedcf5835bd08bc88dedba28f576e25c7b0$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a5b94ceab1a9b9ea1f9633a07743ecedcf5835bd08bc88dedba28f576e25c7b0$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
The chinchilla is the softest animal in the world. Its fur is bluish-gray and silky to the touch. It is also very thick. Chinchillas can grow more than fifty hairs from every hair root, which gives them the thickest hair of any land mammal. In fact, chinchillas rarely get fleas because their __51__ fur is really hard to get into. Also, their fur doesn't dry properly if it gets wet, so they clean themselves by rolling in dust. The dust can collect in their fur and can __52__ any oil or dirt. The fact that they can't get their fur wet means chinchillas are unable to sweat. They can only release heat through their ears. Just as lizards can separate themselves from their tails to run away, chinchillas can "drop" some of their fur. Known as a "fur slip," this important ability helps chinchillas to __53__ from predators.

Like mice and hamsters, chinchillas are small rodents. With bodies measuring around 30 centimeters in length, they're a little smaller than cats and live in packs of up to 100. Although they're not very active during most of the day, they come out at dusk to eat grass, berries, and the __54__ insect. Interestingly, chinchillas have been known to eat their own poop. It's because they __55__ the food a second time to get even more nutrients. Sadly, wild chinchillas are now __56__. The species has been illegally hunted for centuries for its valuable fur. For this reason, efforts have been made to protect them from further harm.

In fact, chinchillas rarely get fleas because their ＿＿＿＿ fur is really hard to get into.$r$, $r$[]$r$::jsonb, $r$["dense"]$r$::jsonb, $r$正確答案：dense。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["dense"]}], "wordBank": ["(A) absorb", "(B) endangered", "(C) occasional", "(D) digest", "(E) escape", "(AB) dense"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "51-56"}$r$::jsonb, $r$aa2db2395b901c3d9a13d4e98548e521c94e1409f1a31f76d0d82f2da6437424$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aa2db2395b901c3d9a13d4e98548e521c94e1409f1a31f76d0d82f2da6437424$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
The chinchilla is the softest animal in the world. Its fur is bluish-gray and silky to the touch. It is also very thick. Chinchillas can grow more than fifty hairs from every hair root, which gives them the thickest hair of any land mammal. In fact, chinchillas rarely get fleas because their __51__ fur is really hard to get into. Also, their fur doesn't dry properly if it gets wet, so they clean themselves by rolling in dust. The dust can collect in their fur and can __52__ any oil or dirt. The fact that they can't get their fur wet means chinchillas are unable to sweat. They can only release heat through their ears. Just as lizards can separate themselves from their tails to run away, chinchillas can "drop" some of their fur. Known as a "fur slip," this important ability helps chinchillas to __53__ from predators.

Like mice and hamsters, chinchillas are small rodents. With bodies measuring around 30 centimeters in length, they're a little smaller than cats and live in packs of up to 100. Although they're not very active during most of the day, they come out at dusk to eat grass, berries, and the __54__ insect. Interestingly, chinchillas have been known to eat their own poop. It's because they __55__ the food a second time to get even more nutrients. Sadly, wild chinchillas are now __56__. The species has been illegally hunted for centuries for its valuable fur. For this reason, efforts have been made to protect them from further harm.

The dust can collect in their fur and can ＿＿＿＿ any oil or dirt.$r$, $r$[]$r$::jsonb, $r$["absorb"]$r$::jsonb, $r$正確答案：absorb。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["absorb"]}], "wordBank": ["(A) absorb", "(B) endangered", "(C) occasional", "(D) digest", "(E) escape", "(AB) dense"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "51-56"}$r$::jsonb, $r$6e566e900ca0a08c4a75df43b0d80d9f40acb86c0ddd94544ccd1668e670887f$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6e566e900ca0a08c4a75df43b0d80d9f40acb86c0ddd94544ccd1668e670887f$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
The chinchilla is the softest animal in the world. Its fur is bluish-gray and silky to the touch. It is also very thick. Chinchillas can grow more than fifty hairs from every hair root, which gives them the thickest hair of any land mammal. In fact, chinchillas rarely get fleas because their __51__ fur is really hard to get into. Also, their fur doesn't dry properly if it gets wet, so they clean themselves by rolling in dust. The dust can collect in their fur and can __52__ any oil or dirt. The fact that they can't get their fur wet means chinchillas are unable to sweat. They can only release heat through their ears. Just as lizards can separate themselves from their tails to run away, chinchillas can "drop" some of their fur. Known as a "fur slip," this important ability helps chinchillas to __53__ from predators.

Like mice and hamsters, chinchillas are small rodents. With bodies measuring around 30 centimeters in length, they're a little smaller than cats and live in packs of up to 100. Although they're not very active during most of the day, they come out at dusk to eat grass, berries, and the __54__ insect. Interestingly, chinchillas have been known to eat their own poop. It's because they __55__ the food a second time to get even more nutrients. Sadly, wild chinchillas are now __56__. The species has been illegally hunted for centuries for its valuable fur. For this reason, efforts have been made to protect them from further harm.

Known as a "fur slip," this important ability helps chinchillas to ＿＿＿＿ from predators.$r$, $r$[]$r$::jsonb, $r$["escape"]$r$::jsonb, $r$正確答案：escape。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["escape"]}], "wordBank": ["(A) absorb", "(B) endangered", "(C) occasional", "(D) digest", "(E) escape", "(AB) dense"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "51-56"}$r$::jsonb, $r$99eb535d2cc6ed0271218580305f81ea2286bf885a541a8d8461f5ba32074f9f$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$99eb535d2cc6ed0271218580305f81ea2286bf885a541a8d8461f5ba32074f9f$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
The chinchilla is the softest animal in the world. Its fur is bluish-gray and silky to the touch. It is also very thick. Chinchillas can grow more than fifty hairs from every hair root, which gives them the thickest hair of any land mammal. In fact, chinchillas rarely get fleas because their __51__ fur is really hard to get into. Also, their fur doesn't dry properly if it gets wet, so they clean themselves by rolling in dust. The dust can collect in their fur and can __52__ any oil or dirt. The fact that they can't get their fur wet means chinchillas are unable to sweat. They can only release heat through their ears. Just as lizards can separate themselves from their tails to run away, chinchillas can "drop" some of their fur. Known as a "fur slip," this important ability helps chinchillas to __53__ from predators.

Like mice and hamsters, chinchillas are small rodents. With bodies measuring around 30 centimeters in length, they're a little smaller than cats and live in packs of up to 100. Although they're not very active during most of the day, they come out at dusk to eat grass, berries, and the __54__ insect. Interestingly, chinchillas have been known to eat their own poop. It's because they __55__ the food a second time to get even more nutrients. Sadly, wild chinchillas are now __56__. The species has been illegally hunted for centuries for its valuable fur. For this reason, efforts have been made to protect them from further harm.

Although they're not very active during most of the day, they come out at dusk to eat grass, berries, and the ＿＿＿＿ insect.$r$, $r$[]$r$::jsonb, $r$["occasional"]$r$::jsonb, $r$正確答案：occasional。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["occasional"]}], "wordBank": ["(A) absorb", "(B) endangered", "(C) occasional", "(D) digest", "(E) escape", "(AB) dense"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "51-56"}$r$::jsonb, $r$bc46a1ad146e79071ce5240ff17b19f16db289d65a5f309dad0482af75d53ca1$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bc46a1ad146e79071ce5240ff17b19f16db289d65a5f309dad0482af75d53ca1$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
The chinchilla is the softest animal in the world. Its fur is bluish-gray and silky to the touch. It is also very thick. Chinchillas can grow more than fifty hairs from every hair root, which gives them the thickest hair of any land mammal. In fact, chinchillas rarely get fleas because their __51__ fur is really hard to get into. Also, their fur doesn't dry properly if it gets wet, so they clean themselves by rolling in dust. The dust can collect in their fur and can __52__ any oil or dirt. The fact that they can't get their fur wet means chinchillas are unable to sweat. They can only release heat through their ears. Just as lizards can separate themselves from their tails to run away, chinchillas can "drop" some of their fur. Known as a "fur slip," this important ability helps chinchillas to __53__ from predators.

Like mice and hamsters, chinchillas are small rodents. With bodies measuring around 30 centimeters in length, they're a little smaller than cats and live in packs of up to 100. Although they're not very active during most of the day, they come out at dusk to eat grass, berries, and the __54__ insect. Interestingly, chinchillas have been known to eat their own poop. It's because they __55__ the food a second time to get even more nutrients. Sadly, wild chinchillas are now __56__. The species has been illegally hunted for centuries for its valuable fur. For this reason, efforts have been made to protect them from further harm.

It's because they ＿＿＿＿ the food a second time to get even more nutrients.$r$, $r$[]$r$::jsonb, $r$["digest"]$r$::jsonb, $r$正確答案：digest。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["digest"]}], "wordBank": ["(A) absorb", "(B) endangered", "(C) occasional", "(D) digest", "(E) escape", "(AB) dense"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "51-56"}$r$::jsonb, $r$e5c397780101b55ceaeed28ec8e2c46bbc103a91fb064f75af42842f559de625$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e5c397780101b55ceaeed28ec8e2c46bbc103a91fb064f75af42842f559de625$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 51-56 題】
The chinchilla is the softest animal in the world. Its fur is bluish-gray and silky to the touch. It is also very thick. Chinchillas can grow more than fifty hairs from every hair root, which gives them the thickest hair of any land mammal. In fact, chinchillas rarely get fleas because their __51__ fur is really hard to get into. Also, their fur doesn't dry properly if it gets wet, so they clean themselves by rolling in dust. The dust can collect in their fur and can __52__ any oil or dirt. The fact that they can't get their fur wet means chinchillas are unable to sweat. They can only release heat through their ears. Just as lizards can separate themselves from their tails to run away, chinchillas can "drop" some of their fur. Known as a "fur slip," this important ability helps chinchillas to __53__ from predators.

Like mice and hamsters, chinchillas are small rodents. With bodies measuring around 30 centimeters in length, they're a little smaller than cats and live in packs of up to 100. Although they're not very active during most of the day, they come out at dusk to eat grass, berries, and the __54__ insect. Interestingly, chinchillas have been known to eat their own poop. It's because they __55__ the food a second time to get even more nutrients. Sadly, wild chinchillas are now __56__. The species has been illegally hunted for centuries for its valuable fur. For this reason, efforts have been made to protect them from further harm.

Sadly, wild chinchillas are now ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["endangered"]$r$::jsonb, $r$正確答案：endangered。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["endangered"]}], "wordBank": ["(A) absorb", "(B) endangered", "(C) occasional", "(D) digest", "(E) escape", "(AB) dense"], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "51-56"}$r$::jsonb, $r$775f74aeaf88b5690702a57bac31b90fb21173ace6e843fc7b208704af7b6af4$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$775f74aeaf88b5690702a57bac31b90fb21173ace6e843fc7b208704af7b6af4$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
This story takes place long ago, when animals were still finding their roles when working for the Man. __57__ One day, the Horse asked the Camel to be helpful to the Man by learning to trot. The Camel said, "Humph." The next day, the Dog invited the Camel to help the Man by learning to fetch. "Humph," the Camel said. The following day, the Ox went to visit the Camel. The Ox said the Camel could be of use to the Man by plowing fields. Once again, the Camel said, "Humph." __58__ The Man explained that since the Camel didn't want to work, the Horse, Dog, and Ox would have to work extra hard to make up for the work the Camel wasn't doing.

Since Camel refused to work, the Horse, Dog, and Ox were angry. __59__ However, everything changed when a magical creature known as a Djinn appeared. The Djinn agreed with the animals and thought the Camel should be made to work. When the Djinn tried to speak to the Camel, he got the familiar "Humph" response. The Djinn told the Camel not to say "Humph" again but the Camel just did not listen. __60__ So the Camel could use it for nourishment and work for three days straight without eating or drinking. That way, the Camel could do the work he refused to do over the last three days. Finally, the Camel joined the other animals in helping the Man.

This story takes place long ago, when animals were still finding their roles when working for the Man. __57__$r$, $r$["As soon as the Camel said the word, a giant hump grew on his back; he had his own \"humph.\"", "They confronted the Camel about it, but all he did was laugh and say, \"Humph,\" as usual.", "Feeling disappointed with the Camel, the Horse, Dog, and Ox met with the Man.", "Out in the desert lived the Camel, who did not work and simply ate and relaxed all day."]$r$::jsonb, $r$["Out in the desert lived the Camel, who did not work and simply ate and relaxed all day."]$r$::jsonb, $r$正確答案：(D)Out in the desert lived the Camel, who did not work and simply ate and relaxed all day.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$3aa4e4163fa0b211a7597ee8463b19e1e9e8f6d9126a29f6b2e42f7137270fe9$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3aa4e4163fa0b211a7597ee8463b19e1e9e8f6d9126a29f6b2e42f7137270fe9$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
This story takes place long ago, when animals were still finding their roles when working for the Man. __57__ One day, the Horse asked the Camel to be helpful to the Man by learning to trot. The Camel said, "Humph." The next day, the Dog invited the Camel to help the Man by learning to fetch. "Humph," the Camel said. The following day, the Ox went to visit the Camel. The Ox said the Camel could be of use to the Man by plowing fields. Once again, the Camel said, "Humph." __58__ The Man explained that since the Camel didn't want to work, the Horse, Dog, and Ox would have to work extra hard to make up for the work the Camel wasn't doing.

Since Camel refused to work, the Horse, Dog, and Ox were angry. __59__ However, everything changed when a magical creature known as a Djinn appeared. The Djinn agreed with the animals and thought the Camel should be made to work. When the Djinn tried to speak to the Camel, he got the familiar "Humph" response. The Djinn told the Camel not to say "Humph" again but the Camel just did not listen. __60__ So the Camel could use it for nourishment and work for three days straight without eating or drinking. That way, the Camel could do the work he refused to do over the last three days. Finally, the Camel joined the other animals in helping the Man.

Once again, the Camel said, "Humph." __58__ The Man explained that since the Camel didn't want to work, the Horse, Dog, and Ox would have to work extra hard to make up for the work the Camel wasn't doing.$r$, $r$["As soon as the Camel said the word, a giant hump grew on his back; he had his own \"humph.\"", "They confronted the Camel about it, but all he did was laugh and say, \"Humph,\" as usual.", "Feeling disappointed with the Camel, the Horse, Dog, and Ox met with the Man.", "Out in the desert lived the Camel, who did not work and simply ate and relaxed all day."]$r$::jsonb, $r$["Feeling disappointed with the Camel, the Horse, Dog, and Ox met with the Man."]$r$::jsonb, $r$正確答案：(C)Feeling disappointed with the Camel, the Horse, Dog, and Ox met with the Man.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$e84f80cfefde84964d327829d4031d7ae22d5993ab958401c729c5e8b363b8a6$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e84f80cfefde84964d327829d4031d7ae22d5993ab958401c729c5e8b363b8a6$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
This story takes place long ago, when animals were still finding their roles when working for the Man. __57__ One day, the Horse asked the Camel to be helpful to the Man by learning to trot. The Camel said, "Humph." The next day, the Dog invited the Camel to help the Man by learning to fetch. "Humph," the Camel said. The following day, the Ox went to visit the Camel. The Ox said the Camel could be of use to the Man by plowing fields. Once again, the Camel said, "Humph." __58__ The Man explained that since the Camel didn't want to work, the Horse, Dog, and Ox would have to work extra hard to make up for the work the Camel wasn't doing.

Since Camel refused to work, the Horse, Dog, and Ox were angry. __59__ However, everything changed when a magical creature known as a Djinn appeared. The Djinn agreed with the animals and thought the Camel should be made to work. When the Djinn tried to speak to the Camel, he got the familiar "Humph" response. The Djinn told the Camel not to say "Humph" again but the Camel just did not listen. __60__ So the Camel could use it for nourishment and work for three days straight without eating or drinking. That way, the Camel could do the work he refused to do over the last three days. Finally, the Camel joined the other animals in helping the Man.

Since Camel refused to work, the Horse, Dog, and Ox were angry. __59__ However, everything changed when a magical creature known as a Djinn appeared.$r$, $r$["As soon as the Camel said the word, a giant hump grew on his back; he had his own \"humph.\"", "They confronted the Camel about it, but all he did was laugh and say, \"Humph,\" as usual.", "Feeling disappointed with the Camel, the Horse, Dog, and Ox met with the Man.", "Out in the desert lived the Camel, who did not work and simply ate and relaxed all day."]$r$::jsonb, $r$["They confronted the Camel about it, but all he did was laugh and say, \"Humph,\" as usual."]$r$::jsonb, $r$正確答案：(B)They confronted the Camel about it, but all he did was laugh and say, "Humph," as usual.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$0ca182574138f9ed6c851f03c61f450d35fb150fbdfa679a8b7c2a4b6e75151e$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0ca182574138f9ed6c851f03c61f450d35fb150fbdfa679a8b7c2a4b6e75151e$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
This story takes place long ago, when animals were still finding their roles when working for the Man. __57__ One day, the Horse asked the Camel to be helpful to the Man by learning to trot. The Camel said, "Humph." The next day, the Dog invited the Camel to help the Man by learning to fetch. "Humph," the Camel said. The following day, the Ox went to visit the Camel. The Ox said the Camel could be of use to the Man by plowing fields. Once again, the Camel said, "Humph." __58__ The Man explained that since the Camel didn't want to work, the Horse, Dog, and Ox would have to work extra hard to make up for the work the Camel wasn't doing.

Since Camel refused to work, the Horse, Dog, and Ox were angry. __59__ However, everything changed when a magical creature known as a Djinn appeared. The Djinn agreed with the animals and thought the Camel should be made to work. When the Djinn tried to speak to the Camel, he got the familiar "Humph" response. The Djinn told the Camel not to say "Humph" again but the Camel just did not listen. __60__ So the Camel could use it for nourishment and work for three days straight without eating or drinking. That way, the Camel could do the work he refused to do over the last three days. Finally, the Camel joined the other animals in helping the Man.

The Djinn told the Camel not to say "Humph" again but the Camel just did not listen. __60__ So the Camel could use it for nourishment and work for three days straight without eating or drinking.$r$, $r$["As soon as the Camel said the word, a giant hump grew on his back; he had his own \"humph.\"", "They confronted the Camel about it, but all he did was laugh and say, \"Humph,\" as usual.", "Feeling disappointed with the Camel, the Horse, Dog, and Ox met with the Man.", "Out in the desert lived the Camel, who did not work and simply ate and relaxed all day."]$r$::jsonb, $r$["As soon as the Camel said the word, a giant hump grew on his back; he had his own \"humph.\""]$r$::jsonb, $r$正確答案：(A)As soon as the Camel said the word, a giant hump grew on his back; he had his own "humph."。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "57-60"}$r$::jsonb, $r$a45bd20663b48b1f8cb6d8976d6df2d6e63f7b4cc5639945070dbf84918a5b44$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a45bd20663b48b1f8cb6d8976d6df2d6e63f7b4cc5639945070dbf84918a5b44$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The story begins the day before Christmas with a young woman named Della sitting at home counting her savings. The home she lives in with her husband, Jim, is a cheap, furnished rental apartment. When they first moved in, Jim was earning more money, but the couple has fallen on hard times and now live in poverty. Della has been putting money aside after buying groceries for many months. She is sad and anxious because despite her efforts, she has not saved enough money. She had been hoping to buy Jim something special for Christmas with her savings. Della begins to cry on her couch as she realizes she does not have enough money to buy Jim a Christmas present.

After she stops crying, Della cleans up her face and looks out the window lost in thought. She suddenly catches a glimpse of herself in the dingy mirror on the wall and gets an idea. She lets down her long brown hair and looks at it for a little while. Della's hair, notable for its beauty, is her prized possession. She puts on her old coat and hat and visits a shop that buys and sells hair. The shopkeeper, Madame Sofronie, agrees to cut and buy Della's hair. Della spends the rest of the day going around the city looking for the perfect gift for Jim. His prized possession is a gold pocket watch that has been passed down through his family. She wants to buy him a nice chain to go with it, something special and rare. Eventually, she finds the perfect platinum one. It costs all the money she got from selling her hair, plus most of her savings. Della goes home feeling very excited to give Jim his present.

When Della gets home, she tries to style her new haircut as best she can. She worries that Jim will be angry and will no longer think she is pretty. When Jim sees Della has cut her hair, he gets a strange look on his face. Not knowing what it means, Della goes to him and quickly explains that she sold her hair to buy him a Christmas present. In response, Jim hugs her and tells her he loves her no matter what her hair looks like. He then gives her a Christmas present: a set of jeweled tortoiseshell combs she'd once admired in a shop window. Della loves the present, but she bursts into tears when she realizes she is unable to use Jim's thoughtful gift. As Jim comforts her, she reassures him her hair will grow back quickly. She then excitedly gives him the platinum watch chain. Jim laughs and reveals he sold his prized watch to pay for the combs.

What is the main theme the story tries to convey?$r$, $r$["the shamefulness of poverty", "the importance of saving money", "the value of being loving and generous", "the necessity of thinking twice before taking actions"]$r$::jsonb, $r$["the value of being loving and generous"]$r$::jsonb, $r$正確答案：(C)the value of being loving and generous。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$bfa54c540675a4d54f418ba5471403b4205389b1fb98f4812cd86ad9f96dd872$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bfa54c540675a4d54f418ba5471403b4205389b1fb98f4812cd86ad9f96dd872$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The story begins the day before Christmas with a young woman named Della sitting at home counting her savings. The home she lives in with her husband, Jim, is a cheap, furnished rental apartment. When they first moved in, Jim was earning more money, but the couple has fallen on hard times and now live in poverty. Della has been putting money aside after buying groceries for many months. She is sad and anxious because despite her efforts, she has not saved enough money. She had been hoping to buy Jim something special for Christmas with her savings. Della begins to cry on her couch as she realizes she does not have enough money to buy Jim a Christmas present.

After she stops crying, Della cleans up her face and looks out the window lost in thought. She suddenly catches a glimpse of herself in the dingy mirror on the wall and gets an idea. She lets down her long brown hair and looks at it for a little while. Della's hair, notable for its beauty, is her prized possession. She puts on her old coat and hat and visits a shop that buys and sells hair. The shopkeeper, Madame Sofronie, agrees to cut and buy Della's hair. Della spends the rest of the day going around the city looking for the perfect gift for Jim. His prized possession is a gold pocket watch that has been passed down through his family. She wants to buy him a nice chain to go with it, something special and rare. Eventually, she finds the perfect platinum one. It costs all the money she got from selling her hair, plus most of her savings. Della goes home feeling very excited to give Jim his present.

When Della gets home, she tries to style her new haircut as best she can. She worries that Jim will be angry and will no longer think she is pretty. When Jim sees Della has cut her hair, he gets a strange look on his face. Not knowing what it means, Della goes to him and quickly explains that she sold her hair to buy him a Christmas present. In response, Jim hugs her and tells her he loves her no matter what her hair looks like. He then gives her a Christmas present: a set of jeweled tortoiseshell combs she'd once admired in a shop window. Della loves the present, but she bursts into tears when she realizes she is unable to use Jim's thoughtful gift. As Jim comforts her, she reassures him her hair will grow back quickly. She then excitedly gives him the platinum watch chain. Jim laughs and reveals he sold his prized watch to pay for the combs.

How does Jim react when he receives his Christmas gift from Della?$r$, $r$["He cries because he cannot use the gift Della gives him.", "He gives Della a tight hug and expresses his love for Della.", "He appears confused not knowing why Della gives him the gift.", "He was unhappy as he doesn't like Della's new haircut."]$r$::jsonb, $r$["He gives Della a tight hug and expresses his love for Della."]$r$::jsonb, $r$正確答案：(B)He gives Della a tight hug and expresses his love for Della.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$5fca070cb5300f529600227c2645df84960df25067b17ea0fb1736ec8373bb70$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5fca070cb5300f529600227c2645df84960df25067b17ea0fb1736ec8373bb70$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The story begins the day before Christmas with a young woman named Della sitting at home counting her savings. The home she lives in with her husband, Jim, is a cheap, furnished rental apartment. When they first moved in, Jim was earning more money, but the couple has fallen on hard times and now live in poverty. Della has been putting money aside after buying groceries for many months. She is sad and anxious because despite her efforts, she has not saved enough money. She had been hoping to buy Jim something special for Christmas with her savings. Della begins to cry on her couch as she realizes she does not have enough money to buy Jim a Christmas present.

After she stops crying, Della cleans up her face and looks out the window lost in thought. She suddenly catches a glimpse of herself in the dingy mirror on the wall and gets an idea. She lets down her long brown hair and looks at it for a little while. Della's hair, notable for its beauty, is her prized possession. She puts on her old coat and hat and visits a shop that buys and sells hair. The shopkeeper, Madame Sofronie, agrees to cut and buy Della's hair. Della spends the rest of the day going around the city looking for the perfect gift for Jim. His prized possession is a gold pocket watch that has been passed down through his family. She wants to buy him a nice chain to go with it, something special and rare. Eventually, she finds the perfect platinum one. It costs all the money she got from selling her hair, plus most of her savings. Della goes home feeling very excited to give Jim his present.

When Della gets home, she tries to style her new haircut as best she can. She worries that Jim will be angry and will no longer think she is pretty. When Jim sees Della has cut her hair, he gets a strange look on his face. Not knowing what it means, Della goes to him and quickly explains that she sold her hair to buy him a Christmas present. In response, Jim hugs her and tells her he loves her no matter what her hair looks like. He then gives her a Christmas present: a set of jeweled tortoiseshell combs she'd once admired in a shop window. Della loves the present, but she bursts into tears when she realizes she is unable to use Jim's thoughtful gift. As Jim comforts her, she reassures him her hair will grow back quickly. She then excitedly gives him the platinum watch chain. Jim laughs and reveals he sold his prized watch to pay for the combs.

What is the correct order of what happens in the story you read?
(1) Della explains to Jim why she cuts her hair.
(2) Della stresses over how little she saves for Jim's gift.
(3) Della bursts out trying over the gift Jim bought her.
(4) Della sells her hair to Madame Sofronie.$r$, $r$["(4)(1)(3)(2)", "(4)(1)(2)(3)", "(2)(1)(4)(3)", "(2)(4)(1)(3)"]$r$::jsonb, $r$["(2)(4)(1)(3)"]$r$::jsonb, $r$正確答案：(D)(2)(4)(1)(3)。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$282ed177341b58de85c79edf1fc30bcb563bc151a5965f864c8bf3679efc7971$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$282ed177341b58de85c79edf1fc30bcb563bc151a5965f864c8bf3679efc7971$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
The story begins the day before Christmas with a young woman named Della sitting at home counting her savings. The home she lives in with her husband, Jim, is a cheap, furnished rental apartment. When they first moved in, Jim was earning more money, but the couple has fallen on hard times and now live in poverty. Della has been putting money aside after buying groceries for many months. She is sad and anxious because despite her efforts, she has not saved enough money. She had been hoping to buy Jim something special for Christmas with her savings. Della begins to cry on her couch as she realizes she does not have enough money to buy Jim a Christmas present.

After she stops crying, Della cleans up her face and looks out the window lost in thought. She suddenly catches a glimpse of herself in the dingy mirror on the wall and gets an idea. She lets down her long brown hair and looks at it for a little while. Della's hair, notable for its beauty, is her prized possession. She puts on her old coat and hat and visits a shop that buys and sells hair. The shopkeeper, Madame Sofronie, agrees to cut and buy Della's hair. Della spends the rest of the day going around the city looking for the perfect gift for Jim. His prized possession is a gold pocket watch that has been passed down through his family. She wants to buy him a nice chain to go with it, something special and rare. Eventually, she finds the perfect platinum one. It costs all the money she got from selling her hair, plus most of her savings. Della goes home feeling very excited to give Jim his present.

When Della gets home, she tries to style her new haircut as best she can. She worries that Jim will be angry and will no longer think she is pretty. When Jim sees Della has cut her hair, he gets a strange look on his face. Not knowing what it means, Della goes to him and quickly explains that she sold her hair to buy him a Christmas present. In response, Jim hugs her and tells her he loves her no matter what her hair looks like. He then gives her a Christmas present: a set of jeweled tortoiseshell combs she'd once admired in a shop window. Della loves the present, but she bursts into tears when she realizes she is unable to use Jim's thoughtful gift. As Jim comforts her, she reassures him her hair will grow back quickly. She then excitedly gives him the platinum watch chain. Jim laughs and reveals he sold his prized watch to pay for the combs.

Four students are commenting on the above story. Whose comment CANNOT be concluded from the above story?$r$, $r$["Amanda: Love can conquer all.", "Jasmine: Money could solve any problem.", "Daniel: Love is a driving force.", "Chris: Value is subjective."]$r$::jsonb, $r$["Jasmine: Money could solve any problem."]$r$::jsonb, $r$正確答案：(B)Jasmine: Money could solve any problem.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "61-64"}$r$::jsonb, $r$3d80884e1e6cca0ac5d74245254dff2c41a13979d005840b7cf3e0c0f86c2bfc$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d80884e1e6cca0ac5d74245254dff2c41a13979d005840b7cf3e0c0f86c2bfc$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-68 題】
In Turkey, the traditions concerning coffee are an important part of the nation's culture. Coffee was introduced to Turkey in the sixteenth century during the Ottoman Empire. And the coffee's brewing method has stayed the same to this day.

To make Turkish coffee, you need freshly roasted coffee beans, which are ground into a fine powder. This powder is mixed with cold water in a special pot that has a long handle. Next, the small pot is put in hot sand until the coffee begins to foam. Just before it boils over, the pot is removed from the sand, and the coffee—grounds and all—is poured into tiny cups.

This process makes Turkish coffee quite strong, which is one reason that people usually have a glass of water with their coffee. Another reason is that a drink of water helps cleanse the mouth so that the coffee's strong flavor can be better appreciated. This quality of Turkish coffee makes it suitable to enjoy with sweets, which is why the hot drink is commonly enjoyed with treats like Turkish delight.

Enjoying coffee socially is a key element of Turkish culture. For example, after becoming engaged, a woman will serve her fiancé and his parents coffee. However, before she does this, she will put salt in her fiancé's coffee only. To show he's ready to marry the woman, the man must finish his coffee without making any complaints or funny faces. Turkish people say that "a good cup of coffee will be remembered for 40 years." This saying is based on an old story about a Turkish coffee seller. One day, he served a Greek captain some delicious coffee. Forty years later, when Turkey and Greece were at war, the coffee seller was captured. Luckily, the captain found him and set him free. After so many years, the captain still remembered the coffee seller as a friend.

In 2013, Turkish coffee became the first drink to be included by UNESCO as part of its Intangible Cultural Heritage list. Today, it symbolizes friendship and hospitality. If you ever have the chance, try some and get a memorable taste of Turkish culture.

請根據選文內容，從文章中選出一個單詞（word），填入下列句子的空格，並視語法需要作適當的字形變化，使句子語意完整、語法正確，且符合全文文意。

Turkish coffee plays an essential role in Turkish culture, and also represents a ＿＿＿＿ of friendship and hospitality showing in Turkish's life.$r$, $r$[]$r$::jsonb, $r$["symbol"]$r$::jsonb, $r$正確答案：symbol。$r$, $r${"blanks": [{"hint": "", "points": 2, "answers": ["symbol"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$b6f1e50912d17ed050add89a6a4f6b1d10acffdeaeff99b78a205a3fd45fa396$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b6f1e50912d17ed050add89a6a4f6b1d10acffdeaeff99b78a205a3fd45fa396$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-68 題】
In Turkey, the traditions concerning coffee are an important part of the nation's culture. Coffee was introduced to Turkey in the sixteenth century during the Ottoman Empire. And the coffee's brewing method has stayed the same to this day.

To make Turkish coffee, you need freshly roasted coffee beans, which are ground into a fine powder. This powder is mixed with cold water in a special pot that has a long handle. Next, the small pot is put in hot sand until the coffee begins to foam. Just before it boils over, the pot is removed from the sand, and the coffee—grounds and all—is poured into tiny cups.

This process makes Turkish coffee quite strong, which is one reason that people usually have a glass of water with their coffee. Another reason is that a drink of water helps cleanse the mouth so that the coffee's strong flavor can be better appreciated. This quality of Turkish coffee makes it suitable to enjoy with sweets, which is why the hot drink is commonly enjoyed with treats like Turkish delight.

Enjoying coffee socially is a key element of Turkish culture. For example, after becoming engaged, a woman will serve her fiancé and his parents coffee. However, before she does this, she will put salt in her fiancé's coffee only. To show he's ready to marry the woman, the man must finish his coffee without making any complaints or funny faces. Turkish people say that "a good cup of coffee will be remembered for 40 years." This saying is based on an old story about a Turkish coffee seller. One day, he served a Greek captain some delicious coffee. Forty years later, when Turkey and Greece were at war, the coffee seller was captured. Luckily, the captain found him and set him free. After so many years, the captain still remembered the coffee seller as a friend.

In 2013, Turkish coffee became the first drink to be included by UNESCO as part of its Intangible Cultural Heritage list. Today, it symbolizes friendship and hospitality. If you ever have the chance, try some and get a memorable taste of Turkish culture.

In the following sentence, what does "it" refer to?

Just before it boils over, the pot is removed from the sand, and the coffee—grounds and all—is poured into tiny cups. (paragraph 2)$r$, $r$["The hot sand.", "The fine powder.", "The freshly roasted coffee beans.", "The coffee powder and cold water."]$r$::jsonb, $r$["The coffee powder and cold water."]$r$::jsonb, $r$正確答案：(D)The coffee powder and cold water.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$49e46b4be74f995cc3f515414145a2bd4d337c570e6af56b7b87430a68bc0ddc$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$49e46b4be74f995cc3f515414145a2bd4d337c570e6af56b7b87430a68bc0ddc$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-68 題】
In Turkey, the traditions concerning coffee are an important part of the nation's culture. Coffee was introduced to Turkey in the sixteenth century during the Ottoman Empire. And the coffee's brewing method has stayed the same to this day.

To make Turkish coffee, you need freshly roasted coffee beans, which are ground into a fine powder. This powder is mixed with cold water in a special pot that has a long handle. Next, the small pot is put in hot sand until the coffee begins to foam. Just before it boils over, the pot is removed from the sand, and the coffee—grounds and all—is poured into tiny cups.

This process makes Turkish coffee quite strong, which is one reason that people usually have a glass of water with their coffee. Another reason is that a drink of water helps cleanse the mouth so that the coffee's strong flavor can be better appreciated. This quality of Turkish coffee makes it suitable to enjoy with sweets, which is why the hot drink is commonly enjoyed with treats like Turkish delight.

Enjoying coffee socially is a key element of Turkish culture. For example, after becoming engaged, a woman will serve her fiancé and his parents coffee. However, before she does this, she will put salt in her fiancé's coffee only. To show he's ready to marry the woman, the man must finish his coffee without making any complaints or funny faces. Turkish people say that "a good cup of coffee will be remembered for 40 years." This saying is based on an old story about a Turkish coffee seller. One day, he served a Greek captain some delicious coffee. Forty years later, when Turkey and Greece were at war, the coffee seller was captured. Luckily, the captain found him and set him free. After so many years, the captain still remembered the coffee seller as a friend.

In 2013, Turkish coffee became the first drink to be included by UNESCO as part of its Intangible Cultural Heritage list. Today, it symbolizes friendship and hospitality. If you ever have the chance, try some and get a memorable taste of Turkish culture.

Which is NOT the reason why Turkish coffee is usually served with a glass of water?$r$, $r$["To better enjoy the sweets.", "To cool down the coffee.", "The taste of coffee is strong.", "To cleanse the mouth."]$r$::jsonb, $r$["To cool down the coffee."]$r$::jsonb, $r$正確答案：(B)To cool down the coffee.。$r$, $r${"paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$81a911ec0805d3d32fb9eefcb6df26946064fc3fbdd7f9a733df03b9d689661c$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$81a911ec0805d3d32fb9eefcb6df26946064fc3fbdd7f9a733df03b9d689661c$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 65-68 題】
In Turkey, the traditions concerning coffee are an important part of the nation's culture. Coffee was introduced to Turkey in the sixteenth century during the Ottoman Empire. And the coffee's brewing method has stayed the same to this day.

To make Turkish coffee, you need freshly roasted coffee beans, which are ground into a fine powder. This powder is mixed with cold water in a special pot that has a long handle. Next, the small pot is put in hot sand until the coffee begins to foam. Just before it boils over, the pot is removed from the sand, and the coffee—grounds and all—is poured into tiny cups.

This process makes Turkish coffee quite strong, which is one reason that people usually have a glass of water with their coffee. Another reason is that a drink of water helps cleanse the mouth so that the coffee's strong flavor can be better appreciated. This quality of Turkish coffee makes it suitable to enjoy with sweets, which is why the hot drink is commonly enjoyed with treats like Turkish delight.

Enjoying coffee socially is a key element of Turkish culture. For example, after becoming engaged, a woman will serve her fiancé and his parents coffee. However, before she does this, she will put salt in her fiancé's coffee only. To show he's ready to marry the woman, the man must finish his coffee without making any complaints or funny faces. Turkish people say that "a good cup of coffee will be remembered for 40 years." This saying is based on an old story about a Turkish coffee seller. One day, he served a Greek captain some delicious coffee. Forty years later, when Turkey and Greece were at war, the coffee seller was captured. Luckily, the captain found him and set him free. After so many years, the captain still remembered the coffee seller as a friend.

In 2013, Turkish coffee became the first drink to be included by UNESCO as part of its Intangible Cultural Heritage list. Today, it symbolizes friendship and hospitality. If you ever have the chance, try some and get a memorable taste of Turkish culture.

According to the passage, please choose the correct statements about Turkish coffee from the following statements.$r$, $r$["Turkish coffee is on the list of Intangible Cultural Heritage.", "A Turkish woman will serve her family coffee with salt before getting engaged.", "People often separate the coffee and its grounds to make the flavor better.", "A Greek captain captured a Turkish coffee seller to serve the soldiers coffee.", "The method of making Turkish coffee remains the same as that in the 16th century.", "The coffee is made with the heat from the hot sand instead of the stove."]$r$::jsonb, $r$["Turkish coffee is on the list of Intangible Cultural Heritage.", "The method of making Turkish coffee remains the same as that in the 16th century.", "The coffee is made with the heat from the hot sand instead of the stove."]$r$::jsonb, $r$正確答案：(A)Turkish coffee is on the list of Intangible Cultural Heritage.、(E)The method of making Turkish coffee remains the same as that in the 16th century.、(F)The coffee is made with the heat from the hot sand instead of the stove.。$r$, $r${"pickCount": 3, "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "65-68"}$r$::jsonb, $r$78d432a89c6b94b7005e5a259d97585ef0bd79629780d60c089825aed55b5423$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78d432a89c6b94b7005e5a259d97585ef0bd79629780d60c089825aed55b5423$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 69-72 題】
In preparation for the upcoming exam, students decided to s________n (69) their understanding of the material by studying regularly every day. Despite facing some challenges along the way, such as difficulty understanding certain concepts i________y (70), they remained determined. With the support of their friends and family, they continued to work hard and eventually s________ded (71) in achieving a high score on the exam, feeling a great sense of p________e (72) in their accomplishment.

In preparation for the upcoming exam, students decided to ＿＿＿＿ their understanding of the material by studying regularly every day.$r$, $r$[]$r$::jsonb, $r$["strengthen"]$r$::jsonb, $r$正確答案：strengthen。$r$, $r${"blanks": [{"hint": "s_____n", "points": 1, "answers": ["strengthen"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "69-72"}$r$::jsonb, $r$27dae81a0758c9ecbfde5bb1ab52d8b665ddf3917186e4189215fbbf5df83212$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$27dae81a0758c9ecbfde5bb1ab52d8b665ddf3917186e4189215fbbf5df83212$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 69-72 題】
In preparation for the upcoming exam, students decided to s________n (69) their understanding of the material by studying regularly every day. Despite facing some challenges along the way, such as difficulty understanding certain concepts i________y (70), they remained determined. With the support of their friends and family, they continued to work hard and eventually s________ded (71) in achieving a high score on the exam, feeling a great sense of p________e (72) in their accomplishment.

Despite facing some challenges along the way, such as difficulty understanding certain concepts ＿＿＿＿, they remained determined.$r$, $r$[]$r$::jsonb, $r$["immediately"]$r$::jsonb, $r$正確答案：immediately。$r$, $r${"blanks": [{"hint": "i_____y", "points": 1, "answers": ["immediately"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "69-72"}$r$::jsonb, $r$61c580e2c575942cb72f58ae744aab273d5bdd6c177c2b50e851b828e5eaabb4$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$61c580e2c575942cb72f58ae744aab273d5bdd6c177c2b50e851b828e5eaabb4$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 69-72 題】
In preparation for the upcoming exam, students decided to s________n (69) their understanding of the material by studying regularly every day. Despite facing some challenges along the way, such as difficulty understanding certain concepts i________y (70), they remained determined. With the support of their friends and family, they continued to work hard and eventually s________ded (71) in achieving a high score on the exam, feeling a great sense of p________e (72) in their accomplishment.

With the support of their friends and family, they continued to work hard and eventually ＿＿＿＿ in achieving a high score on the exam, feeling a great sense of pride in their accomplishment.$r$, $r$[]$r$::jsonb, $r$["succeeded"]$r$::jsonb, $r$正確答案：succeeded。$r$, $r${"blanks": [{"hint": "s_____ded", "points": 1, "answers": ["succeeded"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "69-72"}$r$::jsonb, $r$20ab13602dcb0643de4edb33bd0ac94b47eff00ad32da9bf7ebed03a0f2af434$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$20ab13602dcb0643de4edb33bd0ac94b47eff00ad32da9bf7ebed03a0f2af434$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 69-72 題】
In preparation for the upcoming exam, students decided to s________n (69) their understanding of the material by studying regularly every day. Despite facing some challenges along the way, such as difficulty understanding certain concepts i________y (70), they remained determined. With the support of their friends and family, they continued to work hard and eventually s________ded (71) in achieving a high score on the exam, feeling a great sense of p________e (72) in their accomplishment.

With the support of their friends and family, they continued to work hard and eventually succeeded (71) in achieving a high score on the exam, feeling a great sense of ＿＿＿＿ in their accomplishment.$r$, $r$[]$r$::jsonb, $r$["pride"]$r$::jsonb, $r$正確答案：pride。$r$, $r${"blanks": [{"hint": "p_____e", "points": 1, "answers": ["pride"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2", "group": "69-72"}$r$::jsonb, $r$2121c585fb41c45854afa4b535d9a7d2aa2d4b974a13aedfd0d84abf83f900cd$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2121c585fb41c45854afa4b535d9a7d2aa2d4b974a13aedfd0d84abf83f900cd$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$I felt a weight off my shoulders after the doctor ＿＿＿＿ me that I didn't have any serious medical problems.$r$, $r$[]$r$::jsonb, $r$["informed"]$r$::jsonb, $r$正確答案：informed。$r$, $r${"blanks": [{"hint": "i_____med", "points": 1, "answers": ["informed"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6aa1826f153d3f88e576f70d0730f5613bcd3397d71bd4567a343553f5c66b5b$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6aa1826f153d3f88e576f70d0730f5613bcd3397d71bd4567a343553f5c66b5b$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Children are naturally ＿＿＿＿ about everything around them and ask questions.$r$, $r$[]$r$::jsonb, $r$["curious"]$r$::jsonb, $r$正確答案：curious。$r$, $r${"blanks": [{"hint": "c_____s", "points": 1, "answers": ["curious"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$ea6c107830fed3fe9ed57dddba2b1d2cd968e32445c08cc976c8bebbddfc81ae$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea6c107830fed3fe9ed57dddba2b1d2cd968e32445c08cc976c8bebbddfc81ae$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The train now ＿＿＿＿ from platform 3 is the 10:30 one to Tainan.$r$, $r$[]$r$::jsonb, $r$["departing"]$r$::jsonb, $r$正確答案：departing。$r$, $r${"blanks": [{"hint": "d_____ting", "points": 1, "answers": ["departing"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$17a3ae6dff0d5b29f85fcfcc02f3b5ff712653fdc5f6aa1fcdc6142ba00f74e5$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$17a3ae6dff0d5b29f85fcfcc02f3b5ff712653fdc5f6aa1fcdc6142ba00f74e5$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Doctors tried ＿＿＿＿ to reduce the swelling in her brain. They did their best, but still failed.$r$, $r$[]$r$::jsonb, $r$["desperately"]$r$::jsonb, $r$正確答案：desperately。$r$, $r${"blanks": [{"hint": "d_____tely", "points": 1, "answers": ["desperately"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$5d7503982c011663725c31fe8d09295474d5c12c4ef146469c336eb25c50e86d$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5d7503982c011663725c31fe8d09295474d5c12c4ef146469c336eb25c50e86d$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The twin sisters look so much alike that it's often difficult to ＿＿＿＿ one from the other.$r$, $r$[]$r$::jsonb, $r$["distinguish"]$r$::jsonb, $r$正確答案：distinguish。$r$, $r${"blanks": [{"hint": "d_____sh", "points": 1, "answers": ["distinguish"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$6dec9ab4bfa78c38697e641bf4f2699a973a41aa3cd09720d1d012289aaebe82$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6dec9ab4bfa78c38697e641bf4f2699a973a41aa3cd09720d1d012289aaebe82$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The individuality of each child should be encouraged and valued. It does more harm than good for parents to make a ＿＿＿＿ between different children.$r$, $r$[]$r$::jsonb, $r$["comparison"]$r$::jsonb, $r$正確答案：comparison。$r$, $r${"blanks": [{"hint": "c_____n", "points": 1, "answers": ["comparison"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$ebd41d881d7c35e4fbc29d1ea5dbffbb81f80e7f3d83ef203d84a0ca0dfb64c8$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ebd41d881d7c35e4fbc29d1ea5dbffbb81f80e7f3d83ef203d84a0ca0dfb64c8$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$I am in charge of the whole project, so anything that goes wrong with it is ＿＿＿＿ on me.$r$, $r$[]$r$::jsonb, $r$["blamed"]$r$::jsonb, $r$正確答案：blamed。$r$, $r${"blanks": [{"hint": "b_____ed", "points": 1, "answers": ["blamed"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$282f3b8bf62ffce33b4838d09e11b4655fbf7f695a969c91e67dfeaff4150470$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$282f3b8bf62ffce33b4838d09e11b4655fbf7f695a969c91e67dfeaff4150470$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Our survey ＿＿＿＿ that one in four children is bullied at school.$r$, $r$[]$r$::jsonb, $r$["indicates"]$r$::jsonb, $r$正確答案：indicates。$r$, $r${"blanks": [{"hint": "i_____es", "points": 1, "answers": ["indicates"]}], "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$da6fa83b3024a3be218a19e6bddb59d24d599fdb32efee5674e1a4412771b4ad$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$da6fa83b3024a3be218a19e6bddb59d24d599fdb32efee5674e1a4412771b4ad$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$John __(1)__ (1%) a lazy student before he met his math teacher. He didn't __(2)__ (2%) his classmates did. Now he __(3)__ (1%). He focuses more in class.
在遇見他的數學老師之前，John一直是個懶惰的學生。他不會花和其他同學一樣多的時間讀書。他現在已經改變。他更專注在課堂上。(4%)(每格不限字數，錯一字扣0.5分。)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$used to be / spend as/so much time studying/on studies as / has changed$r$, $r${"referenceAnswer": "used to be / spend as/so much time studying/on studies as / has changed", "maxPoints": 4, "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$a66763f6b298db045d0ccc63d07d327951900addb076f67522dba95c46c93238$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a66763f6b298db045d0ccc63d07d327951900addb076f67522dba95c46c93238$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-2 第一次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L1-L3；Review 1；Live雜誌二月 Week 2-4 及三月 Week 1$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$________________________________________________________________________
就是他的老師從未放棄他，所以他開始認真讀書要讓他的老師以他為榮。(4%)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$It was his teacher that never gave up on him, so he started to study hard to make his teacher proud of him.$r$, $r${"referenceAnswer": "It was his teacher that never gave up on him, so he started to study hard to make his teacher proud of him.", "maxPoints": 4, "paperNumber": "112-2", "paper": "高一 下學期 第一次段考", "source": "minglun-112-2"}$r$::jsonb, $r$4435688e8062fd3e9b7906cc5849d0093302298b3dfaf262bfaf4fa0d36a7edd$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4435688e8062fd3e9b7906cc5849d0093302298b3dfaf262bfaf4fa0d36a7edd$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4f38cda3e27ae3a189fc820447601bb658041aaf1efdd259c53e82f197b8db64$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e4b7175d4a939a079e1ad677b9281dbb46534c623c8261f1b49f2fab76a3e228$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$09b15e9b0706372e1ae2d82ec2499fdb24872d047a47148054a6fb822a1da1cf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eb86ab3e6510cdf7576c5b3bc40065b08cccf290ae4bfd0b930a241c846fcccf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d9e62247b30b28e812d01a885052ee037c8716a77894d574a33c73524f634b8d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7dad84feceaa43298b30f633b36ffc25dfb2b3ff3e6ac62b3b02da8b8bb91560$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3b70e7a91773a836d1fe5ef937e7ca9700d1db3f93ee0e4788684ddc9f9e9cff$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b7e6445cfa6e4e19b37de0e155fb4ff14a4834dd322373e76d4e69ec27bdea2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$650e209e136f8db29b8d25e2f9baa75af00d9130980b9a292a23a899513094f4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$822428bc31d130a2fa83712aac9b3add716fb0e59d6e3763503fa6e5a73f778c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b0f918a6c9e5f9f6c79c66d2fff86aba49a3ba9ba35b3d29d9c340ac77cb020b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b5ffd4e6389fd8b329227fadc04454b342b1e39a32b9a03b02bd1e0cafe3f53e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c9034e28bb0dde821a6c1765d2ee3f5980cd126a4b57c2a6f632832346740ce5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3993670a5bfff0c19b9582d4400b7647eeede57da2f711c8aac7278c82f502ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$231b259bce15795a62cc9d92161fcc623eaa7902c3c088d57c12025383ccc24e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bab99c67c866fa4c66b3d58dc6d09ee95d1166585c5883e4df81a987c9e8c334$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$82cabb06f64539cee478d03ecca060eb949ceff0003d10c58ae07fc179db3a14$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e4fb584f605f123c5de8e23573433d2e787408950fea50dadd40db9995425f1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$90983a6826b5db1db5b63a8aee59a506d0f0862735825bb1a93003e76d07fb77$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f5c2f122bb76901c350950c75268771b1f3918adbcb6b1da1e65ab83ece91ef9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$75456be8bc0e58bb0833a3e9e6f73c01c715b4a2ef944375faf16555a67effe8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb0b32c7cdeafe7d22ab7958bdbf3a72cbe5887d0a060b567409b416965643f4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$575af991ae22ce82b2164c1827d969c276e65e4f3de268181f175044a9b3e814$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$210744df50d4377075387ef273534351903f1e24bb06173734cf12854a42917b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6ab1c54bac9ab98c3fde5d87d0e747d3a8d14f83391f014ed8b73880596f127a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1b8b5af104530f1ba4597d7ebeaca1ca8db5844b6315e6905d9a86a1396e6090$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c2ad601ddda5d898ccf67836096150bfde4b764763ed74c23165ea341a1e91b4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e4d04628daf95874a670964413a1a6a8cec4426ed938736d31f348b04e5a20af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bdc55977a5bf3bac92b391943804f174906e0a21ba7cd376ea365c4ddf34bb0b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e7b6c431f00b4ce11c14ac102f45346cceb9515fcdd29c6def3c4394d496ed3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4938f21dd8b7d570a95d503eed4d967dab8145bea0701a56b3d73ef109ceaf4f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$164acbe6d67683b46aa772968bdc4a0216a3a29ae94b59d10b17313ec782e599$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31656a4d77cece21f97dfa75b6628851d311b28dc392febcd1b3af9b29cef772$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$47278d94d49163ab905e585ff2a55a8a6cec92d878cd3f0c8b16621ab38aa72f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c10ff1f4970ec578b81835720066c1e3ecb348bd1aab21cfa71bfc9f89eadfad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ac9589d6bc22b0c6500b3cc40e3afe551c1dd2809eb6193dc4ce0bea4d18aee4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5c0c7f7a93f589349ae810fcf6745530971612a88c88fc1c5c552438d6b4c1ca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ee42f6b64b1f322ef7efbb43be5886143e767b4287dd1cd95c990feec0499f51$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$43290bdd5c49fcdb0493b8ce30e2570ba2a6ba730c1125c288afdbfa841e089a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bb3161c6db4f6f7edbab363f859bb7e2e229c2c56c35253ea92ac38d4673deb4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$75bb904276534f7288496a48dc2de128bb94dd71266381be6d2cddf0965289e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bf9b73e9c0d153d9f1c486ffb3581cd626a7c2835203c1c9deb1bb01b02495c6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f8d7aa3d2544483b12e2b7cc31d9026b89e883c5be0579c78f88e2b4f68a48d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b94f0000c43dfc67ece7885ac67995460b242bab53c670dee9f80d8389e76475$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5478f13798105ffaa5a459ee11a92ab5bedb7dd83857938b604afc980332a6ce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2983ec2fded9654ecc32eb37381cd597c83f9100890a4fa84ff9243df55670c6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7b379205bdf47e681dcc61c1aae8021ceabe78ebaa15a4f4345ed367dafdb33b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4f3be4fc08de64caa612c2205e67cdd6a54905a90cce24ec209c8a4966af3dcd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1ce3161e90df897fe5fea79c4d7b9d77d21fa64d261e541c7b75fc2b952e7314$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a5b94ceab1a9b9ea1f9633a07743ecedcf5835bd08bc88dedba28f576e25c7b0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aa2db2395b901c3d9a13d4e98548e521c94e1409f1a31f76d0d82f2da6437424$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6e566e900ca0a08c4a75df43b0d80d9f40acb86c0ddd94544ccd1668e670887f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99eb535d2cc6ed0271218580305f81ea2286bf885a541a8d8461f5ba32074f9f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bc46a1ad146e79071ce5240ff17b19f16db289d65a5f309dad0482af75d53ca1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e5c397780101b55ceaeed28ec8e2c46bbc103a91fb064f75af42842f559de625$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$775f74aeaf88b5690702a57bac31b90fb21173ace6e843fc7b208704af7b6af4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3aa4e4163fa0b211a7597ee8463b19e1e9e8f6d9126a29f6b2e42f7137270fe9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e84f80cfefde84964d327829d4031d7ae22d5993ab958401c729c5e8b363b8a6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0ca182574138f9ed6c851f03c61f450d35fb150fbdfa679a8b7c2a4b6e75151e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a45bd20663b48b1f8cb6d8976d6df2d6e63f7b4cc5639945070dbf84918a5b44$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bfa54c540675a4d54f418ba5471403b4205389b1fb98f4812cd86ad9f96dd872$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5fca070cb5300f529600227c2645df84960df25067b17ea0fb1736ec8373bb70$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$282ed177341b58de85c79edf1fc30bcb563bc151a5965f864c8bf3679efc7971$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d80884e1e6cca0ac5d74245254dff2c41a13979d005840b7cf3e0c0f86c2bfc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b6f1e50912d17ed050add89a6a4f6b1d10acffdeaeff99b78a205a3fd45fa396$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$49e46b4be74f995cc3f515414145a2bd4d337c570e6af56b7b87430a68bc0ddc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$81a911ec0805d3d32fb9eefcb6df26946064fc3fbdd7f9a733df03b9d689661c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78d432a89c6b94b7005e5a259d97585ef0bd79629780d60c089825aed55b5423$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$27dae81a0758c9ecbfde5bb1ab52d8b665ddf3917186e4189215fbbf5df83212$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$61c580e2c575942cb72f58ae744aab273d5bdd6c177c2b50e851b828e5eaabb4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$20ab13602dcb0643de4edb33bd0ac94b47eff00ad32da9bf7ebed03a0f2af434$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2121c585fb41c45854afa4b535d9a7d2aa2d4b974a13aedfd0d84abf83f900cd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6aa1826f153d3f88e576f70d0730f5613bcd3397d71bd4567a343553f5c66b5b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea6c107830fed3fe9ed57dddba2b1d2cd968e32445c08cc976c8bebbddfc81ae$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$17a3ae6dff0d5b29f85fcfcc02f3b5ff712653fdc5f6aa1fcdc6142ba00f74e5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5d7503982c011663725c31fe8d09295474d5c12c4ef146469c336eb25c50e86d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6dec9ab4bfa78c38697e641bf4f2699a973a41aa3cd09720d1d012289aaebe82$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ebd41d881d7c35e4fbc29d1ea5dbffbb81f80e7f3d83ef203d84a0ca0dfb64c8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$282f3b8bf62ffce33b4838d09e11b4655fbf7f695a969c91e67dfeaff4150470$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da6fa83b3024a3be218a19e6bddb59d24d599fdb32efee5674e1a4412771b4ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a66763f6b298db045d0ccc63d07d327951900addb076f67522dba95c46c93238$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$67b43fbf-0f68-4b49-b93c-be3fd485c704$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6af2c3f2-3dcc-489e-908e-8b761afec575", "source": "minglun-112-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4435688e8062fd3e9b7906cc5849d0093302298b3dfaf262bfaf4fa0d36a7edd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4f38cda3e27ae3a189fc820447601bb658041aaf1efdd259c53e82f197b8db64$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e4b7175d4a939a079e1ad677b9281dbb46534c623c8261f1b49f2fab76a3e228$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$09b15e9b0706372e1ae2d82ec2499fdb24872d047a47148054a6fb822a1da1cf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eb86ab3e6510cdf7576c5b3bc40065b08cccf290ae4bfd0b930a241c846fcccf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d9e62247b30b28e812d01a885052ee037c8716a77894d574a33c73524f634b8d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7dad84feceaa43298b30f633b36ffc25dfb2b3ff3e6ac62b3b02da8b8bb91560$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3b70e7a91773a836d1fe5ef937e7ca9700d1db3f93ee0e4788684ddc9f9e9cff$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b7e6445cfa6e4e19b37de0e155fb4ff14a4834dd322373e76d4e69ec27bdea2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$650e209e136f8db29b8d25e2f9baa75af00d9130980b9a292a23a899513094f4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$822428bc31d130a2fa83712aac9b3add716fb0e59d6e3763503fa6e5a73f778c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b0f918a6c9e5f9f6c79c66d2fff86aba49a3ba9ba35b3d29d9c340ac77cb020b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b5ffd4e6389fd8b329227fadc04454b342b1e39a32b9a03b02bd1e0cafe3f53e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c9034e28bb0dde821a6c1765d2ee3f5980cd126a4b57c2a6f632832346740ce5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3993670a5bfff0c19b9582d4400b7647eeede57da2f711c8aac7278c82f502ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$231b259bce15795a62cc9d92161fcc623eaa7902c3c088d57c12025383ccc24e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bab99c67c866fa4c66b3d58dc6d09ee95d1166585c5883e4df81a987c9e8c334$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$82cabb06f64539cee478d03ecca060eb949ceff0003d10c58ae07fc179db3a14$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e4fb584f605f123c5de8e23573433d2e787408950fea50dadd40db9995425f1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$90983a6826b5db1db5b63a8aee59a506d0f0862735825bb1a93003e76d07fb77$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f5c2f122bb76901c350950c75268771b1f3918adbcb6b1da1e65ab83ece91ef9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$75456be8bc0e58bb0833a3e9e6f73c01c715b4a2ef944375faf16555a67effe8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb0b32c7cdeafe7d22ab7958bdbf3a72cbe5887d0a060b567409b416965643f4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$575af991ae22ce82b2164c1827d969c276e65e4f3de268181f175044a9b3e814$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$210744df50d4377075387ef273534351903f1e24bb06173734cf12854a42917b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6ab1c54bac9ab98c3fde5d87d0e747d3a8d14f83391f014ed8b73880596f127a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1b8b5af104530f1ba4597d7ebeaca1ca8db5844b6315e6905d9a86a1396e6090$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c2ad601ddda5d898ccf67836096150bfde4b764763ed74c23165ea341a1e91b4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e4d04628daf95874a670964413a1a6a8cec4426ed938736d31f348b04e5a20af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bdc55977a5bf3bac92b391943804f174906e0a21ba7cd376ea365c4ddf34bb0b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e7b6c431f00b4ce11c14ac102f45346cceb9515fcdd29c6def3c4394d496ed3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4938f21dd8b7d570a95d503eed4d967dab8145bea0701a56b3d73ef109ceaf4f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$164acbe6d67683b46aa772968bdc4a0216a3a29ae94b59d10b17313ec782e599$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31656a4d77cece21f97dfa75b6628851d311b28dc392febcd1b3af9b29cef772$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$47278d94d49163ab905e585ff2a55a8a6cec92d878cd3f0c8b16621ab38aa72f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c10ff1f4970ec578b81835720066c1e3ecb348bd1aab21cfa71bfc9f89eadfad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ac9589d6bc22b0c6500b3cc40e3afe551c1dd2809eb6193dc4ce0bea4d18aee4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5c0c7f7a93f589349ae810fcf6745530971612a88c88fc1c5c552438d6b4c1ca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ee42f6b64b1f322ef7efbb43be5886143e767b4287dd1cd95c990feec0499f51$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$43290bdd5c49fcdb0493b8ce30e2570ba2a6ba730c1125c288afdbfa841e089a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bb3161c6db4f6f7edbab363f859bb7e2e229c2c56c35253ea92ac38d4673deb4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$75bb904276534f7288496a48dc2de128bb94dd71266381be6d2cddf0965289e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bf9b73e9c0d153d9f1c486ffb3581cd626a7c2835203c1c9deb1bb01b02495c6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f8d7aa3d2544483b12e2b7cc31d9026b89e883c5be0579c78f88e2b4f68a48d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b94f0000c43dfc67ece7885ac67995460b242bab53c670dee9f80d8389e76475$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5478f13798105ffaa5a459ee11a92ab5bedb7dd83857938b604afc980332a6ce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2983ec2fded9654ecc32eb37381cd597c83f9100890a4fa84ff9243df55670c6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7b379205bdf47e681dcc61c1aae8021ceabe78ebaa15a4f4345ed367dafdb33b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4f3be4fc08de64caa612c2205e67cdd6a54905a90cce24ec209c8a4966af3dcd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1ce3161e90df897fe5fea79c4d7b9d77d21fa64d261e541c7b75fc2b952e7314$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a5b94ceab1a9b9ea1f9633a07743ecedcf5835bd08bc88dedba28f576e25c7b0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aa2db2395b901c3d9a13d4e98548e521c94e1409f1a31f76d0d82f2da6437424$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6e566e900ca0a08c4a75df43b0d80d9f40acb86c0ddd94544ccd1668e670887f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99eb535d2cc6ed0271218580305f81ea2286bf885a541a8d8461f5ba32074f9f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bc46a1ad146e79071ce5240ff17b19f16db289d65a5f309dad0482af75d53ca1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e5c397780101b55ceaeed28ec8e2c46bbc103a91fb064f75af42842f559de625$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$775f74aeaf88b5690702a57bac31b90fb21173ace6e843fc7b208704af7b6af4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3aa4e4163fa0b211a7597ee8463b19e1e9e8f6d9126a29f6b2e42f7137270fe9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e84f80cfefde84964d327829d4031d7ae22d5993ab958401c729c5e8b363b8a6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0ca182574138f9ed6c851f03c61f450d35fb150fbdfa679a8b7c2a4b6e75151e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a45bd20663b48b1f8cb6d8976d6df2d6e63f7b4cc5639945070dbf84918a5b44$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bfa54c540675a4d54f418ba5471403b4205389b1fb98f4812cd86ad9f96dd872$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5fca070cb5300f529600227c2645df84960df25067b17ea0fb1736ec8373bb70$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$282ed177341b58de85c79edf1fc30bcb563bc151a5965f864c8bf3679efc7971$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d80884e1e6cca0ac5d74245254dff2c41a13979d005840b7cf3e0c0f86c2bfc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b6f1e50912d17ed050add89a6a4f6b1d10acffdeaeff99b78a205a3fd45fa396$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$49e46b4be74f995cc3f515414145a2bd4d337c570e6af56b7b87430a68bc0ddc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$81a911ec0805d3d32fb9eefcb6df26946064fc3fbdd7f9a733df03b9d689661c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78d432a89c6b94b7005e5a259d97585ef0bd79629780d60c089825aed55b5423$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$27dae81a0758c9ecbfde5bb1ab52d8b665ddf3917186e4189215fbbf5df83212$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$61c580e2c575942cb72f58ae744aab273d5bdd6c177c2b50e851b828e5eaabb4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$20ab13602dcb0643de4edb33bd0ac94b47eff00ad32da9bf7ebed03a0f2af434$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2121c585fb41c45854afa4b535d9a7d2aa2d4b974a13aedfd0d84abf83f900cd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6aa1826f153d3f88e576f70d0730f5613bcd3397d71bd4567a343553f5c66b5b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea6c107830fed3fe9ed57dddba2b1d2cd968e32445c08cc976c8bebbddfc81ae$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$17a3ae6dff0d5b29f85fcfcc02f3b5ff712653fdc5f6aa1fcdc6142ba00f74e5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5d7503982c011663725c31fe8d09295474d5c12c4ef146469c336eb25c50e86d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6dec9ab4bfa78c38697e641bf4f2699a973a41aa3cd09720d1d012289aaebe82$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ebd41d881d7c35e4fbc29d1ea5dbffbb81f80e7f3d83ef203d84a0ca0dfb64c8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$282f3b8bf62ffce33b4838d09e11b4655fbf7f695a969c91e67dfeaff4150470$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da6fa83b3024a3be218a19e6bddb59d24d599fdb32efee5674e1a4412771b4ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a66763f6b298db045d0ccc63d07d327951900addb076f67522dba95c46c93238$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-2 第一次期中考 英文$r$, $r${"paperNumber": 82, "source": "minglun-112-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4435688e8062fd3e9b7906cc5849d0093302298b3dfaf262bfaf4fa0d36a7edd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
