-- 明倫高中 113-1 期末考 英文（一年級）：79 題（單選 59、多選 1、填空 17、
-- 翻譯 2），段考衝刺題庫。
-- Source: Wei's own paper (明倫高中 113 學年度第 1 學期期末考 一年級英文科
-- 試題卷，適用班級 全高一，考試範圍 龍騰版第一冊 U7-U9、4U 十二月號雜誌選文五篇
-- ＋單字書 Ch.7, 9，共 6 頁）。題目、選項與題組文章逐字轉錄自試卷原文，未改寫、
-- 未改述、未生成任何題目；答案取自試卷第 7 頁答案表（已逐題核對：59 題答案字母
-- 皆對應其選項，無不符）。解析僅為最簡事實：正確選項的字母與其選項原文，不做
-- 推論、不寫分析。
--
-- TITLE: hub name is "English Final" (Wei's rule: one meaningful English name,
-- no school / year / scope in the title). School/year/scope live only in this
-- header comment and in question metadata (provenance), never in the title.
--
-- SEMESTER: this paper is 第1學期 (上學期, first semester) per its header,
-- stored as "semester": 1 in the hub's formal_scope JSON (jsonb, no
-- migration needed; /exam-hubs/available already returns formalScope).
-- 1 = 上學期, 2 = 下學期. Do NOT use question_banks.semester (that would
-- need an endpoint change). This is the grade → semester → entries split:
-- semester lives in formalScope, alongside grade.
--
-- SCORE: raw count only. 1 point per auto-scored question (single 59 +
-- multiple 1 + fill 17 = 77), target 77. Translation is points 0 in the
-- auto-scored total; each translation is AI-judged out of maxPoints 4
-- (see the 翻譯批改 section). The timed-attempt endpoint scores `points`
-- per correct answer (total 77 auto-scored).
-- POINTS DEVIATION (parent's decision, overrides the format doc's Q61
-- example of 2 + 2 = 4): Q61 is points 1 with blanks 0.5 + 0.5, so the
-- per-blank points sum to the question points — a 2 + 2 split would let a
-- student earn 4 points on a 1-point question. Spelling is points 1 each
-- (blank points 1); Q60 multiple is points 1 (all-or-nothing).
-- The paper's own percentages (76% choice + 24% non-choice) do not map to
-- uniform integer points per question, so no percentage conversion is attempted.
-- Nothing converts to any other scale, no band / TOEIC / 學測 conversion,
-- no fake content.
--
-- Q53 IMAGE: the paper's Ebbinghaus graph (portrait + Memory Retention vs Days
-- chart, lines A-D) is NOT in the repo. Q53 metadata.images points at
-- /english-final-q53-graph.png (Wei uploads the file to public/; the <img>
-- hides silently until it exists). Q53's options are the graph's line labels
-- ("A"/"B"/"C"/"D") because the paper prints no text options for it.
-- Q49-52 (Discourse Structure) have FIVE options (A-E) on the paper; the
-- options array holds all five, answer is the keyed one.
--
-- CLOZE / GROUPED STEMS: the paper prints no separate question sentence for
-- cloze / passage-completion / discourse blanks — the blank sits in the
-- passage. Each such question's stem is the verbatim sentence containing its
-- blank (for discourse, the two verbatim sentences around the blank), so the
-- stem is distinct per question (fingerprints must be unique) and no wording
-- is invented. The full group passage is prefixed as 【第 X-Y 題】 like 0163.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper index 0-78. now() is constant inside one transaction, so
-- without the offset all 79 rows would tie and ORDER BY created_at (the
-- /exam-hubs/:id/questions endpoint) could return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role='owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163.
--
-- COUNT RECONCILIATION (verified against the scanned paper, pages 1-6 + key p7):
--   Q1-10 Vocabulary: 10; Q11-32 Cloze: 22 (11-18 Recycled Orchestra 8,
--   19-25 convenience stores 7, 26-32 graffiti 7); Q33-48 Passage Completion:
--   16 (33-36 Finland bird flu 4, 37-40 pet rocks 4, 41-44 streaming 4,
--   45-48 Oedipus 4); Q49-52 Discourse Structure: 4; Q53-57 Reading
--   Comprehension: 5 (53-54 Ebbinghaus 2, 55-57 graffiti 3); Q58-59 Mixed: 2.
-- TOTAL in this SQL: 79 questions (59 single + 1 multiple + 17 fill + 2
-- translation), 1 hub, 1 bank. Non-single-choice: Q60 multi-select (key
-- C+E); Q61 fill-in, 2 blanks (key (1) detailed/specific/accurate, (2)
-- correct; no letter hints on the paper — blanks' hint is ""); Vocabulary
-- Spelling 1-16 (fill-in words, paper letter hints kept in blanks[].hint);
-- Translation 1-2 (reference answers from the key page, first-listed
-- variant as one clean sentence — see TRANSLATION VARIANTS below).
--
-- ANSWER-KEY COVERAGE: all 59 letters read from the paper's page-7 answer
-- table; none guessed. Cross-check (this generator, fail-loud): every answer
-- letter exists in that question's options. Semantic spot-checks pass: e.g.
-- Q12 A (similar), Q37 C (found) / Q38 D (faded), Q53 C (line C, verified
-- against the cropped graph). LOW-CONFIDENCE ANSWERS: none.
-- NOTHING STILL HELD for 0164: every non-single-choice item from
-- transcribed-other.json is now in this SQL (Q60, Q61, Spelling 1-16,
-- Translation 1-2). The former EXCLUDED list is closed.
-- TRANSLATION VARIANTS (key gives alternatives; first-listed variant used
-- as one clean sentence, no slashes/parentheses; alternates recorded in
-- transcription.md): T1 uses (a) "the more likely they are" + "extra"
-- (alternates: (b) "the more likely it is for them", "additional"); T2
-- uses "the" + "habit" + "what to do" (alternates: "her", "habits",
-- "what she should do").

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$English Final 專屬題庫$r$, $r$明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$1$r$, $r$senior$r$, $r$exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48$r$, $r$exam$r$, $r${"examHubId": "2b30d9f4-3960-4f62-ad9f-cb1381aacd48"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48$r$);

-- Exam hub (published, any school, grade 1, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$2b30d9f4-3960-4f62-ad9f-cb1381aacd48$r$::uuid, $r$English Final$r$, $r$senior$r$, $r$$r$, 1, $r$期末考$r$, 77, NULL, NULL, $r$published$r$, $r$English Final：79 題（單選 59、多選 1、填空 17、翻譯 2），自動計分滿分 77 分，翻譯每題另計 4 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 1, "subject": "英文", "examNumber": "期末考", "chapters": ["龍騰版第一冊 U7-U9", "4U 十二月號雜誌選文五篇", "單字書 Ch.7, 9"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "multiple", "fill", "translation"], "difficulty": "normal", "semester": 1, "timeLimitSeconds": 4740}$r$::jsonb, $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$2b30d9f4-3960-4f62-ad9f-cb1381aacd48$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It's advisable to take notes in the ___ of your textbooks because it helps you to keep notes organized and pages tidy.$r$, $r$["margins", "slogans", "posters", "comments"]$r$::jsonb, $r$["margins"]$r$::jsonb, $r$正確答案：(A)margins。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$8fdbe17d50052ccdee1853e2440307729511883c8cdd6cd2616a17b9346da789$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8fdbe17d50052ccdee1853e2440307729511883c8cdd6cd2616a17b9346da789$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$To ease the ___ burden on his parents, Rex took a part-time job to put himself through college.$r$, $r$["economical", "financial", "psychological", "political"]$r$::jsonb, $r$["financial"]$r$::jsonb, $r$正確答案：(B)financial。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$b27dfa36576a3518e796c8866b95ff842044b32fd675a9b8bd6008b73f3a201c$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b27dfa36576a3518e796c8866b95ff842044b32fd675a9b8bd6008b73f3a201c$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In a(n) ___, power is held in the hands of elected representatives who are freely voted by the people.$r$, $r$["exhibition", "humanity", "civilization", "democracy"]$r$::jsonb, $r$["democracy"]$r$::jsonb, $r$正確答案：(D)democracy。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$14eeed90571f255d631d8a7fa74ecc72974845c6b63d45d51f763ab3aea84040$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$14eeed90571f255d631d8a7fa74ecc72974845c6b63d45d51f763ab3aea84040$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Scott was not satisfied with his sketch on the paper, so he screwed it into a ball and ___ it directly into the trash can.$r$, $r$["flushed", "winked", "tossed", "peeped"]$r$::jsonb, $r$["tossed"]$r$::jsonb, $r$正確答案：(C)tossed。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$6bba08c20c4e256c052e6ce071b7cb65d26dfaf6a0f9cf53c2d3148744d577f8$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6bba08c20c4e256c052e6ce071b7cb65d26dfaf6a0f9cf53c2d3148744d577f8$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$"Be tolerant with others and strict with yourself" is my ___ of life, the attitude I hold toward life. What about yours?$r$, $r$["reform", "discipline", "glimpse", "philosophy"]$r$::jsonb, $r$["philosophy"]$r$::jsonb, $r$正確答案：(D)philosophy。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$983dbdd780fa8a500c80ee7a6950fd66230a2f047ac3eec0237e93623239551b$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$983dbdd780fa8a500c80ee7a6950fd66230a2f047ac3eec0237e93623239551b$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Office workers nowadays are more health-conscious and tend to choose ___ food for lunch, such as a lunch box featuring whole food rather than processed one.$r$, $r$["revolutionary", "discounted", "organized", "nutritious"]$r$::jsonb, $r$["nutritious"]$r$::jsonb, $r$正確答案：(D)nutritious。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$4ae84a3a356c4898873204c5d65082435649cd7fa34af3c0c2c21dc14816878e$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ae84a3a356c4898873204c5d65082435649cd7fa34af3c0c2c21dc14816878e$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Adele has interest in both ___ and engineering regarding her college major. So, she's still considering whether liberal arts track or science track suits her best.$r$, $r$["diploma", "economics", "revolution", "property"]$r$::jsonb, $r$["economics"]$r$::jsonb, $r$正確答案：(B)economics。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$b4725ff05c36da7abe15eba451cbd79e406d1b5b1f70b40f2273ad2b5c75679f$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b4725ff05c36da7abe15eba451cbd79e406d1b5b1f70b40f2273ad2b5c75679f$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$To make the history of the 228 Incident in the neighboring Shi-ling district known, we launched a ___ at school with exhibitions presented and dramas performed.$r$, $r$["contribution", "capitalism", "campaign", "conference"]$r$::jsonb, $r$["campaign"]$r$::jsonb, $r$正確答案：(C)campaign。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$4b917d6125016122d5f2af410cbeed6dd73773a1a1e15964edeb84e8ec762939$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4b917d6125016122d5f2af410cbeed6dd73773a1a1e15964edeb84e8ec762939$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Students are mainly streamed or divided to go after their ___ achievements or sports and arts talents when they are in senior high.$r$, $r$["physical", "literary", "religious", "academic"]$r$::jsonb, $r$["academic"]$r$::jsonb, $r$正確答案：(D)academic。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$95ff3fe87a073b62f5c4b9e2227369c1594a98d2c556888a46337a61a2deac0f$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$95ff3fe87a073b62f5c4b9e2227369c1594a98d2c556888a46337a61a2deac0f$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$To help victims of scams get back their money, the expert of cryptocurrency has ___ her time and health to track down criminals. She is thus highly respected.$r$, $r$["sacrificed", "circulated", "negotiated", "bandaged"]$r$::jsonb, $r$["sacrificed"]$r$::jsonb, $r$正確答案：(A)sacrificed。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1"}$r$::jsonb, $r$cd5c04d38e1bd335d36edc2b3e394f5de917291355ed3615451ed69833dfd926$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cd5c04d38e1bd335d36edc2b3e394f5de917291355ed3615451ed69833dfd926$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

People there made a living by __11__ through trash for things they could recycle or sell.$r$, $r$["watched", "threw", "throwing", "looking"]$r$::jsonb, $r$["looking"]$r$::jsonb, $r$正確答案：(D)looking。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$57f85f744b0cea6312145a0e34736ff926d051db78b09128234f8649e1688e45$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$57f85f744b0cea6312145a0e34736ff926d051db78b09128234f8649e1688e45$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez.$r$, $r$["similar", "bare", "overseas", "faithful"]$r$::jsonb, $r$["similar"]$r$::jsonb, $r$正確答案：(A)similar。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$c9df048d3c51bd4bb3729f78b98f9e45b7d8e5c11679aa8f5bc6102faf133882$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c9df048d3c51bd4bb3729f78b98f9e45b7d8e5c11679aa8f5bc6102faf133882$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

Luckily, a garbage picker who was __13__ using tools helped the children.$r$, $r$["applied for", "known as", "good at", "looking forward to"]$r$::jsonb, $r$["good at"]$r$::jsonb, $r$正確答案：(C)good at。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$4a12056d63cefd66c4179ab0f9ab98353991eaaea088008077c1a257a6524183$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4a12056d63cefd66c4179ab0f9ab98353991eaaea088008077c1a257a6524183$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

He __14__ items from the landfill to make various instruments.$r$, $r$["came across", "put together", "figured out", "filled out"]$r$::jsonb, $r$["put together"]$r$::jsonb, $r$正確答案：(B)put together。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$dccc370edd38d30de8dfe0331db201e87d1f471bd96454c50b32c560332cc867$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dccc370edd38d30de8dfe0331db201e87d1f471bd96454c50b32c560332cc867$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

However, with Mr. Chávez's guidance, Ada and the other kids kept __15__.$r$, $r$["practiced", "applying", "practicing", "applied"]$r$::jsonb, $r$["practicing"]$r$::jsonb, $r$正確答案：(C)practicing。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$7fcb63352d4c9c1ff776b546ced26cb8748d92bb05a7a47d5c22d8de48033188$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7fcb63352d4c9c1ff776b546ced26cb8748d92bb05a7a47d5c22d8de48033188$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

Their story caught global attention and they even __16__ invitations to play abroad.$r$, $r$["refused", "received", "recovered", "recycled"]$r$::jsonb, $r$["received"]$r$::jsonb, $r$正確答案：(B)received。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$c32c5ae630f402479d9eafd0fa89e9a21460d98e6889eabf456e8c99daf3da3d$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c32c5ae630f402479d9eafd0fa89e9a21460d98e6889eabf456e8c99daf3da3d$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

To their surprise, everyone cheered __17__ the orchestra started to play.$r$, $r$["as fast as", "even though", "as long as", "as soon as"]$r$::jsonb, $r$["as soon as"]$r$::jsonb, $r$正確答案：(D)as soon as。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$19e8ca81fd0a53e1cff9551c2ab49745104ba62d102e194ab38fb50f8d4eacc2$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$19e8ca81fd0a53e1cff9551c2ab49745104ba62d102e194ab38fb50f8d4eacc2$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-18 題】
Ada Ríos grew up in a slum near the Cateura landfill in Paraguay. People there made a living by __11__ through trash for things they could recycle or sell. Ada thought that her future would be __12__ until her grandmother signed her up for free music lessons by Mr. Chávez. Excited to learn violin, Ada joined other children, but there weren't enough instruments. Luckily, a garbage picker who was __13__ using tools helped the children. He __14__ items from the landfill to make various instruments. Although unconventional, these instruments were priceless to the children.

In the beginning, their music produced only screeches, and some kids quit. However, with Mr. Chávez's guidance, Ada and the other kids kept __15__. Gradually, they improved their musical skills. Eventually, they formed the "Recycled Orchestra" and began performing locally. Their story caught global attention and they even __16__ invitations to play abroad. A world-famous rock band invited the orchestra to tour with them before an audience of 35,000 people. These children felt dizzy and had no idea what to do. To their surprise, everyone cheered __17__ the orchestra started to play. Their performance was a great success. The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families. More importantly, their success inspired the local people and also proved that children's dreams didn't have to end up in the trash.

The money they earned during their tours allowed Ada and her friends to have better houses __18__ for their families.$r$, $r$["built", "build", "building", "builds"]$r$::jsonb, $r$["built"]$r$::jsonb, $r$正確答案：(A)built。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "11-18"}$r$::jsonb, $r$4ce4cfb7041a9a134e27885db93ea4cc1d7f8061ded0dc97283c16948adb4b48$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ce4cfb7041a9a134e27885db93ea4cc1d7f8061ded0dc97283c16948adb4b48$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Convenience stores use clever strategies to make customers buy more than they originally planned. One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention. __20__, products for children are placed on lower shelves to attract young shoppers. Another strategy focuses on promoting impulse buying. For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line. Special offers, such as "buy one, get one free," make these items __22__ more appealing. The third strategy involves __23__ customers to spend more time in the store. Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more. By recognizing how stores influence buying decisions, customers can focus on their needs and resist unnecessary shopping. Remembering these tricks will help you save money and shop smarter.

