-- 明倫高中 111-1 期末考 英文（高三，111 學年度第 1 學期，期末考）：
-- 58 single-choice + 30 fill-in (blank-filling) questions, 1 point each (target_score 88).
-- Source: Wei's own paper (臺北市立明倫高級中學 111學年度 三年級期末考
-- 英文科試題卷 第1學期，考試範圍：課本L5、L6、長春藤雜誌11月 Week 4及
-- 12月 Week 1-3、107-109年歷屆指考題，共 6 頁試題 + 答案表 1 頁 + 空白 1 頁
-- = 8 頁 PDF）。題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、
-- 未生成任何題目；答案取自 PDF 第 1 頁答案表（已逐題核對：57 題單選答案字母
-- 皆對應其選項，30 題填充答案皆對應其題組選項銀行，無不符）。解析僅為最簡
-- 事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高三 上學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次). This replaces the earlier
-- "one meaningful English name" rule; the old title "The Road Not Taken" is retired.
-- (1111 old paper). The Frost poem "The Road Not Taken" is the paper's largest
-- single block (Q34-46, 13 questions) and its most prominent literary topic.
-- School/year/scope live only in this header comment and in question metadata
-- (provenance), never in the title.
--
-- GRADE: 3 (高三， header 三年級英文科試題卷）. Grade IS in the SQL:
-- formal_scope.grade = 3 and question_banks.grade = "3".
-- SEMESTER: 第 1 學期 (上學期） = 1 (下學期 would be 2). Stored as a
-- structured field in this SQL: formal_scope.semester = 1 (jsonb, no
-- migration needed; /exam-hubs/available already returns formalScope).
-- Recorded also in the transcription JSONs ("semester": "上學期") and
-- transcription.md. NOT in question_banks (that would need an endpoint change).
--
-- SCORE: 1 point per question = raw count. The paper's section weights are
-- I 20% + II 26% + III 30% + IV 16% + V 8% = 100, but the timed-attempt
-- endpoint scores 1 pt per correct answer; target_score = 88 (the number of
-- auto-scored questions in this migration, not the paper's 100).
-- Nothing converts to any other scale, no band / TOEIC / 學測 conversion,
-- no fake content.
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure.
-- Nothing for Wei to upload.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 87 for Q88). now() is
-- constant inside one transaction,
-- so without the offset all 87 rows would tie and ORDER BY created_at (the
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
--   Q1-16 Vocabulary: 16; Q17-46 Cloze: 30 (17-20 A4 revolution 4,
--   21-33 history of English 13, 34-46 Robert Frost 13); Q47-76
--   Blank-filling: 30 (47-56 okra 10, 57-66 sociable weaver 10, 67-76
--   microwave 10) — INCLUDED as type "fill", 1 blank each, 1 pt each;
--   Q77-84 Discourse Structure: 8 (77-80 electric cars 4, 81-84 flu 4);
--   Q85-88 Reading Comprehension: 4 (Taiwan road safety) — Q88 INCLUDED
--   as a free-point single (送分, delegated answer B "agreed").
-- TOTAL in this SQL: 88 questions (58 single + 30 fill), 1 hub, 1 bank.
-- TOTAL paper questions: 88 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: all 88 key entries read from the paper's PDF p.1
-- answer table (re-read upright from the rotated scan); none guessed.
-- Q88's key entry is 送分 (no letter); its answer B "agreed" is Wei's
-- delegation 2026-12-12, not a key letter — recorded, not guessed.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every blank-filling answer
-- code exists in its group option bank. Semantic spot-checks pass: e.g.
-- Q19 C (water — "Be water"), Q27 C (",many of which" — the comma is
-- part of the printed option), Q41 D (have been less traveled), Q73 AC
-- (rage — "all the rage"), Q85 D, Q86 C, Q87 C.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q24 options are mislabeled
-- in print — the third option reads "(B) has been progressing" where
-- "(C)" belongs; transcribed as A progressed / B has been progressed /
-- C has been progressing / D had been progressing, key B. (2) Q36 options
-- are mislabeled in print — the third option reads "(D) whether" where
-- "(C)" belongs; transcribed as A what / B which / C whether / D where,
-- key B. (3) Q87 says "Ray Young" but the passage says "Ray Yang";
-- both kept verbatim. (4) The key page header says 第03次期末考 while
-- the paper header says 期末考 — the third exam IS the final; exam_number
-- is 期末考. (5) PDF p.2 is a blank scan page; exam pages 1-6 are PDF
-- pp.3-8. (6) Q24 key B ("has been progressed") is grammatically odd
-- but it IS the key; the key is authoritative and was not second-guessed.
-- INCLUDED IN THIS SQL as type "fill" (transcribed-q47-76.json, key
-- codes resolved to their option-bank words; stem blanks are 4 x U+FF3F;
-- hint "" — the paper shows no letter hints). Each fill question also
-- carries metadata.wordBank — the group's printed option list in printed
-- order — so the timed exam can show the bank above the question (Wei
-- 2026-12-12: show the word bank). Display only, never scored.
--   Q47-56 ( Okra): 47 E, 48 AC, 49 C, 50 AD, 51 A, 52 BC, 53 AE, 54 B, 55 D, 56 AB
--   Q57-66 ( The sociable weaver): 57 C, 58 BC, 59 A, 60 AC, 61 D, 62 AD, 63 AB, 64 B, 65 E, 66 AE
--   Q67-76 ( The microwave oven): 67 AB, 68 D, 69 B, 70 AD, 71 A, 72 BC, 73 AC, 74 C, 75 AE, 76 E
-- Q88 (single-choice-shaped, "concurred" = confused/agreed/questioned/
--   declined): the key marks it 送分 — a free point with NO letter. Wei
--   delegated the correct answer 2026-12-12: B "agreed". It is INCLUDED
--   in this SQL with metadata.freePoint: true; the scorer always awards
--   its 1 point and the result card shows 「此題送分」.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$高三 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$3$r$, $r$senior$r$, $r$exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d$r$, $r$exam$r$, $r${"examHubId": "55c55dc1-e415-49a5-8ec3-88a81f2e071d"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d$r$);

-- Exam hub (published, any school, grade 3, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$55c55dc1-e415-49a5-8ec3-88a81f2e071d$r$::uuid, $r$高三 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 3, $r$期末考$r$, 88, NULL, NULL, $r$published$r$, $r$高三 上學期 第三次段考：88 題（58 題單選題＋30 題填充題），每題 1 分，滿分 88 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 3, "subject": "英文", "examNumber": "期末考", "semester": 1, "chapters": ["課本 L5、L6", "長春藤雜誌 11月 Week 4", "長春藤雜誌 12月 Week 1-3", "107-109年歷屆指考題"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 5280}$r$::jsonb, $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$55c55dc1-e415-49a5-8ec3-88a81f2e071d$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Considering the inefficiency of long work hours, the executive in chief decided to have the employees work just four days a week to ______ overall productivity.$r$, $r$["enhance", "extract", "investigate", "memorialize"]$r$::jsonb, $r$["enhance"]$r$::jsonb, $r$正確答案：(A)enhance。$r$, $r${"paperNumber": 1, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$a9218ea832baec3b2f51f339703f538c39733b5acf7cb870a9188ceb17b8e121$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a9218ea832baec3b2f51f339703f538c39733b5acf7cb870a9188ceb17b8e121$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Being deployed in the business society and the entertainment industry, the English language has become the ______ linguistic vehicle for communication.$r$, $r$["luxurious", "numerous", "dominant", "accidental"]$r$::jsonb, $r$["dominant"]$r$::jsonb, $r$正確答案：(C)dominant。$r$, $r${"paperNumber": 2, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$697be5833011a7531f0338abc12adaaa356afaafd6b4d662adfbebeafc20043b$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$697be5833011a7531f0338abc12adaaa356afaafd6b4d662adfbebeafc20043b$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$What the suspect said didn't ______ with how the victim described the crime scene, so the police didn't rule out the possibility that they had the wrong person.$r$, $r$["interact", "correspond", "empathize", "contrast"]$r$::jsonb, $r$["correspond"]$r$::jsonb, $r$正確答案：(B)correspond。$r$, $r${"paperNumber": 3, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$89471678ff8568ccf25cbc7514f34e408ff5fb843ec800c46e5be99df4c2def2$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$89471678ff8568ccf25cbc7514f34e408ff5fb843ec800c46e5be99df4c2def2$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$With the deletion of the r sound at the end of a syllable, it is not too difficult to make a ______ between British English and American English.$r$, $r$["revelation", "combination", "assertion", "distinction"]$r$::jsonb, $r$["distinction"]$r$::jsonb, $r$正確答案：(D)distinction。$r$, $r${"paperNumber": 4, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$f0b30bf677fc4a7651ab8750ce8e1bca2e7a78d157355a35ab0e2869f05f03ac$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f0b30bf677fc4a7651ab8750ce8e1bca2e7a78d157355a35ab0e2869f05f03ac$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In the long period of economic recession, paying for ______ bills would be a great burden for families that only have the income from one parent.$r$, $r$["classic", "utility", "fragment", "diversity"]$r$::jsonb, $r$["utility"]$r$::jsonb, $r$正確答案：(B)utility。$r$, $r${"paperNumber": 5, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$47e1090400e5836346a93bbc3599a0967c9f3d8b743c3036c100e8ddbb8c8b4f$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$47e1090400e5836346a93bbc3599a0967c9f3d8b743c3036c100e8ddbb8c8b4f$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Although James is recognized as the best footballer by his peers, he's still ______ by the fascinating shooting skills of the newcomer.$r$, $r$["humbled", "diminished", "fortified", "engaged"]$r$::jsonb, $r$["humbled"]$r$::jsonb, $r$正確答案：(A)humbled。$r$, $r${"paperNumber": 6, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$488c157d7673c85623dfa15d419f8352704413b8b980c34dd23293fdb7a365c0$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$488c157d7673c85623dfa15d419f8352704413b8b980c34dd23293fdb7a365c0$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Miss Yang believes positive feedback can boost learning motivation, so she always gives students ______ instead of reprimands.$r$, $r$["compromises", "nuisances", "capacities", "compliments"]$r$::jsonb, $r$["compliments"]$r$::jsonb, $r$正確答案：(D)compliments。$r$, $r${"paperNumber": 7, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$e13f613724f5ff319723a57fb0d085916f292390c0d1ccd54ca114dc741a3761$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e13f613724f5ff319723a57fb0d085916f292390c0d1ccd54ca114dc741a3761$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Being laid off in times of economic downturn, Gus finds his job prospects hopeless and ______.$r$, $r$["grim", "sturdy", "rigid", "coarse"]$r$::jsonb, $r$["grim"]$r$::jsonb, $r$正確答案：(A)grim。$r$, $r${"paperNumber": 8, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$e457a1aca8f0a34aa9b43d3de22c039468ac2601e4aa7b713e4e1b04425bacb8$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e457a1aca8f0a34aa9b43d3de22c039468ac2601e4aa7b713e4e1b04425bacb8$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The now well-known artist recalled deriving abundant artistic inspirations from seeing the waves in the ocean ______ under the sunset glow when he was at a young age.$r$, $r$["mingle", "resist", "glisten", "doom"]$r$::jsonb, $r$["glisten"]$r$::jsonb, $r$正確答案：(C)glisten。$r$, $r${"paperNumber": 9, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$7ac631f4d4df2e63182aa01e8c7bde382607898ac5465d87b8c3b6050ecfd975$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7ac631f4d4df2e63182aa01e8c7bde382607898ac5465d87b8c3b6050ecfd975$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Being a good leader not only needs to give ______ criticism but requires humility to listen for different opinions.$r$, $r$["peculiar", "constructive", "barren", "unethical"]$r$::jsonb, $r$["constructive"]$r$::jsonb, $r$正確答案：(B)constructive。$r$, $r${"paperNumber": 10, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$502612dc5c24665af2c7b614430b63b926b7f86793e2b9dc443bc63c9c8f86b9$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$502612dc5c24665af2c7b614430b63b926b7f86793e2b9dc443bc63c9c8f86b9$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$After signing up for the membership of a streaming TV service, Kathereen has watched again and again every ______ of her favorite drama series.$r$, $r$["director", "episode", "disposal", "contract"]$r$::jsonb, $r$["episode"]$r$::jsonb, $r$正確答案：(B)episode。$r$, $r${"paperNumber": 11, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$adb78dec5368c2521200c9226221c3bc1984585e25a4c2cd28965ca76da84ea2$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$adb78dec5368c2521200c9226221c3bc1984585e25a4c2cd28965ca76da84ea2$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Dr. Martin Luther King's speech ______ a huge response from the general public in the United States and pushed forward the Civil Rights Movement in the 1960's.$r$, $r$["triggered", "dampened", "postponed", "interrupted"]$r$::jsonb, $r$["triggered"]$r$::jsonb, $r$正確答案：(A)triggered。$r$, $r${"paperNumber": 12, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$6c798dd829dcd57b840d708779c9814176f73a521d37a231971a0aeba2dc1b6d$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6c798dd829dcd57b840d708779c9814176f73a521d37a231971a0aeba2dc1b6d$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In the world-renowned Sherlock Holmes series, Sherlock's best friend, Dr. Watson, was the first-person ______ of the story, telling readers how the quick-minded detective solved each mysterious case.$r$, $r$["author", "narrator", "inspector", "contractor"]$r$::jsonb, $r$["narrator"]$r$::jsonb, $r$正確答案：(B)narrator。$r$, $r${"paperNumber": 13, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$6af0f870806043d3e063dc08b1a6abb5e94fde1dae45ce4bad0d8ba18061c118$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6af0f870806043d3e063dc08b1a6abb5e94fde1dae45ce4bad0d8ba18061c118$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Not only ______ in judgment but also shy in expressing his opinions, the team leader failed to win the trust and confidence of the teammates.$r$, $r$["respectable", "spectacular", "magnificent", "indecisive"]$r$::jsonb, $r$["indecisive"]$r$::jsonb, $r$正確答案：(D)indecisive。$r$, $r${"paperNumber": 14, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$518641b09334f628933f3f08cdceec7b33cf863f15135e2fd742a637287d4790$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$518641b09334f628933f3f08cdceec7b33cf863f15135e2fd742a637287d4790$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Animals that stay in groups are more likely to find food and detect danger than a ______ animal— multiple pairs of eyes are better than one.$r$, $r$["constructive", "desperate", "distinctive", "solitary"]$r$::jsonb, $r$["solitary"]$r$::jsonb, $r$正確答案：(D)solitary。$r$, $r${"paperNumber": 15, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$92f9751b5e6e56a12324f1266ea9b23a7cad62d6b75fa63a9786ed1fd0071d9a$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$92f9751b5e6e56a12324f1266ea9b23a7cad62d6b75fa63a9786ed1fd0071d9a$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Engineers of NASA had been working for days to ______ the source of the problem in the propeller before the successful launch of the space shuttle.$r$, $r$["conceal", "decline", "infect", "locate"]$r$::jsonb, $r$["locate"]$r$::jsonb, $r$正確答案：(D)locate。$r$, $r${"paperNumber": 16, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1"}$r$::jsonb, $r$9645971b8415a7de421cea2bf95ed698533a9b2e32fd6f3f15ebd187c1730ed7$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9645971b8415a7de421cea2bf95ed698533a9b2e32fd6f3f15ebd187c1730ed7$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
"We don't want lockdowns, we want freedom," protesters sang in Shanghai on Sunday, repeating the slogans of "Bridge Man", the lone dissident who unfurled a banner from Beijing's Si-Tung Bridge in October. "We don't want to be slaves, we want to be citizens."

The protests that have swept across China in late November have no clearly __17__ leaders. They are driven by what appears to be spontaneous localized responses to COVID-19 measures. But behind internet firewalls, they are loosely coordinated via the messaging service Telegram. So far, they have gained maximum visibility on social media by using clearly identifiable symbols such as blank pieces of paper without gathering huge crowds and risking a deadly __18__ by the armed forces.

They are calling it the "A4 revolution". "They learned something from Hong Kong," said Chongyi Feng, an associate professor of Chinese politics at the University of Technology, Sydney. "Be __19__." The tactic allows protesters in smaller groups to be fluid and flexible. Thousands have gathered in a dozen cities and some have been detained, including BBC reporter Edward Lawrence on the last Sunday of November.

People are holding up blank sheets of paper instead of signs with clear messages. The blank papers, in this case, are both the message and the medium. They symbolize government censorship of free speech and are used as __20__ in response to China's incredibly strict policies against dissent. By avoiding the use of any potentially triggering words, the protestors are able to avoid being arrested — at least, for now.

The protests that have swept across China in late November have no clearly __17__ leaders.$r$, $r$["identifiable", "forcible", "invisible", "tolerable"]$r$::jsonb, $r$["identifiable"]$r$::jsonb, $r$正確答案：(A)identifiable。$r$, $r${"paperNumber": 17, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "17-20"}$r$::jsonb, $r$bdfb976fb6dc8d590ec0d88d4361961349bc4c83f31a590d291e57c335a25cb3$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bdfb976fb6dc8d590ec0d88d4361961349bc4c83f31a590d291e57c335a25cb3$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
"We don't want lockdowns, we want freedom," protesters sang in Shanghai on Sunday, repeating the slogans of "Bridge Man", the lone dissident who unfurled a banner from Beijing's Si-Tung Bridge in October. "We don't want to be slaves, we want to be citizens."

The protests that have swept across China in late November have no clearly __17__ leaders. They are driven by what appears to be spontaneous localized responses to COVID-19 measures. But behind internet firewalls, they are loosely coordinated via the messaging service Telegram. So far, they have gained maximum visibility on social media by using clearly identifiable symbols such as blank pieces of paper without gathering huge crowds and risking a deadly __18__ by the armed forces.

They are calling it the "A4 revolution". "They learned something from Hong Kong," said Chongyi Feng, an associate professor of Chinese politics at the University of Technology, Sydney. "Be __19__." The tactic allows protesters in smaller groups to be fluid and flexible. Thousands have gathered in a dozen cities and some have been detained, including BBC reporter Edward Lawrence on the last Sunday of November.

People are holding up blank sheets of paper instead of signs with clear messages. The blank papers, in this case, are both the message and the medium. They symbolize government censorship of free speech and are used as __20__ in response to China's incredibly strict policies against dissent. By avoiding the use of any potentially triggering words, the protestors are able to avoid being arrested — at least, for now.

So far, they have gained maximum visibility on social media by using clearly identifiable symbols such as blank pieces of paper without gathering huge crowds and risking a deadly __18__ by the armed forces.$r$, $r$["takeover", "breakaway", "turnaround", "crackdown"]$r$::jsonb, $r$["crackdown"]$r$::jsonb, $r$正確答案：(D)crackdown。$r$, $r${"paperNumber": 18, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "17-20"}$r$::jsonb, $r$891061f2bb5d16753de1158431990f19f31ef32675f3db44df929b426bc58401$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$891061f2bb5d16753de1158431990f19f31ef32675f3db44df929b426bc58401$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
"We don't want lockdowns, we want freedom," protesters sang in Shanghai on Sunday, repeating the slogans of "Bridge Man", the lone dissident who unfurled a banner from Beijing's Si-Tung Bridge in October. "We don't want to be slaves, we want to be citizens."

The protests that have swept across China in late November have no clearly __17__ leaders. They are driven by what appears to be spontaneous localized responses to COVID-19 measures. But behind internet firewalls, they are loosely coordinated via the messaging service Telegram. So far, they have gained maximum visibility on social media by using clearly identifiable symbols such as blank pieces of paper without gathering huge crowds and risking a deadly __18__ by the armed forces.

They are calling it the "A4 revolution". "They learned something from Hong Kong," said Chongyi Feng, an associate professor of Chinese politics at the University of Technology, Sydney. "Be __19__." The tactic allows protesters in smaller groups to be fluid and flexible. Thousands have gathered in a dozen cities and some have been detained, including BBC reporter Edward Lawrence on the last Sunday of November.

People are holding up blank sheets of paper instead of signs with clear messages. The blank papers, in this case, are both the message and the medium. They symbolize government censorship of free speech and are used as __20__ in response to China's incredibly strict policies against dissent. By avoiding the use of any potentially triggering words, the protestors are able to avoid being arrested — at least, for now.

"Be __19__."$r$, $r$["iceberg", "mountain", "water", "volcano"]$r$::jsonb, $r$["water"]$r$::jsonb, $r$正確答案：(C)water。$r$, $r${"paperNumber": 19, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "17-20"}$r$::jsonb, $r$913f864023a3429854309241a5393c656afd2b1b85abe79fc69b6eb98e4aee36$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$913f864023a3429854309241a5393c656afd2b1b85abe79fc69b6eb98e4aee36$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 17-20 題】
"We don't want lockdowns, we want freedom," protesters sang in Shanghai on Sunday, repeating the slogans of "Bridge Man", the lone dissident who unfurled a banner from Beijing's Si-Tung Bridge in October. "We don't want to be slaves, we want to be citizens."

The protests that have swept across China in late November have no clearly __17__ leaders. They are driven by what appears to be spontaneous localized responses to COVID-19 measures. But behind internet firewalls, they are loosely coordinated via the messaging service Telegram. So far, they have gained maximum visibility on social media by using clearly identifiable symbols such as blank pieces of paper without gathering huge crowds and risking a deadly __18__ by the armed forces.

They are calling it the "A4 revolution". "They learned something from Hong Kong," said Chongyi Feng, an associate professor of Chinese politics at the University of Technology, Sydney. "Be __19__." The tactic allows protesters in smaller groups to be fluid and flexible. Thousands have gathered in a dozen cities and some have been detained, including BBC reporter Edward Lawrence on the last Sunday of November.

People are holding up blank sheets of paper instead of signs with clear messages. The blank papers, in this case, are both the message and the medium. They symbolize government censorship of free speech and are used as __20__ in response to China's incredibly strict policies against dissent. By avoiding the use of any potentially triggering words, the protestors are able to avoid being arrested — at least, for now.

They symbolize government censorship of free speech and are used as __20__ in response to China's incredibly strict policies against dissent.$r$, $r$["workarounds", "catchphrases", "keepsakes", "goalkeepers"]$r$::jsonb, $r$["workarounds"]$r$::jsonb, $r$正確答案：(A)workarounds。$r$, $r${"paperNumber": 20, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "17-20"}$r$::jsonb, $r$43426ba3584c358fb4a665ffc9adb83668b1195843f372b112dc95b5e53720cd$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$43426ba3584c358fb4a665ffc9adb83668b1195843f372b112dc95b5e53720cd$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies.$r$, $r$["resided", "to reside", "to be resided", "residing"]$r$::jsonb, $r$["residing"]$r$::jsonb, $r$正確答案：(D)residing。$r$, $r${"paperNumber": 21, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$66235a125d81ec4f6293e12ddfc196c3fb5f291502518f48b5ce3c746735e61b$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$66235a125d81ec4f6293e12ddfc196c3fb5f291502518f48b5ce3c746735e61b$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language.$r$, $r$["served as", "be served as", "to serve as", "serve as"]$r$::jsonb, $r$["serve as"]$r$::jsonb, $r$正確答案：(D)serve as。$r$, $r${"paperNumber": 22, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$e37996762d3c271aa256367117f5cc5fe767ae7fa555e583830c0e4944ac55d9$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e37996762d3c271aa256367117f5cc5fe767ae7fa555e583830c0e4944ac55d9$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.$r$, $r$["those", "no matter who", "whoever", "whomever"]$r$::jsonb, $r$["whoever"]$r$::jsonb, $r$正確答案：(C)whoever。$r$, $r${"paperNumber": 23, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$c26ff07ef7ae4c5baaede329436b3390fc43db6ed58a91618219fa13ee30956f$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c26ff07ef7ae4c5baaede329436b3390fc43db6ed58a91618219fa13ee30956f$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English.$r$, $r$["progressed", "has been progressed", "has been progressing", "had been progressing"]$r$::jsonb, $r$["has been progressed"]$r$::jsonb, $r$正確答案：(B)has been progressed。$r$, $r${"paperNumber": 24, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$74d1d6b940f497156daa2845df4e8e34668865f4930e66654ffba81923fe3430$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$74d1d6b940f497156daa2845df4e8e34668865f4930e66654ffba81923fe3430$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D.$r$, $r$["derived from", "resulted in", "set apart", "ended up in"]$r$::jsonb, $r$["derived from"]$r$::jsonb, $r$正確答案：(A)derived from。$r$, $r${"paperNumber": 25, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$6a38ad96cc27dacb36b75ab61285f572c506118484f611d7e7e44d39074ee49b$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a38ad96cc27dacb36b75ab61285f572c506118484f611d7e7e44d39074ee49b$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being.$r$, $r$["what", "for which", "which", "where"]$r$::jsonb, $r$["what"]$r$::jsonb, $r$正確答案：(A)what。$r$, $r${"paperNumber": 26, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$260306dfc97559a7cc2278af4a715d32b802175f598ac209f51aa33669794bd5$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$260306dfc97559a7cc2278af4a715d32b802175f598ac209f51aa33669794bd5$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire."$r$, $r$["many of them", "many of which", ",many of which", "and many of which"]$r$::jsonb, $r$[",many of which"]$r$::jsonb, $r$正確答案：(C),many of which。$r$, $r${"paperNumber": 27, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$4710d81ba38aaa6d84f0274516a7ab123fe0fa652f239469cefff10081aa1899$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4710d81ba38aaa6d84f0274516a7ab123fe0fa652f239469cefff10081aa1899$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available.$r$, $r$["what", "where", "which", "when"]$r$::jsonb, $r$["when"]$r$::jsonb, $r$正確答案：(D)when。$r$, $r${"paperNumber": 28, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$8fbe8cd80f172079a6a31015f35325cad6f17897cc2005321cf5a7f4b2338859$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8fbe8cd80f172079a6a31015f35325cad6f17897cc2005321cf5a7f4b2338859$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements.$r$, $r$["in brief", "at will", "in part", "at most"]$r$::jsonb, $r$["in part"]$r$::jsonb, $r$正確答案：(C)in part。$r$, $r${"paperNumber": 29, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$1cc0a259c18c96c90f392341d22c03326b10ea84b314c9679d19dea9a1f86287$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1cc0a259c18c96c90f392341d22c03326b10ea84b314c9679d19dea9a1f86287$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.$r$, $r$["whenever", "that", "what", "which"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(B)that。$r$, $r${"paperNumber": 30, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$465fa6f2eb2e1419b0309d6133ae1804bc3c4cb587f7d8f7ba904593456c5dcd$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$465fa6f2eb2e1419b0309d6133ae1804bc3c4cb587f7d8f7ba904593456c5dcd$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

Nowadays, English continues to __(31)__ and has been impacted by local languages.$r$, $r$["alleviate", "vibrate", "benefit", "evolve"]$r$::jsonb, $r$["evolve"]$r$::jsonb, $r$正確答案：(D)evolve。$r$, $r${"paperNumber": 31, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$e16ae92af3433c579e4aee358f20bd37e0c8a76d5cbbb23db77b068a90494c01$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e16ae92af3433c579e4aee358f20bd37e0c8a76d5cbbb23db77b068a90494c01$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

__(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate.$r$, $r$["Although", "Despite", "As with", "In terms of"]$r$::jsonb, $r$["Despite"]$r$::jsonb, $r$正確答案：(B)Despite。$r$, $r${"paperNumber": 32, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$408fa58ecbf65c2a4630e4c9c53f529c63849391ca8ea88094ea00809db184eb$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$408fa58ecbf65c2a4630e4c9c53f529c63849391ca8ea88094ea00809db184eb$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-33 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question—why do we study English?—is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __(21)__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __(22)__ their official language. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __(23)__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English __(24)__ for the course of 1500 years and it can be categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __(25)__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __(26)__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __(27)__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __(28)__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __(29)__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __(30)__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __(31)__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __(32)__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.

__(33)__ you go, you will find English an indispensable tool to connect with the rest of the world.$r$, $r$["No matter whether", "Even if", "As long as", "Wherever"]$r$::jsonb, $r$["Wherever"]$r$::jsonb, $r$正確答案：(D)Wherever。$r$, $r${"paperNumber": 33, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "21-33"}$r$::jsonb, $r$03dd9550716b8917cc8326dc7b393e3f0bdbe3eddadaa3ff9ca8f28f1f989120$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$03dd9550716b8917cc8326dc7b393e3f0bdbe3eddadaa3ff9ca8f28f1f989120$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

He has __34__ his reputation as one of the most legendary American poets of the twentieth century.$r$, $r$["collaborated", "contemplated", "stimulated", "established"]$r$::jsonb, $r$["established"]$r$::jsonb, $r$正確答案：(D)established。$r$, $r${"paperNumber": 34, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$4fb24cf3322ad9df843e636afa45909ecc5b62f3db77fc95271cdb8cd7b40d6f$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4fb24cf3322ad9df843e636afa45909ecc5b62f3db77fc95271cdb8cd7b40d6f$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

__35__, he is the only poet that has won the Pulitzer Prize for Poetry four times.$r$, $r$["As a matter of fact", "Nevertheless", "On the contrary", "Instead"]$r$::jsonb, $r$["As a matter of fact"]$r$::jsonb, $r$正確答案：(A)As a matter of fact。$r$, $r${"paperNumber": 35, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$a93eaa84bad520e0d7d3c25af35a2bef7e48a8e97e1d0d69d34faf144291d194$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a93eaa84bad520e0d7d3c25af35a2bef7e48a8e97e1d0d69d34faf144291d194$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

"He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding."$r$, $r$["what", "which", "whether", "where"]$r$::jsonb, $r$["which"]$r$::jsonb, $r$正確答案：(B)which。$r$, $r${"paperNumber": 36, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$e592096443333f40440c8cbb91db017573a7a58193c01cb64e93f849bbafd02d$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e592096443333f40440c8cbb91db017573a7a58193c01cb64e93f849bbafd02d$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them.$r$, $r$["compared to", "resorted to", "appealed to", "applied to"]$r$::jsonb, $r$["appealed to"]$r$::jsonb, $r$正確答案：(C)appealed to。$r$, $r${"paperNumber": 37, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$368b94fdf23de25af676cce22c753fe4636fb39eda22be500bc1d4515ab9e289$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$368b94fdf23de25af676cce22c753fe4636fb39eda22be500bc1d4515ab9e289$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature.$r$, $r$["made", "make", "to make", "making"]$r$::jsonb, $r$["making"]$r$::jsonb, $r$正確答案：(D)making。$r$, $r${"paperNumber": 38, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$e8387ef1d59b880cc01a40c07f968d571adec98a9ad6b7da6af55ad52afbbb10$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8387ef1d59b880cc01a40c07f968d571adec98a9ad6b7da6af55ad52afbbb10$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route.$r$, $r$["can have enjoyed", "can enjoy", "could have enjoyed", "could enjoy"]$r$::jsonb, $r$["could have enjoyed"]$r$::jsonb, $r$正確答案：(C)could have enjoyed。$r$, $r${"paperNumber": 39, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$18f85effea034fd784d8100e73ca95cd2ea1c2f6ff5252c60d15ddca7d23078b$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$18f85effea034fd784d8100e73ca95cd2ea1c2f6ff5252c60d15ddca7d23078b$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Frost's poem, which depicts the dilemma of decision-making, was __40__.$r$, $r$["likewise interrupted", "thus inspired", "likewise interpreted", "thus interrupted"]$r$::jsonb, $r$["thus inspired"]$r$::jsonb, $r$正確答案：(B)thus inspired。$r$, $r${"paperNumber": 40, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$a4d675d84566431e1170832993822814b4901b0a183557817e2a5cbc88c96098$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a4d675d84566431e1170832993822814b4901b0a183557817e2a5cbc88c96098$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Ultimately, he selects the one that seems to __41__.$r$, $r$["less travel", "be less traveled", "have less traveled", "have been less traveled"]$r$::jsonb, $r$["have been less traveled"]$r$::jsonb, $r$正確答案：(D)have been less traveled。$r$, $r${"paperNumber": 41, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$1afbd20e8bd4a5d579b802f48599245a20ef560e0744d651b61c42c77e45c5bd$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1afbd20e8bd4a5d579b802f48599245a20ef560e0744d651b61c42c77e45c5bd$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later.$r$, $r$["little", "a little", "few", "a few"]$r$::jsonb, $r$["little"]$r$::jsonb, $r$正確答案：(A)little。$r$, $r${"paperNumber": 42, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$e75da26abee787c87f1028891c77506c9052d12d33aca46eaab6ae0ffa5d15f3$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e75da26abee787c87f1028891c77506c9052d12d33aca46eaab6ae0ffa5d15f3$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.$r$, $r$["symbolize", "symbolizes", "symbolized", "symbolizing"]$r$::jsonb, $r$["symbolizing"]$r$::jsonb, $r$正確答案：(D)symbolizing。$r$, $r${"paperNumber": 43, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$0d03bac6f9232ae3a9eb91a3d79b4f645212e64da25795c2bd7c2b304b3371f6$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0d03bac6f9232ae3a9eb91a3d79b4f645212e64da25795c2bd7c2b304b3371f6$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

In times of distress or hardship, people often look back on the moments when they __44__ with important choices.$r$, $r$["confronted", "confronting", "were confronted", "were confronting"]$r$::jsonb, $r$["were confronted"]$r$::jsonb, $r$正確答案：(C)were confronted。$r$, $r${"paperNumber": 44, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$a4b109a4326c250ffbd91c058faf1813081a04b1babfa207ab2f855f1db86745$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a4b109a4326c250ffbd91c058faf1813081a04b1babfa207ab2f855f1db86745$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not.$r$, $r$["get hold of", "let go of", "catch glimpse of", "take note of"]$r$::jsonb, $r$["let go of"]$r$::jsonb, $r$正確答案：(B)let go of。$r$, $r${"paperNumber": 45, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$9f3372d9db3c73c84c2453d76f6830c830ab1f756a1203f897382a3c2560d300$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f3372d9db3c73c84c2453d76f6830c830ab1f756a1203f897382a3c2560d300$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 34-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __34__ his reputation as one of the most legendary American poets of the twentieth century. __35__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __36__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __37__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __38__ them great works of literature. "The Road Not Taken" is a prime example of this.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was __40__.

In this poem, the speaker is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will, at any rate, be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision.$r$, $r$["recognize", "reserve", "reverse", "recommend"]$r$::jsonb, $r$["reverse"]$r$::jsonb, $r$正確答案：(C)reverse。$r$, $r${"paperNumber": 46, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "34-46"}$r$::jsonb, $r$0847cd566b7a868fc99dc5c95b53028c7da235c22d8f3c64fc97654605ab97bb$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0847cd566b7a868fc99dc5c95b53028c7da235c22d8f3c64fc97654605ab97bb$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

Its ＿＿＿＿ is fuzzy and velvet-like, while it features white seeds inside.$r$, $r$[]$r$::jsonb, $r$["exterior"]$r$::jsonb, $r$正確答案：exterior。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["exterior"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$ea4feb35769deb05f53049b6d1af035b244c6aab79b62693b11c6fa466d50849$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea4feb35769deb05f53049b6d1af035b244c6aab79b62693b11c6fa466d50849$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

It has a ＿＿＿＿ shape and thus is sometimes referred to as a lady's finger.$r$, $r$[]$r$::jsonb, $r$["slender"]$r$::jsonb, $r$正確答案：slender。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["slender"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$abf676429e03b6a4d85ff8940fd582fa6df8f73e0407842670b48556ef9f6096$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$abf676429e03b6a4d85ff8940fd582fa6df8f73e0407842670b48556ef9f6096$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

Okra is ＿＿＿＿ to Ethiopia.$r$, $r$[]$r$::jsonb, $r$["indigenous"]$r$::jsonb, $r$正確答案：indigenous。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["indigenous"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$cf884ba224cab0d954a7f66ec6afff8274652b289db9e052108a67d2ef86b689$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf884ba224cab0d954a7f66ec6afff8274652b289db9e052108a67d2ef86b689$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

Deep-frying or pickling it can reduce or even ＿＿＿＿ this problem.$r$, $r$[]$r$::jsonb, $r$["eliminate"]$r$::jsonb, $r$正確答案：eliminate。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["eliminate"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$7a087b32afa9d4022ab8d9f487c0b8a442f2f4273440cec51a0d875c628aeb6a$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7a087b32afa9d4022ab8d9f487c0b8a442f2f4273440cec51a0d875c628aeb6a$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

It has lots of vitamins, which helps to ＿＿＿＿ the immune system.$r$, $r$[]$r$::jsonb, $r$["boost"]$r$::jsonb, $r$正確答案：boost。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["boost"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$f1faf8ef4593bbefa322b002fbad358e9ce86b1c2f4415cb73e338c1d4f26d1a$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f1faf8ef4593bbefa322b002fbad358e9ce86b1c2f4415cb73e338c1d4f26d1a$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

The food also has multiple nutrients that assist in reducing ＿＿＿＿ and stress.$r$, $r$[]$r$::jsonb, $r$["fatigue"]$r$::jsonb, $r$正確答案：fatigue。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["fatigue"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$371587c0a9411e6360029040bec9e9a090ee610f9e24de8637ce69055c88de57$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$371587c0a9411e6360029040bec9e9a090ee610f9e24de8637ce69055c88de57$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

Scientists have been experimenting with ＿＿＿＿ from plants to remove microplastics from polluted water.$r$, $r$[]$r$::jsonb, $r$["extracts"]$r$::jsonb, $r$正確答案：extracts。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["extracts"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$75e085088312e24256bd0b6b4d3f6ea4ccf773f9a1aa2cc30c599312d7a4a533$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$75e085088312e24256bd0b6b4d3f6ea4ccf773f9a1aa2cc30c599312d7a4a533$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

Scientists currently ＿＿＿＿ off tiny plastic pieces that are floating on top of the water to remove microplastics.$r$, $r$[]$r$::jsonb, $r$["skim"]$r$::jsonb, $r$正確答案：skim。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["skim"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$7dd598762b14a892630f3bbbb140b34cd50c3291b04aabc0bdb1346b5ca327ec$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7dd598762b14a892630f3bbbb140b34cd50c3291b04aabc0bdb1346b5ca327ec$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

Yet, this only removes some ＿＿＿＿ of the waste; a large proportion of the pollutant will still be in the water.$r$, $r$[]$r$::jsonb, $r$["fractions"]$r$::jsonb, $r$正確答案：fractions。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["fractions"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$a450fcb9cd0560c69b2bf424099843961500db3aa9a58a15e946d63c013ec5fb$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a450fcb9cd0560c69b2bf424099843961500db3aa9a58a15e946d63c013ec5fb$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 47-56 題】
To those who are used to common ingredients like tomatoes, carrots, or onions, okra can be daunting. Its __47__ is fuzzy and velvet-like, while it features white seeds inside. While many people think of it as a vegetable, technically it is a fruit. It has a __48__ shape and thus is sometimes referred to as a lady's finger.

Okra is __49__ to Ethiopia. After the start of the slave trade centuries ago, it spread and now is eaten around the globe. It can be prepared in numerous ways. Some cooking methods give it a slimy texture, which many people dislike. Deep-frying or pickling it can reduce or even __50__ this problem. No matter how it is consumed, okra is a healthy food. It has lots of vitamins, which helps to __51__ the immune system. The food also has multiple nutrients that assist in reducing __52__ and stress. In addition, it can also sharpen eyesight. No wonder it is considered one of the healthiest foods in the world!

Okra is not only good for health, but also beneficial for the environment. Scientists have been experimenting with __53__ from plants to remove microplastics from polluted water. They ended up discovering that okra goo is a solution. Scientists currently __54__ off tiny plastic pieces that are floating on top of the water to remove microplastics. Yet, this only removes some __55__ of the waste; a large proportion of the pollutant will still be in the water. Scientists have discovered that okra goo can __56__ to microplastics. This makes okra great for filtering water. Hopefully, okra can be used to help keep us healthy in the future.

Scientists have discovered that okra goo can ＿＿＿＿ to microplastics.$r$, $r$[]$r$::jsonb, $r$["bind"]$r$::jsonb, $r$正確答案：bind。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["bind"]}], "wordBank": ["(A) boost", "(B) skim", "(C) indigenous", "(D) fractions", "(E) exterior", "(AB) bind", "(AC) slender", "(AD) eliminate", "(AE) extracts", "(BC) fatigue"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$5e670f8f2d537604d9b444a8d008132e7862894295cd2c9f4be650b242dca1d7$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5e670f8f2d537604d9b444a8d008132e7862894295cd2c9f4be650b242dca1d7$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

It can be found in many parts of southern Africa, ＿＿＿＿ in the countries of South Africa, Botswana, and Namibia.$r$, $r$[]$r$::jsonb, $r$["specifically"]$r$::jsonb, $r$正確答案：specifically。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["specifically"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$9b2fa358fca97f5446b193074b61c952712d5c8ecbe9b87e358ed61a767c17b8$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b2fa358fca97f5446b193074b61c952712d5c8ecbe9b87e358ed61a767c17b8$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

The ＿＿＿＿ are protected with spikes of sharp straw that are used to keep invaders out.$r$, $r$[]$r$::jsonb, $r$["entrances"]$r$::jsonb, $r$正確答案：entrances。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["entrances"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$004aa2950073807277429b8acd7112a0d8d22b60330a4bb267493d5eee8d4e5b$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$004aa2950073807277429b8acd7112a0d8d22b60330a4bb267493d5eee8d4e5b$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

The nests often ＿＿＿＿ haystacks and can be found hanging from trees or on telephone poles.$r$, $r$[]$r$::jsonb, $r$["resemble"]$r$::jsonb, $r$正確答案：resemble。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["resemble"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4cfb2934642b9dea61f259a81b6ec58776d3777b9ec67c5424a22d2efaca7848$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4cfb2934642b9dea61f259a81b6ec58776d3777b9ec67c5424a22d2efaca7848$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

Anywhere from 10 to 500 ＿＿＿＿ birds can reside within one nest.$r$, $r$[]$r$::jsonb, $r$["individual"]$r$::jsonb, $r$正確答案：individual。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["individual"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$b6f2780428c15ee01d036ca74ecacf4ad465fbd9b1dfeaaeaea19852d3ec60b9$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b6f2780428c15ee01d036ca74ecacf4ad465fbd9b1dfeaaeaea19852d3ec60b9$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

Some nests have been ＿＿＿＿ inhabited for up to 100 years.$r$, $r$[]$r$::jsonb, $r$["continuously"]$r$::jsonb, $r$正確答案：continuously。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["continuously"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$2485d198a881b3c7b3a2dff072122ec170a75b39d0e197871159a9bac1207742$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2485d198a881b3c7b3a2dff072122ec170a75b39d0e197871159a9bac1207742$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

The large nests help sociable weavers survive the harsh desert ＿＿＿＿ of the region they live in.$r$, $r$[]$r$::jsonb, $r$["elements"]$r$::jsonb, $r$正確答案：elements。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["elements"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$cee9c630391104cef9abe54469de0374f239e265b182a7c5d9f98c5b8ed5f14f$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cee9c630391104cef9abe54469de0374f239e265b182a7c5d9f98c5b8ed5f14f$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

They get the ＿＿＿＿ they require to survive from their food.$r$, $r$[]$r$::jsonb, $r$["moisture"]$r$::jsonb, $r$正確答案：moisture。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["moisture"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$7b929ea25a74fb0331dec9d217aa437911bd116689f7820eb1707ba40179c08f$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7b929ea25a74fb0331dec9d217aa437911bd116689f7820eb1707ba40179c08f$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

Insects ＿＿＿＿ 80 percent of their diet, while the rest comes from grass seeds.$r$, $r$[]$r$::jsonb, $r$["make up"]$r$::jsonb, $r$正確答案：make up。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["make up"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$94c8c5a4a34d311d5e881e306fcef95e694c969be58c608136e9aa7620049ad6$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$94c8c5a4a34d311d5e881e306fcef95e694c969be58c608136e9aa7620049ad6$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

In fact, ＿＿＿＿ other animal species use these nests in some way or another.$r$, $r$[]$r$::jsonb, $r$["multiple"]$r$::jsonb, $r$正確答案：multiple。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["multiple"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$251c8a4f29e7a59e8bedb33d45d0104f17696470efcb16c2d289e766e2aaa5f0$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$251c8a4f29e7a59e8bedb33d45d0104f17696470efcb16c2d289e766e2aaa5f0$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 57-66 題】
The sociable weaver is a species of bird best known for making large, intricate nests. It can be found in many parts of southern Africa, __57__ in the countries of South Africa, Botswana, and Namibia.

What sets sociable weavers apart from other birds are the incredible nests they build. Many different materials are used to make these unique structures. Hard twigs form the roof, while soft grasses are used for nesting chambers. The __58__ are protected with spikes of sharp straw that are used to keep invaders out. The nests often __59__ haystacks and can be found hanging from trees or on telephone poles. Anywhere from 10 to 500 __60__ birds can reside within one nest. Some nests have been __61__ inhabited for up to 100 years.

The large nests help sociable weavers survive the harsh desert __62__ of the region they live in. The birds have adapted to their environment in other ways too. For one thing, they need less water than most birds. In fact, most sociable weavers never drink water. They get the __63__ they require to survive from their food. Insects __64__ 80 percent of their diet, while the rest comes from grass seeds.

The massive nests are not only used by sociable weavers. In fact, __65__ other animal species use these nests in some way or another. Pygmy falcons, for example, completely __66__ the nests for their homes. The two bird species can often be seen nesting side by side. Larger birds like vultures, owls, and eagles dwell on nests' roofs. This shows how vital sociable weavers are to their habitat.

Pygmy falcons, for example, completely ＿＿＿＿ the nests for their homes.$r$, $r$[]$r$::jsonb, $r$["rely on"]$r$::jsonb, $r$正確答案：rely on。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["rely on"]}], "wordBank": ["(A) resemble", "(B) make up", "(C) specifically", "(D) continuously", "(E) multiple", "(AB) moisture", "(AC) individual", "(AD) elements", "(AE) rely on", "(BC) entrances"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$49088d0ef2106af8b78a304e91ef870daa93638754438273da9718d7c2c12f28$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$49088d0ef2106af8b78a304e91ef870daa93638754438273da9718d7c2c12f28$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

However, few people know the interesting story of this ＿＿＿＿ invention.$r$, $r$[]$r$::jsonb, $r$["remarkable"]$r$::jsonb, $r$正確答案：remarkable。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["remarkable"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$1e00acd4c7d145c1ea062376885ac9aa1772803d764bc03015e95b85d1403094$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1e00acd4c7d145c1ea062376885ac9aa1772803d764bc03015e95b85d1403094$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

It might come as a surprise that the microwave oven was born in a ＿＿＿＿ where people were working to create military weapons.$r$, $r$[]$r$::jsonb, $r$["laboratory"]$r$::jsonb, $r$正確答案：laboratory。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["laboratory"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4d524048a7e2844b3a2b9f7e8916043097152b87be0c8347d081a66431833ed6$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4d524048a7e2844b3a2b9f7e8916043097152b87be0c8347d081a66431833ed6$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a ＿＿＿＿ that causes electromagnetic waves to vibrate.$r$, $r$[]$r$::jsonb, $r$["device"]$r$::jsonb, $r$正確答案：device。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["device"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$3da376fd968356788e7167f1cd11348aca1e2bc84ae53df0fcb6a799c8e0284b$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3da376fd968356788e7167f1cd11348aca1e2bc84ae53df0fcb6a799c8e0284b$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

One day while he was trying to ＿＿＿＿ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely.$r$, $r$[]$r$::jsonb, $r$["boost"]$r$::jsonb, $r$正確答案：boost。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["boost"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$9a113f728f8f99141c8a77760fbe6719bc39a04d29dfcbd641d9449b1e20298c$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9a113f728f8f99141c8a77760fbe6719bc39a04d29dfcbd641d9449b1e20298c$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

Curious, he ＿＿＿＿ with other foods like eggs and corn kernels to test the ability of the vibrating waves.$r$, $r$[]$r$::jsonb, $r$["experimented"]$r$::jsonb, $r$正確答案：experimented。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["experimented"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$a23e8f7472d07e36619f35052b63fb8723fee823d41851134ca51b96dacc586e$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a23e8f7472d07e36619f35052b63fb8723fee823d41851134ca51b96dacc586e$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

Once he understood the process well, he filed the ＿＿＿＿ for the first microwave oven.$r$, $r$[]$r$::jsonb, $r$["patent"]$r$::jsonb, $r$正確答案：patent。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["patent"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$6a670b5b8fe2678bd6a4acefe3b509cf35b9d4c10f269acdaea44812c24967a0$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6a670b5b8fe2678bd6a4acefe3b509cf35b9d4c10f269acdaea44812c24967a0$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

Microwave ovens became all the ＿＿＿＿ in the 1970s, with millions of them being sold each year.$r$, $r$[]$r$::jsonb, $r$["rage"]$r$::jsonb, $r$正確答案：rage。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["rage"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$f00df32490856db1aefcf5513bc252caeb7754db1238d29956a082eab3ad94c9$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f00df32490856db1aefcf5513bc252caeb7754db1238d29956a082eab3ad94c9$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

They can be used to heat ＿＿＿＿ meals and leftovers like pizza and Chinese takeout.$r$, $r$[]$r$::jsonb, $r$["frozen"]$r$::jsonb, $r$正確答案：frozen。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["frozen"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$ddb75cf71e09479619391adcead500e774b920d5ae1ddf3a11c9e45c938a20fe$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ddb75cf71e09479619391adcead500e774b920d5ae1ddf3a11c9e45c938a20fe$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

However, their use has ＿＿＿＿ far beyond reheating food.$r$, $r$[]$r$::jsonb, $r$["extended"]$r$::jsonb, $r$正確答案：extended。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["extended"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$668906f1a7aa6b172adeb6571d485c9acd1a5168e195a135988fdd277bd60dcf$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$668906f1a7aa6b172adeb6571d485c9acd1a5168e195a135988fdd277bd60dcf$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 67-76 題】
The microwave oven is a convenient appliance. You can find one in the kitchen of most modern homes. However, few people know the interesting story of this __67__ invention.

It might come as a surprise that the microwave oven was born in a __68__ where people were working to create military weapons. Percy Spencer, an employee of the Raytheon Manufacturing Company, was initially working on a radar magnetron—a __69__ that causes electromagnetic waves to vibrate. One day while he was trying to __70__ the strength of this machine, he noticed that a candy bar in his pocket had melted entirely. Curious, he __71__ with other foods like eggs and corn kernels to test the ability of the vibrating waves. Once he understood the process well, he filed the __72__ for the first microwave oven.

Microwave ovens became all the __73__ in the 1970s, with millions of them being sold each year. They can be used to heat __74__ meals and leftovers like pizza and Chinese takeout. However, their use has __75__ far beyond reheating food. For example, microwaves are a convenient way to __76__ the skin off garlic. Just put some garlic on a kitchen towel to microwave it for 10 seconds. The skins will then come right off. Dirty kitchen sponges can also be cleaned with microwaves. All you need to do is place the sponge in a bowl of water with a little vinegar added to it. Heat the bowl for around a minute to have a clean, bacteria-free sponge.

For example, microwaves are a convenient way to ＿＿＿＿ the skin off garlic.$r$, $r$[]$r$::jsonb, $r$["peel"]$r$::jsonb, $r$正確答案：peel。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["peel"]}], "wordBank": ["(A) experimented", "(B) device", "(C) frozen", "(D) laboratory", "(E) peel", "(AB) remarkable", "(AC) rage", "(AD) boost", "(AE) extended", "(BC) patent"], "paperNumber": "111-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$66c31c1072bb9b332110ed5cce5da2c86dc724ca53f6930521bad5442e65c8bf$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$66c31c1072bb9b332110ed5cce5da2c86dc724ca53f6930521bad5442e65c8bf$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Climate change and global warming have people worldwide thinking about how they can be more environmentally friendly. __77__ On the other hand, there are even bigger changes, like building more energy-efficient homes or using electric cars.

Owning an electric car seems like a great way to help the environment. You're not driving a car that needs gas to run. Yet, do you know there are all sorts of variables that affect the efficiency of an electric car? You might find this one interesting!

A South Korean car manufacturer ran a test to determine how music impacts a car's energy consumption. __78__ The route included city roads with heavy traffic, highways, and country roads. The company wanted to see if different types of music affected the car's performance. __79__

The study showed that cars where the drivers listened to relaxing and calm classical music used less battery power than the cars with drivers who played pop music. __80__

So, even if you don't plan on buying an electric car anytime soon, perhaps you should try switching on some classical tunes in the car. Who knows? Maybe it will really help save energy for the car you are using.

Climate change and global warming have people worldwide thinking about how they can be more environmentally friendly. __77__ On the other hand, there are even bigger changes, like building more energy-efficient homes or using electric cars.$r$, $r$["Some small changes that anyone can make include recycling or even buying less.", "The results of the study suggested that it was the higher tempo and heavier beats of pop music that caused drivers to drive faster.", "Thus, they asked one group of drivers to listen to Beethoven and the other group to listen to pop tunes.", "The company recruited drivers who were new to electric cars to drive their newly-released electric car along an 18-mile route."]$r$::jsonb, $r$["Some small changes that anyone can make include recycling or even buying less."]$r$::jsonb, $r$正確答案：(A)Some small changes that anyone can make include recycling or even buying less.。$r$, $r${"paperNumber": 77, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "77-80"}$r$::jsonb, $r$2116abdefeca22894de112633ac8885d6c780fd5d9c754d4c960285677e67e17$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2116abdefeca22894de112633ac8885d6c780fd5d9c754d4c960285677e67e17$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Climate change and global warming have people worldwide thinking about how they can be more environmentally friendly. __77__ On the other hand, there are even bigger changes, like building more energy-efficient homes or using electric cars.

Owning an electric car seems like a great way to help the environment. You're not driving a car that needs gas to run. Yet, do you know there are all sorts of variables that affect the efficiency of an electric car? You might find this one interesting!

A South Korean car manufacturer ran a test to determine how music impacts a car's energy consumption. __78__ The route included city roads with heavy traffic, highways, and country roads. The company wanted to see if different types of music affected the car's performance. __79__

The study showed that cars where the drivers listened to relaxing and calm classical music used less battery power than the cars with drivers who played pop music. __80__

So, even if you don't plan on buying an electric car anytime soon, perhaps you should try switching on some classical tunes in the car. Who knows? Maybe it will really help save energy for the car you are using.

A South Korean car manufacturer ran a test to determine how music impacts a car's energy consumption. __78__ The route included city roads with heavy traffic, highways, and country roads.$r$, $r$["Some small changes that anyone can make include recycling or even buying less.", "The results of the study suggested that it was the higher tempo and heavier beats of pop music that caused drivers to drive faster.", "Thus, they asked one group of drivers to listen to Beethoven and the other group to listen to pop tunes.", "The company recruited drivers who were new to electric cars to drive their newly-released electric car along an 18-mile route."]$r$::jsonb, $r$["The company recruited drivers who were new to electric cars to drive their newly-released electric car along an 18-mile route."]$r$::jsonb, $r$正確答案：(D)The company recruited drivers who were new to electric cars to drive their newly-released electric car along an 18-mile route.。$r$, $r${"paperNumber": 78, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "77-80"}$r$::jsonb, $r$936dd6a125449de22a58aaea4112002c0fa1f4982cec3b87e1dbce3db0a7477b$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$936dd6a125449de22a58aaea4112002c0fa1f4982cec3b87e1dbce3db0a7477b$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Climate change and global warming have people worldwide thinking about how they can be more environmentally friendly. __77__ On the other hand, there are even bigger changes, like building more energy-efficient homes or using electric cars.

Owning an electric car seems like a great way to help the environment. You're not driving a car that needs gas to run. Yet, do you know there are all sorts of variables that affect the efficiency of an electric car? You might find this one interesting!

A South Korean car manufacturer ran a test to determine how music impacts a car's energy consumption. __78__ The route included city roads with heavy traffic, highways, and country roads. The company wanted to see if different types of music affected the car's performance. __79__

The study showed that cars where the drivers listened to relaxing and calm classical music used less battery power than the cars with drivers who played pop music. __80__

So, even if you don't plan on buying an electric car anytime soon, perhaps you should try switching on some classical tunes in the car. Who knows? Maybe it will really help save energy for the car you are using.

The company wanted to see if different types of music affected the car's performance. __79__ The study showed that cars where the drivers listened to relaxing and calm classical music used less battery power than the cars with drivers who played pop music.$r$, $r$["Some small changes that anyone can make include recycling or even buying less.", "The results of the study suggested that it was the higher tempo and heavier beats of pop music that caused drivers to drive faster.", "Thus, they asked one group of drivers to listen to Beethoven and the other group to listen to pop tunes.", "The company recruited drivers who were new to electric cars to drive their newly-released electric car along an 18-mile route."]$r$::jsonb, $r$["Thus, they asked one group of drivers to listen to Beethoven and the other group to listen to pop tunes."]$r$::jsonb, $r$正確答案：(C)Thus, they asked one group of drivers to listen to Beethoven and the other group to listen to pop tunes.。$r$, $r${"paperNumber": 79, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "77-80"}$r$::jsonb, $r$98e96084e8bf1fd768dd14ffce712cddaeb699bad416bd019fade4dd9276b4ee$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$98e96084e8bf1fd768dd14ffce712cddaeb699bad416bd019fade4dd9276b4ee$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Climate change and global warming have people worldwide thinking about how they can be more environmentally friendly. __77__ On the other hand, there are even bigger changes, like building more energy-efficient homes or using electric cars.

Owning an electric car seems like a great way to help the environment. You're not driving a car that needs gas to run. Yet, do you know there are all sorts of variables that affect the efficiency of an electric car? You might find this one interesting!

A South Korean car manufacturer ran a test to determine how music impacts a car's energy consumption. __78__ The route included city roads with heavy traffic, highways, and country roads. The company wanted to see if different types of music affected the car's performance. __79__

The study showed that cars where the drivers listened to relaxing and calm classical music used less battery power than the cars with drivers who played pop music. __80__

So, even if you don't plan on buying an electric car anytime soon, perhaps you should try switching on some classical tunes in the car. Who knows? Maybe it will really help save energy for the car you are using.

The study showed that cars where the drivers listened to relaxing and calm classical music used less battery power than the cars with drivers who played pop music. __80__ So, even if you don't plan on buying an electric car anytime soon, perhaps you should try switching on some classical tunes in the car.$r$, $r$["Some small changes that anyone can make include recycling or even buying less.", "The results of the study suggested that it was the higher tempo and heavier beats of pop music that caused drivers to drive faster.", "Thus, they asked one group of drivers to listen to Beethoven and the other group to listen to pop tunes.", "The company recruited drivers who were new to electric cars to drive their newly-released electric car along an 18-mile route."]$r$::jsonb, $r$["The results of the study suggested that it was the higher tempo and heavier beats of pop music that caused drivers to drive faster."]$r$::jsonb, $r$正確答案：(B)The results of the study suggested that it was the higher tempo and heavier beats of pop music that caused drivers to drive faster.。$r$, $r${"paperNumber": 80, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "77-80"}$r$::jsonb, $r$445b42536c20841e338671fe6bd12d4206589938968a6909cd19ca5342b5f834$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$445b42536c20841e338671fe6bd12d4206589938968a6909cd19ca5342b5f834$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
While serious viruses like Ebola and Dengue fever often make it to news headlines, many other diseases that can cause damage to people's health go unnoticed. A great example of this is the common flu. Typical symptoms of the flu range from a mild sore throat to severe muscle pain. __81__ However, this virus alone caused three major pandemics in the 20th century.

The virus known as influenza has, at times, been devastating to the world. The most well-known example of this was the Spanish flu pandemic of 1918-1919. __82__ Similar flu pandemics happened again in 1957 and 1968. While they were not as devastating as the Spanish flu pandemic, many people still suffered each time.

Luckily, there are ways to fight the flu. __83__ Since the structure of the flu virus is constantly changing, new vaccines must be developed each year based on the strains circulating at that time. Also, our immune systems change along with the virus. __84__ To protect yourself and your loved ones from the worst symptoms, it is recommended that you get the new flu shot each year. This can also prevent the disease from spreading and stop another pandemic from happening.

Typical symptoms of the flu range from a mild sore throat to severe muscle pain. __81__ However, this virus alone caused three major pandemics in the 20th century.$r$, $r$["Most medical experts agree that people ought to get a yearly flu vaccine.", "It is estimated that more than 50 million people died, making this one of the most devastating pandemics in history.", "So, what might have been an effective vaccine a year ago can quickly become useless.", "In most cases, people sick with the illness quickly recover."]$r$::jsonb, $r$["In most cases, people sick with the illness quickly recover."]$r$::jsonb, $r$正確答案：(D)In most cases, people sick with the illness quickly recover.。$r$, $r${"paperNumber": 81, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$d3fd0007b082b71ba01e1171f31623136eb01f5085a7e9c27d8b7156e3d4f233$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d3fd0007b082b71ba01e1171f31623136eb01f5085a7e9c27d8b7156e3d4f233$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
While serious viruses like Ebola and Dengue fever often make it to news headlines, many other diseases that can cause damage to people's health go unnoticed. A great example of this is the common flu. Typical symptoms of the flu range from a mild sore throat to severe muscle pain. __81__ However, this virus alone caused three major pandemics in the 20th century.

The virus known as influenza has, at times, been devastating to the world. The most well-known example of this was the Spanish flu pandemic of 1918-1919. __82__ Similar flu pandemics happened again in 1957 and 1968. While they were not as devastating as the Spanish flu pandemic, many people still suffered each time.

Luckily, there are ways to fight the flu. __83__ Since the structure of the flu virus is constantly changing, new vaccines must be developed each year based on the strains circulating at that time. Also, our immune systems change along with the virus. __84__ To protect yourself and your loved ones from the worst symptoms, it is recommended that you get the new flu shot each year. This can also prevent the disease from spreading and stop another pandemic from happening.

The most well-known example of this was the Spanish flu pandemic of 1918-1919. __82__ Similar flu pandemics happened again in 1957 and 1968.$r$, $r$["Most medical experts agree that people ought to get a yearly flu vaccine.", "It is estimated that more than 50 million people died, making this one of the most devastating pandemics in history.", "So, what might have been an effective vaccine a year ago can quickly become useless.", "In most cases, people sick with the illness quickly recover."]$r$::jsonb, $r$["It is estimated that more than 50 million people died, making this one of the most devastating pandemics in history."]$r$::jsonb, $r$正確答案：(B)It is estimated that more than 50 million people died, making this one of the most devastating pandemics in history.。$r$, $r${"paperNumber": 82, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$0845e0943b66dddb9ebd78ac2108e8d704bb3dc78a71b70f5019f9cfa07ac5fd$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0845e0943b66dddb9ebd78ac2108e8d704bb3dc78a71b70f5019f9cfa07ac5fd$r$);

-- Q83
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
While serious viruses like Ebola and Dengue fever often make it to news headlines, many other diseases that can cause damage to people's health go unnoticed. A great example of this is the common flu. Typical symptoms of the flu range from a mild sore throat to severe muscle pain. __81__ However, this virus alone caused three major pandemics in the 20th century.

The virus known as influenza has, at times, been devastating to the world. The most well-known example of this was the Spanish flu pandemic of 1918-1919. __82__ Similar flu pandemics happened again in 1957 and 1968. While they were not as devastating as the Spanish flu pandemic, many people still suffered each time.

Luckily, there are ways to fight the flu. __83__ Since the structure of the flu virus is constantly changing, new vaccines must be developed each year based on the strains circulating at that time. Also, our immune systems change along with the virus. __84__ To protect yourself and your loved ones from the worst symptoms, it is recommended that you get the new flu shot each year. This can also prevent the disease from spreading and stop another pandemic from happening.

Luckily, there are ways to fight the flu. __83__ Since the structure of the flu virus is constantly changing, new vaccines must be developed each year based on the strains circulating at that time.$r$, $r$["Most medical experts agree that people ought to get a yearly flu vaccine.", "It is estimated that more than 50 million people died, making this one of the most devastating pandemics in history.", "So, what might have been an effective vaccine a year ago can quickly become useless.", "In most cases, people sick with the illness quickly recover."]$r$::jsonb, $r$["Most medical experts agree that people ought to get a yearly flu vaccine."]$r$::jsonb, $r$正確答案：(A)Most medical experts agree that people ought to get a yearly flu vaccine.。$r$, $r${"paperNumber": 83, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$478edc78f540fb269b7e9434814eb63f5efa0809a0fd8374ca9e28b31c5c7557$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$478edc78f540fb269b7e9434814eb63f5efa0809a0fd8374ca9e28b31c5c7557$r$);

-- Q84
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
While serious viruses like Ebola and Dengue fever often make it to news headlines, many other diseases that can cause damage to people's health go unnoticed. A great example of this is the common flu. Typical symptoms of the flu range from a mild sore throat to severe muscle pain. __81__ However, this virus alone caused three major pandemics in the 20th century.

The virus known as influenza has, at times, been devastating to the world. The most well-known example of this was the Spanish flu pandemic of 1918-1919. __82__ Similar flu pandemics happened again in 1957 and 1968. While they were not as devastating as the Spanish flu pandemic, many people still suffered each time.

Luckily, there are ways to fight the flu. __83__ Since the structure of the flu virus is constantly changing, new vaccines must be developed each year based on the strains circulating at that time. Also, our immune systems change along with the virus. __84__ To protect yourself and your loved ones from the worst symptoms, it is recommended that you get the new flu shot each year. This can also prevent the disease from spreading and stop another pandemic from happening.

Also, our immune systems change along with the virus. __84__ To protect yourself and your loved ones from the worst symptoms, it is recommended that you get the new flu shot each year.$r$, $r$["Most medical experts agree that people ought to get a yearly flu vaccine.", "It is estimated that more than 50 million people died, making this one of the most devastating pandemics in history.", "So, what might have been an effective vaccine a year ago can quickly become useless.", "In most cases, people sick with the illness quickly recover."]$r$::jsonb, $r$["So, what might have been an effective vaccine a year ago can quickly become useless."]$r$::jsonb, $r$正確答案：(C)So, what might have been an effective vaccine a year ago can quickly become useless.。$r$, $r${"paperNumber": 84, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$457f81f25f8cc5011123a3a2ea4768180575aa1088099e4607b1ac79fdfdee41$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$457f81f25f8cc5011123a3a2ea4768180575aa1088099e4607b1ac79fdfdee41$r$);

-- Q85
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-88 題】
After Taiwan lifted its travel entry restrictions and mandatory quarantine, the government has since vowed to boost its tourism offerings and attract 10 million international visitors by 2025. But in order to lure international tourists, critics say Taiwan must first improve its road safety -- for drivers and pedestrians alike. The island may be renowned for its cuisine, natural scenery and hospitality -- but it is also notorious for its unsafe roads.

Multiple countries, including the US, The UK, Australia, Canada, and Japan, have specifically called out Taiwan's dangerous road conditions and listed travel safety warnings as follows:

U.S.: The U.S. Department of State warned travelers to exercise caution when crossing streets because "many drivers do not respect the pedestrian's right of way." It pointed out that many drivers run red lights, "especially just after they change."
U.K. and Australia: The foreign travel advice section of the GOV.UK and smartraveller.gov.au websites similarly stated that "scooters and motorcycles often weave in and out of traffic." It also advised travelers to beware when crossing the street because "vehicles might not stop at pedestrian crossings."
Canada: In the travel advice section of the travel.gc.ca website, the Canadian government used harsher language to describe the traffic situation in Taiwan: "Motorcycle and scooter drivers don't respect traffic laws. They are extremely reckless." It advised Canadians against riding motorcycles in the country, even if they are experienced motorcyclists. It also advised Canadian tourists to be especially cautious when walking and biking. The advisory recommended travelers use elevated walkways or pedestrian bridges "whenever possible."
Japan: Japan's Ministry of Foreign Affairs website goes into the most detail about Taiwan's "transportation situation" of these five countries.

1. Traffic accident situation
Compared to Japan, in Taiwan you often encounter situations where traffic rules and manners are not followed. According to police statistics from 2020, the annual number of traffic accidents reached 362,393. Although Taiwan's population is about one-fifth of Japan's population, the number of traffic accidents in 2020 exceeds the number of accidents in Japan (309,178). It can be said that the risk of getting into a traffic accident is much higher than that in Japan, so exercise caution when going out.

2. Measures to avoid traffic accidents
The important thing is to be clearly aware of the differences in traffic conditions and customs between Japan and Taiwan, and pay particular attention to the following tips:
○ Taiwanese drivers tend to prioritize vehicles over pedestrians, compared to Japan and their driving manners are not as good as Japan.
○ When waiting at a traffic light, stand slightly away from the roadway to prevent secondary damage from an accident in the intersection.
○ Regardless of the time of day, even when walking on a pedestrian crossing with a green light, carefully observe the surrounding vehicles.
○ Be sure to check your surroundings carefully, as cars and motorcycles may jump out of alleys without stopping.
○ Scooter-type motorcycles often park and even ride on sidewalks.

Taiwanese netizens concurred with many of the points and were impressed with the detail the Japanese guidelines went into and responded, "Taiwan's traffic is bad, even for the locals XD," "Scooter drivers ride on the sidewalk and still yell at pedestrians."

A Facebook page, "Taiwan is a living hell for pedestrians," launched at the end of 2021, has recently gone viral. The page's founder, Ray Yang, had spent a few years working and living in Melbourne, Australia, where drivers stop for people who walk. After he returned to Taiwan, a reverse cultural shock of "nearly getting run over" by motorists prompted him to start the page.

"Cities in Taiwan share a major issue -- a lack of pavements and consistent walkways for pedestrians," Yang told CNN Travel. Pedestrians are then often "forced" to walk onto car lanes, and some pavements, known in Taiwan as "chilou" -- built from different surfaces and heights, make it quite challenging for people to walk through. Parents with babies often have to carry the strollers by hand, while wheelchair users are forced to zigzag in and out with cars whooshing by. Pedestrians often have to fight for their right of way with cyclists and drivers as they cross the road or walk on pavements, Yang added.

The crux of Taiwan's road safety issues, he says, results from not only the outdated road engineering and design expertise but also a "car-centered" culture or mindset that prioritizes private cars over public transportation, cyclists and pedestrians. As Taiwan began modernizing its roads in the 1960s, it referenced road design guidelines from the US, which largely prioritized cars over people. However, as other countries began to incorporate the needs of vulnerable road users -- namely pedestrians and cyclists -- into their road designs, Taiwan didn't catch up. In addition to safety concerns and the lack of pedestrian-friendly walkways, absence of proper public transportation outside urban areas could also limit the development of tourism.

What is the main idea of this passage?$r$, $r$["The economy of Taiwan is in a desperate need of revival through tourism.", "Taiwan has been listed as a dangerous place to visit by many countries.", "Japan is believed to serve as a role model for Taiwan to follow in traffic design.", "A reform for the safety of vulnerable road users in Taiwan cannot be delayed."]$r$::jsonb, $r$["A reform for the safety of vulnerable road users in Taiwan cannot be delayed."]$r$::jsonb, $r$正確答案：(D)A reform for the safety of vulnerable road users in Taiwan cannot be delayed.。$r$, $r${"paperNumber": 85, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "85-88"}$r$::jsonb, $r$112a3048e2007ea8dbaa695f450c256b3d4555379a6ecca3be03314090b2fe21$r$, now() + (84 * interval '1 second'), now() + (84 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$112a3048e2007ea8dbaa695f450c256b3d4555379a6ecca3be03314090b2fe21$r$);

-- Q86
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-88 題】
After Taiwan lifted its travel entry restrictions and mandatory quarantine, the government has since vowed to boost its tourism offerings and attract 10 million international visitors by 2025. But in order to lure international tourists, critics say Taiwan must first improve its road safety -- for drivers and pedestrians alike. The island may be renowned for its cuisine, natural scenery and hospitality -- but it is also notorious for its unsafe roads.

Multiple countries, including the US, The UK, Australia, Canada, and Japan, have specifically called out Taiwan's dangerous road conditions and listed travel safety warnings as follows:

U.S.: The U.S. Department of State warned travelers to exercise caution when crossing streets because "many drivers do not respect the pedestrian's right of way." It pointed out that many drivers run red lights, "especially just after they change."
U.K. and Australia: The foreign travel advice section of the GOV.UK and smartraveller.gov.au websites similarly stated that "scooters and motorcycles often weave in and out of traffic." It also advised travelers to beware when crossing the street because "vehicles might not stop at pedestrian crossings."
Canada: In the travel advice section of the travel.gc.ca website, the Canadian government used harsher language to describe the traffic situation in Taiwan: "Motorcycle and scooter drivers don't respect traffic laws. They are extremely reckless." It advised Canadians against riding motorcycles in the country, even if they are experienced motorcyclists. It also advised Canadian tourists to be especially cautious when walking and biking. The advisory recommended travelers use elevated walkways or pedestrian bridges "whenever possible."
Japan: Japan's Ministry of Foreign Affairs website goes into the most detail about Taiwan's "transportation situation" of these five countries.

1. Traffic accident situation
Compared to Japan, in Taiwan you often encounter situations where traffic rules and manners are not followed. According to police statistics from 2020, the annual number of traffic accidents reached 362,393. Although Taiwan's population is about one-fifth of Japan's population, the number of traffic accidents in 2020 exceeds the number of accidents in Japan (309,178). It can be said that the risk of getting into a traffic accident is much higher than that in Japan, so exercise caution when going out.

2. Measures to avoid traffic accidents
The important thing is to be clearly aware of the differences in traffic conditions and customs between Japan and Taiwan, and pay particular attention to the following tips:
○ Taiwanese drivers tend to prioritize vehicles over pedestrians, compared to Japan and their driving manners are not as good as Japan.
○ When waiting at a traffic light, stand slightly away from the roadway to prevent secondary damage from an accident in the intersection.
○ Regardless of the time of day, even when walking on a pedestrian crossing with a green light, carefully observe the surrounding vehicles.
○ Be sure to check your surroundings carefully, as cars and motorcycles may jump out of alleys without stopping.
○ Scooter-type motorcycles often park and even ride on sidewalks.

Taiwanese netizens concurred with many of the points and were impressed with the detail the Japanese guidelines went into and responded, "Taiwan's traffic is bad, even for the locals XD," "Scooter drivers ride on the sidewalk and still yell at pedestrians."

A Facebook page, "Taiwan is a living hell for pedestrians," launched at the end of 2021, has recently gone viral. The page's founder, Ray Yang, had spent a few years working and living in Melbourne, Australia, where drivers stop for people who walk. After he returned to Taiwan, a reverse cultural shock of "nearly getting run over" by motorists prompted him to start the page.

"Cities in Taiwan share a major issue -- a lack of pavements and consistent walkways for pedestrians," Yang told CNN Travel. Pedestrians are then often "forced" to walk onto car lanes, and some pavements, known in Taiwan as "chilou" -- built from different surfaces and heights, make it quite challenging for people to walk through. Parents with babies often have to carry the strollers by hand, while wheelchair users are forced to zigzag in and out with cars whooshing by. Pedestrians often have to fight for their right of way with cyclists and drivers as they cross the road or walk on pavements, Yang added.

The crux of Taiwan's road safety issues, he says, results from not only the outdated road engineering and design expertise but also a "car-centered" culture or mindset that prioritizes private cars over public transportation, cyclists and pedestrians. As Taiwan began modernizing its roads in the 1960s, it referenced road design guidelines from the US, which largely prioritized cars over people. However, as other countries began to incorporate the needs of vulnerable road users -- namely pedestrians and cyclists -- into their road designs, Taiwan didn't catch up. In addition to safety concerns and the lack of pedestrian-friendly walkways, absence of proper public transportation outside urban areas could also limit the development of tourism.

Which of the following is NOT TRUE regarding Taiwan travel safety tips issued by the five countries named in the passage?$r$, $r$["The Canadian travelers in Taiwan are warned not only against the dangerous local scooter riders but also against the use of this type of vehicle.", "The U.K. and U.S. governments both point out local drivers neither show respect to nor always stop for pedestrians.", "According to the 2020 police statistics, the risk of getting into a traffic accident in Taiwan is about the same in Japan in terms of their populations.", "Japan's government advises travelers to Taiwan to be cautious whether they are on sidewalks or pedestrian crossings with a green light."]$r$::jsonb, $r$["According to the 2020 police statistics, the risk of getting into a traffic accident in Taiwan is about the same in Japan in terms of their populations."]$r$::jsonb, $r$正確答案：(C)According to the 2020 police statistics, the risk of getting into a traffic accident in Taiwan is about the same in Japan in terms of their populations.。$r$, $r${"paperNumber": 86, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "85-88"}$r$::jsonb, $r$f381984ce46e0879ab613a8a427eb7643f36e2df7d6bfc0107921b335e14362b$r$, now() + (85 * interval '1 second'), now() + (85 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f381984ce46e0879ab613a8a427eb7643f36e2df7d6bfc0107921b335e14362b$r$);

-- Q87
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-88 題】
After Taiwan lifted its travel entry restrictions and mandatory quarantine, the government has since vowed to boost its tourism offerings and attract 10 million international visitors by 2025. But in order to lure international tourists, critics say Taiwan must first improve its road safety -- for drivers and pedestrians alike. The island may be renowned for its cuisine, natural scenery and hospitality -- but it is also notorious for its unsafe roads.

Multiple countries, including the US, The UK, Australia, Canada, and Japan, have specifically called out Taiwan's dangerous road conditions and listed travel safety warnings as follows:

U.S.: The U.S. Department of State warned travelers to exercise caution when crossing streets because "many drivers do not respect the pedestrian's right of way." It pointed out that many drivers run red lights, "especially just after they change."
U.K. and Australia: The foreign travel advice section of the GOV.UK and smartraveller.gov.au websites similarly stated that "scooters and motorcycles often weave in and out of traffic." It also advised travelers to beware when crossing the street because "vehicles might not stop at pedestrian crossings."
Canada: In the travel advice section of the travel.gc.ca website, the Canadian government used harsher language to describe the traffic situation in Taiwan: "Motorcycle and scooter drivers don't respect traffic laws. They are extremely reckless." It advised Canadians against riding motorcycles in the country, even if they are experienced motorcyclists. It also advised Canadian tourists to be especially cautious when walking and biking. The advisory recommended travelers use elevated walkways or pedestrian bridges "whenever possible."
Japan: Japan's Ministry of Foreign Affairs website goes into the most detail about Taiwan's "transportation situation" of these five countries.

1. Traffic accident situation
Compared to Japan, in Taiwan you often encounter situations where traffic rules and manners are not followed. According to police statistics from 2020, the annual number of traffic accidents reached 362,393. Although Taiwan's population is about one-fifth of Japan's population, the number of traffic accidents in 2020 exceeds the number of accidents in Japan (309,178). It can be said that the risk of getting into a traffic accident is much higher than that in Japan, so exercise caution when going out.

2. Measures to avoid traffic accidents
The important thing is to be clearly aware of the differences in traffic conditions and customs between Japan and Taiwan, and pay particular attention to the following tips:
○ Taiwanese drivers tend to prioritize vehicles over pedestrians, compared to Japan and their driving manners are not as good as Japan.
○ When waiting at a traffic light, stand slightly away from the roadway to prevent secondary damage from an accident in the intersection.
○ Regardless of the time of day, even when walking on a pedestrian crossing with a green light, carefully observe the surrounding vehicles.
○ Be sure to check your surroundings carefully, as cars and motorcycles may jump out of alleys without stopping.
○ Scooter-type motorcycles often park and even ride on sidewalks.

Taiwanese netizens concurred with many of the points and were impressed with the detail the Japanese guidelines went into and responded, "Taiwan's traffic is bad, even for the locals XD," "Scooter drivers ride on the sidewalk and still yell at pedestrians."

A Facebook page, "Taiwan is a living hell for pedestrians," launched at the end of 2021, has recently gone viral. The page's founder, Ray Yang, had spent a few years working and living in Melbourne, Australia, where drivers stop for people who walk. After he returned to Taiwan, a reverse cultural shock of "nearly getting run over" by motorists prompted him to start the page.

"Cities in Taiwan share a major issue -- a lack of pavements and consistent walkways for pedestrians," Yang told CNN Travel. Pedestrians are then often "forced" to walk onto car lanes, and some pavements, known in Taiwan as "chilou" -- built from different surfaces and heights, make it quite challenging for people to walk through. Parents with babies often have to carry the strollers by hand, while wheelchair users are forced to zigzag in and out with cars whooshing by. Pedestrians often have to fight for their right of way with cyclists and drivers as they cross the road or walk on pavements, Yang added.

The crux of Taiwan's road safety issues, he says, results from not only the outdated road engineering and design expertise but also a "car-centered" culture or mindset that prioritizes private cars over public transportation, cyclists and pedestrians. As Taiwan began modernizing its roads in the 1960s, it referenced road design guidelines from the US, which largely prioritized cars over people. However, as other countries began to incorporate the needs of vulnerable road users -- namely pedestrians and cyclists -- into their road designs, Taiwan didn't catch up. In addition to safety concerns and the lack of pedestrian-friendly walkways, absence of proper public transportation outside urban areas could also limit the development of tourism.

According to Ray Young, founder of Facebook page, "Taiwan is a living hell for pedestrians," which of the following is not among the causes of the problem he wants to highlight in Taiwan?$r$, $r$["Absence of updated road engineering and design expertise", "Lack of consistent pavements and walkways for pedestrians", "A reverse cultural shock of people who return to Taiwan", "\"Car-centered\" road and transportation design adopted from the US"]$r$::jsonb, $r$["A reverse cultural shock of people who return to Taiwan"]$r$::jsonb, $r$正確答案：(C)A reverse cultural shock of people who return to Taiwan。$r$, $r${"paperNumber": 87, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "85-88"}$r$::jsonb, $r$5d5cb3ba2341d290364c9894e76d678129a1d64a14cd266b1794143455e40f0a$r$, now() + (86 * interval '1 second'), now() + (86 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5d5cb3ba2341d290364c9894e76d678129a1d64a14cd266b1794143455e40f0a$r$);

-- Q88
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$課本 L5、L6；長春藤雜誌 11月 Week 4 及 12月 Week 1-3；107-109年歷屆指考題$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-88 題】
After Taiwan lifted its travel entry restrictions and mandatory quarantine, the government has since vowed to boost its tourism offerings and attract 10 million international visitors by 2025. But in order to lure international tourists, critics say Taiwan must first improve its road safety -- for drivers and pedestrians alike. The island may be renowned for its cuisine, natural scenery and hospitality -- but it is also notorious for its unsafe roads.

Multiple countries, including the US, The UK, Australia, Canada, and Japan, have specifically called out Taiwan's dangerous road conditions and listed travel safety warnings as follows:

U.S.: The U.S. Department of State warned travelers to exercise caution when crossing streets because "many drivers do not respect the pedestrian's right of way." It pointed out that many drivers run red lights, "especially just after they change."
U.K. and Australia: The foreign travel advice section of the GOV.UK and smartraveller.gov.au websites similarly stated that "scooters and motorcycles often weave in and out of traffic." It also advised travelers to beware when crossing the street because "vehicles might not stop at pedestrian crossings."
Canada: In the travel advice section of the travel.gc.ca website, the Canadian government used harsher language to describe the traffic situation in Taiwan: "Motorcycle and scooter drivers don't respect traffic laws. They are extremely reckless." It advised Canadians against riding motorcycles in the country, even if they are experienced motorcyclists. It also advised Canadian tourists to be especially cautious when walking and biking. The advisory recommended travelers use elevated walkways or pedestrian bridges "whenever possible."
Japan: Japan's Ministry of Foreign Affairs website goes into the most detail about Taiwan's "transportation situation" of these five countries.

1. Traffic accident situation
Compared to Japan, in Taiwan you often encounter situations where traffic rules and manners are not followed. According to police statistics from 2020, the annual number of traffic accidents reached 362,393. Although Taiwan's population is about one-fifth of Japan's population, the number of traffic accidents in 2020 exceeds the number of accidents in Japan (309,178). It can be said that the risk of getting into a traffic accident is much higher than that in Japan, so exercise caution when going out.

2. Measures to avoid traffic accidents
The important thing is to be clearly aware of the differences in traffic conditions and customs between Japan and Taiwan, and pay particular attention to the following tips:
○ Taiwanese drivers tend to prioritize vehicles over pedestrians, compared to Japan and their driving manners are not as good as Japan.
○ When waiting at a traffic light, stand slightly away from the roadway to prevent secondary damage from an accident in the intersection.
○ Regardless of the time of day, even when walking on a pedestrian crossing with a green light, carefully observe the surrounding vehicles.
○ Be sure to check your surroundings carefully, as cars and motorcycles may jump out of alleys without stopping.
○ Scooter-type motorcycles often park and even ride on sidewalks.

Taiwanese netizens concurred with many of the points and were impressed with the detail the Japanese guidelines went into and responded, "Taiwan's traffic is bad, even for the locals XD," "Scooter drivers ride on the sidewalk and still yell at pedestrians."

A Facebook page, "Taiwan is a living hell for pedestrians," launched at the end of 2021, has recently gone viral. The page's founder, Ray Yang, had spent a few years working and living in Melbourne, Australia, where drivers stop for people who walk. After he returned to Taiwan, a reverse cultural shock of "nearly getting run over" by motorists prompted him to start the page.

"Cities in Taiwan share a major issue -- a lack of pavements and consistent walkways for pedestrians," Yang told CNN Travel. Pedestrians are then often "forced" to walk onto car lanes, and some pavements, known in Taiwan as "chilou" -- built from different surfaces and heights, make it quite challenging for people to walk through. Parents with babies often have to carry the strollers by hand, while wheelchair users are forced to zigzag in and out with cars whooshing by. Pedestrians often have to fight for their right of way with cyclists and drivers as they cross the road or walk on pavements, Yang added.

The crux of Taiwan's road safety issues, he says, results from not only the outdated road engineering and design expertise but also a "car-centered" culture or mindset that prioritizes private cars over public transportation, cyclists and pedestrians. As Taiwan began modernizing its roads in the 1960s, it referenced road design guidelines from the US, which largely prioritized cars over people. However, as other countries began to incorporate the needs of vulnerable road users -- namely pedestrians and cyclists -- into their road designs, Taiwan didn't catch up. In addition to safety concerns and the lack of pedestrian-friendly walkways, absence of proper public transportation outside urban areas could also limit the development of tourism.

Which of the following is closest in meaning to "concurred" in this passage?$r$, $r$["confused", "agreed", "questioned", "declined"]$r$::jsonb, $r$["agreed"]$r$::jsonb, $r$正確答案：(B)agreed。此題送分。$r$, $r${"paperNumber": 88, "paper": "明倫高中 111 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-111-1", "group": "85-88", "freePoint": true}$r$::jsonb, $r$55d7d92aa66bb07542c14dfcb788e36c6f49018e96ab81b45555d054ba7236e0$r$, now() + (87 * interval '1 second'), now() + (87 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$55d7d92aa66bb07542c14dfcb788e36c6f49018e96ab81b45555d054ba7236e0$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a9218ea832baec3b2f51f339703f538c39733b5acf7cb870a9188ceb17b8e121$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$697be5833011a7531f0338abc12adaaa356afaafd6b4d662adfbebeafc20043b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$89471678ff8568ccf25cbc7514f34e408ff5fb843ec800c46e5be99df4c2def2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f0b30bf677fc4a7651ab8750ce8e1bca2e7a78d157355a35ab0e2869f05f03ac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$47e1090400e5836346a93bbc3599a0967c9f3d8b743c3036c100e8ddbb8c8b4f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$488c157d7673c85623dfa15d419f8352704413b8b980c34dd23293fdb7a365c0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e13f613724f5ff319723a57fb0d085916f292390c0d1ccd54ca114dc741a3761$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e457a1aca8f0a34aa9b43d3de22c039468ac2601e4aa7b713e4e1b04425bacb8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7ac631f4d4df2e63182aa01e8c7bde382607898ac5465d87b8c3b6050ecfd975$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$502612dc5c24665af2c7b614430b63b926b7f86793e2b9dc443bc63c9c8f86b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$adb78dec5368c2521200c9226221c3bc1984585e25a4c2cd28965ca76da84ea2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6c798dd829dcd57b840d708779c9814176f73a521d37a231971a0aeba2dc1b6d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6af0f870806043d3e063dc08b1a6abb5e94fde1dae45ce4bad0d8ba18061c118$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$518641b09334f628933f3f08cdceec7b33cf863f15135e2fd742a637287d4790$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$92f9751b5e6e56a12324f1266ea9b23a7cad62d6b75fa63a9786ed1fd0071d9a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9645971b8415a7de421cea2bf95ed698533a9b2e32fd6f3f15ebd187c1730ed7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bdfb976fb6dc8d590ec0d88d4361961349bc4c83f31a590d291e57c335a25cb3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$891061f2bb5d16753de1158431990f19f31ef32675f3db44df929b426bc58401$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$913f864023a3429854309241a5393c656afd2b1b85abe79fc69b6eb98e4aee36$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$43426ba3584c358fb4a665ffc9adb83668b1195843f372b112dc95b5e53720cd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$66235a125d81ec4f6293e12ddfc196c3fb5f291502518f48b5ce3c746735e61b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e37996762d3c271aa256367117f5cc5fe767ae7fa555e583830c0e4944ac55d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c26ff07ef7ae4c5baaede329436b3390fc43db6ed58a91618219fa13ee30956f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$74d1d6b940f497156daa2845df4e8e34668865f4930e66654ffba81923fe3430$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a38ad96cc27dacb36b75ab61285f572c506118484f611d7e7e44d39074ee49b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$260306dfc97559a7cc2278af4a715d32b802175f598ac209f51aa33669794bd5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4710d81ba38aaa6d84f0274516a7ab123fe0fa652f239469cefff10081aa1899$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8fbe8cd80f172079a6a31015f35325cad6f17897cc2005321cf5a7f4b2338859$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1cc0a259c18c96c90f392341d22c03326b10ea84b314c9679d19dea9a1f86287$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$465fa6f2eb2e1419b0309d6133ae1804bc3c4cb587f7d8f7ba904593456c5dcd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e16ae92af3433c579e4aee358f20bd37e0c8a76d5cbbb23db77b068a90494c01$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$408fa58ecbf65c2a4630e4c9c53f529c63849391ca8ea88094ea00809db184eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$03dd9550716b8917cc8326dc7b393e3f0bdbe3eddadaa3ff9ca8f28f1f989120$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4fb24cf3322ad9df843e636afa45909ecc5b62f3db77fc95271cdb8cd7b40d6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a93eaa84bad520e0d7d3c25af35a2bef7e48a8e97e1d0d69d34faf144291d194$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e592096443333f40440c8cbb91db017573a7a58193c01cb64e93f849bbafd02d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$368b94fdf23de25af676cce22c753fe4636fb39eda22be500bc1d4515ab9e289$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8387ef1d59b880cc01a40c07f968d571adec98a9ad6b7da6af55ad52afbbb10$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$18f85effea034fd784d8100e73ca95cd2ea1c2f6ff5252c60d15ddca7d23078b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a4d675d84566431e1170832993822814b4901b0a183557817e2a5cbc88c96098$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1afbd20e8bd4a5d579b802f48599245a20ef560e0744d651b61c42c77e45c5bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e75da26abee787c87f1028891c77506c9052d12d33aca46eaab6ae0ffa5d15f3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0d03bac6f9232ae3a9eb91a3d79b4f645212e64da25795c2bd7c2b304b3371f6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a4b109a4326c250ffbd91c058faf1813081a04b1babfa207ab2f855f1db86745$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f3372d9db3c73c84c2453d76f6830c830ab1f756a1203f897382a3c2560d300$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0847cd566b7a868fc99dc5c95b53028c7da235c22d8f3c64fc97654605ab97bb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea4feb35769deb05f53049b6d1af035b244c6aab79b62693b11c6fa466d50849$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$abf676429e03b6a4d85ff8940fd582fa6df8f73e0407842670b48556ef9f6096$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf884ba224cab0d954a7f66ec6afff8274652b289db9e052108a67d2ef86b689$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7a087b32afa9d4022ab8d9f487c0b8a442f2f4273440cec51a0d875c628aeb6a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f1faf8ef4593bbefa322b002fbad358e9ce86b1c2f4415cb73e338c1d4f26d1a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$371587c0a9411e6360029040bec9e9a090ee610f9e24de8637ce69055c88de57$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$75e085088312e24256bd0b6b4d3f6ea4ccf773f9a1aa2cc30c599312d7a4a533$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7dd598762b14a892630f3bbbb140b34cd50c3291b04aabc0bdb1346b5ca327ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a450fcb9cd0560c69b2bf424099843961500db3aa9a58a15e946d63c013ec5fb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5e670f8f2d537604d9b444a8d008132e7862894295cd2c9f4be650b242dca1d7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b2fa358fca97f5446b193074b61c952712d5c8ecbe9b87e358ed61a767c17b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$004aa2950073807277429b8acd7112a0d8d22b60330a4bb267493d5eee8d4e5b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4cfb2934642b9dea61f259a81b6ec58776d3777b9ec67c5424a22d2efaca7848$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b6f2780428c15ee01d036ca74ecacf4ad465fbd9b1dfeaaeaea19852d3ec60b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2485d198a881b3c7b3a2dff072122ec170a75b39d0e197871159a9bac1207742$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cee9c630391104cef9abe54469de0374f239e265b182a7c5d9f98c5b8ed5f14f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7b929ea25a74fb0331dec9d217aa437911bd116689f7820eb1707ba40179c08f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$94c8c5a4a34d311d5e881e306fcef95e694c969be58c608136e9aa7620049ad6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$251c8a4f29e7a59e8bedb33d45d0104f17696470efcb16c2d289e766e2aaa5f0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$49088d0ef2106af8b78a304e91ef870daa93638754438273da9718d7c2c12f28$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1e00acd4c7d145c1ea062376885ac9aa1772803d764bc03015e95b85d1403094$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4d524048a7e2844b3a2b9f7e8916043097152b87be0c8347d081a66431833ed6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3da376fd968356788e7167f1cd11348aca1e2bc84ae53df0fcb6a799c8e0284b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9a113f728f8f99141c8a77760fbe6719bc39a04d29dfcbd641d9449b1e20298c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a23e8f7472d07e36619f35052b63fb8723fee823d41851134ca51b96dacc586e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6a670b5b8fe2678bd6a4acefe3b509cf35b9d4c10f269acdaea44812c24967a0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f00df32490856db1aefcf5513bc252caeb7754db1238d29956a082eab3ad94c9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ddb75cf71e09479619391adcead500e774b920d5ae1ddf3a11c9e45c938a20fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$668906f1a7aa6b172adeb6571d485c9acd1a5168e195a135988fdd277bd60dcf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$66c31c1072bb9b332110ed5cce5da2c86dc724ca53f6930521bad5442e65c8bf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2116abdefeca22894de112633ac8885d6c780fd5d9c754d4c960285677e67e17$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$936dd6a125449de22a58aaea4112002c0fa1f4982cec3b87e1dbce3db0a7477b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$98e96084e8bf1fd768dd14ffce712cddaeb699bad416bd019fade4dd9276b4ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$445b42536c20841e338671fe6bd12d4206589938968a6909cd19ca5342b5f834$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d3fd0007b082b71ba01e1171f31623136eb01f5085a7e9c27d8b7156e3d4f233$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0845e0943b66dddb9ebd78ac2108e8d704bb3dc78a71b70f5019f9cfa07ac5fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$478edc78f540fb269b7e9434814eb63f5efa0809a0fd8374ca9e28b31c5c7557$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$457f81f25f8cc5011123a3a2ea4768180575aa1088099e4607b1ac79fdfdee41$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$112a3048e2007ea8dbaa695f450c256b3d4555379a6ecca3be03314090b2fe21$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f381984ce46e0879ab613a8a427eb7643f36e2df7d6bfc0107921b335e14362b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5d5cb3ba2341d290364c9894e76d678129a1d64a14cd266b1794143455e40f0a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$823c3b99-e7cb-4d31-af3d-7779191fde94$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:55c55dc1-e415-49a5-8ec3-88a81f2e071d", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$55d7d92aa66bb07542c14dfcb788e36c6f49018e96ab81b45555d054ba7236e0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a9218ea832baec3b2f51f339703f538c39733b5acf7cb870a9188ceb17b8e121$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$697be5833011a7531f0338abc12adaaa356afaafd6b4d662adfbebeafc20043b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$89471678ff8568ccf25cbc7514f34e408ff5fb843ec800c46e5be99df4c2def2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f0b30bf677fc4a7651ab8750ce8e1bca2e7a78d157355a35ab0e2869f05f03ac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$47e1090400e5836346a93bbc3599a0967c9f3d8b743c3036c100e8ddbb8c8b4f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$488c157d7673c85623dfa15d419f8352704413b8b980c34dd23293fdb7a365c0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e13f613724f5ff319723a57fb0d085916f292390c0d1ccd54ca114dc741a3761$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e457a1aca8f0a34aa9b43d3de22c039468ac2601e4aa7b713e4e1b04425bacb8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7ac631f4d4df2e63182aa01e8c7bde382607898ac5465d87b8c3b6050ecfd975$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$502612dc5c24665af2c7b614430b63b926b7f86793e2b9dc443bc63c9c8f86b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$adb78dec5368c2521200c9226221c3bc1984585e25a4c2cd28965ca76da84ea2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6c798dd829dcd57b840d708779c9814176f73a521d37a231971a0aeba2dc1b6d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6af0f870806043d3e063dc08b1a6abb5e94fde1dae45ce4bad0d8ba18061c118$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$518641b09334f628933f3f08cdceec7b33cf863f15135e2fd742a637287d4790$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$92f9751b5e6e56a12324f1266ea9b23a7cad62d6b75fa63a9786ed1fd0071d9a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9645971b8415a7de421cea2bf95ed698533a9b2e32fd6f3f15ebd187c1730ed7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bdfb976fb6dc8d590ec0d88d4361961349bc4c83f31a590d291e57c335a25cb3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$891061f2bb5d16753de1158431990f19f31ef32675f3db44df929b426bc58401$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$913f864023a3429854309241a5393c656afd2b1b85abe79fc69b6eb98e4aee36$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$43426ba3584c358fb4a665ffc9adb83668b1195843f372b112dc95b5e53720cd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$66235a125d81ec4f6293e12ddfc196c3fb5f291502518f48b5ce3c746735e61b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e37996762d3c271aa256367117f5cc5fe767ae7fa555e583830c0e4944ac55d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c26ff07ef7ae4c5baaede329436b3390fc43db6ed58a91618219fa13ee30956f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$74d1d6b940f497156daa2845df4e8e34668865f4930e66654ffba81923fe3430$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a38ad96cc27dacb36b75ab61285f572c506118484f611d7e7e44d39074ee49b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$260306dfc97559a7cc2278af4a715d32b802175f598ac209f51aa33669794bd5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4710d81ba38aaa6d84f0274516a7ab123fe0fa652f239469cefff10081aa1899$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8fbe8cd80f172079a6a31015f35325cad6f17897cc2005321cf5a7f4b2338859$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1cc0a259c18c96c90f392341d22c03326b10ea84b314c9679d19dea9a1f86287$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$465fa6f2eb2e1419b0309d6133ae1804bc3c4cb587f7d8f7ba904593456c5dcd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e16ae92af3433c579e4aee358f20bd37e0c8a76d5cbbb23db77b068a90494c01$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$408fa58ecbf65c2a4630e4c9c53f529c63849391ca8ea88094ea00809db184eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$03dd9550716b8917cc8326dc7b393e3f0bdbe3eddadaa3ff9ca8f28f1f989120$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4fb24cf3322ad9df843e636afa45909ecc5b62f3db77fc95271cdb8cd7b40d6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a93eaa84bad520e0d7d3c25af35a2bef7e48a8e97e1d0d69d34faf144291d194$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e592096443333f40440c8cbb91db017573a7a58193c01cb64e93f849bbafd02d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$368b94fdf23de25af676cce22c753fe4636fb39eda22be500bc1d4515ab9e289$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8387ef1d59b880cc01a40c07f968d571adec98a9ad6b7da6af55ad52afbbb10$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$18f85effea034fd784d8100e73ca95cd2ea1c2f6ff5252c60d15ddca7d23078b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a4d675d84566431e1170832993822814b4901b0a183557817e2a5cbc88c96098$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1afbd20e8bd4a5d579b802f48599245a20ef560e0744d651b61c42c77e45c5bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e75da26abee787c87f1028891c77506c9052d12d33aca46eaab6ae0ffa5d15f3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0d03bac6f9232ae3a9eb91a3d79b4f645212e64da25795c2bd7c2b304b3371f6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a4b109a4326c250ffbd91c058faf1813081a04b1babfa207ab2f855f1db86745$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f3372d9db3c73c84c2453d76f6830c830ab1f756a1203f897382a3c2560d300$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0847cd566b7a868fc99dc5c95b53028c7da235c22d8f3c64fc97654605ab97bb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea4feb35769deb05f53049b6d1af035b244c6aab79b62693b11c6fa466d50849$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$abf676429e03b6a4d85ff8940fd582fa6df8f73e0407842670b48556ef9f6096$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf884ba224cab0d954a7f66ec6afff8274652b289db9e052108a67d2ef86b689$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7a087b32afa9d4022ab8d9f487c0b8a442f2f4273440cec51a0d875c628aeb6a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f1faf8ef4593bbefa322b002fbad358e9ce86b1c2f4415cb73e338c1d4f26d1a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$371587c0a9411e6360029040bec9e9a090ee610f9e24de8637ce69055c88de57$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$75e085088312e24256bd0b6b4d3f6ea4ccf773f9a1aa2cc30c599312d7a4a533$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7dd598762b14a892630f3bbbb140b34cd50c3291b04aabc0bdb1346b5ca327ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a450fcb9cd0560c69b2bf424099843961500db3aa9a58a15e946d63c013ec5fb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5e670f8f2d537604d9b444a8d008132e7862894295cd2c9f4be650b242dca1d7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b2fa358fca97f5446b193074b61c952712d5c8ecbe9b87e358ed61a767c17b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$004aa2950073807277429b8acd7112a0d8d22b60330a4bb267493d5eee8d4e5b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4cfb2934642b9dea61f259a81b6ec58776d3777b9ec67c5424a22d2efaca7848$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b6f2780428c15ee01d036ca74ecacf4ad465fbd9b1dfeaaeaea19852d3ec60b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2485d198a881b3c7b3a2dff072122ec170a75b39d0e197871159a9bac1207742$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cee9c630391104cef9abe54469de0374f239e265b182a7c5d9f98c5b8ed5f14f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7b929ea25a74fb0331dec9d217aa437911bd116689f7820eb1707ba40179c08f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$94c8c5a4a34d311d5e881e306fcef95e694c969be58c608136e9aa7620049ad6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$251c8a4f29e7a59e8bedb33d45d0104f17696470efcb16c2d289e766e2aaa5f0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$49088d0ef2106af8b78a304e91ef870daa93638754438273da9718d7c2c12f28$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1e00acd4c7d145c1ea062376885ac9aa1772803d764bc03015e95b85d1403094$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 68, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4d524048a7e2844b3a2b9f7e8916043097152b87be0c8347d081a66431833ed6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 69, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3da376fd968356788e7167f1cd11348aca1e2bc84ae53df0fcb6a799c8e0284b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 70, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9a113f728f8f99141c8a77760fbe6719bc39a04d29dfcbd641d9449b1e20298c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 71, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a23e8f7472d07e36619f35052b63fb8723fee823d41851134ca51b96dacc586e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 72, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6a670b5b8fe2678bd6a4acefe3b509cf35b9d4c10f269acdaea44812c24967a0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 73, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f00df32490856db1aefcf5513bc252caeb7754db1238d29956a082eab3ad94c9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 74, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ddb75cf71e09479619391adcead500e774b920d5ae1ddf3a11c9e45c938a20fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 75, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$668906f1a7aa6b172adeb6571d485c9acd1a5168e195a135988fdd277bd60dcf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 76, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$66c31c1072bb9b332110ed5cce5da2c86dc724ca53f6930521bad5442e65c8bf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 77, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2116abdefeca22894de112633ac8885d6c780fd5d9c754d4c960285677e67e17$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 78, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$936dd6a125449de22a58aaea4112002c0fa1f4982cec3b87e1dbce3db0a7477b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 79, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$98e96084e8bf1fd768dd14ffce712cddaeb699bad416bd019fade4dd9276b4ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 80, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$445b42536c20841e338671fe6bd12d4206589938968a6909cd19ca5342b5f834$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 81, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d3fd0007b082b71ba01e1171f31623136eb01f5085a7e9c27d8b7156e3d4f233$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 82, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0845e0943b66dddb9ebd78ac2108e8d704bb3dc78a71b70f5019f9cfa07ac5fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 83, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$478edc78f540fb269b7e9434814eb63f5efa0809a0fd8374ca9e28b31c5c7557$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 84, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$457f81f25f8cc5011123a3a2ea4768180575aa1088099e4607b1ac79fdfdee41$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 85, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$112a3048e2007ea8dbaa695f450c256b3d4555379a6ecca3be03314090b2fe21$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 86, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f381984ce46e0879ab613a8a427eb7643f36e2df7d6bfc0107921b335e14362b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 87, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5d5cb3ba2341d290364c9894e76d678129a1d64a14cd266b1794143455e40f0a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 88, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$55d7d92aa66bb07542c14dfcb788e36c6f49018e96ab81b45555d054ba7236e0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
