-- 明倫高中 113-2 第二次期中考 英文（高一，113 學年度第 2 學期，二段）：
-- 45 single-choice + 32 fill + 2 translation questions,
-- auto-scored target_score 79 (translation 0 pts, maxPoints 4 each).
-- Source: Wei's own paper (臺北市立明倫高級中學 113學年度 第2學期
-- 第二次期中考 一年級英文科試題卷；考試範圍：龍騰版第二冊 U4-U6、
-- 4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13，【試題共 6 頁】，10 頁 PDF =
-- 6 頁試題 + 答案卷（空白）1 頁 + 空白 1 頁 + 解答卷 2 頁）。
-- 題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何
-- 題目；答案取自 PDF 第 9 頁解答卷 p.1（Q1-59）與第 10 頁解答卷 p.2
-- （Q60-61、拼字 1-16、翻譯 1-2），已逐題核對：45 題單選答案字母皆
-- 對應其選項，14 題文意選填答案皆對應其題組選項銀行。解析僅為最簡
-- 事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高一 下學期 第二次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次).
-- NOTE: no school year in the title (Wei 2026-12-13 「不用年度和年分」), so
-- papers from different years share this title; year is in this header only.
-- The Malala cloze (Q11-18) is the paper's most prominent topic and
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
-- 段：第二次期中考 = 二段.
--
-- SCORE: 1 point per auto-scored question by default. Exceptions, all
-- per the paper and flagged: Q60 is 2 points (paper: 每格 1 分，2 格）;
-- Q61 is 2 points (paper p.5 and the p.7 answer sheet both print (2%);
-- the key page prints (1%) — the paper is followed, the key's 1% looks
-- like a typo; see FLAGGED (10)). The paper's section weights are
-- I 10% + II 22% + III 14% + IV 8% + V 14% + VI 8% = 76% (Part I
-- 選擇題 72% + 混合非選題 4%) + Part II 24% = 100, but the
-- timed-attempt endpoint scores 1 pt per correct answer (Q60/Q61: 2);
-- target_score = 79 (the number of auto-scored points in this
-- migration, not the paper's 100). Nothing converts to any other scale,
-- no band / TOEIC / 學測 conversion, no fake content.
-- NOTE: the paper says Q60-61 「每格全對才給分」 (all-or-nothing per
-- question). The online fill scorer grades each blank independently
-- (per-blank points), so a student with 1 of 2 blanks right on Q60
-- earns 1 of 2 points online, where the paper would give 0. Same
-- standing behaviour as 0164 Q61. Also the paper says spelling 「注意
-- 大小寫」 but the online fill scorer is case-insensitive (standing
-- format-doc behaviour). Both flagged here, not silently changed.
--
-- IMAGES: none. No question in this paper needs a photo, graph or figure.
-- Nothing for Wei to upload.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0 for Q1 ... 78 for Q79). now() is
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
--   Q1-10 Vocabulary: 10; Q11-32 Cloze: 22 (11-18 Malala 8, 19-25 Walt
--   Disney 7, 26-32 Wonder/Auggie 7); Q33-46 Passage Completion 文意選填:
--   14 (33-36 true crime 4, 37-46 Eggplant Planet 10) — INCLUDED as type
--   "fill", 1 blank each, 1 pt each, with metadata.wordBank ([B] uses a
--   10-option bank incl. two-letter codes AB/AC/AD/AE/BC); Q47-50
--   Discourse Structure: 4 (optical illusions, FIVE options A-E); Q51-57
--   Reading Comprehension: 7 (51-53 misogyny/Disney 3, 54-57 Taliban 4);
--   Q58-61 Mix Questions (media literacy): 4 (58-59 single 2, 60 fill 2
--   blanks 2 pts, 61 fill 1 blank 2 pts); Spelling 1-16 (online Q62-77):
--   16 fill, 1 pt each, paper letter hints in blanks[].hint; Translation
--   1-2 (online Q78-79): 2, points 0, maxPoints 4 each.
-- TOTAL in this SQL: 79 questions (45 single + 32 fill + 2 translation),
-- 1 hub, 1 bank. TOTAL paper questions: 79 (all in SQL now).
--
-- ANSWER-KEY COVERAGE: all 45 single-choice letters read from the
-- paper's PDF p.9 key page (解答卷 p.1, rotated, re-read upright);
-- Q60-61, spelling 1-16 and translation 1-2 read from the PDF p.10 key
-- page (解答卷 p.2, rotated, re-read upright); none guessed.
-- Cross-check (this generator, fail-loud): every single-choice answer
-- letter exists in that question's options; every 文意選填 answer exists
-- in its group option bank (incl. two-letter codes); Q60's two blanks
-- each accept the key's two words.
-- Semantic spot-checks pass: e.g. Q1 B (cable), Q11 D (, where), Q20 D
-- (stop...from), Q26 B (teasing), Q32 D (the others), Q33 C (moral
-- lessons), Q37 AC (engaging), Q41 AD (diversity), Q47 E, Q51 B, Q54 D,
-- Q58 D, Q59 B, Q60 responsibility/need + emotions/opinions, Q61 read
-- between the lines.
-- FLAGGED (kept verbatim, NOT "fixed"): (1) Q20's blank number appears
-- TWICE in one sentence ("nothing can __20__ you __20__ achieving them");
-- kept verbatim, one question, answer "stop...from". (2) Q32 option (B)
-- is printed "one anther" (typo for "another"); kept verbatim. (3) Q35
-- and Q36 share ONE sentence ("have one thing __35__ ... keep readers
-- and viewers __36__ of their seats"); each question's stem keeps the
-- other marker verbatim, only its own blank is an input. (4) The Disney
-- passage says "It suggested that nothing can ..." (past "suggested"
-- with present-tense main clause) — kept verbatim. (5) The Wonder passage
-- says "change the ways they treat Auggie" — kept verbatim. (6) The
-- Eggplant passage says "have you got caught in the Birdcage Effect?"
-- and "You have if you've ever bought things..." — kept verbatim. (7) The
-- misogyny passage writes "gynē" and "Poems in the Quran encourage" —
-- kept verbatim. (8) Spelling 12's key lists three accepted words
-- (purposely/purposefully/passively) — all three stored as accepted
-- answers, though "passively" means the opposite of the sentence's sense;
-- the key is authoritative. (9) Q60-61's paper rule is all-or-nothing
-- per question, but the online scorer grades per blank (see SCORE note).
-- (10) Q61 POINTS CONFLICT: the exam paper p.5 and the blank answer
-- sheet p.7 both print Q61 as (2%), but the key page p.10 prints
-- "61. read between the lines (1%)". The paper's 2% is followed (2
-- points; also makes VI total 8%: 58 + 59 + 60×2 + 61×2 = 8). If Wei
-- says the key's 1% is right, change Q61 to 1 point (target 78).
-- (11) Translation 1 key gives "all/what" and "(to)" optional and
-- "form/foster/develop/cultivate"; stored first-listed: "all we can do
-- is to encourage ... to form the habit of lifelong learning."
-- Translation 2 key gives "found/discovered", optional "(ever)",
-- "(areas/places/occasions)" and "(in history)"; stored first-listed:
-- "COVID-19, first found in Wuhan, is the first disease to force people
-- to wear masks in public." Alternates are recorded in transcription.md.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$高一 下學期 第二次段考 專屬題庫$r$, $r$明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:88ba10be-ecc0-401a-9657-aae8122b5a4a$r$, $r$exam$r$, $r${"examHubId": "88ba10be-ecc0-401a-9657-aae8122b5a4a"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:88ba10be-ecc0-401a-9657-aae8122b5a4a$r$);

-- Exam hub (published, any school, grade 1, second midterm)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$88ba10be-ecc0-401a-9657-aae8122b5a4a$r$::uuid, $r$高一 下學期 第二次段考$r$, $r$senior$r$, $r$$r$, 1, $r$第二次期中考$r$, 79, NULL, NULL, $r$published$r$, $r$高一 下學期 第二次段考：79 題（單選 45、填空 32、翻譯 2），自動計分滿分 79 分，翻譯每題另計 4 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "第二次期中考", "semester": 2, "chapters": ["龍騰版第二冊 U4-U6", "4U 4月號雜誌選文六篇", "單字書 Ch12-Ch13"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill", "translation"], "difficulty": "normal", "timeLimitSeconds": 4740}$r$::jsonb, $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$88ba10be-ecc0-401a-9657-aae8122b5a4a$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$We bought a new ______ to ensure a stable connection between our computer and the printer.$r$, $r$["ladder", "cable", "jar", "knob"]$r$::jsonb, $r$["cable"]$r$::jsonb, $r$正確答案：(B)cable。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$1b261c066673a14d7e5504c1519d2d19a7816190a20dd197cb1e4fa010b13fff$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1b261c066673a14d7e5504c1519d2d19a7816190a20dd197cb1e4fa010b13fff$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The scientist carefully mixed the ______ with water to observe the chemical reaction.$r$, $r$["cushion", "baggage", "substance", "porcelain"]$r$::jsonb, $r$["substance"]$r$::jsonb, $r$正確答案：(C)substance。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$a0ab1e3b533de67919dc70d9ed2472c9275eb3a6fda52ec21961b687487b569f$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a0ab1e3b533de67919dc70d9ed2472c9275eb3a6fda52ec21961b687487b569f$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$She sprayed a hint of ______ before leaving for the party, confident that the fragrance would leave a lasting impression on everyone.$r$, $r$["perfume", "zipper", "tobacco", "scoop"]$r$::jsonb, $r$["perfume"]$r$::jsonb, $r$正確答案：(A)perfume。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$cf5df58acd57460aee8dc0fd11687716111649712ccad5bd146391cb19bc9197$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf5df58acd57460aee8dc0fd11687716111649712ccad5bd146391cb19bc9197$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The new wearable ______ allows users to monitor their health in real-time, tracking everything from heart rate to sleep patterns.$r$, $r$["parachute", "cotton", "explosive", "device"]$r$::jsonb, $r$["device"]$r$::jsonb, $r$正確答案：(D)device。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$f0ea8c99f1f685bfd1f0d7a72ce13213e537db5fd8b13ade0a7e28f74cea844e$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f0ea8c99f1f685bfd1f0d7a72ce13213e537db5fd8b13ade0a7e28f74cea844e$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In order to finish the project on time, all the team members decided to ______ fully and share their ideas.$r$, $r$["cooperate", "correspond", "dismiss", "permit"]$r$::jsonb, $r$["cooperate"]$r$::jsonb, $r$正確答案：(A)cooperate。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$58d20ab74378213a0a5121dc138319890e678f13829eb06d15b4ff0cb6ccaf21$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$58d20ab74378213a0a5121dc138319890e678f13829eb06d15b4ff0cb6ccaf21$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$People often ______ certain smells with memories from their childhood, like the scent of fried rice reminding them of their grandmother's kitchen.$r$, $r$["protest", "assemble", "associate", "congratulate"]$r$::jsonb, $r$["associate"]$r$::jsonb, $r$正確答案：(C)associate。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$0a246ff5466c4caa7a01cd400d602ac087bbfc1cdcd94304b23a87f2055f153e$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a246ff5466c4caa7a01cd400d602ac087bbfc1cdcd94304b23a87f2055f153e$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Although the prisoner was badly ______ during his captivity, he never revealed the location of the hidden documents.$r$, $r$["united", "tortured", "sued", "opposed"]$r$::jsonb, $r$["tortured"]$r$::jsonb, $r$正確答案：(B)tortured。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$5f5081039a509da41e61c32c4d5e2a231029ef4d4dbd5200e3315d820d67df58$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f5081039a509da41e61c32c4d5e2a231029ef4d4dbd5200e3315d820d67df58$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$She was ______ by all the compliments she received on her presentation, but she remained humble and focused on improving her skills.$r$, $r$["criticized", "advised", "scolded", "flattered"]$r$::jsonb, $r$["flattered"]$r$::jsonb, $r$正確答案：(D)flattered。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$2715279d970b160dcd1c44b3b787c66a65fc9d450e3c192290cc8525d29efeb4$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2715279d970b160dcd1c44b3b787c66a65fc9d450e3c192290cc8525d29efeb4$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Despite the lack of evidence, the ______ about the CEO's resignation spread rapidly through social media and affected investor confidence.$r$, $r$["rumor", "farewell", "arrest", "rebel"]$r$::jsonb, $r$["rumor"]$r$::jsonb, $r$正確答案：(A)rumor。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$0bd9dcb6c8573cda10381a68402f64367ac7f0f65f1a3036d7a0f63040462871$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0bd9dcb6c8573cda10381a68402f64367ac7f0f65f1a3036d7a0f63040462871$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Her ______ as a hardworking and reliable employee helped her get the promotion.$r$, $r$["resistance", "rejection", "reputation", "reception"]$r$::jsonb, $r$["reputation"]$r$::jsonb, $r$正確答案：(C)reputation。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2"}$r$::jsonb, $r$e9667b0db84dfae8a3aedfb4ab3556f48f956851a94f31528bd12d4056e58772$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e9667b0db84dfae8a3aedfb4ab3556f48f956851a94f31528bd12d4056e58772$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school.$r$, $r$["that", ", which", "when", ", where"]$r$::jsonb, $r$[", where"]$r$::jsonb, $r$正確答案：(D), where。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$0a74dc57ab47e5d0e6b51a538b89746e85eb4394dd8fb896cf40969a5c9e9c19$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a74dc57ab47e5d0e6b51a538b89746e85eb4394dd8fb896cf40969a5c9e9c19$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education.$r$, $r$["access", "to access", "accessing", "accessed"]$r$::jsonb, $r$["accessing"]$r$::jsonb, $r$正確答案：(C)accessing。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$cdb258651db9d869ba37291c9854430fa4b626875b2e51d22f45544970ea1e2c$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cdb258651db9d869ba37291c9854430fa4b626875b2e51d22f45544970ea1e2c$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

__13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions.$r$, $r$["Supported", "Supporting", "To support", "Having supported"]$r$::jsonb, $r$["Supported"]$r$::jsonb, $r$正確答案：(A)Supported。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$189b23ba798df5891202a6e12bda9b9bb22e0eb941c46046b079885a1146a913$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$189b23ba798df5891202a6e12bda9b9bb22e0eb941c46046b079885a1146a913$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.$r$, $r$["occupying with", "occupied by", "be occupied by", "that occupying"]$r$::jsonb, $r$["occupied by"]$r$::jsonb, $r$正確答案：(B)occupied by。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$3986403e24bbb63b383a0ae54454d74f9d757547537b53c1ffd125fa592d61f3$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3986403e24bbb63b383a0ae54454d74f9d757547537b53c1ffd125fa592d61f3$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

The Taliban apparently didn't appreciate her speaking out __15__ them.$r$, $r$["against", "for", "as", "with"]$r$::jsonb, $r$["against"]$r$::jsonb, $r$正確答案：(A)against。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$19b2eeb99c952862528b6fe538357118e4a08581b5514b89bc48d7ce44ba00a5$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$19b2eeb99c952862528b6fe538357118e4a08581b5514b89bc48d7ce44ba00a5$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

They eventually __16__ their threat and shot her.$r$, $r$["ended up", "carried out", "met with", "called for"]$r$::jsonb, $r$["carried out"]$r$::jsonb, $r$正確答案：(B)carried out。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$d381ab85a23d2c68be8ce38db86a1c37dcd7ac07d161e878160676c3305f046a$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d381ab85a23d2c68be8ce38db86a1c37dcd7ac07d161e878160676c3305f046a$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan.$r$, $r$["filled with", "depending on", "resulted from", "leading to"]$r$::jsonb, $r$["leading to"]$r$::jsonb, $r$正確答案：(D)leading to。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$c36f192a2c2982721319ddf60dc5e3b51955478ed51dd2d6d39eaeaa45ab7908$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c36f192a2c2982721319ddf60dc5e3b51955478ed51dd2d6d39eaeaa45ab7908$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
On October 9, 2012 in Pakistan, a school bus carrying fourteen girls was halted by two masked men who sought out Malala Yousafzai. Despite the passengers' silence, Malala was identified and shot. This attack stemmed from her advocacy for girls' education in the region ruled by the Taliban __11__ girls were forbidden to attend school. At that time, many Pakistani women often stopped their education and married young. The ruling of the Taliban made the environment harder, which means that all women had difficulty __12__ education. Malala, however, was in a different condition. __13__ by her father, Malala bravely opposed the Taliban's oppressive restrictions. She shared her experiences through a BBC blog and drew global attention to the injustice. In a place __14__ the Taliban, she fought for the opportunities and aspirations for young women.

The Taliban apparently didn't appreciate her speaking out __15__ them. In fact, they were irritated and got very angry. They eventually __16__ their threat and shot her. Miraculously, Malala survived, undergoing surgery and further medical care in Britain. Her remarkable resilience won her worldwide support, __17__ millions demanding equal educational rights in Pakistan. Consequently, the Pakistani government adopted a policy __18__ educational equality. The Malala Fund was established to empower girls globally, and in 2014, Malala became the youngest Nobel Peace Prize laureate. Her powerful message about the transformative power of education continues to inspire the world.

Consequently, the Pakistani government adopted a policy __18__ educational equality.$r$, $r$["ensured", "ensuring", "ensures", "that ensures"]$r$::jsonb, $r$["ensuring"]$r$::jsonb, $r$正確答案：(B)ensuring。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "11-18"}$r$::jsonb, $r$5ed5f1cb40ac176d1dc78aed7078c4f11435cdf49a32897f1199c151c1cc5169$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5ed5f1cb40ac176d1dc78aed7078c4f11435cdf49a32897f1199c151c1cc5169$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
The Walt Disney Company, a globally recognized entertainment giant, has captivated billions with its creations. It has also consistently delivered a powerful message: never abandon your dreams. This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams. It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.

