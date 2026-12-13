-- 明倫高中 113-2 期末考 英文（高一，113 學年度第 2 學期，三段）：
-- 43 single-choice + 34 fill + 1 multiple + 2 translation questions,
-- auto-scored target_score 83 (translation 0 pts, maxPoints 4 each).
-- Source: Wei's own paper (臺北市立明倫高級中學 113學年度 第2學期
-- 期末考 一年級英文科試題卷；考試範圍：龍騰版第二冊 U1-U3、
-- 4U 3月號雜誌選文五篇＋單字書 CH.11，【試題共 6 頁】，10 頁 PDF =
-- 6 頁試題 + 答案卷（空白）1 頁 + 空白 1 頁 + 解答卷 1 頁 + 空白 1 頁）。
-- 題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何
-- 題目；答案取自 PDF 第 9 頁解答卷（Q1-62、拼字 1-16、翻譯 1-2），
-- 已逐題核對：43 題單選答案字母皆對應其選項，16 題文意選填答案皆
-- 對應其題組選項銀行，Q61 多選答案 B、D 皆對應其選項。
-- 解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高一 下學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The eponyms cloze (Q11-17) is the paper's most prominent topic and
-- the SQL filename slug. School/year/scope live only in this header
-- comment and in question metadata (provenance), never in the title.
--
-- GRADE: 1 (高一）. Grade IS in the SQL: formal_scope.grade = 1 and
-- question_banks.grade = "1".
-- SEMESTER: 第 2 學期 (下學期） = 2. Stored as a structured field in
-- this SQL: formal_scope.semester = 2 (jsonb, no migration needed;
-- /exam-hubs/available already returns formalScope). Recorded also in
-- the transcription JSONs ("semester": "下學期") and transcription.md.
-- NOT in question_banks (that would need an endpoint change).
-- 段：期末考 = 三段.
--
-- SCORE: 1 point per auto-scored question by default. Exceptions, all
-- per the paper and flagged: Q58 and Q59 are 2 points each — no per-
-- question mark is printed for them, but the section arithmetic closes
-- only that way: VI is 10%, Q60+Q61+Q62 are marked (2%) each = 6%, so
-- Q58+Q59 = 4% (2% each); and Part I 選擇題 70% = I 10 + II 22 + III
-- 16 + IV 8 + V 10 + Q58 2 + Q59 2 = 70. If Wei says Q58/Q59 are 1
-- point each, change both to 1 (target 81). Q60 is 2 points (paper:
-- 每格 1 分，2 格）; Q61 is 2 points (paper: (2%), pick 2 of 6); Q62
-- is 2 points (paper: (2%)). The paper's section weights are I 10% +
-- II 22% + III 16% + IV 8% + V 10% + VI 10% = 76% (Part I 選擇題 70%
-- + 混合非選題 6%) + Part II 24% = 100, but the timed-attempt endpoint
-- scores per correct answer (Q58/Q59/Q60/Q61/Q62: 2); target_score =
-- 83 (the number of auto-scored points in this migration, not the
-- paper's 100). Nothing converts to any other scale, no band / TOEIC /
-- 學測 conversion, no fake content.
-- NOTE: the paper says Q60-62 「每格全對才給分」 (all-or-nothing per
-- question). The online fill scorer grades each blank independently
-- (per-blank points), so a student with 1 of 2 blanks right on Q60
-- earns 1 of 2 points online, where the paper would give 0. Same
-- standing behaviour as 0164 Q61. Also the paper says spelling 「注意
-- 大小寫」 but the online fill scorer is case-insensitive (standing
-- format-doc behaviour). Both flagged here, not silently changed.
--
-- IMAGES: Q59 needs the paper's heat-wave figure (four temperature line
-- charts A-D, Mon-Sun, Usual Max vs This Week's Temperature). The crop
-- is in this work dir as english-1132-final-q59-heatwave-charts.png;
-- Wei uploads it to public/ and Q59 metadata.images points at
-- /english-1132-final-q59-heatwave-charts.png (the <img> hides silently
-- until it exists, same pattern as 0164 Q53). Q59's options are the
-- chart labels ("A"/"B"/"C"/"D") because the paper prints no text
-- options for it. Answer C verified against the crop: only chart C
-- shows this week's temperatures ~5-7°C above the usual maximum for the
-- whole week (Mon +7, Tue +5, Wed +7, Thu +7, Fri +7, Sat +5, Sun +7);
-- A peaks at +4, B at +3, D at +4. Note the legends differ between
-- charts (A: dashed = Usual Max; B/C/D: solid = Usual Max) — kept as
-- printed. No other question needs an image.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 79 for Q80). now() is
-- constant inside one transaction, so without the offset all rows would
-- tie and ORDER BY created_at (the /exam-hubs/:id/questions endpoint)
-- could return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role = 'owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-10):
--   Q1-10 Vocabulary: 10; Q11-32 Cloze: 22 (11-17 eponyms 7, 18-25 TED
--   Talks 8, 26-32 banquet chef 7); Q33-48 Passage Completion 文意選填:
--   16 (33-36 white bear 4, 37-40 Hundertwasser 4, 41-44 fat cells 4,
--   45-48 AlgaeWave 4) — INCLUDED as type "fill", 1 blank each, 1 pt
--   each, with metadata.wordBank (four 4-option banks); Q49-52
--   Discourse Structure: 4 (dupe culture, FIVE options A-E); Q53-57
--   Reading Comprehension: 5 (53-55 Taiwan 3, 56-57 ZeZe Sohawon 2);
--   Q58-62 Mix Questions (climate and food): 5 (58 single 2 pts, 59
--   chart single 2 pts, 60 fill 2 blanks 2 pts, 61 multiple pick-2 2
--   pts, 62 fill 1 blank 2 pts); Spelling 1-16 (online Q63-78): 16
--   fill, 1 pt each, paper letter hints in blanks[].hint; Translation
--   1-2 (online Q79-80): 2, points 0, maxPoints 4 each.
-- TOTAL in this SQL: 80 questions (43 single + 34 fill + 1 multiple +
-- 2 translation), 1 hub, 1 bank. TOTAL paper questions: 80 (all in
-- SQL now).
--
-- ANSWER-KEY COVERAGE: all 62 paper answers read from the paper's PDF
-- p.9 key page (解答卷，rotated, re-read upright — its header is a
-- reused 第一次期中考 form with 期末考 handwritten over it); spelling
-- 1-16 and translation 1-2 are on the same key page; none guessed.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every 文意選填 answer exists
-- in its group option bank; Q61's two answers exist in its options.
-- Semantic spot-checks pass: e.g. Q1 B (signal), Q11 D (too many
-- examples), Q15 A (Has it been photoshopped), Q21 A (going viral),
-- Q24 D (instead), Q26 B (arriving), Q33 D (constantly), Q37 A
-- (concept), Q41 C (obesity), Q45 B (fuel), Q49 D, Q53 A, Q56 C,
-- Q58 D, Q59 C (chart C), Q60 warning/prediction + improvement,
-- Q61 B + D, Q62 a house of cards.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q58/Q59 POINTS are an
-- inference from section totals (see SCORE): VI 10% minus Q60-62's 6%
-- leaves 4% for Q58+Q59. If Wei says they are 1 point each, target
-- becomes 81. (2) Q15 option (A) is printed WITHOUT a question mark
-- ("Has it been photoshopped") while (B)/(C)/(D) all end with "?";
-- kept verbatim. (3) The eponyms passage says "has its origin from
-- Nichola Chauvin", "viewed French superior to all other nations",
-- "the diesel engines is named" and "it is indicated that" — kept
-- verbatim. (4) The white-bear passage says "Being aware to this can
-- make it easier..." — kept verbatim. (5) The fat-cells passage says
-- "human body likes to __42__ for stability" (no article) — kept
-- verbatim. (6) The ZeZe passage says "mental health units from a
-- young age" — kept verbatim. (7) Spelling 5 says "more cheaper
-- models" and spelling 6 says "which is not a Taiwan-based company" —
-- kept verbatim. (8) Q59's four charts use different legend line
-- styles (A: dashed = Usual Max; B/C/D: solid = Usual Max) — kept as
-- printed; answer C verified by day-by-day differences (see IMAGES).
-- (9) Q60-62's paper rule is all-or-nothing per question, but the
-- online scorer grades per blank (see SCORE note). (10) The key page
-- and the blank answer sheet (p.7) reuse a 第一次期中考 form with
-- 期末考 handwritten over the exam name — the answers are this paper's
-- (cross-checked against the exam pages, e.g. Q1-10 match the vocab
-- stems). (11) Translation 1 key gives "is/was" and "left/had left";
-- stored first-listed: "It is reported that the fire left many people
-- homeless, forcing them to stay in temporary shelters for several
-- weeks." Translation 2 key gives "heavy/busy"; stored first-listed:
-- "Having missed the bus, Anna still arrived on time yesterday
-- morning, no matter how heavy the traffic was during rush hour."
-- Alternates are recorded in transcription.md.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$高一 下學期 第三次段考 專屬題庫$r$, $r$明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd$r$, $r$exam$r$, $r${"examHubId": "6c8fccd5-034c-4ee2-97a1-55ee9e8422fd"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd$r$);

-- Exam hub (published, any school, grade 1, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$6c8fccd5-034c-4ee2-97a1-55ee9e8422fd$r$::uuid, $r$高一 下學期 第三次段考$r$, $r$senior$r$, $r$$r$, 1, $r$期末考$r$, 83, NULL, NULL, $r$published$r$, $r$高一 下學期 第三次段考：80 題（單選 43、填空 34、多選 1、翻譯 2），自動計分滿分 83 分，翻譯每題另計 4 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "期末考", "semester": 2, "chapters": ["龍騰版第二冊 U1-U3", "4U 3月號雜誌選文五篇", "單字書 CH.11"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "multiple", "translation"], "difficulty": "normal", "timeLimitSeconds": 4800}$r$::jsonb, $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$6c8fccd5-034c-4ee2-97a1-55ee9e8422fd$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$When the baby pushes the milk bottle away, it's usually a(n) ______ that they are full.$r$, $r$["label", "signal", "outline", "credit"]$r$::jsonb, $r$["signal"]$r$::jsonb, $r$正確答案：(B)signal。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$cc84325fd781209fcd360397c5e9a25f3601b73588b21470e1ff8aab1cf707ca$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cc84325fd781209fcd360397c5e9a25f3601b73588b21470e1ff8aab1cf707ca$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$His passionate speech managed to ______ everyone in the room and no one seemed bored.$r$, $r$["engage", "enforce", "overlook", "promote"]$r$::jsonb, $r$["engage"]$r$::jsonb, $r$正確答案：(A)engage。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$badb6d8f5f72d53aba05143eeca351a01a09d2008e10caf0713b214dd6661c96$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$badb6d8f5f72d53aba05143eeca351a01a09d2008e10caf0713b214dd6661c96$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$She made a ______ impression during her job interview and was given the job in the end.$r$, $r$["harmful", "various", "defensive", "favorable"]$r$::jsonb, $r$["favorable"]$r$::jsonb, $r$正確答案：(D)favorable。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$d36c6d82f6fbe1a0940f9455ae923bf2e923d6219adbe05efb2f0538e17e8756$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d36c6d82f6fbe1a0940f9455ae923bf2e923d6219adbe05efb2f0538e17e8756$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The student found it hard to ______ the urge to check his phone during the heavy lecture.$r$, $r$["grasp", "possess", "resist", "restore"]$r$::jsonb, $r$["resist"]$r$::jsonb, $r$正確答案：(C)resist。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$3d05a9e30ee3a02c22eb541b45e7eaac354f93c9bd27a3d9a99701daf684a10f$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d05a9e30ee3a02c22eb541b45e7eaac354f93c9bd27a3d9a99701daf684a10f$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$His car is still in the driveway, so his neighbor ______ that he hasn't left for work yet.$r$, $r$["assumes", "estimates", "ensures", "imitates"]$r$::jsonb, $r$["assumes"]$r$::jsonb, $r$正確答案：(A)assumes。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$331b972ec4f9c68609215db2ea3974d1e344dc33ac5e602c364f89205de16149$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$331b972ec4f9c68609215db2ea3974d1e344dc33ac5e602c364f89205de16149$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Digital ______ is at growing risk due to online apps collecting your personal data.$r$, $r$["disguise", "violence", "penalty", "privacy"]$r$::jsonb, $r$["privacy"]$r$::jsonb, $r$正確答案：(D)privacy。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$062b7987a2c3e195585bebc7e437df555949652bf30b360eacf5ba79df6c94a2$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$062b7987a2c3e195585bebc7e437df555949652bf30b360eacf5ba79df6c94a2$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The engineer was so busy at work that she can hardly ______ a minute to grab her lunch.$r$, $r$["split", "spare", "dodge", "equip"]$r$::jsonb, $r$["spare"]$r$::jsonb, $r$正確答案：(B)spare。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$aca583b2240b382423e8884451e0a2e231d32c04ca784391233e5d7dfa56c754$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aca583b2240b382423e8884451e0a2e231d32c04ca784391233e5d7dfa56c754$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The director ______ at the actors with his hand, which is a cue for the scene to start.$r$, $r$["resigned", "surrendered", "gestured", "wandered"]$r$::jsonb, $r$["gestured"]$r$::jsonb, $r$正確答案：(C)gestured。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$a3c079731b72df446b993aa4cbbebdd81ada9d8a98b36fbee986180c7da8e919$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a3c079731b72df446b993aa4cbbebdd81ada9d8a98b36fbee986180c7da8e919$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It takes a(n) ______ amount of courage to speak in front of a large crowd since all eyes are on you.$r$, $r$["multiple", "considerable", "habitual", "initial"]$r$::jsonb, $r$["considerable"]$r$::jsonb, $r$正確答案：(B)considerable。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$e0147faa10788322069b72d683046b757fc15a5a7cae2fd121c9062c1f2224bb$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e0147faa10788322069b72d683046b757fc15a5a7cae2fd121c9062c1f2224bb$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Working from home has its benefits but also its ______, such as the challenge of staying focused with home distractions.$r$, $r$["exceptions", "objections", "possessions", "limitations"]$r$::jsonb, $r$["limitations"]$r$::jsonb, $r$正確答案：(D)limitations。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$a33dbad176bcef3613c9c2bb0a22db23e283f925c9f92ade74e85d3b5bc3b6e4$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a33dbad176bcef3613c9c2bb0a22db23e283f925c9f92ade74e85d3b5bc3b6e4$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
Eponyms are words coming from the names of people or a certain thing whose names become associated with a particular object, idea, discovery, action or brand. Obviously, English is very fond of eponyms, as there are __11__ to ignore.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie. Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs. To take pictures of celebrities' secret lives, Paparazzo has to chase them around and shoot photos without the celebrities' knowing. This way of making a living is then called paparazzi. Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used. For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.

Additionally, other commonly-used terms like a chauvinist, diesel engines, silhouettes as well as cardigans are all eponyms that are adopted from people's names. A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel. Likewise, a silhouette is named after the stingy French politician Étienne de Silhouette and cardigans from the British military leader Earl of Cardigan. In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.

Obviously, English is very fond of eponyms, as there are __11__ to ignore.$r$, $r$["numerous examples", "so many examples", "such great examples", "too many examples"]$r$::jsonb, $r$["too many examples"]$r$::jsonb, $r$正確答案：(D)too many examples。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-17"}$r$::jsonb, $r$69eb1b2b42f2f007a5ff377ac9e5c2463060ba0cc0a27268b74d04027af8207e$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$69eb1b2b42f2f007a5ff377ac9e5c2463060ba0cc0a27268b74d04027af8207e$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
Eponyms are words coming from the names of people or a certain thing whose names become associated with a particular object, idea, discovery, action or brand. Obviously, English is very fond of eponyms, as there are __11__ to ignore.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie. Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs. To take pictures of celebrities' secret lives, Paparazzo has to chase them around and shoot photos without the celebrities' knowing. This way of making a living is then called paparazzi. Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used. For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.

Additionally, other commonly-used terms like a chauvinist, diesel engines, silhouettes as well as cardigans are all eponyms that are adopted from people's names. A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel. Likewise, a silhouette is named after the stingy French politician Étienne de Silhouette and cardigans from the British military leader Earl of Cardigan. In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie.$r$, $r$["be derived", "originating", "which come", "dates back"]$r$::jsonb, $r$["originating"]$r$::jsonb, $r$正確答案：(B)originating。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-17"}$r$::jsonb, $r$c84b3e11198f7fbd3025ff994e1649581a2d085ad5ac7f547d0394290551ee25$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c84b3e11198f7fbd3025ff994e1649581a2d085ad5ac7f547d0394290551ee25$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
Eponyms are words coming from the names of people or a certain thing whose names become associated with a particular object, idea, discovery, action or brand. Obviously, English is very fond of eponyms, as there are __11__ to ignore.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie. Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs. To take pictures of celebrities' secret lives, Paparazzo has to chase them around and shoot photos without the celebrities' knowing. This way of making a living is then called paparazzi. Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used. For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.

Additionally, other commonly-used terms like a chauvinist, diesel engines, silhouettes as well as cardigans are all eponyms that are adopted from people's names. A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel. Likewise, a silhouette is named after the stingy French politician Étienne de Silhouette and cardigans from the British military leader Earl of Cardigan. In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.

Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs.$r$, $r$["be featuring", "which features", "featured", "which feature"]$r$::jsonb, $r$["which features"]$r$::jsonb, $r$正確答案：(B)which features。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-17"}$r$::jsonb, $r$685e144f3eb134585ce352bce1c396375821831b04bac6aeba68e5a1b4be4844$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$685e144f3eb134585ce352bce1c396375821831b04bac6aeba68e5a1b4be4844$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
Eponyms are words coming from the names of people or a certain thing whose names become associated with a particular object, idea, discovery, action or brand. Obviously, English is very fond of eponyms, as there are __11__ to ignore.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie. Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs. To take pictures of celebrities' secret lives, Paparazzo has to chase them around and shoot photos without the celebrities' knowing. This way of making a living is then called paparazzi. Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used. For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.

Additionally, other commonly-used terms like a chauvinist, diesel engines, silhouettes as well as cardigans are all eponyms that are adopted from people's names. A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel. Likewise, a silhouette is named after the stingy French politician Étienne de Silhouette and cardigans from the British military leader Earl of Cardigan. In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.

Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used.$r$, $r$["how", "why", "when", "where"]$r$::jsonb, $r$["how"]$r$::jsonb, $r$正確答案：(A)how。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-17"}$r$::jsonb, $r$adafbb6999614162e96ea7f2d4860a3678cc07954f489bbc020394ea7381e6f5$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$adafbb6999614162e96ea7f2d4860a3678cc07954f489bbc020394ea7381e6f5$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
Eponyms are words coming from the names of people or a certain thing whose names become associated with a particular object, idea, discovery, action or brand. Obviously, English is very fond of eponyms, as there are __11__ to ignore.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie. Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs. To take pictures of celebrities' secret lives, Paparazzo has to chase them around and shoot photos without the celebrities' knowing. This way of making a living is then called paparazzi. Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used. For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.

Additionally, other commonly-used terms like a chauvinist, diesel engines, silhouettes as well as cardigans are all eponyms that are adopted from people's names. A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel. Likewise, a silhouette is named after the stingy French politician Étienne de Silhouette and cardigans from the British military leader Earl of Cardigan. In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.

For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.$r$, $r$["Has it been photoshopped", "Do it photoshop?", "Is it photoshopping?", "Is it a photoshop?"]$r$::jsonb, $r$["Has it been photoshopped"]$r$::jsonb, $r$正確答案：(A)Has it been photoshopped。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-17"}$r$::jsonb, $r$764ec88644fb2e993779104645c9419524264da63bdde5204e51f641072cfa5c$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$764ec88644fb2e993779104645c9419524264da63bdde5204e51f641072cfa5c$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
Eponyms are words coming from the names of people or a certain thing whose names become associated with a particular object, idea, discovery, action or brand. Obviously, English is very fond of eponyms, as there are __11__ to ignore.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie. Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs. To take pictures of celebrities' secret lives, Paparazzo has to chase them around and shoot photos without the celebrities' knowing. This way of making a living is then called paparazzi. Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used. For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.

Additionally, other commonly-used terms like a chauvinist, diesel engines, silhouettes as well as cardigans are all eponyms that are adopted from people's names. A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel. Likewise, a silhouette is named after the stingy French politician Étienne de Silhouette and cardigans from the British military leader Earl of Cardigan. In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.

A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel.$r$, $r$["otherwise", "despite", "owing to", "while"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(D)while。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-17"}$r$::jsonb, $r$d10989bae3679282cafa73dc7d5dcfff692b90e33cef28ae164f296cb2cfd11b$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d10989bae3679282cafa73dc7d5dcfff692b90e33cef28ae164f296cb2cfd11b$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-17 題】
Eponyms are words coming from the names of people or a certain thing whose names become associated with a particular object, idea, discovery, action or brand. Obviously, English is very fond of eponyms, as there are __11__ to ignore.

Paparazzi is an eponym __12__ from a character called Paparazzo in an Italian movie. Paparazzo works as a photographer for a tabloid __13__ celebrity gossip and their private affairs. To take pictures of celebrities' secret lives, Paparazzo has to chase them around and shoot photos without the celebrities' knowing. This way of making a living is then called paparazzi. Another example is photoshop, which is initially a software product released by Adobe Inc. but has then been widely used as a verb to describe any image-editing action, no matter __14__ the edition is made or what software is used. For example, seeing a modified selfie, people may very likely ask "__15__?" to suggest that the selfie picture is way too flattering.

Additionally, other commonly-used terms like a chauvinist, diesel engines, silhouettes as well as cardigans are all eponyms that are adopted from people's names. A chauvinist, a term used to describe sexism, has its origin from Nichola Chauvin, a French soldier who glorified Napoleon and viewed French superior to all other nations, __16__ the diesel engines is named to honor its German inventor, Rudolf Diesel. Likewise, a silhouette is named after the stingy French politician Étienne de Silhouette and cardigans from the British military leader Earl of Cardigan. In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.

In this regard, it __17__ that English is a vibrant, innovative language that is open to eponyms.$r$, $r$["indicate", "indicating", "is indicated", "was indicated"]$r$::jsonb, $r$["is indicated"]$r$::jsonb, $r$正確答案：(C)is indicated。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-17"}$r$::jsonb, $r$a75c1710fcf743c86131c9547fc9930481abe332fba8c0f99a12d08d2a19b4ec$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a75c1710fcf743c86131c9547fc9930481abe332fba8c0f99a12d08d2a19b4ec$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world.$r$, $r$["be worth spread", "worthy of spread", "be worthy of note", "worth spreading"]$r$::jsonb, $r$["worth spreading"]$r$::jsonb, $r$正確答案：(D)worth spreading。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$43ad5240c7d5f9a9d5728b07759d48667fd4b81907d9efbd49e71e7d0ff7f500$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$43ad5240c7d5f9a9d5728b07759d48667fd4b81907d9efbd49e71e7d0ff7f500$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

It was not a big success, __19__.$r$, $r$["as a result", "though", "in the long run", "to name just a few"]$r$::jsonb, $r$["though"]$r$::jsonb, $r$正確答案：(B)though。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$66451db4f88d3cc9cfb0653197e90485c9a9e4796a823395ddf7646fa9ed1e73$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$66451db4f88d3cc9cfb0653197e90485c9a9e4796a823395ddf7646fa9ed1e73$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth.$r$, $r$["divided into", "inclusive of", "ranging from", "available in"]$r$::jsonb, $r$["ranging from"]$r$::jsonb, $r$正確答案：(C)ranging from。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$6508b308a7ea9bc075f4d19df7ad003f66fb1ddf7f67a44e7b1e371e4c3c5bca$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6508b308a7ea9bc075f4d19df7ad003f66fb1ddf7f67a44e7b1e371e4c3c5bca$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.$r$, $r$["going viral", "gone viral", "gone with viruses", "to go with viruses"]$r$::jsonb, $r$["going viral"]$r$::jsonb, $r$正確答案：(A)going viral。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$31d290a451883bc54657591917085fffb0fd11903bebef1701206dd2c6ce41f3$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$31d290a451883bc54657591917085fffb0fd11903bebef1701206dd2c6ce41f3$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

__22__ even more people to participate, TED released another platform TEDx in 2009.$r$, $r$["Inviting", "Invited", "To invite", "Having been invited"]$r$::jsonb, $r$["To invite"]$r$::jsonb, $r$正確答案：(C)To invite。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$ed8fe3bd4758c13e40f019843ea10cc3efd6d0d7a70f78d0b148d9ac82666449$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ed8fe3bd4758c13e40f019843ea10cc3efd6d0d7a70f78d0b148d9ac82666449$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.$r$, $r$["whereas", "and", "whether", "on the other hand"]$r$::jsonb, $r$["and"]$r$::jsonb, $r$正確答案：(B)and。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$0cca5486d28fa5c91226eba3ffdce725b0bda12a4a3fd0aa024c0ca0be7aa346$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0cca5486d28fa5c91226eba3ffdce725b0bda12a4a3fd0aa024c0ca0be7aa346$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__.$r$, $r$["however", "as well", "as a consequence", "instead"]$r$::jsonb, $r$["instead"]$r$::jsonb, $r$正確答案：(D)instead。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$c61fdfb3629f30f5150d9973ef0501886d208bcaa29202181ac6316bd9348bdf$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c61fdfb3629f30f5150d9973ef0501886d208bcaa29202181ac6316bd9348bdf$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 18-25 題】
TED Talks, known for its slogan "ideas __18__" and now a global phenomenon, started as a small conference aimed to share great ideas with the whole world. The first TED event held in 1984 brought together experts to give short presentations. It was not a big success, __19__. TED tried again in 1990, and this time it gained more attention.

In 2001, TED was taken over by a British-American media entrepreneur, and TED started to invite numerous speakers in diverse fields __20__ science and technology to art, philosophy and personal growth. In 2006, TED made a significant decision to offer its talks on the Internet for free, which made TED Talks accessible to people from all walks of life, soon leaving the videos __21__.

__22__ even more people to participate, TED released another platform TEDx in 2009. TEDx events are independently arranged but follow the same pattern as the original TED Talks. Schools, universities, and communities can host TEDx events, local speakers are given a chance to share their ideas, __23__ TED's influence is in turn spread to almost every corner of the world.

There are several fun facts about TED Talks. One is that the letter E in its name does not represent education, as most people may assume, but means entertainment __24__. Another is that all the speakers invited are required to finish their talk within eighteen minutes. __25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.

__25__ that many celebrity speakers love to share with the world what they personally care about rather than their sought-after career success, manifesting the inherently liberal mindset of TED Talks.$r$, $r$["The other is", "The others are", "Still another is", "Still others are"]$r$::jsonb, $r$["Still another is"]$r$::jsonb, $r$正確答案：(C)Still another is。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "18-25"}$r$::jsonb, $r$6f1ea5553598b4ce889b9b6c917fbd874346998b4c1ef11d8bbb6fe0395ecb12$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6f1ea5553598b4ce889b9b6c917fbd874346998b4c1ef11d8bbb6fe0395ecb12$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
As a banquet chef preparing a Taiwanese-style banquet—known locally as bān-doh—I embrace both pressure and pride. Upon __26__ at the scene, I began preparing ingredients with my team. __27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.

__28__ by tradition, we design menus that honor symbolism. For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance. A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life. Each dish, rich with meaning, must be plated with care.

As a chef, I take pride in __31__ just the food. We are preserving a tradition that is worth every effort. Though I end the day exhausted, I leave each banquet knowing we've helped create lasting memories. Our dishes leave guests satisfied in both body and __32__.

Upon __26__ at the scene, I began preparing ingredients with my team.$r$, $r$["arrive", "arriving", "arrived", "arrives"]$r$::jsonb, $r$["arriving"]$r$::jsonb, $r$正確答案：(B)arriving。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$220f0bcf05e47c424e5df1908d1bf58c4f0622115ed6a503153782a6fbf3e1e7$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$220f0bcf05e47c424e5df1908d1bf58c4f0622115ed6a503153782a6fbf3e1e7$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
As a banquet chef preparing a Taiwanese-style banquet—known locally as bān-doh—I embrace both pressure and pride. Upon __26__ at the scene, I began preparing ingredients with my team. __27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.

__28__ by tradition, we design menus that honor symbolism. For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance. A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life. Each dish, rich with meaning, must be plated with care.

As a chef, I take pride in __31__ just the food. We are preserving a tradition that is worth every effort. Though I end the day exhausted, I leave each banquet knowing we've helped create lasting memories. Our dishes leave guests satisfied in both body and __32__.

__27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.$r$, $r$["Set", "Sets", "To set", "Setting"]$r$::jsonb, $r$["Setting"]$r$::jsonb, $r$正確答案：(D)Setting。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$c43e6a4a9c7bf0762824e8099c7575ec0a475d3cf30ec2b48afa9698a27b5e8d$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c43e6a4a9c7bf0762824e8099c7575ec0a475d3cf30ec2b48afa9698a27b5e8d$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
As a banquet chef preparing a Taiwanese-style banquet—known locally as bān-doh—I embrace both pressure and pride. Upon __26__ at the scene, I began preparing ingredients with my team. __27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.

__28__ by tradition, we design menus that honor symbolism. For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance. A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life. Each dish, rich with meaning, must be plated with care.

As a chef, I take pride in __31__ just the food. We are preserving a tradition that is worth every effort. Though I end the day exhausted, I leave each banquet knowing we've helped create lasting memories. Our dishes leave guests satisfied in both body and __32__.

__28__ by tradition, we design menus that honor symbolism.$r$, $r$["Guide", "Guides", "Guided", "Guiding"]$r$::jsonb, $r$["Guided"]$r$::jsonb, $r$正確答案：(C)Guided。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$9c2519547fe81a36378295b8907ce60a4ffd073d7bfb6c93af6b33fea2f304ef$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9c2519547fe81a36378295b8907ce60a4ffd073d7bfb6c93af6b33fea2f304ef$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
As a banquet chef preparing a Taiwanese-style banquet—known locally as bān-doh—I embrace both pressure and pride. Upon __26__ at the scene, I began preparing ingredients with my team. __27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.

__28__ by tradition, we design menus that honor symbolism. For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance. A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life. Each dish, rich with meaning, must be plated with care.

As a chef, I take pride in __31__ just the food. We are preserving a tradition that is worth every effort. Though I end the day exhausted, I leave each banquet knowing we've helped create lasting memories. Our dishes leave guests satisfied in both body and __32__.

For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance.$r$, $r$["complete", "raw", "chewy", "overcooked"]$r$::jsonb, $r$["complete"]$r$::jsonb, $r$正確答案：(A)complete。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$2a5879e93000d8756b1bd7715dc5a9131525c7d259f218f5c13bff8ea032be9d$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2a5879e93000d8756b1bd7715dc5a9131525c7d259f218f5c13bff8ea032be9d$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
As a banquet chef preparing a Taiwanese-style banquet—known locally as bān-doh—I embrace both pressure and pride. Upon __26__ at the scene, I began preparing ingredients with my team. __27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.

__28__ by tradition, we design menus that honor symbolism. For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance. A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life. Each dish, rich with meaning, must be plated with care.

As a chef, I take pride in __31__ just the food. We are preserving a tradition that is worth every effort. Though I end the day exhausted, I leave each banquet knowing we've helped create lasting memories. Our dishes leave guests satisfied in both body and __32__.

A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life.$r$, $r$["by", "for", "without", "despite"]$r$::jsonb, $r$["without"]$r$::jsonb, $r$正確答案：(C)without。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$39caa786dbbaf17846667727b6d6fab132cfc235ebe834e610f4b29cb7d812ee$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$39caa786dbbaf17846667727b6d6fab132cfc235ebe834e610f4b29cb7d812ee$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
As a banquet chef preparing a Taiwanese-style banquet—known locally as bān-doh—I embrace both pressure and pride. Upon __26__ at the scene, I began preparing ingredients with my team. __27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.

__28__ by tradition, we design menus that honor symbolism. For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance. A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life. Each dish, rich with meaning, must be plated with care.

As a chef, I take pride in __31__ just the food. We are preserving a tradition that is worth every effort. Though I end the day exhausted, I leave each banquet knowing we've helped create lasting memories. Our dishes leave guests satisfied in both body and __32__.

As a chef, I take pride in __31__ just the food.$r$, $r$["less than", "more than", "no longer", "making use of"]$r$::jsonb, $r$["more than"]$r$::jsonb, $r$正確答案：(B)more than。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$aa2c2161c45e93f97d8fc31fe7ef6e50bc9e62fe1540d447e7370ad05caacce3$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aa2c2161c45e93f97d8fc31fe7ef6e50bc9e62fe1540d447e7370ad05caacce3$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
As a banquet chef preparing a Taiwanese-style banquet—known locally as bān-doh—I embrace both pressure and pride. Upon __26__ at the scene, I began preparing ingredients with my team. __27__ up makeshift kitchens under the red-and-white striped tents, we coordinate our every movement and carefully time each dish.

__28__ by tradition, we design menus that honor symbolism. For example, we ensure a whole steamed fish remains __29__ because a whole fish symbolizes wealth and abundance. A whole chicken is served to symbolize unity, and cooking longevity noodles __30__ cutting them expresses the wish for a long life. Each dish, rich with meaning, must be plated with care.

As a chef, I take pride in __31__ just the food. We are preserving a tradition that is worth every effort. Though I end the day exhausted, I leave each banquet knowing we've helped create lasting memories. Our dishes leave guests satisfied in both body and __32__.

Our dishes leave guests satisfied in both body and __32__.$r$, $r$["grace", "spirit", "attitude", "philosophy"]$r$::jsonb, $r$["spirit"]$r$::jsonb, $r$正確答案：(B)spirit。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$8ea81320cfd5312f2d0dc2551885ccdc0cdd1252f9c8cbef8972073e08146916$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8ea81320cfd5312f2d0dc2551885ccdc0cdd1252f9c8cbef8972073e08146916$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
When you feel worried about something big, trying not to think about it can make it feel even bigger. You might even find yourself thinking about it __33__. This is known as the "white bear problem." A psychologist did an experiment to understand this __34__ better. The result showed that the group who tried to stop the thought ended up thinking about it more later. This happens because of how our minds work. So, what can you do? One helpful __35__ is to shift your attention to something else. Think of something fun to do. For example, keeping your mind busy with __36__ activities that need your focus can really help. Being aware to this can make it easier to deal with unwanted thoughts and feel more peaceful.

You might even find yourself thinking about it ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["constantly"]$r$::jsonb, $r$正確答案：constantly。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["constantly"]}], "wordBank": ["(A) phenomenon", "(B) technique", "(C) engaging", "(D) constantly"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$3fc67237c70e46c04db1da82e3e416c9e03b36c7c41f29f0b672c1bb57335b19$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3fc67237c70e46c04db1da82e3e416c9e03b36c7c41f29f0b672c1bb57335b19$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
When you feel worried about something big, trying not to think about it can make it feel even bigger. You might even find yourself thinking about it __33__. This is known as the "white bear problem." A psychologist did an experiment to understand this __34__ better. The result showed that the group who tried to stop the thought ended up thinking about it more later. This happens because of how our minds work. So, what can you do? One helpful __35__ is to shift your attention to something else. Think of something fun to do. For example, keeping your mind busy with __36__ activities that need your focus can really help. Being aware to this can make it easier to deal with unwanted thoughts and feel more peaceful.

A psychologist did an experiment to understand this ＿＿＿＿ better.$r$, $r$[]$r$::jsonb, $r$["phenomenon"]$r$::jsonb, $r$正確答案：phenomenon。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["phenomenon"]}], "wordBank": ["(A) phenomenon", "(B) technique", "(C) engaging", "(D) constantly"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$8b6bd7b20caa64121d25970334e18aa481e79534b71bda16cf8681208b08c8e8$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8b6bd7b20caa64121d25970334e18aa481e79534b71bda16cf8681208b08c8e8$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
When you feel worried about something big, trying not to think about it can make it feel even bigger. You might even find yourself thinking about it __33__. This is known as the "white bear problem." A psychologist did an experiment to understand this __34__ better. The result showed that the group who tried to stop the thought ended up thinking about it more later. This happens because of how our minds work. So, what can you do? One helpful __35__ is to shift your attention to something else. Think of something fun to do. For example, keeping your mind busy with __36__ activities that need your focus can really help. Being aware to this can make it easier to deal with unwanted thoughts and feel more peaceful.

One helpful ＿＿＿＿ is to shift your attention to something else.$r$, $r$[]$r$::jsonb, $r$["technique"]$r$::jsonb, $r$正確答案：technique。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["technique"]}], "wordBank": ["(A) phenomenon", "(B) technique", "(C) engaging", "(D) constantly"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$b8b089145e4fdc82c7a9d95f3092a759cfd32242bdb37345992ac241a8d33bb5$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b8b089145e4fdc82c7a9d95f3092a759cfd32242bdb37345992ac241a8d33bb5$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
When you feel worried about something big, trying not to think about it can make it feel even bigger. You might even find yourself thinking about it __33__. This is known as the "white bear problem." A psychologist did an experiment to understand this __34__ better. The result showed that the group who tried to stop the thought ended up thinking about it more later. This happens because of how our minds work. So, what can you do? One helpful __35__ is to shift your attention to something else. Think of something fun to do. For example, keeping your mind busy with __36__ activities that need your focus can really help. Being aware to this can make it easier to deal with unwanted thoughts and feel more peaceful.

For example, keeping your mind busy with ＿＿＿＿ activities that need your focus can really help.$r$, $r$[]$r$::jsonb, $r$["engaging"]$r$::jsonb, $r$正確答案：engaging。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["engaging"]}], "wordBank": ["(A) phenomenon", "(B) technique", "(C) engaging", "(D) constantly"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$ad4efdd53de9a0b90d43f8a7580cb18555bab71657382db4a6d8f736522a6545$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ad4efdd53de9a0b90d43f8a7580cb18555bab71657382db4a6d8f736522a6545$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
Friedensreich Hundertwasser is a famous painter known for his creative works. He was born in Vienna in 1928 and had a difficult childhood because of Nazi Germany. These early experiences had a big effect on his art __37__. For example, he was very fond of nature and strongly __38__ the use of straight lines in art and buildings, calling them unnatural.

Hundertwasser introduced the idea of five "skins" that connect people to the world around them. He saw the Earth as the __39__ layer, showing how important it is to live in peace with nature. One of his most famous creations is the Hundertwasserhaus in Vienna. This building is full of bright colors and wavy lines. Trees even grow inside, with __40__ and branches reaching out. Seeing it feels like stepping into a colorful dream.

These early experiences had a big effect on his art ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["concept"]$r$::jsonb, $r$正確答案：concept。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["concept"]}], "wordBank": ["(A) concept", "(B) opposed", "(C) limbs", "(D) outer"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$d06eaf792260aef9b397f3c4d64ea45abf4291cf36953f324b074e484c244cfb$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d06eaf792260aef9b397f3c4d64ea45abf4291cf36953f324b074e484c244cfb$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
Friedensreich Hundertwasser is a famous painter known for his creative works. He was born in Vienna in 1928 and had a difficult childhood because of Nazi Germany. These early experiences had a big effect on his art __37__. For example, he was very fond of nature and strongly __38__ the use of straight lines in art and buildings, calling them unnatural.

Hundertwasser introduced the idea of five "skins" that connect people to the world around them. He saw the Earth as the __39__ layer, showing how important it is to live in peace with nature. One of his most famous creations is the Hundertwasserhaus in Vienna. This building is full of bright colors and wavy lines. Trees even grow inside, with __40__ and branches reaching out. Seeing it feels like stepping into a colorful dream.

For example, he was very fond of nature and strongly ＿＿＿＿ the use of straight lines in art and buildings, calling them unnatural.$r$, $r$[]$r$::jsonb, $r$["opposed"]$r$::jsonb, $r$正確答案：opposed。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["opposed"]}], "wordBank": ["(A) concept", "(B) opposed", "(C) limbs", "(D) outer"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$972523fc9ea29d7440c75871330a73e30b01704ae088d8039fd0fa8770c85a81$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$972523fc9ea29d7440c75871330a73e30b01704ae088d8039fd0fa8770c85a81$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
Friedensreich Hundertwasser is a famous painter known for his creative works. He was born in Vienna in 1928 and had a difficult childhood because of Nazi Germany. These early experiences had a big effect on his art __37__. For example, he was very fond of nature and strongly __38__ the use of straight lines in art and buildings, calling them unnatural.

Hundertwasser introduced the idea of five "skins" that connect people to the world around them. He saw the Earth as the __39__ layer, showing how important it is to live in peace with nature. One of his most famous creations is the Hundertwasserhaus in Vienna. This building is full of bright colors and wavy lines. Trees even grow inside, with __40__ and branches reaching out. Seeing it feels like stepping into a colorful dream.

He saw the Earth as the ＿＿＿＿ layer, showing how important it is to live in peace with nature.$r$, $r$[]$r$::jsonb, $r$["outer"]$r$::jsonb, $r$正確答案：outer。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["outer"]}], "wordBank": ["(A) concept", "(B) opposed", "(C) limbs", "(D) outer"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$d61c27877a170446e79487c05d33f942a427b7b3e1f95a50afd65d44f1a1c1ec$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d61c27877a170446e79487c05d33f942a427b7b3e1f95a50afd65d44f1a1c1ec$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-40 題】
Friedensreich Hundertwasser is a famous painter known for his creative works. He was born in Vienna in 1928 and had a difficult childhood because of Nazi Germany. These early experiences had a big effect on his art __37__. For example, he was very fond of nature and strongly __38__ the use of straight lines in art and buildings, calling them unnatural.

Hundertwasser introduced the idea of five "skins" that connect people to the world around them. He saw the Earth as the __39__ layer, showing how important it is to live in peace with nature. One of his most famous creations is the Hundertwasserhaus in Vienna. This building is full of bright colors and wavy lines. Trees even grow inside, with __40__ and branches reaching out. Seeing it feels like stepping into a colorful dream.

Trees even grow inside, with ＿＿＿＿ and branches reaching out.$r$, $r$[]$r$::jsonb, $r$["limbs"]$r$::jsonb, $r$正確答案：limbs。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["limbs"]}], "wordBank": ["(A) concept", "(B) opposed", "(C) limbs", "(D) outer"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$9d0d3168d167aa01376e166452e9ee5d83c3ad87ce5e52bb4b566c5ddeb9a45c$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9d0d3168d167aa01376e166452e9ee5d83c3ad87ce5e52bb4b566c5ddeb9a45c$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Scientific findings indicate that fat cells might have a kind of "memory" of being overweight. That is to say, fat cells can remember __41__. When people get heavier, fat cells get bigger and there are more of them. Even after losing weight, the number of fat cells stays the same, they just get smaller. In other words, human body likes to __42__ for stability, and resist big changes. Also, when someone gains weight, their body can change in ways that help it store more fat. Understanding how fat cells work helps __43__ why it's hard to deal with being overweight. It also shows that we need help in different ways, like getting medical advice from doctors and taking care of our feelings. This can help with both the __44__ and mental health.

That is to say, fat cells can remember ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["obesity"]$r$::jsonb, $r$正確答案：obesity。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["obesity"]}], "wordBank": ["(A) strive", "(B) clarify", "(C) obesity", "(D) physical"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$f76114ae7631338dc8bfa4cac11f4ae5d45af74491f08fa43c3e32e45afc3bc8$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f76114ae7631338dc8bfa4cac11f4ae5d45af74491f08fa43c3e32e45afc3bc8$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Scientific findings indicate that fat cells might have a kind of "memory" of being overweight. That is to say, fat cells can remember __41__. When people get heavier, fat cells get bigger and there are more of them. Even after losing weight, the number of fat cells stays the same, they just get smaller. In other words, human body likes to __42__ for stability, and resist big changes. Also, when someone gains weight, their body can change in ways that help it store more fat. Understanding how fat cells work helps __43__ why it's hard to deal with being overweight. It also shows that we need help in different ways, like getting medical advice from doctors and taking care of our feelings. This can help with both the __44__ and mental health.

In other words, human body likes to ＿＿＿＿ for stability, and resist big changes.$r$, $r$[]$r$::jsonb, $r$["strive"]$r$::jsonb, $r$正確答案：strive。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["strive"]}], "wordBank": ["(A) strive", "(B) clarify", "(C) obesity", "(D) physical"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$9ef9254f7170da319588e268f06ba5a804078a39c9088f32281c8a33f2c265da$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9ef9254f7170da319588e268f06ba5a804078a39c9088f32281c8a33f2c265da$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Scientific findings indicate that fat cells might have a kind of "memory" of being overweight. That is to say, fat cells can remember __41__. When people get heavier, fat cells get bigger and there are more of them. Even after losing weight, the number of fat cells stays the same, they just get smaller. In other words, human body likes to __42__ for stability, and resist big changes. Also, when someone gains weight, their body can change in ways that help it store more fat. Understanding how fat cells work helps __43__ why it's hard to deal with being overweight. It also shows that we need help in different ways, like getting medical advice from doctors and taking care of our feelings. This can help with both the __44__ and mental health.

Understanding how fat cells work helps ＿＿＿＿ why it's hard to deal with being overweight.$r$, $r$[]$r$::jsonb, $r$["clarify"]$r$::jsonb, $r$正確答案：clarify。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["clarify"]}], "wordBank": ["(A) strive", "(B) clarify", "(C) obesity", "(D) physical"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$2e4a4aad2b58fbe05066e34c447942c71a026e864b76d9ad6699916735bb2d12$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2e4a4aad2b58fbe05066e34c447942c71a026e864b76d9ad6699916735bb2d12$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 41-44 題】
Scientific findings indicate that fat cells might have a kind of "memory" of being overweight. That is to say, fat cells can remember __41__. When people get heavier, fat cells get bigger and there are more of them. Even after losing weight, the number of fat cells stays the same, they just get smaller. In other words, human body likes to __42__ for stability, and resist big changes. Also, when someone gains weight, their body can change in ways that help it store more fat. Understanding how fat cells work helps __43__ why it's hard to deal with being overweight. It also shows that we need help in different ways, like getting medical advice from doctors and taking care of our feelings. This can help with both the __44__ and mental health.

This can help with both the ＿＿＿＿ and mental health.$r$, $r$[]$r$::jsonb, $r$["physical"]$r$::jsonb, $r$正確答案：physical。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["physical"]}], "wordBank": ["(A) strive", "(B) clarify", "(C) obesity", "(D) physical"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$0a4f9cab519856949005d82a1bb7b8e52d3d000ff42a9f023193bf473c1d8bb2$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a4f9cab519856949005d82a1bb7b8e52d3d000ff42a9f023193bf473c1d8bb2$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists created AlgaeWave, a new system that uses traffic noise to help tiny water plants called microalgae grow faster. These plants use light and carbon dioxide to make useful things for __45__ and medicine. AlgaeWave boxes next to roads collect and increase noise. This makes the microalgae in tubes vibrate, helping them grow quicker. __46__ older methods, AlgaeWave shows better results. Tests show it can make 30% more plant material and save 27% on costs. Furthermore, a 100-meter system can produce a lot of plant material and oxygen every year. It also helps __47__ pollution by taking in carbon dioxide and noise. __48__ this, the AlgaeWave team plans to work with businesses and farmers to improve this method and use it in buildings and cities later. AlgaeWave offers a promising new approach to modern life.

These plants use light and carbon dioxide to make useful things for ＿＿＿＿ and medicine.$r$, $r$[]$r$::jsonb, $r$["fuel"]$r$::jsonb, $r$正確答案：fuel。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["fuel"]}], "wordBank": ["(A) reduce", "(B) fuel", "(C) on top of", "(D) compared to"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$50160a75e543f750511a9ad6d3d23dc00af691ec142aa6fdadc950ea7f77c644$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$50160a75e543f750511a9ad6d3d23dc00af691ec142aa6fdadc950ea7f77c644$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists created AlgaeWave, a new system that uses traffic noise to help tiny water plants called microalgae grow faster. These plants use light and carbon dioxide to make useful things for __45__ and medicine. AlgaeWave boxes next to roads collect and increase noise. This makes the microalgae in tubes vibrate, helping them grow quicker. __46__ older methods, AlgaeWave shows better results. Tests show it can make 30% more plant material and save 27% on costs. Furthermore, a 100-meter system can produce a lot of plant material and oxygen every year. It also helps __47__ pollution by taking in carbon dioxide and noise. __48__ this, the AlgaeWave team plans to work with businesses and farmers to improve this method and use it in buildings and cities later. AlgaeWave offers a promising new approach to modern life.

＿＿＿＿ older methods, AlgaeWave shows better results.$r$, $r$[]$r$::jsonb, $r$["compared to"]$r$::jsonb, $r$正確答案：compared to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["compared to"]}], "wordBank": ["(A) reduce", "(B) fuel", "(C) on top of", "(D) compared to"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$c875ec4dda79c7f0e85380ec647495557b4b839eea306e3ce241721da93820e1$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c875ec4dda79c7f0e85380ec647495557b4b839eea306e3ce241721da93820e1$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists created AlgaeWave, a new system that uses traffic noise to help tiny water plants called microalgae grow faster. These plants use light and carbon dioxide to make useful things for __45__ and medicine. AlgaeWave boxes next to roads collect and increase noise. This makes the microalgae in tubes vibrate, helping them grow quicker. __46__ older methods, AlgaeWave shows better results. Tests show it can make 30% more plant material and save 27% on costs. Furthermore, a 100-meter system can produce a lot of plant material and oxygen every year. It also helps __47__ pollution by taking in carbon dioxide and noise. __48__ this, the AlgaeWave team plans to work with businesses and farmers to improve this method and use it in buildings and cities later. AlgaeWave offers a promising new approach to modern life.

It also helps ＿＿＿＿ pollution by taking in carbon dioxide and noise.$r$, $r$[]$r$::jsonb, $r$["reduce"]$r$::jsonb, $r$正確答案：reduce。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["reduce"]}], "wordBank": ["(A) reduce", "(B) fuel", "(C) on top of", "(D) compared to"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$aecdbdcb7030083a1d0ac87b4328e1d5427c766bd2a8e38c06ea35fd184d5dd9$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aecdbdcb7030083a1d0ac87b4328e1d5427c766bd2a8e38c06ea35fd184d5dd9$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 45-48 題】
Scientists created AlgaeWave, a new system that uses traffic noise to help tiny water plants called microalgae grow faster. These plants use light and carbon dioxide to make useful things for __45__ and medicine. AlgaeWave boxes next to roads collect and increase noise. This makes the microalgae in tubes vibrate, helping them grow quicker. __46__ older methods, AlgaeWave shows better results. Tests show it can make 30% more plant material and save 27% on costs. Furthermore, a 100-meter system can produce a lot of plant material and oxygen every year. It also helps __47__ pollution by taking in carbon dioxide and noise. __48__ this, the AlgaeWave team plans to work with businesses and farmers to improve this method and use it in buildings and cities later. AlgaeWave offers a promising new approach to modern life.

＿＿＿＿ this, the AlgaeWave team plans to work with businesses and farmers to improve this method and use it in buildings and cities later.$r$, $r$[]$r$::jsonb, $r$["on top of"]$r$::jsonb, $r$正確答案：on top of。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["on top of"]}], "wordBank": ["(A) reduce", "(B) fuel", "(C) on top of", "(D) compared to"], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$373290865fdf609fe69f58a63aab63dd4b3a41454c0932e629223691c367e492$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$373290865fdf609fe69f58a63aab63dd4b3a41454c0932e629223691c367e492$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Imagine walking into a store and seeing a product that looks like a luxury item but costs much less. This is "dupe culture," a growing trend that is very popular especially among Gen Z shoppers. Many people want to save money but still desire good-looking products. __49__

