-- 明倫高中 112-1 期末考 英文（一年級）：77 題（49 單選 + 26 填空 + 2 翻譯），段考衝刺題庫。
-- Source: Wei's own paper (臺北市立明倫高級中學 112 學年度 一年級期末考英文科
-- 試題卷，第 1 學期；範圍：課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月
-- w1+w2; unit9+14；試題卷 pp.1-5 + 空白答案紙 p.6 + 已填答案紙 p.9 + 標準答案表
-- p.11；PDF pp.6/8/10/12 為空白掃描頁）。題目、選項與題組文章逐字轉錄自試卷原
-- 文，未改寫、未改述、未生成任何題目；答案取自試卷標準答案表與已填答案紙（見下
-- ANSWER-KEY COVERAGE）。解析僅為最簡事實：正確選項的字母與其選項原文，不做推
-- 論、不寫分析。
--
-- SEMESTER: 第1學期 (112學年度第1學期, verified from the paper header "第 1 學期").
-- Stored as a structured field: formalScope.semester = 1 (jsonb, no migration
-- needed; /exam-hubs/available already returns formalScope). 第1學期 / 上學期
-- = 1, 下學期 = 2. Do NOT use question_banks.semester (that would need an
-- endpoint change). This is the hub coordinator's decision for the
-- grade -> semester -> entries split.
--
-- TITLE: "高一 上學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期 第{N}次段考,
-- N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次). This replaces the earlier
-- "one meaningful English name" rule; the old title "Graffiti" is retired.
--
-- SCORE: 1 point per auto-scored question, raw count only — except Q66,
-- which is 3 pts (1 per blank; the paper states "3% 每小題一分"). The
-- paper's Part I is 80% and Part II (written) is 20%; this migration covers
-- 77 questions: 49 single-choice + 26 fill (Q41-56, Q65, Q66, Part II A
-- items 1-8), so target_score = 77 (NOT the paper's 100). The 2 translation
-- items (Part II B 9-10) carry points = 0 and maxPoints = 4 each: AI-judged,
-- not in the auto-scored target. Multi-blank fill questions split their
-- 1 pt across blanks (Q65: 0.5 + 0.5; Part II A item 7: 0.5 + 0.5; item 8:
-- 0.25 x 4); Q66's blanks are 1 pt each (paper-stated, not split); blanks
-- sum to the question's points. Nothing converts to any other scale, no
-- band / TOEIC / 學測 conversion, no fake content.
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure
-- (the Q66 table is plain text). No image files to upload.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper-order offset: Part I Qn -> n-1 (Q1 -> 0 ... Q67 -> 66;
-- offset 65 is Q66), Part II A item m -> 66+m (67-74), Part II B item m
-- -> 66+m (75-76). now() is
-- constant inside one transaction, so without the offset all rows would tie
-- and ORDER BY created_at (the /exam-hubs/:id/questions endpoint) could
-- return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role='owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as the admin exam-hub confirm flow,
-- which stamps the acting admin; here the migration has no acting admin, so
-- the earliest owner stands in as the bank creator.
--
-- COUNT RECONCILIATION (verified against the scanned paper, p-01.png … p-12.png):
--   Part I (Q1-67): vocabulary Q1-10: 10; cloze Q11-40: 30 (groups 11-14: 4 /
--     15-16: 2 / 17-20: 4 / 21-30: 10 / 31-40: 10); blank-filling Q41-56: 16
--     (groups 41-43: 3 / 44-48: 5 / 49-53: 5 / 54-56: 3); discourse Q57-60: 4;
--     reading Q61-64: 4; integrated Q65: fill-in 1 / Q66: matching 1 / Q67: 1.
--   Part II (written): A vocabulary fill-in items 1-8 (12 blanks) + B
--     translation items 9 (4 blanks) + 10 (1 sentence).
--   SQL: 77 questions — 49 single-choice (Q1-40, Q57-60, Q61-64, Q67), 26 fill (Q41-56, Q65, Q66, Part II A items 1-8), 2 translation (Part II B 9-10); 1 hub, 1 bank.
--   TOTAL transcribed: 67 Part I items + 10 Part II items.
--
-- ANSWER-KEY COVERAGE: Q1-64 read from the paper's printed 標準答案表 (PDF
-- p.11, 臺北市立明倫高中 112學年度 第1學期 第01次 期末考 1年級(英文)標準答案表,
-- 列印日期 2024/1/22); every letter checked against its question's options.
-- Q65-67 are blank in that table; their answers come from the filled answer
-- sheet (PDF p.9, version A, handwritten "A"): 65 = experiments / balances,
-- 66 = (1) B (2) C (3) A, 67 = C. Part II keys from the same filled sheet.
-- None guessed, none solved by the transcriber.
-- LOW-CONFIDENCE / UNCERTAIN: (1) Q3 option (A) "advance" has a small speck
-- right after the word in the scan (300 dpi crop confirms a stray mark, not a
-- letter); transcribed as "advance". (2) Q61 option (D) ends with "?" in the
-- paper, kept verbatim. (3) Q64 option (A) is printed without a space after
-- "(A)"; spacing normalized, wording unchanged. (4) III-[D] passage prints
-- "miniscule" in one place and "minuscule" in another; both kept as printed.
-- (5) The four blank-filling option boxes sit one column after their passage
-- in the two-column layout; bank assignment was verified semantically AND
-- against the answer table (every key letter + key text matches its bank).
-- ADDED IN THIS FINALIZE (new types per english-question-types-format.md):
--   Q41-56 fill (16, shared option bank, hint ""): each carries
--     metadata.wordBank (the bank's printed option list, display only;
--     Wei 2026-12-12). Q41-56 fill: 41 generally speaking /
--     42 visible / 43 rotate / 44 satisfies / 45 alive / 46 made up of /
--     47 must-see / 48 renowned / 49 recognize / 50 until / 51 international /
--     52 brooding / 53 taking on / 54 alphabet / 55 employed / 56 laid out.
--   Q65 fill (1, 2 blanks, 0.5 + 0.5): 1. experiments / 2. balances.
--   Q66 fill (1, 3 blanks, 1 + 1 + 1 = 3 pts — paper: 3% 每小題一分):
--     1. B (Butter cake) / 2. C (Angel food cake) / 3. A (Chiffon cake);
--     each blank accepts the option letter or the cake name; hints are the
--     neutral "A、B 或 C" (the hint is the input placeholder, so the
--     correct letter must not be the hint).
--   Part II A fill (8 items, 12 blanks): 1 criminal / 2 associate /
--     3 destructive / 4 innocence / 5 clever / 6 advantage / 7 (1) potential
--     (2) compete (0.5 + 0.5) / 8 (1) familiar (2) protection (3) helmets
--     (4) aspects (0.25 x 4). Letter hints moved from stem to blanks[i].hint.
--   Part II B translation (2, points 0, maxPoints 4): 9 reference = completed
--     Johnny passage (Looking / crying / Rushed / within Johnny's reach);
--     item 9 stem keeps the paper's two underscore slots for blank (4) as
--     two ＿＿＿＿ (5 visual blanks, 4 numbered keys); 10 reference =
--     first-listed variant "Studies show that the more often drivers use
--     electronic products in driving, the more likely they are to have a
--     car accident" (alternates: Research shows; frequently; when (they
--     are) driving; they will have a car accident/car accidents). Item 10
--     has no separate English lead-in in the source; its stem is the Chinese
--     prompt + the paper's "(4%) 請依照提示翻譯，否則不給分" instruction.
-- HELD: nothing still held for 0165 — Q66 is now IN this SQL as a fill
--   question (see above). No multi-select questions exist in this paper
--   (count 0); the AB/AC/AD
--   labels in the blank-filling banks are single option labels, not
--   multi-select answers. No image questions exist in this paper (count 0).

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$高一 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 112-1 期末考 英文：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6$r$, $r$exam$r$, $r${"examHubId": "2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6$r$);

-- Exam hub (published, any school, grade 1, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6$r$::uuid, $r$高一 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 1, $r$期末考$r$, 77, NULL, NULL, $r$published$r$, $r$高一 上學期 第三次段考: 77 questions (49 single-choice, 26 fill, 2 translation), 77 auto-scored points.$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "semester": 1, "subject": "英文", "examNumber": "期末考", "chapters": ["課本 L7-L9", "Review 3", "Live 雜誌 12 月 w3+w4", "1 月 w1+w2", "unit9+14"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "translation"], "difficulty": "normal", "timeLimitSeconds": 4620}$r$::jsonb, $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A musical ____ is a device used to produce sounds and create music, ranging from guitars and pianos to drums and trumpets.$r$, $r$["necessity", "instrument", "system", "resource"]$r$::jsonb, $r$["instrument"]$r$::jsonb, $r$正確答案：(B)instrument。$r$, $r${"paperNumber": 1, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$7e1808af1c4cbdf71ef7c5b4af337904e28301e4730dddedbc11c5254d9e725d$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e1808af1c4cbdf71ef7c5b4af337904e28301e4730dddedbc11c5254d9e725d$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Vicky had a smile on her face, making it seem like she was having a great time at the party, but in reality, she was only ____.$r$, $r$["participating", "pretending", "preventing", "processing"]$r$::jsonb, $r$["pretending"]$r$::jsonb, $r$正確答案：(B)pretending。$r$, $r${"paperNumber": 2, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$c222396f199641548bf8a95e804d7f5bb8f1d470a6bdec6a21637fba8d468cd4$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c222396f199641548bf8a95e804d7f5bb8f1d470a6bdec6a21637fba8d468cd4$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$When I finished writing and handed in the last part of my final paper, I felt a great sense of ____, showing that I successfully completed a challenging academic project.$r$, $r$["advance", "exchange", "relief", "structure"]$r$::jsonb, $r$["relief"]$r$::jsonb, $r$正確答案：(C)relief。$r$, $r${"paperNumber": 3, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$723afa4a7b7fb6926c06674482dd0ea70872db02a532c3e4c491451b4e244309$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$723afa4a7b7fb6926c06674482dd0ea70872db02a532c3e4c491451b4e244309$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Being financially ____ is crucial to me because it enables me to manage my own finances and make decisions without relying on others for financial support$r$, $r$["related", "remaining", "native", "independent"]$r$::jsonb, $r$["independent"]$r$::jsonb, $r$正確答案：(D)independent。$r$, $r${"paperNumber": 4, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$917100c07869a099ade9ed406bf68bb40ceb659fc6297b7119974baf3b8feb27$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$917100c07869a099ade9ed406bf68bb40ceb659fc6297b7119974baf3b8feb27$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$If you have any questions about how to apply to our school, please ____ our website for more information.$r$, $r$["refer to", "depend on", "stand out", "miss out"]$r$::jsonb, $r$["refer to"]$r$::jsonb, $r$正確答案：(A)refer to。$r$, $r${"paperNumber": 5, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$936a732d272961e95f307148b022717b6c85c3a2b147479c0b74daa239e54820$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$936a732d272961e95f307148b022717b6c85c3a2b147479c0b74daa239e54820$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$London's landmark Big Ben remained ____ closed for the exterior work from 2017 to 2022, but reopened in November 2022.$r$, $r$["temporarily", "typically", "globally", "mostly"]$r$::jsonb, $r$["temporarily"]$r$::jsonb, $r$正確答案：(A)temporarily。$r$, $r${"paperNumber": 6, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$9f2a73d8d65db482cfd086d9a6ceedb0014c6d818cfdbd2f8d6b14d925bb58ab$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f2a73d8d65db482cfd086d9a6ceedb0014c6d818cfdbd2f8d6b14d925bb58ab$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Successful people always ____ the need to strike a balance between work and personal life, highlighting the importance of maintaining a harmonious lifestyle.$r$, $r$["replace", "escape", "shrink", "emphasize"]$r$::jsonb, $r$["emphasize"]$r$::jsonb, $r$正確答案：(D)emphasize。$r$, $r${"paperNumber": 7, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$214e8e1ddff147f0ccc7344b4ea6ad907bd97fa457d161b456648e7d2b6f38af$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$214e8e1ddff147f0ccc7344b4ea6ad907bd97fa457d161b456648e7d2b6f38af$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Engaging in physical activities, such as exercise, proves to be an effective and healthy method to ____ stress and promote mental well-being.$r$, $r$["relax", "roar", "roast", "release"]$r$::jsonb, $r$["release"]$r$::jsonb, $r$正確答案：(D)release。$r$, $r${"paperNumber": 8, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$8c46997cf90248cc8130d0ffbb09568963d85bb65c834d27aeb0fc936d1bbc3b$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c46997cf90248cc8130d0ffbb09568963d85bb65c834d27aeb0fc936d1bbc3b$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A(n) ____ alarm clock ensures that you wake up on time for important events and appointments.$r$, $r$["reliable", "joint", "available", "various"]$r$::jsonb, $r$["reliable"]$r$::jsonb, $r$正確答案：(A)reliable。$r$, $r${"paperNumber": 9, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$c3f829afdaf358e8822e4b70995ce84f62f6522ff235fa786752e0355ff2d0e5$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c3f829afdaf358e8822e4b70995ce84f62f6522ff235fa786752e0355ff2d0e5$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It has been ____ that the graduation trip for the 11th graders at our school is scheduled for the next month, as mentioned in the school newsletter.$r$, $r$["preferred", "invented", "confirmed", "healed"]$r$::jsonb, $r$["confirmed"]$r$::jsonb, $r$正確答案：(C)confirmed。$r$, $r${"paperNumber": 10, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1"}$r$::jsonb, $r$5e3c83bef541290f3f75ad6c2972e1a107e5c42dd630fe32c13f534a80d54789$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5e3c83bef541290f3f75ad6c2972e1a107e5c42dd630fe32c13f534a80d54789$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Graffiti is a form of visual communication that is written, painted or drawn on a wall or other surfaces, usually without permission but within public view. Graffiti __11__ all shapes and sizes, from simple written words to detailed wall paintings, and has existed since ancient times, with examples __12__ back to more than 40,000-year-old cave drawings. Although the common image of graffiti is a stylistic symbol or phrase spray-painted on a wall by a member of a street gang, some graffiti is not gang-related. Graffiti can be understood as antisocial behavior performed __13__ gain attention or as a form of thrill seeking, but it also can be understood as an expressive art form. Indeed, graffiti is a(n) __14__ subject. The question of whether such work is an innovative art form or a public nuisance has aroused much debate.

Graffiti __11__ all shapes and sizes, from simple written words to detailed wall paintings, and has existed since ancient times, with examples __12__ back to more than 40,000-year-old cave drawings.$r$, $r$["starts off", "comes in", "goes beyond", "depends on"]$r$::jsonb, $r$["comes in"]$r$::jsonb, $r$正確答案：(B)comes in。$r$, $r${"paperNumber": 11, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "11-14"}$r$::jsonb, $r$d15c5985c643144eff6a7f2c41928a5181f2065a9cbcc93318ead34b7444da18$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d15c5985c643144eff6a7f2c41928a5181f2065a9cbcc93318ead34b7444da18$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Graffiti is a form of visual communication that is written, painted or drawn on a wall or other surfaces, usually without permission but within public view. Graffiti __11__ all shapes and sizes, from simple written words to detailed wall paintings, and has existed since ancient times, with examples __12__ back to more than 40,000-year-old cave drawings. Although the common image of graffiti is a stylistic symbol or phrase spray-painted on a wall by a member of a street gang, some graffiti is not gang-related. Graffiti can be understood as antisocial behavior performed __13__ gain attention or as a form of thrill seeking, but it also can be understood as an expressive art form. Indeed, graffiti is a(n) __14__ subject. The question of whether such work is an innovative art form or a public nuisance has aroused much debate.

with examples __12__ back to more than 40,000-year-old cave drawings.$r$, $r$["to date", "dated", "dating", "being dated"]$r$::jsonb, $r$["dating"]$r$::jsonb, $r$正確答案：(C)dating。$r$, $r${"paperNumber": 12, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "11-14"}$r$::jsonb, $r$5db7b5524f12fb8aed403714b7001e13b2ccc7b3404cda0c6b0671e3660e5de3$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5db7b5524f12fb8aed403714b7001e13b2ccc7b3404cda0c6b0671e3660e5de3$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Graffiti is a form of visual communication that is written, painted or drawn on a wall or other surfaces, usually without permission but within public view. Graffiti __11__ all shapes and sizes, from simple written words to detailed wall paintings, and has existed since ancient times, with examples __12__ back to more than 40,000-year-old cave drawings. Although the common image of graffiti is a stylistic symbol or phrase spray-painted on a wall by a member of a street gang, some graffiti is not gang-related. Graffiti can be understood as antisocial behavior performed __13__ gain attention or as a form of thrill seeking, but it also can be understood as an expressive art form. Indeed, graffiti is a(n) __14__ subject. The question of whether such work is an innovative art form or a public nuisance has aroused much debate.

Graffiti can be understood as antisocial behavior performed __13__ gain attention or as a form of thrill seeking, but it also can be understood as an expressive art form.$r$, $r$["rather than", "compared to", "due to", "in order to"]$r$::jsonb, $r$["in order to"]$r$::jsonb, $r$正確答案：(D)in order to。$r$, $r${"paperNumber": 13, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "11-14"}$r$::jsonb, $r$686bf73b534e16fabec30957e2820da664c3adf8a8cfb60aefaf133abff08e91$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$686bf73b534e16fabec30957e2820da664c3adf8a8cfb60aefaf133abff08e91$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-14 題】
Graffiti is a form of visual communication that is written, painted or drawn on a wall or other surfaces, usually without permission but within public view. Graffiti __11__ all shapes and sizes, from simple written words to detailed wall paintings, and has existed since ancient times, with examples __12__ back to more than 40,000-year-old cave drawings. Although the common image of graffiti is a stylistic symbol or phrase spray-painted on a wall by a member of a street gang, some graffiti is not gang-related. Graffiti can be understood as antisocial behavior performed __13__ gain attention or as a form of thrill seeking, but it also can be understood as an expressive art form. Indeed, graffiti is a(n) __14__ subject. The question of whether such work is an innovative art form or a public nuisance has aroused much debate.

Indeed, graffiti is a(n) __14__ subject. The question of whether such work is an innovative art form or a public nuisance has aroused much debate.$r$, $r$["controversial", "humble", "emotional", "valuable"]$r$::jsonb, $r$["controversial"]$r$::jsonb, $r$正確答案：(A)controversial。$r$, $r${"paperNumber": 14, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "11-14"}$r$::jsonb, $r$5f439558069de0a306eaee27815d67f0c387661fd9b1190eb0095e4e482a2946$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f439558069de0a306eaee27815d67f0c387661fd9b1190eb0095e4e482a2946$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-16 題】
In most countries, marking or painting property without permission is considered by property owners and civic authorities as vandalism, which is against the law and punishable. Such visual pollution is __15__ "tagging," which scribbles someone's name on writing or drawing to declare their ownership. A lot of money and hard work are thus spent to __16__ it. For example, the city of Los Angeles has a huge problem with graffiti. Each month, hundreds of thousands of square feet of graffiti are being washed away, and the yearly cost of cleaning it up amounts to millions of dollars.

Such visual pollution is __15__ "tagging," which scribbles someone's name on writing or drawing to declare their ownership.$r$, $r$["by no means", "nothing but", "anything but", "other than"]$r$::jsonb, $r$["nothing but"]$r$::jsonb, $r$正確答案：(B)nothing but。$r$, $r${"paperNumber": 15, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "15-16"}$r$::jsonb, $r$48be635ce9cc6bc3b395233e9928e28b4d5bd252a70e4763504306331326d043$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$48be635ce9cc6bc3b395233e9928e28b4d5bd252a70e4763504306331326d043$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 15-16 題】
In most countries, marking or painting property without permission is considered by property owners and civic authorities as vandalism, which is against the law and punishable. Such visual pollution is __15__ "tagging," which scribbles someone's name on writing or drawing to declare their ownership. A lot of money and hard work are thus spent to __16__ it. For example, the city of Los Angeles has a huge problem with graffiti. Each month, hundreds of thousands of square feet of graffiti are being washed away, and the yearly cost of cleaning it up amounts to millions of dollars.

A lot of money and hard work are thus spent to __16__ it.$r$, $r$["hold on to", "connect with", "get rid of", "add up to"]$r$::jsonb, $r$["get rid of"]$r$::jsonb, $r$正確答案：(C)get rid of。$r$, $r${"paperNumber": 16, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "15-16"}$r$::jsonb, $r$b237e97795ea39bc36c9d14f0ddab47cf2c4252871d0c088a22b93cfd83d869f$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b237e97795ea39bc36c9d14f0ddab47cf2c4252871d0c088a22b93cfd83d869f$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
On the other hand, for those who are fascinated with graffiti, it is obviously art for the following reasons. First, graffiti artists are like other painters, who devote a lot of time and hard work to creation. Their art starts as sketches and outlines, __17__ with vivid pictures and various details later. The only difference is that they paint on walls, not on paper. Second, like other art forms, graffiti is about expressing one's feelings and __18__ creative. Take Banksy for instance. He is a famous graffiti artist __19__ paintings speak out his opinions. Many of his works make a stark contrast of the horror of war with the naivety of children. In one of his art pieces, a young boy places a flower into a soldier's gun. The gun represents violence, __20__ the flower stands for peace. Works like this serve as a call to action, which explains itself when it comes to art.

Their art starts as sketches and outlines, __17__ with vivid pictures and various details later.$r$, $r$["perfect", "to perfect", "perfected", "perfecting"]$r$::jsonb, $r$["perfected"]$r$::jsonb, $r$正確答案：(C)perfected。$r$, $r${"paperNumber": 17, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "17-20"}$r$::jsonb, $r$a9c9291d0eb397637d1b4c0ac4580364cc1f14888d038741e86330d6f83f2d42$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a9c9291d0eb397637d1b4c0ac4580364cc1f14888d038741e86330d6f83f2d42$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
On the other hand, for those who are fascinated with graffiti, it is obviously art for the following reasons. First, graffiti artists are like other painters, who devote a lot of time and hard work to creation. Their art starts as sketches and outlines, __17__ with vivid pictures and various details later. The only difference is that they paint on walls, not on paper. Second, like other art forms, graffiti is about expressing one's feelings and __18__ creative. Take Banksy for instance. He is a famous graffiti artist __19__ paintings speak out his opinions. Many of his works make a stark contrast of the horror of war with the naivety of children. In one of his art pieces, a young boy places a flower into a soldier's gun. The gun represents violence, __20__ the flower stands for peace. Works like this serve as a call to action, which explains itself when it comes to art.

Second, like other art forms, graffiti is about expressing one's feelings and __18__ creative.$r$, $r$["doing", "being", "making", "having"]$r$::jsonb, $r$["being"]$r$::jsonb, $r$正確答案：(B)being。$r$, $r${"paperNumber": 18, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "17-20"}$r$::jsonb, $r$3b9d178c625c782552887b17e7da700cd527fde507987bd58bd2c45c4f1187cc$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3b9d178c625c782552887b17e7da700cd527fde507987bd58bd2c45c4f1187cc$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
On the other hand, for those who are fascinated with graffiti, it is obviously art for the following reasons. First, graffiti artists are like other painters, who devote a lot of time and hard work to creation. Their art starts as sketches and outlines, __17__ with vivid pictures and various details later. The only difference is that they paint on walls, not on paper. Second, like other art forms, graffiti is about expressing one's feelings and __18__ creative. Take Banksy for instance. He is a famous graffiti artist __19__ paintings speak out his opinions. Many of his works make a stark contrast of the horror of war with the naivety of children. In one of his art pieces, a young boy places a flower into a soldier's gun. The gun represents violence, __20__ the flower stands for peace. Works like this serve as a call to action, which explains itself when it comes to art.

He is a famous graffiti artist __19__ paintings speak out his opinions.$r$, $r$["who", "what", ", who", "whose"]$r$::jsonb, $r$["whose"]$r$::jsonb, $r$正確答案：(D)whose。$r$, $r${"paperNumber": 19, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "17-20"}$r$::jsonb, $r$b77dd92637844b3446dc0d1b92d959df4df49227b7c339aeab5f183b606fcfaf$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b77dd92637844b3446dc0d1b92d959df4df49227b7c339aeab5f183b606fcfaf$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
On the other hand, for those who are fascinated with graffiti, it is obviously art for the following reasons. First, graffiti artists are like other painters, who devote a lot of time and hard work to creation. Their art starts as sketches and outlines, __17__ with vivid pictures and various details later. The only difference is that they paint on walls, not on paper. Second, like other art forms, graffiti is about expressing one's feelings and __18__ creative. Take Banksy for instance. He is a famous graffiti artist __19__ paintings speak out his opinions. Many of his works make a stark contrast of the horror of war with the naivety of children. In one of his art pieces, a young boy places a flower into a soldier's gun. The gun represents violence, __20__ the flower stands for peace. Works like this serve as a call to action, which explains itself when it comes to art.

The gun represents violence, __20__ the flower stands for peace.$r$, $r$["and", "whereas", "so", "otherwise"]$r$::jsonb, $r$["whereas"]$r$::jsonb, $r$正確答案：(B)whereas。$r$, $r${"paperNumber": 20, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "17-20"}$r$::jsonb, $r$a5514216532a7937b4e443f938b2fa5a4d7555d2d18679849f64cf31cebdc6dd$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a5514216532a7937b4e443f938b2fa5a4d7555d2d18679849f64cf31cebdc6dd$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item.$r$, $r$["symbolize", "capture", "memorize", "decorate"]$r$::jsonb, $r$["decorate"]$r$::jsonb, $r$正確答案：(D)decorate。$r$, $r${"paperNumber": 21, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$da5534e01f394cfd3d31dfa2df357ebc930d6c5cd8070da65726c8b6bd76b141$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$da5534e01f394cfd3d31dfa2df357ebc930d6c5cd8070da65726c8b6bd76b141$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition.$r$, $r$["global", "annual", "grateful", "ancient"]$r$::jsonb, $r$["annual"]$r$::jsonb, $r$正確答案：(B)annual。$r$, $r${"paperNumber": 22, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$5c6d68ecc5bd5ae3fe1519c2b5d35f6903ec17cc6b35e87f0ac17f7ad1c8fcd5$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5c6d68ecc5bd5ae3fe1519c2b5d35f6903ec17cc6b35e87f0ac17f7ad1c8fcd5$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged.$r$, $r$["coach", "proof", "goods", "match"]$r$::jsonb, $r$["match"]$r$::jsonb, $r$正確答案：(D)match。$r$, $r${"paperNumber": 23, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$33be1775a936fe86639a18a3d109f5d697b128a49c12c82849ffdd81d7cedd2c$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$33be1775a936fe86639a18a3d109f5d697b128a49c12c82849ffdd81d7cedd2c$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

Nancy knew Mike's feelings well, so she decided __24__.$r$, $r$["what to do", "what did she do", "how she could do", "how to do"]$r$::jsonb, $r$["what to do"]$r$::jsonb, $r$正確答案：(A)what to do。$r$, $r${"paperNumber": 24, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$89fe78816bd49a00b52b55feaf05ab0d5f1d09dce8713efdb713fc0a710f1fd3$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$89fe78816bd49a00b52b55feaf05ab0d5f1d09dce8713efdb713fc0a710f1fd3$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

She secretly bought some sports gear and __25__ them delivered anonymously to those needy children.$r$, $r$["made", "allowed", "had", "caused"]$r$::jsonb, $r$["had"]$r$::jsonb, $r$正確答案：(C)had。$r$, $r${"paperNumber": 25, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$a20d21623115978841841be4c683e5f5df3fc2516e08bc816b86883dc2a16e5b$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a20d21623115978841841be4c683e5f5df3fc2516e08bc816b86883dc2a16e5b$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

Nancy shared the secret __26__ Mike on a note in a white envelope.$r$, $r$["with", "for", "to", "as"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(A)with。$r$, $r${"paperNumber": 26, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$5cf756fe62154835a1b370f7d980769676628f65217691e0fb60b02ea2b7026b$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5cf756fe62154835a1b370f7d980769676628f65217691e0fb60b02ea2b7026b$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

When Mike opened it on Christmas morning, his smile __27__ the whole family.$r$, $r$["turned to", "let out", "lit up", "hung out"]$r$::jsonb, $r$["lit up"]$r$::jsonb, $r$正確答案：(C)lit up。$r$, $r${"paperNumber": 27, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$9a36e5265aaf465533692c221c4d99f56828df7cee0814e7a95d6b18b9340295$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9a36e5265aaf465533692c221c4d99f56828df7cee0814e7a95d6b18b9340295$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

The Gavins all looked forward to __28__ the white envelope to share what good they did for others.$r$, $r$["open", "opened", "be opened", "opening"]$r$::jsonb, $r$["opening"]$r$::jsonb, $r$正確答案：(D)opening。$r$, $r${"paperNumber": 28, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$2ef970132ba6ac5c0293248897cdda018b3f7d56f34f5756947d686e685badea$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ef970132ba6ac5c0293248897cdda018b3f7d56f34f5756947d686e685badea$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

Unfortunately, Mike __29__ from cancer a few years later.$r$, $r$["died away", "passed away", "passed out", "died out"]$r$::jsonb, $r$["passed away"]$r$::jsonb, $r$正確答案：(B)passed away。$r$, $r${"paperNumber": 29, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$9e5a00f49caea1a5ae5226ba4d70f7ef9df83a537906b79cc8ef8c8b2fdf0f2e$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9e5a00f49caea1a5ae5226ba4d70f7ef9df83a537906b79cc8ef8c8b2fdf0f2e$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Every Christmas Eve, Nancy Gavin always places a plain white envelope in the Christmas tree of her family. Actually, not only Nancy but her children __21__ their Christmas tree with this unusual item. Because of her special gift for her husband, Mike, the Gavins even makes this a(n) __22__ tradition. Mike, originally, disliked Christmas because the commercial activities overshadowed the true meaning of Christmas. One year, a few weeks before Christmas, Nancy and Mike went to their son's wrestling __23__ against the visiting team from a poor area in which the uniforms of the kids looked ragged. Mike took pity on those kids who had no equipment. Nancy knew Mike's feelings well, so she decided __24__. She secretly bought some sports gear and __25__ them delivered anonymously to those needy children. Nancy shared the secret __26__ Mike on a note in a white envelope. When Mike opened it on Christmas morning, his smile __27__ the whole family. Hence, this event became the family's favorite part of Christmas. The Gavins all looked forward to __28__ the white envelope to share what good they did for others. Unfortunately, Mike __29__ from cancer a few years later. However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.

However, Nancy and her three children have kept up this tradition and believe every year when Christmas __30__, their grandchildren will also put white envelopes in the Christmas tree.$r$, $r$["comes about", "comes to", "comes around", "comes across"]$r$::jsonb, $r$["comes around"]$r$::jsonb, $r$正確答案：(C)comes around。$r$, $r${"paperNumber": 30, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "21-30"}$r$::jsonb, $r$3645ff5bcfbf9dcbd4c91956eed6d436dfe5d4a7675fe54b09eeafc26cefa1ea$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3645ff5bcfbf9dcbd4c91956eed6d436dfe5d4a7675fe54b09eeafc26cefa1ea$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money.$r$, $r$["being surprised", "to surprise", "to be surprised", "surprised"]$r$::jsonb, $r$["to be surprised"]$r$::jsonb, $r$正確答案：(C)to be surprised。$r$, $r${"paperNumber": 31, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$edd86b0861b67f51c2037bab8f867f89152cf594f82859c49f92f18db44eedbd$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$edd86b0861b67f51c2037bab8f867f89152cf594f82859c49f92f18db44eedbd$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know.$r$, $r$["drop to", "fall into", "set up", "step on"]$r$::jsonb, $r$["fall into"]$r$::jsonb, $r$正確答案：(B)fall into。$r$, $r${"paperNumber": 32, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$8d72ec01fdfa3cefbd9a0f408f43a27ec77f7e0ab53c54a4e470a248f8c49b98$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8d72ec01fdfa3cefbd9a0f408f43a27ec77f7e0ab53c54a4e470a248f8c49b98$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

here are some common __33__ used by convenience stores we need to know.$r$, $r$["similarities", "substances", "sponsors", "strategies"]$r$::jsonb, $r$["strategies"]$r$::jsonb, $r$正確答案：(D)strategies。$r$, $r${"paperNumber": 33, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$20601dd9e5def002f7a8aeb9cbffb90643c05aaf754eca766d1de423bd13e369$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$20601dd9e5def002f7a8aeb9cbffb90643c05aaf754eca766d1de423bd13e369$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

First, shop owners usually place their most popular items __34__ the level where we can easily see them.$r$, $r$["at", "with", "for", "in"]$r$::jsonb, $r$["at"]$r$::jsonb, $r$正確答案：(A)at。$r$, $r${"paperNumber": 34, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$edab2d71c8851b532f879def4f1d98225e886359697d76f54e05c68e2f216208$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$edab2d71c8851b532f879def4f1d98225e886359697d76f54e05c68e2f216208$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased.$r$, $r$["they could be", "they are", "it will be", "it is"]$r$::jsonb, $r$["it is"]$r$::jsonb, $r$正確答案：(D)it is。$r$, $r${"paperNumber": 35, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$0255d7080714f9c9aabb82cced7705b81075b9f49a3bb2974dac09f63718a88a$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0255d7080714f9c9aabb82cced7705b81075b9f49a3bb2974dac09f63718a88a$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

Another way to sell more goods is __36__ impulse purchases.$r$, $r$["with promoting", "by promoting", "from promoting", "to promoting"]$r$::jsonb, $r$["by promoting"]$r$::jsonb, $r$正確答案：(B)by promoting。$r$, $r${"paperNumber": 36, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$5a21bd8a6783c59b4870b641235fa719ba992fe900b6bb3895d22ef0499848ab$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5a21bd8a6783c59b4870b641235fa719ba992fe900b6bb3895d22ef0499848ab$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them.$r$, $r$["displayed", "profited", "detected", "predicted"]$r$::jsonb, $r$["displayed"]$r$::jsonb, $r$正確答案：(A)displayed。$r$, $r${"paperNumber": 37, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$7ee8fad58e4c2cb55d47ec39e336a4881af95023ae7e56803a283a91be90239d$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7ee8fad58e4c2cb55d47ec39e336a4881af95023ae7e56803a283a91be90239d$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

As a result, shoppers __38__ to check out often grab these items without thinking twice.$r$, $r$["keeping up", "carrying out", "aiming at", "lining up"]$r$::jsonb, $r$["lining up"]$r$::jsonb, $r$正確答案：(D)lining up。$r$, $r${"paperNumber": 38, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$470c37c2f34c84c1acc535c16370ce05fdd67a5103ed4562b1c41948b7677e9a$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$470c37c2f34c84c1acc535c16370ce05fdd67a5103ed4562b1c41948b7677e9a$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases.$r$, $r$["how", "why", "when", "where"]$r$::jsonb, $r$["why"]$r$::jsonb, $r$正確答案：(B)why。$r$, $r${"paperNumber": 39, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$d1828a157207d93a509fbce9c896a951c72d2d80840cc04cf7033d8bb73c57ed$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d1828a157207d93a509fbce9c896a951c72d2d80840cc04cf7033d8bb73c57ed$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Some of us may have experienced a sudden urge to shop in a convenience store. There is no need __31__ because convenience stores employ particular methods so that many customers end up spending more money. In order not to __32__ the same traps, here are some common __33__ used by convenience stores we need to know. First, shop owners usually place their most popular items __34__ the level where we can easily see them. The reason is that if __35__ easier for customers to see the products, there is a better chance for them to be purchased. For instance, toys are usually placed on lower shelves where they can be easily seen by children. Another way to sell more goods is __36__ impulse purchases. For example, some cheap items like candy bars are __37__ near cash registers with special offers, like "buy one, get one free," on them. As a result, shoppers __38__ to check out often grab these items without thinking twice. A third approach is to prolong shoppers' stay in the store. That's __39__ there are open dining areas in convenience stores, because shop owners know as long as customers spend more time in the store, they are expected to make extra purchases. Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.

Next time we had better be aware __40__ the tricks shop owners use. Otherwise, we might spend more than we expect.$r$, $r$["to", "that", "of", "X"]$r$::jsonb, $r$["of"]$r$::jsonb, $r$正確答案：(C)of。$r$, $r${"paperNumber": 40, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "31-40"}$r$::jsonb, $r$a91ec8b405cf9e868ea58140ad35a0e0afa5becd08a7d65fe3728b399b7326fa$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a91ec8b405cf9e868ea58140ad35a0e0afa5becd08a7d65fe3728b399b7326fa$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-43 題】
Though both belong to a group called pinnipeds and have got the face of an adorable puppy dog, seals and sea lions are quite different from each other. __41__, sea lions are larger than seals, but looking at the size isn't a reliable way to spot the difference. The easiest way, in fact, is to notice the ears. Although sea lions have clearly __42__ ear flaps, seals only have two holes on the sides of their head. In addition, both of them have different ways to swim and hunt. A sea lion uses its strong front flippers to move and the back ones to steer in water; however, it is with the strong back flippers that a seal pushes itself forward. When on land, sea lions can walk with the back flippers that can __(43)__ forward, but seals can only wiggle without this edge.

＿＿＿＿, sea lions are larger than seals, but looking at the size isn't a reliable way to spot the difference.$r$, $r$[]$r$::jsonb, $r$["generally speaking"]$r$::jsonb, $r$正確答案：generally speaking。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["generally speaking"]}], "wordBank": ["(A) in contrast", "(B) similar", "(C) attempt", "(D) visible", "(E) generally speaking", "(AB) rotate"]}$r$::jsonb, $r$4e880cd0a17e359bb58bf87da4b4ab71b39f2e96abde02d85bc8b2a61afbada5$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e880cd0a17e359bb58bf87da4b4ab71b39f2e96abde02d85bc8b2a61afbada5$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-43 題】
Though both belong to a group called pinnipeds and have got the face of an adorable puppy dog, seals and sea lions are quite different from each other. __41__, sea lions are larger than seals, but looking at the size isn't a reliable way to spot the difference. The easiest way, in fact, is to notice the ears. Although sea lions have clearly __42__ ear flaps, seals only have two holes on the sides of their head. In addition, both of them have different ways to swim and hunt. A sea lion uses its strong front flippers to move and the back ones to steer in water; however, it is with the strong back flippers that a seal pushes itself forward. When on land, sea lions can walk with the back flippers that can __(43)__ forward, but seals can only wiggle without this edge.

Although sea lions have clearly ＿＿＿＿ ear flaps, seals only have two holes on the sides of their head.$r$, $r$[]$r$::jsonb, $r$["visible"]$r$::jsonb, $r$正確答案：visible。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["visible"]}], "wordBank": ["(A) in contrast", "(B) similar", "(C) attempt", "(D) visible", "(E) generally speaking", "(AB) rotate"]}$r$::jsonb, $r$0946368d9d62fba47596125f8191fcd355d53c27d1695e8fbe482b79dfbf6192$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0946368d9d62fba47596125f8191fcd355d53c27d1695e8fbe482b79dfbf6192$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-43 題】
Though both belong to a group called pinnipeds and have got the face of an adorable puppy dog, seals and sea lions are quite different from each other. __41__, sea lions are larger than seals, but looking at the size isn't a reliable way to spot the difference. The easiest way, in fact, is to notice the ears. Although sea lions have clearly __42__ ear flaps, seals only have two holes on the sides of their head. In addition, both of them have different ways to swim and hunt. A sea lion uses its strong front flippers to move and the back ones to steer in water; however, it is with the strong back flippers that a seal pushes itself forward. When on land, sea lions can walk with the back flippers that can __(43)__ forward, but seals can only wiggle without this edge.

When on land, sea lions can walk with the back flippers that can ＿＿＿＿ forward, but seals can only wiggle without this edge.$r$, $r$[]$r$::jsonb, $r$["rotate"]$r$::jsonb, $r$正確答案：rotate。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["rotate"]}], "wordBank": ["(A) in contrast", "(B) similar", "(C) attempt", "(D) visible", "(E) generally speaking", "(AB) rotate"]}$r$::jsonb, $r$bf79d6b664d42aab6f0103904812af12f64b40d857bf45c01dde056bb81bf5d1$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bf79d6b664d42aab6f0103904812af12f64b40d857bf45c01dde056bb81bf5d1$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Singapore, which is one of the smallest countries in Asia, combines the modern with the traditional. It __44__ its travelers with rich culture, beautiful architecture as well as delicious food. The best time to visit this city-state is January, when there are fewer tourists, ticket and hotel prices are much cheaper, and the temperature can still reach 30 degrees.

With different communities from across the world, Singapore offers many different cultural events to enjoy. In January, Little India comes __45__ for Pongal, a Hindu festival; however, Chinatown excites people with Lunar New Year celebrations. In addition to the diverse culture, Singapore's architecture is a huge part of its character. Marina Bay Sands is a spectacular structure that is __46__ three towers joined at the top by an observation deck. Visitors can take in great views across the city there. Another __47__ is the Gardens by the Bay, where people can walk on lifted platforms next to the famous Supertrees. As for food, visiting the hawker stands at Maxwell Food Center will amaze foreign travelers with unique Singaporean creations such as chili crab and bak kut teh.

__48__ for its cultural variety, unique buildings, and distinctive cuisines, this tiny country is sure to create a wonderful memory for anyone who pays a visit.

It ＿＿＿＿ its travelers with rich culture, beautiful architecture as well as delicious food.$r$, $r$[]$r$::jsonb, $r$["satisfies"]$r$::jsonb, $r$正確答案：satisfies。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["satisfies"]}], "wordBank": ["(A) renowned", "(B) must-see", "(C) one-of-a-kind", "(D) satisfies", "(E) skilled", "(AB) made up of", "(AC) replaces", "(AD) alive"]}$r$::jsonb, $r$f96354bc6a17411acbb6feb81ca317b71bf6c1bb4a52a5163463d7f939147526$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f96354bc6a17411acbb6feb81ca317b71bf6c1bb4a52a5163463d7f939147526$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Singapore, which is one of the smallest countries in Asia, combines the modern with the traditional. It __44__ its travelers with rich culture, beautiful architecture as well as delicious food. The best time to visit this city-state is January, when there are fewer tourists, ticket and hotel prices are much cheaper, and the temperature can still reach 30 degrees.

With different communities from across the world, Singapore offers many different cultural events to enjoy. In January, Little India comes __45__ for Pongal, a Hindu festival; however, Chinatown excites people with Lunar New Year celebrations. In addition to the diverse culture, Singapore's architecture is a huge part of its character. Marina Bay Sands is a spectacular structure that is __46__ three towers joined at the top by an observation deck. Visitors can take in great views across the city there. Another __47__ is the Gardens by the Bay, where people can walk on lifted platforms next to the famous Supertrees. As for food, visiting the hawker stands at Maxwell Food Center will amaze foreign travelers with unique Singaporean creations such as chili crab and bak kut teh.

__48__ for its cultural variety, unique buildings, and distinctive cuisines, this tiny country is sure to create a wonderful memory for anyone who pays a visit.

In January, Little India comes ＿＿＿＿ for Pongal, a Hindu festival; however, Chinatown excites people with Lunar New Year celebrations.$r$, $r$[]$r$::jsonb, $r$["alive"]$r$::jsonb, $r$正確答案：alive。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["alive"]}], "wordBank": ["(A) renowned", "(B) must-see", "(C) one-of-a-kind", "(D) satisfies", "(E) skilled", "(AB) made up of", "(AC) replaces", "(AD) alive"]}$r$::jsonb, $r$81c33693e37937c58531a8e1867a0c6453efd8f57adf9a322962ba2a7ec2b465$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$81c33693e37937c58531a8e1867a0c6453efd8f57adf9a322962ba2a7ec2b465$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Singapore, which is one of the smallest countries in Asia, combines the modern with the traditional. It __44__ its travelers with rich culture, beautiful architecture as well as delicious food. The best time to visit this city-state is January, when there are fewer tourists, ticket and hotel prices are much cheaper, and the temperature can still reach 30 degrees.

With different communities from across the world, Singapore offers many different cultural events to enjoy. In January, Little India comes __45__ for Pongal, a Hindu festival; however, Chinatown excites people with Lunar New Year celebrations. In addition to the diverse culture, Singapore's architecture is a huge part of its character. Marina Bay Sands is a spectacular structure that is __46__ three towers joined at the top by an observation deck. Visitors can take in great views across the city there. Another __47__ is the Gardens by the Bay, where people can walk on lifted platforms next to the famous Supertrees. As for food, visiting the hawker stands at Maxwell Food Center will amaze foreign travelers with unique Singaporean creations such as chili crab and bak kut teh.

__48__ for its cultural variety, unique buildings, and distinctive cuisines, this tiny country is sure to create a wonderful memory for anyone who pays a visit.

Marina Bay Sands is a spectacular structure that is ＿＿＿＿ three towers joined at the top by an observation deck.$r$, $r$[]$r$::jsonb, $r$["made up of"]$r$::jsonb, $r$正確答案：made up of。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["made up of"]}], "wordBank": ["(A) renowned", "(B) must-see", "(C) one-of-a-kind", "(D) satisfies", "(E) skilled", "(AB) made up of", "(AC) replaces", "(AD) alive"]}$r$::jsonb, $r$1e8e55166dcf6ecfeec089956b594c71dd74589316e41f3292245910573a1534$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1e8e55166dcf6ecfeec089956b594c71dd74589316e41f3292245910573a1534$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Singapore, which is one of the smallest countries in Asia, combines the modern with the traditional. It __44__ its travelers with rich culture, beautiful architecture as well as delicious food. The best time to visit this city-state is January, when there are fewer tourists, ticket and hotel prices are much cheaper, and the temperature can still reach 30 degrees.

With different communities from across the world, Singapore offers many different cultural events to enjoy. In January, Little India comes __45__ for Pongal, a Hindu festival; however, Chinatown excites people with Lunar New Year celebrations. In addition to the diverse culture, Singapore's architecture is a huge part of its character. Marina Bay Sands is a spectacular structure that is __46__ three towers joined at the top by an observation deck. Visitors can take in great views across the city there. Another __47__ is the Gardens by the Bay, where people can walk on lifted platforms next to the famous Supertrees. As for food, visiting the hawker stands at Maxwell Food Center will amaze foreign travelers with unique Singaporean creations such as chili crab and bak kut teh.

__48__ for its cultural variety, unique buildings, and distinctive cuisines, this tiny country is sure to create a wonderful memory for anyone who pays a visit.

Another ＿＿＿＿ is the Gardens by the Bay, where people can walk on lifted platforms next to the famous Supertrees.$r$, $r$[]$r$::jsonb, $r$["must-see"]$r$::jsonb, $r$正確答案：must-see。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["must-see"]}], "wordBank": ["(A) renowned", "(B) must-see", "(C) one-of-a-kind", "(D) satisfies", "(E) skilled", "(AB) made up of", "(AC) replaces", "(AD) alive"]}$r$::jsonb, $r$c13fabd7b94622cb2ef0aaa0efd0537e0af1a4826700172ed70d802e0ac30aa7$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c13fabd7b94622cb2ef0aaa0efd0537e0af1a4826700172ed70d802e0ac30aa7$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 44-48 題】
Singapore, which is one of the smallest countries in Asia, combines the modern with the traditional. It __44__ its travelers with rich culture, beautiful architecture as well as delicious food. The best time to visit this city-state is January, when there are fewer tourists, ticket and hotel prices are much cheaper, and the temperature can still reach 30 degrees.

With different communities from across the world, Singapore offers many different cultural events to enjoy. In January, Little India comes __45__ for Pongal, a Hindu festival; however, Chinatown excites people with Lunar New Year celebrations. In addition to the diverse culture, Singapore's architecture is a huge part of its character. Marina Bay Sands is a spectacular structure that is __46__ three towers joined at the top by an observation deck. Visitors can take in great views across the city there. Another __47__ is the Gardens by the Bay, where people can walk on lifted platforms next to the famous Supertrees. As for food, visiting the hawker stands at Maxwell Food Center will amaze foreign travelers with unique Singaporean creations such as chili crab and bak kut teh.

__48__ for its cultural variety, unique buildings, and distinctive cuisines, this tiny country is sure to create a wonderful memory for anyone who pays a visit.

＿＿＿＿ for its cultural variety, unique buildings, and distinctive cuisines, this tiny country is sure to create a wonderful memory for anyone who pays a visit.$r$, $r$[]$r$::jsonb, $r$["renowned"]$r$::jsonb, $r$正確答案：renowned。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["renowned"]}], "wordBank": ["(A) renowned", "(B) must-see", "(C) one-of-a-kind", "(D) satisfies", "(E) skilled", "(AB) made up of", "(AC) replaces", "(AD) alive"]}$r$::jsonb, $r$8f33cf25b8f2caef73e04e82ebae7aa48926009f769151f40af9ee0fbeb72d95$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8f33cf25b8f2caef73e04e82ebae7aa48926009f769151f40af9ee0fbeb72d95$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
The 37-year-old British actor, Robert Pattinson, has impressed audiences of both mainstream blockbusters and smaller independent productions. Though fans of big Hollywood films would __49__ Robert Pattinson as the charming vampire Edward Cullen from the Twilight movies, they nearly missed out on his acting talent. Pattinson started out as a model and was working with big British clothing brands from the age of 12. He didn't dabble in acting __50__ he joined a theater group at 13 and had his excellent performance spotted by a scout before long.

He got his first major film role, playing Cedric Diggory in Harry Potter and the Goblet of Fire. But what made him a(n) __51__ fame was his casting in The Twilight Saga. His __52__ performances and good looks won him millions of fans worldwide. However, Pattinson wanted to take his career in a different direction by __53__ challenging roles in independent movies. He's recently been involved in filming Mickey 17. Whether or not it will be a blockbuster, Pattinson's achievements have proved that he's more than just a pretty face.

Though fans of big Hollywood films would ＿＿＿＿ Robert Pattinson as the charming vampire Edward Cullen from the Twilight movies, they nearly missed out on his acting talent.$r$, $r$[]$r$::jsonb, $r$["recognize"]$r$::jsonb, $r$正確答案：recognize。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["recognize"]}], "wordBank": ["(A) available", "(B) taking on", "(C) rolling out", "(D) brooding", "(E) since", "(AB) recognize", "(AC) until", "(AD) international"]}$r$::jsonb, $r$45ebfa69fd6ef09c92d7631ee985df7523dc277caf1ce2b41d604ff8b32aae81$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$45ebfa69fd6ef09c92d7631ee985df7523dc277caf1ce2b41d604ff8b32aae81$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
The 37-year-old British actor, Robert Pattinson, has impressed audiences of both mainstream blockbusters and smaller independent productions. Though fans of big Hollywood films would __49__ Robert Pattinson as the charming vampire Edward Cullen from the Twilight movies, they nearly missed out on his acting talent. Pattinson started out as a model and was working with big British clothing brands from the age of 12. He didn't dabble in acting __50__ he joined a theater group at 13 and had his excellent performance spotted by a scout before long.