One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention.$r$, $r$["satisfied", "profitable", "innocent", "independent"]$r$::jsonb, $r$["profitable"]$r$::jsonb, $r$正確答案：(B)profitable。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "19-25"}$r$::jsonb, $r$4614954e328a076249dbc6db85ae0959162774ab43968db225d6f6755d7a4e5e$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4614954e328a076249dbc6db85ae0959162774ab43968db225d6f6755d7a4e5e$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Convenience stores use clever strategies to make customers buy more than they originally planned. One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention. __20__, products for children are placed on lower shelves to attract young shoppers. Another strategy focuses on promoting impulse buying. For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line. Special offers, such as "buy one, get one free," make these items __22__ more appealing. The third strategy involves __23__ customers to spend more time in the store. Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more. By recognizing how stores influence buying decisions, customers can focus on their needs and resist unnecessary shopping. Remembering these tricks will help you save money and shop smarter.

__20__, products for children are placed on lower shelves to attract young shoppers.$r$, $r$["Eventually", "Actually", "Similarly", "Barely"]$r$::jsonb, $r$["Similarly"]$r$::jsonb, $r$正確答案：(C)Similarly。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "19-25"}$r$::jsonb, $r$5fccaae10eb35940ae159a013d91a66a088e38fa43bed2725a0df71109062f61$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5fccaae10eb35940ae159a013d91a66a088e38fa43bed2725a0df71109062f61$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Convenience stores use clever strategies to make customers buy more than they originally planned. One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention. __20__, products for children are placed on lower shelves to attract young shoppers. Another strategy focuses on promoting impulse buying. For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line. Special offers, such as "buy one, get one free," make these items __22__ more appealing. The third strategy involves __23__ customers to spend more time in the store. Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more. By recognizing how stores influence buying decisions, customers can focus on their needs and resist unnecessary shopping. Remembering these tricks will help you save money and shop smarter.

For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line.$r$, $r$["displayed", "removed", "trapped", "aimed"]$r$::jsonb, $r$["displayed"]$r$::jsonb, $r$正確答案：(A)displayed。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "19-25"}$r$::jsonb, $r$83b465e2c44ed5e4d4d1e7cffc951b271b8cbd9b60d24cbd1f2d701f6c4af9ed$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$83b465e2c44ed5e4d4d1e7cffc951b271b8cbd9b60d24cbd1f2d701f6c4af9ed$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Convenience stores use clever strategies to make customers buy more than they originally planned. One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention. __20__, products for children are placed on lower shelves to attract young shoppers. Another strategy focuses on promoting impulse buying. For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line. Special offers, such as "buy one, get one free," make these items __22__ more appealing. The third strategy involves __23__ customers to spend more time in the store. Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more. By recognizing how stores influence buying decisions, customers can focus on their needs and resist unnecessary shopping. Remembering these tricks will help you save money and shop smarter.

Special offers, such as "buy one, get one free," make these items __22__ more appealing.$r$, $r$["that", "even", "once", "over"]$r$::jsonb, $r$["even"]$r$::jsonb, $r$正確答案：(B)even。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "19-25"}$r$::jsonb, $r$d4f650ce14ef407c1e9934a697256b05172d5a444b1f5d15ac370a9de401856d$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d4f650ce14ef407c1e9934a697256b05172d5a444b1f5d15ac370a9de401856d$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Convenience stores use clever strategies to make customers buy more than they originally planned. One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention. __20__, products for children are placed on lower shelves to attract young shoppers. Another strategy focuses on promoting impulse buying. For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line. Special offers, such as "buy one, get one free," make these items __22__ more appealing. The third strategy involves __23__ customers to spend more time in the store. Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more. By recognizing how stores influence buying decisions, customers can focus on their needs and resist unnecessary shopping. Remembering these tricks will help you save money and shop smarter.

The third strategy involves __23__ customers to spend more time in the store.$r$, $r$["appealing", "requiring", "permitting", "encouraging"]$r$::jsonb, $r$["encouraging"]$r$::jsonb, $r$正確答案：(D)encouraging。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "19-25"}$r$::jsonb, $r$cd8ad44663a926084bbb573f2cfa21cc1269a7c30eadee6d43390365e60ad569$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cd8ad44663a926084bbb573f2cfa21cc1269a7c30eadee6d43390365e60ad569$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Convenience stores use clever strategies to make customers buy more than they originally planned. One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention. __20__, products for children are placed on lower shelves to attract young shoppers. Another strategy focuses on promoting impulse buying. For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line. Special offers, such as "buy one, get one free," make these items __22__ more appealing. The third strategy involves __23__ customers to spend more time in the store. Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more. By recognizing how stores influence buying decisions, customers can focus on their needs and resist unnecessary shopping. Remembering these tricks will help you save money and shop smarter.

Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.$r$, $r$["in case that", "even if", "so that", "unless"]$r$::jsonb, $r$["so that"]$r$::jsonb, $r$正確答案：(C)so that。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "19-25"}$r$::jsonb, $r$177764ceebb25ef263b9cbbd3ed84de6349d66c51d491ba737a62c4a6cdfbdee$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$177764ceebb25ef263b9cbbd3ed84de6349d66c51d491ba737a62c4a6cdfbdee$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 19-25 題】
Convenience stores use clever strategies to make customers buy more than they originally planned. One strategy is the "eye level is buy level" rule, where the most __19__ and popular items are placed at eye level to grab attention. __20__, products for children are placed on lower shelves to attract young shoppers. Another strategy focuses on promoting impulse buying. For example, small, inexpensive items like candy bars are __21__ near the cash registers to urge customers to add them to their baskets while waiting in line. Special offers, such as "buy one, get one free," make these items __22__ more appealing. The third strategy involves __23__ customers to spend more time in the store. Shops provide bar-style seating or dining areas for customers to relax, read, or hold meetings __24__ they may spend more money on the products.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more. By recognizing how stores influence buying decisions, customers can focus on their needs and resist unnecessary shopping. Remembering these tricks will help you save money and shop smarter.

To avoid __25__ into the trap, shoppers should stay alert to the strategies convenience stores use to make you spend more.$r$, $r$["tugging", "digging", "dropping", "falling"]$r$::jsonb, $r$["falling"]$r$::jsonb, $r$正確答案：(D)falling。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "19-25"}$r$::jsonb, $r$0940dc60789a11def61cd86e84ea519fb6f0270bfd03cb9f3289a06940c3415b$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0940dc60789a11def61cd86e84ea519fb6f0270bfd03cb9f3289a06940c3415b$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
Graffiti is the pictures or words people draw or write on walls, bridges, or trains. People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__. For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace. __28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments. They believe that it can create a sense of community and belonging. However, others think graffiti is negative. They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall. Even worse, since most graffiti are done without permission, they could be __30__ crime. Residents in the area might feel unsafe to see these paintings every day. Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved. People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community. So, what do you think? Is graffiti art or vandalism? It's a question that people have been debating for a long time.

People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__.$r$, $r$["opinions", "relations", "concentration", "translations"]$r$::jsonb, $r$["opinions"]$r$::jsonb, $r$正確答案：(A)opinions。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "26-32"}$r$::jsonb, $r$9f3a1e85dcd33b2e14b45517baa0174ba1aec1afa4d83b63bf409e00e031ed38$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f3a1e85dcd33b2e14b45517baa0174ba1aec1afa4d83b63bf409e00e031ed38$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
Graffiti is the pictures or words people draw or write on walls, bridges, or trains. People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__. For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace. __28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments. They believe that it can create a sense of community and belonging. However, others think graffiti is negative. They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall. Even worse, since most graffiti are done without permission, they could be __30__ crime. Residents in the area might feel unsafe to see these paintings every day. Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved. People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community. So, what do you think? Is graffiti art or vandalism? It's a question that people have been debating for a long time.

For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace.$r$, $r$["distract", "call", "release", "avoid"]$r$::jsonb, $r$["call"]$r$::jsonb, $r$正確答案：(B)call。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "26-32"}$r$::jsonb, $r$a71f88b00de8cf1a9b61ccae51f850ecfc6bbc0aaba9dffd3f298394384bb91e$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a71f88b00de8cf1a9b61ccae51f850ecfc6bbc0aaba9dffd3f298394384bb91e$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
Graffiti is the pictures or words people draw or write on walls, bridges, or trains. People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__. For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace. __28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments. They believe that it can create a sense of community and belonging. However, others think graffiti is negative. They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall. Even worse, since most graffiti are done without permission, they could be __30__ crime. Residents in the area might feel unsafe to see these paintings every day. Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved. People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community. So, what do you think? Is graffiti art or vandalism? It's a question that people have been debating for a long time.

__28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments.$r$, $r$["Nevertheless", "Afterwards", "In addition", "Shortly"]$r$::jsonb, $r$["In addition"]$r$::jsonb, $r$正確答案：(C)In addition。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "26-32"}$r$::jsonb, $r$3d672ce6459eba55e19e3c7ed3b1d8b460eb4bf6d3637eaffdd2ee3707e3ae67$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3d672ce6459eba55e19e3c7ed3b1d8b460eb4bf6d3637eaffdd2ee3707e3ae67$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
Graffiti is the pictures or words people draw or write on walls, bridges, or trains. People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__. For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace. __28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments. They believe that it can create a sense of community and belonging. However, others think graffiti is negative. They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall. Even worse, since most graffiti are done without permission, they could be __30__ crime. Residents in the area might feel unsafe to see these paintings every day. Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved. People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community. So, what do you think? Is graffiti art or vandalism? It's a question that people have been debating for a long time.