Social media platforms like TikTok have helped dupe culture grow. __50__ Viewers who love high-end makeup might be affected and therefore choose cheaper products with similar shades and quality from drugstore brands.

__51__. Like "fast fashion," making lots of cheap products harms the environment by creating waste and pollution when items are thrown away. The quick changes in dupe culture make this problem worse, as people buy new things often and discard old ones quickly. Another problem is how dupe culture affects creativity. When brands mainly copy popular designs, there's less room for new and original ideas. __52__.

Many people want to save money but still desire good-looking products. __49__ Social media platforms like TikTok have helped dupe culture grow.$r$, $r$["While dupe culture makes designer-look items cheaper for many, this trend has some serious downsides.", "This can make fashion less exciting because designers might not take risks or try new approaches.", "In contrast, dupes only copy the style and function of the original item without violating laws.", "Thus, they focus on finding cheaper versions, or \"dupes,\" of expensive products.", "Influencers often highlight more affordable versions of luxury products in the videos or pictures they post to attract buyers with smaller budget."]$r$::jsonb, $r$["Thus, they focus on finding cheaper versions, or \"dupes,\" of expensive products."]$r$::jsonb, $r$正確答案：(D)Thus, they focus on finding cheaper versions, or "dupes," of expensive products.。$r$, $r${"paperNumber": 49, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$679745d706fca690b4d547b07f83bfa1126b2fc574bd411976213546d230a21d$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$679745d706fca690b4d547b07f83bfa1126b2fc574bd411976213546d230a21d$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Imagine walking into a store and seeing a product that looks like a luxury item but costs much less. This is "dupe culture," a growing trend that is very popular especially among Gen Z shoppers. Many people want to save money but still desire good-looking products. __49__

Social media platforms like TikTok have helped dupe culture grow. __50__ Viewers who love high-end makeup might be affected and therefore choose cheaper products with similar shades and quality from drugstore brands.

__51__. Like "fast fashion," making lots of cheap products harms the environment by creating waste and pollution when items are thrown away. The quick changes in dupe culture make this problem worse, as people buy new things often and discard old ones quickly. Another problem is how dupe culture affects creativity. When brands mainly copy popular designs, there's less room for new and original ideas. __52__.

Social media platforms like TikTok have helped dupe culture grow. __50__ Viewers who love high-end makeup might be affected and therefore choose cheaper products with similar shades and quality from drugstore brands.$r$, $r$["While dupe culture makes designer-look items cheaper for many, this trend has some serious downsides.", "This can make fashion less exciting because designers might not take risks or try new approaches.", "In contrast, dupes only copy the style and function of the original item without violating laws.", "Thus, they focus on finding cheaper versions, or \"dupes,\" of expensive products.", "Influencers often highlight more affordable versions of luxury products in the videos or pictures they post to attract buyers with smaller budget."]$r$::jsonb, $r$["Influencers often highlight more affordable versions of luxury products in the videos or pictures they post to attract buyers with smaller budget."]$r$::jsonb, $r$正確答案：(E)Influencers often highlight more affordable versions of luxury products in the videos or pictures they post to attract buyers with smaller budget.。$r$, $r${"paperNumber": 50, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$3e4cff57ffd54305e9dd3f950a5526908146116d54c734e2df031d25fe5e3bd0$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3e4cff57ffd54305e9dd3f950a5526908146116d54c734e2df031d25fe5e3bd0$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Imagine walking into a store and seeing a product that looks like a luxury item but costs much less. This is "dupe culture," a growing trend that is very popular especially among Gen Z shoppers. Many people want to save money but still desire good-looking products. __49__

Social media platforms like TikTok have helped dupe culture grow. __50__ Viewers who love high-end makeup might be affected and therefore choose cheaper products with similar shades and quality from drugstore brands.

__51__. Like "fast fashion," making lots of cheap products harms the environment by creating waste and pollution when items are thrown away. The quick changes in dupe culture make this problem worse, as people buy new things often and discard old ones quickly. Another problem is how dupe culture affects creativity. When brands mainly copy popular designs, there's less room for new and original ideas. __52__.

Viewers who love high-end makeup might be affected and therefore choose cheaper products with similar shades and quality from drugstore brands. __51__ Like "fast fashion," making lots of cheap products harms the environment by creating waste and pollution when items are thrown away.$r$, $r$["While dupe culture makes designer-look items cheaper for many, this trend has some serious downsides.", "This can make fashion less exciting because designers might not take risks or try new approaches.", "In contrast, dupes only copy the style and function of the original item without violating laws.", "Thus, they focus on finding cheaper versions, or \"dupes,\" of expensive products.", "Influencers often highlight more affordable versions of luxury products in the videos or pictures they post to attract buyers with smaller budget."]$r$::jsonb, $r$["While dupe culture makes designer-look items cheaper for many, this trend has some serious downsides."]$r$::jsonb, $r$正確答案：(A)While dupe culture makes designer-look items cheaper for many, this trend has some serious downsides.。$r$, $r${"paperNumber": 51, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$f878753c8093618f0ae097c2597a1f42486a1f7d8ab9a4c71cf676b1b22a6c90$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f878753c8093618f0ae097c2597a1f42486a1f7d8ab9a4c71cf676b1b22a6c90$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Imagine walking into a store and seeing a product that looks like a luxury item but costs much less. This is "dupe culture," a growing trend that is very popular especially among Gen Z shoppers. Many people want to save money but still desire good-looking products. __49__

Social media platforms like TikTok have helped dupe culture grow. __50__ Viewers who love high-end makeup might be affected and therefore choose cheaper products with similar shades and quality from drugstore brands.

__51__. Like "fast fashion," making lots of cheap products harms the environment by creating waste and pollution when items are thrown away. The quick changes in dupe culture make this problem worse, as people buy new things often and discard old ones quickly. Another problem is how dupe culture affects creativity. When brands mainly copy popular designs, there's less room for new and original ideas. __52__.

When brands mainly copy popular designs, there's less room for new and original ideas. __52__.$r$, $r$["While dupe culture makes designer-look items cheaper for many, this trend has some serious downsides.", "This can make fashion less exciting because designers might not take risks or try new approaches.", "In contrast, dupes only copy the style and function of the original item without violating laws.", "Thus, they focus on finding cheaper versions, or \"dupes,\" of expensive products.", "Influencers often highlight more affordable versions of luxury products in the videos or pictures they post to attract buyers with smaller budget."]$r$::jsonb, $r$["This can make fashion less exciting because designers might not take risks or try new approaches."]$r$::jsonb, $r$正確答案：(B)This can make fashion less exciting because designers might not take risks or try new approaches.。$r$, $r${"paperNumber": 52, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "49-52"}$r$::jsonb, $r$5cd7a39ced761b24b576d10eb0222f62de3069d4d105422f47a9fded039c953d$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5cd7a39ced761b24b576d10eb0222f62de3069d4d105422f47a9fded039c953d$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-55 題】
Taiwan, though small, is a land of amazing contrasts, blending old and new seamlessly. You can see ancient temples next to modern buildings like Taipei 101. Furthermore, this mixture of old cooking methods and new eating experiences not only enriches Taiwan's cultural landscape but also shapes its renowned culinary scene. In a 2023 Food Lovers' Index by a UK-based travel firm, Taipei was ranked as the fifth-best foodie city globally.

Taiwan offers a rich cultural experience. Visit Lungshan Temple, a beautiful Buddhist temple in Taipei, or explore the charming mountain towns of Jiufen, known for its old teahouses, and Wulai, famous for hot springs and local culture. Cities also have great shopping, from trendy boutiques to large malls. Further south, Tainan is the island's cultural heart, with old temples and forts, while Kaohsiung blends history with modern art.

Finally, beyond culture, Taiwan is a place for nature lovers. It has over 260 mountain peaks, perfect for hiking through misty forests and tea plantations like those in Mt. Alishan. Taroko National Park offers stunning gorges for explorers. You can also relax with unique wellness treatments like scalp therapies or traditional practices such as the 'bu dong' ritual, which focuses on boosting immunity with special teas. For those interested in local customs, fortune tellers are found on Fortunetelling Street in Taipei.

According to the text, what makes Taiwan's food scene particularly well-known?$r$, $r$["Its blend of ancient cooking skills with modern dining experiences.", "Its special focus on traditional Taiwanese dishes.", "Its wide range of international fast-food choices.", "Its large number of highly-rated restaurants in rural areas."]$r$::jsonb, $r$["Its blend of ancient cooking skills with modern dining experiences."]$r$::jsonb, $r$正確答案：(A)Its blend of ancient cooking skills with modern dining experiences.。$r$, $r${"paperNumber": 53, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "53-55"}$r$::jsonb, $r$55ea8030f71e4ce1c75a46cc5c680ac93af01a893faafdc680041b055023a36f$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$55ea8030f71e4ce1c75a46cc5c680ac93af01a893faafdc680041b055023a36f$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-55 題】
Taiwan, though small, is a land of amazing contrasts, blending old and new seamlessly. You can see ancient temples next to modern buildings like Taipei 101. Furthermore, this mixture of old cooking methods and new eating experiences not only enriches Taiwan's cultural landscape but also shapes its renowned culinary scene. In a 2023 Food Lovers' Index by a UK-based travel firm, Taipei was ranked as the fifth-best foodie city globally.

Taiwan offers a rich cultural experience. Visit Lungshan Temple, a beautiful Buddhist temple in Taipei, or explore the charming mountain towns of Jiufen, known for its old teahouses, and Wulai, famous for hot springs and local culture. Cities also have great shopping, from trendy boutiques to large malls. Further south, Tainan is the island's cultural heart, with old temples and forts, while Kaohsiung blends history with modern art.

Finally, beyond culture, Taiwan is a place for nature lovers. It has over 260 mountain peaks, perfect for hiking through misty forests and tea plantations like those in Mt. Alishan. Taroko National Park offers stunning gorges for explorers. You can also relax with unique wellness treatments like scalp therapies or traditional practices such as the 'bu dong' ritual, which focuses on boosting immunity with special teas. For those interested in local customs, fortune tellers are found on Fortunetelling Street in Taipei.

Based on the text, what may visitors find in Tainan?$r$, $r$["Modern art museums and trendy shopping boutiques.", "Famous hot springs and wellness retreats for people to relax.", "High-tech industries and futuristic architecture.", "Ancient temples, forts, and a strong sense of cultural heritage."]$r$::jsonb, $r$["Ancient temples, forts, and a strong sense of cultural heritage."]$r$::jsonb, $r$正確答案：(D)Ancient temples, forts, and a strong sense of cultural heritage.。$r$, $r${"paperNumber": 54, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "53-55"}$r$::jsonb, $r$17e87f0d9d1ac25a5f513dd9e830b57d958d2aaed5f4fe28e867819b3f84b0fb$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$17e87f0d9d1ac25a5f513dd9e830b57d958d2aaed5f4fe28e867819b3f84b0fb$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-55 題】
Taiwan, though small, is a land of amazing contrasts, blending old and new seamlessly. You can see ancient temples next to modern buildings like Taipei 101. Furthermore, this mixture of old cooking methods and new eating experiences not only enriches Taiwan's cultural landscape but also shapes its renowned culinary scene. In a 2023 Food Lovers' Index by a UK-based travel firm, Taipei was ranked as the fifth-best foodie city globally.

Taiwan offers a rich cultural experience. Visit Lungshan Temple, a beautiful Buddhist temple in Taipei, or explore the charming mountain towns of Jiufen, known for its old teahouses, and Wulai, famous for hot springs and local culture. Cities also have great shopping, from trendy boutiques to large malls. Further south, Tainan is the island's cultural heart, with old temples and forts, while Kaohsiung blends history with modern art.

Finally, beyond culture, Taiwan is a place for nature lovers. It has over 260 mountain peaks, perfect for hiking through misty forests and tea plantations like those in Mt. Alishan. Taroko National Park offers stunning gorges for explorers. You can also relax with unique wellness treatments like scalp therapies or traditional practices such as the 'bu dong' ritual, which focuses on boosting immunity with special teas. For those interested in local customs, fortune tellers are found on Fortunetelling Street in Taipei.

Andy is a Vtuber who loves hiking and camping. Which paragraph offers the most useful information to him?$r$, $r$["Paragraph 1", "Paragraph 2", "Paragraph 3", "None of the paragraphs."]$r$::jsonb, $r$["Paragraph 3"]$r$::jsonb, $r$正確答案：(C)Paragraph 3。$r$, $r${"paperNumber": 55, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "53-55"}$r$::jsonb, $r$2c1fd0b2ba457f40101342e88e5c1d6a19a09c15ccb81d64ac0b80349f4cd6e8$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2c1fd0b2ba457f40101342e88e5c1d6a19a09c15ccb81d64ac0b80349f4cd6e8$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-57 題】
TEDYouth was an event designed to inspire middle and high school students through live speakers and activities. ZeZe Sohawon is a notable speaker who shared her story at TEDxYouth@Brum. Her talk, "My triumph over my mental health struggles," detailed her experiences with autism, a brain condition affecting social and communication skills, and mental health units from a young age. Now 24, ZeZe is a dedicated mental health advocate, having authored a book and received awards for her work. In 2022, she founded Emotion Dysregulation in Autism (EDA), a charity providing emotional management support for young people. She created it because she lacked such support herself when she was younger and felt silenced.

ZeZe's charity offers peer support for autistic young people to improve their recovery and empowerment. She's passionate about transforming services, noting that public misunderstanding of autism and autistic people not understanding themselves are major challenges. ZeZe believes many wait too long for diagnosis and proper support. She emphasizes that autism is simply a "different neurotype." ZeZe wants her story to show how pain can be transformed into sources of strength and direction, inspiring others to find their own purpose from their struggles.

In which of these magazines would you most expect to find this article?$r$, $r$["Next Generation Tech", "Fashion forward Teens", "The Youth Voice of the Year", "Outstanding Young Scientist"]$r$::jsonb, $r$["The Youth Voice of the Year"]$r$::jsonb, $r$正確答案：(C)The Youth Voice of the Year。$r$, $r${"paperNumber": 56, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "56-57"}$r$::jsonb, $r$42a77bf3bbf6245b8bd11b116300b1cbc402c39bafe0d661aea89058fd2b2917$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$42a77bf3bbf6245b8bd11b116300b1cbc402c39bafe0d661aea89058fd2b2917$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 56-57 題】
TEDYouth was an event designed to inspire middle and high school students through live speakers and activities. ZeZe Sohawon is a notable speaker who shared her story at TEDxYouth@Brum. Her talk, "My triumph over my mental health struggles," detailed her experiences with autism, a brain condition affecting social and communication skills, and mental health units from a young age. Now 24, ZeZe is a dedicated mental health advocate, having authored a book and received awards for her work. In 2022, she founded Emotion Dysregulation in Autism (EDA), a charity providing emotional management support for young people. She created it because she lacked such support herself when she was younger and felt silenced.

ZeZe's charity offers peer support for autistic young people to improve their recovery and empowerment. She's passionate about transforming services, noting that public misunderstanding of autism and autistic people not understanding themselves are major challenges. ZeZe believes many wait too long for diagnosis and proper support. She emphasizes that autism is simply a "different neurotype." ZeZe wants her story to show how pain can be transformed into sources of strength and direction, inspiring others to find their own purpose from their struggles.

Based on the text, what is the main goal that ZeZe Sohawon hopes to achieve by sharing her story?$r$, $r$["To encourage others to spend time in mental health centers.", "To silence public misunderstanding and change the stereotype of autism", "To prove that autism is a mental health condition that can be cured.", "To show how pain can be turned into power, inspiring others to do the same."]$r$::jsonb, $r$["To show how pain can be turned into power, inspiring others to do the same."]$r$::jsonb, $r$正確答案：(D)To show how pain can be turned into power, inspiring others to do the same.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "56-57"}$r$::jsonb, $r$3fbaf8613c7c02ce953595525903043bdfaf8d0b54e3f103c9f124a0b95aad31$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3fbaf8613c7c02ce953595525903043bdfaf8d0b54e3f103c9f124a0b95aad31$r$);

-- Q58 (single, 2 pts — section arithmetic, see header)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-62 題】
The changing climate is having a serious effect on global food production, and this could put food security at great risk in the future. In many places, it is becoming harder to grow crops, and weather patterns are less predictable than before. These changes make it more difficult to produce enough food for the world's growing population, which may reach 9.7 billion by 2050.

One major result of climate change is the rise in extreme heat. Heat waves are becoming more common around the world. A heat wave is usually defined as at least five days in a row when the daily high is over 5°C above the normal maximum for that date, based on a 30-year average. These hot conditions can cause heat stress in both plants and animals, often leading to smaller harvests or even crop failure. At the same time, rainfall patterns are changing. Some areas are facing longer dry periods, while others are having stronger storms and more serious floods. In coastal regions, rising sea levels can bring saltwater into farmland, making the soil too salty to grow food.

These problems are already leading to food shortages in some parts of the world. In 2010, strong heat waves caused big crop losses in Russia, Ukraine, and Kazakhstan. As a result, world wheat prices rose by 47% in just a few months. Today, over 820 million people do not have enough food to live healthy lives. Higher prices continue to push many families—especially in poorer areas—into poverty and hunger.

Experts warn that by 2050, we may not be able to grow enough food. Scientists are working hard to improve farming, from developing better crops to protecting farmland from climate threats. But the global food system is starting to look like a house of cards. One sudden shock could cause serious trouble. Feeding everyone is now one of the world's most urgent challenges.

What would be the best title for this passage?$r$, $r$["How Agriculture Leads to Climate Change", "The Growing Dangers of a Changing Climate", "How to Increase Crop Production Under Climate Change", "Climate Change and Its Impact on Global Food Production"]$r$::jsonb, $r$["Climate Change and Its Impact on Global Food Production"]$r$::jsonb, $r$正確答案：(D)Climate Change and Its Impact on Global Food Production。$r$, $r${"paperNumber": 58, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "58-62"}$r$::jsonb, $r$91a729d4626831f974a1d9dd0ff1c6a49d0b3f3c55d317ef095a2479d124a0c8$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$91a729d4626831f974a1d9dd0ff1c6a49d0b3f3c55d317ef095a2479d124a0c8$r$);