He got his first major film role, playing Cedric Diggory in Harry Potter and the Goblet of Fire. But what made him a(n) __51__ fame was his casting in The Twilight Saga. His __52__ performances and good looks won him millions of fans worldwide. However, Pattinson wanted to take his career in a different direction by __53__ challenging roles in independent movies. He's recently been involved in filming Mickey 17. Whether or not it will be a blockbuster, Pattinson's achievements have proved that he's more than just a pretty face.

He didn't dabble in acting ＿＿＿＿ he joined a theater group at 13 and had his excellent performance spotted by a scout before long.$r$, $r$[]$r$::jsonb, $r$["until"]$r$::jsonb, $r$正確答案：until。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["until"]}], "wordBank": ["(A) available", "(B) taking on", "(C) rolling out", "(D) brooding", "(E) since", "(AB) recognize", "(AC) until", "(AD) international"]}$r$::jsonb, $r$2bed9e3955c993f7098babadf2d5a8bdf9f463f235167607e57a813187b3ddb6$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2bed9e3955c993f7098babadf2d5a8bdf9f463f235167607e57a813187b3ddb6$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
The 37-year-old British actor, Robert Pattinson, has impressed audiences of both mainstream blockbusters and smaller independent productions. Though fans of big Hollywood films would __49__ Robert Pattinson as the charming vampire Edward Cullen from the Twilight movies, they nearly missed out on his acting talent. Pattinson started out as a model and was working with big British clothing brands from the age of 12. He didn't dabble in acting __50__ he joined a theater group at 13 and had his excellent performance spotted by a scout before long.