They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall.$r$, $r$["terribly", "to be terrible", "as terrible", "terrible"]$r$::jsonb, $r$["terrible"]$r$::jsonb, $r$正確答案：(D)terrible。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "26-32"}$r$::jsonb, $r$0a5cb0df65ac160e494b702f37f5384a00feaa9d88a5d326d2829984aba5f8d4$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a5cb0df65ac160e494b702f37f5384a00feaa9d88a5d326d2829984aba5f8d4$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
Graffiti is the pictures or words people draw or write on walls, bridges, or trains. People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__. For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace. __28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments. They believe that it can create a sense of community and belonging. However, others think graffiti is negative. They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall. Even worse, since most graffiti are done without permission, they could be __30__ crime. Residents in the area might feel unsafe to see these paintings every day. Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved. People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community. So, what do you think? Is graffiti art or vandalism? It's a question that people have been debating for a long time.

Even worse, since most graffiti are done without permission, they could be __30__ crime.$r$, $r$["completed with", "resulted from", "considered to be", "thought of"]$r$::jsonb, $r$["considered to be"]$r$::jsonb, $r$正確答案：(C)considered to be。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "26-32"}$r$::jsonb, $r$9633a998bdd05b0b7c9880097ebd40717740a78ed2d4aff35f8e115b9c4d1015$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9633a998bdd05b0b7c9880097ebd40717740a78ed2d4aff35f8e115b9c4d1015$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
Graffiti is the pictures or words people draw or write on walls, bridges, or trains. People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__. For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace. __28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments. They believe that it can create a sense of community and belonging. However, others think graffiti is negative. They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall. Even worse, since most graffiti are done without permission, they could be __30__ crime. Residents in the area might feel unsafe to see these paintings every day. Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved. People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community. So, what do you think? Is graffiti art or vandalism? It's a question that people have been debating for a long time.

Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved.$r$, $r$["for", "because", "after", "whereas"]$r$::jsonb, $r$["whereas"]$r$::jsonb, $r$正確答案：(D)whereas。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "26-32"}$r$::jsonb, $r$a0e00ca878f1eb6a3b73bc0510c172a9a6537be932ec0f7b5822f154f4ef2ead$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a0e00ca878f1eb6a3b73bc0510c172a9a6537be932ec0f7b5822f154f4ef2ead$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 26-32 題】
Graffiti is the pictures or words people draw or write on walls, bridges, or trains. People who like graffiti think graffiti artists use colors and shapes to express their feelings and show __26__. For example, famous graffiti artists create beautiful and thought-provoking pieces to __27__ attention to important issues, like war and peace. __28__, some people view graffiti as a form of self-expression and can bring life to dull urban environments. They believe that it can create a sense of community and belonging. However, others think graffiti is negative. They say it makes cities look __29__ and it costs a lot of money to clean up the mess on the wall. Even worse, since most graffiti are done without permission, they could be __30__ crime. Residents in the area might feel unsafe to see these paintings every day. Some people see graffiti as a harmless form of expression, __31__ others view it as a serious problem that needs to be solved. People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community. So, what do you think? Is graffiti art or vandalism? It's a question that people have been debating for a long time.

People often debate the merits of graffiti, __32__ over its artistic value and its impact on the community.$r$, $r$["arguing", "which argue", "argued", "being argued"]$r$::jsonb, $r$["arguing"]$r$::jsonb, $r$正確答案：(A)arguing。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "26-32"}$r$::jsonb, $r$a29d4579e1f236e3064a3914d50af8c7b91f8b45a62603099858c64035b876d2$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a29d4579e1f236e3064a3914d50af8c7b91f8b45a62603099858c64035b876d2$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-36 題】
Finland is the first country to vaccinate workers against bird flu, prioritizing about 10,000 high-risk individuals. The vaccine, given in two __33__, is aimed at workers on fur and poultry farms, veterinarians in affected areas, and those handling bird flu samples or processing animal by-products. Close contacts of confirmed human cases will also be vaccinated if __34__.

__35__ bird flu has not yet affected humans in Finland, it has caused significant harm to birds globally and could spread to other animals, such as cows. The vaccination program follows last year's outbreaks at Finnish fur farms, which led to around 485,000 animals being __36__. Finland's initiative seeks to curb the spread of the virus and protect both human and animal health.

The vaccine, given in two __33__, is aimed at workers on fur and poultry farms, veterinarians in affected areas, and those handling bird flu samples or processing animal by-products.$r$, $r$["necessary", "put down", "while", "injections"]$r$::jsonb, $r$["injections"]$r$::jsonb, $r$正確答案：(D)injections。$r$, $r${"paperNumber": 33, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "33-36"}$r$::jsonb, $r$d710c275524d19010ebf127a7478936c55ed590e1ad73394685a2d20fe4b8044$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d710c275524d19010ebf127a7478936c55ed590e1ad73394685a2d20fe4b8044$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-36 題】
Finland is the first country to vaccinate workers against bird flu, prioritizing about 10,000 high-risk individuals. The vaccine, given in two __33__, is aimed at workers on fur and poultry farms, veterinarians in affected areas, and those handling bird flu samples or processing animal by-products. Close contacts of confirmed human cases will also be vaccinated if __34__.

__35__ bird flu has not yet affected humans in Finland, it has caused significant harm to birds globally and could spread to other animals, such as cows. The vaccination program follows last year's outbreaks at Finnish fur farms, which led to around 485,000 animals being __36__. Finland's initiative seeks to curb the spread of the virus and protect both human and animal health.

Close contacts of confirmed human cases will also be vaccinated if __34__.$r$, $r$["necessary", "put down", "while", "injections"]$r$::jsonb, $r$["necessary"]$r$::jsonb, $r$正確答案：(A)necessary。$r$, $r${"paperNumber": 34, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "33-36"}$r$::jsonb, $r$544b0c6721bd68b3a16b3ad0c08750056c425a1d5a7d3ca647df71f77aeee9af$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$544b0c6721bd68b3a16b3ad0c08750056c425a1d5a7d3ca647df71f77aeee9af$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-36 題】
Finland is the first country to vaccinate workers against bird flu, prioritizing about 10,000 high-risk individuals. The vaccine, given in two __33__, is aimed at workers on fur and poultry farms, veterinarians in affected areas, and those handling bird flu samples or processing animal by-products. Close contacts of confirmed human cases will also be vaccinated if __34__.

__35__ bird flu has not yet affected humans in Finland, it has caused significant harm to birds globally and could spread to other animals, such as cows. The vaccination program follows last year's outbreaks at Finnish fur farms, which led to around 485,000 animals being __36__. Finland's initiative seeks to curb the spread of the virus and protect both human and animal health.

__35__ bird flu has not yet affected humans in Finland, it has caused significant harm to birds globally and could spread to other animals, such as cows.$r$, $r$["necessary", "put down", "while", "injections"]$r$::jsonb, $r$["while"]$r$::jsonb, $r$正確答案：(C)while。$r$, $r${"paperNumber": 35, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "33-36"}$r$::jsonb, $r$56fe57290937b53a360c6ea1d59bdb74502829158221778a52ea80ca142c98b9$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$56fe57290937b53a360c6ea1d59bdb74502829158221778a52ea80ca142c98b9$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 33-36 題】
Finland is the first country to vaccinate workers against bird flu, prioritizing about 10,000 high-risk individuals. The vaccine, given in two __33__, is aimed at workers on fur and poultry farms, veterinarians in affected areas, and those handling bird flu samples or processing animal by-products. Close contacts of confirmed human cases will also be vaccinated if __34__.

__35__ bird flu has not yet affected humans in Finland, it has caused significant harm to birds globally and could spread to other animals, such as cows. The vaccination program follows last year's outbreaks at Finnish fur farms, which led to around 485,000 animals being __36__. Finland's initiative seeks to curb the spread of the virus and protect both human and animal health.

The vaccination program follows last year's outbreaks at Finnish fur farms, which led to around 485,000 animals being __36__.$r$, $r$["necessary", "put down", "while", "injections"]$r$::jsonb, $r$["put down"]$r$::jsonb, $r$正確答案：(B)put down。$r$, $r${"paperNumber": 36, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "33-36"}$r$::jsonb, $r$823a026b02980884e822558cda9d819291c8d479c4408ba39fe7c842a017f24f$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$823a026b02980884e822558cda9d819291c8d479c4408ba39fe7c842a017f24f$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
Pet rocks, first popularized in 1975 by Gary Dahl, are making a surprising comeback. Although many people __37__ the idea of having a rock as a pet both funny and absurd, over 1.5 million Pet Rocks were sold in just months. Though the trend __38__, it demonstrated the power of bold and clever marketing.

The surprising return of pet rocks in South Korea is linked to the COVID-19 pandemic, __39__ which pet rocks became a way to combat loneliness. Today, their popularity endures as young South Koreans face high stress from work and studies, seeking comfort in these low-maintenance "pets." The trend has also been boosted by K-pop __40__ showcasing their pet rocks, and they inspired fans to join in. Pet rocks offer a simple, stress-free source of joy.

Although many people __37__ the idea of having a rock as a pet both funny and absurd, over 1.5 million Pet Rocks were sold in just months.$r$, $r$["celebrities", "during", "found", "faded"]$r$::jsonb, $r$["found"]$r$::jsonb, $r$正確答案：(C)found。$r$, $r${"paperNumber": 37, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "37-40"}$r$::jsonb, $r$b31bfb8834ed780b1aff1c3bcbc6ef7de8e4e1ed611acc40bfea59214060622e$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b31bfb8834ed780b1aff1c3bcbc6ef7de8e4e1ed611acc40bfea59214060622e$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
Pet rocks, first popularized in 1975 by Gary Dahl, are making a surprising comeback. Although many people __37__ the idea of having a rock as a pet both funny and absurd, over 1.5 million Pet Rocks were sold in just months. Though the trend __38__, it demonstrated the power of bold and clever marketing.

The surprising return of pet rocks in South Korea is linked to the COVID-19 pandemic, __39__ which pet rocks became a way to combat loneliness. Today, their popularity endures as young South Koreans face high stress from work and studies, seeking comfort in these low-maintenance "pets." The trend has also been boosted by K-pop __40__ showcasing their pet rocks, and they inspired fans to join in. Pet rocks offer a simple, stress-free source of joy.

Though the trend __38__, it demonstrated the power of bold and clever marketing.$r$, $r$["celebrities", "during", "found", "faded"]$r$::jsonb, $r$["faded"]$r$::jsonb, $r$正確答案：(D)faded。$r$, $r${"paperNumber": 38, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "37-40"}$r$::jsonb, $r$dfb7ec1ad0d52d3843924978227af09acb0cd3e0aaf215d2795de914cf2a30c8$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dfb7ec1ad0d52d3843924978227af09acb0cd3e0aaf215d2795de914cf2a30c8$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
Pet rocks, first popularized in 1975 by Gary Dahl, are making a surprising comeback. Although many people __37__ the idea of having a rock as a pet both funny and absurd, over 1.5 million Pet Rocks were sold in just months. Though the trend __38__, it demonstrated the power of bold and clever marketing.

The surprising return of pet rocks in South Korea is linked to the COVID-19 pandemic, __39__ which pet rocks became a way to combat loneliness. Today, their popularity endures as young South Koreans face high stress from work and studies, seeking comfort in these low-maintenance "pets." The trend has also been boosted by K-pop __40__ showcasing their pet rocks, and they inspired fans to join in. Pet rocks offer a simple, stress-free source of joy.

The surprising return of pet rocks in South Korea is linked to the COVID-19 pandemic, __39__ which pet rocks became a way to combat loneliness.$r$, $r$["celebrities", "during", "found", "faded"]$r$::jsonb, $r$["during"]$r$::jsonb, $r$正確答案：(B)during。$r$, $r${"paperNumber": 39, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "37-40"}$r$::jsonb, $r$4784fe4a28b9a187d0370435e5702eedd7c433c272785429aa8c3b2e8af1e786$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4784fe4a28b9a187d0370435e5702eedd7c433c272785429aa8c3b2e8af1e786$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 37-40 題】
Pet rocks, first popularized in 1975 by Gary Dahl, are making a surprising comeback. Although many people __37__ the idea of having a rock as a pet both funny and absurd, over 1.5 million Pet Rocks were sold in just months. Though the trend __38__, it demonstrated the power of bold and clever marketing.

The surprising return of pet rocks in South Korea is linked to the COVID-19 pandemic, __39__ which pet rocks became a way to combat loneliness. Today, their popularity endures as young South Koreans face high stress from work and studies, seeking comfort in these low-maintenance "pets." The trend has also been boosted by K-pop __40__ showcasing their pet rocks, and they inspired fans to join in. Pet rocks offer a simple, stress-free source of joy.

The trend has also been boosted by K-pop __40__ showcasing their pet rocks, and they inspired fans to join in.$r$, $r$["celebrities", "during", "found", "faded"]$r$::jsonb, $r$["celebrities"]$r$::jsonb, $r$正確答案：(A)celebrities。$r$, $r${"paperNumber": 40, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "37-40"}$r$::jsonb, $r$460e075b4473f354b8fda976aaad4ea2b3507ab5313000b41ae8efc10007714f$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$460e075b4473f354b8fda976aaad4ea2b3507ab5313000b41ae8efc10007714f$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
The way we watch movies has __41__ from theaters and DVDs to the convenience of streaming services like Netflix and Disney+. Movie theaters offer a special experience with large screens, powerful sound, and the thrill of watching with others. Premieres, often __42__ exclusive events, add excitement for fans. However, theaters have downsides, such as high ticket and snack prices, noisy audiences, and challenges in securing good seats during crowded showings.

