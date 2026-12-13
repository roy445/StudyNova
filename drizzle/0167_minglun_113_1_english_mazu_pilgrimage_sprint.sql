-- 明倫高中 113-1 期末考 英文（二年級）：88 題（60 單選 + 28 填空），段考衝刺題庫。
-- Source: Wei's own paper (明倫高中 113 學年度第 1 學期期末考 二年級英文科
-- 試題卷，適用班級 全高二，考試範圍 龍騰版課本 L7-L9、全冊 Sentence Patterns &
-- Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周
-- （Dec. 16~Jan. 20），共 6 頁試題 + 答案卷 p7 + 空白 p8 + 答案表 p9）。
-- 題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目；
-- 答案取自試卷第 9 頁 Answer Sheet（已逐題核對：60 題答案字母皆對應其選項，
-- 無不符）。解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高二 上學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次). This replaces the earlier
-- "one meaningful English name" rule; the old title "Mazu Pilgrimage" is retired.
-- The Mazu pilgrimage cloze (Q31-40) is the paper's largest single-topic block
-- (10 questions), and the folk-religion reading passage (Q69-72) is on the same
-- theme. School/year/scope live only in this header comment and in question
-- metadata (provenance), never in the title.
--
-- SEMESTER: this paper is 第1學期 (上學期, first semester) per its header;
-- stored as formalScope.semester = 1 (pivot decision 2026-12-12: semester
-- lives in formal_scope jsonb, 1/2, no migration needed; the question bank
-- grade → semester → entries split reads it from there). Also recorded in
-- the working notes (transcription.md + JSON metadata).
--
-- SCORE: raw count only. 1 point per auto-scored question (single + fill), target 88.
-- The timed-attempt endpoint scores `points` per correct answer (total 88).
-- No translation in this paper; nothing is AI-judged.
-- The paper's own percentages (Part I 80% + Part II 12% = 92% as printed)
-- do not map to uniform integer points per question, so no percentage
-- conversion is attempted. Nothing converts to any other scale, no band /
-- TOEIC / 學測 conversion, no fake content.
--
-- Q76 IMAGE: the paper's DPIC murder-rate bar chart (1990-2020, Death Penalty
-- vs No Death Penalty states) is NOT in the repo. Q76 metadata.images points at
-- /english-mazu-q76-chart.png (Wei uploads the file to public/; the <img>
-- hides silently until it exists). Q76's options are text descriptions of the
-- chart, so the question is answerable from the options + passage, but the
-- chart is needed to verify option (D) against the data.
-- Q65-68 (Discourse Structure) have FIVE options (A-E) on the paper; the
-- options array holds all five, answer is the keyed one.
--
-- CLOZE / GROUPED STEMS: the paper prints no separate question sentence for
-- cloze / passage-completion / discourse blanks — the blank sits in the
-- passage. Each such question's stem is the verbatim sentence containing its
-- blank (for discourse, the two verbatim sentences around the blank), so the
-- stem is distinct per question (fingerprints must be unique) and no wording
-- is invented. The full group passage is prefixed as 【第 X-Y 題】 like 0163.
-- Where one printed sentence holds two or three blanks (Q23/24/25, Q29/30,
-- Q31/32, Q37/38), the first blank's stem is the full sentence and each later
-- blank's stem is the verbatim clause starting at that blank (0165 precedent:
-- 112-1 Q11/Q12, Q32/Q33). Where one question has two blanks (Q42, Q45, Q48),
-- both blanks carry that question's number (1111-g2 precedent: Q20, Q27, Q46).
--
-- PAPER WORDING KEPT VERBATIM (flagged, not corrected): Q15(C) "how they think
-- up" (no object, as printed); Q20(D) "going to far" (paper's spelling); Q31/Q32
-- passage "world existing heritage"; Q11-20 passage "drift toward to their right";
-- Q69-72 passage "politics. political candidates" (lowercase p after the period);
-- Q73-76 passage "has consistently resisted to bring it back"; Q70(C) repeats
-- "in China" twice. Part II Q6 prints "for his wor" (missing k) — kept verbatim
-- in transcribed-other.json with a flag.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper index 0-87 in paper order (Q1-Q76, then Part II Vocabulary
-- 1-12). N = n-1 for Q1-Q76, so Q49-Q64 sit at 48-63 and Q65-Q76 at 64-75;
-- Part II spelling sits at 76-87. now() is constant inside one transaction,
-- so without the offset all 88 rows would tie and ORDER BY created_at (the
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
-- COUNT RECONCILIATION (verified against the scanned paper, pp.1-6 + key p9):
--   Q1-10 Vocabulary: 10; Q11-40 Cloze: 30 (11-20 body language 10, 21-30
--   elephant riding 10, 31-40 Mazu pilgrimage 10); Q41-48 Sentence Pattern &
--   Usage: 8; Q65-68 Discourse Structure: 4 (badminton); Q69-72 Reading
--   Comprehension: 4 (folk religion); Q73-76 Integrated Questions: 4 (death
--   penalty, incl. Q76 chart). Q49-64 blank-filling: 16 (cookies 6, Yamal 4,
--   numbers 3, sedentary 3); Part II Vocabulary fill-in spelling: 12.
--   Each Q49-64 blank-filling question carries metadata.wordBank (the
--   group's printed option list, display only; Wei 2026-12-12).
--   TOTAL in this SQL: 88 questions (60 single + 28 fill), 1 hub, 1 bank.
--
-- ANSWER-KEY COVERAGE: all 60 letters read from the paper's p.9 Answer Sheet
-- KEY table; none guessed. Cross-check (this generator, fail-loud): every answer
-- letter exists in that question's options. Semantic spot-checks pass: e.g.
-- Q18 B (track, as printed), Q28 C (did, subjunctive after "high time"),
-- Q38 A (never ... do their passion fade), Q65 D (Paris 2024 Lee Yang / Wang
-- Chi-lin gold), Q70 A (NOT TRUE: folk religion's influence exceeds 34%+33%),
-- Q76 D (chart: death-penalty bars higher most years 1990-2020).
-- LOW-CONFIDENCE ANSWERS: none.
-- FILL QUESTIONS ADDED 2026-12-12 (finalize; format doc
-- ~/workspace/proactivity/english-question-types-format.md, type "fill",
-- 1 pt each): Q49-64 blank-filling, shared option banks (49 E keep track of,
-- 50 AD considerable, 51 AB other than, 52 A banner, 53 AC practice, 54 B be;
-- 55 B famed, 56 D ever, 57 A alike, 58 C legends; 59 A ranging, 60 D notion,
-- 61 B pronunciation; 62 C denies, 63 A regulate, 64 B chronic). Stem = the
-- group passage with ONLY that question's __NN__ marker replaced by 4x U+FF3F
-- (other markers stay, so each stem has exactly one blank and stays unique),
-- prefixed 【第 X-Y 題】 like the grouped singles; hint ""; answer = [key text].
-- Part II Vocabulary fill-in 1-12 (automatically, emerge, highlight, interpret,
-- adequate, enthusiasm, throng, complex, circumstances, undoubtedly, initial,
-- operate): stem = sentence with the letter hint replaced by 4x U+FF3F, hint
-- kept in metadata.blanks[0].hint; answer = [word]. Nothing held: no
-- multi-select, no translation, no matching / bonus items in this paper.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$高二 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:3471c748-5f45-4333-b6e8-548f269ace66$r$, $r$exam$r$, $r${"examHubId": "3471c748-5f45-4333-b6e8-548f269ace66"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:3471c748-5f45-4333-b6e8-548f269ace66$r$);

-- Exam hub (published, any school, grade 2, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$3471c748-5f45-4333-b6e8-548f269ace66$r$::uuid, $r$高二 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 2, $r$期末考$r$, 88, NULL, NULL, $r$published$r$, $r$高二 上學期 第三次段考：60 題單選題 + 28 題填空題，每題 1 分，滿分 88 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "subject": "英文", "examNumber": "期末考", "chapters": ["龍騰版課本 L7-L9", "全冊 Sentence Patterns & Language in Use", "Review 3", "A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 5280, "semester": 1}$r$::jsonb, $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$3471c748-5f45-4333-b6e8-548f269ace66$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$When going on a date, I prefer to ___ the bill instead of having the other person pay all of the food and drinks.$r$, $r$["split", "excel", "embed", "drape"]$r$::jsonb, $r$"split"$r$::jsonb, $r$正確答案：(A)split。$r$, $r${"paperNumber": 1, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$7dddcf510ba60be62fcc6db114e85c4e2f6c555fcd4a0db9d157e1df0837394b$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7dddcf510ba60be62fcc6db114e85c4e2f6c555fcd4a0db9d157e1df0837394b$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$More and more young people are getting addicted to the temporary excitement and satisfaction from the ___ world in gaming.$r$, $r$["chronic", "virtual", "scented", "mischievous"]$r$::jsonb, $r$"virtual"$r$::jsonb, $r$正確答案：(B)virtual。$r$, $r${"paperNumber": 2, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$455703067342e0493c950ed98783e6d01293736aa72b4ccb4b81b6655efdbeb0$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$455703067342e0493c950ed98783e6d01293736aa72b4ccb4b81b6655efdbeb0$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The government is set to ___ a new law that restricts the loan people can apply with a bank in hopes of inhibiting soaring housing prices.$r$, $r$["decorate", "minimize", "implement", "predict"]$r$::jsonb, $r$"implement"$r$::jsonb, $r$正確答案：(C)implement。$r$, $r${"paperNumber": 3, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$c285fa729bf9275d4861378c66cc1ae636016f41807157bd443e851aee79e962$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c285fa729bf9275d4861378c66cc1ae636016f41807157bd443e851aee79e962$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The dying father passed the ___ to his daughter, hoping she could follow in his footsteps and take over the catering business that he had run for decades.$r$, $r$["impact", "content", "theme", "torch"]$r$::jsonb, $r$"torch"$r$::jsonb, $r$正確答案：(D)torch。$r$, $r${"paperNumber": 4, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$2254983a96b9dedfd05365b2c41772cc906bd06721bf7523a783fdb49d84cc83$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2254983a96b9dedfd05365b2c41772cc906bd06721bf7523a783fdb49d84cc83$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The ___ option from our restaurant is the chicken soup stewed with Chinese jujube and cashew. You can't miss it when you visit; it is a must-try.$r$, $r$["alternate", "signature", "elegant", "folkloric"]$r$::jsonb, $r$"signature"$r$::jsonb, $r$正確答案：(B)signature。$r$, $r${"paperNumber": 5, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$d4b9fa5922fb1b6dfa40f1cdeb3b135e54c6e52215e8d3c89abdd3b85f32746b$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d4b9fa5922fb1b6dfa40f1cdeb3b135e54c6e52215e8d3c89abdd3b85f32746b$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$A recent ___ in pandemic flu has caused concerns among parents who have kids under the age of two.$r$, $r$["campaign", "surge", "fatigue", "reunion"]$r$::jsonb, $r$"surge"$r$::jsonb, $r$正確答案：(B)surge。$r$, $r${"paperNumber": 6, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$1edb2d7dfd2f552b44468cae8205e84623a809d852d7d01e880eb04971b95dad$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1edb2d7dfd2f552b44468cae8205e84623a809d852d7d01e880eb04971b95dad$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Our job allows for a/an ___ schedule. You can work whenever it is convenient for you in the comfort of your own home.$r$, $r$["prolonged", "disturbing", "extensive", "flexible"]$r$::jsonb, $r$"flexible"$r$::jsonb, $r$正確答案：(D)flexible。$r$, $r${"paperNumber": 7, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$e57a5198a4b56122ff1f616b050df79e8ba2aa806474a8713d0f4fb27324c512$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e57a5198a4b56122ff1f616b050df79e8ba2aa806474a8713d0f4fb27324c512$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The highly revered politician was forced to step down as he was ___ in sexual scandals that include minors.$r$, $r$["involved", "deserved", "perceived", "tolerated"]$r$::jsonb, $r$"involved"$r$::jsonb, $r$正確答案：(A)involved。$r$, $r${"paperNumber": 8, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$4e61dc640c65d1d01406fb4c616b504bea8151957b06776b6ec502d7f81efd57$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4e61dc640c65d1d01406fb4c616b504bea8151957b06776b6ec502d7f81efd57$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$At the meeting, the manager proposed a ___ solution to the current financial crisis though it was faced with harsh criticism from the CEO.$r$, $r$["exploited", "valid", "revengeful", "fatal"]$r$::jsonb, $r$"valid"$r$::jsonb, $r$正確答案：(B)valid。$r$, $r${"paperNumber": 9, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$accfc33abe2b567b3c0a96255aa150a907f78c7210c616372021ba33b48b55a9$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$accfc33abe2b567b3c0a96255aa150a907f78c7210c616372021ba33b48b55a9$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$I spent most of my money in the first week and ___ had very little to eat by the end of the month.$r$, $r$["consecutively", "extensively", "consequently", "fabulously"]$r$::jsonb, $r$"consequently"$r$::jsonb, $r$正確答案：(C)consequently。$r$, $r${"paperNumber": 10, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$c69a4f66fb1c6e7f0d23ff918f1bd7b8506223d802d0ff09c6e83f9900496b6c$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c69a4f66fb1c6e7f0d23ff918f1bd7b8506223d802d0ff09c6e83f9900496b6c$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication.$r$, $r$["when", "that", "which", "as"]$r$::jsonb, $r$"that"$r$::jsonb, $r$正確答案：(B)that。$r$, $r${"paperNumber": 11, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$dc5b9d9e2e676be3419d66bdeff5e88bdbbf14a2aa00dfb706ab11d99fb1f4f5$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dc5b9d9e2e676be3419d66bdeff5e88bdbbf14a2aa00dfb706ab11d99fb1f4f5$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication.$r$, $r$["do", "make", "take", "put"]$r$::jsonb, $r$"do"$r$::jsonb, $r$正確答案：(A)do。$r$, $r${"paperNumber": 12, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$417b9759d42b84803e081730729e55d62d8d321402b891c651dd5a149e970f11$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$417b9759d42b84803e081730729e55d62d8d321402b891c651dd5a149e970f11$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way.$r$, $r$["natural", "smooth", "flexible", "stiff"]$r$::jsonb, $r$"stiff"$r$::jsonb, $r$正確答案：(D)stiff。$r$, $r${"paperNumber": 13, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$5f5d7893202ef780fb9da0a771d0cc55fee964d3476423fbf6ed12ef2b5babd3$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f5d7893202ef780fb9da0a771d0cc55fee964d3476423fbf6ed12ef2b5babd3$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying.$r$, $r$["cannot stop", "have no choice", "can't help but", "can't help"]$r$::jsonb, $r$"can't help but"$r$::jsonb, $r$正確答案：(C)can't help but。$r$, $r${"paperNumber": 14, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$615a4c0964c056768cfd12fb693d49506de8134fa252a0b4256127756cb4fcbe$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$615a4c0964c056768cfd12fb693d49506de8134fa252a0b4256127756cb4fcbe$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

We can also recognize __15__ by observing how their eyes move.$r$, $r$["whether they are telling the truth", "what is their true opinion", "how they think up", "if they are daydreaming"]$r$::jsonb, $r$"whether they are telling the truth"$r$::jsonb, $r$正確答案：(A)whether they are telling the truth。$r$, $r${"paperNumber": 15, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$d8ff86bb1aa006778e1583bb8b521874f2589ffb4e5980fdf85cc4e9076ecf21$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d8ff86bb1aa006778e1583bb8b521874f2589ffb4e5980fdf85cc4e9076ecf21$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

__16__ romantic feelings, our nonverbal language reveals some interesting facts, too.$r$, $r$["In the case of", "When mentioned", "As a result of", "In spite of"]$r$::jsonb, $r$"In the case of"$r$::jsonb, $r$正確答案：(A)In the case of。$r$, $r${"paperNumber": 16, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$e25f69ed7e290fbfa1993086bf3fba199a62961c147a19833b06e8e0b7e7850b$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e25f69ed7e290fbfa1993086bf3fba199a62961c147a19833b06e8e0b7e7850b$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

Namely, people's bodies provide a hint to someone __17__ they are attracted.$r$, $r$["what", "to whom", "that", "in which"]$r$::jsonb, $r$"to whom"$r$::jsonb, $r$正確答案：(B)to whom。$r$, $r${"paperNumber": 17, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$355e4cf915e8384701129b590c0f74036ac6cf3081867e797ecd82c4b02a4a70$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$355e4cf915e8384701129b590c0f74036ac6cf3081867e797ecd82c4b02a4a70$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

Besides, they may unconsciously __18__ or even repeat our actions.$r$, $r$["imagine", "track", "look after", "take up"]$r$::jsonb, $r$"track"$r$::jsonb, $r$正確答案：(B)track。$r$, $r${"paperNumber": 18, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$1cad1d7a2caa904857fa108db3fbb4429ad2979b1e47758042799fadc5d53131$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1cad1d7a2caa904857fa108db3fbb4429ad2979b1e47758042799fadc5d53131$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

If we sit back, they will __19__.$r$, $r$["show off", "make fun", "play tricks", "follow suit"]$r$::jsonb, $r$"follow suit"$r$::jsonb, $r$正確答案：(D)follow suit。$r$, $r${"paperNumber": 19, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$665034cd2753b8a8cd57059c1bca043480d83b60b23eae9c85709e0f3f1f80ca$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$665034cd2753b8a8cd57059c1bca043480d83b60b23eae9c85709e0f3f1f80ca$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 11-20 題】
Have you ever thought about how much we rely on our body language to get our messages across? The following idea may surprise us because we have been holding the belief __11__ we exchange our ideas mainly through spoken language; however, it accounts for only about seven percent of our communication. Our bodies usually __12__ more than half of talking in our daily life, particularly in emotional communication. For example, when someone is lying, they don't move their arms and hands often while talking, and even if they do, they move in a(n) __13__ way. Furthermore, these dishonest people __14__ touch their face or neck unconsciously when they are lying. We can also recognize __15__ by observing how their eyes move. Right-handed people's eyes would move to their left when they say true things and conversely their eyes drift toward to their right as they are being "creative." __16__ romantic feelings, our nonverbal language reveals some interesting facts, too. Namely, people's bodies provide a hint to someone __17__ they are attracted. Our admirers may look at us from a distance and they might look at us for a longer time than they look at others. Besides, they may unconsciously __18__ or even repeat our actions. If we sit back, they will __19__. In addition to copying behavior, they are often apt to point their feet and shoulders toward us. Based on these findings, it is __20__ to say that actions really speak more than words.

Based on these findings, it is __20__ to say that actions really speak more than words.$r$, $r$["over-emphasized", "nonsense", "not too much", "going to far"]$r$::jsonb, $r$"not too much"$r$::jsonb, $r$正確答案：(C)not too much。$r$, $r${"paperNumber": 20, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "11-20"}$r$::jsonb, $r$7422bb20dbbe98793fa6faa91868d3634ce0f244fe0fd2357eea7596fb5a1d7a$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7422bb20dbbe98793fa6faa91868d3634ce0f244fe0fd2357eea7596fb5a1d7a$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers.$r$, $r$["is", "reveals", "come", "are"]$r$::jsonb, $r$"are"$r$::jsonb, $r$正確答案：(D)are。$r$, $r${"paperNumber": 21, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$df4d4db9843820e2bc6a9d86858805d42b0a8824263a7b251c7fa45bf22df7a7$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$df4d4db9843820e2bc6a9d86858805d42b0a8824263a7b251c7fa45bf22df7a7$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies.$r$, $r$["what", "whether", "with", "because"]$r$::jsonb, $r$"with"$r$::jsonb, $r$正確答案：(C)with。$r$, $r${"paperNumber": 22, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$f49a8ed767c6036a6a29bb44f73908cad005788519d7445ab7da645446e4ff1c$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f49a8ed767c6036a6a29bb44f73908cad005788519d7445ab7da645446e4ff1c$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

__23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries.$r$, $r$["In view of", "With regards to", "Once", "Though"]$r$::jsonb, $r$"Once"$r$::jsonb, $r$正確答案：(C)Once。$r$, $r${"paperNumber": 23, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$d2ce0f0595143ae0215bf8415f215bc3dd025b8db251e19922821e9ac450fb02$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2ce0f0595143ae0215bf8415f215bc3dd025b8db251e19922821e9ac450fb02$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

which can __24__ damage to their backs since their spine is __25__ injuries.$r$, $r$["be caused", "be done", "result from", "lead to"]$r$::jsonb, $r$"lead to"$r$::jsonb, $r$正確答案：(D)lead to。$r$, $r${"paperNumber": 24, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$ac62d8afab562b25dc2fccbd0c021803e992dda25824f3ad74fdcb6960d213e4$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ac62d8afab562b25dc2fccbd0c021803e992dda25824f3ad74fdcb6960d213e4$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

since their spine is __25__ injuries.$r$, $r$["likely to", "vulnerable to", "beneficial to", "unnecessary to"]$r$::jsonb, $r$"vulnerable to"$r$::jsonb, $r$正確答案：(B)vulnerable to。$r$, $r${"paperNumber": 25, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$1a40e2d7da9c5f1790b54c086e1af0529d979d9d887c1a863fcedbdf220bb3ec$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1a40e2d7da9c5f1790b54c086e1af0529d979d9d887c1a863fcedbdf220bb3ec$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers.$r$, $r$["in which", "to whom", "and", "where"]$r$::jsonb, $r$"where"$r$::jsonb, $r$正確答案：(D)where。$r$, $r${"paperNumber": 26, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$86868f453cac54fd15559aabdd91cdbdefd4accff33bfb74d2701cf8d1141919$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$86868f453cac54fd15559aabdd91cdbdefd4accff33bfb74d2701cf8d1141919$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

__27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day.$r$, $r$["However", "Worse still", "At first", "In short"]$r$::jsonb, $r$"Worse still"$r$::jsonb, $r$正確答案：(B)Worse still。$r$, $r${"paperNumber": 27, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$23f4b8c2cbddb53e0517d48f5b7c793f03c245ba29736a28903cb9a0b1a0b0fe$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$23f4b8c2cbddb53e0517d48f5b7c793f03c245ba29736a28903cb9a0b1a0b0fe$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

It's high time that we __28__ something to put an end to this animal cruelty.$r$, $r$["doing", "do", "did", "to do"]$r$::jsonb, $r$"did"$r$::jsonb, $r$正確答案：(C)did。$r$, $r${"paperNumber": 28, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$24aa05b898645a6cf769d8f08020e4fae36da2fc16617fc87f8332b9bd24f2c4$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$24aa05b898645a6cf769d8f08020e4fae36da2fc16617fc87f8332b9bd24f2c4$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.$r$, $r$["exhibition", "commitment", "explosion", "alternative"]$r$::jsonb, $r$"alternative"$r$::jsonb, $r$正確答案：(D)alternative。$r$, $r${"paperNumber": 29, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$709f40f77ab5416106bea85a90a6b7aa25e10ba99e9258d90f9f837b0f708853$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$709f40f77ab5416106bea85a90a6b7aa25e10ba99e9258d90f9f837b0f708853$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 21-30 題】
Millions of tourists fly to Thailand annually, and speaking of the most popular activities in Thailand, elephant-riding is second to none. However, behind the elephant-ride tourism __21__ some dark secrets that may horrify many travelers. Elephant riding is actually very cruel to the animals. The process of how wild elephants are tamed starts __22__ young wild elephants being lured away from their mothers and trapped before being sold to tour companies. __23__ having been tamed, they are forced to carry tourists for many hours daily, which can __24__ damage to their backs since their spine is __25__ injuries. Moreover, these young elephants are locked into small cages, __26__ they are confined for days, and they are beaten and even struck with sharp nails just to make them obedient to human trainers. __27__, insufficient food and water supply is offered to these elephants exhausting from giving tourists rides day after day. It's high time that we __28__ something to put an end to this animal cruelty. As a/an __29__, try paying a visit to one of the three national parks, where elephants are allowed to roam free and __30__ their lives in peace.

where elephants are allowed to roam free and __30__ their lives in peace.$r$, $r$["go about", "turn into", "make up", "send off"]$r$::jsonb, $r$"go about"$r$::jsonb, $r$正確答案：(A)go about。$r$, $r${"paperNumber": 30, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "21-30"}$r$::jsonb, $r$0a9a8d11a519b2f1a128ee9c4116076aca6843358ca318c88782d7c78f7fcb9f$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0a9a8d11a519b2f1a128ee9c4116076aca6843358ca318c88782d7c78f7fcb9f$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants.$r$, $r$["regarded", "considered", "connected", "thought of"]$r$::jsonb, $r$"considered"$r$::jsonb, $r$正確答案：(B)considered。$r$, $r${"paperNumber": 31, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$3756c89d13de297f47746b2a08801d934945db53ef68a26ec2c58398bff99d51$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3756c89d13de297f47746b2a08801d934945db53ef68a26ec2c58398bff99d51$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants.$r$, $r$["there is no evidence to show", "it is not fair to claim", "it is no exaggeration to say", "it is out of the question to say"]$r$::jsonb, $r$"it is no exaggeration to say"$r$::jsonb, $r$正確答案：(C)it is no exaggeration to say。$r$, $r${"paperNumber": 32, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$bb08e32783143d7f87416bee9fa8f88907c457ed30dd03f9bd3ddf414945bc6c$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bb08e32783143d7f87416bee9fa8f88907c457ed30dd03f9bd3ddf414945bc6c$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end.$r$, $r$["before", "when", "if", "that"]$r$::jsonb, $r$"that"$r$::jsonb, $r$正確答案：(D)that。$r$, $r${"paperNumber": 33, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$70ca3bb1c12b66cd8efa7a13149c59d3169bbee4d071b17feedcb31c6a790d41$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$70ca3bb1c12b66cd8efa7a13149c59d3169bbee4d071b17feedcb31c6a790d41$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part.$r$, $r$["looking up", "not allowed to", "looking to", "taken to"]$r$::jsonb, $r$"looking to"$r$::jsonb, $r$正確答案：(C)looking to。$r$, $r${"paperNumber": 34, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$b2ca6e7ffcd5cd9e15eed987ff2400ea0583685d970dfc8b5e4d7cf359fbb249$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b2ca6e7ffcd5cd9e15eed987ff2400ea0583685d970dfc8b5e4d7cf359fbb249$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu.$r$, $r$["takes place", "sees about", "arises from", "lets out"]$r$::jsonb, $r$"takes place"$r$::jsonb, $r$正確答案：(A)takes place。$r$, $r${"paperNumber": 35, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$ae54687d1f2fad3f175d14fb3af152f5a09d75aef04bc026ba075811f1e1f6f0$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ae54687d1f2fad3f175d14fb3af152f5a09d75aef04bc026ba075811f1e1f6f0$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start.$r$, $r$["assembled", "separated", "constructed", "determined"]$r$::jsonb, $r$"determined"$r$::jsonb, $r$正確答案：(D)determined。$r$, $r${"paperNumber": 36, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$12df8a455a2dd4c1bded73fc428fb70827102ebbdd5d8fbfbaae2d13453f0d9a$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$12df8a455a2dd4c1bded73fc428fb70827102ebbdd5d8fbfbaae2d13453f0d9a$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

__37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade.$r$, $r$["Keeping them company", "Being accompanied", "Having followed", "To keep up with"]$r$::jsonb, $r$"Being accompanied"$r$::jsonb, $r$正確答案：(B)Being accompanied。$r$, $r${"paperNumber": 37, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$ec918151516fed716b928651aa3e24f119971372d7719b9927e4a091b338d2c3$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ec918151516fed716b928651aa3e24f119971372d7719b9927e4a091b338d2c3$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

most of all, __38__ do their passion fade.$r$, $r$["never", "so", "either", "often"]$r$::jsonb, $r$"never"$r$::jsonb, $r$正確答案：(A)never。$r$, $r${"paperNumber": 38, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$a821bc1a7adfb62c63ebad36095519aecad25c835e1fbe4b89adfa8275dc866e$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a821bc1a7adfb62c63ebad36095519aecad25c835e1fbe4b89adfa8275dc866e$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck.$r$, $r$["what", "that", "it", "which"]$r$::jsonb, $r$"which"$r$::jsonb, $r$正確答案：(D)which。$r$, $r${"paperNumber": 39, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$a3141579c09a5bf759f4668f161d6e2e7f7bbf87edb380360acccfa97f771430$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a3141579c09a5bf759f4668f161d6e2e7f7bbf87edb380360acccfa97f771430$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-40 題】
Over five million people take part in the Mazu pilgrimage per year, which might just be the world's largest and wildest birthday party. It is __31__ one of the greatest religious festivals in the world; thus, __32__ that this event has been recognized by UNESCO as a world existing heritage on account of its scale and the number of its participants. It is not until the participants accomplish the celebration for nine days and stroll over 300 kilometers in central Taiwan __33__ one of the most influential religious activities comes to an end. For those who are __34__ experience Taiwan's cultural heritage, participating in the Mazu pilgrimage is a can't-miss part. The Dajia Mazu Pilgrimage __35__ during the third month of the lunar calendar, around the time of the birthday of Mazu. The exact date and time, which vary from year to year, are __36__ on the day of the Lantern Festival, when the temple authorities cast two half-moon-shaped blocks, to ask the goddess when the procession should start. At the chosen time, some 200,000 pilgrims set out from Zhenlan Temple on foot and visit more than 100 temples all over central Taiwan. __37__ by a statue of Mazu, carried in a sedan chair, every step of the way, the pilgrims show their devotion to the goddess despite the fact that their strength may wane during the long journey; most of all, __38__ do their passion fade. Along the route, millions of people also join in the celebration and come out to receive her blessing. Some even kneel or lie face down on the pavement to allow the sedan chair to pass over them, __39__ symbolizes their hope for good luck. Moreover, no one wants to walk 340 km on an empty stomach; fortunately, along the route, many Mazu devotees can be seen waiting on the sides of the roads, offering pilgrims foods and drinks, handkerchiefs, and other daily necessities. Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.

Such generosity, __40__ of the Taiwanese people, not only fills the stomachs but also warms the hearts of the pilgrims.$r$, $r$["characteristic", "composed", "deprived", "unique"]$r$::jsonb, $r$"characteristic"$r$::jsonb, $r$正確答案：(A)characteristic。$r$, $r${"paperNumber": 40, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "31-40"}$r$::jsonb, $r$cc1535f24cb4e4b5d676d1436e64a7f6160722987b55f1f6211aa24d1a1a7113$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cc1535f24cb4e4b5d676d1436e64a7f6160722987b55f1f6211aa24d1a1a7113$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The manager thought ______ necessary to plan the schedule in advance to make sure the project succeeded.$r$, $r$["those", "what", "which", "it"]$r$::jsonb, $r$"it"$r$::jsonb, $r$正確答案：(D)it。$r$, $r${"paperNumber": 41, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$69815c2752519cb91ea10392b817c249c3531c08d864b3b003cdc31277ecd4e8$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$69815c2752519cb91ea10392b817c249c3531c08d864b3b003cdc31277ecd4e8$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Sherry is a very careful person; she __42__ leaves the house __42__ checking everything in the house twice.$r$, $r$["never; without", "never; with", "always; without", "always; for"]$r$::jsonb, $r$"never; without"$r$::jsonb, $r$正確答案：(A)never; without。$r$, $r${"paperNumber": 42, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$504e8f5373878a9cb80f16499cc20407a708b9f9d4365176e7b9ea68c9d8e70e$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$504e8f5373878a9cb80f16499cc20407a708b9f9d4365176e7b9ea68c9d8e70e$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Not until he reached the top of the mountain ______ the breathtaking view.$r$, $r$["noticed he", "he noticed", "did he notice", "he had noticed"]$r$::jsonb, $r$"did he notice"$r$::jsonb, $r$正確答案：(C)did he notice。$r$, $r${"paperNumber": 43, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$b001ebfe8e18d2352c6b19dfef5e62747658432f97d8b8af276967d0975fda0b$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b001ebfe8e18d2352c6b19dfef5e62747658432f97d8b8af276967d0975fda0b$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The students, most of ______ had completed the homework, felt well prepared for the test.$r$, $r$["them", "those", "which", "whom"]$r$::jsonb, $r$"whom"$r$::jsonb, $r$正確答案：(D)whom。$r$, $r${"paperNumber": 44, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$e53ff1e1c93b98b8bf6988b3a47a10bb49eefe17ce4e3be2b460e208ebadfffe$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e53ff1e1c93b98b8bf6988b3a47a10bb49eefe17ce4e3be2b460e208ebadfffe$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Two solutions were proposed in the meeting, but __45__ of them were rejected by the manager, for __45__ of them was within the budget, so they had to start over again.$r$, $r$["both, neither", "either, both", "both, either", "neither, either"]$r$::jsonb, $r$"both, neither"$r$::jsonb, $r$正確答案：(A)both, neither。$r$, $r${"paperNumber": 45, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$1cf002296519bd4424cb96d761bcafc294c9e35f229293e661e76b72b9847d3d$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1cf002296519bd4424cb96d761bcafc294c9e35f229293e661e76b72b9847d3d$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Leonardo da Vinci is thought ______ the Mona Lisa between 1503 and 1506.$r$, $r$["to paint", "to have painted", "to have been painted", "having to paint"]$r$::jsonb, $r$"to have painted"$r$::jsonb, $r$正確答案：(B)to have painted。$r$, $r${"paperNumber": 46, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$e1ae75977084875c581e4d68c83b2420693071dc4ec5f1083fd37f2ee81ed38e$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e1ae75977084875c581e4d68c83b2420693071dc4ec5f1083fd37f2ee81ed38e$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$In Korea, the salary of men is often higher than ______ of women doing the same job.$r$, $r$["which", "those", "it", "that"]$r$::jsonb, $r$"that"$r$::jsonb, $r$正確答案：(D)that。$r$, $r${"paperNumber": 47, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$4005aeec856fcf855beef63bf2ac86dd6392de751876c3659b083e701c1558d9$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4005aeec856fcf855beef63bf2ac86dd6392de751876c3659b083e701c1558d9$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$As a book lover, Henry would rather __48__ books than __48__ movies.$r$, $r$["reads, watches", "read, watch", "to read, to watch", "reading, watching"]$r$::jsonb, $r$"read, watch"$r$::jsonb, $r$正確答案：(B)read, watch。$r$, $r${"paperNumber": 48, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2"}$r$::jsonb, $r$62f25e8e7e4933ca2da3e9f1065472e98ee26701accf9b86d762fdf7e74e0359$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$62f25e8e7e4933ca2da3e9f1065472e98ee26701accf9b86d762fdf7e74e0359$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
Internet cookies are small packets of data that are passed between communicating programs. They are mainly used to track and manage the behavior and data of visitors to a website. For example, cookies can be used to ＿＿＿＿ what you've put in a virtual shopping cart or to store account information like your password and username so that you don't have to log in every time you visit a site. They help to enable a seamless browsing experience. However, not all cookies are created equal. There are big differences between first-party cookies and third-party cookies, with the latter kind raising __50__ privacy concerns. First-party cookies are created by the websites you visit directly. If a given website is trustworthy, you can typically trust any first-party cookies it creates. Third-party cookies, in contrast, are created by sites __51__ the one being visited, often through embedded content. For instance, if a site you're visiting has an advertising __52__ on it, then, that content might create third-party cookies that track your activity across multiple websites. For example, if you look at a product on a shopping website, you might see advertisements for it on other websites later on. This __53__ has raised concerns about data privacy, so some governments have implemented laws requiring that users __54__ offered the choice of accepting cookies or not. Next time if privacy is important to you, be sure to consider your options carefully before clicking "accept all cookies."$r$, $r$[]$r$::jsonb, $r$["keep track of"]$r$::jsonb, $r$正確答案：keep track of。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["keep track of"]}], "wordBank": ["(A) banner", "(B) be", "(C) mischief", "(D) as well as", "(E) keep track of", "(AB) other than", "(AC) practice", "(AD) considerable"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$b64287d205d66e94f8aa69f4dc2897251b84874cd4be72cffc59ac8ddcd1739d$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b64287d205d66e94f8aa69f4dc2897251b84874cd4be72cffc59ac8ddcd1739d$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
Internet cookies are small packets of data that are passed between communicating programs. They are mainly used to track and manage the behavior and data of visitors to a website. For example, cookies can be used to __49__ what you've put in a virtual shopping cart or to store account information like your password and username so that you don't have to log in every time you visit a site. They help to enable a seamless browsing experience. However, not all cookies are created equal. There are big differences between first-party cookies and third-party cookies, with the latter kind raising ＿＿＿＿ privacy concerns. First-party cookies are created by the websites you visit directly. If a given website is trustworthy, you can typically trust any first-party cookies it creates. Third-party cookies, in contrast, are created by sites __51__ the one being visited, often through embedded content. For instance, if a site you're visiting has an advertising __52__ on it, then, that content might create third-party cookies that track your activity across multiple websites. For example, if you look at a product on a shopping website, you might see advertisements for it on other websites later on. This __53__ has raised concerns about data privacy, so some governments have implemented laws requiring that users __54__ offered the choice of accepting cookies or not. Next time if privacy is important to you, be sure to consider your options carefully before clicking "accept all cookies."$r$, $r$[]$r$::jsonb, $r$["considerable"]$r$::jsonb, $r$正確答案：considerable。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["considerable"]}], "wordBank": ["(A) banner", "(B) be", "(C) mischief", "(D) as well as", "(E) keep track of", "(AB) other than", "(AC) practice", "(AD) considerable"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$e96c29f6c01c4b50c31004543a0e196d269d99d79a74fcf964cf9324470c3266$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e96c29f6c01c4b50c31004543a0e196d269d99d79a74fcf964cf9324470c3266$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
Internet cookies are small packets of data that are passed between communicating programs. They are mainly used to track and manage the behavior and data of visitors to a website. For example, cookies can be used to __49__ what you've put in a virtual shopping cart or to store account information like your password and username so that you don't have to log in every time you visit a site. They help to enable a seamless browsing experience. However, not all cookies are created equal. There are big differences between first-party cookies and third-party cookies, with the latter kind raising __50__ privacy concerns. First-party cookies are created by the websites you visit directly. If a given website is trustworthy, you can typically trust any first-party cookies it creates. Third-party cookies, in contrast, are created by sites ＿＿＿＿ the one being visited, often through embedded content. For instance, if a site you're visiting has an advertising __52__ on it, then, that content might create third-party cookies that track your activity across multiple websites. For example, if you look at a product on a shopping website, you might see advertisements for it on other websites later on. This __53__ has raised concerns about data privacy, so some governments have implemented laws requiring that users __54__ offered the choice of accepting cookies or not. Next time if privacy is important to you, be sure to consider your options carefully before clicking "accept all cookies."$r$, $r$[]$r$::jsonb, $r$["other than"]$r$::jsonb, $r$正確答案：other than。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["other than"]}], "wordBank": ["(A) banner", "(B) be", "(C) mischief", "(D) as well as", "(E) keep track of", "(AB) other than", "(AC) practice", "(AD) considerable"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$22fca976430d47048bf4ed0c437461426d66a0b1aa4a56ca9361d9fd8b763b09$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$22fca976430d47048bf4ed0c437461426d66a0b1aa4a56ca9361d9fd8b763b09$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
Internet cookies are small packets of data that are passed between communicating programs. They are mainly used to track and manage the behavior and data of visitors to a website. For example, cookies can be used to __49__ what you've put in a virtual shopping cart or to store account information like your password and username so that you don't have to log in every time you visit a site. They help to enable a seamless browsing experience. However, not all cookies are created equal. There are big differences between first-party cookies and third-party cookies, with the latter kind raising __50__ privacy concerns. First-party cookies are created by the websites you visit directly. If a given website is trustworthy, you can typically trust any first-party cookies it creates. Third-party cookies, in contrast, are created by sites __51__ the one being visited, often through embedded content. For instance, if a site you're visiting has an advertising ＿＿＿＿ on it, then, that content might create third-party cookies that track your activity across multiple websites. For example, if you look at a product on a shopping website, you might see advertisements for it on other websites later on. This __53__ has raised concerns about data privacy, so some governments have implemented laws requiring that users __54__ offered the choice of accepting cookies or not. Next time if privacy is important to you, be sure to consider your options carefully before clicking "accept all cookies."$r$, $r$[]$r$::jsonb, $r$["banner"]$r$::jsonb, $r$正確答案：banner。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["banner"]}], "wordBank": ["(A) banner", "(B) be", "(C) mischief", "(D) as well as", "(E) keep track of", "(AB) other than", "(AC) practice", "(AD) considerable"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$981f2d88f93ad1d8e91e8216c8f70a4e556e5cc23b7b8961d03f88fe942b3330$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$981f2d88f93ad1d8e91e8216c8f70a4e556e5cc23b7b8961d03f88fe942b3330$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
Internet cookies are small packets of data that are passed between communicating programs. They are mainly used to track and manage the behavior and data of visitors to a website. For example, cookies can be used to __49__ what you've put in a virtual shopping cart or to store account information like your password and username so that you don't have to log in every time you visit a site. They help to enable a seamless browsing experience. However, not all cookies are created equal. There are big differences between first-party cookies and third-party cookies, with the latter kind raising __50__ privacy concerns. First-party cookies are created by the websites you visit directly. If a given website is trustworthy, you can typically trust any first-party cookies it creates. Third-party cookies, in contrast, are created by sites __51__ the one being visited, often through embedded content. For instance, if a site you're visiting has an advertising __52__ on it, then, that content might create third-party cookies that track your activity across multiple websites. For example, if you look at a product on a shopping website, you might see advertisements for it on other websites later on. This ＿＿＿＿ has raised concerns about data privacy, so some governments have implemented laws requiring that users __54__ offered the choice of accepting cookies or not. Next time if privacy is important to you, be sure to consider your options carefully before clicking "accept all cookies."$r$, $r$[]$r$::jsonb, $r$["practice"]$r$::jsonb, $r$正確答案：practice。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["practice"]}], "wordBank": ["(A) banner", "(B) be", "(C) mischief", "(D) as well as", "(E) keep track of", "(AB) other than", "(AC) practice", "(AD) considerable"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$5684bee77dfd94a13e1d7a9d0e8d3a09d4327857caa4146a80d477f501b96d27$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5684bee77dfd94a13e1d7a9d0e8d3a09d4327857caa4146a80d477f501b96d27$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 49-54 題】
Internet cookies are small packets of data that are passed between communicating programs. They are mainly used to track and manage the behavior and data of visitors to a website. For example, cookies can be used to __49__ what you've put in a virtual shopping cart or to store account information like your password and username so that you don't have to log in every time you visit a site. They help to enable a seamless browsing experience. However, not all cookies are created equal. There are big differences between first-party cookies and third-party cookies, with the latter kind raising __50__ privacy concerns. First-party cookies are created by the websites you visit directly. If a given website is trustworthy, you can typically trust any first-party cookies it creates. Third-party cookies, in contrast, are created by sites __51__ the one being visited, often through embedded content. For instance, if a site you're visiting has an advertising __52__ on it, then, that content might create third-party cookies that track your activity across multiple websites. For example, if you look at a product on a shopping website, you might see advertisements for it on other websites later on. This __53__ has raised concerns about data privacy, so some governments have implemented laws requiring that users ＿＿＿＿ offered the choice of accepting cookies or not. Next time if privacy is important to you, be sure to consider your options carefully before clicking "accept all cookies."$r$, $r$[]$r$::jsonb, $r$["be"]$r$::jsonb, $r$正確答案：be。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["be"]}], "wordBank": ["(A) banner", "(B) be", "(C) mischief", "(D) as well as", "(E) keep track of", "(AB) other than", "(AC) practice", "(AD) considerable"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$d66a31a4aa6cdd704aa43fb61bbc15e6420d188a702985baa6bde90dbba60e49$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d66a31a4aa6cdd704aa43fb61bbc15e6420d188a702985baa6bde90dbba60e49$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
Lamine Yamal is one of the most exciting young talents in professional football. Born on July 13, 2007, in Barcelona, Spain, Yamal started his football journey at a very young age. When he was only six, he was scouted by FC Barcelona, and he joined La Masia, the club's ＿＿＿＿ academy. Yamal rose through FC Barcelona's youth teams, and at 16, he became the youngest player __56__ to play for Spain's senior men's team. Playing for Spain in the 2024 UEFA European Football Championship, or Euro 2024, he then became the youngest player to appear, score, and assist in a Euro match. His phenomenal skills and maturity on the pitch won him praise from teammates, coaches, and fans __57__. To be sure, Lamine Yamal's rise in the football world is reminiscent of many of the game's greatest __58__. From his beginnings at La Masia to his recent success with the Spanish national team, Yamal is well on his way to joining the ranks of football's finest.$r$, $r$[]$r$::jsonb, $r$["famed"]$r$::jsonb, $r$正確答案：famed。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["famed"]}], "wordBank": ["(A) alike", "(B) famed", "(C) legends", "(D) ever", "(E) sensations"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$24357784898f0dd319b07d7b35fc4fb0084f3aa08c2e657268d2f86f39c957b9$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$24357784898f0dd319b07d7b35fc4fb0084f3aa08c2e657268d2f86f39c957b9$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
Lamine Yamal is one of the most exciting young talents in professional football. Born on July 13, 2007, in Barcelona, Spain, Yamal started his football journey at a very young age. When he was only six, he was scouted by FC Barcelona, and he joined La Masia, the club's __55__ academy. Yamal rose through FC Barcelona's youth teams, and at 16, he became the youngest player ＿＿＿＿ to play for Spain's senior men's team. Playing for Spain in the 2024 UEFA European Football Championship, or Euro 2024, he then became the youngest player to appear, score, and assist in a Euro match. His phenomenal skills and maturity on the pitch won him praise from teammates, coaches, and fans __57__. To be sure, Lamine Yamal's rise in the football world is reminiscent of many of the game's greatest __58__. From his beginnings at La Masia to his recent success with the Spanish national team, Yamal is well on his way to joining the ranks of football's finest.$r$, $r$[]$r$::jsonb, $r$["ever"]$r$::jsonb, $r$正確答案：ever。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["ever"]}], "wordBank": ["(A) alike", "(B) famed", "(C) legends", "(D) ever", "(E) sensations"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$34e9fb5b36c0b1f235519198a0a015cf2146e7221280024a993c69e166316754$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$34e9fb5b36c0b1f235519198a0a015cf2146e7221280024a993c69e166316754$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
Lamine Yamal is one of the most exciting young talents in professional football. Born on July 13, 2007, in Barcelona, Spain, Yamal started his football journey at a very young age. When he was only six, he was scouted by FC Barcelona, and he joined La Masia, the club's __55__ academy. Yamal rose through FC Barcelona's youth teams, and at 16, he became the youngest player __56__ to play for Spain's senior men's team. Playing for Spain in the 2024 UEFA European Football Championship, or Euro 2024, he then became the youngest player to appear, score, and assist in a Euro match. His phenomenal skills and maturity on the pitch won him praise from teammates, coaches, and fans ＿＿＿＿. To be sure, Lamine Yamal's rise in the football world is reminiscent of many of the game's greatest __58__. From his beginnings at La Masia to his recent success with the Spanish national team, Yamal is well on his way to joining the ranks of football's finest.$r$, $r$[]$r$::jsonb, $r$["alike"]$r$::jsonb, $r$正確答案：alike。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["alike"]}], "wordBank": ["(A) alike", "(B) famed", "(C) legends", "(D) ever", "(E) sensations"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$90a92a197a75ae041db6956db28ef8e4a4ef3e1ebae2d688545d4a77d892562f$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$90a92a197a75ae041db6956db28ef8e4a4ef3e1ebae2d688545d4a77d892562f$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 55-58 題】
Lamine Yamal is one of the most exciting young talents in professional football. Born on July 13, 2007, in Barcelona, Spain, Yamal started his football journey at a very young age. When he was only six, he was scouted by FC Barcelona, and he joined La Masia, the club's __55__ academy. Yamal rose through FC Barcelona's youth teams, and at 16, he became the youngest player __56__ to play for Spain's senior men's team. Playing for Spain in the 2024 UEFA European Football Championship, or Euro 2024, he then became the youngest player to appear, score, and assist in a Euro match. His phenomenal skills and maturity on the pitch won him praise from teammates, coaches, and fans __57__. To be sure, Lamine Yamal's rise in the football world is reminiscent of many of the game's greatest ＿＿＿＿. From his beginnings at La Masia to his recent success with the Spanish national team, Yamal is well on his way to joining the ranks of football's finest.$r$, $r$[]$r$::jsonb, $r$["legends"]$r$::jsonb, $r$正確答案：legends。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["legends"]}], "wordBank": ["(A) alike", "(B) famed", "(C) legends", "(D) ever", "(E) sensations"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$8734960c34b2d1e09b1bdbbae94fa6a8a334287034257458e9de3ed1292642eb$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8734960c34b2d1e09b1bdbbae94fa6a8a334287034257458e9de3ed1292642eb$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-61 題】
In cultures around the world, numbers possess powerful secondary implications ＿＿＿＿ from prosperity to misfortune. Whether you believe in these implications or not, many examples of their influence can be seen in our daily lives, and these secondary meanings are an integral part of cultural identity. For example, the number 7 is considered lucky in many cultures. In Western traditions, 7 is seen as a symbol of perfection and good fortune due to its role in various historical and religious concepts. Well-known examples include the Seven Wonders of the World and the Christian __60__ that the world was created in seven days. The number 7 also has positive connotations in Hinduism, as evidenced by the seven chakras and seven sages. On the other hand, in many East Asian languages, the number 4 is perceived to be unlucky since the __61__ of "4" is similar to the word for "death." Consequently, many buildings in these countries don't have a labeled fourth floor.$r$, $r$[]$r$::jsonb, $r$["ranging"]$r$::jsonb, $r$正確答案：ranging。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["ranging"]}], "wordBank": ["(A) ranging", "(B) pronunciation", "(C) derivation", "(D) notion"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$143e39f4ba420d485942e5be8da08bee0ea5b979a76f281b362575dbcfdc01da$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$143e39f4ba420d485942e5be8da08bee0ea5b979a76f281b362575dbcfdc01da$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-61 題】
In cultures around the world, numbers possess powerful secondary implications __59__ from prosperity to misfortune. Whether you believe in these implications or not, many examples of their influence can be seen in our daily lives, and these secondary meanings are an integral part of cultural identity. For example, the number 7 is considered lucky in many cultures. In Western traditions, 7 is seen as a symbol of perfection and good fortune due to its role in various historical and religious concepts. Well-known examples include the Seven Wonders of the World and the Christian ＿＿＿＿ that the world was created in seven days. The number 7 also has positive connotations in Hinduism, as evidenced by the seven chakras and seven sages. On the other hand, in many East Asian languages, the number 4 is perceived to be unlucky since the __61__ of "4" is similar to the word for "death." Consequently, many buildings in these countries don't have a labeled fourth floor.$r$, $r$[]$r$::jsonb, $r$["notion"]$r$::jsonb, $r$正確答案：notion。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["notion"]}], "wordBank": ["(A) ranging", "(B) pronunciation", "(C) derivation", "(D) notion"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$79aae0828fce41d1e71fac36802997df49666986e1cff7a9b3bb1d40e69bca9f$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$79aae0828fce41d1e71fac36802997df49666986e1cff7a9b3bb1d40e69bca9f$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 59-61 題】
In cultures around the world, numbers possess powerful secondary implications __59__ from prosperity to misfortune. Whether you believe in these implications or not, many examples of their influence can be seen in our daily lives, and these secondary meanings are an integral part of cultural identity. For example, the number 7 is considered lucky in many cultures. In Western traditions, 7 is seen as a symbol of perfection and good fortune due to its role in various historical and religious concepts. Well-known examples include the Seven Wonders of the World and the Christian __60__ that the world was created in seven days. The number 7 also has positive connotations in Hinduism, as evidenced by the seven chakras and seven sages. On the other hand, in many East Asian languages, the number 4 is perceived to be unlucky since the ＿＿＿＿ of "4" is similar to the word for "death." Consequently, many buildings in these countries don't have a labeled fourth floor.$r$, $r$[]$r$::jsonb, $r$["pronunciation"]$r$::jsonb, $r$正確答案：pronunciation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["pronunciation"]}], "wordBank": ["(A) ranging", "(B) pronunciation", "(C) derivation", "(D) notion"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$9b5e6276c8948a51a78c3de7f27aab033e8ccabbc8e344547a0721ef8204cc94$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b5e6276c8948a51a78c3de7f27aab033e8ccabbc8e344547a0721ef8204cc94$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 62-64 題】
A growing body of data suggests that being sedentary is a recipe for health problems. It affects our muscles and metabolism. Sitting for long periods ＿＿＿＿ an individual's muscles the chance to be active. This causes the person's metabolism to slow, which in turn alters their body's ability to __63__ blood pressure and blood sugar levels. A slow metabolism and sedentary lifestyle also increase the risk of gaining weight. However, weight gain can be dangerous because obesity is linked to a host of illnesses, such as diabetes, cancer, and heart disease. These __64__ conditions seriously affect a person's quality of life and significantly burden a country's health care system. Moreover, sitting for too long can also negatively affect a person's mood and energy levels. As the consequences of moving less become better known, medical professionals are urging us all to take action.$r$, $r$[]$r$::jsonb, $r$["denies"]$r$::jsonb, $r$正確答案：denies。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["denies"]}], "wordBank": ["(A) regulate", "(B) chronic", "(C) denies", "(D) allows for"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$2a69be4185d753d2b94099bee252e7a2014d2a8f6281588e78ae5b0d59f9ddef$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2a69be4185d753d2b94099bee252e7a2014d2a8f6281588e78ae5b0d59f9ddef$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 62-64 題】
A growing body of data suggests that being sedentary is a recipe for health problems. It affects our muscles and metabolism. Sitting for long periods __62__ an individual's muscles the chance to be active. This causes the person's metabolism to slow, which in turn alters their body's ability to ＿＿＿＿ blood pressure and blood sugar levels. A slow metabolism and sedentary lifestyle also increase the risk of gaining weight. However, weight gain can be dangerous because obesity is linked to a host of illnesses, such as diabetes, cancer, and heart disease. These __64__ conditions seriously affect a person's quality of life and significantly burden a country's health care system. Moreover, sitting for too long can also negatively affect a person's mood and energy levels. As the consequences of moving less become better known, medical professionals are urging us all to take action.$r$, $r$[]$r$::jsonb, $r$["regulate"]$r$::jsonb, $r$正確答案：regulate。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["regulate"]}], "wordBank": ["(A) regulate", "(B) chronic", "(C) denies", "(D) allows for"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$f777635bf036c1edd0eeaf325876e643cefbd687feb9d32ad39b650e7ae0ec36$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f777635bf036c1edd0eeaf325876e643cefbd687feb9d32ad39b650e7ae0ec36$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 62-64 題】
A growing body of data suggests that being sedentary is a recipe for health problems. It affects our muscles and metabolism. Sitting for long periods __62__ an individual's muscles the chance to be active. This causes the person's metabolism to slow, which in turn alters their body's ability to __63__ blood pressure and blood sugar levels. A slow metabolism and sedentary lifestyle also increase the risk of gaining weight. However, weight gain can be dangerous because obesity is linked to a host of illnesses, such as diabetes, cancer, and heart disease. These ＿＿＿＿ conditions seriously affect a person's quality of life and significantly burden a country's health care system. Moreover, sitting for too long can also negatively affect a person's mood and energy levels. As the consequences of moving less become better known, medical professionals are urging us all to take action.$r$, $r$[]$r$::jsonb, $r$["chronic"]$r$::jsonb, $r$正確答案：chronic。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["chronic"]}], "wordBank": ["(A) regulate", "(B) chronic", "(C) denies", "(D) allows for"], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$12b3fc5e1ab9e1a58feb896e516622572192507efc0c210e6043f46ededa3737$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$12b3fc5e1ab9e1a58feb896e516622572192507efc0c210e6043f46ededa3737$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-68 題】
Badminton became an official Olympic sport in the Barcelona 1992 Olympics. Since then, it has become one of the most anticipated events, especially in Asian countries like Indonesia, Malaysia, and Japan. __65__ It further solidifies badminton's popularity in Taiwan. Badminton is a fast-paced racket sport and has a rich history that dates back centuries. __66__ However, the modern version of badminton that we know today began to take shape in British India during the 19th century. An early form of the game was called poona, named after the city of Pune (formerly Poona) in India. British Army officers stationed in Pune played it as a recreational activity. __67__ It was there that the game received the name badminton. Badminton caught on quickly in England and got its first set of written rules in 1877. It got its start as a competitive sport in 1899, when the first All England Open Badminton Championships were held. __68__ Badminton's fast pace and unique history make it a beloved sport. Its continued fondness and prevalence show that badminton is likely to remain a favorite in both recreational and competitive circles.

Since then, it has become one of the most anticipated events, especially in Asian countries like Indonesia, Malaysia, and Japan. __65__ It further solidifies badminton's popularity in Taiwan.$r$, $r$["This competition is the world's oldest badminton tournament and is still held once a year in England.", "Ancient civilizations in Greece, China, and India all played similar games featuring a shuttlecock and rackets.", "Amazingly, the shuttlecock can reach speeds of over 320 kilometers per hour.", "In the Paris 2024 Olympics, Taiwanese badminton players Lee Yang and Wang Chi-lin won gold in men's doubles.", "These officers brought the game back to England, where it was introduced at a party held by the Duke of Beaufort at his home, Badminton House, in 1873."]$r$::jsonb, $r$"In the Paris 2024 Olympics, Taiwanese badminton players Lee Yang and Wang Chi-lin won gold in men's doubles."$r$::jsonb, $r$正確答案：(D)In the Paris 2024 Olympics, Taiwanese badminton players Lee Yang and Wang Chi-lin won gold in men's doubles.。$r$, $r${"paperNumber": 65, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "65-68"}$r$::jsonb, $r$c7690210ceffd555e5734df4335e8fd73d0ce2ae30f4fd27ecba3e38aabb9e98$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c7690210ceffd555e5734df4335e8fd73d0ce2ae30f4fd27ecba3e38aabb9e98$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-68 題】
Badminton became an official Olympic sport in the Barcelona 1992 Olympics. Since then, it has become one of the most anticipated events, especially in Asian countries like Indonesia, Malaysia, and Japan. __65__ It further solidifies badminton's popularity in Taiwan. Badminton is a fast-paced racket sport and has a rich history that dates back centuries. __66__ However, the modern version of badminton that we know today began to take shape in British India during the 19th century. An early form of the game was called poona, named after the city of Pune (formerly Poona) in India. British Army officers stationed in Pune played it as a recreational activity. __67__ It was there that the game received the name badminton. Badminton caught on quickly in England and got its first set of written rules in 1877. It got its start as a competitive sport in 1899, when the first All England Open Badminton Championships were held. __68__ Badminton's fast pace and unique history make it a beloved sport. Its continued fondness and prevalence show that badminton is likely to remain a favorite in both recreational and competitive circles.

Badminton is a fast-paced racket sport and has a rich history that dates back centuries. __66__ However, the modern version of badminton that we know today began to take shape in British India during the 19th century.$r$, $r$["This competition is the world's oldest badminton tournament and is still held once a year in England.", "Ancient civilizations in Greece, China, and India all played similar games featuring a shuttlecock and rackets.", "Amazingly, the shuttlecock can reach speeds of over 320 kilometers per hour.", "In the Paris 2024 Olympics, Taiwanese badminton players Lee Yang and Wang Chi-lin won gold in men's doubles.", "These officers brought the game back to England, where it was introduced at a party held by the Duke of Beaufort at his home, Badminton House, in 1873."]$r$::jsonb, $r$"Ancient civilizations in Greece, China, and India all played similar games featuring a shuttlecock and rackets."$r$::jsonb, $r$正確答案：(B)Ancient civilizations in Greece, China, and India all played similar games featuring a shuttlecock and rackets.。$r$, $r${"paperNumber": 66, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "65-68"}$r$::jsonb, $r$d1a8b42352af41240e4c3dd187aa3bd9f661204565a691e390d2d61b51bee88f$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d1a8b42352af41240e4c3dd187aa3bd9f661204565a691e390d2d61b51bee88f$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-68 題】
Badminton became an official Olympic sport in the Barcelona 1992 Olympics. Since then, it has become one of the most anticipated events, especially in Asian countries like Indonesia, Malaysia, and Japan. __65__ It further solidifies badminton's popularity in Taiwan. Badminton is a fast-paced racket sport and has a rich history that dates back centuries. __66__ However, the modern version of badminton that we know today began to take shape in British India during the 19th century. An early form of the game was called poona, named after the city of Pune (formerly Poona) in India. British Army officers stationed in Pune played it as a recreational activity. __67__ It was there that the game received the name badminton. Badminton caught on quickly in England and got its first set of written rules in 1877. It got its start as a competitive sport in 1899, when the first All England Open Badminton Championships were held. __68__ Badminton's fast pace and unique history make it a beloved sport. Its continued fondness and prevalence show that badminton is likely to remain a favorite in both recreational and competitive circles.

British Army officers stationed in Pune played it as a recreational activity. __67__ It was there that the game received the name badminton.$r$, $r$["This competition is the world's oldest badminton tournament and is still held once a year in England.", "Ancient civilizations in Greece, China, and India all played similar games featuring a shuttlecock and rackets.", "Amazingly, the shuttlecock can reach speeds of over 320 kilometers per hour.", "In the Paris 2024 Olympics, Taiwanese badminton players Lee Yang and Wang Chi-lin won gold in men's doubles.", "These officers brought the game back to England, where it was introduced at a party held by the Duke of Beaufort at his home, Badminton House, in 1873."]$r$::jsonb, $r$"These officers brought the game back to England, where it was introduced at a party held by the Duke of Beaufort at his home, Badminton House, in 1873."$r$::jsonb, $r$正確答案：(E)These officers brought the game back to England, where it was introduced at a party held by the Duke of Beaufort at his home, Badminton House, in 1873.。$r$, $r${"paperNumber": 67, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "65-68"}$r$::jsonb, $r$fe484b53b8968fec933a90c1f116367ed2273a341bb4f0cd2993610856e2e3d2$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fe484b53b8968fec933a90c1f116367ed2273a341bb4f0cd2993610856e2e3d2$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 65-68 題】
Badminton became an official Olympic sport in the Barcelona 1992 Olympics. Since then, it has become one of the most anticipated events, especially in Asian countries like Indonesia, Malaysia, and Japan. __65__ It further solidifies badminton's popularity in Taiwan. Badminton is a fast-paced racket sport and has a rich history that dates back centuries. __66__ However, the modern version of badminton that we know today began to take shape in British India during the 19th century. An early form of the game was called poona, named after the city of Pune (formerly Poona) in India. British Army officers stationed in Pune played it as a recreational activity. __67__ It was there that the game received the name badminton. Badminton caught on quickly in England and got its first set of written rules in 1877. It got its start as a competitive sport in 1899, when the first All England Open Badminton Championships were held. __68__ Badminton's fast pace and unique history make it a beloved sport. Its continued fondness and prevalence show that badminton is likely to remain a favorite in both recreational and competitive circles.

It got its start as a competitive sport in 1899, when the first All England Open Badminton Championships were held. __68__ Badminton's fast pace and unique history make it a beloved sport.$r$, $r$["This competition is the world's oldest badminton tournament and is still held once a year in England.", "Ancient civilizations in Greece, China, and India all played similar games featuring a shuttlecock and rackets.", "Amazingly, the shuttlecock can reach speeds of over 320 kilometers per hour.", "In the Paris 2024 Olympics, Taiwanese badminton players Lee Yang and Wang Chi-lin won gold in men's doubles.", "These officers brought the game back to England, where it was introduced at a party held by the Duke of Beaufort at his home, Badminton House, in 1873."]$r$::jsonb, $r$"This competition is the world's oldest badminton tournament and is still held once a year in England."$r$::jsonb, $r$正確答案：(A)This competition is the world's oldest badminton tournament and is still held once a year in England.。$r$, $r${"paperNumber": 68, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "65-68"}$r$::jsonb, $r$0392ace598d091e35deda64067ea9ad4c713b4e96568723226a85dfba28e0d4f$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0392ace598d091e35deda64067ea9ad4c713b4e96568723226a85dfba28e0d4f$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 69-72 題】
In Taiwan, temples seem to be everywhere, ancestral shrines take pride of place in many homes, and altars can be found in numerous offices and restaurants. While the population is officially 34% Buddhist and 33% Daoist, Chinese "folk religion" has an even greater influence. Marc Moskowitz, an anthropology professor of the University of South Carolina once indicated that most people in Taiwan mix and match religions according to their needs and that they might go to a Buddhist temple for a funeral, a Confucian temple to pray for their child's success in the university entrance exam, and a Daoist temple to pray for better health. This syncretic attitude toward faith is supported by the constitution, which promises free exercise of religion and equal treatment under the law. Moskowitz added that the government's main concern seems to be that people are not exploited financially or, as in the case of funeral strippers, that proper public manners are being upheld. To an outsider, this religious practice might seem to conflict with Taiwan's status as a modern and technologically advanced society. The reason is partly historical, though. While the Communist Party repressed traditional culture, including folk religion, these practices thrived under the Kuomintang (KMT) government in Taiwan. The result is a huge collection of colorful gods such as the Yellow Emperor and beliefs that over time became part of a unifying Chinese tradition. One of the important deities to many Taiwanese is Lui Fang Ma(六房媽), or the Heavenly Holy Mother. To thank her blessings, locals in Yunlin organize an annual festival at which they would take turns to parade her image across the county and offer sacrifices. This event is now unique to Yunlin and is intended to drive away evil spirits and bring good luck. A possibly surprising example of the influence of folk religion on Taiwanese culture is politics. political candidates are seen visiting shrines and temples or making subtle references to religions in an attempt to boost their votes. Given that Buddhism, Daoism, as well as hybrid religious groups that incorporate folkish elements have vast resources in terms of manpower, as well as monetary resources through donations, they inevitably attract political elites to socialize and drum up votes on their behalf. The appeal of folk religion is indeed a powerful and unifying one. It has been the case in China for millennia and in Taiwan for many hundreds of years. Folk religion is now being revived to some extent in China, where traditional beliefs and morality are seen by party leaders as a foundation for social stability.

Which of the following is the main idea of this passage?$r$, $r$["The Communist Party greatly diminished the influence of folk religion on Taiwanese culture.", "The government should make every effort to enact a law that allows people to freely choose their own religion.", "As folk religion is getting more and more popular again, the Chinese government would like to use it to stabilize the society.", "With Taiwanese being open-minded with religious beliefs, folk religion plays an influential role in their daily lives."]$r$::jsonb, $r$"With Taiwanese being open-minded with religious beliefs, folk religion plays an influential role in their daily lives."$r$::jsonb, $r$正確答案：(D)With Taiwanese being open-minded with religious beliefs, folk religion plays an influential role in their daily lives.。$r$, $r${"paperNumber": 69, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "69-72"}$r$::jsonb, $r$45a5e7ab80e26af63ab00c317943b243204699f7565a93652cd22860b70d5b9b$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$45a5e7ab80e26af63ab00c317943b243204699f7565a93652cd22860b70d5b9b$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 69-72 題】
In Taiwan, temples seem to be everywhere, ancestral shrines take pride of place in many homes, and altars can be found in numerous offices and restaurants. While the population is officially 34% Buddhist and 33% Daoist, Chinese "folk religion" has an even greater influence. Marc Moskowitz, an anthropology professor of the University of South Carolina once indicated that most people in Taiwan mix and match religions according to their needs and that they might go to a Buddhist temple for a funeral, a Confucian temple to pray for their child's success in the university entrance exam, and a Daoist temple to pray for better health. This syncretic attitude toward faith is supported by the constitution, which promises free exercise of religion and equal treatment under the law. Moskowitz added that the government's main concern seems to be that people are not exploited financially or, as in the case of funeral strippers, that proper public manners are being upheld. To an outsider, this religious practice might seem to conflict with Taiwan's status as a modern and technologically advanced society. The reason is partly historical, though. While the Communist Party repressed traditional culture, including folk religion, these practices thrived under the Kuomintang (KMT) government in Taiwan. The result is a huge collection of colorful gods such as the Yellow Emperor and beliefs that over time became part of a unifying Chinese tradition. One of the important deities to many Taiwanese is Lui Fang Ma(六房媽), or the Heavenly Holy Mother. To thank her blessings, locals in Yunlin organize an annual festival at which they would take turns to parade her image across the county and offer sacrifices. This event is now unique to Yunlin and is intended to drive away evil spirits and bring good luck. A possibly surprising example of the influence of folk religion on Taiwanese culture is politics. political candidates are seen visiting shrines and temples or making subtle references to religions in an attempt to boost their votes. Given that Buddhism, Daoism, as well as hybrid religious groups that incorporate folkish elements have vast resources in terms of manpower, as well as monetary resources through donations, they inevitably attract political elites to socialize and drum up votes on their behalf. The appeal of folk religion is indeed a powerful and unifying one. It has been the case in China for millennia and in Taiwan for many hundreds of years. Folk religion is now being revived to some extent in China, where traditional beliefs and morality are seen by party leaders as a foundation for social stability.

Which of the following is NOT TRUE according to the passage you read?$r$, $r$["Less than one quarter of the Taiwanese population believes in Chinese folk religions.", "Lui Fang Ma is celebrated in Yunlin County every year to bring in good fortune.", "China under the Communist Party in China repressed traditional culture and folk religion.", "Political candidates would approach folk religion to obtain financial support and gain votes."]$r$::jsonb, $r$"Less than one quarter of the Taiwanese population believes in Chinese folk religions."$r$::jsonb, $r$正確答案：(A)Less than one quarter of the Taiwanese population believes in Chinese folk religions.。$r$, $r${"paperNumber": 70, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "69-72"}$r$::jsonb, $r$7b524e26686478bfaaac9ba6b32d3d8bbeb847ac5ca4e3d23073c740d89f0cb2$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7b524e26686478bfaaac9ba6b32d3d8bbeb847ac5ca4e3d23073c740d89f0cb2$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 69-72 題】
In Taiwan, temples seem to be everywhere, ancestral shrines take pride of place in many homes, and altars can be found in numerous offices and restaurants. While the population is officially 34% Buddhist and 33% Daoist, Chinese "folk religion" has an even greater influence. Marc Moskowitz, an anthropology professor of the University of South Carolina once indicated that most people in Taiwan mix and match religions according to their needs and that they might go to a Buddhist temple for a funeral, a Confucian temple to pray for their child's success in the university entrance exam, and a Daoist temple to pray for better health. This syncretic attitude toward faith is supported by the constitution, which promises free exercise of religion and equal treatment under the law. Moskowitz added that the government's main concern seems to be that people are not exploited financially or, as in the case of funeral strippers, that proper public manners are being upheld. To an outsider, this religious practice might seem to conflict with Taiwan's status as a modern and technologically advanced society. The reason is partly historical, though. While the Communist Party repressed traditional culture, including folk religion, these practices thrived under the Kuomintang (KMT) government in Taiwan. The result is a huge collection of colorful gods such as the Yellow Emperor and beliefs that over time became part of a unifying Chinese tradition. One of the important deities to many Taiwanese is Lui Fang Ma(六房媽), or the Heavenly Holy Mother. To thank her blessings, locals in Yunlin organize an annual festival at which they would take turns to parade her image across the county and offer sacrifices. This event is now unique to Yunlin and is intended to drive away evil spirits and bring good luck. A possibly surprising example of the influence of folk religion on Taiwanese culture is politics. political candidates are seen visiting shrines and temples or making subtle references to religions in an attempt to boost their votes. Given that Buddhism, Daoism, as well as hybrid religious groups that incorporate folkish elements have vast resources in terms of manpower, as well as monetary resources through donations, they inevitably attract political elites to socialize and drum up votes on their behalf. The appeal of folk religion is indeed a powerful and unifying one. It has been the case in China for millennia and in Taiwan for many hundreds of years. Folk religion is now being revived to some extent in China, where traditional beliefs and morality are seen by party leaders as a foundation for social stability.

Which of the following words is closest in meaning to "syncretic" in Paragraph 2?$r$, $r$["forgiving", "combining", "competing", "pretending"]$r$::jsonb, $r$"combining"$r$::jsonb, $r$正確答案：(B)combining。$r$, $r${"paperNumber": 71, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "69-72"}$r$::jsonb, $r$325e55b9bbcc52135ba741edacc59c3a7680f2f878a4bd6a1ffe61d7706c08a5$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$325e55b9bbcc52135ba741edacc59c3a7680f2f878a4bd6a1ffe61d7706c08a5$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 69-72 題】
In Taiwan, temples seem to be everywhere, ancestral shrines take pride of place in many homes, and altars can be found in numerous offices and restaurants. While the population is officially 34% Buddhist and 33% Daoist, Chinese "folk religion" has an even greater influence. Marc Moskowitz, an anthropology professor of the University of South Carolina once indicated that most people in Taiwan mix and match religions according to their needs and that they might go to a Buddhist temple for a funeral, a Confucian temple to pray for their child's success in the university entrance exam, and a Daoist temple to pray for better health. This syncretic attitude toward faith is supported by the constitution, which promises free exercise of religion and equal treatment under the law. Moskowitz added that the government's main concern seems to be that people are not exploited financially or, as in the case of funeral strippers, that proper public manners are being upheld. To an outsider, this religious practice might seem to conflict with Taiwan's status as a modern and technologically advanced society. The reason is partly historical, though. While the Communist Party repressed traditional culture, including folk religion, these practices thrived under the Kuomintang (KMT) government in Taiwan. The result is a huge collection of colorful gods such as the Yellow Emperor and beliefs that over time became part of a unifying Chinese tradition. One of the important deities to many Taiwanese is Lui Fang Ma(六房媽), or the Heavenly Holy Mother. To thank her blessings, locals in Yunlin organize an annual festival at which they would take turns to parade her image across the county and offer sacrifices. This event is now unique to Yunlin and is intended to drive away evil spirits and bring good luck. A possibly surprising example of the influence of folk religion on Taiwanese culture is politics. political candidates are seen visiting shrines and temples or making subtle references to religions in an attempt to boost their votes. Given that Buddhism, Daoism, as well as hybrid religious groups that incorporate folkish elements have vast resources in terms of manpower, as well as monetary resources through donations, they inevitably attract political elites to socialize and drum up votes on their behalf. The appeal of folk religion is indeed a powerful and unifying one. It has been the case in China for millennia and in Taiwan for many hundreds of years. Folk religion is now being revived to some extent in China, where traditional beliefs and morality are seen by party leaders as a foundation for social stability.

What does the passage suggest about the future of folk religion in China?$r$, $r$["It is likely to be completely replaced by state-endorsed beliefs.", "It will face stronger suppression due to government opposition.", "Its revival is seen as a tool for enhancing social order and stability.", "It will have minimal influence on Chinese cultural traditions."]$r$::jsonb, $r$"Its revival is seen as a tool for enhancing social order and stability."$r$::jsonb, $r$正確答案：(C)Its revival is seen as a tool for enhancing social order and stability.。$r$, $r${"paperNumber": 72, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "69-72"}$r$::jsonb, $r$8778482dee86864b2a70cb94ad7c71dca1c24aa280c695f54e7bce1964405e2d$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8778482dee86864b2a70cb94ad7c71dca1c24aa280c695f54e7bce1964405e2d$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
Does the death penalty really help to deter crime? While many believe that the ultimate punishment serves as a powerful weapon to combat murder or serious kinds of crimes, data and studies offer a more complex and uncertain picture. The FBI's Uniform Crime Reports indicate that states without the death penalty consistently report lower murder rates than those with it, with this trend becoming more noticeable since 1990. However, these figures raise questions rather than offering definitive answers about whether the presence or absence of the death penalty directly impacts crime rates. Historical examples further challenge the assumption that death penalty reduces violence. Michigan, which abolished the death penalty in 1846, has consistently resisted to bring it back, citing studies showing that states without the death penalty tend to have lower crime rates. A New York Times survey found that 10 of the 12 states without the death penalty have homicide rates below the national average, while about half of the states with the death penalty have rates above it. Over the last two decades, homicide rates in death penalty states have been 48% to 101% higher than in non-death penalty states. Yet, whether this is a cause-and-effect relationship remains open to interpretation. Specific statistical comparisons further complicate the debate. In 1999, the average murder rate in death penalty states was 5.5 per 100,000 people, compared to 3.6 in non-death penalty states. These figures raise doubts about the effectiveness of capital punishment as a deterrent, suggesting that other factors, such as social policies or economic conditions, may play a larger role in shaping crime trends. If the death penalty might not really work to stop crime, what else can be done? Many experts suggest focusing on better education, mental health support, and fairer economic opportunities. These approaches help address problems that can lead to crime in the first place. At the same time, improving the justice system might help prevent crime too. While it's hard to say exactly what reduces crime the most, the evidence makes it clear that the death penalty isn't the only option, and maybe it's not the best one either. While the data challenges the conventional belief that the death penalty prevents murders, it also underscores the need for further study into what truly reduces violent crime.

What central question does the passage seek to answer?$r$, $r$["Whether the death penalty serves as an effective deterrent to crimes such as murder.", "Whether the death penalty is a cost-effective solution for reducing crime rates.", "Whether murder rates tend to be higher in urban areas compared to rural areas.", "Whether Michigan should consider bringing back the death penalty."]$r$::jsonb, $r$"Whether the death penalty serves as an effective deterrent to crimes such as murder."$r$::jsonb, $r$正確答案：(A)Whether the death penalty serves as an effective deterrent to crimes such as murder.。$r$, $r${"paperNumber": 73, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "73-76"}$r$::jsonb, $r$99a13aa1e90f6df634f2d4caf8c4833b4349bde34dfc259191cf99961b7abb74$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$99a13aa1e90f6df634f2d4caf8c4833b4349bde34dfc259191cf99961b7abb74$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
Does the death penalty really help to deter crime? While many believe that the ultimate punishment serves as a powerful weapon to combat murder or serious kinds of crimes, data and studies offer a more complex and uncertain picture. The FBI's Uniform Crime Reports indicate that states without the death penalty consistently report lower murder rates than those with it, with this trend becoming more noticeable since 1990. However, these figures raise questions rather than offering definitive answers about whether the presence or absence of the death penalty directly impacts crime rates. Historical examples further challenge the assumption that death penalty reduces violence. Michigan, which abolished the death penalty in 1846, has consistently resisted to bring it back, citing studies showing that states without the death penalty tend to have lower crime rates. A New York Times survey found that 10 of the 12 states without the death penalty have homicide rates below the national average, while about half of the states with the death penalty have rates above it. Over the last two decades, homicide rates in death penalty states have been 48% to 101% higher than in non-death penalty states. Yet, whether this is a cause-and-effect relationship remains open to interpretation. Specific statistical comparisons further complicate the debate. In 1999, the average murder rate in death penalty states was 5.5 per 100,000 people, compared to 3.6 in non-death penalty states. These figures raise doubts about the effectiveness of capital punishment as a deterrent, suggesting that other factors, such as social policies or economic conditions, may play a larger role in shaping crime trends. If the death penalty might not really work to stop crime, what else can be done? Many experts suggest focusing on better education, mental health support, and fairer economic opportunities. These approaches help address problems that can lead to crime in the first place. At the same time, improving the justice system might help prevent crime too. While it's hard to say exactly what reduces crime the most, the evidence makes it clear that the death penalty isn't the only option, and maybe it's not the best one either. While the data challenges the conventional belief that the death penalty prevents murders, it also underscores the need for further study into what truly reduces violent crime.

According to the passage, what trend is observed in the FBI's Uniform Crime Reports regarding murder rates?$r$, $r$["States with the death penalty have consistently lower murder rates than those without it.", "Murder rates in death penalty states are nearly equal to those in non-death penalty states.", "States without the death penalty consistently report lower murder rates than those with it.", "The murder rates in states without the death penalty have been rising since 1990."]$r$::jsonb, $r$"States without the death penalty consistently report lower murder rates than those with it."$r$::jsonb, $r$正確答案：(C)States without the death penalty consistently report lower murder rates than those with it.。$r$, $r${"paperNumber": 74, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "73-76"}$r$::jsonb, $r$3527403aff1e82155eb5a08d3c859910864b8b3271065c956670ced126fc1b29$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3527403aff1e82155eb5a08d3c859910864b8b3271065c956670ced126fc1b29$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
Does the death penalty really help to deter crime? While many believe that the ultimate punishment serves as a powerful weapon to combat murder or serious kinds of crimes, data and studies offer a more complex and uncertain picture. The FBI's Uniform Crime Reports indicate that states without the death penalty consistently report lower murder rates than those with it, with this trend becoming more noticeable since 1990. However, these figures raise questions rather than offering definitive answers about whether the presence or absence of the death penalty directly impacts crime rates. Historical examples further challenge the assumption that death penalty reduces violence. Michigan, which abolished the death penalty in 1846, has consistently resisted to bring it back, citing studies showing that states without the death penalty tend to have lower crime rates. A New York Times survey found that 10 of the 12 states without the death penalty have homicide rates below the national average, while about half of the states with the death penalty have rates above it. Over the last two decades, homicide rates in death penalty states have been 48% to 101% higher than in non-death penalty states. Yet, whether this is a cause-and-effect relationship remains open to interpretation. Specific statistical comparisons further complicate the debate. In 1999, the average murder rate in death penalty states was 5.5 per 100,000 people, compared to 3.6 in non-death penalty states. These figures raise doubts about the effectiveness of capital punishment as a deterrent, suggesting that other factors, such as social policies or economic conditions, may play a larger role in shaping crime trends. If the death penalty might not really work to stop crime, what else can be done? Many experts suggest focusing on better education, mental health support, and fairer economic opportunities. These approaches help address problems that can lead to crime in the first place. At the same time, improving the justice system might help prevent crime too. While it's hard to say exactly what reduces crime the most, the evidence makes it clear that the death penalty isn't the only option, and maybe it's not the best one either. While the data challenges the conventional belief that the death penalty prevents murders, it also underscores the need for further study into what truly reduces violent crime.

According to the passage, which of the following is NOT TRUE?$r$, $r$["Education, mental health, and economic opportunities are suggested by experts as means to reduce crime.", "The death penalty has been conclusively proven to be effective in reducing crime.", "Evidence suggests that the death penalty may not be the most effective way to deter crime.", "A New York Times survey found homicide rates in death penalty states have been higher than in non-death penalty states."]$r$::jsonb, $r$"The death penalty has been conclusively proven to be effective in reducing crime."$r$::jsonb, $r$正確答案：(B)The death penalty has been conclusively proven to be effective in reducing crime.。$r$, $r${"paperNumber": 75, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "73-76"}$r$::jsonb, $r$7a585680d85b046cef3f713dd0501aa653ebb4753911656496bbfe0d3379f3fc$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7a585680d85b046cef3f713dd0501aa653ebb4753911656496bbfe0d3379f3fc$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
Does the death penalty really help to deter crime? While many believe that the ultimate punishment serves as a powerful weapon to combat murder or serious kinds of crimes, data and studies offer a more complex and uncertain picture. The FBI's Uniform Crime Reports indicate that states without the death penalty consistently report lower murder rates than those with it, with this trend becoming more noticeable since 1990. However, these figures raise questions rather than offering definitive answers about whether the presence or absence of the death penalty directly impacts crime rates. Historical examples further challenge the assumption that death penalty reduces violence. Michigan, which abolished the death penalty in 1846, has consistently resisted to bring it back, citing studies showing that states without the death penalty tend to have lower crime rates. A New York Times survey found that 10 of the 12 states without the death penalty have homicide rates below the national average, while about half of the states with the death penalty have rates above it. Over the last two decades, homicide rates in death penalty states have been 48% to 101% higher than in non-death penalty states. Yet, whether this is a cause-and-effect relationship remains open to interpretation. Specific statistical comparisons further complicate the debate. In 1999, the average murder rate in death penalty states was 5.5 per 100,000 people, compared to 3.6 in non-death penalty states. These figures raise doubts about the effectiveness of capital punishment as a deterrent, suggesting that other factors, such as social policies or economic conditions, may play a larger role in shaping crime trends. If the death penalty might not really work to stop crime, what else can be done? Many experts suggest focusing on better education, mental health support, and fairer economic opportunities. These approaches help address problems that can lead to crime in the first place. At the same time, improving the justice system might help prevent crime too. While it's hard to say exactly what reduces crime the most, the evidence makes it clear that the death penalty isn't the only option, and maybe it's not the best one either. While the data challenges the conventional belief that the death penalty prevents murders, it also underscores the need for further study into what truly reduces violent crime.

Which of the following best describes the chart below?$r$, $r$["It demonstrates the effectiveness of the death penalty in reducing murder rates.", "It tracks the exact number of murders committed by individuals in each state.", "It shows the gradual removal of the death penalty in various states over time.", "It illustrates that murder rates are higher in states with the death penalty compared to those without, across most years from 1990 to 2020."]$r$::jsonb, $r$"It illustrates that murder rates are higher in states with the death penalty compared to those without, across most years from 1990 to 2020."$r$::jsonb, $r$正確答案：(D)It illustrates that murder rates are higher in states with the death penalty compared to those without, across most years from 1990 to 2020.。$r$, $r${"paperNumber": 76, "paper": "明倫高中 113 學年度第 1 學期期末考 二年級英文科試題卷", "source": "minglun-113-1-g2", "group": "73-76", "images": [{"src": "/english-mazu-q76-chart.png", "alt": "第 76 題圖：Murder Rates in Death Penalty and Non-Death Penalty States，1990–2020 年各州謀殺率（每十萬人）長條圖；黑色為 Death Penalty 州，灰色為 No Death Penalty 州"}]}$r$::jsonb, $r$e773800790e1a92aa6acc7bc7030bfe7f5973831c9afd1446e262beab02e09d5$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e773800790e1a92aa6acc7bc7030bfe7f5973831c9afd1446e262beab02e09d5$r$);

-- Part II Vocabulary 1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$This latest-developed computer program won a lot of praises because it can ＿＿＿＿ acquire some skills for a simple design problem and fix it where the program goes wrong.$r$, $r$[]$r$::jsonb, $r$["automatically"]$r$::jsonb, $r$正確答案：automatically。$r$, $r${"blanks": [{"hint": "a______ly", "points": 1, "answers": ["automatically"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$ff3adad8cdc8ee909cdd7cabccec003503b817d7c32216545ee03d0df7259606$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ff3adad8cdc8ee909cdd7cabccec003503b817d7c32216545ee03d0df7259606$r$);

-- Part II Vocabulary 2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Before the election, many voters eagerly debated which of the candidates would ＿＿＿＿ as the winner; however, the result surprised everyone as the outcome was completely unexpected.$r$, $r$[]$r$::jsonb, $r$["emerge"]$r$::jsonb, $r$正確答案：emerge。$r$, $r${"blanks": [{"hint": "e______e", "points": 1, "answers": ["emerge"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$72f73cd0bd698cc21a029f88484ed3080f12d049416e299b115b08cb83d28af1$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$72f73cd0bd698cc21a029f88484ed3080f12d049416e299b115b08cb83d28af1$r$);

-- Part II Vocabulary 3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The ＿＿＿＿ of our trip to Japan was going to Fuji Mountains, which offers fantastic views.$r$, $r$[]$r$::jsonb, $r$["highlight"]$r$::jsonb, $r$正確答案：highlight。$r$, $r${"blanks": [{"hint": "h______t", "points": 1, "answers": ["highlight"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$1f6ea6e82e466f90f961d5214badccbb925b2394cab8ec592f30b667006bf3b8$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1f6ea6e82e466f90f961d5214badccbb925b2394cab8ec592f30b667006bf3b8$r$);

-- Part II Vocabulary 4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$It's difficult to ＿＿＿＿ these data without knowing how they were collected.$r$, $r$[]$r$::jsonb, $r$["interpret"]$r$::jsonb, $r$正確答案：interpret。$r$, $r${"blanks": [{"hint": "in______t", "points": 1, "answers": ["interpret"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$c5fb8b7da7f6c2324c34340eb7cd29eac83a8fb2c283787d5435ce34b526ad5f$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c5fb8b7da7f6c2324c34340eb7cd29eac83a8fb2c283787d5435ce34b526ad5f$r$);

-- Part II Vocabulary 5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Johnson earns forty thousand a month. Although it's not a big salary, it's ＿＿＿＿ for his needs so far.$r$, $r$[]$r$::jsonb, $r$["adequate"]$r$::jsonb, $r$正確答案：adequate。$r$, $r${"blanks": [{"hint": "a______e", "points": 1, "answers": ["adequate"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$316a904d22b45e8466fd08e75d46021ab86e28a6f5046ad46d456734cea4dd34$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$316a904d22b45e8466fd08e75d46021ab86e28a6f5046ad46d456734cea4dd34$r$);

-- Part II Vocabulary 6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The main reason that contributed to his success is his ＿＿＿＿ for his wor, which can be seen in his punctuality to work and dedication to perfection in what he does.$r$, $r$[]$r$::jsonb, $r$["enthusiasm"]$r$::jsonb, $r$正確答案：enthusiasm。$r$, $r${"blanks": [{"hint": "e______m", "points": 1, "answers": ["enthusiasm"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$46e50aa890f88d16596d00e30a9ae561b7ec8bf87f7e0b0795e93875404a93ab$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$46e50aa890f88d16596d00e30a9ae561b7ec8bf87f7e0b0795e93875404a93ab$r$);

-- Part II Vocabulary 7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$A ＿＿＿＿ of people gathered around the speaker trying to ask him questions.$r$, $r$[]$r$::jsonb, $r$["throng"]$r$::jsonb, $r$正確答案：throng。$r$, $r${"blanks": [{"hint": "t______g", "points": 1, "answers": ["throng"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$ca4f330e9fdd9863002333a57ab85faa4b99a91be748468b22cea4fa8dfee9c9$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca4f330e9fdd9863002333a57ab85faa4b99a91be748468b22cea4fa8dfee9c9$r$);

-- Part II Vocabulary 8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The plot of the novel is so ＿＿＿＿ that I had to read it several times to fully understand what was happening in the story.$r$, $r$[]$r$::jsonb, $r$["complex"]$r$::jsonb, $r$正確答案：complex。$r$, $r${"blanks": [{"hint": "c______x", "points": 1, "answers": ["complex"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$18b64dcaed2cefe1762b28803de9cc4928d3ef1e18a4460a591fad0e891a5011$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$18b64dcaed2cefe1762b28803de9cc4928d3ef1e18a4460a591fad0e891a5011$r$);

-- Part II Vocabulary 9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Under no ＿＿＿＿ should we get addicted to drugs because they will definitely ruin our life and health.$r$, $r$[]$r$::jsonb, $r$["circumstances"]$r$::jsonb, $r$正確答案：circumstances。$r$, $r${"blanks": [{"hint": "c______ces", "points": 1, "answers": ["circumstances"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$c2592209e95bc4bbe5156fd5468ab9979270db6f9ff1be8f43c28eab29d9af15$r$, now() + (84 * interval '1 second'), now() + (84 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c2592209e95bc4bbe5156fd5468ab9979270db6f9ff1be8f43c28eab29d9af15$r$);

-- Part II Vocabulary 10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$TSMC (台積電) is ＿＿＿＿ one of the best technology companies worldwide, and it is also responsible for more than 50% of the chip manufacturing.$r$, $r$[]$r$::jsonb, $r$["undoubtedly"]$r$::jsonb, $r$正確答案：undoubtedly。$r$, $r${"blanks": [{"hint": "u______edly", "points": 1, "answers": ["undoubtedly"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$584e92f06b873be986716ecc535d4169f7d3f5ce9da53adf2fcde6a03c83b359$r$, now() + (85 * interval '1 second'), now() + (85 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$584e92f06b873be986716ecc535d4169f7d3f5ce9da53adf2fcde6a03c83b359$r$);

-- Part II Vocabulary 11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Although the project is still in the ＿＿＿＿ stage, significant progress has been made in laying the foundation for its future success.$r$, $r$[]$r$::jsonb, $r$["initial"]$r$::jsonb, $r$正確答案：initial。$r$, $r${"blanks": [{"hint": "i______l", "points": 1, "answers": ["initial"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$41d3b4c57577d6d0c030132936f0353a863834024782d60b4a6dac1538a7aebc$r$, now() + (86 * interval '1 second'), now() + (86 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$41d3b4c57577d6d0c030132936f0353a863834024782d60b4a6dac1538a7aebc$r$);

-- Part II Vocabulary 12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$龍騰版課本 L7-L9、全冊 Sentence Patterns & Language in Use、Review 3、A11+雜誌十二月第三,四周及一月第一,二周（Dec. 16~Jan. 20）$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$I had taught my grandmother how to ＿＿＿＿ the remote control more than five times, but she still couldn't get it.$r$, $r$[]$r$::jsonb, $r$["operate"]$r$::jsonb, $r$正確答案：operate。$r$, $r${"blanks": [{"hint": "o______e", "points": 1, "answers": ["operate"]}], "paperNumber": "113-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$d11d109511e31d15727f159051739315757b800c188e9343b54454e9969e0af4$r$, now() + (87 * interval '1 second'), now() + (87 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d11d109511e31d15727f159051739315757b800c188e9343b54454e9969e0af4$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7dddcf510ba60be62fcc6db114e85c4e2f6c555fcd4a0db9d157e1df0837394b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$455703067342e0493c950ed98783e6d01293736aa72b4ccb4b81b6655efdbeb0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c285fa729bf9275d4861378c66cc1ae636016f41807157bd443e851aee79e962$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2254983a96b9dedfd05365b2c41772cc906bd06721bf7523a783fdb49d84cc83$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d4b9fa5922fb1b6dfa40f1cdeb3b135e54c6e52215e8d3c89abdd3b85f32746b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1edb2d7dfd2f552b44468cae8205e84623a809d852d7d01e880eb04971b95dad$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e57a5198a4b56122ff1f616b050df79e8ba2aa806474a8713d0f4fb27324c512$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4e61dc640c65d1d01406fb4c616b504bea8151957b06776b6ec502d7f81efd57$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$accfc33abe2b567b3c0a96255aa150a907f78c7210c616372021ba33b48b55a9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c69a4f66fb1c6e7f0d23ff918f1bd7b8506223d802d0ff09c6e83f9900496b6c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dc5b9d9e2e676be3419d66bdeff5e88bdbbf14a2aa00dfb706ab11d99fb1f4f5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$417b9759d42b84803e081730729e55d62d8d321402b891c651dd5a149e970f11$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f5d7893202ef780fb9da0a771d0cc55fee964d3476423fbf6ed12ef2b5babd3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$615a4c0964c056768cfd12fb693d49506de8134fa252a0b4256127756cb4fcbe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d8ff86bb1aa006778e1583bb8b521874f2589ffb4e5980fdf85cc4e9076ecf21$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e25f69ed7e290fbfa1993086bf3fba199a62961c147a19833b06e8e0b7e7850b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$355e4cf915e8384701129b590c0f74036ac6cf3081867e797ecd82c4b02a4a70$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1cad1d7a2caa904857fa108db3fbb4429ad2979b1e47758042799fadc5d53131$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$665034cd2753b8a8cd57059c1bca043480d83b60b23eae9c85709e0f3f1f80ca$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7422bb20dbbe98793fa6faa91868d3634ce0f244fe0fd2357eea7596fb5a1d7a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$df4d4db9843820e2bc6a9d86858805d42b0a8824263a7b251c7fa45bf22df7a7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f49a8ed767c6036a6a29bb44f73908cad005788519d7445ab7da645446e4ff1c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2ce0f0595143ae0215bf8415f215bc3dd025b8db251e19922821e9ac450fb02$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ac62d8afab562b25dc2fccbd0c021803e992dda25824f3ad74fdcb6960d213e4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1a40e2d7da9c5f1790b54c086e1af0529d979d9d887c1a863fcedbdf220bb3ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$86868f453cac54fd15559aabdd91cdbdefd4accff33bfb74d2701cf8d1141919$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$23f4b8c2cbddb53e0517d48f5b7c793f03c245ba29736a28903cb9a0b1a0b0fe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$24aa05b898645a6cf769d8f08020e4fae36da2fc16617fc87f8332b9bd24f2c4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$709f40f77ab5416106bea85a90a6b7aa25e10ba99e9258d90f9f837b0f708853$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0a9a8d11a519b2f1a128ee9c4116076aca6843358ca318c88782d7c78f7fcb9f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3756c89d13de297f47746b2a08801d934945db53ef68a26ec2c58398bff99d51$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bb08e32783143d7f87416bee9fa8f88907c457ed30dd03f9bd3ddf414945bc6c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$70ca3bb1c12b66cd8efa7a13149c59d3169bbee4d071b17feedcb31c6a790d41$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b2ca6e7ffcd5cd9e15eed987ff2400ea0583685d970dfc8b5e4d7cf359fbb249$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae54687d1f2fad3f175d14fb3af152f5a09d75aef04bc026ba075811f1e1f6f0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$12df8a455a2dd4c1bded73fc428fb70827102ebbdd5d8fbfbaae2d13453f0d9a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ec918151516fed716b928651aa3e24f119971372d7719b9927e4a091b338d2c3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a821bc1a7adfb62c63ebad36095519aecad25c835e1fbe4b89adfa8275dc866e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a3141579c09a5bf759f4668f161d6e2e7f7bbf87edb380360acccfa97f771430$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cc1535f24cb4e4b5d676d1436e64a7f6160722987b55f1f6211aa24d1a1a7113$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$69815c2752519cb91ea10392b817c249c3531c08d864b3b003cdc31277ecd4e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$504e8f5373878a9cb80f16499cc20407a708b9f9d4365176e7b9ea68c9d8e70e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b001ebfe8e18d2352c6b19dfef5e62747658432f97d8b8af276967d0975fda0b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e53ff1e1c93b98b8bf6988b3a47a10bb49eefe17ce4e3be2b460e208ebadfffe$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1cf002296519bd4424cb96d761bcafc294c9e35f229293e661e76b72b9847d3d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e1ae75977084875c581e4d68c83b2420693071dc4ec5f1083fd37f2ee81ed38e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4005aeec856fcf855beef63bf2ac86dd6392de751876c3659b083e701c1558d9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$62f25e8e7e4933ca2da3e9f1065472e98ee26701accf9b86d762fdf7e74e0359$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b64287d205d66e94f8aa69f4dc2897251b84874cd4be72cffc59ac8ddcd1739d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e96c29f6c01c4b50c31004543a0e196d269d99d79a74fcf964cf9324470c3266$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$22fca976430d47048bf4ed0c437461426d66a0b1aa4a56ca9361d9fd8b763b09$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$981f2d88f93ad1d8e91e8216c8f70a4e556e5cc23b7b8961d03f88fe942b3330$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5684bee77dfd94a13e1d7a9d0e8d3a09d4327857caa4146a80d477f501b96d27$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d66a31a4aa6cdd704aa43fb61bbc15e6420d188a702985baa6bde90dbba60e49$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$24357784898f0dd319b07d7b35fc4fb0084f3aa08c2e657268d2f86f39c957b9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$34e9fb5b36c0b1f235519198a0a015cf2146e7221280024a993c69e166316754$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$90a92a197a75ae041db6956db28ef8e4a4ef3e1ebae2d688545d4a77d892562f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8734960c34b2d1e09b1bdbbae94fa6a8a334287034257458e9de3ed1292642eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$143e39f4ba420d485942e5be8da08bee0ea5b979a76f281b362575dbcfdc01da$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$79aae0828fce41d1e71fac36802997df49666986e1cff7a9b3bb1d40e69bca9f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b5e6276c8948a51a78c3de7f27aab033e8ccabbc8e344547a0721ef8204cc94$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2a69be4185d753d2b94099bee252e7a2014d2a8f6281588e78ae5b0d59f9ddef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f777635bf036c1edd0eeaf325876e643cefbd687feb9d32ad39b650e7ae0ec36$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$12b3fc5e1ab9e1a58feb896e516622572192507efc0c210e6043f46ededa3737$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c7690210ceffd555e5734df4335e8fd73d0ce2ae30f4fd27ecba3e38aabb9e98$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d1a8b42352af41240e4c3dd187aa3bd9f661204565a691e390d2d61b51bee88f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fe484b53b8968fec933a90c1f116367ed2273a341bb4f0cd2993610856e2e3d2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0392ace598d091e35deda64067ea9ad4c713b4e96568723226a85dfba28e0d4f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$45a5e7ab80e26af63ab00c317943b243204699f7565a93652cd22860b70d5b9b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7b524e26686478bfaaac9ba6b32d3d8bbeb847ac5ca4e3d23073c740d89f0cb2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$325e55b9bbcc52135ba741edacc59c3a7680f2f878a4bd6a1ffe61d7706c08a5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8778482dee86864b2a70cb94ad7c71dca1c24aa280c695f54e7bce1964405e2d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99a13aa1e90f6df634f2d4caf8c4833b4349bde34dfc259191cf99961b7abb74$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3527403aff1e82155eb5a08d3c859910864b8b3271065c956670ced126fc1b29$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7a585680d85b046cef3f713dd0501aa653ebb4753911656496bbfe0d3379f3fc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e773800790e1a92aa6acc7bc7030bfe7f5973831c9afd1446e262beab02e09d5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ff3adad8cdc8ee909cdd7cabccec003503b817d7c32216545ee03d0df7259606$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$72f73cd0bd698cc21a029f88484ed3080f12d049416e299b115b08cb83d28af1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1f6ea6e82e466f90f961d5214badccbb925b2394cab8ec592f30b667006bf3b8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c5fb8b7da7f6c2324c34340eb7cd29eac83a8fb2c283787d5435ce34b526ad5f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$316a904d22b45e8466fd08e75d46021ab86e28a6f5046ad46d456734cea4dd34$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$46e50aa890f88d16596d00e30a9ae561b7ec8bf87f7e0b0795e93875404a93ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca4f330e9fdd9863002333a57ab85faa4b99a91be748468b22cea4fa8dfee9c9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$18b64dcaed2cefe1762b28803de9cc4928d3ef1e18a4460a591fad0e891a5011$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c2592209e95bc4bbe5156fd5468ab9979270db6f9ff1be8f43c28eab29d9af15$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$584e92f06b873be986716ecc535d4169f7d3f5ce9da53adf2fcde6a03c83b359$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$41d3b4c57577d6d0c030132936f0353a863834024782d60b4a6dac1538a7aebc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$0fefbfda-1773-4001-815f-0d9713692fee$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:3471c748-5f45-4333-b6e8-548f269ace66", "source": "minglun-113-1-g2"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d11d109511e31d15727f159051739315757b800c188e9343b54454e9969e0af4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 1, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7dddcf510ba60be62fcc6db114e85c4e2f6c555fcd4a0db9d157e1df0837394b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 2, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$455703067342e0493c950ed98783e6d01293736aa72b4ccb4b81b6655efdbeb0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 3, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c285fa729bf9275d4861378c66cc1ae636016f41807157bd443e851aee79e962$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 4, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2254983a96b9dedfd05365b2c41772cc906bd06721bf7523a783fdb49d84cc83$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 5, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d4b9fa5922fb1b6dfa40f1cdeb3b135e54c6e52215e8d3c89abdd3b85f32746b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 6, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1edb2d7dfd2f552b44468cae8205e84623a809d852d7d01e880eb04971b95dad$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 7, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e57a5198a4b56122ff1f616b050df79e8ba2aa806474a8713d0f4fb27324c512$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 8, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4e61dc640c65d1d01406fb4c616b504bea8151957b06776b6ec502d7f81efd57$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 9, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$accfc33abe2b567b3c0a96255aa150a907f78c7210c616372021ba33b48b55a9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 10, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c69a4f66fb1c6e7f0d23ff918f1bd7b8506223d802d0ff09c6e83f9900496b6c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 11, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dc5b9d9e2e676be3419d66bdeff5e88bdbbf14a2aa00dfb706ab11d99fb1f4f5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 12, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$417b9759d42b84803e081730729e55d62d8d321402b891c651dd5a149e970f11$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 13, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f5d7893202ef780fb9da0a771d0cc55fee964d3476423fbf6ed12ef2b5babd3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 14, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$615a4c0964c056768cfd12fb693d49506de8134fa252a0b4256127756cb4fcbe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 15, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d8ff86bb1aa006778e1583bb8b521874f2589ffb4e5980fdf85cc4e9076ecf21$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 16, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e25f69ed7e290fbfa1993086bf3fba199a62961c147a19833b06e8e0b7e7850b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 17, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$355e4cf915e8384701129b590c0f74036ac6cf3081867e797ecd82c4b02a4a70$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 18, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1cad1d7a2caa904857fa108db3fbb4429ad2979b1e47758042799fadc5d53131$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 19, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$665034cd2753b8a8cd57059c1bca043480d83b60b23eae9c85709e0f3f1f80ca$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 20, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7422bb20dbbe98793fa6faa91868d3634ce0f244fe0fd2357eea7596fb5a1d7a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 21, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$df4d4db9843820e2bc6a9d86858805d42b0a8824263a7b251c7fa45bf22df7a7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 22, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f49a8ed767c6036a6a29bb44f73908cad005788519d7445ab7da645446e4ff1c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 23, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2ce0f0595143ae0215bf8415f215bc3dd025b8db251e19922821e9ac450fb02$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 24, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ac62d8afab562b25dc2fccbd0c021803e992dda25824f3ad74fdcb6960d213e4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 25, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1a40e2d7da9c5f1790b54c086e1af0529d979d9d887c1a863fcedbdf220bb3ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 26, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$86868f453cac54fd15559aabdd91cdbdefd4accff33bfb74d2701cf8d1141919$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 27, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$23f4b8c2cbddb53e0517d48f5b7c793f03c245ba29736a28903cb9a0b1a0b0fe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 28, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$24aa05b898645a6cf769d8f08020e4fae36da2fc16617fc87f8332b9bd24f2c4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 29, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$709f40f77ab5416106bea85a90a6b7aa25e10ba99e9258d90f9f837b0f708853$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 30, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0a9a8d11a519b2f1a128ee9c4116076aca6843358ca318c88782d7c78f7fcb9f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 31, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3756c89d13de297f47746b2a08801d934945db53ef68a26ec2c58398bff99d51$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 32, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bb08e32783143d7f87416bee9fa8f88907c457ed30dd03f9bd3ddf414945bc6c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 33, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$70ca3bb1c12b66cd8efa7a13149c59d3169bbee4d071b17feedcb31c6a790d41$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 34, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b2ca6e7ffcd5cd9e15eed987ff2400ea0583685d970dfc8b5e4d7cf359fbb249$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 35, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae54687d1f2fad3f175d14fb3af152f5a09d75aef04bc026ba075811f1e1f6f0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 36, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$12df8a455a2dd4c1bded73fc428fb70827102ebbdd5d8fbfbaae2d13453f0d9a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 37, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ec918151516fed716b928651aa3e24f119971372d7719b9927e4a091b338d2c3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 38, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a821bc1a7adfb62c63ebad36095519aecad25c835e1fbe4b89adfa8275dc866e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 39, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a3141579c09a5bf759f4668f161d6e2e7f7bbf87edb380360acccfa97f771430$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 40, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cc1535f24cb4e4b5d676d1436e64a7f6160722987b55f1f6211aa24d1a1a7113$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 41, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$69815c2752519cb91ea10392b817c249c3531c08d864b3b003cdc31277ecd4e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 42, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$504e8f5373878a9cb80f16499cc20407a708b9f9d4365176e7b9ea68c9d8e70e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 43, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b001ebfe8e18d2352c6b19dfef5e62747658432f97d8b8af276967d0975fda0b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 44, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e53ff1e1c93b98b8bf6988b3a47a10bb49eefe17ce4e3be2b460e208ebadfffe$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 45, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1cf002296519bd4424cb96d761bcafc294c9e35f229293e661e76b72b9847d3d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 46, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e1ae75977084875c581e4d68c83b2420693071dc4ec5f1083fd37f2ee81ed38e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 47, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4005aeec856fcf855beef63bf2ac86dd6392de751876c3659b083e701c1558d9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 48, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$62f25e8e7e4933ca2da3e9f1065472e98ee26701accf9b86d762fdf7e74e0359$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 49, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b64287d205d66e94f8aa69f4dc2897251b84874cd4be72cffc59ac8ddcd1739d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 50, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e96c29f6c01c4b50c31004543a0e196d269d99d79a74fcf964cf9324470c3266$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 51, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$22fca976430d47048bf4ed0c437461426d66a0b1aa4a56ca9361d9fd8b763b09$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 52, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$981f2d88f93ad1d8e91e8216c8f70a4e556e5cc23b7b8961d03f88fe942b3330$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 53, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5684bee77dfd94a13e1d7a9d0e8d3a09d4327857caa4146a80d477f501b96d27$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 54, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d66a31a4aa6cdd704aa43fb61bbc15e6420d188a702985baa6bde90dbba60e49$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 55, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$24357784898f0dd319b07d7b35fc4fb0084f3aa08c2e657268d2f86f39c957b9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 56, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$34e9fb5b36c0b1f235519198a0a015cf2146e7221280024a993c69e166316754$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 57, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$90a92a197a75ae041db6956db28ef8e4a4ef3e1ebae2d688545d4a77d892562f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 58, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8734960c34b2d1e09b1bdbbae94fa6a8a334287034257458e9de3ed1292642eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 59, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$143e39f4ba420d485942e5be8da08bee0ea5b979a76f281b362575dbcfdc01da$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 60, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$79aae0828fce41d1e71fac36802997df49666986e1cff7a9b3bb1d40e69bca9f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 61, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b5e6276c8948a51a78c3de7f27aab033e8ccabbc8e344547a0721ef8204cc94$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 62, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2a69be4185d753d2b94099bee252e7a2014d2a8f6281588e78ae5b0d59f9ddef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 63, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f777635bf036c1edd0eeaf325876e643cefbd687feb9d32ad39b650e7ae0ec36$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 64, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$12b3fc5e1ab9e1a58feb896e516622572192507efc0c210e6043f46ededa3737$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 65, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c7690210ceffd555e5734df4335e8fd73d0ce2ae30f4fd27ecba3e38aabb9e98$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 66, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d1a8b42352af41240e4c3dd187aa3bd9f661204565a691e390d2d61b51bee88f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 67, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fe484b53b8968fec933a90c1f116367ed2273a341bb4f0cd2993610856e2e3d2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 68, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0392ace598d091e35deda64067ea9ad4c713b4e96568723226a85dfba28e0d4f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 69, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$45a5e7ab80e26af63ab00c317943b243204699f7565a93652cd22860b70d5b9b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 70, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7b524e26686478bfaaac9ba6b32d3d8bbeb847ac5ca4e3d23073c740d89f0cb2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 71, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$325e55b9bbcc52135ba741edacc59c3a7680f2f878a4bd6a1ffe61d7706c08a5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 72, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8778482dee86864b2a70cb94ad7c71dca1c24aa280c695f54e7bce1964405e2d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 73, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99a13aa1e90f6df634f2d4caf8c4833b4349bde34dfc259191cf99961b7abb74$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 74, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3527403aff1e82155eb5a08d3c859910864b8b3271065c956670ced126fc1b29$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 75, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7a585680d85b046cef3f713dd0501aa653ebb4753911656496bbfe0d3379f3fc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": 76, "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e773800790e1a92aa6acc7bc7030bfe7f5973831c9afd1446e262beab02e09d5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-1", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ff3adad8cdc8ee909cdd7cabccec003503b817d7c32216545ee03d0df7259606$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-2", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$72f73cd0bd698cc21a029f88484ed3080f12d049416e299b115b08cb83d28af1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-3", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1f6ea6e82e466f90f961d5214badccbb925b2394cab8ec592f30b667006bf3b8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-4", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c5fb8b7da7f6c2324c34340eb7cd29eac83a8fb2c283787d5435ce34b526ad5f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-5", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$316a904d22b45e8466fd08e75d46021ab86e28a6f5046ad46d456734cea4dd34$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-6", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$46e50aa890f88d16596d00e30a9ae561b7ec8bf87f7e0b0795e93875404a93ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-7", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca4f330e9fdd9863002333a57ab85faa4b99a91be748468b22cea4fa8dfee9c9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-8", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$18b64dcaed2cefe1762b28803de9cc4928d3ef1e18a4460a591fad0e891a5011$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-9", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c2592209e95bc4bbe5156fd5468ab9979270db6f9ff1be8f43c28eab29d9af15$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-10", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$584e92f06b873be986716ecc535d4169f7d3f5ce9da53adf2fcde6a03c83b359$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-11", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$41d3b4c57577d6d0c030132936f0353a863834024782d60b4a6dac1538a7aebc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 113-1 期末考 英文（二年級）$r$, $r${"paperNumber": "II-12", "source": "minglun-113-1-g2"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d11d109511e31d15727f159051739315757b800c188e9343b54454e9969e0af4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