He got his first major film role, playing Cedric Diggory in Harry Potter and the Goblet of Fire. But what made him a(n) __51__ fame was his casting in The Twilight Saga. His __52__ performances and good looks won him millions of fans worldwide. However, Pattinson wanted to take his career in a different direction by __53__ challenging roles in independent movies. He's recently been involved in filming Mickey 17. Whether or not it will be a blockbuster, Pattinson's achievements have proved that he's more than just a pretty face.

But what made him a(n) ＿＿＿＿ fame was his casting in The Twilight Saga.$r$, $r$[]$r$::jsonb, $r$["international"]$r$::jsonb, $r$正確答案：international。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["international"]}], "wordBank": ["(A) available", "(B) taking on", "(C) rolling out", "(D) brooding", "(E) since", "(AB) recognize", "(AC) until", "(AD) international"]}$r$::jsonb, $r$d653a3772af903a651165ce1191dc4e0a5043e120a369867a28d06443dd75e93$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d653a3772af903a651165ce1191dc4e0a5043e120a369867a28d06443dd75e93$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
The 37-year-old British actor, Robert Pattinson, has impressed audiences of both mainstream blockbusters and smaller independent productions. Though fans of big Hollywood films would __49__ Robert Pattinson as the charming vampire Edward Cullen from the Twilight movies, they nearly missed out on his acting talent. Pattinson started out as a model and was working with big British clothing brands from the age of 12. He didn't dabble in acting __50__ he joined a theater group at 13 and had his excellent performance spotted by a scout before long.