Streaming services, on the other hand, provide convenience and flexibility. Viewers can watch movies at their own pace, enjoy personalized __43__, and relax with their favorite snacks at home. While home viewing is comfortable and cost-effective, the screen and sound at home are not as impressive as __44__ in a theater. Interruptions and delays in accessing new releases are also drawbacks. In conclusion, both options have pros and cons, allowing people to choose based on their preferences and lifestyles.

The way we watch movies has __41__ from theaters and DVDs to the convenience of streaming services like Netflix and Disney+.$r$, $r$["recommendations", "those", "featuring", "evolved"]$r$::jsonb, $r$["evolved"]$r$::jsonb, $r$正確答案：(D)evolved。$r$, $r${"paperNumber": 41, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$d7cd1243686289c5bb53e5c51aa189b27937c256407ff274a4e6f9be319e7796$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d7cd1243686289c5bb53e5c51aa189b27937c256407ff274a4e6f9be319e7796$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
The way we watch movies has __41__ from theaters and DVDs to the convenience of streaming services like Netflix and Disney+. Movie theaters offer a special experience with large screens, powerful sound, and the thrill of watching with others. Premieres, often __42__ exclusive events, add excitement for fans. However, theaters have downsides, such as high ticket and snack prices, noisy audiences, and challenges in securing good seats during crowded showings.

Streaming services, on the other hand, provide convenience and flexibility. Viewers can watch movies at their own pace, enjoy personalized __43__, and relax with their favorite snacks at home. While home viewing is comfortable and cost-effective, the screen and sound at home are not as impressive as __44__ in a theater. Interruptions and delays in accessing new releases are also drawbacks. In conclusion, both options have pros and cons, allowing people to choose based on their preferences and lifestyles.

Premieres, often __42__ exclusive events, add excitement for fans.$r$, $r$["recommendations", "those", "featuring", "evolved"]$r$::jsonb, $r$["featuring"]$r$::jsonb, $r$正確答案：(C)featuring。$r$, $r${"paperNumber": 42, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$47fdc54eb983cff9099ca5f7041d601551071cae4e5c261666bebc41f90de33f$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$47fdc54eb983cff9099ca5f7041d601551071cae4e5c261666bebc41f90de33f$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
The way we watch movies has __41__ from theaters and DVDs to the convenience of streaming services like Netflix and Disney+. Movie theaters offer a special experience with large screens, powerful sound, and the thrill of watching with others. Premieres, often __42__ exclusive events, add excitement for fans. However, theaters have downsides, such as high ticket and snack prices, noisy audiences, and challenges in securing good seats during crowded showings.

Streaming services, on the other hand, provide convenience and flexibility. Viewers can watch movies at their own pace, enjoy personalized __43__, and relax with their favorite snacks at home. While home viewing is comfortable and cost-effective, the screen and sound at home are not as impressive as __44__ in a theater. Interruptions and delays in accessing new releases are also drawbacks. In conclusion, both options have pros and cons, allowing people to choose based on their preferences and lifestyles.

Viewers can watch movies at their own pace, enjoy personalized __43__, and relax with their favorite snacks at home.$r$, $r$["recommendations", "those", "featuring", "evolved"]$r$::jsonb, $r$["recommendations"]$r$::jsonb, $r$正確答案：(A)recommendations。$r$, $r${"paperNumber": 43, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$06b6b39a4225348482aba92134017d247a75691618d9f9c123060d9cf1e5bcd9$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$06b6b39a4225348482aba92134017d247a75691618d9f9c123060d9cf1e5bcd9$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 41-44 題】
The way we watch movies has __41__ from theaters and DVDs to the convenience of streaming services like Netflix and Disney+. Movie theaters offer a special experience with large screens, powerful sound, and the thrill of watching with others. Premieres, often __42__ exclusive events, add excitement for fans. However, theaters have downsides, such as high ticket and snack prices, noisy audiences, and challenges in securing good seats during crowded showings.

Streaming services, on the other hand, provide convenience and flexibility. Viewers can watch movies at their own pace, enjoy personalized __43__, and relax with their favorite snacks at home. While home viewing is comfortable and cost-effective, the screen and sound at home are not as impressive as __44__ in a theater. Interruptions and delays in accessing new releases are also drawbacks. In conclusion, both options have pros and cons, allowing people to choose based on their preferences and lifestyles.

While home viewing is comfortable and cost-effective, the screen and sound at home are not as impressive as __44__ in a theater.$r$, $r$["recommendations", "those", "featuring", "evolved"]$r$::jsonb, $r$["those"]$r$::jsonb, $r$正確答案：(B)those。$r$, $r${"paperNumber": 44, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "41-44"}$r$::jsonb, $r$a087a87d02eee40be4c3509ae00825e2b16a3326568166dd98de331836babed6$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a087a87d02eee40be4c3509ae00825e2b16a3326568166dd98de331836babed6$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Oedipus the King is a play __45__ classic Greek myths, and it's one of the most famous tragedies in western stories that examines themes of fate versus free will and vision versus blindness. The characters struggle to escape the gods' prophecies, but their efforts prove to be in vain. Jocasta and Laius attempt to prevent their son from killing Laius by having their baby __46__. Oedipus flees Corinth to avoid killing his father and ends up marrying his mother. Despite these actions, the prophecies are fulfilled, highlighting humanity's inability to escape destiny.

The contrast between vision and blindness is a key theme. Tiresias, the blind prophet, sees the truth, while Oedipus, who is __47__ of seeing, is blind to his fate. Oedipus's metaphorical blindness leads to his ruin. Upon learning the devastating truth, he blinds himself, __48__ to face anyone with his shame and misery.

Oedipus the King is a play __45__ classic Greek myths, and it's one of the most famous tragedies in western stories that examines themes of fate versus free will and vision versus blindness.$r$, $r$["capable", "based on", "unable", "killed"]$r$::jsonb, $r$["based on"]$r$::jsonb, $r$正確答案：(B)based on。$r$, $r${"paperNumber": 45, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$ef94fde69055eaf0960ba24bce6e2e2ff60baed359b7ada888170fa44d9c16e9$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ef94fde69055eaf0960ba24bce6e2e2ff60baed359b7ada888170fa44d9c16e9$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Oedipus the King is a play __45__ classic Greek myths, and it's one of the most famous tragedies in western stories that examines themes of fate versus free will and vision versus blindness. The characters struggle to escape the gods' prophecies, but their efforts prove to be in vain. Jocasta and Laius attempt to prevent their son from killing Laius by having their baby __46__. Oedipus flees Corinth to avoid killing his father and ends up marrying his mother. Despite these actions, the prophecies are fulfilled, highlighting humanity's inability to escape destiny.

The contrast between vision and blindness is a key theme. Tiresias, the blind prophet, sees the truth, while Oedipus, who is __47__ of seeing, is blind to his fate. Oedipus's metaphorical blindness leads to his ruin. Upon learning the devastating truth, he blinds himself, __48__ to face anyone with his shame and misery.

Jocasta and Laius attempt to prevent their son from killing Laius by having their baby __46__.$r$, $r$["capable", "based on", "unable", "killed"]$r$::jsonb, $r$["killed"]$r$::jsonb, $r$正確答案：(D)killed。$r$, $r${"paperNumber": 46, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$12d8e2dc227a782f860cb199e58bcba7bac3e7368c907a83d1249aee8097ab54$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$12d8e2dc227a782f860cb199e58bcba7bac3e7368c907a83d1249aee8097ab54$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Oedipus the King is a play __45__ classic Greek myths, and it's one of the most famous tragedies in western stories that examines themes of fate versus free will and vision versus blindness. The characters struggle to escape the gods' prophecies, but their efforts prove to be in vain. Jocasta and Laius attempt to prevent their son from killing Laius by having their baby __46__. Oedipus flees Corinth to avoid killing his father and ends up marrying his mother. Despite these actions, the prophecies are fulfilled, highlighting humanity's inability to escape destiny.

The contrast between vision and blindness is a key theme. Tiresias, the blind prophet, sees the truth, while Oedipus, who is __47__ of seeing, is blind to his fate. Oedipus's metaphorical blindness leads to his ruin. Upon learning the devastating truth, he blinds himself, __48__ to face anyone with his shame and misery.

Tiresias, the blind prophet, sees the truth, while Oedipus, who is __47__ of seeing, is blind to his fate.$r$, $r$["capable", "based on", "unable", "killed"]$r$::jsonb, $r$["capable"]$r$::jsonb, $r$正確答案：(A)capable。$r$, $r${"paperNumber": 47, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$67a4eedfecc06e46850709e3ba9aca56844197efa8c99f1c604386dbb9917066$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67a4eedfecc06e46850709e3ba9aca56844197efa8c99f1c604386dbb9917066$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 45-48 題】
Oedipus the King is a play __45__ classic Greek myths, and it's one of the most famous tragedies in western stories that examines themes of fate versus free will and vision versus blindness. The characters struggle to escape the gods' prophecies, but their efforts prove to be in vain. Jocasta and Laius attempt to prevent their son from killing Laius by having their baby __46__. Oedipus flees Corinth to avoid killing his father and ends up marrying his mother. Despite these actions, the prophecies are fulfilled, highlighting humanity's inability to escape destiny.

The contrast between vision and blindness is a key theme. Tiresias, the blind prophet, sees the truth, while Oedipus, who is __47__ of seeing, is blind to his fate. Oedipus's metaphorical blindness leads to his ruin. Upon learning the devastating truth, he blinds himself, __48__ to face anyone with his shame and misery.

Upon learning the devastating truth, he blinds himself, __48__ to face anyone with his shame and misery.$r$, $r$["capable", "based on", "unable", "killed"]$r$::jsonb, $r$["unable"]$r$::jsonb, $r$正確答案：(C)unable。$r$, $r${"paperNumber": 48, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "45-48"}$r$::jsonb, $r$7664e1bc25e7f459de59686829c0814a469b35582335d5cbfbb34d0933f78416$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7664e1bc25e7f459de59686829c0814a469b35582335d5cbfbb34d0933f78416$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Walking around Ximending and the Longshan Temple in Wan-Hua, few people will feel at ease when coming across homeless people. In the past decade, the city government has often been criticized for not doing enough to properly deal with this long-existing social issue. __49__ Some are regarded as professional beggars purposely tricking kind-hearted passersby into giving them money. Many people thus choose to turn their back and walk by. __50__ With a supportive hand and unbiased understanding, they can stand up again from their misery. The Taiwan Homeless Association, a non-governmental charity also known as "台灣芒草心," is thereby founded to hold up the homeless being ignored in big cities like Taipei, Taichung, and Kaohsiung.

Poor family background, unemployment, health issues, and lack of education and skills are all major causes that lead to the current situations of the homeless. Feeling embarrassed and frustrated, many of them left their hometown, moved to a big city and chose to live in parks, in train stations or under bridges. __51__ With the purpose of "Helping the Homeless Find the Way Back Home," the charity has several successful projects launched, such as selling bags weaved by the homeless, and hiring the homeless who used to be construction workers to rehabilitate houses of the poverty-stricken family.

Recently, the organization even trained the homeless to become tour guides of Taipei. In the tours led by the homeless, tourists are given an extraordinary experience of learning about the stories of a once-homeless person as well as the history of the big city. __52__ With more understanding developed, confidence of the homeless is boosted, prejudices from the public are eased and social harmony is thus promoted in many positive ways.

In the past decade, the city government has often been criticized for not doing enough to properly deal with this long-existing social issue. __49__ Some are regarded as professional beggars purposely tricking kind-hearted passersby into giving them money.$r$, $r$["As a result, people are getting more unwilling to donate money to help those in need.", "This program builds a connection between the disadvantaged and the general public.", "Additionally, doubts about the genuineness of the homeless have never ceased.", "Many organizations in Taiwan have provided shelters, food, employment services for the homeless, and the Homeless Taiwan is one of the most creative and helpful.", "However, many of the homeless are just having a hard time and temporarily getting lost in their path of life."]$r$::jsonb, $r$["Additionally, doubts about the genuineness of the homeless have never ceased."]$r$::jsonb, $r$正確答案：(C)Additionally, doubts about the genuineness of the homeless have never ceased.。$r$, $r${"paperNumber": 49, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "49-52"}$r$::jsonb, $r$7e98546d98695624b2441bb5987ac5f0092594dfa35ba64c4efa62e99a566150$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7e98546d98695624b2441bb5987ac5f0092594dfa35ba64c4efa62e99a566150$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Walking around Ximending and the Longshan Temple in Wan-Hua, few people will feel at ease when coming across homeless people. In the past decade, the city government has often been criticized for not doing enough to properly deal with this long-existing social issue. __49__ Some are regarded as professional beggars purposely tricking kind-hearted passersby into giving them money. Many people thus choose to turn their back and walk by. __50__ With a supportive hand and unbiased understanding, they can stand up again from their misery. The Taiwan Homeless Association, a non-governmental charity also known as "台灣芒草心," is thereby founded to hold up the homeless being ignored in big cities like Taipei, Taichung, and Kaohsiung.

Poor family background, unemployment, health issues, and lack of education and skills are all major causes that lead to the current situations of the homeless. Feeling embarrassed and frustrated, many of them left their hometown, moved to a big city and chose to live in parks, in train stations or under bridges. __51__ With the purpose of "Helping the Homeless Find the Way Back Home," the charity has several successful projects launched, such as selling bags weaved by the homeless, and hiring the homeless who used to be construction workers to rehabilitate houses of the poverty-stricken family.

Recently, the organization even trained the homeless to become tour guides of Taipei. In the tours led by the homeless, tourists are given an extraordinary experience of learning about the stories of a once-homeless person as well as the history of the big city. __52__ With more understanding developed, confidence of the homeless is boosted, prejudices from the public are eased and social harmony is thus promoted in many positive ways.

Many people thus choose to turn their back and walk by. __50__ With a supportive hand and unbiased understanding, they can stand up again from their misery.$r$, $r$["As a result, people are getting more unwilling to donate money to help those in need.", "This program builds a connection between the disadvantaged and the general public.", "Additionally, doubts about the genuineness of the homeless have never ceased.", "Many organizations in Taiwan have provided shelters, food, employment services for the homeless, and the Homeless Taiwan is one of the most creative and helpful.", "However, many of the homeless are just having a hard time and temporarily getting lost in their path of life."]$r$::jsonb, $r$["However, many of the homeless are just having a hard time and temporarily getting lost in their path of life."]$r$::jsonb, $r$正確答案：(E)However, many of the homeless are just having a hard time and temporarily getting lost in their path of life.。$r$, $r${"paperNumber": 50, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "49-52"}$r$::jsonb, $r$09758ef64f38b1c50a5bb5af8d09b61f0f385d28f8593863faefd34b5d505569$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$09758ef64f38b1c50a5bb5af8d09b61f0f385d28f8593863faefd34b5d505569$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Walking around Ximending and the Longshan Temple in Wan-Hua, few people will feel at ease when coming across homeless people. In the past decade, the city government has often been criticized for not doing enough to properly deal with this long-existing social issue. __49__ Some are regarded as professional beggars purposely tricking kind-hearted passersby into giving them money. Many people thus choose to turn their back and walk by. __50__ With a supportive hand and unbiased understanding, they can stand up again from their misery. The Taiwan Homeless Association, a non-governmental charity also known as "台灣芒草心," is thereby founded to hold up the homeless being ignored in big cities like Taipei, Taichung, and Kaohsiung.

Poor family background, unemployment, health issues, and lack of education and skills are all major causes that lead to the current situations of the homeless. Feeling embarrassed and frustrated, many of them left their hometown, moved to a big city and chose to live in parks, in train stations or under bridges. __51__ With the purpose of "Helping the Homeless Find the Way Back Home," the charity has several successful projects launched, such as selling bags weaved by the homeless, and hiring the homeless who used to be construction workers to rehabilitate houses of the poverty-stricken family.

Recently, the organization even trained the homeless to become tour guides of Taipei. In the tours led by the homeless, tourists are given an extraordinary experience of learning about the stories of a once-homeless person as well as the history of the big city. __52__ With more understanding developed, confidence of the homeless is boosted, prejudices from the public are eased and social harmony is thus promoted in many positive ways.

Feeling embarrassed and frustrated, many of them left their hometown, moved to a big city and chose to live in parks, in train stations or under bridges. __51__ With the purpose of "Helping the Homeless Find the Way Back Home," the charity has several successful projects launched, such as selling bags weaved by the homeless, and hiring the homeless who used to be construction workers to rehabilitate houses of the poverty-stricken family.$r$, $r$["As a result, people are getting more unwilling to donate money to help those in need.", "This program builds a connection between the disadvantaged and the general public.", "Additionally, doubts about the genuineness of the homeless have never ceased.", "Many organizations in Taiwan have provided shelters, food, employment services for the homeless, and the Homeless Taiwan is one of the most creative and helpful.", "However, many of the homeless are just having a hard time and temporarily getting lost in their path of life."]$r$::jsonb, $r$["Many organizations in Taiwan have provided shelters, food, employment services for the homeless, and the Homeless Taiwan is one of the most creative and helpful."]$r$::jsonb, $r$正確答案：(D)Many organizations in Taiwan have provided shelters, food, employment services for the homeless, and the Homeless Taiwan is one of the most creative and helpful.。$r$, $r${"paperNumber": 51, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "49-52"}$r$::jsonb, $r$eefa1f624a1ccb5fe0bf5abce9149abc26fe2df7650c7af7fadec7b559b1f58a$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eefa1f624a1ccb5fe0bf5abce9149abc26fe2df7650c7af7fadec7b559b1f58a$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 49-52 題】
Walking around Ximending and the Longshan Temple in Wan-Hua, few people will feel at ease when coming across homeless people. In the past decade, the city government has often been criticized for not doing enough to properly deal with this long-existing social issue. __49__ Some are regarded as professional beggars purposely tricking kind-hearted passersby into giving them money. Many people thus choose to turn their back and walk by. __50__ With a supportive hand and unbiased understanding, they can stand up again from their misery. The Taiwan Homeless Association, a non-governmental charity also known as "台灣芒草心," is thereby founded to hold up the homeless being ignored in big cities like Taipei, Taichung, and Kaohsiung.

Poor family background, unemployment, health issues, and lack of education and skills are all major causes that lead to the current situations of the homeless. Feeling embarrassed and frustrated, many of them left their hometown, moved to a big city and chose to live in parks, in train stations or under bridges. __51__ With the purpose of "Helping the Homeless Find the Way Back Home," the charity has several successful projects launched, such as selling bags weaved by the homeless, and hiring the homeless who used to be construction workers to rehabilitate houses of the poverty-stricken family.

Recently, the organization even trained the homeless to become tour guides of Taipei. In the tours led by the homeless, tourists are given an extraordinary experience of learning about the stories of a once-homeless person as well as the history of the big city. __52__ With more understanding developed, confidence of the homeless is boosted, prejudices from the public are eased and social harmony is thus promoted in many positive ways.

In the tours led by the homeless, tourists are given an extraordinary experience of learning about the stories of a once-homeless person as well as the history of the big city. __52__ With more understanding developed, confidence of the homeless is boosted, prejudices from the public are eased and social harmony is thus promoted in many positive ways.$r$, $r$["As a result, people are getting more unwilling to donate money to help those in need.", "This program builds a connection between the disadvantaged and the general public.", "Additionally, doubts about the genuineness of the homeless have never ceased.", "Many organizations in Taiwan have provided shelters, food, employment services for the homeless, and the Homeless Taiwan is one of the most creative and helpful.", "However, many of the homeless are just having a hard time and temporarily getting lost in their path of life."]$r$::jsonb, $r$["This program builds a connection between the disadvantaged and the general public."]$r$::jsonb, $r$正確答案：(B)This program builds a connection between the disadvantaged and the general public.。$r$, $r${"paperNumber": 52, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "49-52"}$r$::jsonb, $r$200490a101b5b7e296afdcd665e64c8abf00596ca9b715ff635ac6b7f0319c10$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$200490a101b5b7e296afdcd665e64c8abf00596ca9b715ff635ac6b7f0319c10$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-54 題】
The Ebbinghaus Forgetting Curve illustrates how memory declines over time when no effort is made to keep and retain information. Developed by German psychologist Hermann Ebbinghaus in the late 19th century, this model is based on experiments where he memorized nonsense syllables and tested how well he could recall them after various time intervals. Ebbinghaus discovered that forgetting occurs rapidly at first. Within 24 hours, individuals can lose up to 50% of newly acquired knowledge. This steep decline is most obvious in the first few hours after learning. However, the rate of forgetting gradually slows, eventually reaching a level of little or no growth or decline. Over time, a person may retain only a small part of the original material unless active recall or review takes place.

One of the most significant findings from Ebbinghaus's work is the value of spaced repetition. Regularly revisiting learning materials at increasing intervals strengthens neural connections and reduces the rate of forgetting. This method is far more effective than cramming, where information is learned in a short, intense session but forgotten quickly.

The Forgetting Curve has wide applications in education, skill development, and memory training. By understanding this phenomenon, learners can adopt strategies that maximize long-term retention, turning short-term knowledge into enduring understanding.

Which line in the graph best illustrates the Ebbinghaus Forgetting Curve?$r$, $r$["A", "B", "C", "D"]$r$::jsonb, $r$["C"]$r$::jsonb, $r$正確答案：(C)C。$r$, $r${"paperNumber": 53, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "53-54", "images": [{"src": "/english-final-q53-graph.png", "alt": "第 53 題圖：記憶保留率（Memory Retention）對天數（Days）的曲線圖，四條曲線分別標示為 A、B、C、D；左側為艾賓浩斯肖像"}]}$r$::jsonb, $r$f85b7b961ee572eb285f8917378a9c74444b33913b0dcae08a17a7ee3495f7ee$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f85b7b961ee572eb285f8917378a9c74444b33913b0dcae08a17a7ee3495f7ee$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 53-54 題】
The Ebbinghaus Forgetting Curve illustrates how memory declines over time when no effort is made to keep and retain information. Developed by German psychologist Hermann Ebbinghaus in the late 19th century, this model is based on experiments where he memorized nonsense syllables and tested how well he could recall them after various time intervals. Ebbinghaus discovered that forgetting occurs rapidly at first. Within 24 hours, individuals can lose up to 50% of newly acquired knowledge. This steep decline is most obvious in the first few hours after learning. However, the rate of forgetting gradually slows, eventually reaching a level of little or no growth or decline. Over time, a person may retain only a small part of the original material unless active recall or review takes place.

One of the most significant findings from Ebbinghaus's work is the value of spaced repetition. Regularly revisiting learning materials at increasing intervals strengthens neural connections and reduces the rate of forgetting. This method is far more effective than cramming, where information is learned in a short, intense session but forgotten quickly.

The Forgetting Curve has wide applications in education, skill development, and memory training. By understanding this phenomenon, learners can adopt strategies that maximize long-term retention, turning short-term knowledge into enduring understanding.

Which one of the following is the better learning method according to the Ebbinghaus Forgetting Curve?$r$, $r$["Learning in short and intense time intervals to prevent forgetting.", "Spending as much time as possible cramming learning materials.", "Focusing on the emotional aspects of memory retention.", "Repeatedly reviewing learning materials in increasing time gaps."]$r$::jsonb, $r$["Repeatedly reviewing learning materials in increasing time gaps."]$r$::jsonb, $r$正確答案：(D)Repeatedly reviewing learning materials in increasing time gaps.。$r$, $r${"paperNumber": 54, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "53-54"}$r$::jsonb, $r$e324f72c261cbb17e105cef4d61def3626913d7b146344880a0a4c80b97807a3$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e324f72c261cbb17e105cef4d61def3626913d7b146344880a0a4c80b97807a3$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 55-57 題】
Graffiti has a long history, with the earliest examples being cave drawings thousands of years ago. The Ancient Romans and Greeks also carved names and protest messages on buildings. Modern graffiti emerged in Philadelphia in the early 1960s and reached New York by the late sixties. By the 1970s, it became widespread, with "taggers" writing their names or "tags" on buildings and subway trains. It was sometimes hard to see out of a subway car window, because the trains were completely covered in spray paintings known as "masterpieces."

In its early days, graffiti was associated with street gangs marking territory. Groups, called "crews," referred to their activity as "writing," while the term "graffiti" was popularized by The New York Times and Norman Mailer. Although galleries began acquiring graffiti as art in the 1970s, New York's mayor John Lindsay declared the first war on graffiti. By the 1980s it became much harder to write on subway trains without being caught, and instead many of the more established graffiti artists began using roofs of buildings or canvases.

The debate over graffiti as art or vandalism persists. New York councilor Peter Vallone said that graffiti done without permission is a crime, emphasizing, "Your freedom of expression ends where my property begins." However, Felix, of Berlin's Reclaim Your City, argues that artists are reclaiming cities for the public from advertisers, and that graffiti represents freedom and makes cities more vibrant.

Graffiti has also brought some artists to global fame. Jean-Michel Basquiat began as a graffiti artist in the 1970s before becoming a famous painter. Artists like Blek le Rat and Banksy have achieved international fame for their stencil-based works, often making political or humorous points. Banksy's pieces have even sold for over £100,000, showing that graffiti can be big business. Today, graffiti remains a mix of artistic expression, controversy, and commercial success.

What is the main idea of the article?$r$, $r$["The history of graffiti in different cultures.", "The evolution of graffiti from ancient times to modern art.", "The influence of street gangs on graffiti.", "The debate over public property laws in New York city."]$r$::jsonb, $r$["The evolution of graffiti from ancient times to modern art."]$r$::jsonb, $r$正確答案：(B)The evolution of graffiti from ancient times to modern art.。$r$, $r${"paperNumber": 55, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "55-57"}$r$::jsonb, $r$fbc264d3a9677ea024a9f552bd6b02fc268711504a8334e41c31f28452007d18$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fbc264d3a9677ea024a9f552bd6b02fc268711504a8334e41c31f28452007d18$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 55-57 題】
Graffiti has a long history, with the earliest examples being cave drawings thousands of years ago. The Ancient Romans and Greeks also carved names and protest messages on buildings. Modern graffiti emerged in Philadelphia in the early 1960s and reached New York by the late sixties. By the 1970s, it became widespread, with "taggers" writing their names or "tags" on buildings and subway trains. It was sometimes hard to see out of a subway car window, because the trains were completely covered in spray paintings known as "masterpieces."

In its early days, graffiti was associated with street gangs marking territory. Groups, called "crews," referred to their activity as "writing," while the term "graffiti" was popularized by The New York Times and Norman Mailer. Although galleries began acquiring graffiti as art in the 1970s, New York's mayor John Lindsay declared the first war on graffiti. By the 1980s it became much harder to write on subway trains without being caught, and instead many of the more established graffiti artists began using roofs of buildings or canvases.

The debate over graffiti as art or vandalism persists. New York councilor Peter Vallone said that graffiti done without permission is a crime, emphasizing, "Your freedom of expression ends where my property begins." However, Felix, of Berlin's Reclaim Your City, argues that artists are reclaiming cities for the public from advertisers, and that graffiti represents freedom and makes cities more vibrant.

Graffiti has also brought some artists to global fame. Jean-Michel Basquiat began as a graffiti artist in the 1970s before becoming a famous painter. Artists like Blek le Rat and Banksy have achieved international fame for their stencil-based works, often making political or humorous points. Banksy's pieces have even sold for over £100,000, showing that graffiti can be big business. Today, graffiti remains a mix of artistic expression, controversy, and commercial success.

Why does Felix of Reclaim Your City view graffiti as a positive influence on urban spaces?$r$, $r$["He believes it makes the city livelier and more energetic.", "He claims it generates income for local governments.", "He argues it helps street gangs settle conflicts peacefully.", "He states it prevents property damage by advertisers."]$r$::jsonb, $r$["He believes it makes the city livelier and more energetic."]$r$::jsonb, $r$正確答案：(A)He believes it makes the city livelier and more energetic.。$r$, $r${"paperNumber": 56, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "55-57"}$r$::jsonb, $r$f0603093c394a6895a153a492fa878539b0fe9c47b894936a26bf1e2e30a112c$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f0603093c394a6895a153a492fa878539b0fe9c47b894936a26bf1e2e30a112c$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 55-57 題】
Graffiti has a long history, with the earliest examples being cave drawings thousands of years ago. The Ancient Romans and Greeks also carved names and protest messages on buildings. Modern graffiti emerged in Philadelphia in the early 1960s and reached New York by the late sixties. By the 1970s, it became widespread, with "taggers" writing their names or "tags" on buildings and subway trains. It was sometimes hard to see out of a subway car window, because the trains were completely covered in spray paintings known as "masterpieces."

In its early days, graffiti was associated with street gangs marking territory. Groups, called "crews," referred to their activity as "writing," while the term "graffiti" was popularized by The New York Times and Norman Mailer. Although galleries began acquiring graffiti as art in the 1970s, New York's mayor John Lindsay declared the first war on graffiti. By the 1980s it became much harder to write on subway trains without being caught, and instead many of the more established graffiti artists began using roofs of buildings or canvases.

The debate over graffiti as art or vandalism persists. New York councilor Peter Vallone said that graffiti done without permission is a crime, emphasizing, "Your freedom of expression ends where my property begins." However, Felix, of Berlin's Reclaim Your City, argues that artists are reclaiming cities for the public from advertisers, and that graffiti represents freedom and makes cities more vibrant.

Graffiti has also brought some artists to global fame. Jean-Michel Basquiat began as a graffiti artist in the 1970s before becoming a famous painter. Artists like Blek le Rat and Banksy have achieved international fame for their stencil-based works, often making political or humorous points. Banksy's pieces have even sold for over £100,000, showing that graffiti can be big business. Today, graffiti remains a mix of artistic expression, controversy, and commercial success.

Which of the following statement is TRUE?$r$, $r$["People didn't start to carve drawings and messages on buildings until the ancient Greek and Roman times.", "During its early stages, Graffiti was linked to street gangs using it to mark on the areas under their control.", "By 1980s some graffiti artists painted on roofs of buildings or canvases because advertisements were no longer allowed on subway trains.", "The success of Blek le Rat and Banksy showed the evolution of graffiti from street art to vandalism."]$r$::jsonb, $r$["During its early stages, Graffiti was linked to street gangs using it to mark on the areas under their control."]$r$::jsonb, $r$正確答案：(B)During its early stages, Graffiti was linked to street gangs using it to mark on the areas under their control.。$r$, $r${"paperNumber": 57, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "55-57"}$r$::jsonb, $r$8091472e8f65d6a2cde11a63ba0bff4cb3ca1145ae7a427a16eab9705857a1b2$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8091472e8f65d6a2cde11a63ba0bff4cb3ca1145ae7a427a16eab9705857a1b2$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-59 題】
Generative AI tools, like ChatGPT, have made writing and idea-making faster and easier. These tools can write text, think of ideas, and assist with various tasks efficiently. However, to get the best results, you need to provide clear and well-structured prompts. A prompt is a question or instruction you give to the AI to help it understand what you need. Here are three key strategies to improve your prompts.

A. Use Examples (Shots)
a. In prompting, "shots" are examples you provide to guide the AI.
• Zero-shot prompts rely on the AI's general knowledge with no examples.
• One-shot prompts give a single example to make things clearer.
• Few-shot prompts include a few examples. This helps the AI better understand your expectations and produce more accurate results.
b. Example: List ten sports phrases, such as "playing hardball" or "knock it out of the park," and explain their meanings.

B. Provide Details
a. The more details you include, the better the AI can adjust its response. Add information like the purpose, audience, tone, or style you prefer. Whether you need bullet points, summaries, or paragraphs, clear details make a big difference.
b. Example: You are a Taipei local leading a walking tour for international tourists. Suggest five places to visit and write short, 100-word introductions showing their importance.

C. Learn from What You Like
a. If you admire a piece of writing, AI can study its style and structure to create similar work. This method, which is called "reverse engineering," saves time and makes sure the results match what you need.
b. Example: Study this paragraph and write a prompt to create similar work.

While AI is a powerful tool, it's important to review its results for correctness. Use these strategies to get the most from AI and improve your creative process!

Which of the following is an example of a "zero-shot" prompt?$r$, $r$["Give me some ideas for birthday party games, like \"pass the parcel.\"", "Recommend five good and affordable Italian restaurants in Taipei.", "List ten kinds of warm-ups, e.g., jumping jacks, star jumps, and leg stretches.", "Write a story about friendship. For example: \"Two friends help each other during tough times and learn the value of trust.\""]$r$::jsonb, $r$["Recommend five good and affordable Italian restaurants in Taipei."]$r$::jsonb, $r$正確答案：(B)Recommend five good and affordable Italian restaurants in Taipei.。$r$, $r${"paperNumber": 58, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "58-59"}$r$::jsonb, $r$e2791f8e6f6b5a469267c578adb9d96144ea34f7c7d02ec788621d63a152672c$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e2791f8e6f6b5a469267c578adb9d96144ea34f7c7d02ec788621d63a152672c$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 58-59 題】
Generative AI tools, like ChatGPT, have made writing and idea-making faster and easier. These tools can write text, think of ideas, and assist with various tasks efficiently. However, to get the best results, you need to provide clear and well-structured prompts. A prompt is a question or instruction you give to the AI to help it understand what you need. Here are three key strategies to improve your prompts.

A. Use Examples (Shots)
a. In prompting, "shots" are examples you provide to guide the AI.
• Zero-shot prompts rely on the AI's general knowledge with no examples.
• One-shot prompts give a single example to make things clearer.
• Few-shot prompts include a few examples. This helps the AI better understand your expectations and produce more accurate results.
b. Example: List ten sports phrases, such as "playing hardball" or "knock it out of the park," and explain their meanings.

B. Provide Details
a. The more details you include, the better the AI can adjust its response. Add information like the purpose, audience, tone, or style you prefer. Whether you need bullet points, summaries, or paragraphs, clear details make a big difference.
b. Example: You are a Taipei local leading a walking tour for international tourists. Suggest five places to visit and write short, 100-word introductions showing their importance.

C. Learn from What You Like
a. If you admire a piece of writing, AI can study its style and structure to create similar work. This method, which is called "reverse engineering," saves time and makes sure the results match what you need.
b. Example: Study this paragraph and write a prompt to create similar work.

While AI is a powerful tool, it's important to review its results for correctness. Use these strategies to get the most from AI and improve your creative process!

There are four ways to add more details to a prompt: a. Describe a situation. b. Describe the audience. c. Give the AI a role to play. d. State what you want to get. Match items a, b, c, and d with the blanks below and choose the answer with the right order: You are a high school history teacher ( ). You are writing for a group of high school students with no knowledge of World War I ( ). You need to give them a brief summary to set the scene ( ). Give the summary in the form of a story to engage them and inspire them to find out more ( ).$r$, $r$["c→b→a→d", "c→d→a→b", "a→c→b→d", "a→b→c→d"]$r$::jsonb, $r$["c→b→a→d"]$r$::jsonb, $r$正確答案：(A)c→b→a→d。$r$, $r${"paperNumber": 59, "paper": "明倫高中 113 學年度第 1 學期期末考 一年級英文科試題卷", "source": "minglun-113-1", "group": "58-59"}$r$::jsonb, $r$71ad5da35548bac00910a316349b57bc869a326df80d15ab6aad73402044b59c$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$71ad5da35548bac00910a316349b57bc869a326df80d15ab6aad73402044b59c$r$);

-- Q60 (multiple)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$multiple$r$, $r$【第 58-59 題】
Generative AI tools, like ChatGPT, have made writing and idea-making faster and easier. These tools can write text, think of ideas, and assist with various tasks efficiently. However, to get the best results, you need to provide clear and well-structured prompts. A prompt is a question or instruction you give to the AI to help it understand what you need. Here are three key strategies to improve your prompts.

A. Use Examples (Shots)
a. In prompting, "shots" are examples you provide to guide the AI.
• Zero-shot prompts rely on the AI's general knowledge with no examples.
• One-shot prompts give a single example to make things clearer.
• Few-shot prompts include a few examples. This helps the AI better understand your expectations and produce more accurate results.
b. Example: List ten sports phrases, such as "playing hardball" or "knock it out of the park," and explain their meanings.

B. Provide Details
a. The more details you include, the better the AI can adjust its response. Add information like the purpose, audience, tone, or style you prefer. Whether you need bullet points, summaries, or paragraphs, clear details make a big difference.
b. Example: You are a Taipei local leading a walking tour for international tourists. Suggest five places to visit and write short, 100-word introductions showing their importance.

C. Learn from What You Like
a. If you admire a piece of writing, AI can study its style and structure to create similar work. This method, which is called "reverse engineering," saves time and makes sure the results match what you need.
b. Example: Study this paragraph and write a prompt to create similar work.

While AI is a powerful tool, it's important to review its results for correctness. Use these strategies to get the most from AI and improve your creative process!

According to the passage, which TWO of the following statements are TRUE? （全對才給分）$r$, $r$["Generative AI tools are only useful for creative writing tasks.", "Generative AI tools can take the place of human creativity.", "The better our prompt, the better the result we can get from AI.", "Providing too much detail in a prompt can confuse the AI.", "AI uses \"reverse engineering\" method to rewrite a text in various styles."]$r$::jsonb, $r$["The better our prompt, the better the result we can get from AI.", "AI uses \"reverse engineering\" method to rewrite a text in various styles."]$r$::jsonb, $r$正確答案：(C)The better our prompt, the better the result we can get from AI.、(E)AI uses "reverse engineering" method to rewrite a text in various styles.。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "pickCount": 2}$r$::jsonb, $r$f6d0bbcb063ff44a53de71bece05dedc528bb29b5b76f8cd6a5f8c5499c4f11b$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f6d0bbcb063ff44a53de71bece05dedc528bb29b5b76f8cd6a5f8c5499c4f11b$r$);

-- Q61 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Include information like purpose, audience, tone, and style in your prompts, because the more ＿＿＿＿ your prompts are, the more accurate and useful responses the AI can create.
To get the best results from AI, it's important to review its answers carefully to make sure they are ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$正確答案：(1) detailed、specific、accurate；(2) correct。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "", "points": 0.5, "answers": ["detailed", "specific", "accurate"]}, {"hint": "", "points": 0.5, "answers": ["correct"]}]}$r$::jsonb, $r$5b4e1079cec20dad68da8ba699920418341f20bc24c24b7e0183eb6cf4d60913$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5b4e1079cec20dad68da8ba699920418341f20bc24c24b7e0183eb6cf4d60913$r$);

-- Spelling 1 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Standing on the stage with the prize in her hands was her moment of ＿＿＿＿, a reward for years of hard work.$r$, $r$[]$r$::jsonb, $r$["triumph"]$r$::jsonb, $r$正確答案：triumph。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "t___h", "points": 1, "answers": ["triumph"]}]}$r$::jsonb, $r$c3f70eb9b39aaf6d7f93729a542eefd635bdb53b173b4cb67df39e3837257b81$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c3f70eb9b39aaf6d7f93729a542eefd635bdb53b173b4cb67df39e3837257b81$r$);

