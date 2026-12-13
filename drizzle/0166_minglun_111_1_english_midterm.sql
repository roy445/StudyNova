-- 明倫高中 111-1 第三次期中考 英文（高一，111 學年度第 1 學期，第三次期中考）：
-- 97 questions, 1 point each (target_score 97:
-- 61 single-choice (46 four-option + 15 discourse-structure with a
-- shared 5-sentence bank) + 36 fill-in (Q41-76 passage completion).
-- Source: Wei's own paper (臺北市立明倫高中 111 學年度第 1 學期第三次期中考
-- 高一英文科試題卷，適用班級 101-115，考試範圍：龍騰版第一冊 L7-L9 + Review 3
-- 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13，【試題共 4 頁】，共 6 頁
-- 含答案表 1 頁）。題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、
-- 未生成任何題目；答案取自試卷第 5 頁答案表（已逐題核對：97 題答案皆對應其
-- 選項或題組選項銀行，無不符）。解析僅為最簡事實：正確選項的字母與其選項原文，
-- 不做推論、不寫分析。
--
-- GRADE: 1 (高一， header 高一英文科試題卷）. Grade IS in the SQL:
-- formal_scope.grade = 1 and question_banks.grade = "1".
-- SEMESTER: 第 1 學期 (上學期）. Stored in this SQL as formal_scope
-- "semester": 1 (1 = 上學期, 2 = 下學期; decided 2026-12-12 — formalScope
-- is jsonb, no migration needed; /exam-hubs/available returns formalScope).
-- Recorded in the transcription JSONs ("semester": "上學期") and
-- transcription.md, and in this header as provenance.
--
-- SCORE: 1 point per question = raw count. The paper's section weights are
-- I 10% + II 30% + III 36% + IV 15% + V 9% = 100, but the timed-attempt
-- endpoint scores 1 pt per correct answer; target_score = 97 (the number of
-- questions in this migration (61 single + 36 fill), not the paper's 100).
-- Nothing converts to any other scale, no band / TOEIC / 學測 conversion,
-- no fake content.
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure.
-- The only table is the text table in V【A】 (Q92-93), transcribed as text
-- inside the 92-93 group passage. Nothing for Wei to upload.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 96 for Q97; all 97 questions
-- included, no gaps, created_at strictly increasing in paper order).
-- now() is constant inside one transaction, so without the offset all
-- 97 rows would tie and ORDER BY created_at (the
-- /exam-hubs/:id/questions endpoint) could return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role = 'owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as the admin exam-hub confirm flow.
--
-- COUNT RECONCILIATION (verified against the scanned paper, 6 pages):
--   I. Vocabulary Q1-10: 10 single-choice (4 options).
--   II. Cloze Test Q11-40: 30 single-choice, groups 11-20 (Christmas),
--     21-30 (graffiti), 31-40 (convenience stores).
--   III. 文意選填 Q41-76: 36 passage-completion items — IN this SQL as
--     fill-in (type "fill", one blank each, 1 pt each; storage format per
--     english-question-types-format.md). Stems carry the 【第 X-Y 題】 group
--     prefix but NOT the group passage (it contains the other blanks of
--     the group). Answers are the group option-bank texts.
--     Each fill carries metadata.wordBank (the group's printed
--     option list, display only; Wei 2026-12-12).
--   IV. 篇章結構 Q77-91: 15 discourse-structure items — IN this SQL as
--     single-choice (shared 5-sentence option bank per passage).
--   V. Reading Comprehension Q92-97: 6 single-choice, groups 92-93
--     (Thailand Day of the Dead) and 94-97 (Theodore Roosevelt).
--   TOTAL numbered items: 97. In this SQL: 61 single-choice + 36 fill = 97.
--   NOTE: section V is labelled 9% but holds only 6 numbered questions;
--   the section percentages (10+30+36+15+9) sum to 100 while numbered
--   items sum to 97. Transcribed as printed, not adjusted.
--
-- ANSWER-KEY COVERAGE: all 97 answers read from the paper's page-5 answer
-- table (header on that page says "第01次期末考" — a source typo; the
-- paper itself is 第三次期中考）. Q98-100 are blank on the key (no such
-- questions exist). Cross-check (this generator, fail-loud): every
-- single-choice answer letter exists in that question's options, and
-- every shared-bank answer exists in its group option bank — 0 mismatches.
-- LOW-CONFIDENCE ANSWERS: none. All 97 key entries legible.
-- UNCERTAIN READINGS / SOURCE TYPOS (transcribed verbatim, [sic], not fixed):
--   Q12 passage "are most Americans do"; Q16 "love ones"; Q20 "poor potential
--   kid's education"; Q23 "each piece of art works"; Q37 "The more visible the
--   product are"; Q41 passage "baguette's stick-shaped"; Q43 "carried the on
--   their backs"; Q46 passage "there nothing quite __46__ French" (missing "is");
--   Q53 passage "chicken's meet" (first sentence only; "chicken meat" spelled
--   correctly later); Q91 passage "but to read the letter".
--
-- INCLUDED FILL-IN (III. 文意選填, passage completion, shared option bank
-- per passage, single answer per blank): 36 items, Q41-76, type "fill",
-- 1 point each. Key answers by group (letter = group option-bank key,
-- answer stored as the option text):
--   Q41-46 (【A】 baguette): 41 A, 42 AB, 43 C, 44 E, 45 D, 46 B
--   Q47-52 (【B】 de-extinction): 47 AB, 48 A, 49 B, 50 C, 51 E, 52 D
--   Q53-59 (【C】 chicken): 53 AB, 54 AC, 55 A, 56 E, 57 B, 58 C, 59 D
--   Q60-66 (【D】 Bopiliao Historic Block): 60 AB, 61 AC, 62 A, 63 B, 64 C, 65 E, 66 D
--   Q67-76 (【E】 Beyond Beauty): 67 BC, 68 AB, 69 C, 70 D, 71 A, 72 AE, 73 E, 74 AD, 75 AC, 76 B
--   Multi-select: 0. Translation: 0. Image questions: 0.
--   Nothing held: all 97 numbered items are in this SQL.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$高一 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 111-1 第三次期中考 英文：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:dd6d06d8-5190-4c90-975a-061b9c4b1607$r$, $r$exam$r$, $r${"examHubId": "dd6d06d8-5190-4c90-975a-061b9c4b1607"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:dd6d06d8-5190-4c90-975a-061b9c4b1607$r$);

-- Exam hub (published, any school, grade 1, third midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$dd6d06d8-5190-4c90-975a-061b9c4b1607$r$::uuid, $r$高一 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 1, $r$第三次期中考$r$, 97, NULL, NULL, $r$published$r$, $r$高一 上學期 第三次段考: 97 questions (61 single-choice + 36 fill), 1 point each.$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "semester": 1, "subject": "英文", "examNumber": "第三次期中考", "chapters": ["龍騰版第一冊 L7-L9 + Review 3", "中級單字書 Level 2 Units 7,8", "Level 3 Unit 1", "LIVE 12/1-1/13"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 5820}$r$::jsonb, $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$dd6d06d8-5190-4c90-975a-061b9c4b1607$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$She's an active member of the Women's Institute and is always ______ talks for her local group.$r$, $r$["burdening", "founding", "unloading", "organizing"]$r$::jsonb, $r$["organizing"]$r$::jsonb, $r$正確答案：(D)organizing。$r$, $r${"paperNumber": 1, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$455e9732f70e636696f4feaf02903b9b33d3c1b9cb06fe658f8b210f4c1c2968$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$455e9732f70e636696f4feaf02903b9b33d3c1b9cb06fe658f8b210f4c1c2968$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$She has loads of natural ______ as a runner and with rigorous training she could be a world-beater.$r$, $r$["angle", "mood", "talent", "grain"]$r$::jsonb, $r$["talent"]$r$::jsonb, $r$正確答案：(C)talent。$r$, $r${"paperNumber": 2, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$885951da8dbd882c4805d93ae9c34f3a19bffe262f5feb31b059ff923dc9b7e1$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$885951da8dbd882c4805d93ae9c34f3a19bffe262f5feb31b059ff923dc9b7e1$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Our dog took ______ at the noise of the fireworks and ran indoors.$r$, $r$["command", "balance", "fright", "prayer"]$r$::jsonb, $r$["fright"]$r$::jsonb, $r$正確答案：(C)fright。$r$, $r${"paperNumber": 3, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$ec50e356e091647fd2e11a8f0902e393f737e114db0026b5fbaf15378b1e0f6f$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ec50e356e091647fd2e11a8f0902e393f737e114db0026b5fbaf15378b1e0f6f$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Six people have ______ that they will be attending and there're still ten people haven't replied yet.$r$, $r$["swung", "confirmed", "repaired", "recovered"]$r$::jsonb, $r$["confirmed"]$r$::jsonb, $r$正確答案：(B)confirmed。$r$, $r${"paperNumber": 4, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$4f4f458b952155f02c0c58cb5185d59532e450763fbdfb1b75f5dc968096ccdc$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4f4f458b952155f02c0c58cb5185d59532e450763fbdfb1b75f5dc968096ccdc$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$This week's broadcast ______ a report on victims of domestic violence.$r$, $r$["features", "values", "detects", "smooths"]$r$::jsonb, $r$["features"]$r$::jsonb, $r$正確答案：(A)features。$r$, $r${"paperNumber": 5, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$c6b6004f0f7ba87be693171331dd756e3ea24bf35bf868bdc8f52298bb482352$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c6b6004f0f7ba87be693171331dd756e3ea24bf35bf868bdc8f52298bb482352$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Don't get ______ about the dress - there's only a little stain on it.$r$, $r$["bitter", "scientific", "naughty", "upset"]$r$::jsonb, $r$["upset"]$r$::jsonb, $r$正確答案：(D)upset。$r$, $r${"paperNumber": 6, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$0deed1b3c69f2bfd3573774b8d224b9a01d3ea4be6e17a1f90ff674611cfd081$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0deed1b3c69f2bfd3573774b8d224b9a01d3ea4be6e17a1f90ff674611cfd081$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$We had a very ______ flight with no turbulence at all so everyone slept very soundly.$r$, $r$["childish", "gradual", "smooth", "valuable"]$r$::jsonb, $r$["smooth"]$r$::jsonb, $r$正確答案：(C)smooth。$r$, $r${"paperNumber": 7, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$c7c994a66ddf8eb9b3108e2bc07fd37dbf2bb6b5f56dfa3dbfba25c4ec4d0975$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c7c994a66ddf8eb9b3108e2bc07fd37dbf2bb6b5f56dfa3dbfba25c4ec4d0975$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Humans take longer to ______ than most other animals.$r$, $r$["arrest", "bind", "freeze", "mature"]$r$::jsonb, $r$["mature"]$r$::jsonb, $r$正確答案：(D)mature。$r$, $r${"paperNumber": 8, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$b0261fecc490b17c1e43ac8f0ff5139573546f4d04b7dc557bfc32c4e646ec48$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b0261fecc490b17c1e43ac8f0ff5139573546f4d04b7dc557bfc32c4e646ec48$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Whenever she goes out with her baby, she always takes a large ______ of baby food with her.$r$, $r$["supply", "hanger", "aircraft", "citizen"]$r$::jsonb, $r$["supply"]$r$::jsonb, $r$正確答案：(A)supply。$r$, $r${"paperNumber": 9, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$7592e816b59cd752630f7719259b4301d98160a86be9e5f71caa95f567423809$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7592e816b59cd752630f7719259b4301d98160a86be9e5f71caa95f567423809$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$She started studying English, but ______ to Law in her second year.$r$, $r$["hired", "switched", "elected", "stole"]$r$::jsonb, $r$["switched"]$r$::jsonb, $r$正確答案：(B)switched。$r$, $r${"paperNumber": 10, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1"}$r$::jsonb, $r$8432b1474b62d8763af0dd0467fe12f0841a12ca89252a2dd000057c5947f5a9$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8432b1474b62d8763af0dd0467fe12f0841a12ca89252a2dd000057c5947f5a9$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

A month before it, people will embark their __11__ decoration project.$r$, $r$["harmful", "proper", "obvious", "annual"]$r$::jsonb, $r$["annual"]$r$::jsonb, $r$正確答案：(D)annual。$r$, $r${"paperNumber": 11, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$be48d1d32a771465352cc6fce33814c1cc4df1ca47cda22001185a33cd332f66$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$be48d1d32a771465352cc6fce33814c1cc4df1ca47cda22001185a33cd332f66$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

You may wonder __12__ to celebrate Christmas in America.$r$, $r$["how", "why", "which", "what"]$r$::jsonb, $r$["how"]$r$::jsonb, $r$正確答案：(A)how。$r$, $r${"paperNumber": 12, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$bd4793e8d9c20eb8bf704fd980dc2cf915e69aad1955ab478edb8e80a0bd4233$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bd4793e8d9c20eb8bf704fd980dc2cf915e69aad1955ab478edb8e80a0bd4233$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

When Christmas __13__, Japanese will eat in KFC as a way of celebration.$r$, $r$["comes a long way", "looks for", "comes around", "gives up"]$r$::jsonb, $r$["comes around"]$r$::jsonb, $r$正確答案：(C)comes around。$r$, $r${"paperNumber": 13, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$b65332e770213b45b8ff3b6da42d8ebf57d5906e48cfa0cf7c1540347ef1fdeb$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b65332e770213b45b8ff3b6da42d8ebf57d5906e48cfa0cf7c1540347ef1fdeb$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

From this, you can see how successful a __14__ can achieve to impact people.$r$, $r$["commercial", "conservation", "industry", "destruction"]$r$::jsonb, $r$["commercial"]$r$::jsonb, $r$正確答案：(A)commercial。$r$, $r${"paperNumber": 14, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$d3458f3f52c45678546c44c1e16e03fd17aeff0368fe47dedc9efd8e8ab60659$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d3458f3f52c45678546c44c1e16e03fd17aeff0368fe47dedc9efd8e8ab60659$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under.$r$, $r$["almost", "barely", "often", "always"]$r$::jsonb, $r$["barely"]$r$::jsonb, $r$正確答案：(B)barely。$r$, $r${"paperNumber": 15, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$3ab170b533ca5de32b571defc0f96e4e2d50a496c399ac7deaf5e2cd0c5311bc$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3ab170b533ca5de32b571defc0f96e4e2d50a496c399ac7deaf5e2cd0c5311bc$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love.$r$, $r$["to deliver", "delivered", "have delivered", "delivering"]$r$::jsonb, $r$["delivered"]$r$::jsonb, $r$正確答案：(B)delivered。$r$, $r${"paperNumber": 16, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$8f3d2d01db821feaca87aca739e97db64e690ef19ed1467843b7280c85c18d4b$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8f3d2d01db821feaca87aca739e97db64e690ef19ed1467843b7280c85c18d4b$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount.$r$, $r$["shed", "urge", "profit", "compete"]$r$::jsonb, $r$["compete"]$r$::jsonb, $r$正確答案：(D)compete。$r$, $r${"paperNumber": 17, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$eba9ddaa7704a9f7887d21978e35bd11d0ee9eb9d65bac153dcb2134eaef36d7$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eba9ddaa7704a9f7887d21978e35bd11d0ee9eb9d65bac153dcb2134eaef36d7$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

People also makes it __18__ to shop at the end of the year.$r$, $r$["traditional", "traditionally", "traditionalized", "a tradition"]$r$::jsonb, $r$["a tradition"]$r$::jsonb, $r$正確答案：(D)a tradition。$r$, $r${"paperNumber": 18, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$434ce7040fd5a608cc4dbeb650176406c45f1e1456689dbdf165f6bc50492f43$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$434ce7040fd5a608cc4dbeb650176406c45f1e1456689dbdf165f6bc50492f43$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts.$r$, $r$["saw", "see", "have seen", "seeing"]$r$::jsonb, $r$["seeing"]$r$::jsonb, $r$正確答案：(D)seeing。$r$, $r${"paperNumber": 19, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$8315e31c1212a8d2f2985148eb82a3562c9bde703bc576bfadfdf104e8cf2510$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8315e31c1212a8d2f2985148eb82a3562c9bde703bc576bfadfdf104e8cf2510$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Christmas is everyone's favorite holiday in a year. A month before it, people will embark their __11__ decoration project. You may wonder __12__ to celebrate Christmas in America. To begin with, buying a real tree and decorating it with lights and bells are most Americans do. However, in different countries, people celebrate it differently. When Christmas __13__, Japanese will eat in KFC as a way of celebration. From this, you can see how successful a __14__ can achieve to impact people. Another thing for Christmas you can't __15__ see everywhere is mistletoe, which British will kiss when they are under. Since Christmas is a day to spread love, people will buy gifts and have it __16__ to their love ones to show their love. Therefore, Christmas is the holiday when salesmen try hard to __17__ with each other and buyers can get a large discount. People also makes it __18__ to shop at the end of the year. Plenty of people look forward to __19__ their relatives and friends on Christmas and then exchange gifts. However, there are still some people in need who desperate for people's kind help to get by each day. Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education. And your Christmas will be full of meaning and joy.

Maybe next year we can have a special Christmas by __20__ the elderly's meal or poor potential kid's education.$r$, $r$["matching", "protecting", "coaching", "sponsoring"]$r$::jsonb, $r$["sponsoring"]$r$::jsonb, $r$正確答案：(D)sponsoring。$r$, $r${"paperNumber": 20, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "11-20"}$r$::jsonb, $r$691dde95acb9e053b4ed7f9b52d46471165a9fde437a8c5a4afa5b9557429dd7$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$691dde95acb9e053b4ed7f9b52d46471165a9fde437a8c5a4afa5b9557429dd7$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

Some would argue it is a form of art, __21__ others might think it is a source of chaos.$r$, $r$["whereas", "as well as", "though", "thanks to"]$r$::jsonb, $r$["whereas"]$r$::jsonb, $r$正確答案：(A)whereas。$r$, $r${"paperNumber": 21, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$389f7346327e133ad3865a2029f6130f0da17b263e8328d8755b370a71ba4c44$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$389f7346327e133ad3865a2029f6130f0da17b263e8328d8755b370a71ba4c44$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places.$r$, $r$["prove", "express", "bury", "label"]$r$::jsonb, $r$["express"]$r$::jsonb, $r$正確答案：(B)express。$r$, $r${"paperNumber": 22, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$843d3f17612a54ffe44145355f44f9c25bc70d2038a5b6273e6037ed0045b8ae$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$843d3f17612a54ffe44145355f44f9c25bc70d2038a5b6273e6037ed0045b8ae$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works.$r$, $r$["effective", "visual", "innocent", "destructive"]$r$::jsonb, $r$["visual"]$r$::jsonb, $r$正確答案：(B)visual。$r$, $r${"paperNumber": 23, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$ad4eab6f2a91c6f04e28de2e7e7b7b7d188852e2fbb4e5b5dd0d8ced372fc0ca$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ad4eab6f2a91c6f04e28de2e7e7b7b7d188852e2fbb4e5b5dd0d8ced372fc0ca$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

__24__, people regard graffiti as pollution or a mess because most graffiti is "tagging".$r$, $r$["In contrast", "Even worse", "Then and there", "What's more"]$r$::jsonb, $r$["In contrast"]$r$::jsonb, $r$正確答案：(A)In contrast。$r$, $r${"paperNumber": 24, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$511a385ee1914ecd9f8614758b08446e76afdab666c3bb957fd00db359b7e384$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$511a385ee1914ecd9f8614758b08446e76afdab666c3bb957fd00db359b7e384$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

because most graffiti is "tagging" __25__ is more like just scribbling someone's names.$r$, $r$[", which", "which", "that", "what"]$r$::jsonb, $r$[", which"]$r$::jsonb, $r$正確答案：(A), which。$r$, $r${"paperNumber": 25, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$d8dad3cc7c5ed992d8ea350fd663888dc7e53042023f2fdd0e47441dab182f4c$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d8dad3cc7c5ed992d8ea350fd663888dc7e53042023f2fdd0e47441dab182f4c$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime.$r$, $r$["promote", "damage", "pollute", "associate"]$r$::jsonb, $r$["associate"]$r$::jsonb, $r$正確答案：(D)associate。$r$, $r${"paperNumber": 26, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$21b4505b73231d00cfd1a79f693e10f89ac5ccb177c69cc71ffdf7391f4a9291$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$21b4505b73231d00cfd1a79f693e10f89ac5ccb177c69cc71ffdf7391f4a9291$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

In addition, most graffiti is done without __27__.$r$, $r$["permission", "effort", "violence", "desire"]$r$::jsonb, $r$["permission"]$r$::jsonb, $r$正確答案：(A)permission。$r$, $r${"paperNumber": 27, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$555095afb5e11e84be2c1fe3c8f1f34904c1fa3f0abfc405d36f92edac4881fc$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$555095afb5e11e84be2c1fe3c8f1f34904c1fa3f0abfc405d36f92edac4881fc$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood.$r$, $r$["stand for", "pay off", "catch up", "get rid of"]$r$::jsonb, $r$["get rid of"]$r$::jsonb, $r$正確答案：(D)get rid of。$r$, $r${"paperNumber": 28, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$66b2228164bba9bdf0a700ce384670c95d2874ed9a96da7b1e9d921b02fa838e$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$66b2228164bba9bdf0a700ce384670c95d2874ed9a96da7b1e9d921b02fa838e$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen.$r$, $r$["to prevent", "preventing", "prevented", "have prevented"]$r$::jsonb, $r$["preventing"]$r$::jsonb, $r$正確答案：(B)preventing。$r$, $r${"paperNumber": 29, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$96c3de4d1b0b58fa771d2a1253b724a38f982b6af1b202a4674ffb01703fd782$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$96c3de4d1b0b58fa771d2a1253b724a38f982b6af1b202a4674ffb01703fd782$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Like tattoo, people have mixed feelings toward graffiti. Some would argue it is a form of art, __21__ others might think it is a source of chaos. On one hand, people can __22__ themselves by drawing or spray-paint pictures or words in public places. With graffiti, people can voice their opinions freely in public. It also gives passersby some __23__ art to appreciate and ponder the meaning behind each piece of art works. __24__, people regard graffiti as pollution or a mess because most graffiti is "tagging" __25__ is more like just scribbling someone's names. People __26__ messy graffiti with insecurity and are afraid it might cause people to commit a crime. In addition, most graffiti is done without __27__. Hence, people will try to __28__ graffiti whenever they see it to keep the security of the neighborhood. People put a lot of money and effort to wash away the graffiti, __29__ any criminal activities to happen. Maybe when it comes to arts, arts can come __30__ various forms. Still, it's time for us to strike a balance between beauty and security.

Maybe when it comes to arts, arts can come __30__ various forms.$r$, $r$["in", "on", "at", "out"]$r$::jsonb, $r$["in"]$r$::jsonb, $r$正確答案：(A)in。$r$, $r${"paperNumber": 30, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "21-30"}$r$::jsonb, $r$b210d4c30b1d464f2dbcd682928ad6491ca7b423b94f28e212cab4f3f8c6fe4a$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b210d4c30b1d464f2dbcd682928ad6491ca7b423b94f28e212cab4f3f8c6fe4a$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance.$r$, $r$["within", "with", "at", "on"]$r$::jsonb, $r$["within"]$r$::jsonb, $r$正確答案：(A)within。$r$, $r${"paperNumber": 31, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$50cb3557a7415f779925fc1e81ca45d5371587e62c8698078534c78e33c42915$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$50cb3557a7415f779925fc1e81ca45d5371587e62c8698078534c78e33c42915$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you.$r$, $r$["aware", "clever", "familiar", "similar"]$r$::jsonb, $r$["familiar"]$r$::jsonb, $r$正確答案：(C)familiar。$r$, $r${"paperNumber": 32, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$f54f922e33c77d846b07a955931e086b68e2489db0c248af9bd0f600cb255ecc$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f54f922e33c77d846b07a955931e086b68e2489db0c248af9bd0f600cb255ecc$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

Convenience stores install dining seats to make people __33__ in stores longer.$r$, $r$["to stay", "stay", "staying", "stayed"]$r$::jsonb, $r$["stay"]$r$::jsonb, $r$正確答案：(B)stay。$r$, $r${"paperNumber": 33, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$5cf08e5a40b403c9b3d32d8e64a1424474bf0ed35708757884e625f61a10fdba$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5cf08e5a40b403c9b3d32d8e64a1424474bf0ed35708757884e625f61a10fdba$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

You need to stick to your shopping list __34__ you can stay focused on buying things you need.$r$, $r$["as well as", "along with", "nothing but", "so that"]$r$::jsonb, $r$["so that"]$r$::jsonb, $r$正確答案：(D)so that。$r$, $r${"paperNumber": 34, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$43a9c48fe86dd57db50ebb4b8e266371d2dd2c21ad60652c154f54ada17cfcb1$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$43a9c48fe86dd57db50ebb4b8e266371d2dd2c21ad60652c154f54ada17cfcb1$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

Another strategy convenience stores apply is to __35__ impulse purchase.$r$, $r$["pass away", "keep up", "line up", "take advantage of"]$r$::jsonb, $r$["take advantage of"]$r$::jsonb, $r$正確答案：(D)take advantage of。$r$, $r${"paperNumber": 35, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$a1f716cf738ea9fafcf7115da2386b5109c4a1783627553ea9f24979357a695b$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a1f716cf738ea9fafcf7115da2386b5109c4a1783627553ea9f24979357a695b$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

At the end, you will end up __36__ more things.$r$, $r$["purchasing", "to purchase", "purchased", "being purchased"]$r$::jsonb, $r$["purchasing"]$r$::jsonb, $r$正確答案：(A)purchasing。$r$, $r${"paperNumber": 36, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$4180bd2a9594828d36ae8f153923a93a9efdc9ce62eb5f199ac9490768a64a52$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4180bd2a9594828d36ae8f153923a93a9efdc9ce62eb5f199ac9490768a64a52$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

The more visible the product are, __37__ it is for shoppers to notice and buy them.$r$, $r$["the easier", "the easy", "much easier", "the easiest"]$r$::jsonb, $r$["the easier"]$r$::jsonb, $r$正確答案：(A)the easier。$r$, $r${"paperNumber": 37, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$55077a8cb511797dad0ec71af29241bf95d6724f86b404ad380f4e0ab21411aa$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$55077a8cb511797dad0ec71af29241bf95d6724f86b404ad380f4e0ab21411aa$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen.$r$, $r$["potential", "profitable", "detailed", "protective"]$r$::jsonb, $r$["profitable"]$r$::jsonb, $r$正確答案：(B)profitable。$r$, $r${"paperNumber": 38, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$4ac506b251bc95376e7daadf26983c0733a0136c28f6d80391026f1bf0ce3300$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ac506b251bc95376e7daadf26983c0733a0136c28f6d80391026f1bf0ce3300$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

__39__, products aimed at children will be placed at lower level of the shelves.$r$, $r$["Similarly", "Eventually", "Nevertheless", "Additionally"]$r$::jsonb, $r$["Similarly"]$r$::jsonb, $r$正確答案：(A)Similarly。$r$, $r${"paperNumber": 39, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$62d68c7ccfdab6b2162d210a577b329ba765ba343d8460d98c662c8833f1d6ad$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$62d68c7ccfdab6b2162d210a577b329ba765ba343d8460d98c662c8833f1d6ad$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
According to the statistics, Taiwan enjoys the second highest density of convenience store per person in the world. There is no need for you to go to a supermarket to grab a beverage if there is a convenience store __31__ walking distance. Before you walk into a convenience store, you must be __32__ with the strategies they apply to make more money out of you. Convenience stores install dining seats to make people __33__ in stores longer. The longer people stay inside, the more money people will spend. Therefore, you should make a shopping list whenever you go shopping. You need to stick to your shopping list __34__ you can stay focused on buying things you need. Another strategy convenience stores apply is to __35__ impulse purchase. By placing small and cheap items like chocolate bars near the cash registers, customers will take one without thinking twice. At the end, you will end up __36__ more things. A third strategy is "eye level is buy level" rule. The more visible the product are, __37__ it is for shoppers to notice and buy them. So, shop owners usually put the most __38__ items at the average shopper's eye level to ensure that those items are seen. __39__, products aimed at children will be placed at lower level of the shelves. To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.

To avoid __40__ victim to any of above-mentioned traps, try to be cautious when you go shopping.$r$, $r$["falling", "to fall", "fallen", "fall"]$r$::jsonb, $r$["falling"]$r$::jsonb, $r$正確答案：(A)falling。$r$, $r${"paperNumber": 40, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "31-40"}$r$::jsonb, $r$9ed09e9a1d36d53fc9b08814df23e043a469be258422c70577fc6473677172da$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9ed09e9a1d36d53fc9b08814df23e043a469be258422c70577fc6473677172da$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
＿＿＿＿ only simple four ingredients, baguette's stick-shaped made it easy for soldiers to carry.$r$, $r$[]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：with。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["with"]}], "wordBank": ["(A) with", "(B) as", "(C) piled", "(D) by", "(E) eating", "(AB) those"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "41-46"}$r$::jsonb, $r$d2bfb67e703e24876bd2e78faa0a42d6f9e68bc3291e44f9d721bc80edf0680c$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2bfb67e703e24876bd2e78faa0a42d6f9e68bc3291e44f9d721bc80edf0680c$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
However, baguettes were much larger than ＿＿＿＿ of today.$r$, $r$[]$r$::jsonb, $r$["those"]$r$::jsonb, $r$正確答案：those。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["those"]}], "wordBank": ["(A) with", "(B) as", "(C) piled", "(D) by", "(E) eating", "(AB) those"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "41-46"}$r$::jsonb, $r$8c81bc60d06d59c4ede21952eab7f257893b675d10ae2f9e936417e8f8e4363f$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c81bc60d06d59c4ede21952eab7f257893b675d10ae2f9e936417e8f8e4363f$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
Around two meters in length, delivery women carried the on their backs as ＿＿＿＿ firewood and they couldn't fit the table's width.$r$, $r$[]$r$::jsonb, $r$["piled"]$r$::jsonb, $r$正確答案：piled。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["piled"]}], "wordBank": ["(A) with", "(B) as", "(C) piled", "(D) by", "(E) eating", "(AB) those"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "41-46"}$r$::jsonb, $r$d8e00f1fb9db55dcf2591378364277f749a2a9c5c915d40c3a58d8c160430f20$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d8e00f1fb9db55dcf2591378364277f749a2a9c5c915d40c3a58d8c160430f20$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
When ＿＿＿＿ baguette, there are a few customs to follow.$r$, $r$[]$r$::jsonb, $r$["eating"]$r$::jsonb, $r$正確答案：eating。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["eating"]}], "wordBank": ["(A) with", "(B) as", "(C) piled", "(D) by", "(E) eating", "(AB) those"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "41-46"}$r$::jsonb, $r$b47f4508ada902d4994dc04e1dc93a43387c813d14b828f1effbd36bb4b11278$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b47f4508ada902d4994dc04e1dc93a43387c813d14b828f1effbd36bb4b11278$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
For instance, you should tear baguettes a part ＿＿＿＿ hand instead of slicing them with a knife.$r$, $r$[]$r$::jsonb, $r$["by"]$r$::jsonb, $r$正確答案：by。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["by"]}], "wordBank": ["(A) with", "(B) as", "(C) piled", "(D) by", "(E) eating", "(AB) those"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "41-46"}$r$::jsonb, $r$e5aa80398860c82f122c570dfae588dbccc96a6b8c291e970714a059f1cb6952$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e5aa80398860c82f122c570dfae588dbccc96a6b8c291e970714a059f1cb6952$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-46 題】
As the saying goes, there nothing quite ＿＿＿＿ French as tasting a baguette.$r$, $r$[]$r$::jsonb, $r$["as"]$r$::jsonb, $r$正確答案：as。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["as"]}], "wordBank": ["(A) with", "(B) as", "(C) piled", "(D) by", "(E) eating", "(AB) those"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "41-46"}$r$::jsonb, $r$ca4fcc9d327e79f913c11d51a0843306656a7d29f21c34d7f3ffa0436954ff11$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca4fcc9d327e79f913c11d51a0843306656a7d29f21c34d7f3ffa0436954ff11$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-52 題】
With the advance in technology, humans ＿＿＿＿ the solution—de-extinction.$r$, $r$[]$r$::jsonb, $r$["come up with"]$r$::jsonb, $r$正確答案：come up with。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["come up with"]}], "wordBank": ["(A) closely", "(B) one", "(C) effect", "(D) what", "(E) in the first place", "(AB) come up with"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "47-52"}$r$::jsonb, $r$126af46e7fb64a7dfab7e01f8454ea8c99248340d784c987cc1e5721b50fc4bc$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$126af46e7fb64a7dfab7e01f8454ea8c99248340d784c987cc1e5721b50fc4bc$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-52 題】
To bring back an extinct species, scientists take stem cells from a ＿＿＿＿ related living animal and edit the gene.$r$, $r$[]$r$::jsonb, $r$["closely"]$r$::jsonb, $r$正確答案：closely。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["closely"]}], "wordBank": ["(A) closely", "(B) one", "(C) effect", "(D) what", "(E) in the first place", "(AB) come up with"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "47-52"}$r$::jsonb, $r$8e0080783fcd1b46bb65c1758ddba412501e2540f1937d047a5eb8d226c6b071$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8e0080783fcd1b46bb65c1758ddba412501e2540f1937d047a5eb8d226c6b071$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-52 題】
Then, the cell grows into a new animal which is not an exact copy of the extinct ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["one"]$r$::jsonb, $r$正確答案：one。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["one"]}], "wordBank": ["(A) closely", "(B) one", "(C) effect", "(D) what", "(E) in the first place", "(AB) come up with"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "47-52"}$r$::jsonb, $r$dac43f2d3f6621b0a641180f8b07077f0cafd571de820dd0bea9a7db88a40c94$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dac43f2d3f6621b0a641180f8b07077f0cafd571de820dd0bea9a7db88a40c94$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-52 題】
Theoretically, if scientists create entire populations of animal and set them free in the wild, humans can have an ＿＿＿＿ on the environment and help bring balance to the nature.$r$, $r$[]$r$::jsonb, $r$["effect"]$r$::jsonb, $r$正確答案：effect。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["effect"]}], "wordBank": ["(A) closely", "(B) one", "(C) effect", "(D) what", "(E) in the first place", "(AB) come up with"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "47-52"}$r$::jsonb, $r$5c75398c605a2fd09d266b1c7953dbc0b471685249b52d2b480c839b6b5052b9$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5c75398c605a2fd09d266b1c7953dbc0b471685249b52d2b480c839b6b5052b9$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-52 題】
Owing to the fact that de-extinction is super expensive and de-extinction won't change human's behaviors in causing animals to become extinct ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["in the first place"]$r$::jsonb, $r$正確答案：in the first place。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["in the first place"]}], "wordBank": ["(A) closely", "(B) one", "(C) effect", "(D) what", "(E) in the first place", "(AB) come up with"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "47-52"}$r$::jsonb, $r$1b611961838c2fabe6e6026f713db8133d277f2d4ffa61abd6981a4a2943bbb1$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1b611961838c2fabe6e6026f713db8133d277f2d4ffa61abd6981a4a2943bbb1$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-52 題】
Maybe it's time for us to think whether de-extinction is ＿＿＿＿ we try to achieve in the long run.$r$, $r$[]$r$::jsonb, $r$["what"]$r$::jsonb, $r$正確答案：what。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["what"]}], "wordBank": ["(A) closely", "(B) one", "(C) effect", "(D) what", "(E) in the first place", "(AB) come up with"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "47-52"}$r$::jsonb, $r$48e296af9ee36202095852033302ad20781e46bfaba37ac85e95866a57c6b166$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$48e296af9ee36202095852033302ad20781e46bfaba37ac85e95866a57c6b166$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 53-59 題】
People consume chicken's meet or eggs on a daily ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["basis"]$r$::jsonb, $r$正確答案：basis。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["basis"]}], "wordBank": ["(A) tasty", "(B) so", "(C) demand", "(D) compared", "(E) more", "(AB) basis", "(AC) too"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "53-59"}$r$::jsonb, $r$78be60103b8042a2a44d52f5d22acc78875d0f00c397a4eeeeab6d08f74a8641$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78be60103b8042a2a44d52f5d22acc78875d0f00c397a4eeeeab6d08f74a8641$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 53-59 題】
However, chicken were not used as food at first because it is ＿＿＿＿ rare to eat.$r$, $r$[]$r$::jsonb, $r$["too"]$r$::jsonb, $r$正確答案：too。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["too"]}], "wordBank": ["(A) tasty", "(B) so", "(C) demand", "(D) compared", "(E) more", "(AB) basis", "(AC) too"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "53-59"}$r$::jsonb, $r$54514f766285156e5321937c7edf5fa6dc97d9f5b71a70438f7a7b38f4310f80$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$54514f766285156e5321937c7edf5fa6dc97d9f5b71a70438f7a7b38f4310f80$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 53-59 題】
Soon, people discovered how ＿＿＿＿ a chicken could be.$r$, $r$[]$r$::jsonb, $r$["tasty"]$r$::jsonb, $r$正確答案：tasty。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["tasty"]}], "wordBank": ["(A) tasty", "(B) so", "(C) demand", "(D) compared", "(E) more", "(AB) basis", "(AC) too"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "53-59"}$r$::jsonb, $r$013ee164bbb944550fc09d64170ed5516f38d14a1951385f8273ec7df72180f5$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$013ee164bbb944550fc09d64170ed5516f38d14a1951385f8273ec7df72180f5$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 53-59 題】
＿＿＿＿ farms throughout Europe, Africa, and Asia began raising chickens.$r$, $r$[]$r$::jsonb, $r$["more"]$r$::jsonb, $r$正確答案：more。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["more"]}], "wordBank": ["(A) tasty", "(B) so", "(C) demand", "(D) compared", "(E) more", "(AB) basis", "(AC) too"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "53-59"}$r$::jsonb, $r$8248d3f5bd7bbea905972b8c7e579a911329ba74656755f3f8be8d90ceed5a68$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8248d3f5bd7bbea905972b8c7e579a911329ba74656755f3f8be8d90ceed5a68$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 53-59 題】
After World War II, the global population grew, and ＿＿＿＿ did the public's taste for chicken meat.$r$, $r$[]$r$::jsonb, $r$["so"]$r$::jsonb, $r$正確答案：so。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["so"]}], "wordBank": ["(A) tasty", "(B) so", "(C) demand", "(D) compared", "(E) more", "(AB) basis", "(AC) too"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "53-59"}$r$::jsonb, $r$e386d3e7d0adb35b089006b36dfd610b4a3605072794223dde7a48a26e786891$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e386d3e7d0adb35b089006b36dfd610b4a3605072794223dde7a48a26e786891$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 53-59 題】
In order to meet the growing ＿＿＿＿ of chicken meat, chicken have changed a lot due to selective breeding.$r$, $r$[]$r$::jsonb, $r$["demand"]$r$::jsonb, $r$正確答案：demand。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["demand"]}], "wordBank": ["(A) tasty", "(B) so", "(C) demand", "(D) compared", "(E) more", "(AB) basis", "(AC) too"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "53-59"}$r$::jsonb, $r$3de4ee68c2e2c5f378ef9dee5b5beab4fc5fd3f2224af59155e41988a67d4361$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3de4ee68c2e2c5f378ef9dee5b5beab4fc5fd3f2224af59155e41988a67d4361$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 53-59 題】
Nowadays, chicken got 400 percent increase in their weight ＿＿＿＿ with those in 1957.$r$, $r$[]$r$::jsonb, $r$["compared"]$r$::jsonb, $r$正確答案：compared。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["compared"]}], "wordBank": ["(A) tasty", "(B) so", "(C) demand", "(D) compared", "(E) more", "(AB) basis", "(AC) too"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "53-59"}$r$::jsonb, $r$6c565133e77a792e1cf5b6770a5daeb43cbe0763aee176b6bb151c6294d7cda3$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6c565133e77a792e1cf5b6770a5daeb43cbe0763aee176b6bb151c6294d7cda3$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 60-66 題】
For years, Bopiliao Street was Mengjia's business ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["hub"]$r$::jsonb, $r$正確答案：hub。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["hub"]}], "wordBank": ["(A) range", "(B) handed down", "(C) nearby", "(D) worth", "(E) full", "(AB) hub", "(AC) nearly"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "60-66"}$r$::jsonb, $r$4fd95881c21d8ec826d2785c00bd4f850c2aa34c0a97374c4aa62bb98e4613fe$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4fd95881c21d8ec826d2785c00bd4f850c2aa34c0a97374c4aa62bb98e4613fe$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 60-66 題】
The ＿＿＿＿ 100-year-old Sun Binding Factory was one of the first book-binding factories in Taipei.$r$, $r$[]$r$::jsonb, $r$["nearly"]$r$::jsonb, $r$正確答案：nearly。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["nearly"]}], "wordBank": ["(A) range", "(B) handed down", "(C) nearby", "(D) worth", "(E) full", "(AB) hub", "(AC) nearly"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "60-66"}$r$::jsonb, $r$c13c628d8ee257f5ad159f3b870f16a849500c656ad4c7dbf326dcc4f93fb33b$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c13c628d8ee257f5ad159f3b870f16a849500c656ad4c7dbf326dcc4f93fb33b$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 60-66 題】
Workers bound a ＿＿＿＿ of books.$r$, $r$[]$r$::jsonb, $r$["range"]$r$::jsonb, $r$正確答案：range。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["range"]}], "wordBank": ["(A) range", "(B) handed down", "(C) nearby", "(D) worth", "(E) full", "(AB) hub", "(AC) nearly"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "60-66"}$r$::jsonb, $r$f7a7ad254bf9c28d0c6e39f4b9e84bb98fade02e606f91c2eedbe0f39378a641$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f7a7ad254bf9c28d0c6e39f4b9e84bb98fade02e606f91c2eedbe0f39378a641$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 60-66 題】
Xiuying Teahouse had been ＿＿＿＿ through generations of the same family.$r$, $r$[]$r$::jsonb, $r$["handed down"]$r$::jsonb, $r$正確答案：handed down。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["handed down"]}], "wordBank": ["(A) range", "(B) handed down", "(C) nearby", "(D) worth", "(E) full", "(AB) hub", "(AC) nearly"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "60-66"}$r$::jsonb, $r$79b64b95fe75ffe0de5f5886e64aec8fc00604fcd4fc49347bb82f86d3433386$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$79b64b95fe75ffe0de5f5886e64aec8fc00604fcd4fc49347bb82f86d3433386$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 60-66 題】
The teahouse was a hotspot for the ＿＿＿＿ residents to talk and enjoy delicious teas.$r$, $r$[]$r$::jsonb, $r$["nearby"]$r$::jsonb, $r$正確答案：nearby。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["nearby"]}], "wordBank": ["(A) range", "(B) handed down", "(C) nearby", "(D) worth", "(E) full", "(AB) hub", "(AC) nearly"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "60-66"}$r$::jsonb, $r$c5663def5d5f02622aa1e106f53252fc4d4a58002e2af6ff5f2788e2ff293b89$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c5663def5d5f02622aa1e106f53252fc4d4a58002e2af6ff5f2788e2ff293b89$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 60-66 題】
Taiwan's history is on ＿＿＿＿ display in Bopiliao Historic Block.$r$, $r$[]$r$::jsonb, $r$["full"]$r$::jsonb, $r$正確答案：full。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["full"]}], "wordBank": ["(A) range", "(B) handed down", "(C) nearby", "(D) worth", "(E) full", "(AB) hub", "(AC) nearly"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "60-66"}$r$::jsonb, $r$33a9199215ee2d26d1a0465830b0aab20d5f560bc2f3dd31380f9ba4902ba7ab$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$33a9199215ee2d26d1a0465830b0aab20d5f560bc2f3dd31380f9ba4902ba7ab$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 60-66 題】
Next time, when you want to have a historical trip, it is well ＿＿＿＿ a visit.$r$, $r$[]$r$::jsonb, $r$["worth"]$r$::jsonb, $r$正確答案：worth。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["worth"]}], "wordBank": ["(A) range", "(B) handed down", "(C) nearby", "(D) worth", "(E) full", "(AB) hub", "(AC) nearly"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "60-66"}$r$::jsonb, $r$d6affd0678dcb8cb2f5e695148dce6eac14a14c27e10c032565d03d39b3384e4$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d6affd0678dcb8cb2f5e695148dce6eac14a14c27e10c032565d03d39b3384e4$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
It is a ＿＿＿＿ made by the late director Mr. Chi Po-lin.$r$, $r$[]$r$::jsonb, $r$["documentary"]$r$::jsonb, $r$正確答案：documentary。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["documentary"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$586b8b9079bf39c01c9f1d2f4a230ceeccb2ea39c619cd79f596583a0dc63dc0$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$586b8b9079bf39c01c9f1d2f4a230ceeccb2ea39c619cd79f596583a0dc63dc0$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
As an aerial photographer, working for the government, he spent quite a few years ＿＿＿＿ majestic mountains, grand rivers, and gorgeous beaches.$r$, $r$[]$r$::jsonb, $r$["capturing"]$r$::jsonb, $r$正確答案：capturing。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["capturing"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$15d5332413be6ea7e9bd4ea54af8c2cbb879031d315dd643ea81617ee554f1f7$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$15d5332413be6ea7e9bd4ea54af8c2cbb879031d315dd643ea81617ee554f1f7$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
After his vivid pictures were printed by the Earth Geographic Monthly, he started to read the articles in it and realized his pictures provided living ＿＿＿＿ of man-made pollution and damage to the environment.$r$, $r$[]$r$::jsonb, $r$["proof"]$r$::jsonb, $r$正確答案：proof。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["proof"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$8268d40d77e50d8ee7c2a9a1dc5836538edec438c550ba720efabe3a06488b48$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8268d40d77e50d8ee7c2a9a1dc5836538edec438c550ba720efabe3a06488b48$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
Over time, he turned his attention to environmental issues and learned high mountain farming has a harmful effect on soil and water ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["conservation"]$r$::jsonb, $r$正確答案：conservation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["conservation"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$ce643fe9b09c5d880a56353c3e118410f4cab3149c17b98685ee46d2001ada13$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ce643fe9b09c5d880a56353c3e118410f4cab3149c17b98685ee46d2001ada13$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
Then, he ＿＿＿＿ to care more about his homeland.$r$, $r$[]$r$::jsonb, $r$["started out"]$r$::jsonb, $r$正確答案：started out。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["started out"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$8fdd9767baf64df0e7973d5f17c175d4b664c5b38e1997abd1adcb9f478f6d78$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8fdd9767baf64df0e7973d5f17c175d4b664c5b38e1997abd1adcb9f478f6d78$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
He ＿＿＿＿ looked for the pretty scenery of it.$r$, $r$[]$r$::jsonb, $r$["no longer"]$r$::jsonb, $r$正確答案：no longer。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["no longer"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$459dad83fd9924b3fac720e33d1948c5bd4586e4404a05791f48579a71b7e718$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$459dad83fd9924b3fac720e33d1948c5bd4586e4404a05791f48579a71b7e718$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
＿＿＿＿, he committed himself to recording the island's actual state.$r$, $r$[]$r$::jsonb, $r$["on the contrary"]$r$::jsonb, $r$正確答案：on the contrary。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["on the contrary"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$8c498ca0ced28d405f580f366d47332a54e91f5458008e3c4cb75f7084a8089c$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c498ca0ced28d405f580f366d47332a54e91f5458008e3c4cb75f7084a8089c$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
After Typhoon Morakot struck Taiwan, Chi was ＿＿＿＿ by all the damaged he had seen.$r$, $r$[]$r$::jsonb, $r$["horrified"]$r$::jsonb, $r$正確答案：horrified。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["horrified"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$688e449643cce180fcd8989f5fa88172d3dd231536d9f303d8702a0de4039801$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$688e449643cce180fcd8989f5fa88172d3dd231536d9f303d8702a0de4039801$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The worst thing was Xiaolin Village in Kaohsiung was buried and hardly ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["visible"]$r$::jsonb, $r$正確答案：visible。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["visible"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$606ea433b49d14cba387b8160ff14592b386f1d6968866695b39adbd320aeaa0$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$606ea433b49d14cba387b8160ff14592b386f1d6968866695b39adbd320aeaa0$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
Watching his homeland destroyed like this ＿＿＿＿, which made him think how to prevent such tragedies from happening again.$r$, $r$[]$r$::jsonb, $r$["tore at his heart"]$r$::jsonb, $r$正確答案：tore at his heart。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["tore at his heart"]}], "wordBank": ["(A) started out", "(B) tore at his heart", "(C) proof", "(D) conservation", "(E) on the contrary", "(AB) capturing", "(AC) visible", "(AD) horrified", "(AE) no longer", "(BC) documentary"], "paperNumber": "111-1", "paper": "高一 上學期 第三次段考", "group": "67-76"}$r$::jsonb, $r$22d5cd5944f078dfb28eab9cfe054391f5a43113a9f528e596f94fef4ada0684$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$22d5cd5944f078dfb28eab9cfe054391f5a43113a9f528e596f94fef4ada0684$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-81 題】
Jellyfish have been floating about in the oceans for at least 500 million years. __77__. They live in very cold or very warm waters, and they're among the few sea creatures whose numbers haven't been harmed by climate change. __78__ There could be as many as 300,000 different species of jellyfish. One kind, near Japan, may be able to live for thousands of years. __79__ Jellyfish are famous for their painful sting. Most of the time, a jellyfish sting can be treated at a hospital. __80__ On the other hand, in some cultures, it's the jellyfish that needs to worry because it might end up on a dinner plate. __81__ The jellyfish might be one of the strangest creatures in appearance, but it is also one of the most interesting to learn about.

Jellyfish have been floating about in the oceans for at least 500 million years. __77__ They live in very cold or very warm waters, and they're among the few sea creatures whose numbers haven't been harmed by climate change.$r$, $r$["In Japan, Korea, and Taiwan, for example, jellyfish is sometimes cooked like noodles or served in a salad.", "In fact, the jellyfish population has actually increased over the past 20 years.", "Some scientists even think this species might in fact never die of old age because it can make its own new cells and become \"young\" again", "But the box jellyfish is so venomous that its sting could kill a person within minutes.", "That means they were alive when dinosaurs first walked the earth"]$r$::jsonb, $r$["That means they were alive when dinosaurs first walked the earth"]$r$::jsonb, $r$正確答案：(E)That means they were alive when dinosaurs first walked the earth。$r$, $r${"paperNumber": 77, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "77-81"}$r$::jsonb, $r$1a60bd48c13f616fc8086e906e93534de461008ccf0489d639d9b4c1c6038281$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a60bd48c13f616fc8086e906e93534de461008ccf0489d639d9b4c1c6038281$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-81 題】
Jellyfish have been floating about in the oceans for at least 500 million years. __77__. They live in very cold or very warm waters, and they're among the few sea creatures whose numbers haven't been harmed by climate change. __78__ There could be as many as 300,000 different species of jellyfish. One kind, near Japan, may be able to live for thousands of years. __79__ Jellyfish are famous for their painful sting. Most of the time, a jellyfish sting can be treated at a hospital. __80__ On the other hand, in some cultures, it's the jellyfish that needs to worry because it might end up on a dinner plate. __81__ The jellyfish might be one of the strangest creatures in appearance, but it is also one of the most interesting to learn about.

They live in very cold or very warm waters, and they're among the few sea creatures whose numbers haven't been harmed by climate change. __78__ There could be as many as 300,000 different species of jellyfish.$r$, $r$["In Japan, Korea, and Taiwan, for example, jellyfish is sometimes cooked like noodles or served in a salad.", "In fact, the jellyfish population has actually increased over the past 20 years.", "Some scientists even think this species might in fact never die of old age because it can make its own new cells and become \"young\" again", "But the box jellyfish is so venomous that its sting could kill a person within minutes.", "That means they were alive when dinosaurs first walked the earth"]$r$::jsonb, $r$["In fact, the jellyfish population has actually increased over the past 20 years."]$r$::jsonb, $r$正確答案：(B)In fact, the jellyfish population has actually increased over the past 20 years.。$r$, $r${"paperNumber": 78, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "77-81"}$r$::jsonb, $r$f6c2354faf23cca3625ffe19a7c46208305bc0bdc36d63188e4e4146e8680793$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f6c2354faf23cca3625ffe19a7c46208305bc0bdc36d63188e4e4146e8680793$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-81 題】
Jellyfish have been floating about in the oceans for at least 500 million years. __77__. They live in very cold or very warm waters, and they're among the few sea creatures whose numbers haven't been harmed by climate change. __78__ There could be as many as 300,000 different species of jellyfish. One kind, near Japan, may be able to live for thousands of years. __79__ Jellyfish are famous for their painful sting. Most of the time, a jellyfish sting can be treated at a hospital. __80__ On the other hand, in some cultures, it's the jellyfish that needs to worry because it might end up on a dinner plate. __81__ The jellyfish might be one of the strangest creatures in appearance, but it is also one of the most interesting to learn about.

One kind, near Japan, may be able to live for thousands of years. __79__ Jellyfish are famous for their painful sting.$r$, $r$["In Japan, Korea, and Taiwan, for example, jellyfish is sometimes cooked like noodles or served in a salad.", "In fact, the jellyfish population has actually increased over the past 20 years.", "Some scientists even think this species might in fact never die of old age because it can make its own new cells and become \"young\" again", "But the box jellyfish is so venomous that its sting could kill a person within minutes.", "That means they were alive when dinosaurs first walked the earth"]$r$::jsonb, $r$["Some scientists even think this species might in fact never die of old age because it can make its own new cells and become \"young\" again"]$r$::jsonb, $r$正確答案：(C)Some scientists even think this species might in fact never die of old age because it can make its own new cells and become "young" again。$r$, $r${"paperNumber": 79, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "77-81"}$r$::jsonb, $r$27945f7e7d27c9be23408f3c9aea98b97925c3ba4a8393dae1956461fb3c9df1$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$27945f7e7d27c9be23408f3c9aea98b97925c3ba4a8393dae1956461fb3c9df1$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-81 題】
Jellyfish have been floating about in the oceans for at least 500 million years. __77__. They live in very cold or very warm waters, and they're among the few sea creatures whose numbers haven't been harmed by climate change. __78__ There could be as many as 300,000 different species of jellyfish. One kind, near Japan, may be able to live for thousands of years. __79__ Jellyfish are famous for their painful sting. Most of the time, a jellyfish sting can be treated at a hospital. __80__ On the other hand, in some cultures, it's the jellyfish that needs to worry because it might end up on a dinner plate. __81__ The jellyfish might be one of the strangest creatures in appearance, but it is also one of the most interesting to learn about.

Most of the time, a jellyfish sting can be treated at a hospital. __80__ On the other hand, in some cultures, it's the jellyfish that needs to worry because it might end up on a dinner plate.$r$, $r$["In Japan, Korea, and Taiwan, for example, jellyfish is sometimes cooked like noodles or served in a salad.", "In fact, the jellyfish population has actually increased over the past 20 years.", "Some scientists even think this species might in fact never die of old age because it can make its own new cells and become \"young\" again", "But the box jellyfish is so venomous that its sting could kill a person within minutes.", "That means they were alive when dinosaurs first walked the earth"]$r$::jsonb, $r$["But the box jellyfish is so venomous that its sting could kill a person within minutes."]$r$::jsonb, $r$正確答案：(D)But the box jellyfish is so venomous that its sting could kill a person within minutes.。$r$, $r${"paperNumber": 80, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "77-81"}$r$::jsonb, $r$4f6fdd89ab3f04c0941ee6267287b618c132f7a94fd2c3a55c3b7ccb2e329d66$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4f6fdd89ab3f04c0941ee6267287b618c132f7a94fd2c3a55c3b7ccb2e329d66$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-81 題】
Jellyfish have been floating about in the oceans for at least 500 million years. __77__. They live in very cold or very warm waters, and they're among the few sea creatures whose numbers haven't been harmed by climate change. __78__ There could be as many as 300,000 different species of jellyfish. One kind, near Japan, may be able to live for thousands of years. __79__ Jellyfish are famous for their painful sting. Most of the time, a jellyfish sting can be treated at a hospital. __80__ On the other hand, in some cultures, it's the jellyfish that needs to worry because it might end up on a dinner plate. __81__ The jellyfish might be one of the strangest creatures in appearance, but it is also one of the most interesting to learn about.

On the other hand, in some cultures, it's the jellyfish that needs to worry because it might end up on a dinner plate. __81__ The jellyfish might be one of the strangest creatures in appearance, but it is also one of the most interesting to learn about.$r$, $r$["In Japan, Korea, and Taiwan, for example, jellyfish is sometimes cooked like noodles or served in a salad.", "In fact, the jellyfish population has actually increased over the past 20 years.", "Some scientists even think this species might in fact never die of old age because it can make its own new cells and become \"young\" again", "But the box jellyfish is so venomous that its sting could kill a person within minutes.", "That means they were alive when dinosaurs first walked the earth"]$r$::jsonb, $r$["In Japan, Korea, and Taiwan, for example, jellyfish is sometimes cooked like noodles or served in a salad."]$r$::jsonb, $r$正確答案：(A)In Japan, Korea, and Taiwan, for example, jellyfish is sometimes cooked like noodles or served in a salad.。$r$, $r${"paperNumber": 81, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "77-81"}$r$::jsonb, $r$f7ff2ff8168cc71b64780c72938ee533c68a96ac308945bfa0861cb4849e6c51$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f7ff2ff8168cc71b64780c72938ee533c68a96ac308945bfa0861cb4849e6c51$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 82-86 題】
There really is nothing like a hot and steaming bowl of oatmeal to get you ready for a day. Oatmeal is a popular breakfast food in the United States and Northern Europe. In recent years, it has become famous worldwide, __82__. But oats weren't always so well loved. The Romans, for example, __83__. In the early 1600s, oats were introduced to America by Scottish immigrants. In the new land, __84__ when Henry Parsons Crowell founded the company Quaker Oats. Crowell began promoting oatmeal to the American public as a healthy food. Today, __85__. However, we should always be careful about trusting marketing, but Crowell's claims that oatmeal was healthy were true. __86__. Like many grains, they are a great source of energy and fiber. Even so, one still needs to be careful about the oat one is eating.

In recent years, it has become famous worldwide, __82__.$r$, $r$["saw oats as food fit only for their horses", "Quaker Oats is the go-to brand for many oat lovers and is a billion-dollar business", "thanks to its health benefits and easy preparation", "Oats have a number of health benefits", "oatmeal struggled to take off until the twentieth century"]$r$::jsonb, $r$["thanks to its health benefits and easy preparation"]$r$::jsonb, $r$正確答案：(C)thanks to its health benefits and easy preparation。$r$, $r${"paperNumber": 82, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "82-86"}$r$::jsonb, $r$29b6d5e140396f7dff6f479fbd4a02d2c37a387f4c5f6b2d9fb66c248af2977a$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$29b6d5e140396f7dff6f479fbd4a02d2c37a387f4c5f6b2d9fb66c248af2977a$r$);

-- Q83
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 82-86 題】
There really is nothing like a hot and steaming bowl of oatmeal to get you ready for a day. Oatmeal is a popular breakfast food in the United States and Northern Europe. In recent years, it has become famous worldwide, __82__. But oats weren't always so well loved. The Romans, for example, __83__. In the early 1600s, oats were introduced to America by Scottish immigrants. In the new land, __84__ when Henry Parsons Crowell founded the company Quaker Oats. Crowell began promoting oatmeal to the American public as a healthy food. Today, __85__. However, we should always be careful about trusting marketing, but Crowell's claims that oatmeal was healthy were true. __86__. Like many grains, they are a great source of energy and fiber. Even so, one still needs to be careful about the oat one is eating.

The Romans, for example, __83__.$r$, $r$["saw oats as food fit only for their horses", "Quaker Oats is the go-to brand for many oat lovers and is a billion-dollar business", "thanks to its health benefits and easy preparation", "Oats have a number of health benefits", "oatmeal struggled to take off until the twentieth century"]$r$::jsonb, $r$["saw oats as food fit only for their horses"]$r$::jsonb, $r$正確答案：(A)saw oats as food fit only for their horses。$r$, $r${"paperNumber": 83, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "82-86"}$r$::jsonb, $r$bf02ed2ab8ef0efe5fa8c2be2cc0fcd01ed703b9cfc67752194b5ed8175d93bd$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bf02ed2ab8ef0efe5fa8c2be2cc0fcd01ed703b9cfc67752194b5ed8175d93bd$r$);

-- Q84
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 82-86 題】
There really is nothing like a hot and steaming bowl of oatmeal to get you ready for a day. Oatmeal is a popular breakfast food in the United States and Northern Europe. In recent years, it has become famous worldwide, __82__. But oats weren't always so well loved. The Romans, for example, __83__. In the early 1600s, oats were introduced to America by Scottish immigrants. In the new land, __84__ when Henry Parsons Crowell founded the company Quaker Oats. Crowell began promoting oatmeal to the American public as a healthy food. Today, __85__. However, we should always be careful about trusting marketing, but Crowell's claims that oatmeal was healthy were true. __86__. Like many grains, they are a great source of energy and fiber. Even so, one still needs to be careful about the oat one is eating.

In the new land, __84__ when Henry Parsons Crowell founded the company Quaker Oats.$r$, $r$["saw oats as food fit only for their horses", "Quaker Oats is the go-to brand for many oat lovers and is a billion-dollar business", "thanks to its health benefits and easy preparation", "Oats have a number of health benefits", "oatmeal struggled to take off until the twentieth century"]$r$::jsonb, $r$["oatmeal struggled to take off until the twentieth century"]$r$::jsonb, $r$正確答案：(E)oatmeal struggled to take off until the twentieth century。$r$, $r${"paperNumber": 84, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "82-86"}$r$::jsonb, $r$99e1d9615560c0c3a8e7ce0fc70bc03e242c2f0687623ead10d9776fd12eab88$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$99e1d9615560c0c3a8e7ce0fc70bc03e242c2f0687623ead10d9776fd12eab88$r$);

-- Q85
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 82-86 題】
There really is nothing like a hot and steaming bowl of oatmeal to get you ready for a day. Oatmeal is a popular breakfast food in the United States and Northern Europe. In recent years, it has become famous worldwide, __82__. But oats weren't always so well loved. The Romans, for example, __83__. In the early 1600s, oats were introduced to America by Scottish immigrants. In the new land, __84__ when Henry Parsons Crowell founded the company Quaker Oats. Crowell began promoting oatmeal to the American public as a healthy food. Today, __85__. However, we should always be careful about trusting marketing, but Crowell's claims that oatmeal was healthy were true. __86__. Like many grains, they are a great source of energy and fiber. Even so, one still needs to be careful about the oat one is eating.

Today, __85__.$r$, $r$["saw oats as food fit only for their horses", "Quaker Oats is the go-to brand for many oat lovers and is a billion-dollar business", "thanks to its health benefits and easy preparation", "Oats have a number of health benefits", "oatmeal struggled to take off until the twentieth century"]$r$::jsonb, $r$["Quaker Oats is the go-to brand for many oat lovers and is a billion-dollar business"]$r$::jsonb, $r$正確答案：(B)Quaker Oats is the go-to brand for many oat lovers and is a billion-dollar business。$r$, $r${"paperNumber": 85, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "82-86"}$r$::jsonb, $r$995a5d92e4c3992c284bf9f47677bfe97783997990fe54838793e79ba8e3fd22$r$, now() + (84 * interval '1 second'), now() + (84 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$995a5d92e4c3992c284bf9f47677bfe97783997990fe54838793e79ba8e3fd22$r$);

-- Q86
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 82-86 題】
There really is nothing like a hot and steaming bowl of oatmeal to get you ready for a day. Oatmeal is a popular breakfast food in the United States and Northern Europe. In recent years, it has become famous worldwide, __82__. But oats weren't always so well loved. The Romans, for example, __83__. In the early 1600s, oats were introduced to America by Scottish immigrants. In the new land, __84__ when Henry Parsons Crowell founded the company Quaker Oats. Crowell began promoting oatmeal to the American public as a healthy food. Today, __85__. However, we should always be careful about trusting marketing, but Crowell's claims that oatmeal was healthy were true. __86__. Like many grains, they are a great source of energy and fiber. Even so, one still needs to be careful about the oat one is eating.

However, we should always be careful about trusting marketing, but Crowell's claims that oatmeal was healthy were true. __86__.$r$, $r$["saw oats as food fit only for their horses", "Quaker Oats is the go-to brand for many oat lovers and is a billion-dollar business", "thanks to its health benefits and easy preparation", "Oats have a number of health benefits", "oatmeal struggled to take off until the twentieth century"]$r$::jsonb, $r$["Oats have a number of health benefits"]$r$::jsonb, $r$正確答案：(D)Oats have a number of health benefits。$r$, $r${"paperNumber": 86, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "82-86"}$r$::jsonb, $r$a15e20884848ab990228d9ee060a4c1010f41b288129388b6851c66d8c820748$r$, now() + (85 * interval '1 second'), now() + (85 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a15e20884848ab990228d9ee060a4c1010f41b288129388b6851c66d8c820748$r$);

-- Q87
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 87-91 題】
In a party, the banker firmly believed that capital punishment was better and claimed that a lifetime in prison was equal to a slow and painful death. The lawyer disagreed, saying that any life __87__ An argument started between the two, only ending when the rich banker offered two million rubles if the lawyer could survive a five-year imprisonment. The lawyer accepted but __88__ If he gave up at any time before the agreed term, he would lose the bet and receive no money. The lawyer was imprisoned in a small house on the banker's property where he __89__ At first, the lawyer was lonely and he occupied his time with novels and playing piano. And as the end of his 15-year imprisonment neared, he had studied history, religion, science, and philosophy in depth and mastered several languages. With only hours left, the banker was worried that he __90__. He slipped into the lawyer's room, ready to kill him but to read the letter on the desk stating that he __91__ The next morning, he received word that the lawyer had climbed out of the window and disappeared through the gate just hours before he was set to be released

The lawyer disagreed, saying that any life __87__$r$, $r$["volunteered to be locked up for 15 years", "was denied almost all contact with the outside world", "would prefer to live a solitary life without any riches", "is better than none", "would lose his fortune and could not keep up his end of the deal"]$r$::jsonb, $r$["is better than none"]$r$::jsonb, $r$正確答案：(D)is better than none。$r$, $r${"paperNumber": 87, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "87-91"}$r$::jsonb, $r$446ce31debe567f0c238eb6c8e699ec57f5805289eabf3aba346bf808845f3ef$r$, now() + (86 * interval '1 second'), now() + (86 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$446ce31debe567f0c238eb6c8e699ec57f5805289eabf3aba346bf808845f3ef$r$);

-- Q88
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 87-91 題】
In a party, the banker firmly believed that capital punishment was better and claimed that a lifetime in prison was equal to a slow and painful death. The lawyer disagreed, saying that any life __87__ An argument started between the two, only ending when the rich banker offered two million rubles if the lawyer could survive a five-year imprisonment. The lawyer accepted but __88__ If he gave up at any time before the agreed term, he would lose the bet and receive no money. The lawyer was imprisoned in a small house on the banker's property where he __89__ At first, the lawyer was lonely and he occupied his time with novels and playing piano. And as the end of his 15-year imprisonment neared, he had studied history, religion, science, and philosophy in depth and mastered several languages. With only hours left, the banker was worried that he __90__. He slipped into the lawyer's room, ready to kill him but to read the letter on the desk stating that he __91__ The next morning, he received word that the lawyer had climbed out of the window and disappeared through the gate just hours before he was set to be released

The lawyer accepted but __88__$r$, $r$["volunteered to be locked up for 15 years", "was denied almost all contact with the outside world", "would prefer to live a solitary life without any riches", "is better than none", "would lose his fortune and could not keep up his end of the deal"]$r$::jsonb, $r$["volunteered to be locked up for 15 years"]$r$::jsonb, $r$正確答案：(A)volunteered to be locked up for 15 years。$r$, $r${"paperNumber": 88, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "87-91"}$r$::jsonb, $r$011ee0df5d96f23b9c5c7f07c14e229b4043288dd53496e91814f58d0f3d93af$r$, now() + (87 * interval '1 second'), now() + (87 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$011ee0df5d96f23b9c5c7f07c14e229b4043288dd53496e91814f58d0f3d93af$r$);

-- Q89
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 87-91 題】
In a party, the banker firmly believed that capital punishment was better and claimed that a lifetime in prison was equal to a slow and painful death. The lawyer disagreed, saying that any life __87__ An argument started between the two, only ending when the rich banker offered two million rubles if the lawyer could survive a five-year imprisonment. The lawyer accepted but __88__ If he gave up at any time before the agreed term, he would lose the bet and receive no money. The lawyer was imprisoned in a small house on the banker's property where he __89__ At first, the lawyer was lonely and he occupied his time with novels and playing piano. And as the end of his 15-year imprisonment neared, he had studied history, religion, science, and philosophy in depth and mastered several languages. With only hours left, the banker was worried that he __90__. He slipped into the lawyer's room, ready to kill him but to read the letter on the desk stating that he __91__ The next morning, he received word that the lawyer had climbed out of the window and disappeared through the gate just hours before he was set to be released

The lawyer was imprisoned in a small house on the banker's property where he __89__$r$, $r$["volunteered to be locked up for 15 years", "was denied almost all contact with the outside world", "would prefer to live a solitary life without any riches", "is better than none", "would lose his fortune and could not keep up his end of the deal"]$r$::jsonb, $r$["was denied almost all contact with the outside world"]$r$::jsonb, $r$正確答案：(B)was denied almost all contact with the outside world。$r$, $r${"paperNumber": 89, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "87-91"}$r$::jsonb, $r$5fe9c78a55f249d92e5c748fe8312847758c2f86a4c6609e01eb9734f4ec6b21$r$, now() + (88 * interval '1 second'), now() + (88 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5fe9c78a55f249d92e5c748fe8312847758c2f86a4c6609e01eb9734f4ec6b21$r$);

-- Q90
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 87-91 題】
In a party, the banker firmly believed that capital punishment was better and claimed that a lifetime in prison was equal to a slow and painful death. The lawyer disagreed, saying that any life __87__ An argument started between the two, only ending when the rich banker offered two million rubles if the lawyer could survive a five-year imprisonment. The lawyer accepted but __88__ If he gave up at any time before the agreed term, he would lose the bet and receive no money. The lawyer was imprisoned in a small house on the banker's property where he __89__ At first, the lawyer was lonely and he occupied his time with novels and playing piano. And as the end of his 15-year imprisonment neared, he had studied history, religion, science, and philosophy in depth and mastered several languages. With only hours left, the banker was worried that he __90__. He slipped into the lawyer's room, ready to kill him but to read the letter on the desk stating that he __91__ The next morning, he received word that the lawyer had climbed out of the window and disappeared through the gate just hours before he was set to be released

With only hours left, the banker was worried that he __90__.$r$, $r$["volunteered to be locked up for 15 years", "was denied almost all contact with the outside world", "would prefer to live a solitary life without any riches", "is better than none", "would lose his fortune and could not keep up his end of the deal"]$r$::jsonb, $r$["would lose his fortune and could not keep up his end of the deal"]$r$::jsonb, $r$正確答案：(E)would lose his fortune and could not keep up his end of the deal。$r$, $r${"paperNumber": 90, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "87-91"}$r$::jsonb, $r$1a58302dcc3ae4edf2183e70897786868e787207c2f4e5ad84854ebcb4a8dfe1$r$, now() + (89 * interval '1 second'), now() + (89 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a58302dcc3ae4edf2183e70897786868e787207c2f4e5ad84854ebcb4a8dfe1$r$);

-- Q91
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 87-91 題】
In a party, the banker firmly believed that capital punishment was better and claimed that a lifetime in prison was equal to a slow and painful death. The lawyer disagreed, saying that any life __87__ An argument started between the two, only ending when the rich banker offered two million rubles if the lawyer could survive a five-year imprisonment. The lawyer accepted but __88__ If he gave up at any time before the agreed term, he would lose the bet and receive no money. The lawyer was imprisoned in a small house on the banker's property where he __89__ At first, the lawyer was lonely and he occupied his time with novels and playing piano. And as the end of his 15-year imprisonment neared, he had studied history, religion, science, and philosophy in depth and mastered several languages. With only hours left, the banker was worried that he __90__. He slipped into the lawyer's room, ready to kill him but to read the letter on the desk stating that he __91__ The next morning, he received word that the lawyer had climbed out of the window and disappeared through the gate just hours before he was set to be released

He slipped into the lawyer's room, ready to kill him but to read the letter on the desk stating that he __91__$r$, $r$["volunteered to be locked up for 15 years", "was denied almost all contact with the outside world", "would prefer to live a solitary life without any riches", "is better than none", "would lose his fortune and could not keep up his end of the deal"]$r$::jsonb, $r$["would prefer to live a solitary life without any riches"]$r$::jsonb, $r$正確答案：(C)would prefer to live a solitary life without any riches。$r$, $r${"paperNumber": 91, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "87-91"}$r$::jsonb, $r$33739667688d84c687a2030f0efa07193f3e9db7475fa76b550366a113b5e193$r$, now() + (90 * interval '1 second'), now() + (90 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$33739667688d84c687a2030f0efa07193f3e9db7475fa76b550366a113b5e193$r$);

-- Q92
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 92-93 題】
In May, June, or July each year, Thailand celebrates its own version of the Day of the Dead. This holiday is known as Boon Para Wate, and its celebrations in honor of the dead are spread over three days. On the first day, there is a large parade. Amid all the festivities, the youngest in the crowd tend to play jokes on the older people present. In addition, torches are lit to guide the spirits of the dead.

On the second day, the fires of those torches are put out. Then, on the final day, Buddhist monks recite special words about the final reincarnation of the Buddha.

In the Thai countryside, a similar celebration called Gin Salat is held each November, when people build huge salats, or towers, made of household goods. These goods are intended as gifts to be used by spirits in the afterlife and can include such items as toothbrushes, toothpaste, and even money in case the ghosts need to buy anything for themselves. At the end of the celebration, the salats are taken down, and people leave donations at their local temples to bring them and their ancestors good luck.

Based on this passage, the following table lists two ways that people in Thailand celebrate the dead. Please answer questions 1–2 accordingly.

Festival | Boon Para Wate | Gin Salat
Time | May–July | November
Activities | __(1)__, torches, reciting prayers | Offering towers of gifts, donations
Atmosphere | More __(2)__ | More serious

What's the best answer for blank 1?$r$, $r$["Dancing.", "Singing.", "Joking.", "A parade."]$r$::jsonb, $r$["A parade."]$r$::jsonb, $r$正確答案：(D)A parade.。$r$, $r${"paperNumber": 92, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "92-93"}$r$::jsonb, $r$a4ff709f32c04a232271699942cf5ff5f06837d953b6fb9f9d460e16d464a72b$r$, now() + (91 * interval '1 second'), now() + (91 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a4ff709f32c04a232271699942cf5ff5f06837d953b6fb9f9d460e16d464a72b$r$);

-- Q93
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 92-93 題】
In May, June, or July each year, Thailand celebrates its own version of the Day of the Dead. This holiday is known as Boon Para Wate, and its celebrations in honor of the dead are spread over three days. On the first day, there is a large parade. Amid all the festivities, the youngest in the crowd tend to play jokes on the older people present. In addition, torches are lit to guide the spirits of the dead.

On the second day, the fires of those torches are put out. Then, on the final day, Buddhist monks recite special words about the final reincarnation of the Buddha.

In the Thai countryside, a similar celebration called Gin Salat is held each November, when people build huge salats, or towers, made of household goods. These goods are intended as gifts to be used by spirits in the afterlife and can include such items as toothbrushes, toothpaste, and even money in case the ghosts need to buy anything for themselves. At the end of the celebration, the salats are taken down, and people leave donations at their local temples to bring them and their ancestors good luck.

Based on this passage, the following table lists two ways that people in Thailand celebrate the dead. Please answer questions 1–2 accordingly.

Festival | Boon Para Wate | Gin Salat
Time | May–July | November
Activities | __(1)__, torches, reciting prayers | Offering towers of gifts, donations
Atmosphere | More __(2)__ | More serious

What's the best answer for blank 2?$r$, $r$["Independent.", "Attractive.", "Playful.", "Sorrowful."]$r$::jsonb, $r$["Playful."]$r$::jsonb, $r$正確答案：(C)Playful.。$r$, $r${"paperNumber": 93, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "92-93"}$r$::jsonb, $r$1ab0b5d9113e162b7cc5f1b7221f83c6853923b3c6c134a350104449e0122de0$r$, now() + (92 * interval '1 second'), now() + (92 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1ab0b5d9113e162b7cc5f1b7221f83c6853923b3c6c134a350104449e0122de0$r$);

-- Q94
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 94-97 題】
While campaigning for a third term as president of the United States in 1912, Theodore Roosevelt visited Wisconsin to deliver a speech. Riding in an open-top car, he stood up to wave to the people gathering on the streets. At that moment, a local bar owner named John Schrank moved forward and shot Roosevelt in the chest.

The bullet hit Roosevelt but was slowed down by the glasses case and speech notes folded in his coat pocket. As Schrank was quickly arrested, Roosevelt's staff insisted that he go to the hospital. But Roosevelt refused their pleas*. He argued that because he was not bleeding from the mouth, the bullet had not hit his lungs. Thus, he wanted to continue as planned and deliver his speech to the waiting crowd of 10,000 people.

Roosevelt was a strong and determined man. His staff knew they wouldn't be able to change his mind. Still bleeding from the chest, Roosevelt climbed to the stage. Slowly, he unbuttoned his jacket and showed the crowd the growing bloodstain* on his shirt. Then he announced, "Ladies and gentlemen, I have just been shot. But it takes more than that to kill a bull moose*!"

Roosevelt ended up speaking for over 90 minutes before finally agreeing to go to the hospital. The length of his speech and the many pages of notes were what slowed the bullet and ultimately saved Roosevelt's life, making it one of the most remarkable public speeches in history.

註：plea 懇求 bloodstain 血跡 bull moose （由羅斯福領導的）進步黨黨員，以公駝鹿為其黨徽

What's the passage mainly about?$r$, $r$["How Roosevelt won his third term.", "Why Roosevelt ran for his third term.", "What Roosevelt said in his remarkable speech.", "How Roosevelt was shot and then delivered a great speech."]$r$::jsonb, $r$["How Roosevelt was shot and then delivered a great speech."]$r$::jsonb, $r$正確答案：(D)How Roosevelt was shot and then delivered a great speech.。$r$, $r${"paperNumber": 94, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "94-97"}$r$::jsonb, $r$6a337cc8ce66689e34fd1027a2178f834a39098b8b73d1d751de8b43fce907e9$r$, now() + (93 * interval '1 second'), now() + (93 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a337cc8ce66689e34fd1027a2178f834a39098b8b73d1d751de8b43fce907e9$r$);

-- Q95
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 94-97 題】
While campaigning for a third term as president of the United States in 1912, Theodore Roosevelt visited Wisconsin to deliver a speech. Riding in an open-top car, he stood up to wave to the people gathering on the streets. At that moment, a local bar owner named John Schrank moved forward and shot Roosevelt in the chest.

The bullet hit Roosevelt but was slowed down by the glasses case and speech notes folded in his coat pocket. As Schrank was quickly arrested, Roosevelt's staff insisted that he go to the hospital. But Roosevelt refused their pleas*. He argued that because he was not bleeding from the mouth, the bullet had not hit his lungs. Thus, he wanted to continue as planned and deliver his speech to the waiting crowd of 10,000 people.

Roosevelt was a strong and determined man. His staff knew they wouldn't be able to change his mind. Still bleeding from the chest, Roosevelt climbed to the stage. Slowly, he unbuttoned his jacket and showed the crowd the growing bloodstain* on his shirt. Then he announced, "Ladies and gentlemen, I have just been shot. But it takes more than that to kill a bull moose*!"

Roosevelt ended up speaking for over 90 minutes before finally agreeing to go to the hospital. The length of his speech and the many pages of notes were what slowed the bullet and ultimately saved Roosevelt's life, making it one of the most remarkable public speeches in history.

註：plea 懇求 bloodstain 血跡 bull moose （由羅斯福領導的）進步黨黨員，以公駝鹿為其黨徽

Why didn't the shot kill Roosevelt immediately?$r$, $r$["Roosevelt was shot by a fake bullet.", "The shooter didn't aim at the right place.", "The bullet was stopped by something in his pocket.", "Roosevelt wore a vest that could stop bullets from going through it."]$r$::jsonb, $r$["The bullet was stopped by something in his pocket."]$r$::jsonb, $r$正確答案：(C)The bullet was stopped by something in his pocket.。$r$, $r${"paperNumber": 95, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "94-97"}$r$::jsonb, $r$1c28dcd8b15a4c65e7c7258f3b363af62383032747fcf1bc80a2e6519051be87$r$, now() + (94 * interval '1 second'), now() + (94 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1c28dcd8b15a4c65e7c7258f3b363af62383032747fcf1bc80a2e6519051be87$r$);

-- Q96
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 94-97 題】
While campaigning for a third term as president of the United States in 1912, Theodore Roosevelt visited Wisconsin to deliver a speech. Riding in an open-top car, he stood up to wave to the people gathering on the streets. At that moment, a local bar owner named John Schrank moved forward and shot Roosevelt in the chest.

The bullet hit Roosevelt but was slowed down by the glasses case and speech notes folded in his coat pocket. As Schrank was quickly arrested, Roosevelt's staff insisted that he go to the hospital. But Roosevelt refused their pleas*. He argued that because he was not bleeding from the mouth, the bullet had not hit his lungs. Thus, he wanted to continue as planned and deliver his speech to the waiting crowd of 10,000 people.

Roosevelt was a strong and determined man. His staff knew they wouldn't be able to change his mind. Still bleeding from the chest, Roosevelt climbed to the stage. Slowly, he unbuttoned his jacket and showed the crowd the growing bloodstain* on his shirt. Then he announced, "Ladies and gentlemen, I have just been shot. But it takes more than that to kill a bull moose*!"

Roosevelt ended up speaking for over 90 minutes before finally agreeing to go to the hospital. The length of his speech and the many pages of notes were what slowed the bullet and ultimately saved Roosevelt's life, making it one of the most remarkable public speeches in history.

註：plea 懇求 bloodstain 血跡 bull moose （由羅斯福領導的）進步黨黨員，以公駝鹿為其黨徽

Why did Roosevelt refuse to go to the hospital immediately?$r$, $r$["He wanted to give his speech as scheduled.", "He wasn't injured by the shot.", "The doctor gave him treatment immediately on the spot.", "His staff suggested that he arouse people's sympathy by showing his injury."]$r$::jsonb, $r$["He wanted to give his speech as scheduled."]$r$::jsonb, $r$正確答案：(A)He wanted to give his speech as scheduled.。$r$, $r${"paperNumber": 96, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "94-97"}$r$::jsonb, $r$68a1739e3e87535ccff1800e4d609b136704b0e4bb7453caff914fb319e39c09$r$, now() + (95 * interval '1 second'), now() + (95 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$68a1739e3e87535ccff1800e4d609b136704b0e4bb7453caff914fb319e39c09$r$);

-- Q97
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 第三次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 L7-L9 + Review 3 中級單字書 Level 2 Units7,8 Level 3 Unit1; LIVE12/1-1/13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 94-97 題】
While campaigning for a third term as president of the United States in 1912, Theodore Roosevelt visited Wisconsin to deliver a speech. Riding in an open-top car, he stood up to wave to the people gathering on the streets. At that moment, a local bar owner named John Schrank moved forward and shot Roosevelt in the chest.

The bullet hit Roosevelt but was slowed down by the glasses case and speech notes folded in his coat pocket. As Schrank was quickly arrested, Roosevelt's staff insisted that he go to the hospital. But Roosevelt refused their pleas*. He argued that because he was not bleeding from the mouth, the bullet had not hit his lungs. Thus, he wanted to continue as planned and deliver his speech to the waiting crowd of 10,000 people.

Roosevelt was a strong and determined man. His staff knew they wouldn't be able to change his mind. Still bleeding from the chest, Roosevelt climbed to the stage. Slowly, he unbuttoned his jacket and showed the crowd the growing bloodstain* on his shirt. Then he announced, "Ladies and gentlemen, I have just been shot. But it takes more than that to kill a bull moose*!"

Roosevelt ended up speaking for over 90 minutes before finally agreeing to go to the hospital. The length of his speech and the many pages of notes were what slowed the bullet and ultimately saved Roosevelt's life, making it one of the most remarkable public speeches in history.

註：plea 懇求 bloodstain 血跡 bull moose （由羅斯福領導的）進步黨黨員，以公駝鹿為其黨徽

What can be inferred from the passage?$r$, $r$["Roosevelt and his staff made up this incident to win the election.", "The staff had predicted the incident, so they put something in Roosevelt's coat pocket.", "Roosevelt might have been killed if his speech hadn't been so long.", "The speech was remarkable simply because of the shooting incident."]$r$::jsonb, $r$["Roosevelt might have been killed if his speech hadn't been so long."]$r$::jsonb, $r$正確答案：(C)Roosevelt might have been killed if his speech hadn't been so long.。$r$, $r${"paperNumber": 97, "paper": "明倫高中 111-1 第三次期中考 英文", "source": "minglun-111-1", "group": "94-97"}$r$::jsonb, $r$31dfd49a686e157c640dbd482fd88834f0fe301449fbe527099c23b5565c2d83$r$, now() + (96 * interval '1 second'), now() + (96 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31dfd49a686e157c640dbd482fd88834f0fe301449fbe527099c23b5565c2d83$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$455e9732f70e636696f4feaf02903b9b33d3c1b9cb06fe658f8b210f4c1c2968$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$885951da8dbd882c4805d93ae9c34f3a19bffe262f5feb31b059ff923dc9b7e1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ec50e356e091647fd2e11a8f0902e393f737e114db0026b5fbaf15378b1e0f6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4f4f458b952155f02c0c58cb5185d59532e450763fbdfb1b75f5dc968096ccdc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c6b6004f0f7ba87be693171331dd756e3ea24bf35bf868bdc8f52298bb482352$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0deed1b3c69f2bfd3573774b8d224b9a01d3ea4be6e17a1f90ff674611cfd081$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c7c994a66ddf8eb9b3108e2bc07fd37dbf2bb6b5f56dfa3dbfba25c4ec4d0975$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b0261fecc490b17c1e43ac8f0ff5139573546f4d04b7dc557bfc32c4e646ec48$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7592e816b59cd752630f7719259b4301d98160a86be9e5f71caa95f567423809$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8432b1474b62d8763af0dd0467fe12f0841a12ca89252a2dd000057c5947f5a9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$be48d1d32a771465352cc6fce33814c1cc4df1ca47cda22001185a33cd332f66$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bd4793e8d9c20eb8bf704fd980dc2cf915e69aad1955ab478edb8e80a0bd4233$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b65332e770213b45b8ff3b6da42d8ebf57d5906e48cfa0cf7c1540347ef1fdeb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d3458f3f52c45678546c44c1e16e03fd17aeff0368fe47dedc9efd8e8ab60659$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3ab170b533ca5de32b571defc0f96e4e2d50a496c399ac7deaf5e2cd0c5311bc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8f3d2d01db821feaca87aca739e97db64e690ef19ed1467843b7280c85c18d4b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eba9ddaa7704a9f7887d21978e35bd11d0ee9eb9d65bac153dcb2134eaef36d7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$434ce7040fd5a608cc4dbeb650176406c45f1e1456689dbdf165f6bc50492f43$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8315e31c1212a8d2f2985148eb82a3562c9bde703bc576bfadfdf104e8cf2510$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$691dde95acb9e053b4ed7f9b52d46471165a9fde437a8c5a4afa5b9557429dd7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$389f7346327e133ad3865a2029f6130f0da17b263e8328d8755b370a71ba4c44$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$843d3f17612a54ffe44145355f44f9c25bc70d2038a5b6273e6037ed0045b8ae$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ad4eab6f2a91c6f04e28de2e7e7b7b7d188852e2fbb4e5b5dd0d8ced372fc0ca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$511a385ee1914ecd9f8614758b08446e76afdab666c3bb957fd00db359b7e384$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d8dad3cc7c5ed992d8ea350fd663888dc7e53042023f2fdd0e47441dab182f4c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$21b4505b73231d00cfd1a79f693e10f89ac5ccb177c69cc71ffdf7391f4a9291$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$555095afb5e11e84be2c1fe3c8f1f34904c1fa3f0abfc405d36f92edac4881fc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$66b2228164bba9bdf0a700ce384670c95d2874ed9a96da7b1e9d921b02fa838e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$96c3de4d1b0b58fa771d2a1253b724a38f982b6af1b202a4674ffb01703fd782$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b210d4c30b1d464f2dbcd682928ad6491ca7b423b94f28e212cab4f3f8c6fe4a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$50cb3557a7415f779925fc1e81ca45d5371587e62c8698078534c78e33c42915$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f54f922e33c77d846b07a955931e086b68e2489db0c248af9bd0f600cb255ecc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5cf08e5a40b403c9b3d32d8e64a1424474bf0ed35708757884e625f61a10fdba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$43a9c48fe86dd57db50ebb4b8e266371d2dd2c21ad60652c154f54ada17cfcb1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a1f716cf738ea9fafcf7115da2386b5109c4a1783627553ea9f24979357a695b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4180bd2a9594828d36ae8f153923a93a9efdc9ce62eb5f199ac9490768a64a52$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$55077a8cb511797dad0ec71af29241bf95d6724f86b404ad380f4e0ab21411aa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ac506b251bc95376e7daadf26983c0733a0136c28f6d80391026f1bf0ce3300$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$62d68c7ccfdab6b2162d210a577b329ba765ba343d8460d98c662c8833f1d6ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9ed09e9a1d36d53fc9b08814df23e043a469be258422c70577fc6473677172da$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2bfb67e703e24876bd2e78faa0a42d6f9e68bc3291e44f9d721bc80edf0680c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c81bc60d06d59c4ede21952eab7f257893b675d10ae2f9e936417e8f8e4363f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d8e00f1fb9db55dcf2591378364277f749a2a9c5c915d40c3a58d8c160430f20$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b47f4508ada902d4994dc04e1dc93a43387c813d14b828f1effbd36bb4b11278$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e5aa80398860c82f122c570dfae588dbccc96a6b8c291e970714a059f1cb6952$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca4fcc9d327e79f913c11d51a0843306656a7d29f21c34d7f3ffa0436954ff11$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$126af46e7fb64a7dfab7e01f8454ea8c99248340d784c987cc1e5721b50fc4bc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8e0080783fcd1b46bb65c1758ddba412501e2540f1937d047a5eb8d226c6b071$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dac43f2d3f6621b0a641180f8b07077f0cafd571de820dd0bea9a7db88a40c94$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5c75398c605a2fd09d266b1c7953dbc0b471685249b52d2b480c839b6b5052b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1b611961838c2fabe6e6026f713db8133d277f2d4ffa61abd6981a4a2943bbb1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$48e296af9ee36202095852033302ad20781e46bfaba37ac85e95866a57c6b166$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78be60103b8042a2a44d52f5d22acc78875d0f00c397a4eeeeab6d08f74a8641$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$54514f766285156e5321937c7edf5fa6dc97d9f5b71a70438f7a7b38f4310f80$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$013ee164bbb944550fc09d64170ed5516f38d14a1951385f8273ec7df72180f5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8248d3f5bd7bbea905972b8c7e579a911329ba74656755f3f8be8d90ceed5a68$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e386d3e7d0adb35b089006b36dfd610b4a3605072794223dde7a48a26e786891$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3de4ee68c2e2c5f378ef9dee5b5beab4fc5fd3f2224af59155e41988a67d4361$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6c565133e77a792e1cf5b6770a5daeb43cbe0763aee176b6bb151c6294d7cda3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4fd95881c21d8ec826d2785c00bd4f850c2aa34c0a97374c4aa62bb98e4613fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c13c628d8ee257f5ad159f3b870f16a849500c656ad4c7dbf326dcc4f93fb33b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f7a7ad254bf9c28d0c6e39f4b9e84bb98fade02e606f91c2eedbe0f39378a641$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$79b64b95fe75ffe0de5f5886e64aec8fc00604fcd4fc49347bb82f86d3433386$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c5663def5d5f02622aa1e106f53252fc4d4a58002e2af6ff5f2788e2ff293b89$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$33a9199215ee2d26d1a0465830b0aab20d5f560bc2f3dd31380f9ba4902ba7ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d6affd0678dcb8cb2f5e695148dce6eac14a14c27e10c032565d03d39b3384e4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$586b8b9079bf39c01c9f1d2f4a230ceeccb2ea39c619cd79f596583a0dc63dc0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$15d5332413be6ea7e9bd4ea54af8c2cbb879031d315dd643ea81617ee554f1f7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8268d40d77e50d8ee7c2a9a1dc5836538edec438c550ba720efabe3a06488b48$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ce643fe9b09c5d880a56353c3e118410f4cab3149c17b98685ee46d2001ada13$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8fdd9767baf64df0e7973d5f17c175d4b664c5b38e1997abd1adcb9f478f6d78$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$459dad83fd9924b3fac720e33d1948c5bd4586e4404a05791f48579a71b7e718$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c498ca0ced28d405f580f366d47332a54e91f5458008e3c4cb75f7084a8089c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$688e449643cce180fcd8989f5fa88172d3dd231536d9f303d8702a0de4039801$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$606ea433b49d14cba387b8160ff14592b386f1d6968866695b39adbd320aeaa0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$22d5cd5944f078dfb28eab9cfe054391f5a43113a9f528e596f94fef4ada0684$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a60bd48c13f616fc8086e906e93534de461008ccf0489d639d9b4c1c6038281$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f6c2354faf23cca3625ffe19a7c46208305bc0bdc36d63188e4e4146e8680793$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$27945f7e7d27c9be23408f3c9aea98b97925c3ba4a8393dae1956461fb3c9df1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4f6fdd89ab3f04c0941ee6267287b618c132f7a94fd2c3a55c3b7ccb2e329d66$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f7ff2ff8168cc71b64780c72938ee533c68a96ac308945bfa0861cb4849e6c51$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$29b6d5e140396f7dff6f479fbd4a02d2c37a387f4c5f6b2d9fb66c248af2977a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bf02ed2ab8ef0efe5fa8c2be2cc0fcd01ed703b9cfc67752194b5ed8175d93bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99e1d9615560c0c3a8e7ce0fc70bc03e242c2f0687623ead10d9776fd12eab88$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$995a5d92e4c3992c284bf9f47677bfe97783997990fe54838793e79ba8e3fd22$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a15e20884848ab990228d9ee060a4c1010f41b288129388b6851c66d8c820748$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$446ce31debe567f0c238eb6c8e699ec57f5805289eabf3aba346bf808845f3ef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$011ee0df5d96f23b9c5c7f07c14e229b4043288dd53496e91814f58d0f3d93af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5fe9c78a55f249d92e5c748fe8312847758c2f86a4c6609e01eb9734f4ec6b21$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a58302dcc3ae4edf2183e70897786868e787207c2f4e5ad84854ebcb4a8dfe1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$33739667688d84c687a2030f0efa07193f3e9db7475fa76b550366a113b5e193$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a4ff709f32c04a232271699942cf5ff5f06837d953b6fb9f9d460e16d464a72b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1ab0b5d9113e162b7cc5f1b7221f83c6853923b3c6c134a350104449e0122de0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a337cc8ce66689e34fd1027a2178f834a39098b8b73d1d751de8b43fce907e9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1c28dcd8b15a4c65e7c7258f3b363af62383032747fcf1bc80a2e6519051be87$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$68a1739e3e87535ccff1800e4d609b136704b0e4bb7453caff914fb319e39c09$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$037cacdf-43b0-439e-8617-c0a9f86423f0$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:dd6d06d8-5190-4c90-975a-061b9c4b1607", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31dfd49a686e157c640dbd482fd88834f0fe301449fbe527099c23b5565c2d83$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$455e9732f70e636696f4feaf02903b9b33d3c1b9cb06fe658f8b210f4c1c2968$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$885951da8dbd882c4805d93ae9c34f3a19bffe262f5feb31b059ff923dc9b7e1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ec50e356e091647fd2e11a8f0902e393f737e114db0026b5fbaf15378b1e0f6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4f4f458b952155f02c0c58cb5185d59532e450763fbdfb1b75f5dc968096ccdc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c6b6004f0f7ba87be693171331dd756e3ea24bf35bf868bdc8f52298bb482352$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0deed1b3c69f2bfd3573774b8d224b9a01d3ea4be6e17a1f90ff674611cfd081$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c7c994a66ddf8eb9b3108e2bc07fd37dbf2bb6b5f56dfa3dbfba25c4ec4d0975$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b0261fecc490b17c1e43ac8f0ff5139573546f4d04b7dc557bfc32c4e646ec48$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7592e816b59cd752630f7719259b4301d98160a86be9e5f71caa95f567423809$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8432b1474b62d8763af0dd0467fe12f0841a12ca89252a2dd000057c5947f5a9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$be48d1d32a771465352cc6fce33814c1cc4df1ca47cda22001185a33cd332f66$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bd4793e8d9c20eb8bf704fd980dc2cf915e69aad1955ab478edb8e80a0bd4233$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b65332e770213b45b8ff3b6da42d8ebf57d5906e48cfa0cf7c1540347ef1fdeb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d3458f3f52c45678546c44c1e16e03fd17aeff0368fe47dedc9efd8e8ab60659$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3ab170b533ca5de32b571defc0f96e4e2d50a496c399ac7deaf5e2cd0c5311bc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8f3d2d01db821feaca87aca739e97db64e690ef19ed1467843b7280c85c18d4b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eba9ddaa7704a9f7887d21978e35bd11d0ee9eb9d65bac153dcb2134eaef36d7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$434ce7040fd5a608cc4dbeb650176406c45f1e1456689dbdf165f6bc50492f43$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8315e31c1212a8d2f2985148eb82a3562c9bde703bc576bfadfdf104e8cf2510$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$691dde95acb9e053b4ed7f9b52d46471165a9fde437a8c5a4afa5b9557429dd7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$389f7346327e133ad3865a2029f6130f0da17b263e8328d8755b370a71ba4c44$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$843d3f17612a54ffe44145355f44f9c25bc70d2038a5b6273e6037ed0045b8ae$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ad4eab6f2a91c6f04e28de2e7e7b7b7d188852e2fbb4e5b5dd0d8ced372fc0ca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$511a385ee1914ecd9f8614758b08446e76afdab666c3bb957fd00db359b7e384$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d8dad3cc7c5ed992d8ea350fd663888dc7e53042023f2fdd0e47441dab182f4c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$21b4505b73231d00cfd1a79f693e10f89ac5ccb177c69cc71ffdf7391f4a9291$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$555095afb5e11e84be2c1fe3c8f1f34904c1fa3f0abfc405d36f92edac4881fc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$66b2228164bba9bdf0a700ce384670c95d2874ed9a96da7b1e9d921b02fa838e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$96c3de4d1b0b58fa771d2a1253b724a38f982b6af1b202a4674ffb01703fd782$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b210d4c30b1d464f2dbcd682928ad6491ca7b423b94f28e212cab4f3f8c6fe4a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$50cb3557a7415f779925fc1e81ca45d5371587e62c8698078534c78e33c42915$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f54f922e33c77d846b07a955931e086b68e2489db0c248af9bd0f600cb255ecc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5cf08e5a40b403c9b3d32d8e64a1424474bf0ed35708757884e625f61a10fdba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$43a9c48fe86dd57db50ebb4b8e266371d2dd2c21ad60652c154f54ada17cfcb1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a1f716cf738ea9fafcf7115da2386b5109c4a1783627553ea9f24979357a695b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4180bd2a9594828d36ae8f153923a93a9efdc9ce62eb5f199ac9490768a64a52$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$55077a8cb511797dad0ec71af29241bf95d6724f86b404ad380f4e0ab21411aa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ac506b251bc95376e7daadf26983c0733a0136c28f6d80391026f1bf0ce3300$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$62d68c7ccfdab6b2162d210a577b329ba765ba343d8460d98c662c8833f1d6ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9ed09e9a1d36d53fc9b08814df23e043a469be258422c70577fc6473677172da$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2bfb67e703e24876bd2e78faa0a42d6f9e68bc3291e44f9d721bc80edf0680c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c81bc60d06d59c4ede21952eab7f257893b675d10ae2f9e936417e8f8e4363f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d8e00f1fb9db55dcf2591378364277f749a2a9c5c915d40c3a58d8c160430f20$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b47f4508ada902d4994dc04e1dc93a43387c813d14b828f1effbd36bb4b11278$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e5aa80398860c82f122c570dfae588dbccc96a6b8c291e970714a059f1cb6952$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca4fcc9d327e79f913c11d51a0843306656a7d29f21c34d7f3ffa0436954ff11$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$126af46e7fb64a7dfab7e01f8454ea8c99248340d784c987cc1e5721b50fc4bc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8e0080783fcd1b46bb65c1758ddba412501e2540f1937d047a5eb8d226c6b071$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dac43f2d3f6621b0a641180f8b07077f0cafd571de820dd0bea9a7db88a40c94$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5c75398c605a2fd09d266b1c7953dbc0b471685249b52d2b480c839b6b5052b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1b611961838c2fabe6e6026f713db8133d277f2d4ffa61abd6981a4a2943bbb1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$48e296af9ee36202095852033302ad20781e46bfaba37ac85e95866a57c6b166$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78be60103b8042a2a44d52f5d22acc78875d0f00c397a4eeeeab6d08f74a8641$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$54514f766285156e5321937c7edf5fa6dc97d9f5b71a70438f7a7b38f4310f80$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$013ee164bbb944550fc09d64170ed5516f38d14a1951385f8273ec7df72180f5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8248d3f5bd7bbea905972b8c7e579a911329ba74656755f3f8be8d90ceed5a68$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e386d3e7d0adb35b089006b36dfd610b4a3605072794223dde7a48a26e786891$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3de4ee68c2e2c5f378ef9dee5b5beab4fc5fd3f2224af59155e41988a67d4361$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6c565133e77a792e1cf5b6770a5daeb43cbe0763aee176b6bb151c6294d7cda3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4fd95881c21d8ec826d2785c00bd4f850c2aa34c0a97374c4aa62bb98e4613fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c13c628d8ee257f5ad159f3b870f16a849500c656ad4c7dbf326dcc4f93fb33b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f7a7ad254bf9c28d0c6e39f4b9e84bb98fade02e606f91c2eedbe0f39378a641$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$79b64b95fe75ffe0de5f5886e64aec8fc00604fcd4fc49347bb82f86d3433386$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c5663def5d5f02622aa1e106f53252fc4d4a58002e2af6ff5f2788e2ff293b89$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$33a9199215ee2d26d1a0465830b0aab20d5f560bc2f3dd31380f9ba4902ba7ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d6affd0678dcb8cb2f5e695148dce6eac14a14c27e10c032565d03d39b3384e4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$586b8b9079bf39c01c9f1d2f4a230ceeccb2ea39c619cd79f596583a0dc63dc0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$15d5332413be6ea7e9bd4ea54af8c2cbb879031d315dd643ea81617ee554f1f7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8268d40d77e50d8ee7c2a9a1dc5836538edec438c550ba720efabe3a06488b48$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ce643fe9b09c5d880a56353c3e118410f4cab3149c17b98685ee46d2001ada13$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8fdd9767baf64df0e7973d5f17c175d4b664c5b38e1997abd1adcb9f478f6d78$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$459dad83fd9924b3fac720e33d1948c5bd4586e4404a05791f48579a71b7e718$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c498ca0ced28d405f580f366d47332a54e91f5458008e3c4cb75f7084a8089c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$688e449643cce180fcd8989f5fa88172d3dd231536d9f303d8702a0de4039801$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$606ea433b49d14cba387b8160ff14592b386f1d6968866695b39adbd320aeaa0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$22d5cd5944f078dfb28eab9cfe054391f5a43113a9f528e596f94fef4ada0684$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a60bd48c13f616fc8086e906e93534de461008ccf0489d639d9b4c1c6038281$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f6c2354faf23cca3625ffe19a7c46208305bc0bdc36d63188e4e4146e8680793$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$27945f7e7d27c9be23408f3c9aea98b97925c3ba4a8393dae1956461fb3c9df1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 80, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4f6fdd89ab3f04c0941ee6267287b618c132f7a94fd2c3a55c3b7ccb2e329d66$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 81, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f7ff2ff8168cc71b64780c72938ee533c68a96ac308945bfa0861cb4849e6c51$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 82, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$29b6d5e140396f7dff6f479fbd4a02d2c37a387f4c5f6b2d9fb66c248af2977a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 83, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bf02ed2ab8ef0efe5fa8c2be2cc0fcd01ed703b9cfc67752194b5ed8175d93bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 84, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99e1d9615560c0c3a8e7ce0fc70bc03e242c2f0687623ead10d9776fd12eab88$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 85, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$995a5d92e4c3992c284bf9f47677bfe97783997990fe54838793e79ba8e3fd22$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 86, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a15e20884848ab990228d9ee060a4c1010f41b288129388b6851c66d8c820748$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 87, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$446ce31debe567f0c238eb6c8e699ec57f5805289eabf3aba346bf808845f3ef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 88, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$011ee0df5d96f23b9c5c7f07c14e229b4043288dd53496e91814f58d0f3d93af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 89, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5fe9c78a55f249d92e5c748fe8312847758c2f86a4c6609e01eb9734f4ec6b21$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 90, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a58302dcc3ae4edf2183e70897786868e787207c2f4e5ad84854ebcb4a8dfe1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 91, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$33739667688d84c687a2030f0efa07193f3e9db7475fa76b550366a113b5e193$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 92, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a4ff709f32c04a232271699942cf5ff5f06837d953b6fb9f9d460e16d464a72b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 93, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1ab0b5d9113e162b7cc5f1b7221f83c6853923b3c6c134a350104449e0122de0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 94, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a337cc8ce66689e34fd1027a2178f834a39098b8b73d1d751de8b43fce907e9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 95, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1c28dcd8b15a4c65e7c7258f3b363af62383032747fcf1bc80a2e6519051be87$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 96, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$68a1739e3e87535ccff1800e4d609b136704b0e4bb7453caff914fb319e39c09$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 第三次期中考 英文$r$, $r${"paperNumber": 97, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31dfd49a686e157c640dbd482fd88834f0fe301449fbe527099c23b5565c2d83$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