Walt Disney's own life could be seen as a compelling illustration. All he wanted to do __21__ pursue his passion for drawing. Despite facing numerous failures and poverty from time to time, his unwavering belief eventually led to the creation of Mickey Mouse. It rescued his career and __22__ the foundation for his legendary empire.

Later Disney animations, including Mulan and Zootopia, echo this inspirational theme. Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country. While serving in the army, she has to deal with gender-related difficulties. She manages to overcome obstacles along the way through her determination. With the spirit of never giving up, she succeeds. __24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end. Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.

This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams.$r$, $r$["it", "that", "which", "what"]$r$::jsonb, $r$["which"]$r$::jsonb, $r$正確答案：(C)which。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$2ea4fbf7b30c688dcb5397a7962b1c171126d8f2e55c8537acc451813c34b97c$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ea4fbf7b30c688dcb5397a7962b1c171126d8f2e55c8537acc451813c34b97c$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
The Walt Disney Company, a globally recognized entertainment giant, has captivated billions with its creations. It has also consistently delivered a powerful message: never abandon your dreams. This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams. It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.

Walt Disney's own life could be seen as a compelling illustration. All he wanted to do __21__ pursue his passion for drawing. Despite facing numerous failures and poverty from time to time, his unwavering belief eventually led to the creation of Mickey Mouse. It rescued his career and __22__ the foundation for his legendary empire.

Later Disney animations, including Mulan and Zootopia, echo this inspirational theme. Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country. While serving in the army, she has to deal with gender-related difficulties. She manages to overcome obstacles along the way through her determination. With the spirit of never giving up, she succeeds. __24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end. Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.

It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.$r$, $r$["compared...with", "remind...of", "talk...into", "stop...from"]$r$::jsonb, $r$["stop...from"]$r$::jsonb, $r$正確答案：(D)stop...from。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$80938985629a4e131aa1725adf170434ec6c0f2158cca75d775e514fda114366$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$80938985629a4e131aa1725adf170434ec6c0f2158cca75d775e514fda114366$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
The Walt Disney Company, a globally recognized entertainment giant, has captivated billions with its creations. It has also consistently delivered a powerful message: never abandon your dreams. This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams. It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.

Walt Disney's own life could be seen as a compelling illustration. All he wanted to do __21__ pursue his passion for drawing. Despite facing numerous failures and poverty from time to time, his unwavering belief eventually led to the creation of Mickey Mouse. It rescued his career and __22__ the foundation for his legendary empire.

Later Disney animations, including Mulan and Zootopia, echo this inspirational theme. Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country. While serving in the army, she has to deal with gender-related difficulties. She manages to overcome obstacles along the way through her determination. With the spirit of never giving up, she succeeds. __24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end. Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.

All he wanted to do __21__ pursue his passion for drawing.$r$, $r$["is", "are", "was", "were"]$r$::jsonb, $r$["was"]$r$::jsonb, $r$正確答案：(C)was。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$23921cf2e8591300b22c7c7f1259a9b6b4272bdcad00c73a449ad1cbb91dbb56$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$23921cf2e8591300b22c7c7f1259a9b6b4272bdcad00c73a449ad1cbb91dbb56$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
The Walt Disney Company, a globally recognized entertainment giant, has captivated billions with its creations. It has also consistently delivered a powerful message: never abandon your dreams. This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams. It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.

Walt Disney's own life could be seen as a compelling illustration. All he wanted to do __21__ pursue his passion for drawing. Despite facing numerous failures and poverty from time to time, his unwavering belief eventually led to the creation of Mickey Mouse. It rescued his career and __22__ the foundation for his legendary empire.

Later Disney animations, including Mulan and Zootopia, echo this inspirational theme. Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country. While serving in the army, she has to deal with gender-related difficulties. She manages to overcome obstacles along the way through her determination. With the spirit of never giving up, she succeeds. __24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end. Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.

It rescued his career and __22__ the foundation for his legendary empire.$r$, $r$["gave way to", "looked out for", "served as", "aimed at"]$r$::jsonb, $r$["served as"]$r$::jsonb, $r$正確答案：(C)served as。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$a19616794f6845f1f736a00d0d9045dcf0bc0654b62370d9e9a8350779d6f658$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a19616794f6845f1f736a00d0d9045dcf0bc0654b62370d9e9a8350779d6f658$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
The Walt Disney Company, a globally recognized entertainment giant, has captivated billions with its creations. It has also consistently delivered a powerful message: never abandon your dreams. This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams. It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.

Walt Disney's own life could be seen as a compelling illustration. All he wanted to do __21__ pursue his passion for drawing. Despite facing numerous failures and poverty from time to time, his unwavering belief eventually led to the creation of Mickey Mouse. It rescued his career and __22__ the foundation for his legendary empire.

Later Disney animations, including Mulan and Zootopia, echo this inspirational theme. Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country. While serving in the army, she has to deal with gender-related difficulties. She manages to overcome obstacles along the way through her determination. With the spirit of never giving up, she succeeds. __24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end. Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.

Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country.$r$, $r$[", using", ", uses", "who uses", "which uses"]$r$::jsonb, $r$["who uses"]$r$::jsonb, $r$正確答案：(C)who uses。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$3ef49b0674634b44ffff95954051d3bd0c3ace28669e98a10c4bc656e860c8f2$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3ef49b0674634b44ffff95954051d3bd0c3ace28669e98a10c4bc656e860c8f2$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
The Walt Disney Company, a globally recognized entertainment giant, has captivated billions with its creations. It has also consistently delivered a powerful message: never abandon your dreams. This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams. It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.

Walt Disney's own life could be seen as a compelling illustration. All he wanted to do __21__ pursue his passion for drawing. Despite facing numerous failures and poverty from time to time, his unwavering belief eventually led to the creation of Mickey Mouse. It rescued his career and __22__ the foundation for his legendary empire.

Later Disney animations, including Mulan and Zootopia, echo this inspirational theme. Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country. While serving in the army, she has to deal with gender-related difficulties. She manages to overcome obstacles along the way through her determination. With the spirit of never giving up, she succeeds. __24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end. Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.

__24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end.$r$, $r$["Likewise", "On the contrary", "In other words", "Therefore"]$r$::jsonb, $r$["On the contrary"]$r$::jsonb, $r$正確答案：(B)On the contrary。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$1fa45827f333267f7ff38386a6b7339ba893aae39f7836fd86c5fc818b46ab06$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1fa45827f333267f7ff38386a6b7339ba893aae39f7836fd86c5fc818b46ab06$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
The Walt Disney Company, a globally recognized entertainment giant, has captivated billions with its creations. It has also consistently delivered a powerful message: never abandon your dreams. This sentiment is evident in numerous Disney songs, such as "When You Wish Upon a Star," __19__ encourages unwavering belief in one's dreams. It suggested that nothing can __20__ you __20__ achieving them if your heart is truly invested.

Walt Disney's own life could be seen as a compelling illustration. All he wanted to do __21__ pursue his passion for drawing. Despite facing numerous failures and poverty from time to time, his unwavering belief eventually led to the creation of Mickey Mouse. It rescued his career and __22__ the foundation for his legendary empire.

Later Disney animations, including Mulan and Zootopia, echo this inspirational theme. Mulan, despite the disadvantages of being female in a traditional Eastern society __23__ her intelligence to save her country. While serving in the army, she has to deal with gender-related difficulties. She manages to overcome obstacles along the way through her determination. With the spirit of never giving up, she succeeds. __24__, when it comes to Judy in Zootopia, she faces skepticism in her pursuit of becoming a police officer and proves herself in the end. Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.

Ultimately, Disney's legacy proves that even the grandest visions __25__ reality.$r$, $r$["can hardly become", "can become", "could have been", "must be"]$r$::jsonb, $r$["can become"]$r$::jsonb, $r$正確答案：(B)can become。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "19-25"}$r$::jsonb, $r$7f16fba56e6e91754ee5b8da25f2e980632b81a9ab2560b8e3ea370d48c74cab$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7f16fba56e6e91754ee5b8da25f2e980632b81a9ab2560b8e3ea370d48c74cab$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
At the beginning of the school year, life was very difficult for Auggie. Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian. Although he often felt isolated, he was comforted by his two loyal friends, Jack and Summer. He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else. However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be. __29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks. Realizing what had happened, Jack felt guilty and said sorry to Auggie sincerely. He explained that although he was asked to hang out with Auggie at first, he had grown to truly like him.

As the school year progressed, other classmates began to change the ways they treat Auggie. It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers. During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien." Fortunately, Jack and even some former bullies stood up for him, showing their support. After this incident, Auggie noticed that more students interacted with him in a different way. One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him. At the year-end ceremony, he experienced something really special — for the first time, he felt like he truly belonged, surrounded by classmates who saw him as just another friend.

Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian.$r$, $r$["teased", "teasing", "scared", "scaring"]$r$::jsonb, $r$["teasing"]$r$::jsonb, $r$正確答案：(B)teasing。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$10dac238659b0c0c7bdd4076aaf265fe082f480d578a51c584c588ebeb9c5782$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$10dac238659b0c0c7bdd4076aaf265fe082f480d578a51c584c588ebeb9c5782$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
At the beginning of the school year, life was very difficult for Auggie. Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian. Although he often felt isolated, he was comforted by his two loyal friends, Jack and Summer. He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else. However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be. __29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks. Realizing what had happened, Jack felt guilty and said sorry to Auggie sincerely. He explained that although he was asked to hang out with Auggie at first, he had grown to truly like him.