-- Spelling 2 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$She screamed in ＿＿＿＿ as she saw the large snake slithering silently towards her.$r$, $r$[]$r$::jsonb, $r$["horror"]$r$::jsonb, $r$正確答案：horror。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "h___r", "points": 1, "answers": ["horror"]}]}$r$::jsonb, $r$9f884bc0fc7ecd9a98b46387c809b112578abf10dfd1b1ee620131d07d550f2f$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9f884bc0fc7ecd9a98b46387c809b112578abf10dfd1b1ee620131d07d550f2f$r$);

-- Spelling 3 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The experience of studying abroad was ＿＿＿＿ because it helped Alice improve her English and broaden her horizons.$r$, $r$[]$r$::jsonb, $r$["invaluable"]$r$::jsonb, $r$正確答案：invaluable。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "i___e", "points": 1, "answers": ["invaluable"]}]}$r$::jsonb, $r$8e07acc3dd01b72892b26fa3bbf36b76ef73806612bc7443822774cd975e728f$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8e07acc3dd01b72892b26fa3bbf36b76ef73806612bc7443822774cd975e728f$r$);

-- Spelling 4 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The earthquake ＿＿＿＿ the city, leaving many buildings in ruins and countless people homeless.$r$, $r$[]$r$::jsonb, $r$["destroyed"]$r$::jsonb, $r$正確答案：destroyed。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "d___yed", "points": 1, "answers": ["destroyed"]}]}$r$::jsonb, $r$3301628aa5e35d10528bd6b563ba16ecadb6950d832185958449c3cb62455b89$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3301628aa5e35d10528bd6b563ba16ecadb6950d832185958449c3cb62455b89$r$);