-- Q59 (single, 2 pts — section arithmetic, see header)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-62 題】
The changing climate is having a serious effect on global food production, and this could put food security at great risk in the future. In many places, it is becoming harder to grow crops, and weather patterns are less predictable than before. These changes make it more difficult to produce enough food for the world's growing population, which may reach 9.7 billion by 2050.

One major result of climate change is the rise in extreme heat. Heat waves are becoming more common around the world. A heat wave is usually defined as at least five days in a row when the daily high is over 5°C above the normal maximum for that date, based on a 30-year average. These hot conditions can cause heat stress in both plants and animals, often leading to smaller harvests or even crop failure. At the same time, rainfall patterns are changing. Some areas are facing longer dry periods, while others are having stronger storms and more serious floods. In coastal regions, rising sea levels can bring saltwater into farmland, making the soil too salty to grow food.

These problems are already leading to food shortages in some parts of the world. In 2010, strong heat waves caused big crop losses in Russia, Ukraine, and Kazakhstan. As a result, world wheat prices rose by 47% in just a few months. Today, over 820 million people do not have enough food to live healthy lives. Higher prices continue to push many families—especially in poorer areas—into poverty and hunger.

Experts warn that by 2050, we may not be able to grow enough food. Scientists are working hard to improve farming, from developing better crops to protecting farmland from climate threats. But the global food system is starting to look like a house of cards. One sudden shock could cause serious trouble. Feeding everyone is now one of the world's most urgent challenges.