He got his first major film role, playing Cedric Diggory in Harry Potter and the Goblet of Fire. But what made him a(n) __51__ fame was his casting in The Twilight Saga. His __52__ performances and good looks won him millions of fans worldwide. However, Pattinson wanted to take his career in a different direction by __53__ challenging roles in independent movies. He's recently been involved in filming Mickey 17. Whether or not it will be a blockbuster, Pattinson's achievements have proved that he's more than just a pretty face.

His ＿＿＿＿ performances and good looks won him millions of fans worldwide.$r$, $r$[]$r$::jsonb, $r$["brooding"]$r$::jsonb, $r$正確答案：brooding。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["brooding"]}], "wordBank": ["(A) available", "(B) taking on", "(C) rolling out", "(D) brooding", "(E) since", "(AB) recognize", "(AC) until", "(AD) international"]}$r$::jsonb, $r$9167f7bd5d06b14ee27aca6e15e42f7aac67276b7b0a88ba2ea50288194c8af4$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9167f7bd5d06b14ee27aca6e15e42f7aac67276b7b0a88ba2ea50288194c8af4$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-53 題】
The 37-year-old British actor, Robert Pattinson, has impressed audiences of both mainstream blockbusters and smaller independent productions. Though fans of big Hollywood films would __49__ Robert Pattinson as the charming vampire Edward Cullen from the Twilight movies, they nearly missed out on his acting talent. Pattinson started out as a model and was working with big British clothing brands from the age of 12. He didn't dabble in acting __50__ he joined a theater group at 13 and had his excellent performance spotted by a scout before long.