-- Spelling 5 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Her teacher's words of ＿＿＿＿ gave her the confidence to pursue her dreams despite the challenges.$r$, $r$[]$r$::jsonb, $r$["encouragement"]$r$::jsonb, $r$正確答案：encouragement。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "e___t", "points": 1, "answers": ["encouragement"]}]}$r$::jsonb, $r$37eb1f07682a90cb9e63c5d7db0b4873902f3f75677f93e107faaef77bb571a8$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$37eb1f07682a90cb9e63c5d7db0b4873902f3f75677f93e107faaef77bb571a8$r$);

-- Spelling 6 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The protest turned ＿＿＿＿ when people started throwing rocks at the police. Many people got hurt in the dangerous situation.$r$, $r$[]$r$::jsonb, $r$["violent"]$r$::jsonb, $r$正確答案：violent。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "v___t", "points": 1, "answers": ["violent"]}]}$r$::jsonb, $r$423a9e3e94a9cab0ead33e86864417b9945f301f67464934ef3ff2af7b3ed327$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$423a9e3e94a9cab0ead33e86864417b9945f301f67464934ef3ff2af7b3ed327$r$);

-- Spelling 7 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$With the right support and guidance, students can reach their full ＿＿＿＿ and achieve great success.$r$, $r$[]$r$::jsonb, $r$["potential"]$r$::jsonb, $r$正確答案：potential。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "p___l", "points": 1, "answers": ["potential"]}]}$r$::jsonb, $r$de9c2eae60b2e0ddc3c5c9c64b60bf4cd7c82a9fedf0f3d4d8b2ac27a5d351ec$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de9c2eae60b2e0ddc3c5c9c64b60bf4cd7c82a9fedf0f3d4d8b2ac27a5d351ec$r$);