As the school year progressed, other classmates began to change the ways they treat Auggie. It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers. During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien." Fortunately, Jack and even some former bullies stood up for him, showing their support. After this incident, Auggie noticed that more students interacted with him in a different way. One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him. At the year-end ceremony, he experienced something really special — for the first time, he felt like he truly belonged, surrounded by classmates who saw him as just another friend.

He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else.$r$, $r$["jump", "fill", "dip", "fit"]$r$::jsonb, $r$["fit"]$r$::jsonb, $r$正確答案：(D)fit。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$e101ff49bd8255ce0c4b754041f3a205c9f2a86b76203c99e1a840327c4d203b$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e101ff49bd8255ce0c4b754041f3a205c9f2a86b76203c99e1a840327c4d203b$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
At the beginning of the school year, life was very difficult for Auggie. Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian. Although he often felt isolated, he was comforted by his two loyal friends, Jack and Summer. He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else. However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be. __29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks. Realizing what had happened, Jack felt guilty and said sorry to Auggie sincerely. He explained that although he was asked to hang out with Auggie at first, he had grown to truly like him.

As the school year progressed, other classmates began to change the ways they treat Auggie. It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers. During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien." Fortunately, Jack and even some former bullies stood up for him, showing their support. After this incident, Auggie noticed that more students interacted with him in a different way. One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him. At the year-end ceremony, he experienced something really special — for the first time, he felt like he truly belonged, surrounded by classmates who saw him as just another friend.

However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be.$r$, $r$["was told", "tells", "telling", "to tell"]$r$::jsonb, $r$["telling"]$r$::jsonb, $r$正確答案：(C)telling。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$e95907bad1d2e7d75c3c77df7e04be5e2e9ccc7baaadd6eeeba542f8dd8a96d6$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e95907bad1d2e7d75c3c77df7e04be5e2e9ccc7baaadd6eeeba542f8dd8a96d6$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
At the beginning of the school year, life was very difficult for Auggie. Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian. Although he often felt isolated, he was comforted by his two loyal friends, Jack and Summer. He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else. However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be. __29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks. Realizing what had happened, Jack felt guilty and said sorry to Auggie sincerely. He explained that although he was asked to hang out with Auggie at first, he had grown to truly like him.

As the school year progressed, other classmates began to change the ways they treat Auggie. It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers. During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien." Fortunately, Jack and even some former bullies stood up for him, showing their support. After this incident, Auggie noticed that more students interacted with him in a different way. One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him. At the year-end ceremony, he experienced something really special — for the first time, he felt like he truly belonged, surrounded by classmates who saw him as just another friend.

__29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks.$r$, $r$["Heartbroken", "Heartbreaking", "Heartbreak", "Heartbreaks"]$r$::jsonb, $r$["Heartbroken"]$r$::jsonb, $r$正確答案：(A)Heartbroken。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$86f210428917666669e2c3d424c2cdb0f670c82860875d81564a867b32db568a$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$86f210428917666669e2c3d424c2cdb0f670c82860875d81564a867b32db568a$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
At the beginning of the school year, life was very difficult for Auggie. Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian. Although he often felt isolated, he was comforted by his two loyal friends, Jack and Summer. He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else. However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be. __29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks. Realizing what had happened, Jack felt guilty and said sorry to Auggie sincerely. He explained that although he was asked to hang out with Auggie at first, he had grown to truly like him.

As the school year progressed, other classmates began to change the ways they treat Auggie. It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers. During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien." Fortunately, Jack and even some former bullies stood up for him, showing their support. After this incident, Auggie noticed that more students interacted with him in a different way. One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him. At the year-end ceremony, he experienced something really special — for the first time, he felt like he truly belonged, surrounded by classmates who saw him as just another friend.

