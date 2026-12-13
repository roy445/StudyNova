-- 明倫高中 112-1 期末考 英文（二年級）：80 題（單選 54 + 填空 26），段考衝刺題庫。
-- Source: Wei's own paper (臺北市立明倫高中 112 學年度 第 1 學期 期末考 二年級
-- 英文科試題卷，適用班級 201-215；範圍：龍騰 B3L7-R3/A11+11, 12, 1 單字書
-- L4U1-U4；試題卷 pp.1-4 + 標準答案表 p.5；PDF p.6 為空白掃描頁）。題目、選項
-- 與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目；答案取自試卷
-- 標準答案表（見下 ANSWER-KEY COVERAGE）。解析僅為最簡事實：正確選項的字母與
-- 其選項原文，不做推論、不寫分析。
--
-- GRADE + SEMESTER: 二年級 (grade 2) + 第1學期 (first semester), both read
-- from the paper header. Grade IS stored in this SQL (formal_scope.grade +
-- bank grade "2"). Semester IS stored in this SQL as formal_scope
-- "semester": 1 (1 = 上學期, 2 = 下學期; decided 2026-12-12 — formalScope
-- is jsonb, no migration needed, and /exam-hubs/available already returns
-- formalScope; do NOT use questionBanks.semester). Semester is also
-- recorded in the working notes and transcription JSONs (provenance).
--
-- TITLE: "高二 上學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期 第{N}次段考,
-- N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次). This replaces the earlier
-- "one meaningful English name" rule; the old title "Mazu Pilgrimage" is retired.
-- The Mazu pilgrimage cloze (Q11-20) opens the cloze section and is the first
-- extended passage students meet; it is also the most distinctive topic in the
-- paper (Taiwanese cultural heritage, UNESCO-recognized).
--
-- SCORE: 1 point per auto-scored question (parent decision 2026-12-12):
-- 54 single-choice + 26 fill = 80 questions, target_score = 80. The paper's
-- own percentages (vocab 10 + cloze 37.5 + blank-filling 32.5 + discourse
-- 13.5 + reading 6.5 = 100) do not map to uniform integer points per
-- question, so no percentage conversion is attempted. Nothing converts to
-- any other scale, no band / TOEIC / 學測 conversion, no fake content.
-- NOTE on the paper's printed subtotal: the 文意選填 header prints
-- "每題 1.25 分，共 32.25 分", but the section has 26 blanks and
-- 26 x 1.25 = 32.5, which is what makes the paper total 100 (with 32.25 the
-- total would be 99.75). The printed "32.25" is a school typo; the
-- transcription keeps it verbatim in transcription.md and uses 32.5 only
-- in this arithmetic note. It does not affect the SQL scoring.
--
-- Q35 DUAL-ANSWER (Wei 2026-12-12 決定「AC都給對」): the printed key table
-- says Q35 = "AC" (verified at 300 dpi), but Q35 is a 4-option cloze
-- question — (A) once (B) in the meantime (C) while (D) since — so "AC" is
-- a key-table misprint, NOT a transcription error. Wei decided BOTH A and C
-- count as correct. Q35 is stored as type "single" (the student picks ONE
-- option), answer = ["once", "while"], 1 pt, exactly per
-- ~/workspace/proactivity/english-question-types-format.md §4. It is the
-- 54th single-choice question (created_at offset 34, i.e. N-1 in paper
-- order). Q35 stem (for reference): "Elephants are forced into a life of
-- slavery __35__ they are tamed." (group 31-40, Thailand elephants).
-- NOTE: the format doc §4 example shows metadata paperNumber "0168"; this
-- migration uses "112-1" (year-semester form, consistent with §§1-3) for all
-- new items (Q35 + Q41-66). No code reads these fields; provenance only.
--
-- FILL Q41-66 (26, 文意選填）: format doc §2 verbatim — stem blank written
-- as 4 x U+FF3F, options [], answer = [key_text], metadata.blanks =
-- [{hint "", points 1, answers [key_text]}], 1 pt each. No letter hints
-- appear on this paper, so hint is "" throughout. Each stem has exactly one
-- blank. Key letters (bank) — 41 B devastating / 42 E manufacturing /
-- 43 AD regulation / 44 A responsible / 45 BC discarding / 46 E boasts /
-- 47 AC originated / 48 AD immigrants / 49 A digested / 50 D nutrients /
-- 51 C peculiar / 52 D alternating / 53 A collectively / 54 E sophisticated /
-- 55 E prior to / 56 C complicated / 57 AB resemble / 58 AB grown in number /
-- 59 AD identical / 60 D misleading / 61 AE authentic / 62 E identify /
-- 63 BC investigation / 64 E disputed / 65 AB variation / 66 A colonial.
--
-- HELD: none. All 80 questions are in this SQL. No multi-select, matching or
-- translation questions exist in this paper (counts 0). No image questions
-- exist in this paper (count 0).
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure.
-- No image files to upload.
--
-- TIMING: each question's created_at is now() + ((N-1) * interval '1 second')
-- with N = paper question number (Q1 -> 0 ... Q80 -> 79): unique across all
-- 80, in paper order. now() is constant inside one transaction, so without
-- the offset all rows would tie and ORDER BY created_at (the
-- /exam-hubs/:id/questions endpoint) could return them out of paper order.
-- (The earlier 53-question build used packed offsets 0-52; the full
-- 80-question build renumbers to N-1 so the new items' offsets 34 / 40-65
-- stay unique — Q35 offset 34 would otherwise collide with Q36's old
-- offset, and Q41-52 with Q67-78's old offsets.)
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role='owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164/0165.
--
-- COUNT RECONCILIATION (verified against the scanned paper, pp.1-5):
--   Q1-10 Vocabulary: 10; Q11-40 Cloze: 30 (11-20 Mazu 10 / 21-30 body
--     language 10 / 31-40 Thailand elephants 10); Q41-66 文意選填
--     (blank-filling, shared option bank): 26 (41-45 fast fashion 5 /
--     46-51 Christmas 6 / 52-54 checkers & chess 3 / 55-57 scones 3 /
--     58-63 online scams 6 / 64-66 french fries 3; each Q41-66 fill
--     carries metadata.wordBank, the bank's printed option list, display
--     only; Wei 2026-12-12); Q67-75 篇章結構
--     (discourse, 5 options): 9 (67-69 clocks 3 / 70-72 Strasbourg 3 /
--     73-75 Zeigarnik effect 3); Q76-80 Reading Comprehension: 5
--     (76-77 ikebana 2 / 78-80 cardiovascular imaging 3).
--   SQL: 80 questions (54 single-choice: Q1-40 incl. Q35 dual-answer +
--   Q67-80; 26 fill: Q41-66), 1 hub, 1 bank.
--   TOTAL transcribed: 80 questions (Q1-80, all of them — the paper has
--   no Part II / written section; its five sections sum to 100 points).
--
-- ANSWER-KEY COVERAGE: Q1-80 read from the paper's printed 標準答案表 (PDF
-- p.5, 臺北市立明倫高中 112學年度 第1學期 第01次 期末考 2年級(英文)標準答案表,
-- 列印日期 2024/1/19, 報表編號 E001); every letter checked against its
-- question's options, every blank-filling key checked against its bank.
-- LOW-CONFIDENCE / UNCERTAIN: none. Q35 was the only uncertain item and is
-- resolved by Wei's AC decision (see above). Everything else: no uncertain
-- readings; every stem/option/answer was re-read from the rendered pages,
-- including the 300-dpi rotated key page.
--
-- PAPER QUIRKS KEPT VERBATIM (the paper's own wording/typos, not fixed):
--   - Section numbers on the paper skip: I 單字, II 克漏字, IV 文意選填,
--     IV 篇章結構 (a second "IV"), VI 閱讀測驗 — there is no III or V.
--   - Q14: "they take apart in the journey" (paper's typo for "take part").
--   - Q15: "The exact date of the pilgrimage, __15__ from year to year,
--     are determined by casting two half-moon-shaped blocks."
--   - Cloze (C) opens "Dated back to 15th century" and writes "rocks" for
--     the chess rooks; the Christmas passage writes "birds that eats" and
--     "the tree to which it attached"; the fries passage writes "This __65__
--     of french fries serve a big portion". All kept as printed.
--   - Scope line prints "龍騰 B3L7-R3/A11+11, 12, 1" — the "A11+11" is
--     as printed (odd, possibly a typo); kept verbatim, flagged here.
--   - Curly quotes normalized to straight " (same as 0164); blanks are
--     written __N__; double hyphens "--" kept as printed.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$高二 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692$r$, $r$exam$r$, $r${"examHubId": "ece4fb63-9579-4aad-818e-5e2ccdcf8692"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692$r$);

-- Exam hub (published, any school, grade 2, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$ece4fb63-9579-4aad-818e-5e2ccdcf8692$r$::uuid, $r$高二 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 2, $r$期末考$r$, 80, NULL, NULL, $r$published$r$, $r$高二 上學期 第三次段考：80 題（單選 54 題、填空 26 題），每題 1 分，滿分 80 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "semester": 1, "subject": "英文", "examNumber": "期末考", "chapters": ["龍騰 B3L7-R3/A11+11, 12, 1", "單字書 L4U1-U4"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 4800}$r$::jsonb, $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$ece4fb63-9579-4aad-818e-5e2ccdcf8692$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$His lawyers have decided not to ___ with the case and accepted the ruling.$r$, $r$["proceed", "renew", "adopt", "injure"]$r$::jsonb, $r$["proceed"]$r$::jsonb, $r$正確答案：(A)proceed。$r$, $r${"paperNumber": 1, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$8f4088f5b9aa66d597a50141b2fd0170e8d84313dbc6811e33a5b1b3fa7b8a3d$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8f4088f5b9aa66d597a50141b2fd0170e8d84313dbc6811e33a5b1b3fa7b8a3d$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The police believe he is the thief, but all the evidence suggests ___.$r$, $r$["nevertheless", "moreover", "instead", "otherwise"]$r$::jsonb, $r$["otherwise"]$r$::jsonb, $r$正確答案：(D)otherwise。$r$, $r${"paperNumber": 2, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$cc32adfaa885b5125d8d8a0120e89310522302124c2fad049b7480793b79a390$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cc32adfaa885b5125d8d8a0120e89310522302124c2fad049b7480793b79a390$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$For a second I thought he was being serious, but then he ___ at me.$r$, $r$["seized", "winked", "clawed", "knelt"]$r$::jsonb, $r$["winked"]$r$::jsonb, $r$正確答案：(B)winked。$r$, $r${"paperNumber": 3, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$bf5c82ba2d905728b62790fcdaa19b1815d35aacef800d4ec2313973a4f4f21c$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bf5c82ba2d905728b62790fcdaa19b1815d35aacef800d4ec2313973a4f4f21c$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Corn tortillas can be cut into strips, fried until golden, and ___ with salt - voila!$r$, $r$["crunched", "shaved", "sprinkled", "milled"]$r$::jsonb, $r$["sprinkled"]$r$::jsonb, $r$正確答案：(C)sprinkled。$r$, $r${"paperNumber": 4, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$de0a217e3cc1a9ea1a8a4a36d8f1f89e32e17bb5c34456fa340c7a98c658b8cb$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de0a217e3cc1a9ea1a8a4a36d8f1f89e32e17bb5c34456fa340c7a98c658b8cb$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The ___ presents a challenge as a new building type that did not exist in traditional architecture of the region.$r$, $r$["conference", "aquarium", "memorial", "skyscraper"]$r$::jsonb, $r$["skyscraper"]$r$::jsonb, $r$正確答案：(D)skyscraper。$r$, $r${"paperNumber": 5, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$949202bd70872f75211ec7c488a56a12021453106cd154ca01ec3d23c6a53924$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$949202bd70872f75211ec7c488a56a12021453106cd154ca01ec3d23c6a53924$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Public ___ about the disease is still a cause for concern. It's time to raise the awareness of it.$r$, $r$["ignorance", "impression", "reflection", "assurance"]$r$::jsonb, $r$["ignorance"]$r$::jsonb, $r$正確答案：(A)ignorance。$r$, $r${"paperNumber": 6, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$bd926ff1be5645cd9fda49126077512425f51e3ebc96199ed399d0bb1f89d7c4$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bd926ff1be5645cd9fda49126077512425f51e3ebc96199ed399d0bb1f89d7c4$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The Senator ___ questions about his relationship with the actress.$r$, $r$["associated", "dodged", "defended", "published"]$r$::jsonb, $r$["dodged"]$r$::jsonb, $r$正確答案：(B)dodged。$r$, $r${"paperNumber": 7, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$e6cb8aa995a52cca3e36af4dd6a8a3e4b623054f2ee06e9175a6d293cadbbc76$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e6cb8aa995a52cca3e36af4dd6a8a3e4b623054f2ee06e9175a6d293cadbbc76$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$They had a bitter ___ over some money three years ago and they haven't spoken to each other ever since.$r$, $r$["frustration", "quarrel", "postage", "involvement"]$r$::jsonb, $r$["quarrel"]$r$::jsonb, $r$正確答案：(B)quarrel。$r$, $r${"paperNumber": 8, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$27c0e5b8e669cd95c920664c2b2805c91b39360b4b3d453daff440fe45d737ea$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$27c0e5b8e669cd95c920664c2b2805c91b39360b4b3d453daff440fe45d737ea$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$He was killed by the driver of a stolen car who was being hotly ___ by the police.$r$, $r$["declared", "stabbed", "analyzed", "pursued"]$r$::jsonb, $r$["pursued"]$r$::jsonb, $r$正確答案：(D)pursued。$r$, $r${"paperNumber": 9, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$6791f8b21f0d7ef77fb74aa0b13f09b3a6d45c7e9432586c5b971f2a74f2d8ad$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6791f8b21f0d7ef77fb74aa0b13f09b3a6d45c7e9432586c5b971f2a74f2d8ad$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$This bread is completely free from artificial ___.$r$, $r$["preservatives", "riddles", "hawks", "devices"]$r$::jsonb, $r$["preservatives"]$r$::jsonb, $r$正確答案：(A)preservatives。$r$, $r${"paperNumber": 10, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0"}$r$::jsonb, $r$ceccfe3b7799eb8d363d80c3c0883688ef6d1c53c7f0d6f7eed5100138a47a78$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ceccfe3b7799eb8d363d80c3c0883688ef6d1c53c7f0d6f7eed5100138a47a78$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event.$r$, $r$["those people", "those that", "those", "those who"]$r$::jsonb, $r$["those who"]$r$::jsonb, $r$正確答案：(D)those who。$r$, $r${"paperNumber": 11, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$297f2051f523f35d0c138c51a9fffd7e58821beef399f1ea1c936ede594d8233$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$297f2051f523f35d0c138c51a9fffd7e58821beef399f1ea1c936ede594d8233$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival.$r$, $r$["attracted", "has attracted", "had attracted", "was attracted"]$r$::jsonb, $r$["has attracted"]$r$::jsonb, $r$正確答案：(B)has attracted。$r$, $r${"paperNumber": 12, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$7670728809c97dbf5a133ad0044f2b99a45af0ae1b2bb6879998cd50ac4a8d0b$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7670728809c97dbf5a133ad0044f2b99a45af0ae1b2bb6879998cd50ac4a8d0b$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen.$r$, $r$["exaggeration", "interaction", "determination", "significance"]$r$::jsonb, $r$["exaggeration"]$r$::jsonb, $r$正確答案：(A)exaggeration。$r$, $r${"paperNumber": 13, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$29bfecc9da2dbc0a3aa21095e040f9cfefa9d6937f64379a1b01503623ad9f46$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$29bfecc9da2dbc0a3aa21095e040f9cfefa9d6937f64379a1b01503623ad9f46$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan.$r$, $r$["until", "when", "after", "as soon as"]$r$::jsonb, $r$["until"]$r$::jsonb, $r$正確答案：(A)until。$r$, $r${"paperNumber": 14, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$1643c2cb2912db47ac0d7331ff31fd0a2da256bf30877a9ed273d6e5144b3bad$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1643c2cb2912db47ac0d7331ff31fd0a2da256bf30877a9ed273d6e5144b3bad$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks.$r$, $r$["varied", "varying", "varies", "had varied"]$r$::jsonb, $r$["varying"]$r$::jsonb, $r$正確答案：(B)varying。$r$, $r${"paperNumber": 15, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$611a56d43e0de96ea3078d003798efa6f7f31040aadd9adbcd31a48fc5073271$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$611a56d43e0de96ea3078d003798efa6f7f31040aadd9adbcd31a48fc5073271$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days.$r$, $r$["over", "when", "at", "on"]$r$::jsonb, $r$["over"]$r$::jsonb, $r$正確答案：(A)over。$r$, $r${"paperNumber": 16, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$b665e62be0c567a2ad8af8da23353ff8c150a6c12e04af39d4c2b52d947db2e2$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b665e62be0c567a2ad8af8da23353ff8c150a6c12e04af39d4c2b52d947db2e2$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

Along the route, people show their devotion to the goddess by offering free food or __17__.$r$, $r$["accommodations", "accommodating", "accommodated", "accommodates"]$r$::jsonb, $r$["accommodations"]$r$::jsonb, $r$正確答案：(A)accommodations。$r$, $r${"paperNumber": 17, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$da518ee54521bd1bf6fb4b14497e5ff1fbad41a42ebd017d5f0891bfeb0dfc93$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$da518ee54521bd1bf6fb4b14497e5ff1fbad41a42ebd017d5f0891bfeb0dfc93$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing.$r$, $r$["that", "what", "in which", "which"]$r$::jsonb, $r$["which"]$r$::jsonb, $r$正確答案：(D)which。$r$, $r${"paperNumber": 18, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$b045c66f0bcf5fcb51caf15b707ad527810ebf6e91ecb838ec9ab80a7c4ee8bd$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b045c66f0bcf5fcb51caf15b707ad527810ebf6e91ecb838ec9ab80a7c4ee8bd$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air.$r$, $r$["while", "for", "once", "though"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(A)while。$r$, $r${"paperNumber": 19, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$1cd9a28ac86fe95205e74cafc12ca6b340f2e55adeee0fe3f1025ccaf2f831b8$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1cd9a28ac86fe95205e74cafc12ca6b340f2e55adeee0fe3f1025ccaf2f831b8$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Decades ago, UNESCO has recognized Mazu beliefs and customs as a protected living culture. That's why __11__ want to experience Taiwan's cultural heritage should join this fabulous event. Over the years, the Mazu pilgrimage __12__ all manner of people--young and old, male or female to participate in this unique festival. It's no __13__ to say that this festival is the wildest and grandest birthday party people have ever seen. People can't understand how marvelous this is __14__ they take apart in the journey over 300 kilometers in central Taiwan. The exact date of the pilgrimage, __15__ from year to year, are determined by casting two half-moon-shaped blocks. The pilgrims will set out from Zhenlan Temple on foot and pay a visit to 100 temples __16__ the course of nine days. Along the route, people show their devotion to the goddess by offering free food or __17__. Wherever the sedan chair, __18__ carries Mazu, goes people will lie face down on the pavement to receive her blessing. Throngs of people crowd the streets, __19__ the explosive sounds of drums, horns and firecrackers pierce the air. All of these __20__ the festive atmosphere in this event.

All of these __20__ the festive atmosphere in this event.$r$, $r$["set out", "result from", "have roots in", "contribute to"]$r$::jsonb, $r$["contribute to"]$r$::jsonb, $r$正確答案：(D)contribute to。$r$, $r${"paperNumber": 20, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "11-20"}$r$::jsonb, $r$8809f9cdc0176db3222c04cb4a05f7f95b6e3ef6b752a78bf3a83098c97fc63b$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8809f9cdc0176db3222c04cb4a05f7f95b6e3ef6b752a78bf3a83098c97fc63b$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

The theory __21__ spoken words account for only seven percent of communication may surprise lots of people.$r$, $r$["which", "of which", "in which", "that"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(D)that。$r$, $r${"paperNumber": 21, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$cb311f907e1d74729e676999e3e03ec22547516c900091fd4ef79bc37b773118$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb311f907e1d74729e676999e3e03ec22547516c900091fd4ef79bc37b773118$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies.$r$, $r$["by", "with", "within", "between"]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：(B)with。$r$, $r${"paperNumber": 22, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$a0e2e5bda8bfbcec94e4f137a96330fb398072b8e039e97a4569382ee378a1dc$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a0e2e5bda8bfbcec94e4f137a96330fb398072b8e039e97a4569382ee378a1dc$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

Therefore, it is important to understand body language and then __23__ others' messages.$r$, $r$["demonstrate", "interpret", "determine", "exhibit"]$r$::jsonb, $r$["interpret"]$r$::jsonb, $r$正確答案：(B)interpret。$r$, $r${"paperNumber": 23, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$0d7d909199887d3764d0699870de6215d2faf01fc0d2aed0c6e5676687325132$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0d7d909199887d3764d0699870de6215d2faf01fc0d2aed0c6e5676687325132$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

The prime example is that we can't help __24__ our faces when we are telling a lie.$r$, $r$["scratch", "to scratch", "scratching", "scratched"]$r$::jsonb, $r$["scratching"]$r$::jsonb, $r$正確答案：(C)scratching。$r$, $r${"paperNumber": 24, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$63b64a3ac1c2d983120192cbc70548cd8e5fa5d63824b91d18fd1f8428d75ff0$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$63b64a3ac1c2d983120192cbc70548cd8e5fa5d63824b91d18fd1f8428d75ff0$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection.$r$, $r$["who", "for whom", "whom", "that"]$r$::jsonb, $r$["for whom"]$r$::jsonb, $r$正確答案：(B)for whom。$r$, $r${"paperNumber": 25, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$bac22e9ef112efccfd32111d39eeb809393baa291f548ff775bd0996edc1573b$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bac22e9ef112efccfd32111d39eeb809393baa291f548ff775bd0996edc1573b$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

__26__, their eyes give their secrets away.$r$, $r$["What's more", "In contrast", "On average", "Under such circumstances"]$r$::jsonb, $r$["Under such circumstances"]$r$::jsonb, $r$正確答案：(D)Under such circumstances。$r$, $r${"paperNumber": 26, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$47f9a7362c4b32e3c95134dbd412fed9e1854740706b567a19cd7b6aea4b8ab2$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$47f9a7362c4b32e3c95134dbd412fed9e1854740706b567a19cd7b6aea4b8ab2$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

Initially, they may glance __27__ the person from a distance and for just slightly longer than normal.$r$, $r$["on", "by", "at", "with"]$r$::jsonb, $r$["at"]$r$::jsonb, $r$正確答案：(C)at。$r$, $r${"paperNumber": 27, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$39a5888668eac3447594e1731ce28e83214b98f93e6fe81def8522f0b4327ef1$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$39a5888668eac3447594e1731ce28e83214b98f93e6fe81def8522f0b4327ef1$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

Afterward, they will rest their eyes on him or her again for a __28__ longer period.$r$, $r$["even", "more", "little", "less"]$r$::jsonb, $r$["even"]$r$::jsonb, $r$正確答案：(A)even。$r$, $r${"paperNumber": 28, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$6241461be6472e03afe38e0c598a78c687c8218095eb50a8d3c2140be7e988fe$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6241461be6472e03afe38e0c598a78c687c8218095eb50a8d3c2140be7e988fe$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

All in all, without __29__ people's body language, we might end up misunderstanding each other.$r$, $r$["conscious of", "conscious", "consciousness", "being conscious of"]$r$::jsonb, $r$["being conscious of"]$r$::jsonb, $r$正確答案：(D)being conscious of。$r$, $r${"paperNumber": 29, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$2c370128ba9cb2845a9107c131cdf6c17aa9dc3fd91bbb35fd6a517f37a583bb$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2c370128ba9cb2845a9107c131cdf6c17aa9dc3fd91bbb35fd6a517f37a583bb$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
In modern days, how to communicate with other people more efficiently is essential. The theory __21__ spoken words account for only seven percent of communication may surprise lots of people. According to a psychological study, we achieve about 55% of our emotional communication __22__ our bodies. Therefore, it is important to understand body language and then __23__ others' messages. The prime example is that we can't help __24__ our faces when we are telling a lie. Another example is that people's bodies subconsciously provide an indication for someone __25__ they have a deep affection. __26__, their eyes give their secrets away. Initially, they may glance __27__ the person from a distance and for just slightly longer than normal. Afterward, they will rest their eyes on him or her again for a __28__ longer period. All in all, without __29__ people's body language, we might end up misunderstanding each other. When you talk to people, pay attention to their body language __30__ listening to what they say.

When you talk to people, pay attention to their body language __30__ listening to what they say.$r$, $r$["aside from", "but also", "instead of", "too much to"]$r$::jsonb, $r$["instead of"]$r$::jsonb, $r$正確答案：(C)instead of。$r$, $r${"paperNumber": 30, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "21-30"}$r$::jsonb, $r$cfc18884e950ea7e7bcec38a4db17d14db516a97b1819f97e8cb2e9cbe02071e$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cfc18884e950ea7e7bcec38a4db17d14db516a97b1819f97e8cb2e9cbe02071e$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism.$r$, $r$["being used", "had used", "using", "were used"]$r$::jsonb, $r$["being used"]$r$::jsonb, $r$正確答案：(A)being used。$r$, $r${"paperNumber": 31, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$2342717e047994b4c1fdfb1d553cfdd81b06c569f80c253478836ac866d720c3$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2342717e047994b4c1fdfb1d553cfdd81b06c569f80c253478836ac866d720c3$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand.$r$, $r$["that", "who", "them", "whom"]$r$::jsonb, $r$["whom"]$r$::jsonb, $r$正確答案：(D)whom。$r$, $r${"paperNumber": 32, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$6aa8b0b6fcc651bb4e9116cdfb0c27809c3a8afbc1724970567c388a938d2d7b$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6aa8b0b6fcc651bb4e9116cdfb0c27809c3a8afbc1724970567c388a938d2d7b$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation.$r$, $r$["mercy", "operation", "demand", "commitment"]$r$::jsonb, $r$["demand"]$r$::jsonb, $r$正確答案：(C)demand。$r$, $r${"paperNumber": 33, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$42f0d57a4f637fb3770247949ab1c57789dd489cb575257753411c199b241568$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$42f0d57a4f637fb3770247949ab1c57789dd489cb575257753411c199b241568$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers.$r$, $r$["obey", "obedient", "obedience", "to obey"]$r$::jsonb, $r$["obedient"]$r$::jsonb, $r$正確答案：(B)obedient。$r$, $r${"paperNumber": 34, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$cd7cd6c9632f7b4ffa9f31c9f43f22afe090616b35954d790b874f5941ef81f4$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cd7cd6c9632f7b4ffa9f31c9f43f22afe090616b35954d790b874f5941ef81f4$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Elephants are forced into a life of slavery __35__ they are tamed.$r$, $r$["once", "in the meantime", "while", "since"]$r$::jsonb, $r$["once", "while"]$r$::jsonb, $r$正確答案：(A) once / (C) while（兩者皆可）。$r$, $r${"paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$cb28795ea85d2c768c235419c90ad8d53659b5813114167e4b1a811299e91dda$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb28795ea85d2c768c235419c90ad8d53659b5813114167e4b1a811299e91dda$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

Moreover, they are denied a(n) __36__ amount of food.$r$, $r$["economical", "vulnerable", "adequate", "brutal"]$r$::jsonb, $r$["adequate"]$r$::jsonb, $r$正確答案：(C)adequate。$r$, $r${"paperNumber": 36, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$252aa0767fc7f2f6aaacea91c9e40c1508af48381a012d0657f163b43bf01873$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$252aa0767fc7f2f6aaacea91c9e40c1508af48381a012d0657f163b43bf01873$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

__37__, they are beaten as they work.$r$, $r$["Unfortunately", "In fact", "Worse still", "Undoubtedly"]$r$::jsonb, $r$["Worse still"]$r$::jsonb, $r$正確答案：(C)Worse still。$r$, $r${"paperNumber": 37, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$e20c5815468939349fb86be65f3ed3762ffb596d04f143479e1c168cf9871d3a$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e20c5815468939349fb86be65f3ed3762ffb596d04f143479e1c168cf9871d3a$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

It is about time that we __38__ with the problem.$r$, $r$["cope", "have coped", "had coped", "coped"]$r$::jsonb, $r$["coped"]$r$::jsonb, $r$正確答案：(D)coped。$r$, $r${"paperNumber": 38, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$01402197094a106ebf21965ce3719889a24b77352acfb27d5d8c3c134bde5ea5$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$01402197094a106ebf21965ce3719889a24b77352acfb27d5d8c3c134bde5ea5$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

When you visit Thailand, avoid companies __39__ elephants.$r$, $r$["exploit", "to exploit", "exploiting", "exploited"]$r$::jsonb, $r$["exploiting"]$r$::jsonb, $r$正確答案：(C)exploiting。$r$, $r${"paperNumber": 39, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$46a8353abf3c76d2a9cfed14be54adbda92dd36077a23485eb4093132a84595d$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$46a8353abf3c76d2a9cfed14be54adbda92dd36077a23485eb4093132a84595d$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Dated back to 15th century, kings in Thailand used elephants as powerful weapons during war. In 1989, the Thai government banned logging industry, leading to around 70% of Thai elephants __31__ for tourism. In Thailand, there are millions of tourists, most of __32__ regard riding elephants as the centerpiece of their trip to Thailand. Due to high __33__ in Thailand tourism, more and more innocent young elephants were trapped into being a slave in tourist operation. Psychological torture and physical abuse, both of which cause extreme pain, are committed to make elephants __34__ to their trappers. Elephants are forced into a life of slavery __35__ they are tamed. Moreover, they are denied a(n) __36__ amount of food. __37__, they are beaten as they work. It is about time that we __38__ with the problem. When you visit Thailand, avoid companies __39__ elephants. You can visit Thailand's national parks, __40__ wild elephants can roam free. Then, you can have fun observing this intelligent animal as well as enjoying yourself.

You can visit Thailand's national parks, __40__ wild elephants can roam free.$r$, $r$["which", "where", "that", "of which"]$r$::jsonb, $r$["where"]$r$::jsonb, $r$正確答案：(B)where。$r$, $r${"paperNumber": 40, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "31-40"}$r$::jsonb, $r$38045ecc0c29ddf4890aa4af7b36a3c2ebb7b935f1e4e51b8e947231e8f105a1$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$38045ecc0c29ddf4890aa4af7b36a3c2ebb7b935f1e4e51b8e947231e8f105a1$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$On the other hand, fast fashion has had a(n) ＿＿＿＿ effect on hundreds of thousands of garment workers' working conditions and minimal wages.$r$, $r$[]$r$::jsonb, $r$["devastating"]$r$::jsonb, $r$正確答案：devastating。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["devastating"]}], "wordBank": ["(A) responsible", "(B) devastating", "(C) dyeing", "(D) sustainable", "(E) manufacturing", "(AB) situation", "(AC) access", "(AD) regulation", "(AE) minimal", "(BC) discarding"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$6a58d13351eb293ab49433853bcd54dd7faec3668d5ccb4f5841af7d0103fba5$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a58d13351eb293ab49433853bcd54dd7faec3668d5ccb4f5841af7d0103fba5$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In an effort to keep the ＿＿＿＿ cost down, fashion retailers have moved the factories to countries, in which labor is not under good protection by the government.$r$, $r$[]$r$::jsonb, $r$["manufacturing"]$r$::jsonb, $r$正確答案：manufacturing。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["manufacturing"]}], "wordBank": ["(A) responsible", "(B) devastating", "(C) dyeing", "(D) sustainable", "(E) manufacturing", "(AB) situation", "(AC) access", "(AD) regulation", "(AE) minimal", "(BC) discarding"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$76dabb229038e3f13d60ec27344fc990c7167101755c02e55457082bb5917520$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$76dabb229038e3f13d60ec27344fc990c7167101755c02e55457082bb5917520$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Due to the poor ＿＿＿＿ in underdeveloped countries, garment workers are required to work long hours in a cramped room filled with toxic fumes from the chemicals used to dye clothing.$r$, $r$[]$r$::jsonb, $r$["regulation"]$r$::jsonb, $r$正確答案：regulation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["regulation"]}], "wordBank": ["(A) responsible", "(B) devastating", "(C) dyeing", "(D) sustainable", "(E) manufacturing", "(AB) situation", "(AC) access", "(AD) regulation", "(AE) minimal", "(BC) discarding"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$c069f5c11ebe094de23dcf4c74c0643856ac4452d568decc15206fef5c24106c$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c069f5c11ebe094de23dcf4c74c0643856ac4452d568decc15206fef5c24106c$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Apart from the labor issue, clothing industry is one of the most polluting industries in the world, ＿＿＿＿ for almost 10% of all global carbon emission.$r$, $r$[]$r$::jsonb, $r$["responsible"]$r$::jsonb, $r$正確答案：responsible。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["responsible"]}], "wordBank": ["(A) responsible", "(B) devastating", "(C) dyeing", "(D) sustainable", "(E) manufacturing", "(AB) situation", "(AC) access", "(AD) regulation", "(AE) minimal", "(BC) discarding"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$f67c80199d7bb50210fb424d11fb332569c4e25491609cd6f8215ec591856e75$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f67c80199d7bb50210fb424d11fb332569c4e25491609cd6f8215ec591856e75$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Customers aware of this problem can do better by recycling old clothing instead of ＿＿＿＿ it completely.$r$, $r$[]$r$::jsonb, $r$["discarding"]$r$::jsonb, $r$正確答案：discarding。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["discarding"]}], "wordBank": ["(A) responsible", "(B) devastating", "(C) dyeing", "(D) sustainable", "(E) manufacturing", "(AB) situation", "(AC) access", "(AD) regulation", "(AE) minimal", "(BC) discarding"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$538e1f4f01ad0bd3dab2662e4e317279bba5a1ed3f48830fdc6258b1cd8f4c3d$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$538e1f4f01ad0bd3dab2662e4e317279bba5a1ed3f48830fdc6258b1cd8f4c3d$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$As with many ancient traditions, Christmas ＿＿＿＿ a lot of traditions, including Christmas feasts and Christmas trees.$r$, $r$[]$r$::jsonb, $r$["boasts"]$r$::jsonb, $r$正確答案：boasts。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["boasts"]}], "wordBank": ["(A) digested", "(B) gloomy", "(C) peculiar", "(D) nutrients", "(E) boasts", "(AB) injected", "(AC) originated", "(AD) immigrants", "(AE) scent", "(BC) extract"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$3fa06ad6c20707db1e16dad7c1e437afa358d1f065eada8f0d200159a0aac4b4$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3fa06ad6c20707db1e16dad7c1e437afa358d1f065eada8f0d200159a0aac4b4$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Decorating Christmas trees ＿＿＿＿ from Germany in the 16th century.$r$, $r$[]$r$::jsonb, $r$["originated"]$r$::jsonb, $r$正確答案：originated。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["originated"]}], "wordBank": ["(A) digested", "(B) gloomy", "(C) peculiar", "(D) nutrients", "(E) boasts", "(AB) injected", "(AC) originated", "(AD) immigrants", "(AE) scent", "(BC) extract"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$1f443e1e8741cc19ec1d496ebbc8221ed98e4afe250ba27521e104c0a82c6e63$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1f443e1e8741cc19ec1d496ebbc8221ed98e4afe250ba27521e104c0a82c6e63$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Later, the tradition was introduced to Britain by Queen Victoria, whose husband is a German and to America by German ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["immigrants"]$r$::jsonb, $r$正確答案：immigrants。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["immigrants"]}], "wordBank": ["(A) digested", "(B) gloomy", "(C) peculiar", "(D) nutrients", "(E) boasts", "(AB) injected", "(AC) originated", "(AD) immigrants", "(AE) scent", "(BC) extract"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$1b5a7384b8e0061032cd67b5053f3962c34811735fb34962a224d1e35cf6cdab$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1b5a7384b8e0061032cd67b5053f3962c34811735fb34962a224d1e35cf6cdab$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$After being ＿＿＿＿ and pooped out by the bird, the seeds are so sticky that they stick to whatever branches they land on, and then grow into the plant.$r$, $r$[]$r$::jsonb, $r$["digested"]$r$::jsonb, $r$正確答案：digested。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["digested"]}], "wordBank": ["(A) digested", "(B) gloomy", "(C) peculiar", "(D) nutrients", "(E) boasts", "(AB) injected", "(AC) originated", "(AD) immigrants", "(AE) scent", "(BC) extract"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$f956c4f234c448fca2d3d3cd92572250da04eccee5d09c7658fc8c328773c4c9$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f956c4f234c448fca2d3d3cd92572250da04eccee5d09c7658fc8c328773c4c9$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The way how mistletoe survives is to obtain most of the ＿＿＿＿ from the tree to which it attached.$r$, $r$[]$r$::jsonb, $r$["nutrients"]$r$::jsonb, $r$正確答案：nutrients。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["nutrients"]}], "wordBank": ["(A) digested", "(B) gloomy", "(C) peculiar", "(D) nutrients", "(E) boasts", "(AB) injected", "(AC) originated", "(AD) immigrants", "(AE) scent", "(BC) extract"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$118ec300457e044552efdb09b3e2359a692ef9f891db214197917697dd6b987b$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$118ec300457e044552efdb09b3e2359a692ef9f891db214197917697dd6b987b$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In reality, you may find this ＿＿＿＿ plant more unromantic than you thought.$r$, $r$[]$r$::jsonb, $r$["peculiar"]$r$::jsonb, $r$正確答案：peculiar。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["peculiar"]}], "wordBank": ["(A) digested", "(B) gloomy", "(C) peculiar", "(D) nutrients", "(E) boasts", "(AB) injected", "(AC) originated", "(AD) immigrants", "(AE) scent", "(BC) extract"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$3e0962646bb15dfb5e605b1696262b955d4af5f6f1dc64af606b25dc1d0ab93c$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3e0962646bb15dfb5e605b1696262b955d4af5f6f1dc64af606b25dc1d0ab93c$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Checkers is typically played on a board with 64 ＿＿＿＿ light and dark squares, and each player starts with 12 identical game pieces.$r$, $r$[]$r$::jsonb, $r$["alternating"]$r$::jsonb, $r$正確答案：alternating。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["alternating"]}], "wordBank": ["(A) collectively", "(B) adjacent", "(C) horizontally", "(D) alternating", "(E) sophisticated", "(AB) absorbing"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$d82ce2017bfe74d85c34b76b14cff78951b21e71a95693fb8155457a81b1819c$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d82ce2017bfe74d85c34b76b14cff78951b21e71a95693fb8155457a81b1819c$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$While checkers employs identical pieces, chess involves six types of pieces--pawns, knights, bishops, rocks, queens, and kings--which ＿＿＿＿ provide 16 pieces per player.$r$, $r$[]$r$::jsonb, $r$["collectively"]$r$::jsonb, $r$正確答案：collectively。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["collectively"]}], "wordBank": ["(A) collectively", "(B) adjacent", "(C) horizontally", "(D) alternating", "(E) sophisticated", "(AB) absorbing"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$52a3ee99cb43ab77d81e8218bab2cfc797c7234657727240325251f0081df277$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$52a3ee99cb43ab77d81e8218bab2cfc797c7234657727240325251f0081df277$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In terms of strategy, chess is considered ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["sophisticated"]$r$::jsonb, $r$正確答案：sophisticated。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["sophisticated"]}], "wordBank": ["(A) collectively", "(B) adjacent", "(C) horizontally", "(D) alternating", "(E) sophisticated", "(AB) absorbing"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$c1a1975ad8a8b894bd55f9e790882f46b64fc0ae382964756f58e44a19e41589$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c1a1975ad8a8b894bd55f9e790882f46b64fc0ae382964756f58e44a19e41589$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Known as quick breads because they don't require any time to rise ＿＿＿＿ baking, both came from pastry recipes that were brought over to the US by the British.$r$, $r$[]$r$::jsonb, $r$["prior to"]$r$::jsonb, $r$正確答案：prior to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["prior to"]}], "wordBank": ["(A) regardless of", "(B) subtle", "(C) complicated", "(D) incorporate", "(E) prior to", "(AB) resemble"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$cad7a1c6c0a4f957cfd0b53e6eb6afd50643cfcd39d5da55e06cc2b8b0c0164b$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cad7a1c6c0a4f957cfd0b53e6eb6afd50643cfcd39d5da55e06cc2b8b0c0164b$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Compared to scones, biscuits have a more ＿＿＿＿ story, partly because the word biscuit itself has different meanings in different places.$r$, $r$[]$r$::jsonb, $r$["complicated"]$r$::jsonb, $r$正確答案：complicated。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["complicated"]}], "wordBank": ["(A) regardless of", "(B) subtle", "(C) complicated", "(D) incorporate", "(E) prior to", "(AB) resemble"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$8fed402f360cb0d2a45fc424fadfe16bd3c11b48c5011b88d573d8c814c2d394$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8fed402f360cb0d2a45fc424fadfe16bd3c11b48c5011b88d573d8c814c2d394$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In the US, on the other hand, a biscuit might ＿＿＿＿ a scone in appearance, being round and bulky.$r$, $r$[]$r$::jsonb, $r$["resemble"]$r$::jsonb, $r$正確答案：resemble。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["resemble"]}], "wordBank": ["(A) regardless of", "(B) subtle", "(C) complicated", "(D) incorporate", "(E) prior to", "(AB) resemble"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$d224cac5d440aef302f381c44114d53f518abfce49db702fb5482eca5c58e93f$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d224cac5d440aef302f381c44114d53f518abfce49db702fb5482eca5c58e93f$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$With the rising popularity of online shopping, it is hardly surprising that online shopping scams have also ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["grown in number"]$r$::jsonb, $r$正確答案：grown in number。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["grown in number"]}], "wordBank": ["(A) tricked into thinking", "(B) suspicious", "(C) misspell", "(D) misleading", "(E) identify", "(AB) grown in number", "(AC) bargain", "(AD) identical", "(AE) authentic", "(BC) investigation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$d460fa9352fc040a4e0ea1ed1dccc33462f8295a3d9a8ce0288cf4e24ea4f24d$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d460fa9352fc040a4e0ea1ed1dccc33462f8295a3d9a8ce0288cf4e24ea4f24d$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Sometimes, the scam website looks ＿＿＿＿ to a trusted one, complete with logos, and everything.$r$, $r$[]$r$::jsonb, $r$["identical"]$r$::jsonb, $r$正確答案：identical。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["identical"]}], "wordBank": ["(A) tricked into thinking", "(B) suspicious", "(C) misspell", "(D) misleading", "(E) identify", "(AB) grown in number", "(AC) bargain", "(AD) identical", "(AE) authentic", "(BC) investigation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$02abeada2b986ca9fd44277e70ad0d24eab1bf281037f398adaf115e118ff0ad$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$02abeada2b986ca9fd44277e70ad0d24eab1bf281037f398adaf115e118ff0ad$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Typically, victims visit these websites through ＿＿＿＿ search engine links or social media ads.$r$, $r$[]$r$::jsonb, $r$["misleading"]$r$::jsonb, $r$正確答案：misleading。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["misleading"]}], "wordBank": ["(A) tricked into thinking", "(B) suspicious", "(C) misspell", "(D) misleading", "(E) identify", "(AB) grown in number", "(AC) bargain", "(AD) identical", "(AE) authentic", "(BC) investigation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$212d92a998c4083935d7fa97acaf5a1777ee774539ea84d30210cd1a21f4b305$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$212d92a998c4083935d7fa97acaf5a1777ee774539ea84d30210cd1a21f4b305$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Widespread and designed to look ＿＿＿＿, scam sites may sound scary.$r$, $r$[]$r$::jsonb, $r$["authentic"]$r$::jsonb, $r$正確答案：authentic。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["authentic"]}], "wordBank": ["(A) tricked into thinking", "(B) suspicious", "(C) misspell", "(D) misleading", "(E) identify", "(AB) grown in number", "(AC) bargain", "(AD) identical", "(AE) authentic", "(BC) investigation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$7d4d6a9a546035c2214e46e2f022dd94bd87538eb22abd310f4406809b1c5897$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7d4d6a9a546035c2214e46e2f022dd94bd87538eb22abd310f4406809b1c5897$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Don't be afraid—you can protect yourself by learning how to ＿＿＿＿ these frauds.$r$, $r$[]$r$::jsonb, $r$["identify"]$r$::jsonb, $r$正確答案：identify。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["identify"]}], "wordBank": ["(A) tricked into thinking", "(B) suspicious", "(C) misspell", "(D) misleading", "(E) identify", "(AB) grown in number", "(AC) bargain", "(AD) identical", "(AE) authentic", "(BC) investigation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$a42074b69a9259aad633839dde2398c40c3e14fa7bf52881761934ed47f5b1c2$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a42074b69a9259aad633839dde2398c40c3e14fa7bf52881761934ed47f5b1c2$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Once again, if you see an advertisement for your favorite brand of shoes, you had better carry on a thorough ＿＿＿＿ to avoid scams.$r$, $r$[]$r$::jsonb, $r$["investigation"]$r$::jsonb, $r$正確答案：investigation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["investigation"]}], "wordBank": ["(A) tricked into thinking", "(B) suspicious", "(C) misspell", "(D) misleading", "(E) identify", "(AB) grown in number", "(AC) bargain", "(AD) identical", "(AE) authentic", "(BC) investigation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$2bcf59eab59eb10e69a2a0ec047f7362eb9e52310b9730610c58d65d49200e09$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2bcf59eab59eb10e69a2a0ec047f7362eb9e52310b9730610c58d65d49200e09$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Although people have ＿＿＿＿ over its birthplace over years, french fries are savored in various countries.$r$, $r$[]$r$::jsonb, $r$["disputed"]$r$::jsonb, $r$正確答案：disputed。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["disputed"]}], "wordBank": ["(A) colonial", "(B) grilled", "(C) combination", "(D) delightful", "(E) disputed", "(AB) variation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$fd6b6d8488f80687a9f13eac87e155faddcdc76783fd3eb54588d27c15700048$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fd6b6d8488f80687a9f13eac87e155faddcdc76783fd3eb54588d27c15700048$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$This ＿＿＿＿ of french fries serve a big portion of spicy chili con carne and melted cheese.$r$, $r$[]$r$::jsonb, $r$["variation"]$r$::jsonb, $r$正確答案：variation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["variation"]}], "wordBank": ["(A) colonial", "(B) grilled", "(C) combination", "(D) delightful", "(E) disputed", "(AB) variation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$1df1a1337946a7a4af3e7a4f2be86cc3cb5c062480fe080b6d984b3c0ce99f74$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1df1a1337946a7a4af3e7a4f2be86cc3cb5c062480fe080b6d984b3c0ce99f74$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The Portuguese brought peri peri sauce back during ＿＿＿＿ times and started to use it on their foods, especially french fries.$r$, $r$[]$r$::jsonb, $r$["colonial"]$r$::jsonb, $r$正確答案：colonial。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["colonial"]}], "wordBank": ["(A) colonial", "(B) grilled", "(C) combination", "(D) delightful", "(E) disputed", "(AB) variation"], "paperNumber": "112-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$90aaa777178aa2b15d46e52bf95fe8957a52f91d19d9ad31b2775034a9fe5adb$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$90aaa777178aa2b15d46e52bf95fe8957a52f91d19d9ad31b2775034a9fe5adb$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 67-69 題】
Before clocks were invented, people made use of diverse systems to keep track of time. Let's take a stroll through history to know some of them. To begin with, the sundial, a stick __67__, marked time with the stick's shadow. To bypass the issue of depending on the sunlight, water clocks were born. These clocks measured time according to changing levels of water inside a container. During the Middle Ages, people started to use timepieces for different purposes. Mechanic clocks were used to __68__ and pendulum clocks became widely used for scheduling daily life. With advancing technology and rising demand, the highly precise quartz clocks, based on the vibration of a quartz crystal, __69__.

Let's take a stroll through history to know some of them. To begin with, the sundial, a stick __67__, marked time with the stick's shadow. To bypass the issue of depending on the sunlight, water clocks were born.$r$, $r$["are used in most computers to this day", "changed with the sun's shifting position in the sky", "mounted on the center of a circular plate", "keep an eye on daily church activities", "made it possible for people to keep tabs on time"]$r$::jsonb, $r$["mounted on the center of a circular plate"]$r$::jsonb, $r$正確答案：(C)mounted on the center of a circular plate。$r$, $r${"paperNumber": 67, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "67-69"}$r$::jsonb, $r$354403548267ceb4b91d075117f2885c776bfcc4597caadf22998c4aaaf99e6c$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$354403548267ceb4b91d075117f2885c776bfcc4597caadf22998c4aaaf99e6c$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 67-69 題】
Before clocks were invented, people made use of diverse systems to keep track of time. Let's take a stroll through history to know some of them. To begin with, the sundial, a stick __67__, marked time with the stick's shadow. To bypass the issue of depending on the sunlight, water clocks were born. These clocks measured time according to changing levels of water inside a container. During the Middle Ages, people started to use timepieces for different purposes. Mechanic clocks were used to __68__ and pendulum clocks became widely used for scheduling daily life. With advancing technology and rising demand, the highly precise quartz clocks, based on the vibration of a quartz crystal, __69__.

During the Middle Ages, people started to use timepieces for different purposes. Mechanic clocks were used to __68__ and pendulum clocks became widely used for scheduling daily life. With advancing technology and rising demand, the highly precise quartz clocks, based on the vibration of a quartz crystal, __69__.$r$, $r$["are used in most computers to this day", "changed with the sun's shifting position in the sky", "mounted on the center of a circular plate", "keep an eye on daily church activities", "made it possible for people to keep tabs on time"]$r$::jsonb, $r$["keep an eye on daily church activities"]$r$::jsonb, $r$正確答案：(D)keep an eye on daily church activities。$r$, $r${"paperNumber": 68, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "67-69"}$r$::jsonb, $r$e443ed04f8ebb53fb400bb0569427d2f339205b20fc451e5b78c1a51551746c1$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e443ed04f8ebb53fb400bb0569427d2f339205b20fc451e5b78c1a51551746c1$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 67-69 題】
Before clocks were invented, people made use of diverse systems to keep track of time. Let's take a stroll through history to know some of them. To begin with, the sundial, a stick __67__, marked time with the stick's shadow. To bypass the issue of depending on the sunlight, water clocks were born. These clocks measured time according to changing levels of water inside a container. During the Middle Ages, people started to use timepieces for different purposes. Mechanic clocks were used to __68__ and pendulum clocks became widely used for scheduling daily life. With advancing technology and rising demand, the highly precise quartz clocks, based on the vibration of a quartz crystal, __69__.

Mechanic clocks were used to __68__ and pendulum clocks became widely used for scheduling daily life. With advancing technology and rising demand, the highly precise quartz clocks, based on the vibration of a quartz crystal, __69__.$r$, $r$["are used in most computers to this day", "changed with the sun's shifting position in the sky", "mounted on the center of a circular plate", "keep an eye on daily church activities", "made it possible for people to keep tabs on time"]$r$::jsonb, $r$["are used in most computers to this day"]$r$::jsonb, $r$正確答案：(A)are used in most computers to this day。$r$, $r${"paperNumber": 69, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "67-69"}$r$::jsonb, $r$10cdc4baabb07d0934b34ff3cebf6882a40f6b80153c830e1f0c73e316a7f95b$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$10cdc4baabb07d0934b34ff3cebf6882a40f6b80153c830e1f0c73e316a7f95b$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 70-72 題】
Across the Rhine River from Germany, the lovely French city, Strasbourg, draws tourists from far and wide. __70__. A major landmark, the Archaeological Museum, is well worth checking out. Right next to the palace stands Strasbourg Cathedral, widely regarded as one of the most beautiful cathedral in Europe. __71__. The delightful aroma of seasonal snacks fills the air, including mulled wine, fresh pretzels, and Christstollen, all of which show the considerable German influence on Strasbourg's culinary culture. __72__. With its remarkable tapestry of culture and seasonal cheer, there is no better place for an extraordinary winter getaway.

Across the Rhine River from Germany, the lovely French city, Strasbourg, draws tourists from far and wide. __70__. A major landmark, the Archaeological Museum, is well worth checking out.$r$, $r$["With charming stalls selling a wide range of treats, the market's festive spirit truly embodies the magic season.", "Thanks to its unique blend of culture, architecture, and seasonal enchantment, it has a timeless appeal to travelers.", "In this picturesque neighborhood, traditional half-timber houses and wandering canals create scenes straight out of a fairy tale.", "If you're feeling adventurous, climb to the cathedral's viewing platform to enjoy magnificent view of the entire city.", "Should you lucky enough to visit Strasbourg in December, another can't-miss spot is its famous Christmas market."]$r$::jsonb, $r$["Thanks to its unique blend of culture, architecture, and seasonal enchantment, it has a timeless appeal to travelers."]$r$::jsonb, $r$正確答案：(B)Thanks to its unique blend of culture, architecture, and seasonal enchantment, it has a timeless appeal to travelers.。$r$, $r${"paperNumber": 70, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "70-72"}$r$::jsonb, $r$5d5ecc5ec42cd05c80a63de15013d6d90707878559063c21a52cc1ce6a691333$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5d5ecc5ec42cd05c80a63de15013d6d90707878559063c21a52cc1ce6a691333$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 70-72 題】
Across the Rhine River from Germany, the lovely French city, Strasbourg, draws tourists from far and wide. __70__. A major landmark, the Archaeological Museum, is well worth checking out. Right next to the palace stands Strasbourg Cathedral, widely regarded as one of the most beautiful cathedral in Europe. __71__. The delightful aroma of seasonal snacks fills the air, including mulled wine, fresh pretzels, and Christstollen, all of which show the considerable German influence on Strasbourg's culinary culture. __72__. With its remarkable tapestry of culture and seasonal cheer, there is no better place for an extraordinary winter getaway.

Right next to the palace stands Strasbourg Cathedral, widely regarded as one of the most beautiful cathedral in Europe. __71__. The delightful aroma of seasonal snacks fills the air, including mulled wine, fresh pretzels, and Christstollen, all of which show the considerable German influence on Strasbourg's culinary culture.$r$, $r$["With charming stalls selling a wide range of treats, the market's festive spirit truly embodies the magic season.", "Thanks to its unique blend of culture, architecture, and seasonal enchantment, it has a timeless appeal to travelers.", "In this picturesque neighborhood, traditional half-timber houses and wandering canals create scenes straight out of a fairy tale.", "If you're feeling adventurous, climb to the cathedral's viewing platform to enjoy magnificent view of the entire city.", "Should you lucky enough to visit Strasbourg in December, another can't-miss spot is its famous Christmas market."]$r$::jsonb, $r$["Should you lucky enough to visit Strasbourg in December, another can't-miss spot is its famous Christmas market."]$r$::jsonb, $r$正確答案：(E)Should you lucky enough to visit Strasbourg in December, another can't-miss spot is its famous Christmas market.。$r$, $r${"paperNumber": 71, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "70-72"}$r$::jsonb, $r$02bd36a3921783ab2f78dabd224f6376d6edffda8ecd15395b96363bf9bd5b22$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$02bd36a3921783ab2f78dabd224f6376d6edffda8ecd15395b96363bf9bd5b22$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 70-72 題】
Across the Rhine River from Germany, the lovely French city, Strasbourg, draws tourists from far and wide. __70__. A major landmark, the Archaeological Museum, is well worth checking out. Right next to the palace stands Strasbourg Cathedral, widely regarded as one of the most beautiful cathedral in Europe. __71__. The delightful aroma of seasonal snacks fills the air, including mulled wine, fresh pretzels, and Christstollen, all of which show the considerable German influence on Strasbourg's culinary culture. __72__. With its remarkable tapestry of culture and seasonal cheer, there is no better place for an extraordinary winter getaway.

The delightful aroma of seasonal snacks fills the air, including mulled wine, fresh pretzels, and Christstollen, all of which show the considerable German influence on Strasbourg's culinary culture. __72__. With its remarkable tapestry of culture and seasonal cheer, there is no better place for an extraordinary winter getaway.$r$, $r$["With charming stalls selling a wide range of treats, the market's festive spirit truly embodies the magic season.", "Thanks to its unique blend of culture, architecture, and seasonal enchantment, it has a timeless appeal to travelers.", "In this picturesque neighborhood, traditional half-timber houses and wandering canals create scenes straight out of a fairy tale.", "If you're feeling adventurous, climb to the cathedral's viewing platform to enjoy magnificent view of the entire city.", "Should you lucky enough to visit Strasbourg in December, another can't-miss spot is its famous Christmas market."]$r$::jsonb, $r$["With charming stalls selling a wide range of treats, the market's festive spirit truly embodies the magic season."]$r$::jsonb, $r$正確答案：(A)With charming stalls selling a wide range of treats, the market's festive spirit truly embodies the magic season.。$r$, $r${"paperNumber": 72, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "70-72"}$r$::jsonb, $r$da253a6b56d9c7f1e71cdfe0bdbf45d03c1381035f61a62a98305ae84035e62f$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$da253a6b56d9c7f1e71cdfe0bdbf45d03c1381035f61a62a98305ae84035e62f$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-75 題】
Have you ever been busy with homework, only to find yourself distracted by thoughts of some things you have left unfinished? If so, then a psychological phenomenon known as the Zeigarnik effect might be to blame. __73__. Observing waiters in the restaurant, Bluma Zeigarnik found that waiters could remember their orders quite well while the orders were still unpaid. __74__. It seems that when we begin but don't complete a task, thoughts of it keep returning to our mind. __75__. We can put the Zeigarnik effect to good use by taking breaks between study sessions. It will help you keep information better.

If so, then a psychological phenomenon known as the Zeigarnik effect might be to blame. __73__. Observing waiters in the restaurant, Bluma Zeigarnik found that waiters could remember their orders quite well while the orders were still unpaid.$r$, $r$["Therefore, the Zeigarnik effect is a special strategy that our short-term memory uses to better retain relevant information in our brain.", "The Zeigarnik effect results in people becoming easily distracted while working on tasks.", "However, they had difficulty remembering orders once they'd been paid off.", "The Zeigarnik effect describes our tendency to remember partially unfinished tasks better than finished ones.", "Instead of cramming for an exam, we should take as many rests as possible."]$r$::jsonb, $r$["The Zeigarnik effect describes our tendency to remember partially unfinished tasks better than finished ones."]$r$::jsonb, $r$正確答案：(D)The Zeigarnik effect describes our tendency to remember partially unfinished tasks better than finished ones.。$r$, $r${"paperNumber": 73, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "73-75"}$r$::jsonb, $r$6ebbfe5d4a5990b80bf2f4f17404b983e6d5bdb80d60fc21fa11f89b44b6b001$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6ebbfe5d4a5990b80bf2f4f17404b983e6d5bdb80d60fc21fa11f89b44b6b001$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-75 題】
Have you ever been busy with homework, only to find yourself distracted by thoughts of some things you have left unfinished? If so, then a psychological phenomenon known as the Zeigarnik effect might be to blame. __73__. Observing waiters in the restaurant, Bluma Zeigarnik found that waiters could remember their orders quite well while the orders were still unpaid. __74__. It seems that when we begin but don't complete a task, thoughts of it keep returning to our mind. __75__. We can put the Zeigarnik effect to good use by taking breaks between study sessions. It will help you keep information better.

Observing waiters in the restaurant, Bluma Zeigarnik found that waiters could remember their orders quite well while the orders were still unpaid. __74__. It seems that when we begin but don't complete a task, thoughts of it keep returning to our mind.$r$, $r$["Therefore, the Zeigarnik effect is a special strategy that our short-term memory uses to better retain relevant information in our brain.", "The Zeigarnik effect results in people becoming easily distracted while working on tasks.", "However, they had difficulty remembering orders once they'd been paid off.", "The Zeigarnik effect describes our tendency to remember partially unfinished tasks better than finished ones.", "Instead of cramming for an exam, we should take as many rests as possible."]$r$::jsonb, $r$["However, they had difficulty remembering orders once they'd been paid off."]$r$::jsonb, $r$正確答案：(C)However, they had difficulty remembering orders once they'd been paid off.。$r$, $r${"paperNumber": 74, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "73-75"}$r$::jsonb, $r$2c3a3d51643896cf270155f88ba8dae7500502e476386543a155d4deee1b9c96$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2c3a3d51643896cf270155f88ba8dae7500502e476386543a155d4deee1b9c96$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-75 題】
Have you ever been busy with homework, only to find yourself distracted by thoughts of some things you have left unfinished? If so, then a psychological phenomenon known as the Zeigarnik effect might be to blame. __73__. Observing waiters in the restaurant, Bluma Zeigarnik found that waiters could remember their orders quite well while the orders were still unpaid. __74__. It seems that when we begin but don't complete a task, thoughts of it keep returning to our mind. __75__. We can put the Zeigarnik effect to good use by taking breaks between study sessions. It will help you keep information better.

It seems that when we begin but don't complete a task, thoughts of it keep returning to our mind. __75__. We can put the Zeigarnik effect to good use by taking breaks between study sessions.$r$, $r$["Therefore, the Zeigarnik effect is a special strategy that our short-term memory uses to better retain relevant information in our brain.", "The Zeigarnik effect results in people becoming easily distracted while working on tasks.", "However, they had difficulty remembering orders once they'd been paid off.", "The Zeigarnik effect describes our tendency to remember partially unfinished tasks better than finished ones.", "Instead of cramming for an exam, we should take as many rests as possible."]$r$::jsonb, $r$["Therefore, the Zeigarnik effect is a special strategy that our short-term memory uses to better retain relevant information in our brain."]$r$::jsonb, $r$正確答案：(A)Therefore, the Zeigarnik effect is a special strategy that our short-term memory uses to better retain relevant information in our brain.。$r$, $r${"paperNumber": 75, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "73-75"}$r$::jsonb, $r$591e8680c308cede8d4f490a0426957f2124721c05052a6d9fcf8c467a313645$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$591e8680c308cede8d4f490a0426957f2124721c05052a6d9fcf8c467a313645$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 76-77 題】
In the realm of Japanese culture, ikebana, the traditional art of floral arrangement, stands as a testament to the meticulous blend of nature, aesthetics, and spiritual expression. Rooted in ancient traditions, ikebana has evolved into a cultural practice that extends beyond the mere arrangement of flowers, embodying a profound philosophy. Ikebana, meaning "living flowers," traces its origins to the seventh century when it was introduced to Japan from China as part of Buddhist rituals. Over the centuries, ikebana has transformed from a religious practice into a sophisticated art form that reflects the principles of harmony, balance, and simplicity. The art of ikebana goes beyond the mere placement of flowers in a container. Practitioners, known as ikebanists, carefully consider each element, from the selection of flowers and branches to the vessel's shape and color. Every arrangement is a meticulous composition that conveys a specific season, mood, or spiritual message. Central to ikebana philosophy is the concept of ma, representing the space between the elements. Ikebanists recognize that the intentional use of empty space is as crucial as the placement of flowers, creating a dynamic interplay that captures the essence of harmony. This mindful approach distinguishes ikebana from conventional floral arrangements. The practice has gained global recognition, with ikebana schools and practitioners existing worldwide. Enthusiasts are drawn not only to the visual appeal of ikebana but also to its meditative qualities, fostering a deep connection with nature and an appreciation for the transient beauty of flowers.

What does the term "ma" represent in ikebana philosophy?$r$, $r$["The arrangement of flowers.", "The intentional use of empty space.", "The selection of a specific season.", "The spiritual message conveyed."]$r$::jsonb, $r$["The intentional use of empty space."]$r$::jsonb, $r$正確答案：(B)The intentional use of empty space.。$r$, $r${"paperNumber": 76, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "76-77"}$r$::jsonb, $r$a6b351371989069af9a414619c3db1583fa1b305e2fcaf3ff0b3b1362142904f$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a6b351371989069af9a414619c3db1583fa1b305e2fcaf3ff0b3b1362142904f$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 76-77 題】
In the realm of Japanese culture, ikebana, the traditional art of floral arrangement, stands as a testament to the meticulous blend of nature, aesthetics, and spiritual expression. Rooted in ancient traditions, ikebana has evolved into a cultural practice that extends beyond the mere arrangement of flowers, embodying a profound philosophy. Ikebana, meaning "living flowers," traces its origins to the seventh century when it was introduced to Japan from China as part of Buddhist rituals. Over the centuries, ikebana has transformed from a religious practice into a sophisticated art form that reflects the principles of harmony, balance, and simplicity. The art of ikebana goes beyond the mere placement of flowers in a container. Practitioners, known as ikebanists, carefully consider each element, from the selection of flowers and branches to the vessel's shape and color. Every arrangement is a meticulous composition that conveys a specific season, mood, or spiritual message. Central to ikebana philosophy is the concept of ma, representing the space between the elements. Ikebanists recognize that the intentional use of empty space is as crucial as the placement of flowers, creating a dynamic interplay that captures the essence of harmony. This mindful approach distinguishes ikebana from conventional floral arrangements. The practice has gained global recognition, with ikebana schools and practitioners existing worldwide. Enthusiasts are drawn not only to the visual appeal of ikebana but also to its meditative qualities, fostering a deep connection with nature and an appreciation for the transient beauty of flowers.

How has ikebana evolved over the centuries?$r$, $r$["It has become a complex religious practice.", "It has remained a simple art form.", "It has transformed into a sophisticated art form.", "It has lost its cultural significance."]$r$::jsonb, $r$["It has transformed into a sophisticated art form."]$r$::jsonb, $r$正確答案：(C)It has transformed into a sophisticated art form.。$r$, $r${"paperNumber": 77, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "76-77"}$r$::jsonb, $r$2816bc4eb78aee1168eea48074f4a044d727ec7e73a24ddd0f747746b5404f7b$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2816bc4eb78aee1168eea48074f4a044d727ec7e73a24ddd0f747746b5404f7b$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 78-80 題】
In terms of medical diagnostics, innovations in cardiovascular imaging have taken center stage, providing clinicians with unprecedented tools for the detection and management of cardiovascular diseases. These advancements not only contribute to early disease detection but also pave the way for tailored treatment strategies, ultimately improving patient outcomes. State-of-the-art technologies in cardiovascular imaging, such as computed tomography angiography (CTA) and echocardiography, have become indispensable for healthcare professionals. CTA utilizes X-rays and computer technology to create detailed cross-sectional images of blood vessels, aiding in the diagnosis of conditions like coronary artery disease. Echocardiography, on the other hand, employs sound waves to produce real-time images of the heart's structure and function, allowing for the assessment of cardiac health. The integration of 3D imaging and virtual reality (VR) technology further elevates cardiovascular diagnostics. These immersive technologies provide a comprehensive view of the heart and blood vessels, enabling precise anatomical assessments and aiding in the planning of complex cardiac interventions. Despite these remarkable advancements, challenges persist in ensuring widespread access to these technologies. Financial constraints, lack of specialized training, and limited availability in certain healthcare settings hinder the optimal utilization of advanced cardiovascular imaging.

Which imaging modalities are mentioned as state-of-the-art technologies?$r$, $r$["CTA and echocardiography.", "X-ray and ultrasound.", "MRI and PET.", "Nuclear medicine and mammography."]$r$::jsonb, $r$["CTA and echocardiography."]$r$::jsonb, $r$正確答案：(A)CTA and echocardiography.。$r$, $r${"paperNumber": 78, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "78-80"}$r$::jsonb, $r$902146f4a0e8f31aebacda203e0bb7eb106ee54c63eaf8ffe17e2eeb78831c8d$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$902146f4a0e8f31aebacda203e0bb7eb106ee54c63eaf8ffe17e2eeb78831c8d$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 78-80 題】
In terms of medical diagnostics, innovations in cardiovascular imaging have taken center stage, providing clinicians with unprecedented tools for the detection and management of cardiovascular diseases. These advancements not only contribute to early disease detection but also pave the way for tailored treatment strategies, ultimately improving patient outcomes. State-of-the-art technologies in cardiovascular imaging, such as computed tomography angiography (CTA) and echocardiography, have become indispensable for healthcare professionals. CTA utilizes X-rays and computer technology to create detailed cross-sectional images of blood vessels, aiding in the diagnosis of conditions like coronary artery disease. Echocardiography, on the other hand, employs sound waves to produce real-time images of the heart's structure and function, allowing for the assessment of cardiac health. The integration of 3D imaging and virtual reality (VR) technology further elevates cardiovascular diagnostics. These immersive technologies provide a comprehensive view of the heart and blood vessels, enabling precise anatomical assessments and aiding in the planning of complex cardiac interventions. Despite these remarkable advancements, challenges persist in ensuring widespread access to these technologies. Financial constraints, lack of specialized training, and limited availability in certain healthcare settings hinder the optimal utilization of advanced cardiovascular imaging.

How does CTA contribute to cardiovascular diagnostics?$r$, $r$["By utilizing sound waves for real-time imaging.", "Assessing cardiac health through sound waves.", "By assessing the heart's structure and function.", "By creating detailed cross-sectional images of blood vessels."]$r$::jsonb, $r$["By creating detailed cross-sectional images of blood vessels."]$r$::jsonb, $r$正確答案：(D)By creating detailed cross-sectional images of blood vessels.。$r$, $r${"paperNumber": 79, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "78-80"}$r$::jsonb, $r$1df6fa143d8b767198736c009f6778aac837f36f81159b8ca682f756c65d6dcd$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1df6fa143d8b767198736c009f6778aac837f36f81159b8ca682f756c65d6dcd$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰 B3L7-R3/A11+11, 12, 1；單字書 L4U1-U4$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 78-80 題】
In terms of medical diagnostics, innovations in cardiovascular imaging have taken center stage, providing clinicians with unprecedented tools for the detection and management of cardiovascular diseases. These advancements not only contribute to early disease detection but also pave the way for tailored treatment strategies, ultimately improving patient outcomes. State-of-the-art technologies in cardiovascular imaging, such as computed tomography angiography (CTA) and echocardiography, have become indispensable for healthcare professionals. CTA utilizes X-rays and computer technology to create detailed cross-sectional images of blood vessels, aiding in the diagnosis of conditions like coronary artery disease. Echocardiography, on the other hand, employs sound waves to produce real-time images of the heart's structure and function, allowing for the assessment of cardiac health. The integration of 3D imaging and virtual reality (VR) technology further elevates cardiovascular diagnostics. These immersive technologies provide a comprehensive view of the heart and blood vessels, enabling precise anatomical assessments and aiding in the planning of complex cardiac interventions. Despite these remarkable advancements, challenges persist in ensuring widespread access to these technologies. Financial constraints, lack of specialized training, and limited availability in certain healthcare settings hinder the optimal utilization of advanced cardiovascular imaging.

What challenges are mentioned in the passage regarding the utilization of advanced cardiovascular imaging?$r$, $r$["Lack of interest from healthcare professionals.", "Financial constraints, lack of specialized training, and limited availability in certain healthcare settings.", "Overemphasis on tailored treatment strategies.", "The exclusion of 3D imaging and VR technology."]$r$::jsonb, $r$["Financial constraints, lack of specialized training, and limited availability in certain healthcare settings."]$r$::jsonb, $r$正確答案：(B)Financial constraints, lack of specialized training, and limited availability in certain healthcare settings.。$r$, $r${"paperNumber": 80, "paper": "明倫高中 112 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-112-1-dff11af0", "group": "78-80"}$r$::jsonb, $r$e5c9191cb3d03cbe5a01378bbf1e9a5458016f2085d8bb80eebca37888461277$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e5c9191cb3d03cbe5a01378bbf1e9a5458016f2085d8bb80eebca37888461277$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8f4088f5b9aa66d597a50141b2fd0170e8d84313dbc6811e33a5b1b3fa7b8a3d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cc32adfaa885b5125d8d8a0120e89310522302124c2fad049b7480793b79a390$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bf5c82ba2d905728b62790fcdaa19b1815d35aacef800d4ec2313973a4f4f21c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de0a217e3cc1a9ea1a8a4a36d8f1f89e32e17bb5c34456fa340c7a98c658b8cb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$949202bd70872f75211ec7c488a56a12021453106cd154ca01ec3d23c6a53924$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bd926ff1be5645cd9fda49126077512425f51e3ebc96199ed399d0bb1f89d7c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e6cb8aa995a52cca3e36af4dd6a8a3e4b623054f2ee06e9175a6d293cadbbc76$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$27c0e5b8e669cd95c920664c2b2805c91b39360b4b3d453daff440fe45d737ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6791f8b21f0d7ef77fb74aa0b13f09b3a6d45c7e9432586c5b971f2a74f2d8ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ceccfe3b7799eb8d363d80c3c0883688ef6d1c53c7f0d6f7eed5100138a47a78$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$297f2051f523f35d0c138c51a9fffd7e58821beef399f1ea1c936ede594d8233$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7670728809c97dbf5a133ad0044f2b99a45af0ae1b2bb6879998cd50ac4a8d0b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$29bfecc9da2dbc0a3aa21095e040f9cfefa9d6937f64379a1b01503623ad9f46$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1643c2cb2912db47ac0d7331ff31fd0a2da256bf30877a9ed273d6e5144b3bad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$611a56d43e0de96ea3078d003798efa6f7f31040aadd9adbcd31a48fc5073271$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b665e62be0c567a2ad8af8da23353ff8c150a6c12e04af39d4c2b52d947db2e2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da518ee54521bd1bf6fb4b14497e5ff1fbad41a42ebd017d5f0891bfeb0dfc93$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b045c66f0bcf5fcb51caf15b707ad527810ebf6e91ecb838ec9ab80a7c4ee8bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1cd9a28ac86fe95205e74cafc12ca6b340f2e55adeee0fe3f1025ccaf2f831b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8809f9cdc0176db3222c04cb4a05f7f95b6e3ef6b752a78bf3a83098c97fc63b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb311f907e1d74729e676999e3e03ec22547516c900091fd4ef79bc37b773118$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a0e2e5bda8bfbcec94e4f137a96330fb398072b8e039e97a4569382ee378a1dc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0d7d909199887d3764d0699870de6215d2faf01fc0d2aed0c6e5676687325132$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$63b64a3ac1c2d983120192cbc70548cd8e5fa5d63824b91d18fd1f8428d75ff0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bac22e9ef112efccfd32111d39eeb809393baa291f548ff775bd0996edc1573b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$47f9a7362c4b32e3c95134dbd412fed9e1854740706b567a19cd7b6aea4b8ab2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$39a5888668eac3447594e1731ce28e83214b98f93e6fe81def8522f0b4327ef1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6241461be6472e03afe38e0c598a78c687c8218095eb50a8d3c2140be7e988fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2c370128ba9cb2845a9107c131cdf6c17aa9dc3fd91bbb35fd6a517f37a583bb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cfc18884e950ea7e7bcec38a4db17d14db516a97b1819f97e8cb2e9cbe02071e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2342717e047994b4c1fdfb1d553cfdd81b06c569f80c253478836ac866d720c3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6aa8b0b6fcc651bb4e9116cdfb0c27809c3a8afbc1724970567c388a938d2d7b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42f0d57a4f637fb3770247949ab1c57789dd489cb575257753411c199b241568$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cd7cd6c9632f7b4ffa9f31c9f43f22afe090616b35954d790b874f5941ef81f4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb28795ea85d2c768c235419c90ad8d53659b5813114167e4b1a811299e91dda$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$252aa0767fc7f2f6aaacea91c9e40c1508af48381a012d0657f163b43bf01873$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e20c5815468939349fb86be65f3ed3762ffb596d04f143479e1c168cf9871d3a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$01402197094a106ebf21965ce3719889a24b77352acfb27d5d8c3c134bde5ea5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$46a8353abf3c76d2a9cfed14be54adbda92dd36077a23485eb4093132a84595d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$38045ecc0c29ddf4890aa4af7b36a3c2ebb7b935f1e4e51b8e947231e8f105a1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a58d13351eb293ab49433853bcd54dd7faec3668d5ccb4f5841af7d0103fba5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$76dabb229038e3f13d60ec27344fc990c7167101755c02e55457082bb5917520$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c069f5c11ebe094de23dcf4c74c0643856ac4452d568decc15206fef5c24106c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f67c80199d7bb50210fb424d11fb332569c4e25491609cd6f8215ec591856e75$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$538e1f4f01ad0bd3dab2662e4e317279bba5a1ed3f48830fdc6258b1cd8f4c3d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3fa06ad6c20707db1e16dad7c1e437afa358d1f065eada8f0d200159a0aac4b4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1f443e1e8741cc19ec1d496ebbc8221ed98e4afe250ba27521e104c0a82c6e63$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1b5a7384b8e0061032cd67b5053f3962c34811735fb34962a224d1e35cf6cdab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f956c4f234c448fca2d3d3cd92572250da04eccee5d09c7658fc8c328773c4c9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$118ec300457e044552efdb09b3e2359a692ef9f891db214197917697dd6b987b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3e0962646bb15dfb5e605b1696262b955d4af5f6f1dc64af606b25dc1d0ab93c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d82ce2017bfe74d85c34b76b14cff78951b21e71a95693fb8155457a81b1819c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$52a3ee99cb43ab77d81e8218bab2cfc797c7234657727240325251f0081df277$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c1a1975ad8a8b894bd55f9e790882f46b64fc0ae382964756f58e44a19e41589$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cad7a1c6c0a4f957cfd0b53e6eb6afd50643cfcd39d5da55e06cc2b8b0c0164b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8fed402f360cb0d2a45fc424fadfe16bd3c11b48c5011b88d573d8c814c2d394$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d224cac5d440aef302f381c44114d53f518abfce49db702fb5482eca5c58e93f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d460fa9352fc040a4e0ea1ed1dccc33462f8295a3d9a8ce0288cf4e24ea4f24d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$02abeada2b986ca9fd44277e70ad0d24eab1bf281037f398adaf115e118ff0ad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$212d92a998c4083935d7fa97acaf5a1777ee774539ea84d30210cd1a21f4b305$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7d4d6a9a546035c2214e46e2f022dd94bd87538eb22abd310f4406809b1c5897$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a42074b69a9259aad633839dde2398c40c3e14fa7bf52881761934ed47f5b1c2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2bcf59eab59eb10e69a2a0ec047f7362eb9e52310b9730610c58d65d49200e09$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fd6b6d8488f80687a9f13eac87e155faddcdc76783fd3eb54588d27c15700048$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1df1a1337946a7a4af3e7a4f2be86cc3cb5c062480fe080b6d984b3c0ce99f74$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$90aaa777178aa2b15d46e52bf95fe8957a52f91d19d9ad31b2775034a9fe5adb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$354403548267ceb4b91d075117f2885c776bfcc4597caadf22998c4aaaf99e6c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e443ed04f8ebb53fb400bb0569427d2f339205b20fc451e5b78c1a51551746c1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10cdc4baabb07d0934b34ff3cebf6882a40f6b80153c830e1f0c73e316a7f95b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5d5ecc5ec42cd05c80a63de15013d6d90707878559063c21a52cc1ce6a691333$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$02bd36a3921783ab2f78dabd224f6376d6edffda8ecd15395b96363bf9bd5b22$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$da253a6b56d9c7f1e71cdfe0bdbf45d03c1381035f61a62a98305ae84035e62f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6ebbfe5d4a5990b80bf2f4f17404b983e6d5bdb80d60fc21fa11f89b44b6b001$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2c3a3d51643896cf270155f88ba8dae7500502e476386543a155d4deee1b9c96$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$591e8680c308cede8d4f490a0426957f2124721c05052a6d9fcf8c467a313645$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a6b351371989069af9a414619c3db1583fa1b305e2fcaf3ff0b3b1362142904f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2816bc4eb78aee1168eea48074f4a044d727ec7e73a24ddd0f747746b5404f7b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$902146f4a0e8f31aebacda203e0bb7eb106ee54c63eaf8ffe17e2eeb78831c8d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1df6fa143d8b767198736c009f6778aac837f36f81159b8ca682f756c65d6dcd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$4fbaeddf-eb10-4443-9930-ee224179ed43$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:ece4fb63-9579-4aad-818e-5e2ccdcf8692", "source": "minglun-112-1-dff11af0"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e5c9191cb3d03cbe5a01378bbf1e9a5458016f2085d8bb80eebca37888461277$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8f4088f5b9aa66d597a50141b2fd0170e8d84313dbc6811e33a5b1b3fa7b8a3d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cc32adfaa885b5125d8d8a0120e89310522302124c2fad049b7480793b79a390$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bf5c82ba2d905728b62790fcdaa19b1815d35aacef800d4ec2313973a4f4f21c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de0a217e3cc1a9ea1a8a4a36d8f1f89e32e17bb5c34456fa340c7a98c658b8cb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$949202bd70872f75211ec7c488a56a12021453106cd154ca01ec3d23c6a53924$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bd926ff1be5645cd9fda49126077512425f51e3ebc96199ed399d0bb1f89d7c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e6cb8aa995a52cca3e36af4dd6a8a3e4b623054f2ee06e9175a6d293cadbbc76$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$27c0e5b8e669cd95c920664c2b2805c91b39360b4b3d453daff440fe45d737ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6791f8b21f0d7ef77fb74aa0b13f09b3a6d45c7e9432586c5b971f2a74f2d8ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ceccfe3b7799eb8d363d80c3c0883688ef6d1c53c7f0d6f7eed5100138a47a78$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$297f2051f523f35d0c138c51a9fffd7e58821beef399f1ea1c936ede594d8233$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7670728809c97dbf5a133ad0044f2b99a45af0ae1b2bb6879998cd50ac4a8d0b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$29bfecc9da2dbc0a3aa21095e040f9cfefa9d6937f64379a1b01503623ad9f46$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1643c2cb2912db47ac0d7331ff31fd0a2da256bf30877a9ed273d6e5144b3bad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$611a56d43e0de96ea3078d003798efa6f7f31040aadd9adbcd31a48fc5073271$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b665e62be0c567a2ad8af8da23353ff8c150a6c12e04af39d4c2b52d947db2e2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da518ee54521bd1bf6fb4b14497e5ff1fbad41a42ebd017d5f0891bfeb0dfc93$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b045c66f0bcf5fcb51caf15b707ad527810ebf6e91ecb838ec9ab80a7c4ee8bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1cd9a28ac86fe95205e74cafc12ca6b340f2e55adeee0fe3f1025ccaf2f831b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8809f9cdc0176db3222c04cb4a05f7f95b6e3ef6b752a78bf3a83098c97fc63b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb311f907e1d74729e676999e3e03ec22547516c900091fd4ef79bc37b773118$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a0e2e5bda8bfbcec94e4f137a96330fb398072b8e039e97a4569382ee378a1dc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0d7d909199887d3764d0699870de6215d2faf01fc0d2aed0c6e5676687325132$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$63b64a3ac1c2d983120192cbc70548cd8e5fa5d63824b91d18fd1f8428d75ff0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bac22e9ef112efccfd32111d39eeb809393baa291f548ff775bd0996edc1573b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$47f9a7362c4b32e3c95134dbd412fed9e1854740706b567a19cd7b6aea4b8ab2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$39a5888668eac3447594e1731ce28e83214b98f93e6fe81def8522f0b4327ef1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6241461be6472e03afe38e0c598a78c687c8218095eb50a8d3c2140be7e988fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2c370128ba9cb2845a9107c131cdf6c17aa9dc3fd91bbb35fd6a517f37a583bb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cfc18884e950ea7e7bcec38a4db17d14db516a97b1819f97e8cb2e9cbe02071e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2342717e047994b4c1fdfb1d553cfdd81b06c569f80c253478836ac866d720c3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6aa8b0b6fcc651bb4e9116cdfb0c27809c3a8afbc1724970567c388a938d2d7b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42f0d57a4f637fb3770247949ab1c57789dd489cb575257753411c199b241568$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cd7cd6c9632f7b4ffa9f31c9f43f22afe090616b35954d790b874f5941ef81f4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb28795ea85d2c768c235419c90ad8d53659b5813114167e4b1a811299e91dda$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$252aa0767fc7f2f6aaacea91c9e40c1508af48381a012d0657f163b43bf01873$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e20c5815468939349fb86be65f3ed3762ffb596d04f143479e1c168cf9871d3a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$01402197094a106ebf21965ce3719889a24b77352acfb27d5d8c3c134bde5ea5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$46a8353abf3c76d2a9cfed14be54adbda92dd36077a23485eb4093132a84595d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$38045ecc0c29ddf4890aa4af7b36a3c2ebb7b935f1e4e51b8e947231e8f105a1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a58d13351eb293ab49433853bcd54dd7faec3668d5ccb4f5841af7d0103fba5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$76dabb229038e3f13d60ec27344fc990c7167101755c02e55457082bb5917520$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c069f5c11ebe094de23dcf4c74c0643856ac4452d568decc15206fef5c24106c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f67c80199d7bb50210fb424d11fb332569c4e25491609cd6f8215ec591856e75$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$538e1f4f01ad0bd3dab2662e4e317279bba5a1ed3f48830fdc6258b1cd8f4c3d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3fa06ad6c20707db1e16dad7c1e437afa358d1f065eada8f0d200159a0aac4b4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1f443e1e8741cc19ec1d496ebbc8221ed98e4afe250ba27521e104c0a82c6e63$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1b5a7384b8e0061032cd67b5053f3962c34811735fb34962a224d1e35cf6cdab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f956c4f234c448fca2d3d3cd92572250da04eccee5d09c7658fc8c328773c4c9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$118ec300457e044552efdb09b3e2359a692ef9f891db214197917697dd6b987b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3e0962646bb15dfb5e605b1696262b955d4af5f6f1dc64af606b25dc1d0ab93c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d82ce2017bfe74d85c34b76b14cff78951b21e71a95693fb8155457a81b1819c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$52a3ee99cb43ab77d81e8218bab2cfc797c7234657727240325251f0081df277$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c1a1975ad8a8b894bd55f9e790882f46b64fc0ae382964756f58e44a19e41589$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cad7a1c6c0a4f957cfd0b53e6eb6afd50643cfcd39d5da55e06cc2b8b0c0164b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8fed402f360cb0d2a45fc424fadfe16bd3c11b48c5011b88d573d8c814c2d394$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d224cac5d440aef302f381c44114d53f518abfce49db702fb5482eca5c58e93f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d460fa9352fc040a4e0ea1ed1dccc33462f8295a3d9a8ce0288cf4e24ea4f24d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$02abeada2b986ca9fd44277e70ad0d24eab1bf281037f398adaf115e118ff0ad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$212d92a998c4083935d7fa97acaf5a1777ee774539ea84d30210cd1a21f4b305$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7d4d6a9a546035c2214e46e2f022dd94bd87538eb22abd310f4406809b1c5897$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a42074b69a9259aad633839dde2398c40c3e14fa7bf52881761934ed47f5b1c2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2bcf59eab59eb10e69a2a0ec047f7362eb9e52310b9730610c58d65d49200e09$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fd6b6d8488f80687a9f13eac87e155faddcdc76783fd3eb54588d27c15700048$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1df1a1337946a7a4af3e7a4f2be86cc3cb5c062480fe080b6d984b3c0ce99f74$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$90aaa777178aa2b15d46e52bf95fe8957a52f91d19d9ad31b2775034a9fe5adb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$354403548267ceb4b91d075117f2885c776bfcc4597caadf22998c4aaaf99e6c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 68, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e443ed04f8ebb53fb400bb0569427d2f339205b20fc451e5b78c1a51551746c1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 69, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10cdc4baabb07d0934b34ff3cebf6882a40f6b80153c830e1f0c73e316a7f95b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 70, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5d5ecc5ec42cd05c80a63de15013d6d90707878559063c21a52cc1ce6a691333$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 71, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$02bd36a3921783ab2f78dabd224f6376d6edffda8ecd15395b96363bf9bd5b22$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 72, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$da253a6b56d9c7f1e71cdfe0bdbf45d03c1381035f61a62a98305ae84035e62f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 73, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6ebbfe5d4a5990b80bf2f4f17404b983e6d5bdb80d60fc21fa11f89b44b6b001$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 74, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2c3a3d51643896cf270155f88ba8dae7500502e476386543a155d4deee1b9c96$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 75, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$591e8680c308cede8d4f490a0426957f2124721c05052a6d9fcf8c467a313645$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 76, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a6b351371989069af9a414619c3db1583fa1b305e2fcaf3ff0b3b1362142904f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 77, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2816bc4eb78aee1168eea48074f4a044d727ec7e73a24ddd0f747746b5404f7b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 78, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$902146f4a0e8f31aebacda203e0bb7eb106ee54c63eaf8ffe17e2eeb78831c8d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 79, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1df6fa143d8b767198736c009f6778aac837f36f81159b8ca682f756c65d6dcd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文$r$, $r${"paperNumber": 80, "source": "minglun-112-1-dff11af0"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e5c9191cb3d03cbe5a01378bbf1e9a5458016f2085d8bb80eebca37888461277$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