He got his first major film role, playing Cedric Diggory in Harry Potter and the Goblet of Fire. But what made him a(n) __51__ fame was his casting in The Twilight Saga. His __52__ performances and good looks won him millions of fans worldwide. However, Pattinson wanted to take his career in a different direction by __53__ challenging roles in independent movies. He's recently been involved in filming Mickey 17. Whether or not it will be a blockbuster, Pattinson's achievements have proved that he's more than just a pretty face.

However, Pattinson wanted to take his career in a different direction by ＿＿＿＿ challenging roles in independent movies.$r$, $r$[]$r$::jsonb, $r$["taking on"]$r$::jsonb, $r$正確答案：taking on。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["taking on"]}], "wordBank": ["(A) available", "(B) taking on", "(C) rolling out", "(D) brooding", "(E) since", "(AB) recognize", "(AC) until", "(AD) international"]}$r$::jsonb, $r$53d2a4e9546bf0552c8588923b1e37ea40c507dcc74abb14c86c16f0478e7aad$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$53d2a4e9546bf0552c8588923b1e37ea40c507dcc74abb14c86c16f0478e7aad$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-56 題】
Why do we have both uppercase and lowercase letters? Like most European languages, English is based on the Latin __54__. Originally, Latin was written in big, uppercase letters—known as majuscule—when inscribed in stone but in smaller, rounded letters—known as miniscule—when written on papyrus. In the 18th and 19th centuries, writers began to use both styles for the first time with majuscule letters __55__ for important words and minuscule letters used for everything else. For a long time, there were no strict rules as to how to use capital letters. It was in the late 19th century that experts began to write guides about capital letters. Nowadays we generally still follow the rules those guides __56__.

Like most European languages, English is based on the Latin ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["alphabet"]$r$::jsonb, $r$正確答案：alphabet。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["alphabet"]}], "wordBank": ["(A) employed", "(B) remained", "(C) debt", "(D) laid out", "(E) alphabet", "(AB) got over"]}$r$::jsonb, $r$3ac8d2caaf52d426acd453658d8ee953b8a972cf8efa4912ffb13c311acd97bf$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3ac8d2caaf52d426acd453658d8ee953b8a972cf8efa4912ffb13c311acd97bf$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-56 題】
Why do we have both uppercase and lowercase letters? Like most European languages, English is based on the Latin __54__. Originally, Latin was written in big, uppercase letters—known as majuscule—when inscribed in stone but in smaller, rounded letters—known as miniscule—when written on papyrus. In the 18th and 19th centuries, writers began to use both styles for the first time with majuscule letters __55__ for important words and minuscule letters used for everything else. For a long time, there were no strict rules as to how to use capital letters. It was in the late 19th century that experts began to write guides about capital letters. Nowadays we generally still follow the rules those guides __56__.

In the 18th and 19th centuries, writers began to use both styles for the first time with majuscule letters ＿＿＿＿ for important words and minuscule letters used for everything else.$r$, $r$[]$r$::jsonb, $r$["employed"]$r$::jsonb, $r$正確答案：employed。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["employed"]}], "wordBank": ["(A) employed", "(B) remained", "(C) debt", "(D) laid out", "(E) alphabet", "(AB) got over"]}$r$::jsonb, $r$6b628645680febcfddaa4052123de24631d4886e9eae36b1de6026872ca20a5e$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6b628645680febcfddaa4052123de24631d4886e9eae36b1de6026872ca20a5e$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 54-56 題】
Why do we have both uppercase and lowercase letters? Like most European languages, English is based on the Latin __54__. Originally, Latin was written in big, uppercase letters—known as majuscule—when inscribed in stone but in smaller, rounded letters—known as miniscule—when written on papyrus. In the 18th and 19th centuries, writers began to use both styles for the first time with majuscule letters __55__ for important words and minuscule letters used for everything else. For a long time, there were no strict rules as to how to use capital letters. It was in the late 19th century that experts began to write guides about capital letters. Nowadays we generally still follow the rules those guides __56__.

Nowadays we generally still follow the rules those guides ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["laid out"]$r$::jsonb, $r$正確答案：laid out。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 1, "answers": ["laid out"]}], "wordBank": ["(A) employed", "(B) remained", "(C) debt", "(D) laid out", "(E) alphabet", "(AB) got over"]}$r$::jsonb, $r$ee16075d3429319261ca1d9313b97fb0f2b4fc32110feefe2f8dad59a99b5976$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ee16075d3429319261ca1d9313b97fb0f2b4fc32110feefe2f8dad59a99b5976$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
In Colombia, a crucial coffee-producing country in South America, a group of farmers is striving to protect an animal that they once hunted—the Andean bear. With white lines crossing its face, the Andean bear is also termed "spectacled bear." __(57)__

They feed mostly on plants, relying on trees in the Andes Mountains for food and shelter. __(58)__ Seeing the coffee farms as a convenient source of food, the bears began eating many of the farmers' crops and cattle. __(59)__

Thanks to a program called Conservamos la Vida, Spanish for "conserving for life," people are taught about the bears and encouraged to preserve the local environment. __(60)__ In return, the farmers protect the bears by leaving large areas of land untouched. This program shows that it is possible for conservation and business to work together successfully.

With white lines crossing its face, the Andean bear is also termed "spectacled bear." __(57)__$r$, $r$["Several organizations in Colombia work in cooperation to provide farmers with money and materials they need for growing coffee.", "To protect their income, the farmers started killing the bears to the extent that only about 10,000 are left in the wild.", "The coffee farmers make great efforts to increase the population of this vulnerable species.", "Spectacled bears are important to the local ecosystem since they help spread various plant seeds around the environment.", "However, huge swathes of land in the region were cleared for coffee farms, which shrank the bears' habitat."]$r$::jsonb, $r$["Spectacled bears are important to the local ecosystem since they help spread various plant seeds around the environment."]$r$::jsonb, $r$正確答案：(D)Spectacled bears are important to the local ecosystem since they help spread various plant seeds around the environment.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "57-60"}$r$::jsonb, $r$ae938b4a0e9adda802a3010ed946b268b5903007c67400e8723a2687f3a183a8$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ae938b4a0e9adda802a3010ed946b268b5903007c67400e8723a2687f3a183a8$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
In Colombia, a crucial coffee-producing country in South America, a group of farmers is striving to protect an animal that they once hunted—the Andean bear. With white lines crossing its face, the Andean bear is also termed "spectacled bear." __(57)__

They feed mostly on plants, relying on trees in the Andes Mountains for food and shelter. __(58)__ Seeing the coffee farms as a convenient source of food, the bears began eating many of the farmers' crops and cattle. __(59)__

Thanks to a program called Conservamos la Vida, Spanish for "conserving for life," people are taught about the bears and encouraged to preserve the local environment. __(60)__ In return, the farmers protect the bears by leaving large areas of land untouched. This program shows that it is possible for conservation and business to work together successfully.

They feed mostly on plants, relying on trees in the Andes Mountains for food and shelter. __(58)__ Seeing the coffee farms as a convenient source of food, the bears began eating many of the farmers' crops and cattle.$r$, $r$["Several organizations in Colombia work in cooperation to provide farmers with money and materials they need for growing coffee.", "To protect their income, the farmers started killing the bears to the extent that only about 10,000 are left in the wild.", "The coffee farmers make great efforts to increase the population of this vulnerable species.", "Spectacled bears are important to the local ecosystem since they help spread various plant seeds around the environment.", "However, huge swathes of land in the region were cleared for coffee farms, which shrank the bears' habitat."]$r$::jsonb, $r$["However, huge swathes of land in the region were cleared for coffee farms, which shrank the bears' habitat."]$r$::jsonb, $r$正確答案：(E)However, huge swathes of land in the region were cleared for coffee farms, which shrank the bears' habitat.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "57-60"}$r$::jsonb, $r$a482d9880059045180e6209d256b3ac240fbabcf6c9fd865e8ccae23c89c9059$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a482d9880059045180e6209d256b3ac240fbabcf6c9fd865e8ccae23c89c9059$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
In Colombia, a crucial coffee-producing country in South America, a group of farmers is striving to protect an animal that they once hunted—the Andean bear. With white lines crossing its face, the Andean bear is also termed "spectacled bear." __(57)__

They feed mostly on plants, relying on trees in the Andes Mountains for food and shelter. __(58)__ Seeing the coffee farms as a convenient source of food, the bears began eating many of the farmers' crops and cattle. __(59)__

Thanks to a program called Conservamos la Vida, Spanish for "conserving for life," people are taught about the bears and encouraged to preserve the local environment. __(60)__ In return, the farmers protect the bears by leaving large areas of land untouched. This program shows that it is possible for conservation and business to work together successfully.

Seeing the coffee farms as a convenient source of food, the bears began eating many of the farmers' crops and cattle. __(59)__$r$, $r$["Several organizations in Colombia work in cooperation to provide farmers with money and materials they need for growing coffee.", "To protect their income, the farmers started killing the bears to the extent that only about 10,000 are left in the wild.", "The coffee farmers make great efforts to increase the population of this vulnerable species.", "Spectacled bears are important to the local ecosystem since they help spread various plant seeds around the environment.", "However, huge swathes of land in the region were cleared for coffee farms, which shrank the bears' habitat."]$r$::jsonb, $r$["To protect their income, the farmers started killing the bears to the extent that only about 10,000 are left in the wild."]$r$::jsonb, $r$正確答案：(B)To protect their income, the farmers started killing the bears to the extent that only about 10,000 are left in the wild.。$r$, $r${"paperNumber": 59, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "57-60"}$r$::jsonb, $r$2f5fb7a53080c57b64c6b43e799659709f5cc47fef41e2f243eb78767b8579a7$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2f5fb7a53080c57b64c6b43e799659709f5cc47fef41e2f243eb78767b8579a7$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 57-60 題】
In Colombia, a crucial coffee-producing country in South America, a group of farmers is striving to protect an animal that they once hunted—the Andean bear. With white lines crossing its face, the Andean bear is also termed "spectacled bear." __(57)__

They feed mostly on plants, relying on trees in the Andes Mountains for food and shelter. __(58)__ Seeing the coffee farms as a convenient source of food, the bears began eating many of the farmers' crops and cattle. __(59)__

Thanks to a program called Conservamos la Vida, Spanish for "conserving for life," people are taught about the bears and encouraged to preserve the local environment. __(60)__ In return, the farmers protect the bears by leaving large areas of land untouched. This program shows that it is possible for conservation and business to work together successfully.

Thanks to a program called Conservamos la Vida, Spanish for "conserving for life," people are taught about the bears and encouraged to preserve the local environment. __(60)__ In return, the farmers protect the bears by leaving large areas of land untouched.$r$, $r$["Several organizations in Colombia work in cooperation to provide farmers with money and materials they need for growing coffee.", "To protect their income, the farmers started killing the bears to the extent that only about 10,000 are left in the wild.", "The coffee farmers make great efforts to increase the population of this vulnerable species.", "Spectacled bears are important to the local ecosystem since they help spread various plant seeds around the environment.", "However, huge swathes of land in the region were cleared for coffee farms, which shrank the bears' habitat."]$r$::jsonb, $r$["Several organizations in Colombia work in cooperation to provide farmers with money and materials they need for growing coffee."]$r$::jsonb, $r$正確答案：(A)Several organizations in Colombia work in cooperation to provide farmers with money and materials they need for growing coffee.。$r$, $r${"paperNumber": 60, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "57-60"}$r$::jsonb, $r$065073261aee127c2264e66b06399ea373631bbb2a0cfd17b50b7ba44dec59d0$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$065073261aee127c2264e66b06399ea373631bbb2a0cfd17b50b7ba44dec59d0$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
As consumers in the 21st century, we are lucky to be blessed with lots of choices of products or services. We feel good that we can exercise our freedom and sensible judgment to decide what we want to buy. But why do we choose one product over another? In fact, behind these purchases, most of us are affected by commercials or advertisements that are almost everywhere in our lives. They bombard us every day in every possible way. Whenever we turn on TV, surf the Internet, read newspapers or watch a baseball game, they are there to imprint brand names on our minds.