Based on the heat wave definition in the passage, which of the following countries experienced a heat wave?$r$, $r$["A", "B", "C", "D"]$r$::jsonb, $r$["C"]$r$::jsonb, $r$正確答案：(C)C。$r$, $r${"paperNumber": 59, "paper": "明倫高中 113 學年度第 2 學期期末考 一年級英文科試題卷", "source": "minglun-113-2", "group": "58-62", "images": ["/english-1132-final-q59-heatwave-charts.png"]}$r$::jsonb, $r$08a5afd2b36d8a8705c92b003b3626875c951dd1eb5e0a8d79b5919444b764a5$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$08a5afd2b36d8a8705c92b003b3626875c951dd1eb5e0a8d79b5919444b764a5$r$);

-- Q60 (fill, 2 blanks, 2 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 58-62 題】
The changing climate is having a serious effect on global food production, and this could put food security at great risk in the future. In many places, it is becoming harder to grow crops, and weather patterns are less predictable than before. These changes make it more difficult to produce enough food for the world's growing population, which may reach 9.7 billion by 2050.

One major result of climate change is the rise in extreme heat. Heat waves are becoming more common around the world. A heat wave is usually defined as at least five days in a row when the daily high is over 5°C above the normal maximum for that date, based on a 30-year average. These hot conditions can cause heat stress in both plants and animals, often leading to smaller harvests or even crop failure. At the same time, rainfall patterns are changing. Some areas are facing longer dry periods, while others are having stronger storms and more serious floods. In coastal regions, rising sea levels can bring saltwater into farmland, making the soil too salty to grow food.

These problems are already leading to food shortages in some parts of the world. In 2010, strong heat waves caused big crop losses in Russia, Ukraine, and Kazakhstan. As a result, world wheat prices rose by 47% in just a few months. Today, over 820 million people do not have enough food to live healthy lives. Higher prices continue to push many families—especially in poorer areas—into poverty and hunger.

Experts warn that by 2050, we may not be able to grow enough food. Scientists are working hard to improve farming, from developing better crops to protecting farmland from climate threats. But the global food system is starting to look like a house of cards. One sudden shock could cause serious trouble. Feeding everyone is now one of the world's most urgent challenges.

Experts have given a clear ＿＿＿＿ that by 2050, the world may not be able to grow enough food. In response, scientists are working to make ＿＿＿＿ in farming, crop strength, and land protection.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：(1) warning / prediction；(2) improvement。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["warning", "prediction"]}, {"hint": "", "points": 1, "answers": ["improvement"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$5d3a631a72c8f45ac19bddd7e227c122d0148e8af6ebefc6d62023fc035e6be6$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5d3a631a72c8f45ac19bddd7e227c122d0148e8af6ebefc6d62023fc035e6be6$r$);

-- Q61 (multiple, pick 2 of 6, 2 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 58-62 題】
The changing climate is having a serious effect on global food production, and this could put food security at great risk in the future. In many places, it is becoming harder to grow crops, and weather patterns are less predictable than before. These changes make it more difficult to produce enough food for the world's growing population, which may reach 9.7 billion by 2050.

One major result of climate change is the rise in extreme heat. Heat waves are becoming more common around the world. A heat wave is usually defined as at least five days in a row when the daily high is over 5°C above the normal maximum for that date, based on a 30-year average. These hot conditions can cause heat stress in both plants and animals, often leading to smaller harvests or even crop failure. At the same time, rainfall patterns are changing. Some areas are facing longer dry periods, while others are having stronger storms and more serious floods. In coastal regions, rising sea levels can bring saltwater into farmland, making the soil too salty to grow food.

These problems are already leading to food shortages in some parts of the world. In 2010, strong heat waves caused big crop losses in Russia, Ukraine, and Kazakhstan. As a result, world wheat prices rose by 47% in just a few months. Today, over 820 million people do not have enough food to live healthy lives. Higher prices continue to push many families—especially in poorer areas—into poverty and hunger.

Experts warn that by 2050, we may not be able to grow enough food. Scientists are working hard to improve farming, from developing better crops to protecting farmland from climate threats. But the global food system is starting to look like a house of cards. One sudden shock could cause serious trouble. Feeding everyone is now one of the world's most urgent challenges.

Which TWO of the following do we learn from the passage?$r$, $r$["The global population hit 9.7 billion in 2020.", "Saltwater can make farmland useless for growing food.", "Kazakhstan avoided food problems during the 2010 disaster.", "Wheat prices jumped after heat waves hit three countries in 2010.", "Stronger crops and better soil have helped solve the food crisis.", "Over 1 billion people currently suffer from extreme hunger."]$r$::jsonb, $r$["Saltwater can make farmland useless for growing food.", "Wheat prices jumped after heat waves hit three countries in 2010."]$r$::jsonb, $r$正確答案：(B)Saltwater can make farmland useless for growing food.；(D)Wheat prices jumped after heat waves hit three countries in 2010.。$r$, $r${"pickCount": 2, "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$430b06125f21579fda4e86dbc77315d73dbcd1037639bdc1112efa5552bb0810$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$430b06125f21579fda4e86dbc77315d73dbcd1037639bdc1112efa5552bb0810$r$);

-- Q62 (fill, 2 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 58-62 題】
The changing climate is having a serious effect on global food production, and this could put food security at great risk in the future. In many places, it is becoming harder to grow crops, and weather patterns are less predictable than before. These changes make it more difficult to produce enough food for the world's growing population, which may reach 9.7 billion by 2050.

One major result of climate change is the rise in extreme heat. Heat waves are becoming more common around the world. A heat wave is usually defined as at least five days in a row when the daily high is over 5°C above the normal maximum for that date, based on a 30-year average. These hot conditions can cause heat stress in both plants and animals, often leading to smaller harvests or even crop failure. At the same time, rainfall patterns are changing. Some areas are facing longer dry periods, while others are having stronger storms and more serious floods. In coastal regions, rising sea levels can bring saltwater into farmland, making the soil too salty to grow food.

These problems are already leading to food shortages in some parts of the world. In 2010, strong heat waves caused big crop losses in Russia, Ukraine, and Kazakhstan. As a result, world wheat prices rose by 47% in just a few months. Today, over 820 million people do not have enough food to live healthy lives. Higher prices continue to push many families—especially in poorer areas—into poverty and hunger.

Experts warn that by 2050, we may not be able to grow enough food. Scientists are working hard to improve farming, from developing better crops to protecting farmland from climate threats. But the global food system is starting to look like a house of cards. One sudden shock could cause serious trouble. Feeding everyone is now one of the world's most urgent challenges.

Which phrase in the passage carries the meaning of "something that looks strong but is actually weak and can easily fall apart"? ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["a house of cards"]$r$::jsonb, $r$正確答案：a house of cards。$r$, $r${"blanks": [{"hint": "", "points": 2, "answers": ["a house of cards"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$63cb808a60000cebe341405dec6b13d4294dcefcdb07fd9cf75546e204792919$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$63cb808a60000cebe341405dec6b13d4294dcefcdb07fd9cf75546e204792919$r$);

-- Q63 (Spelling 1, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Jack decides not to bury himself in gaming but to seek solutions to the ＿＿＿＿ problems he's having now, such as falling behind academically and lack of social interaction.$r$, $r$[]$r$::jsonb, $r$["existing"]$r$::jsonb, $r$正確答案：existing。$r$, $r${"blanks": [{"hint": "e___ting", "points": 1, "answers": ["existing"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$f716e65846e9e7325031c67029d1fc9e839c21db4bb6ba3c003a9ffb9f82ea41$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f716e65846e9e7325031c67029d1fc9e839c21db4bb6ba3c003a9ffb9f82ea41$r$);

-- Q64 (Spelling 2, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Homeschooling, an ＿＿＿＿ to traditional schooling where parents educate their children at home, seems to become more accepted worldwide.$r$, $r$[]$r$::jsonb, $r$["alternative"]$r$::jsonb, $r$正確答案：alternative。$r$, $r${"blanks": [{"hint": "a___e", "points": 1, "answers": ["alternative"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$71d5b9f63a0d3090a6b73ae5531bc9ddee69b95dd09fdb95684a19c00a56cc34$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$71d5b9f63a0d3090a6b73ae5531bc9ddee69b95dd09fdb95684a19c00a56cc34$r$);

-- Q65 (Spelling 3, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The sparkle in the teenagers' eyes ＿＿＿＿ their excitement toward the biological experiment they're going to perform.$r$, $r$[]$r$::jsonb, $r$["revealed"]$r$::jsonb, $r$正確答案：revealed。$r$, $r${"blanks": [{"hint": "r___led", "points": 1, "answers": ["revealed"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$3b872e75f307bc2b8dd35281578d08b4131134871c76397ee4d43cc4dd1e7696$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3b872e75f307bc2b8dd35281578d08b4131134871c76397ee4d43cc4dd1e7696$r$);

-- Q66 (Spelling 4, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Achu is a renowned Taiwanese content creator of funny animation, who has turned his childhood ＿＿＿＿ toward Doraemon and Japanese manga series into a successful career.$r$, $r$[]$r$::jsonb, $r$["fascination"]$r$::jsonb, $r$正確答案：fascination。$r$, $r${"blanks": [{"hint": "f___n", "points": 1, "answers": ["fascination"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$92702a85d3905acdf547372d961c7033721ca7e2531bb2ce7a6071512bde358b$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$92702a85d3905acdf547372d961c7033721ca7e2531bb2ce7a6071512bde358b$r$);

-- Q67 (Spelling 5, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Electric vehicles have become ＿＿＿＿ affordable in India as more cheaper models have been released to the market.$r$, $r$[]$r$::jsonb, $r$["increasingly"]$r$::jsonb, $r$正確答案：increasingly。$r$, $r${"blanks": [{"hint": "i___gly", "points": 1, "answers": ["increasingly"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$82690342d9cb005a4724b0879992f7c40833e4a917d08c45293fc821824c31d9$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$82690342d9cb005a4724b0879992f7c40833e4a917d08c45293fc821824c31d9$r$);

-- Q68 (Spelling 6, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The fan meeting event was canceled due to fans' boycott against the ＿＿＿＿, which is not a Taiwan-based company and has been found selling tickets for more than their face value.$r$, $r$[]$r$::jsonb, $r$["organizer"]$r$::jsonb, $r$正確答案：organizer。$r$, $r${"blanks": [{"hint": "o___r", "points": 1, "answers": ["organizer"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$7336c4bcf28e88cd0c1e8de7b417a4d0efc59ee021c4c1e3a6216f7d07d52d19$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7336c4bcf28e88cd0c1e8de7b417a4d0efc59ee021c4c1e3a6216f7d07d52d19$r$);

-- Q69 (Spelling 7, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Poor time management and procrastination can barely lay the ＿＿＿＿ you need to achieve success in life.$r$, $r$[]$r$::jsonb, $r$["foundations"]$r$::jsonb, $r$正確答案：foundations。$r$, $r${"blanks": [{"hint": "f___ns", "points": 1, "answers": ["foundations"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$f4b22aa7dd17f9835d2f9ced4cc0995ed78668682e1b5266add6e381ce5bc6af$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f4b22aa7dd17f9835d2f9ced4cc0995ed78668682e1b5266add6e381ce5bc6af$r$);

-- Q70 (Spelling 8, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The chef discarded all the stale seafood because they were below ＿＿＿＿ and could not be served to customers.$r$, $r$[]$r$::jsonb, $r$["standard"]$r$::jsonb, $r$正確答案：standard。$r$, $r${"blanks": [{"hint": "s___d", "points": 1, "answers": ["standard"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$7d3835ef9b42bb2578e0219cc5424598fcc398e9e70b70c29e2c69db909c8398$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7d3835ef9b42bb2578e0219cc5424598fcc398e9e70b70c29e2c69db909c8398$r$);

-- Q71 (Spelling 9, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$A ＿＿＿＿ of hard work and confidence has helped Catherine fulfill her goal of being an airline pilot.$r$, $r$[]$r$::jsonb, $r$["combination"]$r$::jsonb, $r$正確答案：combination。$r$, $r${"blanks": [{"hint": "c___n", "points": 1, "answers": ["combination"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$3d9a46762961aa0185a15014fee0c320f7f7f59728c6ac9047ef0a84c7e6cee4$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d9a46762961aa0185a15014fee0c320f7f7f59728c6ac9047ef0a84c7e6cee4$r$);

-- Q72 (Spelling 10, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$To reduce distraction and improve focus in the classroom, many high schools in America and Europe are ＿＿＿＿ a policy to restrict student cellphone use during school hours.$r$, $r$[]$r$::jsonb, $r$["launching"]$r$::jsonb, $r$正確答案：launching。$r$, $r${"blanks": [{"hint": "l___hing", "points": 1, "answers": ["launching"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$943f22afe5c4184b409e222b3907dd6cee2001bd1ae446ec251c8c4d01208e84$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$943f22afe5c4184b409e222b3907dd6cee2001bd1ae446ec251c8c4d01208e84$r$);

-- Q73 (Spelling 11, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Her ＿＿＿＿ of getting the job was high because she had the right skills and performed well during the interview.$r$, $r$[]$r$::jsonb, $r$["expectation"]$r$::jsonb, $r$正確答案：expectation。$r$, $r${"blanks": [{"hint": "e___n", "points": 1, "answers": ["expectation"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$6afd672e7ff4a373c518b58ed2a01036eb7c45ce631a92cac2b5e91b3095575f$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6afd672e7ff4a373c518b58ed2a01036eb7c45ce631a92cac2b5e91b3095575f$r$);

-- Q74 (Spelling 12, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$She managed to ＿＿＿＿ her time during the flight by reading a novel and listening to calming music through headphones.$r$, $r$[]$r$::jsonb, $r$["occupy"]$r$::jsonb, $r$正確答案：occupy。$r$, $r${"blanks": [{"hint": "o___y", "points": 1, "answers": ["occupy"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$df59dfe4f1b99e5fe800cd905802480c33e1cc5f68b1b3d0e35678ddeeac3d2f$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$df59dfe4f1b99e5fe800cd905802480c33e1cc5f68b1b3d0e35678ddeeac3d2f$r$);

-- Q75 (Spelling 13, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Anderson's ＿＿＿＿ about space and stars inspired him to study astronomy at university and become a scientist.$r$, $r$[]$r$::jsonb, $r$["curiosity"]$r$::jsonb, $r$正確答案：curiosity。$r$, $r${"blanks": [{"hint": "c___y", "points": 1, "answers": ["curiosity"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$86fcf106a9104a768fe5b28470f9d2b89fb535f97c35f082e9a7743726af4fb3$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$86fcf106a9104a768fe5b28470f9d2b89fb535f97c35f082e9a7743726af4fb3$r$);

-- Q76 (Spelling 14, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The dog looked ＿＿＿＿ at first, but it turned out to be very friendly once we got closer and gave it some food.$r$, $r$[]$r$::jsonb, $r$["fierce"]$r$::jsonb, $r$正確答案：fierce。$r$, $r${"blanks": [{"hint": "f___e", "points": 1, "answers": ["fierce"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$88bd96c9d528c83d0ff8d4b20aa093287d576a820d346c993f6afe135af61607$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$88bd96c9d528c83d0ff8d4b20aa093287d576a820d346c993f6afe135af61607$r$);

-- Q77 (Spelling 15, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Although the movie was entertaining, I preferred the ＿＿＿＿ book because it offered more detailed character development and a deeper emotional connection to the story.$r$, $r$[]$r$::jsonb, $r$["original"]$r$::jsonb, $r$正確答案：original。$r$, $r${"blanks": [{"hint": "o___l", "points": 1, "answers": ["original"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$4e48d8dde39597f111262bf6c3b6b54ca08b89fafd6900e8f39d5cd410f0dc70$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e48d8dde39597f111262bf6c3b6b54ca08b89fafd6900e8f39d5cd410f0dc70$r$);

-- Q78 (Spelling 16, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The government urged citizens to ＿＿＿＿ with health officials by following safety guidelines, wearing masks, and staying home during the peak of the pandemic.$r$, $r$[]$r$::jsonb, $r$["cooperate"]$r$::jsonb, $r$正確答案：cooperate。$r$, $r${"blanks": [{"hint": "c___e", "points": 1, "answers": ["cooperate"]}], "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$84205f0d7b769d75b1887211659ce605db428a4cd91bf98929bbd6d3b7e8444a$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$84205f0d7b769d75b1887211659ce605db428a4cd91bf98929bbd6d3b7e8444a$r$);

-- Q79 (Translation 1)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$據報導這場火災使得很多人無家可歸，迫使他們必須在臨時庇護所待上幾週 (It .........that S left........., Ving.........)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$It is reported that the fire left many people homeless, forcing them to stay in temporary shelters for several weeks.$r$, $r${"referenceAnswer": "It is reported that the fire left many people homeless, forcing them to stay in temporary shelters for several weeks.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$a720709abba4779d0d45beea958ba0ec79dd5e3792a42b9e3961508c7127ddc2$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a720709abba4779d0d45beea958ba0ec79dd5e3792a42b9e3961508c7127ddc2$r$);

-- Q80 (Translation 2)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U1-U3；4U 3月號雜誌選文五篇＋單字書 CH.11$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$儘管已經錯過公車，Anna 昨天早上還是準時抵達，無論在尖峰時刻的交通有多繁忙。(Having Vp.p........., S+V........., no matter.........)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Having missed the bus, Anna still arrived on time yesterday morning, no matter how heavy the traffic was during rush hour.$r$, $r${"referenceAnswer": "Having missed the bus, Anna still arrived on time yesterday morning, no matter how heavy the traffic was during rush hour.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高一 下學期 第三次段考"}$r$::jsonb, $r$9d4ee38f353262742df74a4339625652a74394f67877323b34b160cc5d8b0015$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9d4ee38f353262742df74a4339625652a74394f67877323b34b160cc5d8b0015$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cc84325fd781209fcd360397c5e9a25f3601b73588b21470e1ff8aab1cf707ca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$badb6d8f5f72d53aba05143eeca351a01a09d2008e10caf0713b214dd6661c96$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d36c6d82f6fbe1a0940f9455ae923bf2e923d6219adbe05efb2f0538e17e8756$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d05a9e30ee3a02c22eb541b45e7eaac354f93c9bd27a3d9a99701daf684a10f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$331b972ec4f9c68609215db2ea3974d1e344dc33ac5e602c364f89205de16149$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$062b7987a2c3e195585bebc7e437df555949652bf30b360eacf5ba79df6c94a2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aca583b2240b382423e8884451e0a2e231d32c04ca784391233e5d7dfa56c754$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a3c079731b72df446b993aa4cbbebdd81ada9d8a98b36fbee986180c7da8e919$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e0147faa10788322069b72d683046b757fc15a5a7cae2fd121c9062c1f2224bb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a33dbad176bcef3613c9c2bb0a22db23e283f925c9f92ade74e85d3b5bc3b6e4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$69eb1b2b42f2f007a5ff377ac9e5c2463060ba0cc0a27268b74d04027af8207e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c84b3e11198f7fbd3025ff994e1649581a2d085ad5ac7f547d0394290551ee25$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$685e144f3eb134585ce352bce1c396375821831b04bac6aeba68e5a1b4be4844$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$adafbb6999614162e96ea7f2d4860a3678cc07954f489bbc020394ea7381e6f5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$764ec88644fb2e993779104645c9419524264da63bdde5204e51f641072cfa5c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d10989bae3679282cafa73dc7d5dcfff692b90e33cef28ae164f296cb2cfd11b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a75c1710fcf743c86131c9547fc9930481abe332fba8c0f99a12d08d2a19b4ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$43ad5240c7d5f9a9d5728b07759d48667fd4b81907d9efbd49e71e7d0ff7f500$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$66451db4f88d3cc9cfb0653197e90485c9a9e4796a823395ddf7646fa9ed1e73$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6508b308a7ea9bc075f4d19df7ad003f66fb1ddf7f67a44e7b1e371e4c3c5bca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$31d290a451883bc54657591917085fffb0fd11903bebef1701206dd2c6ce41f3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ed8fe3bd4758c13e40f019843ea10cc3efd6d0d7a70f78d0b148d9ac82666449$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0cca5486d28fa5c91226eba3ffdce725b0bda12a4a3fd0aa024c0ca0be7aa346$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c61fdfb3629f30f5150d9973ef0501886d208bcaa29202181ac6316bd9348bdf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6f1ea5553598b4ce889b9b6c917fbd874346998b4c1ef11d8bbb6fe0395ecb12$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$220f0bcf05e47c424e5df1908d1bf58c4f0622115ed6a503153782a6fbf3e1e7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c43e6a4a9c7bf0762824e8099c7575ec0a475d3cf30ec2b48afa9698a27b5e8d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9c2519547fe81a36378295b8907ce60a4ffd073d7bfb6c93af6b33fea2f304ef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2a5879e93000d8756b1bd7715dc5a9131525c7d259f218f5c13bff8ea032be9d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$39caa786dbbaf17846667727b6d6fab132cfc235ebe834e610f4b29cb7d812ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aa2c2161c45e93f97d8fc31fe7ef6e50bc9e62fe1540d447e7370ad05caacce3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8ea81320cfd5312f2d0dc2551885ccdc0cdd1252f9c8cbef8972073e08146916$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3fc67237c70e46c04db1da82e3e416c9e03b36c7c41f29f0b672c1bb57335b19$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8b6bd7b20caa64121d25970334e18aa481e79534b71bda16cf8681208b08c8e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b8b089145e4fdc82c7a9d95f3092a759cfd32242bdb37345992ac241a8d33bb5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ad4efdd53de9a0b90d43f8a7580cb18555bab71657382db4a6d8f736522a6545$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d06eaf792260aef9b397f3c4d64ea45abf4291cf36953f324b074e484c244cfb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$972523fc9ea29d7440c75871330a73e30b01704ae088d8039fd0fa8770c85a81$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d61c27877a170446e79487c05d33f942a427b7b3e1f95a50afd65d44f1a1c1ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9d0d3168d167aa01376e166452e9ee5d83c3ad87ce5e52bb4b566c5ddeb9a45c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f76114ae7631338dc8bfa4cac11f4ae5d45af74491f08fa43c3e32e45afc3bc8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9ef9254f7170da319588e268f06ba5a804078a39c9088f32281c8a33f2c265da$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2e4a4aad2b58fbe05066e34c447942c71a026e864b76d9ad6699916735bb2d12$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a4f9cab519856949005d82a1bb7b8e52d3d000ff42a9f023193bf473c1d8bb2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$50160a75e543f750511a9ad6d3d23dc00af691ec142aa6fdadc950ea7f77c644$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c875ec4dda79c7f0e85380ec647495557b4b839eea306e3ce241721da93820e1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aecdbdcb7030083a1d0ac87b4328e1d5427c766bd2a8e38c06ea35fd184d5dd9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$373290865fdf609fe69f58a63aab63dd4b3a41454c0932e629223691c367e492$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$679745d706fca690b4d547b07f83bfa1126b2fc574bd411976213546d230a21d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3e4cff57ffd54305e9dd3f950a5526908146116d54c734e2df031d25fe5e3bd0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f878753c8093618f0ae097c2597a1f42486a1f7d8ab9a4c71cf676b1b22a6c90$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5cd7a39ced761b24b576d10eb0222f62de3069d4d105422f47a9fded039c953d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$55ea8030f71e4ce1c75a46cc5c680ac93af01a893faafdc680041b055023a36f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$17e87f0d9d1ac25a5f513dd9e830b57d958d2aaed5f4fe28e867819b3f84b0fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2c1fd0b2ba457f40101342e88e5c1d6a19a09c15ccb81d64ac0b80349f4cd6e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42a77bf3bbf6245b8bd11b116300b1cbc402c39bafe0d661aea89058fd2b2917$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3fbaf8613c7c02ce953595525903043bdfaf8d0b54e3f103c9f124a0b95aad31$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$91a729d4626831f974a1d9dd0ff1c6a49d0b3f3c55d317ef095a2479d124a0c8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$08a5afd2b36d8a8705c92b003b3626875c951dd1eb5e0a8d79b5919444b764a5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5d3a631a72c8f45ac19bddd7e227c122d0148e8af6ebefc6d62023fc035e6be6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$430b06125f21579fda4e86dbc77315d73dbcd1037639bdc1112efa5552bb0810$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$63cb808a60000cebe341405dec6b13d4294dcefcdb07fd9cf75546e204792919$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f716e65846e9e7325031c67029d1fc9e839c21db4bb6ba3c003a9ffb9f82ea41$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$71d5b9f63a0d3090a6b73ae5531bc9ddee69b95dd09fdb95684a19c00a56cc34$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3b872e75f307bc2b8dd35281578d08b4131134871c76397ee4d43cc4dd1e7696$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$92702a85d3905acdf547372d961c7033721ca7e2531bb2ce7a6071512bde358b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$82690342d9cb005a4724b0879992f7c40833e4a917d08c45293fc821824c31d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7336c4bcf28e88cd0c1e8de7b417a4d0efc59ee021c4c1e3a6216f7d07d52d19$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f4b22aa7dd17f9835d2f9ced4cc0995ed78668682e1b5266add6e381ce5bc6af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7d3835ef9b42bb2578e0219cc5424598fcc398e9e70b70c29e2c69db909c8398$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d9a46762961aa0185a15014fee0c320f7f7f59728c6ac9047ef0a84c7e6cee4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$943f22afe5c4184b409e222b3907dd6cee2001bd1ae446ec251c8c4d01208e84$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6afd672e7ff4a373c518b58ed2a01036eb7c45ce631a92cac2b5e91b3095575f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$df59dfe4f1b99e5fe800cd905802480c33e1cc5f68b1b3d0e35678ddeeac3d2f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$86fcf106a9104a768fe5b28470f9d2b89fb535f97c35f082e9a7743726af4fb3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$88bd96c9d528c83d0ff8d4b20aa093287d576a820d346c993f6afe135af61607$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e48d8dde39597f111262bf6c3b6b54ca08b89fafd6900e8f39d5cd410f0dc70$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$84205f0d7b769d75b1887211659ce605db428a4cd91bf98929bbd6d3b7e8444a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a720709abba4779d0d45beea958ba0ec79dd5e3792a42b9e3961508c7127ddc2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$922cea5b-8766-48fd-a5e5-affff3fa6f5c$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:6c8fccd5-034c-4ee2-97a1-55ee9e8422fd", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9d4ee38f353262742df74a4339625652a74394f67877323b34b160cc5d8b0015$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cc84325fd781209fcd360397c5e9a25f3601b73588b21470e1ff8aab1cf707ca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$badb6d8f5f72d53aba05143eeca351a01a09d2008e10caf0713b214dd6661c96$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d36c6d82f6fbe1a0940f9455ae923bf2e923d6219adbe05efb2f0538e17e8756$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d05a9e30ee3a02c22eb541b45e7eaac354f93c9bd27a3d9a99701daf684a10f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$331b972ec4f9c68609215db2ea3974d1e344dc33ac5e602c364f89205de16149$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$062b7987a2c3e195585bebc7e437df555949652bf30b360eacf5ba79df6c94a2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aca583b2240b382423e8884451e0a2e231d32c04ca784391233e5d7dfa56c754$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a3c079731b72df446b993aa4cbbebdd81ada9d8a98b36fbee986180c7da8e919$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e0147faa10788322069b72d683046b757fc15a5a7cae2fd121c9062c1f2224bb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a33dbad176bcef3613c9c2bb0a22db23e283f925c9f92ade74e85d3b5bc3b6e4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$69eb1b2b42f2f007a5ff377ac9e5c2463060ba0cc0a27268b74d04027af8207e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c84b3e11198f7fbd3025ff994e1649581a2d085ad5ac7f547d0394290551ee25$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$685e144f3eb134585ce352bce1c396375821831b04bac6aeba68e5a1b4be4844$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$adafbb6999614162e96ea7f2d4860a3678cc07954f489bbc020394ea7381e6f5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$764ec88644fb2e993779104645c9419524264da63bdde5204e51f641072cfa5c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d10989bae3679282cafa73dc7d5dcfff692b90e33cef28ae164f296cb2cfd11b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a75c1710fcf743c86131c9547fc9930481abe332fba8c0f99a12d08d2a19b4ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$43ad5240c7d5f9a9d5728b07759d48667fd4b81907d9efbd49e71e7d0ff7f500$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$66451db4f88d3cc9cfb0653197e90485c9a9e4796a823395ddf7646fa9ed1e73$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6508b308a7ea9bc075f4d19df7ad003f66fb1ddf7f67a44e7b1e371e4c3c5bca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$31d290a451883bc54657591917085fffb0fd11903bebef1701206dd2c6ce41f3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ed8fe3bd4758c13e40f019843ea10cc3efd6d0d7a70f78d0b148d9ac82666449$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0cca5486d28fa5c91226eba3ffdce725b0bda12a4a3fd0aa024c0ca0be7aa346$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c61fdfb3629f30f5150d9973ef0501886d208bcaa29202181ac6316bd9348bdf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6f1ea5553598b4ce889b9b6c917fbd874346998b4c1ef11d8bbb6fe0395ecb12$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$220f0bcf05e47c424e5df1908d1bf58c4f0622115ed6a503153782a6fbf3e1e7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c43e6a4a9c7bf0762824e8099c7575ec0a475d3cf30ec2b48afa9698a27b5e8d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9c2519547fe81a36378295b8907ce60a4ffd073d7bfb6c93af6b33fea2f304ef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2a5879e93000d8756b1bd7715dc5a9131525c7d259f218f5c13bff8ea032be9d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$39caa786dbbaf17846667727b6d6fab132cfc235ebe834e610f4b29cb7d812ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aa2c2161c45e93f97d8fc31fe7ef6e50bc9e62fe1540d447e7370ad05caacce3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8ea81320cfd5312f2d0dc2551885ccdc0cdd1252f9c8cbef8972073e08146916$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3fc67237c70e46c04db1da82e3e416c9e03b36c7c41f29f0b672c1bb57335b19$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8b6bd7b20caa64121d25970334e18aa481e79534b71bda16cf8681208b08c8e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b8b089145e4fdc82c7a9d95f3092a759cfd32242bdb37345992ac241a8d33bb5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ad4efdd53de9a0b90d43f8a7580cb18555bab71657382db4a6d8f736522a6545$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d06eaf792260aef9b397f3c4d64ea45abf4291cf36953f324b074e484c244cfb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$972523fc9ea29d7440c75871330a73e30b01704ae088d8039fd0fa8770c85a81$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d61c27877a170446e79487c05d33f942a427b7b3e1f95a50afd65d44f1a1c1ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9d0d3168d167aa01376e166452e9ee5d83c3ad87ce5e52bb4b566c5ddeb9a45c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f76114ae7631338dc8bfa4cac11f4ae5d45af74491f08fa43c3e32e45afc3bc8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9ef9254f7170da319588e268f06ba5a804078a39c9088f32281c8a33f2c265da$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2e4a4aad2b58fbe05066e34c447942c71a026e864b76d9ad6699916735bb2d12$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a4f9cab519856949005d82a1bb7b8e52d3d000ff42a9f023193bf473c1d8bb2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$50160a75e543f750511a9ad6d3d23dc00af691ec142aa6fdadc950ea7f77c644$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c875ec4dda79c7f0e85380ec647495557b4b839eea306e3ce241721da93820e1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aecdbdcb7030083a1d0ac87b4328e1d5427c766bd2a8e38c06ea35fd184d5dd9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$373290865fdf609fe69f58a63aab63dd4b3a41454c0932e629223691c367e492$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$679745d706fca690b4d547b07f83bfa1126b2fc574bd411976213546d230a21d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3e4cff57ffd54305e9dd3f950a5526908146116d54c734e2df031d25fe5e3bd0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f878753c8093618f0ae097c2597a1f42486a1f7d8ab9a4c71cf676b1b22a6c90$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5cd7a39ced761b24b576d10eb0222f62de3069d4d105422f47a9fded039c953d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$55ea8030f71e4ce1c75a46cc5c680ac93af01a893faafdc680041b055023a36f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$17e87f0d9d1ac25a5f513dd9e830b57d958d2aaed5f4fe28e867819b3f84b0fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2c1fd0b2ba457f40101342e88e5c1d6a19a09c15ccb81d64ac0b80349f4cd6e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42a77bf3bbf6245b8bd11b116300b1cbc402c39bafe0d661aea89058fd2b2917$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3fbaf8613c7c02ce953595525903043bdfaf8d0b54e3f103c9f124a0b95aad31$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$91a729d4626831f974a1d9dd0ff1c6a49d0b3f3c55d317ef095a2479d124a0c8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$08a5afd2b36d8a8705c92b003b3626875c951dd1eb5e0a8d79b5919444b764a5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5d3a631a72c8f45ac19bddd7e227c122d0148e8af6ebefc6d62023fc035e6be6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$430b06125f21579fda4e86dbc77315d73dbcd1037639bdc1112efa5552bb0810$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$63cb808a60000cebe341405dec6b13d4294dcefcdb07fd9cf75546e204792919$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f716e65846e9e7325031c67029d1fc9e839c21db4bb6ba3c003a9ffb9f82ea41$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$71d5b9f63a0d3090a6b73ae5531bc9ddee69b95dd09fdb95684a19c00a56cc34$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3b872e75f307bc2b8dd35281578d08b4131134871c76397ee4d43cc4dd1e7696$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$92702a85d3905acdf547372d961c7033721ca7e2531bb2ce7a6071512bde358b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$82690342d9cb005a4724b0879992f7c40833e4a917d08c45293fc821824c31d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 68, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7336c4bcf28e88cd0c1e8de7b417a4d0efc59ee021c4c1e3a6216f7d07d52d19$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 69, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f4b22aa7dd17f9835d2f9ced4cc0995ed78668682e1b5266add6e381ce5bc6af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 70, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7d3835ef9b42bb2578e0219cc5424598fcc398e9e70b70c29e2c69db909c8398$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 71, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d9a46762961aa0185a15014fee0c320f7f7f59728c6ac9047ef0a84c7e6cee4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 72, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$943f22afe5c4184b409e222b3907dd6cee2001bd1ae446ec251c8c4d01208e84$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 73, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6afd672e7ff4a373c518b58ed2a01036eb7c45ce631a92cac2b5e91b3095575f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 74, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$df59dfe4f1b99e5fe800cd905802480c33e1cc5f68b1b3d0e35678ddeeac3d2f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 75, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$86fcf106a9104a768fe5b28470f9d2b89fb535f97c35f082e9a7743726af4fb3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 76, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$88bd96c9d528c83d0ff8d4b20aa093287d576a820d346c993f6afe135af61607$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 77, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e48d8dde39597f111262bf6c3b6b54ca08b89fafd6900e8f39d5cd410f0dc70$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 78, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$84205f0d7b769d75b1887211659ce605db428a4cd91bf98929bbd6d3b7e8444a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 79, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a720709abba4779d0d45beea958ba0ec79dd5e3792a42b9e3961508c7127ddc2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 期末考 英文$r$, $r${"paperNumber": 80, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9d4ee38f353262742df74a4339625652a74394f67877323b34b160cc5d8b0015$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