-- Spelling 8 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$It takes a lot of ＿＿＿＿ to learn a new language, especially if it's very different from your native language.$r$, $r$[]$r$::jsonb, $r$["effort"]$r$::jsonb, $r$正確答案：effort。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "e___t", "points": 1, "answers": ["effort"]}]}$r$::jsonb, $r$ac2f4f333fa0ba0d3aad9fbfb750616f579d0d44c81aa6ed20d3aa6f1a5da0da$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ac2f4f333fa0ba0d3aad9fbfb750616f579d0d44c81aa6ed20d3aa6f1a5da0da$r$);

-- Spelling 9 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Human genes ＿＿＿＿ various physical traits, such as eye color, height, and facial features. In other words, how we look is often decided before we are born.$r$, $r$[]$r$::jsonb, $r$["determine"]$r$::jsonb, $r$正確答案：determine。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "d___ne", "points": 1, "answers": ["determine"]}]}$r$::jsonb, $r$c7dfbd507addaa8a5c002ddcd672676577d68ab57ea5e95f89c2180a19313a48$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c7dfbd507addaa8a5c002ddcd672676577d68ab57ea5e95f89c2180a19313a48$r$);

-- Spelling 10 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The book has beautiful ＿＿＿＿ effects, with stunning illustrations and photos.$r$, $r$[]$r$::jsonb, $r$["visual"]$r$::jsonb, $r$正確答案：visual。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "v___l", "points": 1, "answers": ["visual"]}]}$r$::jsonb, $r$97be15fd903b66c1ae9792e8563bf3a1745c90e48a41403d494833947df5b482$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$97be15fd903b66c1ae9792e8563bf3a1745c90e48a41403d494833947df5b482$r$);

-- Spelling 11 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Giving a speech may seem difficult at first, but it will become ＿＿＿＿ to you as you practice more.$r$, $r$[]$r$::jsonb, $r$["familiar"]$r$::jsonb, $r$正確答案：familiar。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "f___r", "points": 1, "answers": ["familiar"]}]}$r$::jsonb, $r$2dda99cd992ac8389b9f2fdd20bdac1d30cab5915e4e0c7738cd5f8baeaf9576$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2dda99cd992ac8389b9f2fdd20bdac1d30cab5915e4e0c7738cd5f8baeaf9576$r$);

-- Spelling 12 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Factories ＿＿＿＿ the air and water, because they could release harmful chemicals into the environment.$r$, $r$[]$r$::jsonb, $r$["pollute"]$r$::jsonb, $r$正確答案：pollute。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "p___e", "points": 1, "answers": ["pollute"]}]}$r$::jsonb, $r$7a6fc1879f77889fc58a69ef271402382da6b224d3e4c76419f74b19c3213864$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7a6fc1879f77889fc58a69ef271402382da6b224d3e4c76419f74b19c3213864$r$);

-- Spelling 13 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The top of Taipei 101 was ＿＿＿＿ from miles away, especially on clear days.$r$, $r$[]$r$::jsonb, $r$["visible"]$r$::jsonb, $r$正確答案：visible。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "v___e", "points": 1, "answers": ["visible"]}]}$r$::jsonb, $r$5ca60ce62f74b6cae176bb5a3c7544f8b6fd81e4dbfa47a4c783a0db956bedd7$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5ca60ce62f74b6cae176bb5a3c7544f8b6fd81e4dbfa47a4c783a0db956bedd7$r$);

-- Spelling 14 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Thanks to the Internet, it becomes much easier for people to make online ＿＿＿＿ anytime and anywhere.$r$, $r$[]$r$::jsonb, $r$["purchases"]$r$::jsonb, $r$正確答案：purchases。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "p___es", "points": 1, "answers": ["purchases"]}]}$r$::jsonb, $r$7a87cdc63a3ee222eea29e38d7a3ca61f8dde030110cd636e78fa09c0b40e322$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7a87cdc63a3ee222eea29e38d7a3ca61f8dde030110cd636e78fa09c0b40e322$r$);

-- Spelling 15 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Living in a city with excellent public transportation gives students a great ＿＿＿＿ when commuting to school.$r$, $r$[]$r$::jsonb, $r$["advantage"]$r$::jsonb, $r$正確答案：advantage。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "a___e", "points": 1, "answers": ["advantage"]}]}$r$::jsonb, $r$94a0f0527fcc48f31b68c9524a26a2fd662158be25ba7e95ccd45b2a7b03afcb$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$94a0f0527fcc48f31b68c9524a26a2fd662158be25ba7e95ccd45b2a7b03afcb$r$);

-- Spelling 16 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The company organized a charity event to raise ＿＿＿＿ of environmental issues.$r$, $r$[]$r$::jsonb, $r$["awareness"]$r$::jsonb, $r$正確答案：awareness。$r$, $r${"paperNumber": "113-1", "paper": "English Final", "blanks": [{"hint": "a___s", "points": 1, "answers": ["awareness"]}]}$r$::jsonb, $r$c53e6b5f8e556300a2d76c44b8d79d3bd8cb35b82bcace0fc900a9fb9e9bc189$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c53e6b5f8e556300a2d76c44b8d79d3bd8cb35b82bcace0fc900a9fb9e9bc189$r$);

-- Translation 1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$人們在便利商店待得越久，他們越有可能買額外的零食或飲料。(請用 The..., the... 句型）
The longer people stay in a convenience store, ____________.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$The longer people stay in a convenience store, the more likely they are to buy extra snacks or drinks.$r$, $r${"paperNumber": "113-1", "paper": "English Final", "referenceAnswer": "The longer people stay in a convenience store, the more likely they are to buy extra snacks or drinks.", "maxPoints": 4}$r$::jsonb, $r$980e646014c656a95ce5f890a0f8bfda5b8a4156ffaeccb8bd59178427855fc6$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$980e646014c656a95ce5f890a0f8bfda5b8a4156ffaeccb8bd59178427855fc6$r$);