Advertising is a form of communication intended to convince an audience (viewers, readers or listeners) to buy products or services. To serve this purpose, advertisers pay a huge amount of money to advertising agencies to come up with the most creative catchy phrases that people can't get out of their heads. Even a little kid knows "I'm lovin' it!" represents McDonald's. Another effective way that advertising firms employ is to pay celebrities to endorse their products, because many consumers think they will be as happy and contented if they are using the same products as their idols.

It is true that very few people are immune to the influence of advertising, but if you know how advertising works, it helps you think critically about the message ads are trying to convey. Do you really need the products they are trying to sell? Are you guaranteed a happy and beautiful life after you own them? You'd better think twice before you pay.

What is the passage mainly about?$r$, $r$["How advertisements influence consumer purchasing decisions.", "The best strategy for advertising firms to make a profit.", "The reasons that celebrities choose certain products to endorse over another.", "Who the target audiences are that advertising firms appeal to?"]$r$::jsonb, $r$["How advertisements influence consumer purchasing decisions."]$r$::jsonb, $r$正確答案：(A)How advertisements influence consumer purchasing decisions.。$r$, $r${"paperNumber": 61, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "61-64"}$r$::jsonb, $r$9c6c498292f2c1df6258fd50f2d3ca4d5770070f659372c90379f01de52e7610$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9c6c498292f2c1df6258fd50f2d3ca4d5770070f659372c90379f01de52e7610$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
As consumers in the 21st century, we are lucky to be blessed with lots of choices of products or services. We feel good that we can exercise our freedom and sensible judgment to decide what we want to buy. But why do we choose one product over another? In fact, behind these purchases, most of us are affected by commercials or advertisements that are almost everywhere in our lives. They bombard us every day in every possible way. Whenever we turn on TV, surf the Internet, read newspapers or watch a baseball game, they are there to imprint brand names on our minds.

Advertising is a form of communication intended to convince an audience (viewers, readers or listeners) to buy products or services. To serve this purpose, advertisers pay a huge amount of money to advertising agencies to come up with the most creative catchy phrases that people can't get out of their heads. Even a little kid knows "I'm lovin' it!" represents McDonald's. Another effective way that advertising firms employ is to pay celebrities to endorse their products, because many consumers think they will be as happy and contented if they are using the same products as their idols.

It is true that very few people are immune to the influence of advertising, but if you know how advertising works, it helps you think critically about the message ads are trying to convey. Do you really need the products they are trying to sell? Are you guaranteed a happy and beautiful life after you own them? You'd better think twice before you pay.

Which concept is NOT mentioned in the passage?$r$, $r$["The influence of celebrities.", "The role of catchy phrases in advertising.", "The benefits of brand loyalty.", "The impact of advertisements on consumer decisions."]$r$::jsonb, $r$["The benefits of brand loyalty."]$r$::jsonb, $r$正確答案：(C)The benefits of brand loyalty.。$r$, $r${"paperNumber": 62, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "61-64"}$r$::jsonb, $r$81e99570a627341015e0db468e3358c8dd92a1bb847f06bf17ed27dc82e0531d$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$81e99570a627341015e0db468e3358c8dd92a1bb847f06bf17ed27dc82e0531d$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
As consumers in the 21st century, we are lucky to be blessed with lots of choices of products or services. We feel good that we can exercise our freedom and sensible judgment to decide what we want to buy. But why do we choose one product over another? In fact, behind these purchases, most of us are affected by commercials or advertisements that are almost everywhere in our lives. They bombard us every day in every possible way. Whenever we turn on TV, surf the Internet, read newspapers or watch a baseball game, they are there to imprint brand names on our minds.

Advertising is a form of communication intended to convince an audience (viewers, readers or listeners) to buy products or services. To serve this purpose, advertisers pay a huge amount of money to advertising agencies to come up with the most creative catchy phrases that people can't get out of their heads. Even a little kid knows "I'm lovin' it!" represents McDonald's. Another effective way that advertising firms employ is to pay celebrities to endorse their products, because many consumers think they will be as happy and contented if they are using the same products as their idols.

It is true that very few people are immune to the influence of advertising, but if you know how advertising works, it helps you think critically about the message ads are trying to convey. Do you really need the products they are trying to sell? Are you guaranteed a happy and beautiful life after you own them? You'd better think twice before you pay.

According to the passage, which of the following is an opinion, but NOT a fact?$r$, $r$["Advertising agencies are paid large amounts of money by advertisers.", "Consumers may believe they will lead a happy life by using products endorsed by celebrities.", "Advertisements are almost everywhere in everyone's lives.", "Catchy phrases are designed to be memorable and stick in the minds of consumers."]$r$::jsonb, $r$["Consumers may believe they will lead a happy life by using products endorsed by celebrities."]$r$::jsonb, $r$正確答案：(B)Consumers may believe they will lead a happy life by using products endorsed by celebrities.。$r$, $r${"paperNumber": 63, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "61-64"}$r$::jsonb, $r$cd31729aaa7a033a37ed621d4117742942d05d3b711fe2f14170537960e83188$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cd31729aaa7a033a37ed621d4117742942d05d3b711fe2f14170537960e83188$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 61-64 題】
As consumers in the 21st century, we are lucky to be blessed with lots of choices of products or services. We feel good that we can exercise our freedom and sensible judgment to decide what we want to buy. But why do we choose one product over another? In fact, behind these purchases, most of us are affected by commercials or advertisements that are almost everywhere in our lives. They bombard us every day in every possible way. Whenever we turn on TV, surf the Internet, read newspapers or watch a baseball game, they are there to imprint brand names on our minds.

Advertising is a form of communication intended to convince an audience (viewers, readers or listeners) to buy products or services. To serve this purpose, advertisers pay a huge amount of money to advertising agencies to come up with the most creative catchy phrases that people can't get out of their heads. Even a little kid knows "I'm lovin' it!" represents McDonald's. Another effective way that advertising firms employ is to pay celebrities to endorse their products, because many consumers think they will be as happy and contented if they are using the same products as their idols.

It is true that very few people are immune to the influence of advertising, but if you know how advertising works, it helps you think critically about the message ads are trying to convey. Do you really need the products they are trying to sell? Are you guaranteed a happy and beautiful life after you own them? You'd better think twice before you pay.

What can be inferred about the author's view on advertising and commercial activities?$r$, $r$["The author ignores the role of advertising in consumer choices.", "The author trusts celebrity endorsements without any hesitation.", "The author believes that very few people are affected by advertising messages.", "The author is critical and encourages readers to question the messages presented in advertisements."]$r$::jsonb, $r$["The author is critical and encourages readers to question the messages presented in advertisements."]$r$::jsonb, $r$正確答案：(D)The author is critical and encourages readers to question the messages presented in advertisements.。$r$, $r${"paperNumber": 64, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "61-64"}$r$::jsonb, $r$437615d4c08a1dc3e9a108e05f34de61fdd93914098781d5506d18a5d154e101$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$437615d4c08a1dc3e9a108e05f34de61fdd93914098781d5506d18a5d154e101$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-67 題】
Flour, sugar, eggs, milk, and butter—that's all you need to make a good cake. For a great cake, though, you have to get creative, and that's what cooks have done for hundreds of years. They've added fruits and nuts, beaten the eggs into foam, and beautified the results with sweet designs that look almost too good to eat. It was in the 1920s that bakers had seemingly done everything possible to make a cake delicious.

Then along came Harry Baker. When he moved to Hollywood in 1923, he was alone and needed a hobby. He started experimenting with cake recipes at night, hoping to find a way to make a cake that was as soft as the popular angel food cake but as rich as traditional butter cakes. After testing over 400 recipes, he finally got it right. The finished cake was as light and luxurious as chiffon fabric, so he called it chiffon cake.

Baker initially kept his recipe a secret, allowing only certain local restaurants to make and sell it. Then, in 1947, he finally sold his creation to General Mills, which made the recipe public. They called it "the first new cake in a hundred years."

Today, chiffon cake is one of the most popular cakes in bakeries all over the world. It's the perfect balance between butter cake and sponge cake. Unlike butter cake, it is light and delicate, and unlike sponge cake, it contains fat in the form of vegetable oil, which makes it moist and rich. Angel food cake is a similar soft, light cake, but it doesn't have any fat at all, so many people find it too dry.

Bakers often flavor chiffon cake with fruits like lemon, orange, or grapefruit, but that's not the only way it's served. Because it doesn't fall apart easily, it's possible to fill it with all kinds of tasty ingredients. There are chocolate chiffon cakes filled with warm chocolate sauce and chiffon cake rolls with a layer of ice cream inside. In Japan, chiffon cupcakes filled with cream are popular, and some bakeries sell them exclusively.

Chiffon cake may be relatively new, but it's already found its place in the hearts of dessert lovers all over the world. The next time you're at a bakery, pick up a slice and get ready for a sweet experience you won't soon forget.

A century ago, Harry Baker did ＿＿＿＿ on more than 400 cake recipes and finally created a new cake and called it chiffon cake. Today, chiffon cake is popular around the world; it perfectly ＿＿＿＿ sponge cake and butter cake.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：experiments、balances。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "", "points": 0.5, "answers": ["experiments"]}, {"hint": "", "points": 0.5, "answers": ["balances"]}]}$r$::jsonb, $r$5c88876deb79c02f0938ef99f24571f9029f4f27b1798e3eb005180f66b15882$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5c88876deb79c02f0938ef99f24571f9029f4f27b1798e3eb005180f66b15882$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 3, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 65-67 題】
Flour, sugar, eggs, milk, and butter—that's all you need to make a good cake. For a great cake, though, you have to get creative, and that's what cooks have done for hundreds of years. They've added fruits and nuts, beaten the eggs into foam, and beautified the results with sweet designs that look almost too good to eat. It was in the 1920s that bakers had seemingly done everything possible to make a cake delicious.

Then along came Harry Baker. When he moved to Hollywood in 1923, he was alone and needed a hobby. He started experimenting with cake recipes at night, hoping to find a way to make a cake that was as soft as the popular angel food cake but as rich as traditional butter cakes. After testing over 400 recipes, he finally got it right. The finished cake was as light and luxurious as chiffon fabric, so he called it chiffon cake.

Baker initially kept his recipe a secret, allowing only certain local restaurants to make and sell it. Then, in 1947, he finally sold his creation to General Mills, which made the recipe public. They called it "the first new cake in a hundred years."

Today, chiffon cake is one of the most popular cakes in bakeries all over the world. It's the perfect balance between butter cake and sponge cake. Unlike butter cake, it is light and delicate, and unlike sponge cake, it contains fat in the form of vegetable oil, which makes it moist and rich. Angel food cake is a similar soft, light cake, but it doesn't have any fat at all, so many people find it too dry.

Bakers often flavor chiffon cake with fruits like lemon, orange, or grapefruit, but that's not the only way it's served. Because it doesn't fall apart easily, it's possible to fill it with all kinds of tasty ingredients. There are chocolate chiffon cakes filled with warm chocolate sauce and chiffon cake rolls with a layer of ice cream inside. In Japan, chiffon cupcakes filled with cream are popular, and some bakeries sell them exclusively.

Chiffon cake may be relatively new, but it's already found its place in the hearts of dessert lovers all over the world. The next time you're at a bakery, pick up a slice and get ready for a sweet experience you won't soon forget.

Lisa is meeting up with her two friends for afternoon tea. They order different cakes. Find out what they order based on the descriptions.
(A) Chiffon cake (B) Butter cake (C) Angel food cake

Lisa — The cake I ordered today is quite rich. It smells and tastes very buttery. It is very sweet too. It's perfect with a cup of black tea.
1. Lisa ＿＿＿＿

Mandy — My cake is a bit dry compared to the cake Chris has. But I don't mind as long as it is soft and light.
2. Mandy ＿＿＿＿

Chris — I always like this kind of cake. It is light, soft and moist. Instead of butter, it contains vegetable oil, so it's ideal for a vegetarian like me.
3. Chris ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：1. B (Butter cake)、2. C (Angel food cake)、3. A (Chiffon cake)。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "A、B 或 C", "points": 1, "answers": ["B", "Butter cake"]}, {"hint": "A、B 或 C", "points": 1, "answers": ["C", "Angel food cake"]}, {"hint": "A、B 或 C", "points": 1, "answers": ["A", "Chiffon cake"]}]}$r$::jsonb, $r$c90b9df1b09355fa68f8f90b71b5ab150e766e9ed3918dfc03ef3171f8888364$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c90b9df1b09355fa68f8f90b71b5ab150e766e9ed3918dfc03ef3171f8888364$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-67 題】
Flour, sugar, eggs, milk, and butter—that's all you need to make a good cake. For a great cake, though, you have to get creative, and that's what cooks have done for hundreds of years. They've added fruits and nuts, beaten the eggs into foam, and beautified the results with sweet designs that look almost too good to eat. It was in the 1920s that bakers had seemingly done everything possible to make a cake delicious.

Then along came Harry Baker. When he moved to Hollywood in 1923, he was alone and needed a hobby. He started experimenting with cake recipes at night, hoping to find a way to make a cake that was as soft as the popular angel food cake but as rich as traditional butter cakes. After testing over 400 recipes, he finally got it right. The finished cake was as light and luxurious as chiffon fabric, so he called it chiffon cake.

Baker initially kept his recipe a secret, allowing only certain local restaurants to make and sell it. Then, in 1947, he finally sold his creation to General Mills, which made the recipe public. They called it "the first new cake in a hundred years."

Today, chiffon cake is one of the most popular cakes in bakeries all over the world. It's the perfect balance between butter cake and sponge cake. Unlike butter cake, it is light and delicate, and unlike sponge cake, it contains fat in the form of vegetable oil, which makes it moist and rich. Angel food cake is a similar soft, light cake, but it doesn't have any fat at all, so many people find it too dry.