It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers.$r$, $r$["which", "when", "who", "that"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(D)that。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$cd94c74c83ca5da0560c091130bbb975ac12274b7688274144ca78e46a9407d0$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cd94c74c83ca5da0560c091130bbb975ac12274b7688274144ca78e46a9407d0$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
At the beginning of the school year, life was very difficult for Auggie. Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian. Although he often felt isolated, he was comforted by his two loyal friends, Jack and Summer. He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else. However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be. __29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks. Realizing what had happened, Jack felt guilty and said sorry to Auggie sincerely. He explained that although he was asked to hang out with Auggie at first, he had grown to truly like him.

As the school year progressed, other classmates began to change the ways they treat Auggie. It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers. During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien." Fortunately, Jack and even some former bullies stood up for him, showing their support. After this incident, Auggie noticed that more students interacted with him in a different way. One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him. At the year-end ceremony, he experienced something really special — for the first time, he felt like he truly belonged, surrounded by classmates who saw him as just another friend.

During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien."$r$, $r$["calling", "called", "mentioning", "mentioned"]$r$::jsonb, $r$["calling"]$r$::jsonb, $r$正確答案：(A)calling。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$efe3b3f335c05564eb5fbbef0105916993867acad656aced01e73d61eb56b165$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$efe3b3f335c05564eb5fbbef0105916993867acad656aced01e73d61eb56b165$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
At the beginning of the school year, life was very difficult for Auggie. Due to his unusual appearance, Auggie constantly faced stares, whispers, and cruel __26__ from classmates like Julian. Although he often felt isolated, he was comforted by his two loyal friends, Jack and Summer. He was especially excited about Halloween, his favorite holiday, because wearing a mask allowed him to __27__ in with everyone else. However, Halloween turned into a painful experience when Auggie overheard Jack __28__ Julian that he befriended Auggie only because the head of school had asked him to be. __29__ and betrayed, Auggie ran home in tears and avoided Jack for weeks. Realizing what had happened, Jack felt guilty and said sorry to Auggie sincerely. He explained that although he was asked to hang out with Auggie at first, he had grown to truly like him.

As the school year progressed, other classmates began to change the ways they treat Auggie. It was Auggie's kindness and sense of humor __30__ had earned the respect of many peers. During the camping trip, a group of older boys from another school bullied Auggie, __31__ him names like "alien." Fortunately, Jack and even some former bullies stood up for him, showing their support. After this incident, Auggie noticed that more students interacted with him in a different way. One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him. At the year-end ceremony, he experienced something really special — for the first time, he felt like he truly belonged, surrounded by classmates who saw him as just another friend.

One greeted him kindly, another treated him like a regular kid, and __32__ weren't afraid to talk or touch him.$r$, $r$["the other", "one anther", "others", "the others"]$r$::jsonb, $r$["the others"]$r$::jsonb, $r$正確答案：(D)the others。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "26-32"}$r$::jsonb, $r$f46b95904078c5e8c0d7beaf7453934f31be93e1570eedd3dbfcae1f1da0daf9$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f46b95904078c5e8c0d7beaf7453934f31be93e1570eedd3dbfcae1f1da0daf9$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
True crime seems to be a timeless theme embraced by the general public. This genre started to take shape in 16th-century England, when local crimes were reported in pamphlets and often with __33__ included. People at that time thus learned unknowingly what would happen if they did something wrong. In 1966, the American novelist Truman Capote's In Cold Blood was viewed as a __34__ because it set a new standard to true crime by blending real facts with storytelling. In the modern digital era, true crime shows such as Baby Reindeer and Inventing Anna keep topping the Netflix charts and appealing to an even wider range of viewers. All the suspenseful works mentioned above have one thing __35__: they dive into real-life mysteries, crimes, and complex human psychology, trigger humans' survival instincts, and at the same time keep readers and viewers __36__ of their seats. Incredibly thrilling! Who won't love it?

This genre started to take shape in 16th-century England, when local crimes were reported in pamphlets and often with ＿＿＿＿ included.$r$, $r$[]$r$::jsonb, $r$["moral lessons"]$r$::jsonb, $r$正確答案：moral lessons。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["moral lessons"]}], "wordBank": ["(A) in common", "(B) milestone", "(C) moral lessons", "(D) on the edge"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$7f429cbad465ae05418e6a28be745dd13bbc2c8c395f0c2e1dfca89982214446$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7f429cbad465ae05418e6a28be745dd13bbc2c8c395f0c2e1dfca89982214446$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
True crime seems to be a timeless theme embraced by the general public. This genre started to take shape in 16th-century England, when local crimes were reported in pamphlets and often with __33__ included. People at that time thus learned unknowingly what would happen if they did something wrong. In 1966, the American novelist Truman Capote's In Cold Blood was viewed as a __34__ because it set a new standard to true crime by blending real facts with storytelling. In the modern digital era, true crime shows such as Baby Reindeer and Inventing Anna keep topping the Netflix charts and appealing to an even wider range of viewers. All the suspenseful works mentioned above have one thing __35__: they dive into real-life mysteries, crimes, and complex human psychology, trigger humans' survival instincts, and at the same time keep readers and viewers __36__ of their seats. Incredibly thrilling! Who won't love it?

In 1966, the American novelist Truman Capote's In Cold Blood was viewed as a ＿＿＿＿ because it set a new standard to true crime by blending real facts with storytelling.$r$, $r$[]$r$::jsonb, $r$["milestone"]$r$::jsonb, $r$正確答案：milestone。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["milestone"]}], "wordBank": ["(A) in common", "(B) milestone", "(C) moral lessons", "(D) on the edge"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$cb5e7e9ad7c44c6efdeea0f2d4009eed374e1f0a7c9c13dcfb724e231e193225$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb5e7e9ad7c44c6efdeea0f2d4009eed374e1f0a7c9c13dcfb724e231e193225$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
True crime seems to be a timeless theme embraced by the general public. This genre started to take shape in 16th-century England, when local crimes were reported in pamphlets and often with __33__ included. People at that time thus learned unknowingly what would happen if they did something wrong. In 1966, the American novelist Truman Capote's In Cold Blood was viewed as a __34__ because it set a new standard to true crime by blending real facts with storytelling. In the modern digital era, true crime shows such as Baby Reindeer and Inventing Anna keep topping the Netflix charts and appealing to an even wider range of viewers. All the suspenseful works mentioned above have one thing __35__: they dive into real-life mysteries, crimes, and complex human psychology, trigger humans' survival instincts, and at the same time keep readers and viewers __36__ of their seats. Incredibly thrilling! Who won't love it?

All the suspenseful works mentioned above have one thing ＿＿＿＿: they dive into real-life mysteries, crimes, and complex human psychology, trigger humans' survival instincts, and at the same time keep readers and viewers __36__ of their seats.$r$, $r$[]$r$::jsonb, $r$["in common"]$r$::jsonb, $r$正確答案：in common。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["in common"]}], "wordBank": ["(A) in common", "(B) milestone", "(C) moral lessons", "(D) on the edge"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$2b568d51e28dff66fe31700afcbd54451403b487edc8f4ee4694d316c90fb2e7$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2b568d51e28dff66fe31700afcbd54451403b487edc8f4ee4694d316c90fb2e7$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 33-36 題】
True crime seems to be a timeless theme embraced by the general public. This genre started to take shape in 16th-century England, when local crimes were reported in pamphlets and often with __33__ included. People at that time thus learned unknowingly what would happen if they did something wrong. In 1966, the American novelist Truman Capote's In Cold Blood was viewed as a __34__ because it set a new standard to true crime by blending real facts with storytelling. In the modern digital era, true crime shows such as Baby Reindeer and Inventing Anna keep topping the Netflix charts and appealing to an even wider range of viewers. All the suspenseful works mentioned above have one thing __35__: they dive into real-life mysteries, crimes, and complex human psychology, trigger humans' survival instincts, and at the same time keep readers and viewers __36__ of their seats. Incredibly thrilling! Who won't love it?

All the suspenseful works mentioned above have one thing __35__: they dive into real-life mysteries, crimes, and complex human psychology, trigger humans' survival instincts, and at the same time keep readers and viewers ＿＿＿＿ of their seats.$r$, $r$[]$r$::jsonb, $r$["on the edge"]$r$::jsonb, $r$正確答案：on the edge。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["on the edge"]}], "wordBank": ["(A) in common", "(B) milestone", "(C) moral lessons", "(D) on the edge"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$f1f670e69a6be69e1660483fac9651c51bab3a5dddc5e534488b3cef944a0aa7$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f1f670e69a6be69e1660483fac9651c51bab3a5dddc5e534488b3cef944a0aa7$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

Today, as usual, we'll present you with fun and ＿＿＿＿ news and facts, hoping to keep you hooked till the end.$r$, $r$[]$r$::jsonb, $r$["engaging"]$r$::jsonb, $r$正確答案：engaging。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["engaging"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$d6b6996738cc7fb7e4114b04e3c91b6b4d0329e064244757fe022fed338b3dc5$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d6b6996738cc7fb7e4114b04e3c91b6b4d0329e064244757fe022fed338b3dc5$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

For instance, you are given an empty birdcage as a gift, and you ＿＿＿＿ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage.$r$, $r$[]$r$::jsonb, $r$["end up"]$r$::jsonb, $r$正確答案：end up。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["end up"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$8c60bb86df4834de8a6b552d3fa094f5829afd2cbf7f4248801e6153e936c5fc$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8c60bb86df4834de8a6b552d3fa094f5829afd2cbf7f4248801e6153e936c5fc$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are ＿＿＿＿ by others, and we tend to change our behavior due to social pressures.$r$, $r$[]$r$::jsonb, $r$["perceived"]$r$::jsonb, $r$正確答案：perceived。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["perceived"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$87e6371466e1eede4d4c45a4ddb86da68860aaa266a1239bd9db40bc756b3aed$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$87e6371466e1eede4d4c45a4ddb86da68860aaa266a1239bd9db40bc756b3aed$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

How to break free from its influence? Easy. Just stay ＿＿＿＿ of what you desire and what you actually need.$r$, $r$[]$r$::jsonb, $r$["mindful"]$r$::jsonb, $r$正確答案：mindful。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["mindful"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$5b96e3b624aca87d4500505b5883b7536d1e8e909701f46178d41d502fc9242f$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5b96e3b624aca87d4500505b5883b7536d1e8e909701f46178d41d502fc9242f$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

Next, new emojis for black hairstyles were released recently to add ＿＿＿＿ and break the bias in the digital community.$r$, $r$[]$r$::jsonb, $r$["diversity"]$r$::jsonb, $r$正確答案：diversity。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["diversity"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$a02ff5c83d4186da73fc9349fd8897974a747b0576d685d8a7487fe80f682d01$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a02ff5c83d4186da73fc9349fd8897974a747b0576d685d8a7487fe80f682d01$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

RISE.365 is the creator of the new emojis and a community support group ＿＿＿＿ in London.$r$, $r$[]$r$::jsonb, $r$["based"]$r$::jsonb, $r$正確答案：based。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["based"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$f663a992be8eea2a79b4ea77be14e8b63e63bbbc07f737a3ad72edc1ee211e8b$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f663a992be8eea2a79b4ea77be14e8b63e63bbbc07f737a3ad72edc1ee211e8b$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

It says black hairstyles have long been ＿＿＿＿ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world.$r$, $r$[]$r$::jsonb, $r$["underrepresented"]$r$::jsonb, $r$正確答案：underrepresented。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["underrepresented"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$076cdefff3f17229a485c8350e2271d6e8ec76bb5bfadc45e6ade9bdc0e3a213$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$076cdefff3f17229a485c8350e2271d6e8ec76bb5bfadc45e6ade9bdc0e3a213$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

Separated by two islands, New Zealand is ＿＿＿＿ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies.$r$, $r$[]$r$::jsonb, $r$["home"]$r$::jsonb, $r$正確答案：home。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["home"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$83e420683da8eff984cdacf8341b201313270cdb015099c41682fa2925bf5ab4$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$83e420683da8eff984cdacf8341b201313270cdb015099c41682fa2925bf5ab4$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

Today, the Haka and the silver fern are both valuable cultural ＿＿＿＿ owned by Kiwis, and closely related to their national rugby team.$r$, $r$[]$r$::jsonb, $r$["heritage"]$r$::jsonb, $r$正確答案：heritage。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["heritage"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$7ccff0d159d6f2314ca628c0973d37af6d2df2d678f57392635baf79c95edc69$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7ccff0d159d6f2314ca628c0973d37af6d2df2d678f57392635baf79c95edc69$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 37-46 題】
Welcome to tune in Min-Lung Eggplant Planet, one of the most informative campus podcasts you can't miss out on. Today, as usual, we'll present you with fun and __37__ news and facts, hoping to keep you hooked till the end. Stay tuned!

First, have you got caught in the Birdcage Effect? You have if you've ever bought things you didn't necessarily need only to justify your previous actions. For instance, you are given an empty birdcage as a gift, and you __38__ buying a bird to raise because your family and friends continually ask you why there is no bird inside every time they see the empty cage. Reasons that you eventually submit to their opinions are from the basic human nature – we are concerned about how we are __39__ by others, and we tend to change our behavior due to social pressures. How to break free from its influence? Easy. Just stay __40__ of what you desire and what you actually need.

Next, new emojis for black hairstyles were released recently to add __41__ and break the bias in the digital community. These emojis include afros, braids, cornrows and locs, which positively change the long-existing texturism, a form of bias that favors straight or loosely textured hair over Afro-textured styles. RISE.365 is the creator of the new emojis and a community support group __42__ in London. It says black hairstyles have long been __43__ on social media, and these new emojis will definitely break stereotypes and promote inclusivity to the whole world. Good to see.

Then comes a riddle. Glaciers, a fjord, the Haka, rugby, and the silver fern. What country do you think of when you read these hints? Yes, it's New Zealand! Separated by two islands, New Zealand is __44__ to many breathtaking natural sights as well as the iconic Maori culture, which features the Haka, a fierce war dance the indigenous people once used to intimidate enemies. Today, the Haka and the silver fern are both valuable cultural __45__ owned by Kiwis, and closely related to their national rugby team. You're confused with Kiwis? Well, it's not the fruit rich in Vitamin C or the nocturnal flightless bird that we're referring to. It means those who identify themselves with New Zealand. Along with the Haka, it's surely a nickname that Kiwis will __46__ for generations.

That's all for our Eggplant Planet today. Thank you for tuning in. See you next time.

Along with the Haka, it's surely a nickname that Kiwis will ＿＿＿＿ for generations.$r$, $r$[]$r$::jsonb, $r$["pass down"]$r$::jsonb, $r$正確答案：pass down。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["pass down"]}], "wordBank": ["(A) underrepresented", "(B) heritage", "(C) based", "(D) perceived", "(E) mindful", "(AB) pass down", "(AC) engaging", "(AD) diversity", "(AE) end up", "(BC) home"], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$f8cbfa03882b7a0d504b36f4bafcbf19666a348d6e3c18bd9c0314770faa4b61$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f8cbfa03882b7a0d504b36f4bafcbf19666a348d6e3c18bd9c0314770faa4b61$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 47-50 題】
You may have heard the famous saying, "seeing is believing," but can you always trust your eyes? The truth is, what you see and what your brain thinks you see can be different. Your eyes gather information and send it to your brain, which then assembles and processes it. Sometimes, your brain has to make guesses to fill in missing information. __47__. These are called optical illusions. They occur when your brain is tricked into thinking the shapes are different sizes, even though they are actually the same.

One example of an optical illusion is the Jastrow illusion, discovered in 1889. In this illusion, two identical curved shapes, each with two short, straight sides, are placed one above the other. The straight sides are lined up, but somehow, the lower shape looks bigger. __48__. When one shape is placed over the other, you can see that they are the same size.

Optical illusions come in many different types. Some illusions play tricks with color and brightness, making an object appear lighter or darker than it really is. __49__. There are also perspective illusions, where the brain misjudges the size of objects based on their position or background. Each type of illusion gives scientists clues about how the brain works and how we perceive the world.

__50__. By learning how and why we are fooled, scientists can develop new ways to help people with vision problems and even improve technology, such as virtual reality systems. Optical illusions remind us that seeing is not always believing and that our brains, though powerful, can sometimes be tricked by what we think we see.

Sometimes, your brain has to make guesses to fill in missing information. __47__.$r$, $r$["Others confuse your sense of motion, making a still image seem like it's spinning or moving.", "Our eyes and brains can be misled because they try to recognize and interpret patterns, shadows, shapes, and colors.", "Studying optical illusions helps researchers better understand human vision and brain function.", "Optical illusions were often attributed to witchcraft, spirits, or supernatural forces in ancient times.", "It can even create images that aren't really there."]$r$::jsonb, $r$["It can even create images that aren't really there."]$r$::jsonb, $r$正確答案：(E)It can even create images that aren't really there.。$r$, $r${"paperNumber": 47, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "47-50"}$r$::jsonb, $r$54b82096496cce45c12970ef4ec4ff5aa6d359ee46a29b2375bc4a5006719bf0$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$54b82096496cce45c12970ef4ec4ff5aa6d359ee46a29b2375bc4a5006719bf0$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 47-50 題】
You may have heard the famous saying, "seeing is believing," but can you always trust your eyes? The truth is, what you see and what your brain thinks you see can be different. Your eyes gather information and send it to your brain, which then assembles and processes it. Sometimes, your brain has to make guesses to fill in missing information. __47__. These are called optical illusions. They occur when your brain is tricked into thinking the shapes are different sizes, even though they are actually the same.

One example of an optical illusion is the Jastrow illusion, discovered in 1889. In this illusion, two identical curved shapes, each with two short, straight sides, are placed one above the other. The straight sides are lined up, but somehow, the lower shape looks bigger. __48__. When one shape is placed over the other, you can see that they are the same size.

Optical illusions come in many different types. Some illusions play tricks with color and brightness, making an object appear lighter or darker than it really is. __49__. There are also perspective illusions, where the brain misjudges the size of objects based on their position or background. Each type of illusion gives scientists clues about how the brain works and how we perceive the world.

__50__. By learning how and why we are fooled, scientists can develop new ways to help people with vision problems and even improve technology, such as virtual reality systems. Optical illusions remind us that seeing is not always believing and that our brains, though powerful, can sometimes be tricked by what we think we see.

The straight sides are lined up, but somehow, the lower shape looks bigger. __48__.$r$, $r$["Others confuse your sense of motion, making a still image seem like it's spinning or moving.", "Our eyes and brains can be misled because they try to recognize and interpret patterns, shadows, shapes, and colors.", "Studying optical illusions helps researchers better understand human vision and brain function.", "Optical illusions were often attributed to witchcraft, spirits, or supernatural forces in ancient times.", "It can even create images that aren't really there."]$r$::jsonb, $r$["Our eyes and brains can be misled because they try to recognize and interpret patterns, shadows, shapes, and colors."]$r$::jsonb, $r$正確答案：(B)Our eyes and brains can be misled because they try to recognize and interpret patterns, shadows, shapes, and colors.。$r$, $r${"paperNumber": 48, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "47-50"}$r$::jsonb, $r$42e212f5f7f262c09e4b4faa53b557cc82efe91f4fc7a8375b2e0cb207918e0d$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$42e212f5f7f262c09e4b4faa53b557cc82efe91f4fc7a8375b2e0cb207918e0d$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 47-50 題】
You may have heard the famous saying, "seeing is believing," but can you always trust your eyes? The truth is, what you see and what your brain thinks you see can be different. Your eyes gather information and send it to your brain, which then assembles and processes it. Sometimes, your brain has to make guesses to fill in missing information. __47__. These are called optical illusions. They occur when your brain is tricked into thinking the shapes are different sizes, even though they are actually the same.

One example of an optical illusion is the Jastrow illusion, discovered in 1889. In this illusion, two identical curved shapes, each with two short, straight sides, are placed one above the other. The straight sides are lined up, but somehow, the lower shape looks bigger. __48__. When one shape is placed over the other, you can see that they are the same size.

Optical illusions come in many different types. Some illusions play tricks with color and brightness, making an object appear lighter or darker than it really is. __49__. There are also perspective illusions, where the brain misjudges the size of objects based on their position or background. Each type of illusion gives scientists clues about how the brain works and how we perceive the world.

__50__. By learning how and why we are fooled, scientists can develop new ways to help people with vision problems and even improve technology, such as virtual reality systems. Optical illusions remind us that seeing is not always believing and that our brains, though powerful, can sometimes be tricked by what we think we see.

Some illusions play tricks with color and brightness, making an object appear lighter or darker than it really is. __49__.$r$, $r$["Others confuse your sense of motion, making a still image seem like it's spinning or moving.", "Our eyes and brains can be misled because they try to recognize and interpret patterns, shadows, shapes, and colors.", "Studying optical illusions helps researchers better understand human vision and brain function.", "Optical illusions were often attributed to witchcraft, spirits, or supernatural forces in ancient times.", "It can even create images that aren't really there."]$r$::jsonb, $r$["Others confuse your sense of motion, making a still image seem like it's spinning or moving."]$r$::jsonb, $r$正確答案：(A)Others confuse your sense of motion, making a still image seem like it's spinning or moving.。$r$, $r${"paperNumber": 49, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "47-50"}$r$::jsonb, $r$25017e65d58adf86c7717cd690fc03775e3181a23f52c59682d9cc93ce92d729$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$25017e65d58adf86c7717cd690fc03775e3181a23f52c59682d9cc93ce92d729$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 47-50 題】
You may have heard the famous saying, "seeing is believing," but can you always trust your eyes? The truth is, what you see and what your brain thinks you see can be different. Your eyes gather information and send it to your brain, which then assembles and processes it. Sometimes, your brain has to make guesses to fill in missing information. __47__. These are called optical illusions. They occur when your brain is tricked into thinking the shapes are different sizes, even though they are actually the same.

One example of an optical illusion is the Jastrow illusion, discovered in 1889. In this illusion, two identical curved shapes, each with two short, straight sides, are placed one above the other. The straight sides are lined up, but somehow, the lower shape looks bigger. __48__. When one shape is placed over the other, you can see that they are the same size.

Optical illusions come in many different types. Some illusions play tricks with color and brightness, making an object appear lighter or darker than it really is. __49__. There are also perspective illusions, where the brain misjudges the size of objects based on their position or background. Each type of illusion gives scientists clues about how the brain works and how we perceive the world.

__50__. By learning how and why we are fooled, scientists can develop new ways to help people with vision problems and even improve technology, such as virtual reality systems. Optical illusions remind us that seeing is not always believing and that our brains, though powerful, can sometimes be tricked by what we think we see.

__50__. By learning how and why we are fooled, scientists can develop new ways to help people with vision problems and even improve technology, such as virtual reality systems.$r$, $r$["Others confuse your sense of motion, making a still image seem like it's spinning or moving.", "Our eyes and brains can be misled because they try to recognize and interpret patterns, shadows, shapes, and colors.", "Studying optical illusions helps researchers better understand human vision and brain function.", "Optical illusions were often attributed to witchcraft, spirits, or supernatural forces in ancient times.", "It can even create images that aren't really there."]$r$::jsonb, $r$["Studying optical illusions helps researchers better understand human vision and brain function."]$r$::jsonb, $r$正確答案：(C)Studying optical illusions helps researchers better understand human vision and brain function.。$r$, $r${"paperNumber": 50, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "47-50"}$r$::jsonb, $r$94036e57a63ca4877f2218ee704816dfc2ab7bf4ed59a3dbc0a623d1d6c99114$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$94036e57a63ca4877f2218ee704816dfc2ab7bf4ed59a3dbc0a623d1d6c99114$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 51-53 題】
Misogyny, defined as the dislike of, contempt for, or prejudice against women, has deep historical roots and widespread societal impacts. The term originates from Greek—misos (hatred) and gynē (woman)—reflecting how long such biases have existed. Historically, misogyny can be traced back to male-dominant systems that lower women to inferior roles in society. In religious texts, philosophical works, and legal systems, women were often portrayed as weaker, less rational, or inherently flawed. These biases further limited women's rights to education, work, or political participation.

The social effects of misogyny are still evident today. Underrepresentation in leadership roles, gender inequality in pay, and societal expectations on appearance and behavior all stem from these outdated beliefs. Misogyny can also be noticeable in more violent forms, such as harassment and abuse, both online and offline. However, there has also been a growing global awareness toward this harmful thought, thanks in part to feminist movements, education, and changes in media portrayal.

One notable contributor to this shift is popular culture—particularly media that reaches young audiences, such as Disney films. For decades, Disney's female characters embodied traditional gender roles. Early princesses like Snow White (1937), Cinderella (1950), and Aurora from Sleeping Beauty (1959) were kind-hearted and beautiful but lovestruck, passively waiting for princes to rescue them. However, over the years, the image of Disney heroines has undergone a dramatic transformation. Modern characters such as Mulan (1998), Merida in Brave (2012), Elsa in Frozen (2013), and Raya from Raya and the Last Dragon (2021) are portrayed as brave, independent, and complex individuals. They fight for their families and their values, often rejecting romantic storylines. These changes were influenced by growing awareness of gender issues, and feedback from audiences demanding more empowering role models for girls.

Public response to this change has been largely positive. Many parents and educators have praised Disney's efforts to reflect real-world gender dynamics and to encourage self-reliance and leadership in girls. Young viewers are now exposed to characters who solve problems with intelligence, courage, and cooperation—not just beauty or charm. Though there is still criticism about diversity, the general trend for greater gender equality is clear and welcoming.

Which statement best defines misogyny as described in the passage?$r$, $r$["Misogyny means women should be strong and independent.", "Misogyny is hatred or prejudice against women.", "Misogyny refers to female roles in fairy tales.", "Misogyny means equal rights for men and women."]$r$::jsonb, $r$["Misogyny is hatred or prejudice against women."]$r$::jsonb, $r$正確答案：(B)Misogyny is hatred or prejudice against women.。$r$, $r${"paperNumber": 51, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "51-53"}$r$::jsonb, $r$e6918baae5bb672fb58ab07d3e52a7bcfff3d26f15fd7b7e0e5a06e4a30d9701$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e6918baae5bb672fb58ab07d3e52a7bcfff3d26f15fd7b7e0e5a06e4a30d9701$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 51-53 題】
Misogyny, defined as the dislike of, contempt for, or prejudice against women, has deep historical roots and widespread societal impacts. The term originates from Greek—misos (hatred) and gynē (woman)—reflecting how long such biases have existed. Historically, misogyny can be traced back to male-dominant systems that lower women to inferior roles in society. In religious texts, philosophical works, and legal systems, women were often portrayed as weaker, less rational, or inherently flawed. These biases further limited women's rights to education, work, or political participation.

The social effects of misogyny are still evident today. Underrepresentation in leadership roles, gender inequality in pay, and societal expectations on appearance and behavior all stem from these outdated beliefs. Misogyny can also be noticeable in more violent forms, such as harassment and abuse, both online and offline. However, there has also been a growing global awareness toward this harmful thought, thanks in part to feminist movements, education, and changes in media portrayal.

One notable contributor to this shift is popular culture—particularly media that reaches young audiences, such as Disney films. For decades, Disney's female characters embodied traditional gender roles. Early princesses like Snow White (1937), Cinderella (1950), and Aurora from Sleeping Beauty (1959) were kind-hearted and beautiful but lovestruck, passively waiting for princes to rescue them. However, over the years, the image of Disney heroines has undergone a dramatic transformation. Modern characters such as Mulan (1998), Merida in Brave (2012), Elsa in Frozen (2013), and Raya from Raya and the Last Dragon (2021) are portrayed as brave, independent, and complex individuals. They fight for their families and their values, often rejecting romantic storylines. These changes were influenced by growing awareness of gender issues, and feedback from audiences demanding more empowering role models for girls.

Public response to this change has been largely positive. Many parents and educators have praised Disney's efforts to reflect real-world gender dynamics and to encourage self-reliance and leadership in girls. Young viewers are now exposed to characters who solve problems with intelligence, courage, and cooperation—not just beauty or charm. Though there is still criticism about diversity, the general trend for greater gender equality is clear and welcoming.

Why did Disney change the portrayal of female characters?$r$, $r$["Due to societal demands for stronger heroines.", "To reduce the length and budgets of their movies.", "To obey laws recently made about gender equality.", "Because misogyny no longer exists in modern cultures."]$r$::jsonb, $r$["Due to societal demands for stronger heroines."]$r$::jsonb, $r$正確答案：(A)Due to societal demands for stronger heroines.。$r$, $r${"paperNumber": 52, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "51-53"}$r$::jsonb, $r$3d2965ee7417d49e96364d68e7e88b87e986da96c1330aac164b93a71a9146ee$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d2965ee7417d49e96364d68e7e88b87e986da96c1330aac164b93a71a9146ee$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 51-53 題】
Misogyny, defined as the dislike of, contempt for, or prejudice against women, has deep historical roots and widespread societal impacts. The term originates from Greek—misos (hatred) and gynē (woman)—reflecting how long such biases have existed. Historically, misogyny can be traced back to male-dominant systems that lower women to inferior roles in society. In religious texts, philosophical works, and legal systems, women were often portrayed as weaker, less rational, or inherently flawed. These biases further limited women's rights to education, work, or political participation.

The social effects of misogyny are still evident today. Underrepresentation in leadership roles, gender inequality in pay, and societal expectations on appearance and behavior all stem from these outdated beliefs. Misogyny can also be noticeable in more violent forms, such as harassment and abuse, both online and offline. However, there has also been a growing global awareness toward this harmful thought, thanks in part to feminist movements, education, and changes in media portrayal.

One notable contributor to this shift is popular culture—particularly media that reaches young audiences, such as Disney films. For decades, Disney's female characters embodied traditional gender roles. Early princesses like Snow White (1937), Cinderella (1950), and Aurora from Sleeping Beauty (1959) were kind-hearted and beautiful but lovestruck, passively waiting for princes to rescue them. However, over the years, the image of Disney heroines has undergone a dramatic transformation. Modern characters such as Mulan (1998), Merida in Brave (2012), Elsa in Frozen (2013), and Raya from Raya and the Last Dragon (2021) are portrayed as brave, independent, and complex individuals. They fight for their families and their values, often rejecting romantic storylines. These changes were influenced by growing awareness of gender issues, and feedback from audiences demanding more empowering role models for girls.

Public response to this change has been largely positive. Many parents and educators have praised Disney's efforts to reflect real-world gender dynamics and to encourage self-reliance and leadership in girls. Young viewers are now exposed to characters who solve problems with intelligence, courage, and cooperation—not just beauty or charm. Though there is still criticism about diversity, the general trend for greater gender equality is clear and welcoming.

Which of the following statements about the passage is NOT true?$r$, $r$["Societal expectations toward gender roles are shifting over time.", "Young female viewers today receive more encouragement to be leaders.", "New images of the Disney heroines have been appreciated by the audience.", "Early Disney princesses were portrayed as self-reliant and daring to speak out."]$r$::jsonb, $r$["Early Disney princesses were portrayed as self-reliant and daring to speak out."]$r$::jsonb, $r$正確答案：(D)Early Disney princesses were portrayed as self-reliant and daring to speak out.。$r$, $r${"paperNumber": 53, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "51-53"}$r$::jsonb, $r$719998306ed43ea3fdfdcfe0f5839ed7b4559734a7df91bc7fd7c0c261d88e94$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$719998306ed43ea3fdfdcfe0f5839ed7b4559734a7df91bc7fd7c0c261d88e94$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 54-57 題】
The Taliban's restriction on girls' education in Afghanistan has drawn international criticism and sparked deep concern for human rights. Since regaining power in 2021, the group has banned most girls above sixth grade from attending school. While the Taliban claim these actions are mainly in line with interpretations of Islamic teachings, critics argue they reflect political motives and old-fashioned views of gender. For many, this situation symbolizes a broader struggle between progressive educational rights and strict interpretations of faith and tradition.

To understand these restrictions, it is necessary to explore the cultural and religious foundations of the Taliban's set of beliefs. The Taliban's interpretation of Islam is influenced by a combination of conservative tribal traditions and Deobandi religious teachings that originated in 19th-century British India. These Islamic teachings emphasize strict gender roles and often discourage women's participation in public life. Under such beliefs, women are expected to remain modest, avoid public spaces, and submit to male authority. Education for girls is even seen by a few extremists as a threat to this male-dominant structure.

However, this interpretation is not representative of Islam as a whole. Many Muslim-majority countries support girls' education, and Islamic history includes numerous examples of educated and influential women. The Prophet Muhammad's wife, Khadijah, was a successful businesswoman, and Aisha, another wife, was a respected scholar. Poems in the Quran encourage both men and women to seek knowledge. The Taliban's policies, therefore, stem more from cultural inflexibility and political control than from religious duties. Their rule combines religion with power in ways that limit freedom and avoid change.

The broader issue extends beyond the Taliban. In some parts of the Muslim world, patriarchal customs have been justified through misinterpretations of the Quran. These traditions often marginalize women, denying them access to education, employment, and legal rights. Fear of female empowerment plays a role, as educated women are more likely to question unfair and oppressive systems. Efforts to change these views require education, community engagement, and religious reinterpretation. Only by separating cultural oppression from religious principles can societies create a path toward equality and justice.

In the passage, the word "interpretation" is closest in meaning to ______.$r$, $r$["a society ruled and controlled by men", "a way to treat people as if they are not important", "the quality of being fixed, stiff and impossible to change", "an explanation or opinion of what something means"]$r$::jsonb, $r$["an explanation or opinion of what something means"]$r$::jsonb, $r$正確答案：(D)an explanation or opinion of what something means。$r$, $r${"paperNumber": 54, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "54-57"}$r$::jsonb, $r$1a0d52120c0102fd7f04c46c1052acf4e749b3e8de82192ea6e5862f3f8a5421$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a0d52120c0102fd7f04c46c1052acf4e749b3e8de82192ea6e5862f3f8a5421$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 54-57 題】
The Taliban's restriction on girls' education in Afghanistan has drawn international criticism and sparked deep concern for human rights. Since regaining power in 2021, the group has banned most girls above sixth grade from attending school. While the Taliban claim these actions are mainly in line with interpretations of Islamic teachings, critics argue they reflect political motives and old-fashioned views of gender. For many, this situation symbolizes a broader struggle between progressive educational rights and strict interpretations of faith and tradition.

To understand these restrictions, it is necessary to explore the cultural and religious foundations of the Taliban's set of beliefs. The Taliban's interpretation of Islam is influenced by a combination of conservative tribal traditions and Deobandi religious teachings that originated in 19th-century British India. These Islamic teachings emphasize strict gender roles and often discourage women's participation in public life. Under such beliefs, women are expected to remain modest, avoid public spaces, and submit to male authority. Education for girls is even seen by a few extremists as a threat to this male-dominant structure.

However, this interpretation is not representative of Islam as a whole. Many Muslim-majority countries support girls' education, and Islamic history includes numerous examples of educated and influential women. The Prophet Muhammad's wife, Khadijah, was a successful businesswoman, and Aisha, another wife, was a respected scholar. Poems in the Quran encourage both men and women to seek knowledge. The Taliban's policies, therefore, stem more from cultural inflexibility and political control than from religious duties. Their rule combines religion with power in ways that limit freedom and avoid change.

The broader issue extends beyond the Taliban. In some parts of the Muslim world, patriarchal customs have been justified through misinterpretations of the Quran. These traditions often marginalize women, denying them access to education, employment, and legal rights. Fear of female empowerment plays a role, as educated women are more likely to question unfair and oppressive systems. Efforts to change these views require education, community engagement, and religious reinterpretation. Only by separating cultural oppression from religious principles can societies create a path toward equality and justice.

According to the passage, what is the primary reason the Taliban give for banning girls' education?$r$, $r$["They want to focus on male education due to economic challenges.", "They believe education for girls may ruin traditional family structures.", "They claim it agrees with their religious interpretations of Islamic teachings.", "They fear Western influence weakens Afghanistan's cultural identity."]$r$::jsonb, $r$["They claim it agrees with their religious interpretations of Islamic teachings."]$r$::jsonb, $r$正確答案：(C)They claim it agrees with their religious interpretations of Islamic teachings.。$r$, $r${"paperNumber": 55, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "54-57"}$r$::jsonb, $r$035eac56a211263a3b27a345829e3c27c03e29de665380643386f1e0e1faf22d$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$035eac56a211263a3b27a345829e3c27c03e29de665380643386f1e0e1faf22d$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 54-57 題】
The Taliban's restriction on girls' education in Afghanistan has drawn international criticism and sparked deep concern for human rights. Since regaining power in 2021, the group has banned most girls above sixth grade from attending school. While the Taliban claim these actions are mainly in line with interpretations of Islamic teachings, critics argue they reflect political motives and old-fashioned views of gender. For many, this situation symbolizes a broader struggle between progressive educational rights and strict interpretations of faith and tradition.

To understand these restrictions, it is necessary to explore the cultural and religious foundations of the Taliban's set of beliefs. The Taliban's interpretation of Islam is influenced by a combination of conservative tribal traditions and Deobandi religious teachings that originated in 19th-century British India. These Islamic teachings emphasize strict gender roles and often discourage women's participation in public life. Under such beliefs, women are expected to remain modest, avoid public spaces, and submit to male authority. Education for girls is even seen by a few extremists as a threat to this male-dominant structure.

However, this interpretation is not representative of Islam as a whole. Many Muslim-majority countries support girls' education, and Islamic history includes numerous examples of educated and influential women. The Prophet Muhammad's wife, Khadijah, was a successful businesswoman, and Aisha, another wife, was a respected scholar. Poems in the Quran encourage both men and women to seek knowledge. The Taliban's policies, therefore, stem more from cultural inflexibility and political control than from religious duties. Their rule combines religion with power in ways that limit freedom and avoid change.

The broader issue extends beyond the Taliban. In some parts of the Muslim world, patriarchal customs have been justified through misinterpretations of the Quran. These traditions often marginalize women, denying them access to education, employment, and legal rights. Fear of female empowerment plays a role, as educated women are more likely to question unfair and oppressive systems. Efforts to change these views require education, community engagement, and religious reinterpretation. Only by separating cultural oppression from religious principles can societies create a path toward equality and justice.

How does the article contrast the Taliban's views with Islamic history?$r$, $r$["It highlights examples of educated women in early Islamic society.", "It shows Islam discourages women from education and public roles.", "It claims all Muslims follow the same restrictive gender norms.", "It suggests Islamic history rejects women's pursuit of knowledge."]$r$::jsonb, $r$["It highlights examples of educated women in early Islamic society."]$r$::jsonb, $r$正確答案：(A)It highlights examples of educated women in early Islamic society.。$r$, $r${"paperNumber": 56, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "54-57"}$r$::jsonb, $r$88575696487141957d3948a8fd69e2bbaae5a47a319b47e1d7d97702bdb01519$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$88575696487141957d3948a8fd69e2bbaae5a47a319b47e1d7d97702bdb01519$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 54-57 題】
The Taliban's restriction on girls' education in Afghanistan has drawn international criticism and sparked deep concern for human rights. Since regaining power in 2021, the group has banned most girls above sixth grade from attending school. While the Taliban claim these actions are mainly in line with interpretations of Islamic teachings, critics argue they reflect political motives and old-fashioned views of gender. For many, this situation symbolizes a broader struggle between progressive educational rights and strict interpretations of faith and tradition.

To understand these restrictions, it is necessary to explore the cultural and religious foundations of the Taliban's set of beliefs. The Taliban's interpretation of Islam is influenced by a combination of conservative tribal traditions and Deobandi religious teachings that originated in 19th-century British India. These Islamic teachings emphasize strict gender roles and often discourage women's participation in public life. Under such beliefs, women are expected to remain modest, avoid public spaces, and submit to male authority. Education for girls is even seen by a few extremists as a threat to this male-dominant structure.

However, this interpretation is not representative of Islam as a whole. Many Muslim-majority countries support girls' education, and Islamic history includes numerous examples of educated and influential women. The Prophet Muhammad's wife, Khadijah, was a successful businesswoman, and Aisha, another wife, was a respected scholar. Poems in the Quran encourage both men and women to seek knowledge. The Taliban's policies, therefore, stem more from cultural inflexibility and political control than from religious duties. Their rule combines religion with power in ways that limit freedom and avoid change.

The broader issue extends beyond the Taliban. In some parts of the Muslim world, patriarchal customs have been justified through misinterpretations of the Quran. These traditions often marginalize women, denying them access to education, employment, and legal rights. Fear of female empowerment plays a role, as educated women are more likely to question unfair and oppressive systems. Efforts to change these views require education, community engagement, and religious reinterpretation. Only by separating cultural oppression from religious principles can societies create a path toward equality and justice.

According to the article, why are some leaders afraid of educated women?$r$, $r$["They worry women will reject motherhood as a life goal.", "They fear women will accept foreign lifestyles and traditions.", "They think women may challenge oppressive systems and demand equality.", "They believe education will make women become religious and obedient."]$r$::jsonb, $r$["They think women may challenge oppressive systems and demand equality."]$r$::jsonb, $r$正確答案：(C)They think women may challenge oppressive systems and demand equality.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "54-57"}$r$::jsonb, $r$dc9fe12a8c79acd37f8bda56f3864bd8977507cffa10fd6735e6b50d6dbea7e4$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dc9fe12a8c79acd37f8bda56f3864bd8977507cffa10fd6735e6b50d6dbea7e4$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-61 題】
In today's digital world, we get information from many sources—TV, websites, and especially social media. Because messages come quickly and in large amounts, we often forget that every piece of media is created by someone with a purpose. It may look like we're just seeing facts, but we are actually viewing messages shaped by the creator's choices. That's why media literacy is so important.

Media literacy means knowing how to question and understand what we read, see, or hear. It teaches us to think about who created the message, what their purpose might be, and what point of view is being shown. When we understand that every message reflects a certain perspective, we can better decide what to believe or share.

This is especially important today, when we often see content meant to push public opinion in a certain direction. To spot this, ask: Does the title use emotional words? Does the message only support one side of the story? Does it leave out important facts or avoid different opinions? If the answer is yes, the goal might not be to inform, but to convince.

We also need to watch out for fake news. Be careful if a post comes from an unknown website, has no clear author, uses low-quality or unrelated photos, or includes many spelling and grammar mistakes. If the news sounds too strange or shocking to be true, it's a good idea to double-check it. Try searching for the same story on a trusted news site or fact-checking page.

Media literacy also helps us become better content creators. Before posting, we should ask: Is this fair? Is it true? Will it help others understand the topic better? By reading between the lines, we become more thoughtful and responsible users of media in a fast-moving world.

What does the bold word "This" in the third paragraph refer to?$r$, $r$["How fast messages spread on social media.", "Why people enjoy sharing their opinions online.", "The way news writers choose exciting titles to get attention.", "Learning to see the purpose behind each message."]$r$::jsonb, $r$["Learning to see the purpose behind each message."]$r$::jsonb, $r$正確答案：(D)Learning to see the purpose behind each message.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "58-61"}$r$::jsonb, $r$36f6886cec584a475aa3b7ade3d62dfe973ff4c85a898f94be6a44c11cd3214a$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$36f6886cec584a475aa3b7ade3d62dfe973ff4c85a898f94be6a44c11cd3214a$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-61 題】
In today's digital world, we get information from many sources—TV, websites, and especially social media. Because messages come quickly and in large amounts, we often forget that every piece of media is created by someone with a purpose. It may look like we're just seeing facts, but we are actually viewing messages shaped by the creator's choices. That's why media literacy is so important.

Media literacy means knowing how to question and understand what we read, see, or hear. It teaches us to think about who created the message, what their purpose might be, and what point of view is being shown. When we understand that every message reflects a certain perspective, we can better decide what to believe or share.

This is especially important today, when we often see content meant to push public opinion in a certain direction. To spot this, ask: Does the title use emotional words? Does the message only support one side of the story? Does it leave out important facts or avoid different opinions? If the answer is yes, the goal might not be to inform, but to convince.

We also need to watch out for fake news. Be careful if a post comes from an unknown website, has no clear author, uses low-quality or unrelated photos, or includes many spelling and grammar mistakes. If the news sounds too strange or shocking to be true, it's a good idea to double-check it. Try searching for the same story on a trusted news site or fact-checking page.

Media literacy also helps us become better content creators. Before posting, we should ask: Is this fair? Is it true? Will it help others understand the topic better? By reading between the lines, we become more thoughtful and responsible users of media in a fast-moving world.

Which of the following news headlines is most likely trying to push public opinion?$r$, $r$["Traffic Accidents Rise: Government Releases New Report", "Lazy Politician Still Ignores Basic Traffic Rules", "City to Add 20 Buses to Ease Rush-Hour Crowd", "Weekend Police Checks to Target Drunk Driving"]$r$::jsonb, $r$["Lazy Politician Still Ignores Basic Traffic Rules"]$r$::jsonb, $r$正確答案：(B)Lazy Politician Still Ignores Basic Traffic Rules。$r$, $r${"paperNumber": 59, "paper": "明倫高中 113 學年度第 2 學期第二次期中考 一年級英文科試題卷", "source": "minglun-113-2", "group": "58-61"}$r$::jsonb, $r$78115aafce5bf2e82dfc856a410f04ca61f9a4b9b2ccf32fc3e0b97aeda1def2$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$78115aafce5bf2e82dfc856a410f04ca61f9a4b9b2ccf32fc3e0b97aeda1def2$r$);

-- Q60 (fill, 2 blanks, 2 pts)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 58-61 題】
In today's digital world, we get information from many sources—TV, websites, and especially social media. Because messages come quickly and in large amounts, we often forget that every piece of media is created by someone with a purpose. It may look like we're just seeing facts, but we are actually viewing messages shaped by the creator's choices. That's why media literacy is so important.

Media literacy means knowing how to question and understand what we read, see, or hear. It teaches us to think about who created the message, what their purpose might be, and what point of view is being shown. When we understand that every message reflects a certain perspective, we can better decide what to believe or share.

This is especially important today, when we often see content meant to push public opinion in a certain direction. To spot this, ask: Does the title use emotional words? Does the message only support one side of the story? Does it leave out important facts or avoid different opinions? If the answer is yes, the goal might not be to inform, but to convince.

We also need to watch out for fake news. Be careful if a post comes from an unknown website, has no clear author, uses low-quality or unrelated photos, or includes many spelling and grammar mistakes. If the news sounds too strange or shocking to be true, it's a good idea to double-check it. Try searching for the same story on a trusted news site or fact-checking page.

Media literacy also helps us become better content creators. Before posting, we should ask: Is this fair? Is it true? Will it help others understand the topic better? By reading between the lines, we become more thoughtful and responsible users of media in a fast-moving world.

As media users, we have a(n) ＿＿＿＿ to check the facts before we believe or share any message. If a post is trying to create strong ＿＿＿＿ rather than share facts, we should stop and think before believing it.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：(1) responsibility / need；(2) emotions / opinions。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["responsibility", "need"]}, {"hint": "", "points": 1, "answers": ["emotions", "opinions"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$8e1a956b32b9c6ee6ec557ea6a4670320b4b4cd7091508e47b84f899fa6f94f8$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8e1a956b32b9c6ee6ec557ea6a4670320b4b4cd7091508e47b84f899fa6f94f8$r$);

-- Q61 (fill, 2 pts — paper 2%, key says 1%, see header)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 2, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 58-61 題】
In today's digital world, we get information from many sources—TV, websites, and especially social media. Because messages come quickly and in large amounts, we often forget that every piece of media is created by someone with a purpose. It may look like we're just seeing facts, but we are actually viewing messages shaped by the creator's choices. That's why media literacy is so important.

Media literacy means knowing how to question and understand what we read, see, or hear. It teaches us to think about who created the message, what their purpose might be, and what point of view is being shown. When we understand that every message reflects a certain perspective, we can better decide what to believe or share.

This is especially important today, when we often see content meant to push public opinion in a certain direction. To spot this, ask: Does the title use emotional words? Does the message only support one side of the story? Does it leave out important facts or avoid different opinions? If the answer is yes, the goal might not be to inform, but to convince.

We also need to watch out for fake news. Be careful if a post comes from an unknown website, has no clear author, uses low-quality or unrelated photos, or includes many spelling and grammar mistakes. If the news sounds too strange or shocking to be true, it's a good idea to double-check it. Try searching for the same story on a trusted news site or fact-checking page.

Media literacy also helps us become better content creators. Before posting, we should ask: Is this fair? Is it true? Will it help others understand the topic better? By reading between the lines, we become more thoughtful and responsible users of media in a fast-moving world.

Which verb phrase (more than one word) in the passage means "to try to understand what people truly mean from what they say or write"? ＿＿＿＿$r$, $r$[]$r$::jsonb, $r$["read between the lines"]$r$::jsonb, $r$正確答案：read between the lines。$r$, $r${"blanks": [{"hint": "", "points": 2, "answers": ["read between the lines"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$bae0c132c3712202884bd5aeb678ca5adb17c98a639a7296816adec9a94b4868$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bae0c132c3712202884bd5aeb678ca5adb17c98a639a7296816adec9a94b4868$r$);

-- Q62 (Spelling 1, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ reason for the project's failure, which was the most important factor that led to its unsuccessful outcome, was a lack of funding.$r$, $r$[]$r$::jsonb, $r$["principal"]$r$::jsonb, $r$正確答案：principal。$r$, $r${"blanks": [{"hint": "p___l", "points": 1, "answers": ["principal"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$20e066e632897f9ff323760604c1f4f7b8d42a27d9588f177c89eca32770478f$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$20e066e632897f9ff323760604c1f4f7b8d42a27d9588f177c89eca32770478f$r$);

-- Q63 (Spelling 2, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The document requires both parties to ＿＿＿＿ their names at the bottom to indicate their agreement.$r$, $r$[]$r$::jsonb, $r$["sign"]$r$::jsonb, $r$正確答案：sign。$r$, $r${"blanks": [{"hint": "s___n", "points": 1, "answers": ["sign"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$4c41d381855768f6ae59d5b663ee78c2e057b98fa7d75917355ec358356dd66c$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4c41d381855768f6ae59d5b663ee78c2e057b98fa7d75917355ec358356dd66c$r$);

-- Q64 (Spelling 3, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$After the surgery, she made a full ＿＿＿＿ and was back to normal in a few weeks since she regained her health and strength completely.$r$, $r$[]$r$::jsonb, $r$["recovery"]$r$::jsonb, $r$正確答案：recovery。$r$, $r${"blanks": [{"hint": "r___y", "points": 1, "answers": ["recovery"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$d8f05e05a1c4ec69c609ea11a2ad8da5d2f562c4da09f5a2b510f68b3d504d68$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d8f05e05a1c4ec69c609ea11a2ad8da5d2f562c4da09f5a2b510f68b3d504d68$r$);

-- Q65 (Spelling 4, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The machine made a ＿＿＿＿ humming sound all night, a steady and uninterrupted noise that lasted from evening until morning.$r$, $r$[]$r$::jsonb, $r$["continuous"]$r$::jsonb, $r$正確答案：continuous。$r$, $r${"blanks": [{"hint": "c___s", "points": 1, "answers": ["continuous"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$b65a2d0b22659439e43c89f048f2c834f17094a2972bdddf82628ddcb2b80df4$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b65a2d0b22659439e43c89f048f2c834f17094a2972bdddf82628ddcb2b80df4$r$);

-- Q66 (Spelling 5, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The salesman tried to ＿＿＿＿ the customers to buy the new car and convince them through appealing arguments.$r$, $r$[]$r$::jsonb, $r$["persuade"]$r$::jsonb, $r$正確答案：persuade。$r$, $r${"blanks": [{"hint": "p___e", "points": 1, "answers": ["persuade"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$77a058fcdd67e3a06afc53bce533addef30d20118ea99718a61afb3e41e72a4c$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$77a058fcdd67e3a06afc53bce533addef30d20118ea99718a61afb3e41e72a4c$r$);

-- Q67 (Spelling 6, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The speaker used clear examples to ＿＿＿＿ his message to the audience. He knows how to communicate his ideas effectively.$r$, $r$[]$r$::jsonb, $r$["convey", "clarify"]$r$::jsonb, $r$正確答案：convey / clarify。$r$, $r${"blanks": [{"hint": "c___y", "points": 1, "answers": ["convey", "clarify"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$1f795aefd4b7a9b11dadc1e8d3aa675c351bcace7dfa78c92765f70db0cc7f6f$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1f795aefd4b7a9b11dadc1e8d3aa675c351bcace7dfa78c92765f70db0cc7f6f$r$);

-- Q68 (Spelling 7, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The weather was ＿＿＿＿, with temperatures reaching over 37 degrees Celsius, indicating conditions that were unusually hot.$r$, $r$[]$r$::jsonb, $r$["extreme"]$r$::jsonb, $r$正確答案：extreme。$r$, $r${"blanks": [{"hint": "e___e", "points": 1, "answers": ["extreme"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$6fc3b966d6c5b8afeadf9d99c191cd58b0b2ab6df58bda19b027b82bfca88738$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6fc3b966d6c5b8afeadf9d99c191cd58b0b2ab6df58bda19b027b82bfca88738$r$);

-- Q69 (Spelling 8, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Many people in the country suffered economic ＿＿＿＿ during the depression, a period of great financial difficulty and poverty.$r$, $r$[]$r$::jsonb, $r$["hardship"]$r$::jsonb, $r$正確答案：hardship。$r$, $r${"blanks": [{"hint": "h___p", "points": 1, "answers": ["hardship"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$5dd12005217da9b683fe68335722f3134d38c27bedd55424e6110c7281b2bd79$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5dd12005217da9b683fe68335722f3134d38c27bedd55424e6110c7281b2bd79$r$);

-- Q70 (Spelling 9, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Her positive ＿＿＿＿ helped her succeed despite many challenges, as her optimistic outlook aided her in overcoming obstacles.$r$, $r$[]$r$::jsonb, $r$["attitude"]$r$::jsonb, $r$正確答案：attitude。$r$, $r${"blanks": [{"hint": "a___e", "points": 1, "answers": ["attitude"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$d4ef69c9a864c1729df5d970d3a7e6a5f26eb510e15342cc28e934d59f89e529$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d4ef69c9a864c1729df5d970d3a7e6a5f26eb510e15342cc28e934d59f89e529$r$);

-- Q71 (Spelling 10, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$At the age of 45, she finally ＿＿＿＿ her ambition to run a marathon. She had long been looking forward to making this mission come true$r$, $r$[]$r$::jsonb, $r$["fulfilled"]$r$::jsonb, $r$正確答案：fulfilled。$r$, $r${"blanks": [{"hint": "f___led", "points": 1, "answers": ["fulfilled"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$e877ca4a62568dc3b81ed49942624db922d5a1f14612166a306fccb1a76d7764$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e877ca4a62568dc3b81ed49942624db922d5a1f14612166a306fccb1a76d7764$r$);

-- Q72 (Spelling 11, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$His heartfelt ＿＿＿＿ not only showed his regret but also reflected his sincerity and respect for the friendship he almost lost.$r$, $r$[]$r$::jsonb, $r$["apology"]$r$::jsonb, $r$正確答案：apology。$r$, $r${"blanks": [{"hint": "a___y", "points": 1, "answers": ["apology"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$6fd2e063646852e750d649f6de1a68dc4e6a008e09c351bf4aeb4c1772c817f5$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6fd2e063646852e750d649f6de1a68dc4e6a008e09c351bf4aeb4c1772c817f5$r$);

-- Q73 (Spelling 12, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The professor found that most students ＿＿＿＿ sat at the back of the classroom to avoid being called on.$r$, $r$[]$r$::jsonb, $r$["purposely", "purposefully", "passively"]$r$::jsonb, $r$正確答案：purposely / purposefully / passively。$r$, $r${"blanks": [{"hint": "p___y", "points": 1, "answers": ["purposely", "purposefully", "passively"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$229a3b1b970f0092f7f0368c06a4c8eaf5e0e08f9d4b61bc0e2b60bb8ff704f2$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$229a3b1b970f0092f7f0368c06a4c8eaf5e0e08f9d4b61bc0e2b60bb8ff704f2$r$);

-- Q74 (Spelling 13, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Due to positive results from successful experiments over years, the scientist has ＿＿＿＿ confidence in his ability to provide a solution to a problem once thought unsolvable.$r$, $r$[]$r$::jsonb, $r$["absolute"]$r$::jsonb, $r$正確答案：absolute。$r$, $r${"blanks": [{"hint": "a___e", "points": 1, "answers": ["absolute"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$ddb63c7881ea87b664470423f0f23821924374235759c5596c93488361463806$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ddb63c7881ea87b664470423f0f23821924374235759c5596c93488361463806$r$);

-- Q75 (Spelling 14, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$With Mother's Day coming, she bought a delicate purse made of ＿＿＿＿ leather as a gift for her mom.$r$, $r$[]$r$::jsonb, $r$["genuine"]$r$::jsonb, $r$正確答案：genuine。$r$, $r${"blanks": [{"hint": "g___e", "points": 1, "answers": ["genuine"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$94ebfb914260038ae6b06b013efc4e8295b071e08871bbbba7db1f823271c8fd$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$94ebfb914260038ae6b06b013efc4e8295b071e08871bbbba7db1f823271c8fd$r$);

-- Q76 (Spelling 15, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Sometimes, the best way to heal a misunderstanding is to ＿＿＿＿ the person with honesty and an open heart.$r$, $r$[]$r$::jsonb, $r$["approach"]$r$::jsonb, $r$正確答案：approach。$r$, $r${"blanks": [{"hint": "a___h", "points": 1, "answers": ["approach"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$2555cc024dfe7984b1b0a2e88343f5fe2073b8a3a511881ba6702f90fc0fe816$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2555cc024dfe7984b1b0a2e88343f5fe2073b8a3a511881ba6702f90fc0fe816$r$);

-- Q77 (Spelling 16, fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Despite the pressures of society, she ＿＿＿＿ herself against public criticism, arguing that following her passion was more important than meeting traditional expectations.$r$, $r$[]$r$::jsonb, $r$["defended"]$r$::jsonb, $r$正確答案：defended。$r$, $r${"blanks": [{"hint": "d___ded", "points": 1, "answers": ["defended"]}], "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$7efc8a08e218e575e45c5b19945801b72d5f1e8c7bacaad76ab497d61f456001$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7efc8a08e218e575e45c5b19945801b72d5f1e8c7bacaad76ab497d61f456001$r$);

-- Q78 (Translation 1)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$在世界快速變化下，我們能做的就是鼓勵成人和兒童都一樣要培養終身學習的習慣。(With + O + Ving/p.p./adj./prep)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$With the world changing rapidly, all we can do is to encourage adult and children alike to form the habit of lifelong learning.$r$, $r${"referenceAnswer": "With the world changing rapidly, all we can do is to encourage adult and children alike to form the habit of lifelong learning.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$9bc3facf9d46f4c82826c6587bb24c6910679236f35349ffce6904ee6f695abe$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9bc3facf9d46f4c82826c6587bb24c6910679236f35349ffce6904ee6f695abe$r$);

-- Q79 (Translation 2)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-2 第二次期中考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第二冊 U4-U6；4U 4月號雜誌選文六篇＋單字書 Ch12-Ch13$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$COVID-19，最先在武漢(Wuhan)被發現，是史上首個迫使人們在公共場合佩戴口罩的疾病。(劃線部分用分詞片語 N(.) Ving/p.p.)$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$COVID-19, first found in Wuhan, is the first disease to force people to wear masks in public.$r$, $r${"referenceAnswer": "COVID-19, first found in Wuhan, is the first disease to force people to wear masks in public.", "maxPoints": 4, "paperNumber": "113-2", "paper": "高一 下學期 第二次段考"}$r$::jsonb, $r$e8fd99347eb90aa0d94be7ce20a90ebdb6421e690da8b8fbb311c1baf1232789$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e8fd99347eb90aa0d94be7ce20a90ebdb6421e690da8b8fbb311c1baf1232789$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1b261c066673a14d7e5504c1519d2d19a7816190a20dd197cb1e4fa010b13fff$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a0ab1e3b533de67919dc70d9ed2472c9275eb3a6fda52ec21961b687487b569f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf5df58acd57460aee8dc0fd11687716111649712ccad5bd146391cb19bc9197$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f0ea8c99f1f685bfd1f0d7a72ce13213e537db5fd8b13ade0a7e28f74cea844e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$58d20ab74378213a0a5121dc138319890e678f13829eb06d15b4ff0cb6ccaf21$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a246ff5466c4caa7a01cd400d602ac087bbfc1cdcd94304b23a87f2055f153e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f5081039a509da41e61c32c4d5e2a231029ef4d4dbd5200e3315d820d67df58$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2715279d970b160dcd1c44b3b787c66a65fc9d450e3c192290cc8525d29efeb4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0bd9dcb6c8573cda10381a68402f64367ac7f0f65f1a3036d7a0f63040462871$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e9667b0db84dfae8a3aedfb4ab3556f48f956851a94f31528bd12d4056e58772$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a74dc57ab47e5d0e6b51a538b89746e85eb4394dd8fb896cf40969a5c9e9c19$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cdb258651db9d869ba37291c9854430fa4b626875b2e51d22f45544970ea1e2c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$189b23ba798df5891202a6e12bda9b9bb22e0eb941c46046b079885a1146a913$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3986403e24bbb63b383a0ae54454d74f9d757547537b53c1ffd125fa592d61f3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$19b2eeb99c952862528b6fe538357118e4a08581b5514b89bc48d7ce44ba00a5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d381ab85a23d2c68be8ce38db86a1c37dcd7ac07d161e878160676c3305f046a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c36f192a2c2982721319ddf60dc5e3b51955478ed51dd2d6d39eaeaa45ab7908$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5ed5f1cb40ac176d1dc78aed7078c4f11435cdf49a32897f1199c151c1cc5169$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ea4fbf7b30c688dcb5397a7962b1c171126d8f2e55c8537acc451813c34b97c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$80938985629a4e131aa1725adf170434ec6c0f2158cca75d775e514fda114366$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$23921cf2e8591300b22c7c7f1259a9b6b4272bdcad00c73a449ad1cbb91dbb56$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a19616794f6845f1f736a00d0d9045dcf0bc0654b62370d9e9a8350779d6f658$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3ef49b0674634b44ffff95954051d3bd0c3ace28669e98a10c4bc656e860c8f2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1fa45827f333267f7ff38386a6b7339ba893aae39f7836fd86c5fc818b46ab06$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7f16fba56e6e91754ee5b8da25f2e980632b81a9ab2560b8e3ea370d48c74cab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$10dac238659b0c0c7bdd4076aaf265fe082f480d578a51c584c588ebeb9c5782$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e101ff49bd8255ce0c4b754041f3a205c9f2a86b76203c99e1a840327c4d203b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e95907bad1d2e7d75c3c77df7e04be5e2e9ccc7baaadd6eeeba542f8dd8a96d6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$86f210428917666669e2c3d424c2cdb0f670c82860875d81564a867b32db568a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cd94c74c83ca5da0560c091130bbb975ac12274b7688274144ca78e46a9407d0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$efe3b3f335c05564eb5fbbef0105916993867acad656aced01e73d61eb56b165$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f46b95904078c5e8c0d7beaf7453934f31be93e1570eedd3dbfcae1f1da0daf9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7f429cbad465ae05418e6a28be745dd13bbc2c8c395f0c2e1dfca89982214446$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb5e7e9ad7c44c6efdeea0f2d4009eed374e1f0a7c9c13dcfb724e231e193225$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2b568d51e28dff66fe31700afcbd54451403b487edc8f4ee4694d316c90fb2e7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f1f670e69a6be69e1660483fac9651c51bab3a5dddc5e534488b3cef944a0aa7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d6b6996738cc7fb7e4114b04e3c91b6b4d0329e064244757fe022fed338b3dc5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8c60bb86df4834de8a6b552d3fa094f5829afd2cbf7f4248801e6153e936c5fc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$87e6371466e1eede4d4c45a4ddb86da68860aaa266a1239bd9db40bc756b3aed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5b96e3b624aca87d4500505b5883b7536d1e8e909701f46178d41d502fc9242f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a02ff5c83d4186da73fc9349fd8897974a747b0576d685d8a7487fe80f682d01$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f663a992be8eea2a79b4ea77be14e8b63e63bbbc07f737a3ad72edc1ee211e8b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$076cdefff3f17229a485c8350e2271d6e8ec76bb5bfadc45e6ade9bdc0e3a213$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$83e420683da8eff984cdacf8341b201313270cdb015099c41682fa2925bf5ab4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7ccff0d159d6f2314ca628c0973d37af6d2df2d678f57392635baf79c95edc69$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f8cbfa03882b7a0d504b36f4bafcbf19666a348d6e3c18bd9c0314770faa4b61$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$54b82096496cce45c12970ef4ec4ff5aa6d359ee46a29b2375bc4a5006719bf0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42e212f5f7f262c09e4b4faa53b557cc82efe91f4fc7a8375b2e0cb207918e0d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$25017e65d58adf86c7717cd690fc03775e3181a23f52c59682d9cc93ce92d729$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$94036e57a63ca4877f2218ee704816dfc2ab7bf4ed59a3dbc0a623d1d6c99114$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e6918baae5bb672fb58ab07d3e52a7bcfff3d26f15fd7b7e0e5a06e4a30d9701$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d2965ee7417d49e96364d68e7e88b87e986da96c1330aac164b93a71a9146ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$719998306ed43ea3fdfdcfe0f5839ed7b4559734a7df91bc7fd7c0c261d88e94$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a0d52120c0102fd7f04c46c1052acf4e749b3e8de82192ea6e5862f3f8a5421$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$035eac56a211263a3b27a345829e3c27c03e29de665380643386f1e0e1faf22d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$88575696487141957d3948a8fd69e2bbaae5a47a319b47e1d7d97702bdb01519$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dc9fe12a8c79acd37f8bda56f3864bd8977507cffa10fd6735e6b50d6dbea7e4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$36f6886cec584a475aa3b7ade3d62dfe973ff4c85a898f94be6a44c11cd3214a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$78115aafce5bf2e82dfc856a410f04ca61f9a4b9b2ccf32fc3e0b97aeda1def2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8e1a956b32b9c6ee6ec557ea6a4670320b4b4cd7091508e47b84f899fa6f94f8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bae0c132c3712202884bd5aeb678ca5adb17c98a639a7296816adec9a94b4868$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$20e066e632897f9ff323760604c1f4f7b8d42a27d9588f177c89eca32770478f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4c41d381855768f6ae59d5b663ee78c2e057b98fa7d75917355ec358356dd66c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d8f05e05a1c4ec69c609ea11a2ad8da5d2f562c4da09f5a2b510f68b3d504d68$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b65a2d0b22659439e43c89f048f2c834f17094a2972bdddf82628ddcb2b80df4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$77a058fcdd67e3a06afc53bce533addef30d20118ea99718a61afb3e41e72a4c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1f795aefd4b7a9b11dadc1e8d3aa675c351bcace7dfa78c92765f70db0cc7f6f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6fc3b966d6c5b8afeadf9d99c191cd58b0b2ab6df58bda19b027b82bfca88738$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5dd12005217da9b683fe68335722f3134d38c27bedd55424e6110c7281b2bd79$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d4ef69c9a864c1729df5d970d3a7e6a5f26eb510e15342cc28e934d59f89e529$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e877ca4a62568dc3b81ed49942624db922d5a1f14612166a306fccb1a76d7764$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6fd2e063646852e750d649f6de1a68dc4e6a008e09c351bf4aeb4c1772c817f5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$229a3b1b970f0092f7f0368c06a4c8eaf5e0e08f9d4b61bc0e2b60bb8ff704f2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ddb63c7881ea87b664470423f0f23821924374235759c5596c93488361463806$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$94ebfb914260038ae6b06b013efc4e8295b071e08871bbbba7db1f823271c8fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2555cc024dfe7984b1b0a2e88343f5fe2073b8a3a511881ba6702f90fc0fe816$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7efc8a08e218e575e45c5b19945801b72d5f1e8c7bacaad76ab497d61f456001$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9bc3facf9d46f4c82826c6587bb24c6910679236f35349ffce6904ee6f695abe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$652228c8-d1a3-4fe9-a32e-2dd13ae4151b$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:88ba10be-ecc0-401a-9657-aae8122b5a4a", "source": "minglun-113-2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e8fd99347eb90aa0d94be7ce20a90ebdb6421e690da8b8fbb311c1baf1232789$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 1, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1b261c066673a14d7e5504c1519d2d19a7816190a20dd197cb1e4fa010b13fff$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 2, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a0ab1e3b533de67919dc70d9ed2472c9275eb3a6fda52ec21961b687487b569f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 3, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf5df58acd57460aee8dc0fd11687716111649712ccad5bd146391cb19bc9197$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 4, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f0ea8c99f1f685bfd1f0d7a72ce13213e537db5fd8b13ade0a7e28f74cea844e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 5, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$58d20ab74378213a0a5121dc138319890e678f13829eb06d15b4ff0cb6ccaf21$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 6, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a246ff5466c4caa7a01cd400d602ac087bbfc1cdcd94304b23a87f2055f153e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 7, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f5081039a509da41e61c32c4d5e2a231029ef4d4dbd5200e3315d820d67df58$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 8, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2715279d970b160dcd1c44b3b787c66a65fc9d450e3c192290cc8525d29efeb4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 9, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0bd9dcb6c8573cda10381a68402f64367ac7f0f65f1a3036d7a0f63040462871$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 10, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e9667b0db84dfae8a3aedfb4ab3556f48f956851a94f31528bd12d4056e58772$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 11, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a74dc57ab47e5d0e6b51a538b89746e85eb4394dd8fb896cf40969a5c9e9c19$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 12, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cdb258651db9d869ba37291c9854430fa4b626875b2e51d22f45544970ea1e2c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 13, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$189b23ba798df5891202a6e12bda9b9bb22e0eb941c46046b079885a1146a913$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 14, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3986403e24bbb63b383a0ae54454d74f9d757547537b53c1ffd125fa592d61f3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 15, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$19b2eeb99c952862528b6fe538357118e4a08581b5514b89bc48d7ce44ba00a5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 16, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d381ab85a23d2c68be8ce38db86a1c37dcd7ac07d161e878160676c3305f046a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 17, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c36f192a2c2982721319ddf60dc5e3b51955478ed51dd2d6d39eaeaa45ab7908$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 18, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5ed5f1cb40ac176d1dc78aed7078c4f11435cdf49a32897f1199c151c1cc5169$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 19, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ea4fbf7b30c688dcb5397a7962b1c171126d8f2e55c8537acc451813c34b97c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 20, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$80938985629a4e131aa1725adf170434ec6c0f2158cca75d775e514fda114366$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 21, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$23921cf2e8591300b22c7c7f1259a9b6b4272bdcad00c73a449ad1cbb91dbb56$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 22, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a19616794f6845f1f736a00d0d9045dcf0bc0654b62370d9e9a8350779d6f658$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 23, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3ef49b0674634b44ffff95954051d3bd0c3ace28669e98a10c4bc656e860c8f2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 24, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1fa45827f333267f7ff38386a6b7339ba893aae39f7836fd86c5fc818b46ab06$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 25, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7f16fba56e6e91754ee5b8da25f2e980632b81a9ab2560b8e3ea370d48c74cab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 26, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$10dac238659b0c0c7bdd4076aaf265fe082f480d578a51c584c588ebeb9c5782$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 27, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e101ff49bd8255ce0c4b754041f3a205c9f2a86b76203c99e1a840327c4d203b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 28, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e95907bad1d2e7d75c3c77df7e04be5e2e9ccc7baaadd6eeeba542f8dd8a96d6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 29, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$86f210428917666669e2c3d424c2cdb0f670c82860875d81564a867b32db568a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 30, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cd94c74c83ca5da0560c091130bbb975ac12274b7688274144ca78e46a9407d0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 31, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$efe3b3f335c05564eb5fbbef0105916993867acad656aced01e73d61eb56b165$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 32, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f46b95904078c5e8c0d7beaf7453934f31be93e1570eedd3dbfcae1f1da0daf9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 33, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7f429cbad465ae05418e6a28be745dd13bbc2c8c395f0c2e1dfca89982214446$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 34, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb5e7e9ad7c44c6efdeea0f2d4009eed374e1f0a7c9c13dcfb724e231e193225$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 35, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2b568d51e28dff66fe31700afcbd54451403b487edc8f4ee4694d316c90fb2e7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 36, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f1f670e69a6be69e1660483fac9651c51bab3a5dddc5e534488b3cef944a0aa7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 37, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d6b6996738cc7fb7e4114b04e3c91b6b4d0329e064244757fe022fed338b3dc5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 38, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8c60bb86df4834de8a6b552d3fa094f5829afd2cbf7f4248801e6153e936c5fc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 39, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$87e6371466e1eede4d4c45a4ddb86da68860aaa266a1239bd9db40bc756b3aed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 40, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5b96e3b624aca87d4500505b5883b7536d1e8e909701f46178d41d502fc9242f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 41, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a02ff5c83d4186da73fc9349fd8897974a747b0576d685d8a7487fe80f682d01$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 42, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f663a992be8eea2a79b4ea77be14e8b63e63bbbc07f737a3ad72edc1ee211e8b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 43, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$076cdefff3f17229a485c8350e2271d6e8ec76bb5bfadc45e6ade9bdc0e3a213$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 44, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$83e420683da8eff984cdacf8341b201313270cdb015099c41682fa2925bf5ab4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 45, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7ccff0d159d6f2314ca628c0973d37af6d2df2d678f57392635baf79c95edc69$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 46, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f8cbfa03882b7a0d504b36f4bafcbf19666a348d6e3c18bd9c0314770faa4b61$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 47, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$54b82096496cce45c12970ef4ec4ff5aa6d359ee46a29b2375bc4a5006719bf0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 48, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42e212f5f7f262c09e4b4faa53b557cc82efe91f4fc7a8375b2e0cb207918e0d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 49, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$25017e65d58adf86c7717cd690fc03775e3181a23f52c59682d9cc93ce92d729$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 50, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$94036e57a63ca4877f2218ee704816dfc2ab7bf4ed59a3dbc0a623d1d6c99114$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 51, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e6918baae5bb672fb58ab07d3e52a7bcfff3d26f15fd7b7e0e5a06e4a30d9701$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 52, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d2965ee7417d49e96364d68e7e88b87e986da96c1330aac164b93a71a9146ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 53, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$719998306ed43ea3fdfdcfe0f5839ed7b4559734a7df91bc7fd7c0c261d88e94$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 54, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a0d52120c0102fd7f04c46c1052acf4e749b3e8de82192ea6e5862f3f8a5421$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 55, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$035eac56a211263a3b27a345829e3c27c03e29de665380643386f1e0e1faf22d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 56, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$88575696487141957d3948a8fd69e2bbaae5a47a319b47e1d7d97702bdb01519$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 57, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dc9fe12a8c79acd37f8bda56f3864bd8977507cffa10fd6735e6b50d6dbea7e4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 58, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$36f6886cec584a475aa3b7ade3d62dfe973ff4c85a898f94be6a44c11cd3214a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 59, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$78115aafce5bf2e82dfc856a410f04ca61f9a4b9b2ccf32fc3e0b97aeda1def2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 60, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8e1a956b32b9c6ee6ec557ea6a4670320b4b4cd7091508e47b84f899fa6f94f8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 61, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bae0c132c3712202884bd5aeb678ca5adb17c98a639a7296816adec9a94b4868$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 62, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$20e066e632897f9ff323760604c1f4f7b8d42a27d9588f177c89eca32770478f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 63, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4c41d381855768f6ae59d5b663ee78c2e057b98fa7d75917355ec358356dd66c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 64, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d8f05e05a1c4ec69c609ea11a2ad8da5d2f562c4da09f5a2b510f68b3d504d68$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 65, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b65a2d0b22659439e43c89f048f2c834f17094a2972bdddf82628ddcb2b80df4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 66, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$77a058fcdd67e3a06afc53bce533addef30d20118ea99718a61afb3e41e72a4c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 67, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1f795aefd4b7a9b11dadc1e8d3aa675c351bcace7dfa78c92765f70db0cc7f6f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 68, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6fc3b966d6c5b8afeadf9d99c191cd58b0b2ab6df58bda19b027b82bfca88738$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 69, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5dd12005217da9b683fe68335722f3134d38c27bedd55424e6110c7281b2bd79$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 70, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d4ef69c9a864c1729df5d970d3a7e6a5f26eb510e15342cc28e934d59f89e529$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 71, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e877ca4a62568dc3b81ed49942624db922d5a1f14612166a306fccb1a76d7764$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 72, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6fd2e063646852e750d649f6de1a68dc4e6a008e09c351bf4aeb4c1772c817f5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 73, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$229a3b1b970f0092f7f0368c06a4c8eaf5e0e08f9d4b61bc0e2b60bb8ff704f2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 74, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ddb63c7881ea87b664470423f0f23821924374235759c5596c93488361463806$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 75, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$94ebfb914260038ae6b06b013efc4e8295b071e08871bbbba7db1f823271c8fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 76, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2555cc024dfe7984b1b0a2e88343f5fe2073b8a3a511881ba6702f90fc0fe816$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 77, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7efc8a08e218e575e45c5b19945801b72d5f1e8c7bacaad76ab497d61f456001$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 78, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9bc3facf9d46f4c82826c6587bb24c6910679236f35349ffce6904ee6f695abe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-2 第二次期中考 英文$r$, $r${"paperNumber": 79, "source": "minglun-113-2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e8fd99347eb90aa0d94be7ce20a90ebdb6421e690da8b8fbb311c1baf1232789$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