-- Translation 2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版第一冊 U7-U9；4U 十二月號雜誌選文五篇＋單字書 Ch.7, 9$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 0, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$translation$r$, $r$Linda試著要擺脫壞的讀書習慣，思考該做些什麼。(請用 S+V, Ving/Vp.p.... 句型）
____________.$r$, $r$[]$r$::jsonb, $r$[]$r$::jsonb, $r$Linda tried to get rid of the bad studying habit, thinking about what to do.$r$, $r${"paperNumber": "113-1", "paper": "English Final", "referenceAnswer": "Linda tried to get rid of the bad studying habit, thinking about what to do.", "maxPoints": 4}$r$::jsonb, $r$e21c3c50239e7871b09282e77bdb68667dd52dcee2e3a211b6854879f820805d$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e21c3c50239e7871b09282e77bdb68667dd52dcee2e3a211b6854879f820805d$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8fdbe17d50052ccdee1853e2440307729511883c8cdd6cd2616a17b9346da789$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b27dfa36576a3518e796c8866b95ff842044b32fd675a9b8bd6008b73f3a201c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$14eeed90571f255d631d8a7fa74ecc72974845c6b63d45d51f763ab3aea84040$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6bba08c20c4e256c052e6ce071b7cb65d26dfaf6a0f9cf53c2d3148744d577f8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$983dbdd780fa8a500c80ee7a6950fd66230a2f047ac3eec0237e93623239551b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ae84a3a356c4898873204c5d65082435649cd7fa34af3c0c2c21dc14816878e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b4725ff05c36da7abe15eba451cbd79e406d1b5b1f70b40f2273ad2b5c75679f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4b917d6125016122d5f2af410cbeed6dd73773a1a1e15964edeb84e8ec762939$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$95ff3fe87a073b62f5c4b9e2227369c1594a98d2c556888a46337a61a2deac0f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cd5c04d38e1bd335d36edc2b3e394f5de917291355ed3615451ed69833dfd926$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$57f85f744b0cea6312145a0e34736ff926d051db78b09128234f8649e1688e45$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c9df048d3c51bd4bb3729f78b98f9e45b7d8e5c11679aa8f5bc6102faf133882$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4a12056d63cefd66c4179ab0f9ab98353991eaaea088008077c1a257a6524183$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dccc370edd38d30de8dfe0331db201e87d1f471bd96454c50b32c560332cc867$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7fcb63352d4c9c1ff776b546ced26cb8748d92bb05a7a47d5c22d8de48033188$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c32c5ae630f402479d9eafd0fa89e9a21460d98e6889eabf456e8c99daf3da3d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$19e8ca81fd0a53e1cff9551c2ab49745104ba62d102e194ab38fb50f8d4eacc2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ce4cfb7041a9a134e27885db93ea4cc1d7f8061ded0dc97283c16948adb4b48$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4614954e328a076249dbc6db85ae0959162774ab43968db225d6f6755d7a4e5e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5fccaae10eb35940ae159a013d91a66a088e38fa43bed2725a0df71109062f61$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$83b465e2c44ed5e4d4d1e7cffc951b271b8cbd9b60d24cbd1f2d701f6c4af9ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d4f650ce14ef407c1e9934a697256b05172d5a444b1f5d15ac370a9de401856d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cd8ad44663a926084bbb573f2cfa21cc1269a7c30eadee6d43390365e60ad569$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$177764ceebb25ef263b9cbbd3ed84de6349d66c51d491ba737a62c4a6cdfbdee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0940dc60789a11def61cd86e84ea519fb6f0270bfd03cb9f3289a06940c3415b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f3a1e85dcd33b2e14b45517baa0174ba1aec1afa4d83b63bf409e00e031ed38$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a71f88b00de8cf1a9b61ccae51f850ecfc6bbc0aaba9dffd3f298394384bb91e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3d672ce6459eba55e19e3c7ed3b1d8b460eb4bf6d3637eaffdd2ee3707e3ae67$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a5cb0df65ac160e494b702f37f5384a00feaa9d88a5d326d2829984aba5f8d4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9633a998bdd05b0b7c9880097ebd40717740a78ed2d4aff35f8e115b9c4d1015$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a0e00ca878f1eb6a3b73bc0510c172a9a6537be932ec0f7b5822f154f4ef2ead$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a29d4579e1f236e3064a3914d50af8c7b91f8b45a62603099858c64035b876d2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d710c275524d19010ebf127a7478936c55ed590e1ad73394685a2d20fe4b8044$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$544b0c6721bd68b3a16b3ad0c08750056c425a1d5a7d3ca647df71f77aeee9af$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$56fe57290937b53a360c6ea1d59bdb74502829158221778a52ea80ca142c98b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$823a026b02980884e822558cda9d819291c8d479c4408ba39fe7c842a017f24f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b31bfb8834ed780b1aff1c3bcbc6ef7de8e4e1ed611acc40bfea59214060622e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dfb7ec1ad0d52d3843924978227af09acb0cd3e0aaf215d2795de914cf2a30c8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4784fe4a28b9a187d0370435e5702eedd7c433c272785429aa8c3b2e8af1e786$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$460e075b4473f354b8fda976aaad4ea2b3507ab5313000b41ae8efc10007714f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d7cd1243686289c5bb53e5c51aa189b27937c256407ff274a4e6f9be319e7796$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$47fdc54eb983cff9099ca5f7041d601551071cae4e5c261666bebc41f90de33f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$06b6b39a4225348482aba92134017d247a75691618d9f9c123060d9cf1e5bcd9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a087a87d02eee40be4c3509ae00825e2b16a3326568166dd98de331836babed6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ef94fde69055eaf0960ba24bce6e2e2ff60baed359b7ada888170fa44d9c16e9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$12d8e2dc227a782f860cb199e58bcba7bac3e7368c907a83d1249aee8097ab54$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67a4eedfecc06e46850709e3ba9aca56844197efa8c99f1c604386dbb9917066$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7664e1bc25e7f459de59686829c0814a469b35582335d5cbfbb34d0933f78416$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7e98546d98695624b2441bb5987ac5f0092594dfa35ba64c4efa62e99a566150$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$09758ef64f38b1c50a5bb5af8d09b61f0f385d28f8593863faefd34b5d505569$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eefa1f624a1ccb5fe0bf5abce9149abc26fe2df7650c7af7fadec7b559b1f58a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$200490a101b5b7e296afdcd665e64c8abf00596ca9b715ff635ac6b7f0319c10$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f85b7b961ee572eb285f8917378a9c74444b33913b0dcae08a17a7ee3495f7ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e324f72c261cbb17e105cef4d61def3626913d7b146344880a0a4c80b97807a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fbc264d3a9677ea024a9f552bd6b02fc268711504a8334e41c31f28452007d18$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f0603093c394a6895a153a492fa878539b0fe9c47b894936a26bf1e2e30a112c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8091472e8f65d6a2cde11a63ba0bff4cb3ca1145ae7a427a16eab9705857a1b2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e2791f8e6f6b5a469267c578adb9d96144ea34f7c7d02ec788621d63a152672c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$71ad5da35548bac00910a316349b57bc869a326df80d15ab6aad73402044b59c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f6d0bbcb063ff44a53de71bece05dedc528bb29b5b76f8cd6a5f8c5499c4f11b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5b4e1079cec20dad68da8ba699920418341f20bc24c24b7e0183eb6cf4d60913$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c3f70eb9b39aaf6d7f93729a542eefd635bdb53b173b4cb67df39e3837257b81$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9f884bc0fc7ecd9a98b46387c809b112578abf10dfd1b1ee620131d07d550f2f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8e07acc3dd01b72892b26fa3bbf36b76ef73806612bc7443822774cd975e728f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3301628aa5e35d10528bd6b563ba16ecadb6950d832185958449c3cb62455b89$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$37eb1f07682a90cb9e63c5d7db0b4873902f3f75677f93e107faaef77bb571a8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$423a9e3e94a9cab0ead33e86864417b9945f301f67464934ef3ff2af7b3ed327$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de9c2eae60b2e0ddc3c5c9c64b60bf4cd7c82a9fedf0f3d4d8b2ac27a5d351ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ac2f4f333fa0ba0d3aad9fbfb750616f579d0d44c81aa6ed20d3aa6f1a5da0da$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c7dfbd507addaa8a5c002ddcd672676577d68ab57ea5e95f89c2180a19313a48$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$97be15fd903b66c1ae9792e8563bf3a1745c90e48a41403d494833947df5b482$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2dda99cd992ac8389b9f2fdd20bdac1d30cab5915e4e0c7738cd5f8baeaf9576$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7a6fc1879f77889fc58a69ef271402382da6b224d3e4c76419f74b19c3213864$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5ca60ce62f74b6cae176bb5a3c7544f8b6fd81e4dbfa47a4c783a0db956bedd7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7a87cdc63a3ee222eea29e38d7a3ca61f8dde030110cd636e78fa09c0b40e322$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$94a0f0527fcc48f31b68c9524a26a2fd662158be25ba7e95ccd45b2a7b03afcb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c53e6b5f8e556300a2d76c44b8d79d3bd8cb35b82bcace0fc900a9fb9e9bc189$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$980e646014c656a95ce5f890a0f8bfda5b8a4156ffaeccb8bd59178427855fc6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$298f7d8b-a7c2-4e40-9ec8-b3a79990bf06$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:2b30d9f4-3960-4f62-ad9f-cb1381aacd48", "source": "minglun-113-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e21c3c50239e7871b09282e77bdb68667dd52dcee2e3a211b6854879f820805d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8fdbe17d50052ccdee1853e2440307729511883c8cdd6cd2616a17b9346da789$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b27dfa36576a3518e796c8866b95ff842044b32fd675a9b8bd6008b73f3a201c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$14eeed90571f255d631d8a7fa74ecc72974845c6b63d45d51f763ab3aea84040$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6bba08c20c4e256c052e6ce071b7cb65d26dfaf6a0f9cf53c2d3148744d577f8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$983dbdd780fa8a500c80ee7a6950fd66230a2f047ac3eec0237e93623239551b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ae84a3a356c4898873204c5d65082435649cd7fa34af3c0c2c21dc14816878e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b4725ff05c36da7abe15eba451cbd79e406d1b5b1f70b40f2273ad2b5c75679f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4b917d6125016122d5f2af410cbeed6dd73773a1a1e15964edeb84e8ec762939$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$95ff3fe87a073b62f5c4b9e2227369c1594a98d2c556888a46337a61a2deac0f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cd5c04d38e1bd335d36edc2b3e394f5de917291355ed3615451ed69833dfd926$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$57f85f744b0cea6312145a0e34736ff926d051db78b09128234f8649e1688e45$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c9df048d3c51bd4bb3729f78b98f9e45b7d8e5c11679aa8f5bc6102faf133882$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4a12056d63cefd66c4179ab0f9ab98353991eaaea088008077c1a257a6524183$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dccc370edd38d30de8dfe0331db201e87d1f471bd96454c50b32c560332cc867$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7fcb63352d4c9c1ff776b546ced26cb8748d92bb05a7a47d5c22d8de48033188$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c32c5ae630f402479d9eafd0fa89e9a21460d98e6889eabf456e8c99daf3da3d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$19e8ca81fd0a53e1cff9551c2ab49745104ba62d102e194ab38fb50f8d4eacc2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ce4cfb7041a9a134e27885db93ea4cc1d7f8061ded0dc97283c16948adb4b48$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4614954e328a076249dbc6db85ae0959162774ab43968db225d6f6755d7a4e5e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5fccaae10eb35940ae159a013d91a66a088e38fa43bed2725a0df71109062f61$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$83b465e2c44ed5e4d4d1e7cffc951b271b8cbd9b60d24cbd1f2d701f6c4af9ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d4f650ce14ef407c1e9934a697256b05172d5a444b1f5d15ac370a9de401856d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cd8ad44663a926084bbb573f2cfa21cc1269a7c30eadee6d43390365e60ad569$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$177764ceebb25ef263b9cbbd3ed84de6349d66c51d491ba737a62c4a6cdfbdee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0940dc60789a11def61cd86e84ea519fb6f0270bfd03cb9f3289a06940c3415b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f3a1e85dcd33b2e14b45517baa0174ba1aec1afa4d83b63bf409e00e031ed38$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a71f88b00de8cf1a9b61ccae51f850ecfc6bbc0aaba9dffd3f298394384bb91e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3d672ce6459eba55e19e3c7ed3b1d8b460eb4bf6d3637eaffdd2ee3707e3ae67$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a5cb0df65ac160e494b702f37f5384a00feaa9d88a5d326d2829984aba5f8d4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9633a998bdd05b0b7c9880097ebd40717740a78ed2d4aff35f8e115b9c4d1015$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a0e00ca878f1eb6a3b73bc0510c172a9a6537be932ec0f7b5822f154f4ef2ead$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a29d4579e1f236e3064a3914d50af8c7b91f8b45a62603099858c64035b876d2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d710c275524d19010ebf127a7478936c55ed590e1ad73394685a2d20fe4b8044$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$544b0c6721bd68b3a16b3ad0c08750056c425a1d5a7d3ca647df71f77aeee9af$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$56fe57290937b53a360c6ea1d59bdb74502829158221778a52ea80ca142c98b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$823a026b02980884e822558cda9d819291c8d479c4408ba39fe7c842a017f24f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b31bfb8834ed780b1aff1c3bcbc6ef7de8e4e1ed611acc40bfea59214060622e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dfb7ec1ad0d52d3843924978227af09acb0cd3e0aaf215d2795de914cf2a30c8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4784fe4a28b9a187d0370435e5702eedd7c433c272785429aa8c3b2e8af1e786$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$460e075b4473f354b8fda976aaad4ea2b3507ab5313000b41ae8efc10007714f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d7cd1243686289c5bb53e5c51aa189b27937c256407ff274a4e6f9be319e7796$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$47fdc54eb983cff9099ca5f7041d601551071cae4e5c261666bebc41f90de33f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$06b6b39a4225348482aba92134017d247a75691618d9f9c123060d9cf1e5bcd9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a087a87d02eee40be4c3509ae00825e2b16a3326568166dd98de331836babed6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ef94fde69055eaf0960ba24bce6e2e2ff60baed359b7ada888170fa44d9c16e9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$12d8e2dc227a782f860cb199e58bcba7bac3e7368c907a83d1249aee8097ab54$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67a4eedfecc06e46850709e3ba9aca56844197efa8c99f1c604386dbb9917066$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7664e1bc25e7f459de59686829c0814a469b35582335d5cbfbb34d0933f78416$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7e98546d98695624b2441bb5987ac5f0092594dfa35ba64c4efa62e99a566150$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$09758ef64f38b1c50a5bb5af8d09b61f0f385d28f8593863faefd34b5d505569$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eefa1f624a1ccb5fe0bf5abce9149abc26fe2df7650c7af7fadec7b559b1f58a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$200490a101b5b7e296afdcd665e64c8abf00596ca9b715ff635ac6b7f0319c10$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f85b7b961ee572eb285f8917378a9c74444b33913b0dcae08a17a7ee3495f7ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e324f72c261cbb17e105cef4d61def3626913d7b146344880a0a4c80b97807a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fbc264d3a9677ea024a9f552bd6b02fc268711504a8334e41c31f28452007d18$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f0603093c394a6895a153a492fa878539b0fe9c47b894936a26bf1e2e30a112c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8091472e8f65d6a2cde11a63ba0bff4cb3ca1145ae7a427a16eab9705857a1b2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e2791f8e6f6b5a469267c578adb9d96144ea34f7c7d02ec788621d63a152672c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$71ad5da35548bac00910a316349b57bc869a326df80d15ab6aad73402044b59c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f6d0bbcb063ff44a53de71bece05dedc528bb29b5b76f8cd6a5f8c5499c4f11b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5b4e1079cec20dad68da8ba699920418341f20bc24c24b7e0183eb6cf4d60913$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-1", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c3f70eb9b39aaf6d7f93729a542eefd635bdb53b173b4cb67df39e3837257b81$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-2", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9f884bc0fc7ecd9a98b46387c809b112578abf10dfd1b1ee620131d07d550f2f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-3", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8e07acc3dd01b72892b26fa3bbf36b76ef73806612bc7443822774cd975e728f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-4", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3301628aa5e35d10528bd6b563ba16ecadb6950d832185958449c3cb62455b89$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-5", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$37eb1f07682a90cb9e63c5d7db0b4873902f3f75677f93e107faaef77bb571a8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-6", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$423a9e3e94a9cab0ead33e86864417b9945f301f67464934ef3ff2af7b3ed327$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-7", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de9c2eae60b2e0ddc3c5c9c64b60bf4cd7c82a9fedf0f3d4d8b2ac27a5d351ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-8", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ac2f4f333fa0ba0d3aad9fbfb750616f579d0d44c81aa6ed20d3aa6f1a5da0da$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-9", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c7dfbd507addaa8a5c002ddcd672676577d68ab57ea5e95f89c2180a19313a48$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-10", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$97be15fd903b66c1ae9792e8563bf3a1745c90e48a41403d494833947df5b482$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-11", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2dda99cd992ac8389b9f2fdd20bdac1d30cab5915e4e0c7738cd5f8baeaf9576$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-12", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7a6fc1879f77889fc58a69ef271402382da6b224d3e4c76419f74b19c3213864$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-13", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5ca60ce62f74b6cae176bb5a3c7544f8b6fd81e4dbfa47a4c783a0db956bedd7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-14", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7a87cdc63a3ee222eea29e38d7a3ca61f8dde030110cd636e78fa09c0b40e322$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-15", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$94a0f0527fcc48f31b68c9524a26a2fd662158be25ba7e95ccd45b2a7b03afcb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "spelling-16", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c53e6b5f8e556300a2d76c44b8d79d3bd8cb35b82bcace0fc900a9fb9e9bc189$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "translation-1", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$980e646014c656a95ce5f890a0f8bfda5b8a4156ffaeccb8bd59178427855fc6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文$r$, $r${"paperNumber": "translation-2", "source": "minglun-113-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e21c3c50239e7871b09282e77bdb68667dd52dcee2e3a211b6854879f820805d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