Bakers often flavor chiffon cake with fruits like lemon, orange, or grapefruit, but that's not the only way it's served. Because it doesn't fall apart easily, it's possible to fill it with all kinds of tasty ingredients. There are chocolate chiffon cakes filled with warm chocolate sauce and chiffon cake rolls with a layer of ice cream inside. In Japan, chiffon cupcakes filled with cream are popular, and some bakeries sell them exclusively.

Chiffon cake may be relatively new, but it's already found its place in the hearts of dessert lovers all over the world. The next time you're at a bakery, pick up a slice and get ready for a sweet experience you won't soon forget.

What is the purpose of the fifth paragraph?$r$, $r$["To suggest that chiffon cake is a healthy choice for cake lovers.", "To determine which flavor of chiffon cake is most popular in Japan.", "To show there're various flavors of chiffon cake for people to choose from.", "To explain why Japanese people like chiffon cake in particular."]$r$::jsonb, $r$["To show there're various flavors of chiffon cake for people to choose from."]$r$::jsonb, $r$正確答案：(C)To show there're various flavors of chiffon cake for people to choose from.。$r$, $r${"paperNumber": 67, "paper": "明倫高中 112-1 期末考 英文", "source": "minglun-112-1", "group": "65-67"}$r$::jsonb, $r$c56eea46b0872497f0d20ab1d028bb29164481a9d1afc551f80f5d4b690d43ac$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c56eea46b0872497f0d20ab1d028bb29164481a9d1afc551f80f5d4b690d43ac$r$);

-- Part II A item 1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Vandalism is a ＿＿＿＿ act in Singapore and the penalty is a fine or imprisonment and also the physical punishment of caning.$r$, $r$[]$r$::jsonb, $r$["criminal"]$r$::jsonb, $r$正確答案：criminal。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "c___al", "points": 1, "answers": ["criminal"]}]}$r$::jsonb, $r$abe6484fcf0a8c898f8be2496e2cb0f5100c75471b3ec6fc51163e6aed795bfe$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$abe6484fcf0a8c898f8be2496e2cb0f5100c75471b3ec6fc51163e6aed795bfe$r$);

-- Part II A item 2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$During the holiday season, people tend to ＿＿＿＿ turkey with Thanksgiving.$r$, $r$[]$r$::jsonb, $r$["associate"]$r$::jsonb, $r$正確答案：associate。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "a___te", "points": 1, "answers": ["associate"]}]}$r$::jsonb, $r$a80d1a56ded00168356ff3d7c1399aa1e98ed4bf90dc9f41e7b4a1ac262ad852$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a80d1a56ded00168356ff3d7c1399aa1e98ed4bf90dc9f41e7b4a1ac262ad852$r$);

-- Part II A item 3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ power of nuclear weapons is far beyond people's imagination.$r$, $r$[]$r$::jsonb, $r$["destructive"]$r$::jsonb, $r$正確答案：destructive。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "d___ve", "points": 1, "answers": ["destructive"]}]}$r$::jsonb, $r$9c94e6d6eae909b74afc774d2dd672ccd4435e6cabe4bd86b1baef5bbd6a6dc2$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9c94e6d6eae909b74afc774d2dd672ccd4435e6cabe4bd86b1baef5bbd6a6dc2$r$);

-- Part II A item 4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The three children faked ＿＿＿＿ and made believe they knew nothing when the mother asked who had eaten the cake.$r$, $r$[]$r$::jsonb, $r$["innocence"]$r$::jsonb, $r$正確答案：innocence。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "i___ce", "points": 1, "answers": ["innocence"]}]}$r$::jsonb, $r$91a88200b004c543f59cc47a750d31ba6075fe038c36349716e03ac037451607$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$91a88200b004c543f59cc47a750d31ba6075fe038c36349716e03ac037451607$r$);

-- Part II A item 5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$When traveling in Bangkok, Thailand, taking a canal taxi through the waterway for a fast ride is a smart and ＿＿＿＿ solution to avoid the terrible traffic jams of the city.$r$, $r$[]$r$::jsonb, $r$["clever"]$r$::jsonb, $r$正確答案：clever。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "c___r", "points": 1, "answers": ["clever"]}]}$r$::jsonb, $r$0a1116823f643022533a2da9147b86740b185a3a7bb09841ec126472af81eead$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a1116823f643022533a2da9147b86740b185a3a7bb09841ec126472af81eead$r$);

-- Part II A item 6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Since Molly wants to save a little more money, she usually takes ＿＿＿＿ of the discounts in supermarkets, such as the "buy two, get one free" promotion.$r$, $r$[]$r$::jsonb, $r$["advantage"]$r$::jsonb, $r$正確答案：advantage。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "a___e", "points": 1, "answers": ["advantage"]}]}$r$::jsonb, $r$5a12ec68730559990c7276e4d4b47ebb1e390ae78232dbe02687f4e4665d9558$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5a12ec68730559990c7276e4d4b47ebb1e390ae78232dbe02687f4e4665d9558$r$);

-- Part II A item 7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Tai Tzu-ying, a Taiwanese badminton player, began to show her great ＿＿＿＿ (1) to become world No. 1 when she was 15 years old, as she was able to ＿＿＿＿ (2) against senior players and won second place at the Vietnam Open, a Grand Prix tournament.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：potential、compete。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "p___l", "points": 0.5, "answers": ["potential"]}, {"hint": "c___e", "points": 0.5, "answers": ["compete"]}]}$r$::jsonb, $r$949be5e5ab791a20f0be93181fe4e7dff1950237d45287c145971c929cf013e1$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$949be5e5ab791a20f0be93181fe4e7dff1950237d45287c145971c929cf013e1$r$);

-- Part II A item 8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Most of us have seen the moon, but how well do we know about our neighbor in space? Here are some scientific facts about the moon that are probably ＿＿＿＿ (1) to us. First, there is almost no gas in its atmosphere, so the temperature on the moon varies greatly from 120° C to -130° C. Moreover, since the moon is surrounded by no gas, its atmosphere does not provide ＿＿＿＿ (2) against harmful radiation from the sun. Hence, we cannot be on the moon without wearing space ＿＿＿＿ (3) and spacesuits to cover our head and body. Even though today we know better about the moon than we did before, there are still many ＿＿＿＿ (4) of it waiting to be discovered.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：familiar、protection、helmets、aspects。$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "blanks": [{"hint": "f___r", "points": 0.25, "answers": ["familiar"]}, {"hint": "p___n", "points": 0.25, "answers": ["protection"]}, {"hint": "h___ts", "points": 0.25, "answers": ["helmets"]}, {"hint": "a___ts", "points": 0.25, "answers": ["aspects"]}]}$r$::jsonb, $r$bd7b73d7ae2c8d0f6e3f01d680e8696762cdc8544286c1c45c3e83f2a2b4a5a1$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bd7b73d7ae2c8d0f6e3f01d680e8696762cdc8544286c1c45c3e83f2a2b4a5a1$r$);

-- Part II B item 9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$五歲大的 Johnny 一看到媽媽出門買東西，就覺得超級興奮。因為他的尋寶遊戲時間開始了。不斷在家裡找來找去，他終於在洗衣機旁邊發現一整盒五彩繽紛的果凍糖果。Johnny 撕開吃了幾顆後了，覺得味道怪怪的。幾分鐘過後，Johnny 不舒服躺在地上哭泣。幸好 Johnny 的媽媽及時回家，打了緊急電話，把 Johnny 送到附近的醫院。經過妥善的處理之後，Johnny 終於脫離險境恢復健康。原來 Johnny 誤食了五彩繽紛的洗衣膠囊。至於 Johnny 的媽媽也學到了絕不把危險的物品放在 Johnny 伸手可及的地方。

Johnny, a 5-year-old boy, felt excited upon seeing his mother went out for food shopping. He knew it was time for a scavenger hunt. ＿＿＿＿ here and there for goodies, he spotted a whole box of jelly candy next to the washing machine. Johnny tore open a couple and ate them up. To his disappointment, they tasted weird and unfamiliar. A few minutes later, Johnny felt seriously ill and lay on the ground, ＿＿＿＿. Luckily, Johnny's mother got home in time and made an emergency call. ＿＿＿＿ to the nearby hospital, Johnny was over the hump and restored to health after being properly treated. Actually, Johnny mistook those multicolored detergent pods or laundry capsules for jelly candy. As for Johnny's mother, she learned never to leave dangerous items ＿＿＿＿ Johnny's ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Johnny, a 5-year-old boy, felt excited upon seeing his mother went out for food shopping. He knew it was time for a scavenger hunt. Looking here and there for goodies, he spotted a whole box of jelly candy next to the washing machine. Johnny tore open a couple and ate them up. To his disappointment, they tasted weird and unfamiliar. A few minutes later, Johnny felt seriously ill and lay on the ground, crying. Luckily, Johnny's mother got home in time and made an emergency call. Rushed to the nearby hospital, Johnny was over the hump and restored to health after being properly treated. Actually, Johnny mistook those multicolored detergent pods or laundry capsules for jelly candy. As for Johnny's mother, she learned never to leave dangerous items within Johnny's reach.$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "referenceAnswer": "Johnny, a 5-year-old boy, felt excited upon seeing his mother went out for food shopping. He knew it was time for a scavenger hunt. Looking here and there for goodies, he spotted a whole box of jelly candy next to the washing machine. Johnny tore open a couple and ate them up. To his disappointment, they tasted weird and unfamiliar. A few minutes later, Johnny felt seriously ill and lay on the ground, crying. Luckily, Johnny's mother got home in time and made an emergency call. Rushed to the nearby hospital, Johnny was over the hump and restored to health after being properly treated. Actually, Johnny mistook those multicolored detergent pods or laundry capsules for jelly candy. As for Johnny's mother, she learned never to leave dangerous items within Johnny's reach.", "maxPoints": 4}$r$::jsonb, $r$ae4e799f8e6758a9e701ef951008604c4b24856bd162a791674e45f6159e0713$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ae4e799f8e6758a9e701ef951008604c4b24856bd162a791674e45f6159e0713$r$);

-- Part II B item 10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L7-L9、Review 3、Live 雜誌 12 月 w3+w4;1 月 w1+w2; unit9+14$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$研究顯示，駕駛人在開車時越常使用電子產品，就越有可能(..likely..)發生車禍。

(4%) 請依照提示翻譯，否則不給分$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Studies show that the more often drivers use electronic products in driving, the more likely they are to have a car accident$r$, $r${"paperNumber": "112-1", "paper": "高一 上學期 第三次段考", "referenceAnswer": "Studies show that the more often drivers use electronic products in driving, the more likely they are to have a car accident", "maxPoints": 4}$r$::jsonb, $r$725dab220ac7c1c2ddb231779220bfbda9a20505e8b4cefb246554e29ffcb3db$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$725dab220ac7c1c2ddb231779220bfbda9a20505e8b4cefb246554e29ffcb3db$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e1808af1c4cbdf71ef7c5b4af337904e28301e4730dddedbc11c5254d9e725d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c222396f199641548bf8a95e804d7f5bb8f1d470a6bdec6a21637fba8d468cd4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$723afa4a7b7fb6926c06674482dd0ea70872db02a532c3e4c491451b4e244309$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$917100c07869a099ade9ed406bf68bb40ceb659fc6297b7119974baf3b8feb27$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$936a732d272961e95f307148b022717b6c85c3a2b147479c0b74daa239e54820$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f2a73d8d65db482cfd086d9a6ceedb0014c6d818cfdbd2f8d6b14d925bb58ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$214e8e1ddff147f0ccc7344b4ea6ad907bd97fa457d161b456648e7d2b6f38af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c46997cf90248cc8130d0ffbb09568963d85bb65c834d27aeb0fc936d1bbc3b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c3f829afdaf358e8822e4b70995ce84f62f6522ff235fa786752e0355ff2d0e5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5e3c83bef541290f3f75ad6c2972e1a107e5c42dd630fe32c13f534a80d54789$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d15c5985c643144eff6a7f2c41928a5181f2065a9cbcc93318ead34b7444da18$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5db7b5524f12fb8aed403714b7001e13b2ccc7b3404cda0c6b0671e3660e5de3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$686bf73b534e16fabec30957e2820da664c3adf8a8cfb60aefaf133abff08e91$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f439558069de0a306eaee27815d67f0c387661fd9b1190eb0095e4e482a2946$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$48be635ce9cc6bc3b395233e9928e28b4d5bd252a70e4763504306331326d043$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b237e97795ea39bc36c9d14f0ddab47cf2c4252871d0c088a22b93cfd83d869f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a9c9291d0eb397637d1b4c0ac4580364cc1f14888d038741e86330d6f83f2d42$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3b9d178c625c782552887b17e7da700cd527fde507987bd58bd2c45c4f1187cc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b77dd92637844b3446dc0d1b92d959df4df49227b7c339aeab5f183b606fcfaf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a5514216532a7937b4e443f938b2fa5a4d7555d2d18679849f64cf31cebdc6dd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da5534e01f394cfd3d31dfa2df357ebc930d6c5cd8070da65726c8b6bd76b141$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5c6d68ecc5bd5ae3fe1519c2b5d35f6903ec17cc6b35e87f0ac17f7ad1c8fcd5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$33be1775a936fe86639a18a3d109f5d697b128a49c12c82849ffdd81d7cedd2c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$89fe78816bd49a00b52b55feaf05ab0d5f1d09dce8713efdb713fc0a710f1fd3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a20d21623115978841841be4c683e5f5df3fc2516e08bc816b86883dc2a16e5b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5cf756fe62154835a1b370f7d980769676628f65217691e0fb60b02ea2b7026b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9a36e5265aaf465533692c221c4d99f56828df7cee0814e7a95d6b18b9340295$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ef970132ba6ac5c0293248897cdda018b3f7d56f34f5756947d686e685badea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e5a00f49caea1a5ae5226ba4d70f7ef9df83a537906b79cc8ef8c8b2fdf0f2e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3645ff5bcfbf9dcbd4c91956eed6d436dfe5d4a7675fe54b09eeafc26cefa1ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$edd86b0861b67f51c2037bab8f867f89152cf594f82859c49f92f18db44eedbd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8d72ec01fdfa3cefbd9a0f408f43a27ec77f7e0ab53c54a4e470a248f8c49b98$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$20601dd9e5def002f7a8aeb9cbffb90643c05aaf754eca766d1de423bd13e369$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$edab2d71c8851b532f879def4f1d98225e886359697d76f54e05c68e2f216208$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0255d7080714f9c9aabb82cced7705b81075b9f49a3bb2974dac09f63718a88a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5a21bd8a6783c59b4870b641235fa719ba992fe900b6bb3895d22ef0499848ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7ee8fad58e4c2cb55d47ec39e336a4881af95023ae7e56803a283a91be90239d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$470c37c2f34c84c1acc535c16370ce05fdd67a5103ed4562b1c41948b7677e9a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d1828a157207d93a509fbce9c896a951c72d2d80840cc04cf7033d8bb73c57ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a91ec8b405cf9e868ea58140ad35a0e0afa5becd08a7d65fe3728b399b7326fa$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e880cd0a17e359bb58bf87da4b4ab71b39f2e96abde02d85bc8b2a61afbada5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0946368d9d62fba47596125f8191fcd355d53c27d1695e8fbe482b79dfbf6192$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bf79d6b664d42aab6f0103904812af12f64b40d857bf45c01dde056bb81bf5d1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f96354bc6a17411acbb6feb81ca317b71bf6c1bb4a52a5163463d7f939147526$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$81c33693e37937c58531a8e1867a0c6453efd8f57adf9a322962ba2a7ec2b465$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1e8e55166dcf6ecfeec089956b594c71dd74589316e41f3292245910573a1534$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c13fabd7b94622cb2ef0aaa0efd0537e0af1a4826700172ed70d802e0ac30aa7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8f33cf25b8f2caef73e04e82ebae7aa48926009f769151f40af9ee0fbeb72d95$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$45ebfa69fd6ef09c92d7631ee985df7523dc277caf1ce2b41d604ff8b32aae81$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2bed9e3955c993f7098babadf2d5a8bdf9f463f235167607e57a813187b3ddb6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d653a3772af903a651165ce1191dc4e0a5043e120a369867a28d06443dd75e93$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9167f7bd5d06b14ee27aca6e15e42f7aac67276b7b0a88ba2ea50288194c8af4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$53d2a4e9546bf0552c8588923b1e37ea40c507dcc74abb14c86c16f0478e7aad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3ac8d2caaf52d426acd453658d8ee953b8a972cf8efa4912ffb13c311acd97bf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6b628645680febcfddaa4052123de24631d4886e9eae36b1de6026872ca20a5e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ee16075d3429319261ca1d9313b97fb0f2b4fc32110feefe2f8dad59a99b5976$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae938b4a0e9adda802a3010ed946b268b5903007c67400e8723a2687f3a183a8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a482d9880059045180e6209d256b3ac240fbabcf6c9fd865e8ccae23c89c9059$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2f5fb7a53080c57b64c6b43e799659709f5cc47fef41e2f243eb78767b8579a7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$065073261aee127c2264e66b06399ea373631bbb2a0cfd17b50b7ba44dec59d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9c6c498292f2c1df6258fd50f2d3ca4d5770070f659372c90379f01de52e7610$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$81e99570a627341015e0db468e3358c8dd92a1bb847f06bf17ed27dc82e0531d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cd31729aaa7a033a37ed621d4117742942d05d3b711fe2f14170537960e83188$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$437615d4c08a1dc3e9a108e05f34de61fdd93914098781d5506d18a5d154e101$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5c88876deb79c02f0938ef99f24571f9029f4f27b1798e3eb005180f66b15882$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c90b9df1b09355fa68f8f90b71b5ab150e766e9ed3918dfc03ef3171f8888364$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c56eea46b0872497f0d20ab1d028bb29164481a9d1afc551f80f5d4b690d43ac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$abe6484fcf0a8c898f8be2496e2cb0f5100c75471b3ec6fc51163e6aed795bfe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a80d1a56ded00168356ff3d7c1399aa1e98ed4bf90dc9f41e7b4a1ac262ad852$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9c94e6d6eae909b74afc774d2dd672ccd4435e6cabe4bd86b1baef5bbd6a6dc2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$91a88200b004c543f59cc47a750d31ba6075fe038c36349716e03ac037451607$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a1116823f643022533a2da9147b86740b185a3a7bb09841ec126472af81eead$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5a12ec68730559990c7276e4d4b47ebb1e390ae78232dbe02687f4e4665d9558$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$949be5e5ab791a20f0be93181fe4e7dff1950237d45287c145971c929cf013e1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bd7b73d7ae2c8d0f6e3f01d680e8696762cdc8544286c1c45c3e83f2a2b4a5a1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae4e799f8e6758a9e701ef951008604c4b24856bd162a791674e45f6159e0713$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$6135ea56-1adf-47cd-9343-351628d31c0a$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2c6cbb73-e0c0-42a1-a1e0-b726e61f11d6", "source": "minglun-112-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$725dab220ac7c1c2ddb231779220bfbda9a20505e8b4cefb246554e29ffcb3db$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e1808af1c4cbdf71ef7c5b4af337904e28301e4730dddedbc11c5254d9e725d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c222396f199641548bf8a95e804d7f5bb8f1d470a6bdec6a21637fba8d468cd4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$723afa4a7b7fb6926c06674482dd0ea70872db02a532c3e4c491451b4e244309$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$917100c07869a099ade9ed406bf68bb40ceb659fc6297b7119974baf3b8feb27$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$936a732d272961e95f307148b022717b6c85c3a2b147479c0b74daa239e54820$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f2a73d8d65db482cfd086d9a6ceedb0014c6d818cfdbd2f8d6b14d925bb58ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$214e8e1ddff147f0ccc7344b4ea6ad907bd97fa457d161b456648e7d2b6f38af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c46997cf90248cc8130d0ffbb09568963d85bb65c834d27aeb0fc936d1bbc3b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c3f829afdaf358e8822e4b70995ce84f62f6522ff235fa786752e0355ff2d0e5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5e3c83bef541290f3f75ad6c2972e1a107e5c42dd630fe32c13f534a80d54789$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d15c5985c643144eff6a7f2c41928a5181f2065a9cbcc93318ead34b7444da18$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5db7b5524f12fb8aed403714b7001e13b2ccc7b3404cda0c6b0671e3660e5de3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$686bf73b534e16fabec30957e2820da664c3adf8a8cfb60aefaf133abff08e91$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f439558069de0a306eaee27815d67f0c387661fd9b1190eb0095e4e482a2946$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$48be635ce9cc6bc3b395233e9928e28b4d5bd252a70e4763504306331326d043$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b237e97795ea39bc36c9d14f0ddab47cf2c4252871d0c088a22b93cfd83d869f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a9c9291d0eb397637d1b4c0ac4580364cc1f14888d038741e86330d6f83f2d42$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3b9d178c625c782552887b17e7da700cd527fde507987bd58bd2c45c4f1187cc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b77dd92637844b3446dc0d1b92d959df4df49227b7c339aeab5f183b606fcfaf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a5514216532a7937b4e443f938b2fa5a4d7555d2d18679849f64cf31cebdc6dd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da5534e01f394cfd3d31dfa2df357ebc930d6c5cd8070da65726c8b6bd76b141$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5c6d68ecc5bd5ae3fe1519c2b5d35f6903ec17cc6b35e87f0ac17f7ad1c8fcd5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$33be1775a936fe86639a18a3d109f5d697b128a49c12c82849ffdd81d7cedd2c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$89fe78816bd49a00b52b55feaf05ab0d5f1d09dce8713efdb713fc0a710f1fd3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a20d21623115978841841be4c683e5f5df3fc2516e08bc816b86883dc2a16e5b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5cf756fe62154835a1b370f7d980769676628f65217691e0fb60b02ea2b7026b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9a36e5265aaf465533692c221c4d99f56828df7cee0814e7a95d6b18b9340295$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ef970132ba6ac5c0293248897cdda018b3f7d56f34f5756947d686e685badea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e5a00f49caea1a5ae5226ba4d70f7ef9df83a537906b79cc8ef8c8b2fdf0f2e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3645ff5bcfbf9dcbd4c91956eed6d436dfe5d4a7675fe54b09eeafc26cefa1ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$edd86b0861b67f51c2037bab8f867f89152cf594f82859c49f92f18db44eedbd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8d72ec01fdfa3cefbd9a0f408f43a27ec77f7e0ab53c54a4e470a248f8c49b98$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$20601dd9e5def002f7a8aeb9cbffb90643c05aaf754eca766d1de423bd13e369$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$edab2d71c8851b532f879def4f1d98225e886359697d76f54e05c68e2f216208$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0255d7080714f9c9aabb82cced7705b81075b9f49a3bb2974dac09f63718a88a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5a21bd8a6783c59b4870b641235fa719ba992fe900b6bb3895d22ef0499848ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7ee8fad58e4c2cb55d47ec39e336a4881af95023ae7e56803a283a91be90239d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$470c37c2f34c84c1acc535c16370ce05fdd67a5103ed4562b1c41948b7677e9a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d1828a157207d93a509fbce9c896a951c72d2d80840cc04cf7033d8bb73c57ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a91ec8b405cf9e868ea58140ad35a0e0afa5becd08a7d65fe3728b399b7326fa$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e880cd0a17e359bb58bf87da4b4ab71b39f2e96abde02d85bc8b2a61afbada5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0946368d9d62fba47596125f8191fcd355d53c27d1695e8fbe482b79dfbf6192$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bf79d6b664d42aab6f0103904812af12f64b40d857bf45c01dde056bb81bf5d1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f96354bc6a17411acbb6feb81ca317b71bf6c1bb4a52a5163463d7f939147526$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$81c33693e37937c58531a8e1867a0c6453efd8f57adf9a322962ba2a7ec2b465$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1e8e55166dcf6ecfeec089956b594c71dd74589316e41f3292245910573a1534$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c13fabd7b94622cb2ef0aaa0efd0537e0af1a4826700172ed70d802e0ac30aa7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8f33cf25b8f2caef73e04e82ebae7aa48926009f769151f40af9ee0fbeb72d95$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$45ebfa69fd6ef09c92d7631ee985df7523dc277caf1ce2b41d604ff8b32aae81$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2bed9e3955c993f7098babadf2d5a8bdf9f463f235167607e57a813187b3ddb6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d653a3772af903a651165ce1191dc4e0a5043e120a369867a28d06443dd75e93$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9167f7bd5d06b14ee27aca6e15e42f7aac67276b7b0a88ba2ea50288194c8af4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$53d2a4e9546bf0552c8588923b1e37ea40c507dcc74abb14c86c16f0478e7aad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3ac8d2caaf52d426acd453658d8ee953b8a972cf8efa4912ffb13c311acd97bf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6b628645680febcfddaa4052123de24631d4886e9eae36b1de6026872ca20a5e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ee16075d3429319261ca1d9313b97fb0f2b4fc32110feefe2f8dad59a99b5976$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae938b4a0e9adda802a3010ed946b268b5903007c67400e8723a2687f3a183a8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a482d9880059045180e6209d256b3ac240fbabcf6c9fd865e8ccae23c89c9059$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2f5fb7a53080c57b64c6b43e799659709f5cc47fef41e2f243eb78767b8579a7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$065073261aee127c2264e66b06399ea373631bbb2a0cfd17b50b7ba44dec59d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9c6c498292f2c1df6258fd50f2d3ca4d5770070f659372c90379f01de52e7610$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$81e99570a627341015e0db468e3358c8dd92a1bb847f06bf17ed27dc82e0531d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cd31729aaa7a033a37ed621d4117742942d05d3b711fe2f14170537960e83188$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$437615d4c08a1dc3e9a108e05f34de61fdd93914098781d5506d18a5d154e101$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5c88876deb79c02f0938ef99f24571f9029f4f27b1798e3eb005180f66b15882$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c90b9df1b09355fa68f8f90b71b5ab150e766e9ed3918dfc03ef3171f8888364$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c56eea46b0872497f0d20ab1d028bb29164481a9d1afc551f80f5d4b690d43ac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-1", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$abe6484fcf0a8c898f8be2496e2cb0f5100c75471b3ec6fc51163e6aed795bfe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-2", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a80d1a56ded00168356ff3d7c1399aa1e98ed4bf90dc9f41e7b4a1ac262ad852$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-3", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9c94e6d6eae909b74afc774d2dd672ccd4435e6cabe4bd86b1baef5bbd6a6dc2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-4", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$91a88200b004c543f59cc47a750d31ba6075fe038c36349716e03ac037451607$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-5", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a1116823f643022533a2da9147b86740b185a3a7bb09841ec126472af81eead$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-6", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5a12ec68730559990c7276e4d4b47ebb1e390ae78232dbe02687f4e4665d9558$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-7", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$949be5e5ab791a20f0be93181fe4e7dff1950237d45287c145971c929cf013e1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-A-8", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bd7b73d7ae2c8d0f6e3f01d680e8696762cdc8544286c1c45c3e83f2a2b4a5a1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-B-9", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae4e799f8e6758a9e701ef951008604c4b24856bd162a791674e45f6159e0713$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": "Part-II-B-10", "source": "minglun-112-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$725dab220ac7c1c2ddb231779220bfbda9a20505e8b4cefb246554e29ffcb3db$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
