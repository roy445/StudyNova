-- 明倫高中 112-1 期末考 英文（三年級）：80 題（54 題單選＋26 題填空），段考衝刺題庫。
-- Source: Wei's own paper (臺北市立明倫高中 112 學年度第 1 學期 三年級期末考
-- 英文科試題卷，範圍 三民課本 L5、L6、空美雜誌 12 月選文、107-110 年歷屆指考
-- 題詞彙，共 6 頁 + 答案表 1 頁）。題目、選項與題組文章逐字轉錄自試卷原文，未改寫、
-- 未改述、未生成任何題目；答案取自試卷答案表（已逐題核對：54 題答案字母
-- 皆對應其選項，無不符）。解析僅為最簡事實：正確選項的字母與其選項原文，不做
-- 推論、不寫分析。
--
-- TITLE: hub name is "高三 上學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次). This replaces the earlier
-- "one meaningful English name" rule; the old title "The Road Not Taken" is retired.
-- The Frost poem + analysis is the paper's largest single-topic block (Q30-46,
-- 17 questions) and its most distinctive passage. School/year/scope live only in
-- this header comment and in question metadata (provenance), never in the title.
--
-- SEMESTER: this paper is 第1學期 (上學期, first semester) per its header,
-- corroborated by the answer-key header (112學年度 第1學期 第01次 期末考);
-- recorded in the working notes (transcription.md + JSON metadata) AND stored
-- as a structured field: hub formalScope "semester": 1 (jsonb, no migration
-- needed; /exam-hubs/available already returns formalScope). 1 = 上學期
-- (first semester), 2 = 下學期. Do NOT use questionBanks.semester (that
-- would need an endpoint change). Decided by the pivot coordinator 2026-12-12.
--
-- SCORE: raw count only. 1 point per auto-scored question (54 single-choice
-- + 26 fill), target 80. The timed-attempt endpoint scores `points` per
-- correct answer (total 80).
-- The paper's own percentages (vocab 15% + cloze 31% + blank-filling 34% +
-- discourse 10% + reading 10%) do not map to uniform integer points per
-- question, so no percentage conversion is attempted.
-- Nothing converts to any other scale, no band / TOEIC / 學測 conversion,
-- no fake content.
--
-- Q79 IMAGE: the paper's cappuccino diagram (legend ESPRESSO/MILK/MILK FOAM +
-- four cup diagrams A-D) is NOT in the repo. Q79 metadata.images points at
-- /the-road-not-taken-q79-cappuccino.png (Wei uploads the file to public/; the
-- <img> hides silently until it exists). Q79's options are the diagram labels
-- ("A"/"B"/"C"/"D") because the paper prints no text options for it.
-- Q73-76 (Discourse Structure) have FOUR sentence options (A-D) on the paper;
-- the options array holds all four. Q35-38 share one set of four poem-line
-- options; each question stores the full set.
--
-- CLOZE / GROUPED STEMS: the paper prints no separate question sentence for
-- cloze / passage-completion / discourse blanks — the blank sits in the
-- passage. Each such question's stem is the verbatim sentence containing its
-- blank (for discourse, the two verbatim sentences around the blank; for the
-- poem lines Q35-38, the two verbatim lines around the blank), so the
-- stem is distinct per question (fingerprints must be unique) and no wording
-- is invented. The full group passage is prefixed as 【第 X-Y 題】 like 0163.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (Q1 -> 0 ... Q80 -> 79), unique across all 80
-- questions in paper order. now() is constant inside one transaction, so
-- without the offset all 80 rows would tie and ORDER BY created_at (the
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
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   Q1-15 Vocabulary: 15; Q16-46 Cloze: 31 (16-29 history of English 14,
--   30-46 Robert Frost / The Road Not Taken 17: 30-34 prose 5, 35-38 poem
--   lines 4, 39-46 poem analysis 8); Q47-72 Blank-Filling: 26 (47-51
--   migrants 5, 52-56 tipping 5, 57-64 Watchmen 8, 65-72 vegetables 8);
--   Q73-76 Discourse Structure (Neuralink): 4; Q77-80 Reading Comprehension
--   (cappuccino): 4. TOTAL paper: 80 questions.
-- TOTAL in this SQL: 80 questions (54 single-choice + 26 fill), 1 hub, 1 bank.
--
-- ANSWER-KEY COVERAGE: all 54 letters read from the paper's PDF p.1
-- answer table (3年級(英文)標準答案表); none guessed. Cross-check (this
-- generator, fail-loud): every answer letter exists in that question's
-- options. Semantic spot-checks pass: e.g. Q35 D / Q36 A / Q37 C / Q38 B
-- restore the Frost poem's real lines in order; Q79 A (three-layer cup:
-- espresso / milk / milk foam) matches the article's 25ml + equal hot milk
-- + milk foam recipe; Q77 A (5, 3, 2, 1, 4) matches the article's topic
-- order (latte ingredients first, cappuccino name origin last).
-- BLANK-FILLING INCLUDED (Q47-72, 26) as type "fill" per the type-build
-- format doc: each stem's __NN__ marker replaced with ＿＿＿＿ (4x U+FF3F),
-- one blank each, hint "" (the paper prints no letter hints), answer =
-- [key_text], 1 pt each, metadata paperNumber "112-1" / paper "The Road
-- Not Taken". Each fill carries metadata.wordBank (its bank's printed
-- option list, display only; Wei 2026-12-12). Keys from the paper's
-- answer table: 47 D migrants, 48 B
-- forced, 49 E tension, 50 A inequality, 51 AB with; 52 AB woven, 53 E
-- moderate, 54 D equals, 55 C craftsman, 56 A rather than; 57 D uncover,
-- 58 B ethical, 59 AC revelation, 60 E paved, 61 AB muscular, 62 AD
-- inspired, 63 C genre, 64 A cement; 65 E recommended, 66 AC nutrition,
-- 67 AB transition, 68 C significance, 69 B attributed, 70 D stereotype,
-- 71 AD altered, 72 A relate to. The AB/AC/AD labels are single option
-- labels in each bank, not multi-select answers.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$高三 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷：管理員匯入的原卷題目$r$, $r$英文$r$, $r$3$r$, $r$senior$r$, $r$exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2$r$, $r$exam$r$, $r${"examHubId": "a261e0e7-c4e3-4211-ac3d-c164a58595e2"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2$r$);

-- Exam hub (published, any school, grade 3, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$a261e0e7-c4e3-4211-ac3d-c164a58595e2$r$::uuid, $r$高三 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 3, $r$期末考$r$, 80, NULL, NULL, $r$published$r$, $r$高三 上學期 第三次段考：80 題（54 題單選＋26 題填空），每題 1 分，滿分 80 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 3, "semester": 1, "subject": "英文", "examNumber": "期末考", "chapters": ["三民課本 L5、L6", "空美雜誌 12 月選文", "107-110 年歷屆指考題詞彙"], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 4800}$r$::jsonb, $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$a261e0e7-c4e3-4211-ac3d-c164a58595e2$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The newly completed Taipei Dome is reported to accommodate around 40,000 people, while Kaohsiung National Dome has a __1__ of 50,000, also the biggest stadium in Taiwan so far.$r$, $r$["shelter", "capacity", "nuisance", "competence"]$r$::jsonb, $r$["capacity"]$r$::jsonb, $r$正確答案：(B)capacity。$r$, $r${"paperNumber": 1, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$2b7ed4bd7f76872d97078af132c580a03dfb59657814a71e0dd5ebb8d3638696$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2b7ed4bd7f76872d97078af132c580a03dfb59657814a71e0dd5ebb8d3638696$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The captain's __2__ enthusiasm and optimism has changed and inspired the whole baseball team, which was previously low in morale, to be more united and confident.$r$, $r$["contagious", "permissible", "ethical", "hostile"]$r$::jsonb, $r$["contagious"]$r$::jsonb, $r$正確答案：(A)contagious。$r$, $r${"paperNumber": 2, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$f428704aa01cc7b5daf6cdd10169f926e7a0b394eec027aa9fde5221074102ef$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f428704aa01cc7b5daf6cdd10169f926e7a0b394eec027aa9fde5221074102ef$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$I have made a table __3__ for ten people tonight in the restaurant. Be sure to come to join us.$r$, $r$["preference", "compromise", "connection", "reservation"]$r$::jsonb, $r$["reservation"]$r$::jsonb, $r$正確答案：(D)reservation。$r$, $r${"paperNumber": 3, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$97abe696d74ffa8af3be334090460903d4eadfb76d74ad166344fa3daec6b690$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$97abe696d74ffa8af3be334090460903d4eadfb76d74ad166344fa3daec6b690$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It generally __4__ a huge sense of pride to most citizens when their country officially legalized same-sex marriage, for only a highly-civilized society puts the well-being of the minorities into serious consideration.$r$, $r$["executed", "triggered", "declared", "mimicked"]$r$::jsonb, $r$["triggered"]$r$::jsonb, $r$正確答案：(B)triggered。$r$, $r${"paperNumber": 4, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$e320d48237ed3aadc89cac239dca67de0fba3b2d4dc0f8dfaded89a0a336ae4f$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e320d48237ed3aadc89cac239dca67de0fba3b2d4dc0f8dfaded89a0a336ae4f$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Many young talents complain that fewer __5__ paid jobs are available in Taiwan than in other advanced countries, such as the US, the UK, and Australia. That's why they prefer to work abroad for a better pay if they have a chance.$r$, $r$["rigidly", "relevantly", "ultimately", "decently"]$r$::jsonb, $r$["decently"]$r$::jsonb, $r$正確答案：(D)decently。$r$, $r${"paperNumber": 5, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$0b3e1b7a10a68dd7722fa33723a578cfe58f27d5a25067ff3a8d8d68922ce018$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b3e1b7a10a68dd7722fa33723a578cfe58f27d5a25067ff3a8d8d68922ce018$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Spectators on the site were all in awe of the energy, __6__, and creativity the Japanese high school marching band, also known as "Orange Devils", demonstrated in their remarkable performance.$r$, $r$["colleague", "ballot", "consent", "momentum"]$r$::jsonb, $r$["momentum"]$r$::jsonb, $r$正確答案：(D)momentum。$r$, $r${"paperNumber": 6, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$e0a1b6ec1426b1a8786b3d8ef4161874da64f392a5d87f91f9cf7015c426ff7a$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e0a1b6ec1426b1a8786b3d8ef4161874da64f392a5d87f91f9cf7015c426ff7a$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Many musicians gathered in the funeral to pay the last __7__ to Mr. Hsu, a successful entrepreneur who had provided long-term financial support and free violins for young talented violinists.$r$, $r$["rehearsal", "property", "tribute", "impulse"]$r$::jsonb, $r$["tribute"]$r$::jsonb, $r$正確答案：(C)tribute。$r$, $r${"paperNumber": 7, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$296d84d56c26ced9e7003ddb2a417dd656c507de64438bf78d5820c9fe09d3e2$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$296d84d56c26ced9e7003ddb2a417dd656c507de64438bf78d5820c9fe09d3e2$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Arrogant men tend to think people, other than themselves, are intellectually __8__, which means lack of brain and simple-minded in plain English. That's why they often treat people rudely.$r$, $r$["sorrowful", "barren", "infectious", "keen"]$r$::jsonb, $r$["barren"]$r$::jsonb, $r$正確答案：(B)barren。$r$, $r${"paperNumber": 8, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$84bdcb33ac6704482cc17dd1efffe3914e5fe024aa7ed7c77ae7834ba879ed38$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$84bdcb33ac6704482cc17dd1efffe3914e5fe024aa7ed7c77ae7834ba879ed38$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Letitia finds it hard to put up with rough manners and __9__ language her friends keep doing and using. Those rude behavior, curses, and improper jokes are really offensive sometimes.$r$, $r$["coarse", "cautious", "flexible", "sturdy"]$r$::jsonb, $r$["coarse"]$r$::jsonb, $r$正確答案：(A)coarse。$r$, $r${"paperNumber": 9, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$5f3b64403a6be930327edac34b94afe355c91eefad12cc5f20420e744f50ac92$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f3b64403a6be930327edac34b94afe355c91eefad12cc5f20420e744f50ac92$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Would you please give us an __10__ promise that you will complete the task on time? A "Thanks for telling me" reply is not clear and precise enough.$r$, $r$["influential", "affordable", "optional", "explicit"]$r$::jsonb, $r$["explicit"]$r$::jsonb, $r$正確答案：(D)explicit。$r$, $r${"paperNumber": 10, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$decb5edc14e4cd166ce9dfaa343ee5776e84d06c30cf640d05b2705748ba461e$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$decb5edc14e4cd166ce9dfaa343ee5776e84d06c30cf640d05b2705748ba461e$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Kenny's dislike toward Barbie __11__ when he got to know her better. Now, they've become close friends.$r$, $r$["diminished", "glistened", "mingled", "humbled"]$r$::jsonb, $r$["diminished"]$r$::jsonb, $r$正確答案：(A)diminished。$r$, $r${"paperNumber": 11, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$50f1f1d1d0b700ef2e06add076e8af6d7a7d63d768d1652c6d8ce38ffc1a504a$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$50f1f1d1d0b700ef2e06add076e8af6d7a7d63d768d1652c6d8ce38ffc1a504a$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The predictions for the housing market next year are rather __12__ due to inflation and the rising unemployment rate.$r$, $r$["muscular", "portable", "grim", "chubby"]$r$::jsonb, $r$["grim"]$r$::jsonb, $r$正確答案：(C)grim。$r$, $r${"paperNumber": 12, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$4935aac6a3cb0d50fa257a44ac1b6056f43115de1b97aa4e74a3e0b572e48066$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4935aac6a3cb0d50fa257a44ac1b6056f43115de1b97aa4e74a3e0b572e48066$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$As a biological child to the CEO, Christina has a(n) __13__ claim for the huge amount of heritage the man left behind.$r$, $r$["legitimate", "unethical", "inclusive", "glittering"]$r$::jsonb, $r$["legitimate"]$r$::jsonb, $r$正確答案：(A)legitimate。$r$, $r${"paperNumber": 13, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$98cf429f4ba93655e36c8f66395edbff0a1c708dc3c9503515441414b82ab865$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$98cf429f4ba93655e36c8f66395edbff0a1c708dc3c9503515441414b82ab865$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$While some people criticize the award-winning painting, named "Emperor's Terms", for being slightly discriminatory against arrogant pedestrians, most of the public in Taiwan approve of the satire that may serve as a __14__ reminder of mutual respect to all road users.$r$, $r$["constructive", "vigorous", "peculiar", "contained"]$r$::jsonb, $r$["constructive"]$r$::jsonb, $r$正確答案：(A)constructive。$r$, $r${"paperNumber": 14, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$bfc1d3e6a37da55e5576e4bbcd62f19577821b4d68a810f1a7027c73c6a9899d$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bfc1d3e6a37da55e5576e4bbcd62f19577821b4d68a810f1a7027c73c6a9899d$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Zack used to be a __15__ gamer who literally spent all his leisure time gaming alone. Now, he decides to engage in more social activities to start a new chapter in his life.$r$, $r$["foul", "solitary", "contradictory", "rippled"]$r$::jsonb, $r$["solitary"]$r$::jsonb, $r$正確答案：(B)solitary。$r$, $r${"paperNumber": 15, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3"}$r$::jsonb, $r$af7086167c7cfcd0c6e20e36495d48248b565dc5ca118974edee675fe541be70$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$af7086167c7cfcd0c6e20e36495d48248b565dc5ca118974edee675fe541be70$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies.$r$, $r$["residing", "to reside", "to be resided", "resided"]$r$::jsonb, $r$["residing"]$r$::jsonb, $r$正確答案：(A)residing。$r$, $r${"paperNumber": 16, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$20fe2da73606289a447488bf2c05df408f7bc07a06800a246666384169794744$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$20fe2da73606289a447488bf2c05df408f7bc07a06800a246666384169794744$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.$r$, $r$["served as", "be served as", "to serve as", "serve as"]$r$::jsonb, $r$["serve as"]$r$::jsonb, $r$正確答案：(D)serve as。$r$, $r${"paperNumber": 17, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$6c8074b551e5af0cf60fb03de5ec0cb694552bce58d890d97758709d68aa1572$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6c8074b551e5af0cf60fb03de5ec0cb694552bce58d890d97758709d68aa1572$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent.$r$, $r$["accounting for", "parting for", "making up with", "taking off"]$r$::jsonb, $r$["accounting for"]$r$::jsonb, $r$正確答案：(A)accounting for。$r$, $r${"paperNumber": 18, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$8466284966929d84adf641592300f05573be4e1d3cc349b67aa456d232b9558b$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8466284966929d84adf641592300f05573be4e1d3cc349b67aa456d232b9558b$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

Indeed, non-native English speakers were almost twice __19__ native speakers.$r$, $r$["no less than", "as numerous as", "no more than", "much as"]$r$::jsonb, $r$["as numerous as"]$r$::jsonb, $r$正確答案：(B)as numerous as。$r$, $r${"paperNumber": 19, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$2931fac1318207029f3cc4ee00a99c8eac062e4c0fe1a3a8653937532a71cd4b$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2931fac1318207029f3cc4ee00a99c8eac062e4c0fe1a3a8653937532a71cd4b$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.$r$, $r$["those", "no matter who", "whoever", "whomever"]$r$::jsonb, $r$["whoever"]$r$::jsonb, $r$正確答案：(C)whoever。$r$, $r${"paperNumber": 20, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$d0d1bc7e35f75c44388a9c66f5ef974237973e83885c7ce0d1566986f1a23af6$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d0d1bc7e35f75c44388a9c66f5ef974237973e83885c7ce0d1566986f1a23af6$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D.$r$, $r$["set apart", "resulted in", "originated from", "ended up in"]$r$::jsonb, $r$["originated from"]$r$::jsonb, $r$正確答案：(C)originated from。$r$, $r${"paperNumber": 21, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$8dfc0a3f2f39e9b2c197f481cbff65d57b15329afe9e5aa851b075ea38a4ff2f$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8dfc0a3f2f39e9b2c197f481cbff65d57b15329afe9e5aa851b075ea38a4ff2f$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being.$r$, $r$["what", "for which", "which", "where"]$r$::jsonb, $r$["what"]$r$::jsonb, $r$正確答案：(A)what。$r$, $r${"paperNumber": 22, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$9b9a508e8f28220b29ccb69775facec60f8c1a92f1f994c8b4b76a7428bfafac$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b9a508e8f28220b29ccb69775facec60f8c1a92f1f994c8b4b76a7428bfafac$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire."$r$, $r$["many of them", "many of which", ",many of which", ",many of whom"]$r$::jsonb, $r$[",many of which"]$r$::jsonb, $r$正確答案：(C),many of which。$r$, $r${"paperNumber": 23, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$67a74e775fe293f37a7371826d7d7e411e3f2bd8019197ee86eda6acdc8082dc$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67a74e775fe293f37a7371826d7d7e411e3f2bd8019197ee86eda6acdc8082dc$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available.$r$, $r$["what", "where", "which", "when"]$r$::jsonb, $r$["when"]$r$::jsonb, $r$正確答案：(D)when。$r$, $r${"paperNumber": 24, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$dc7d1d84c449d8f3c6e9e8b174453c3be8e0d635b12735f605719cf0dea33009$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dc7d1d84c449d8f3c6e9e8b174453c3be8e0d635b12735f605719cf0dea33009$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements.$r$, $r$["in vain", "at will", "in part", "at all"]$r$::jsonb, $r$["in part"]$r$::jsonb, $r$正確答案：(C)in part。$r$, $r${"paperNumber": 25, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$9493fc9462465a6e33bc284d1a9d67b6d5a8884a50c429305eb0657147af3a3b$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9493fc9462465a6e33bc284d1a9d67b6d5a8884a50c429305eb0657147af3a3b$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

It is also in this period __26__ British colonization facilitated the spread of English around the globe.$r$, $r$["whenever", "that", "what", "which"]$r$::jsonb, $r$["that"]$r$::jsonb, $r$正確答案：(B)that。$r$, $r${"paperNumber": 26, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$d2717a67719df3d1dcfb53898ed30a0556541e4fe68753331a887873aa6fc2ee$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d2717a67719df3d1dcfb53898ed30a0556541e4fe68753331a887873aa6fc2ee$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

Nowadays, English continues to __27__ and has been impacted by local languages.$r$, $r$["alleviate", "vibrate", "benefit", "evolve"]$r$::jsonb, $r$["evolve"]$r$::jsonb, $r$正確答案：(D)evolve。$r$, $r${"paperNumber": 27, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$6837a2bc6e9baa10d83972fb3037555963d78d1f4c8e84cdd0006c026ecd4d25$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6837a2bc6e9baa10d83972fb3037555963d78d1f4c8e84cdd0006c026ecd4d25$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

__28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate.$r$, $r$["Although", "Despite", "As to", "In terms of"]$r$::jsonb, $r$["Despite"]$r$::jsonb, $r$正確答案：(B)Despite。$r$, $r${"paperNumber": 28, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$96df7fb4924cfbbda5c88a19b901ed8d66e4abcf679a9c426169e3b3d3389a61$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$96df7fb4924cfbbda5c88a19b901ed8d66e4abcf679a9c426169e3b3d3389a61$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-29 題】
Being a popular language spoken by around 1.5 billion people in the world, the answer to the question— why do we study English? —is manifest. Among the 1.5 billion speakers, there are 378 million native English speakers __16__ in the UK, U.S.A., Australia, New Zealand, as well as the West Indies. For non-native English speakers, they speak English either as a second language or as a foreign language with 59 different countries having English __17__ their official language.

According to research conducted in 2018, there were over 1 billion English speakers in the world, with native speakers __18__ 34 percent and non-native speakers constituting 66 percent. Indeed, non-native English speakers were almost twice __19__ native speakers. English is also a primary language used in business communication, the technological realm, and the Internet. Considering its popularity and significance, __20__ speaks English can be said to have a passport to the whole world.

Learning English is not complete without knowing its expansive and fascinating history. The development of English has progressed for the course of 1500 years, generally categorized into four periods, Old English, Middle English, Modern English and Late Modern English. The English we use today __21__ West Germanic languages brought by the Angles, Saxons, Jutes when they extended their invasion to England at around 500 A.D. Their Germanic dialects mixed with the local languages made __22__ we know as Old English begin to come into being. Next came the era of Middle English, which lasted from 1100 to 1500. Under the influence of the conquering Normans, Middle English featured the complicated borrowing of French words __23__ were related to art, law, and government such as "painting," "justice," and "empire." Existing from 1500 to 1800, Modern English witnessed a time __24__ literacy was increased and books were made cheaper and more available. London, in possession of more publishing houses, had its dialect become the standard. Finally, Late Modern English has been around since 1800. The Industrial Revolution has __25__ influenced its usage and added large quantities of words required for technological advancements. It is also in this period __26__ British colonization facilitated the spread of English around the globe.

Nowadays, English continues to __27__ and has been impacted by local languages. For example, Singaporean English has traces of Malay, Mandarin, and Hokkien, making it distinct from other types of English. __28__ variations in English, the universal nature of English still makes it possible for people from different cultures to communicate. There is no denying the importance of English. __29__ you go, you will find English an indispensable tool to connect with the rest of the world.

__29__ you go, you will find English an indispensable tool to connect with the rest of the world.$r$, $r$["No matter", "Even if", "Wherever", "As long as"]$r$::jsonb, $r$["Wherever"]$r$::jsonb, $r$正確答案：(C)Wherever。$r$, $r${"paperNumber": 29, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "16-29"}$r$::jsonb, $r$aa9b31672bbfc51b08d3073f5d62a61d1b6768b554ca72dedfbbebbb53ed9c6b$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aa9b31672bbfc51b08d3073f5d62a61d1b6768b554ca72dedfbbebbb53ed9c6b$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

He has __30__ his reputation as one of the most legendary American poets of the twentieth century.$r$, $r$["collaborated", "contemplated", "stimulated", "established"]$r$::jsonb, $r$["established"]$r$::jsonb, $r$正確答案：(D)established。$r$, $r${"paperNumber": 30, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$853af318ef99cd15e46e8d313b18846f58965ce65b3a41d45fe58c9661a608e8$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$853af318ef99cd15e46e8d313b18846f58965ce65b3a41d45fe58c9661a608e8$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

__31__, he is the only poet that has won the Pulitzer Prize for Poetry four times.$r$, $r$["As a matter of fact", "Nevertheless", "On the contrary", "Instead"]$r$::jsonb, $r$["As a matter of fact"]$r$::jsonb, $r$正確答案：(A)As a matter of fact。$r$, $r${"paperNumber": 31, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$4442c22f8c9031eb0bbcccacbce2f3f63071778cbdf79e4727bbca822848b6ea$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4442c22f8c9031eb0bbcccacbce2f3f63071778cbdf79e4727bbca822848b6ea$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

"He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding."$r$, $r$["what", "which", "whether", "where"]$r$::jsonb, $r$["which"]$r$::jsonb, $r$正確答案：(B)which。$r$, $r${"paperNumber": 32, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$e7e29ea31a7cd0c2cd2f75abcaa89784604a1f7b1609d937285032399ad5f443$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e7e29ea31a7cd0c2cd2f75abcaa89784604a1f7b1609d937285032399ad5f443$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them.$r$, $r$["compared to", "resorted to", "appealed to", "applied to"]$r$::jsonb, $r$["appealed to"]$r$::jsonb, $r$正確答案：(C)appealed to。$r$, $r${"paperNumber": 33, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$5f2e44df99c46ca0e0e764602cd6245bea3793b542fa5065cc400017e449182d$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f2e44df99c46ca0e0e764602cd6245bea3793b542fa5065cc400017e449182d$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature.$r$, $r$["made", "make", "to make", "making"]$r$::jsonb, $r$["making"]$r$::jsonb, $r$正確答案：(D)making。$r$, $r${"paperNumber": 34, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$083a7253fd2c0efeee4b84fe8f71d82864f0d8cc3c19cbfa9983dcce67971003$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$083a7253fd2c0efeee4b84fe8f71d82864f0d8cc3c19cbfa9983dcce67971003$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

And be one traveler, long I stood
__35__
To where it bent in the undergrowth;$r$, $r$["And having perhaps the better claim,", "I took the one less traveled by,", "Oh, I kept the first for another day!", "And looked down one as far as I could"]$r$::jsonb, $r$["And looked down one as far as I could"]$r$::jsonb, $r$正確答案：(D)And looked down one as far as I could。$r$, $r${"paperNumber": 35, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$a560116b444ad74bbe0a75ad7742cb43a44ae6faac5a6fe784800d0347934442$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a560116b444ad74bbe0a75ad7742cb43a44ae6faac5a6fe784800d0347934442$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;$r$, $r$["And having perhaps the better claim,", "I took the one less traveled by,", "Oh, I kept the first for another day!", "And looked down one as far as I could"]$r$::jsonb, $r$["And having perhaps the better claim,"]$r$::jsonb, $r$正確答案：(A)And having perhaps the better claim,。$r$, $r${"paperNumber": 36, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$4290ceb617c8fe619b07c811d0d3178113bb0e1343c8e23a22cb13089e0b8496$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4290ceb617c8fe619b07c811d0d3178113bb0e1343c8e23a22cb13089e0b8496$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,$r$, $r$["And having perhaps the better claim,", "I took the one less traveled by,", "Oh, I kept the first for another day!", "And looked down one as far as I could"]$r$::jsonb, $r$["Oh, I kept the first for another day!"]$r$::jsonb, $r$正確答案：(C)Oh, I kept the first for another day!。$r$, $r${"paperNumber": 37, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$2566e116f98cdfb8a53731e2063cf71abb54f7f19022f7946cc6c77adc0cbf8e$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2566e116f98cdfb8a53731e2063cf71abb54f7f19022f7946cc6c77adc0cbf8e$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Two roads diverged in a wood, and I—
__38__
And that has made all the difference.$r$, $r$["And having perhaps the better claim,", "I took the one less traveled by,", "Oh, I kept the first for another day!", "And looked down one as far as I could"]$r$::jsonb, $r$["I took the one less traveled by,"]$r$::jsonb, $r$正確答案：(B)I took the one less traveled by,。$r$, $r${"paperNumber": 38, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$1c4ff0a7583de1c0b06f03e568998cf9b23d29328188df6f598f5914c3641d24$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1c4ff0a7583de1c0b06f03e568998cf9b23d29328188df6f598f5914c3641d24$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route.$r$, $r$["can have enjoyed", "can enjoy", "could have enjoyed", "could enjoy"]$r$::jsonb, $r$["could have enjoyed"]$r$::jsonb, $r$正確答案：(C)could have enjoyed。$r$, $r${"paperNumber": 39, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$ad1e6d2241b5a74198e4593dee49496cd7f6bef2a4da187deff8fb035c72632e$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ad1e6d2241b5a74198e4593dee49496cd7f6bef2a4da187deff8fb035c72632e$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Frost's poem, which depicts the dilemma of decision-making, was thus __40__.$r$, $r$["interrupted", "inspired", "interpreted", "inspected"]$r$::jsonb, $r$["inspired"]$r$::jsonb, $r$正確答案：(B)inspired。$r$, $r${"paperNumber": 40, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$a9cf0df8bcb494399651014806210f79b830fec5433c522cadde44df63bd89f2$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a9cf0df8bcb494399651014806210f79b830fec5433c522cadde44df63bd89f2$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Ultimately, he selects the one that seems to __41__.$r$, $r$["less travel", "be less traveled", "have less traveled", "have been less traveled"]$r$::jsonb, $r$["have been less traveled"]$r$::jsonb, $r$正確答案：(D)have been less traveled。$r$, $r${"paperNumber": 41, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$ca0f827f22cf86d752d20939bdd76c423c392952b581741246f0bc6e8c10a528$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ca0f827f22cf86d752d20939bdd76c423c392952b581741246f0bc6e8c10a528$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later.$r$, $r$["little", "a little", "few", "a few"]$r$::jsonb, $r$["little"]$r$::jsonb, $r$正確答案：(A)little。$r$, $r${"paperNumber": 42, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$511f8a76f57aca7bc570c1d872cb192fa53dcf4fb63cc448b3cdbdbee3a05fe4$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$511f8a76f57aca7bc570c1d872cb192fa53dcf4fb63cc448b3cdbdbee3a05fe4$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.$r$, $r$["symbolize", "symbolizes", "symbolized", "symbolizing"]$r$::jsonb, $r$["symbolizing"]$r$::jsonb, $r$正確答案：(D)symbolizing。$r$, $r${"paperNumber": 43, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$4ff90c5aa4f18a89b12fb42499b0041992473033914d04e092b1b4d078789bc8$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ff90c5aa4f18a89b12fb42499b0041992473033914d04e092b1b4d078789bc8$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

In times of distress or hardship, people often look back on the moments when they __44__ with important choices.$r$, $r$["confronted", "confronting", "were confronted", "were confronting"]$r$::jsonb, $r$["were confronted"]$r$::jsonb, $r$正確答案：(C)were confronted。$r$, $r${"paperNumber": 44, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$ea75c08c518a619a6fa8cf77665d7775d2f5dba499e05134057498461f73d515$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea75c08c518a619a6fa8cf77665d7775d2f5dba499e05134057498461f73d515$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not.$r$, $r$["get hold of", "let go of", "catch glimpse of", "take note of"]$r$::jsonb, $r$["let go of"]$r$::jsonb, $r$正確答案：(B)let go of。$r$, $r${"paperNumber": 45, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$6862a8436e1eda569c4a9e4a5f3bd8239e8ada2781f4415465cb8a492553ebba$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6862a8436e1eda569c4a9e4a5f3bd8239e8ada2781f4415465cb8a492553ebba$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 30-46 題】
Robert Frost, one of the most renowned contemporary American poets, has long been well-received for his well-polished poems. He has __30__ his reputation as one of the most legendary American poets of the twentieth century. __31__, he is the only poet that has won the Pulitzer Prize for Poetry four times. According to John F. Kennedy, "He has bequeathed his nation a body of imperishable verse from __32__ Americans will forever gain joy and understanding." With a sense of common humanity manifested in his poetic works, Frost created poems that have __33__ generations of readers, who still find delight and significance in reading them. Frost's poems are mostly descriptions of rural life and everyday events that explore fundamental aspects of human experience, __34__ them great works of literature. "The Road Not Taken" is a prime example of this.

The Road Not Taken
Two roads diverged in a yellow wood,
And sorry I could not travel both
And be one traveler, long I stood
__35__
To where it bent in the undergrowth;
Then took the other, as just as fair,
__36__
Because it was grassy and wanted wear;
Though as for that the passing there
Had worn them really about the same,
And both that morning equally lay
In leaves no step had trodden black.
__37__
Yet knowing how way leads on to way,
I doubted if I should ever come back.
I shall be telling this with a sigh
Somewhere ages and ages hence:
Two roads diverged in a wood, and I—
__38__
And that has made all the difference.

The poem was written during Frost's stay in England, when he used to stroll with a friend who liked to choose his walking trails at random. Yet, Frost's companion would always murmur afterward that they __39__ even more spectacular scenery if it had not been for his previous choice of route. Frost's poem, which depicts the dilemma of decision-making, was thus __40__.

In this poem, the narrator is a traveler who must choose between two paths to take in the woods. Ultimately, he selects the one that seems to __41__. Since there is __42__ possibility of going back for the other one, he imagines himself describing his dilemma with "a sigh" many years later. The lone traveler's inner conflict, therefore, adds a different layer of meaning to a simple event of choosing a path in the countryside, with the forked path __43__ the journey of life and the decisions we make along the way.

Frost's sensitive poetic narrative may urge readers to recall events from their own past. In times of distress or hardship, people often look back on the moments when they __44__ with important choices. In effect, when people make one choice, they will eventually have to __45__ other options and possibilities whether they are willing or not. Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision. This poem might also be particularly profound to those who are about to make crucial decisions about their future. However, whatever choices you make, it will be no use regretting the decisions you have made. The final choice is yours, and yours alone.

Every choice people make plays a decisive role in leading them to a different series of other choices, and it is impossible to __46__ their original decision.$r$, $r$["recognize", "reverse", "recommend", "reserve"]$r$::jsonb, $r$["reverse"]$r$::jsonb, $r$正確答案：(B)reverse。$r$, $r${"paperNumber": 46, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "30-46"}$r$::jsonb, $r$39920350d7e166d1d4085c2965203d1eda7b863288bb0d79277a92fd30cc5644$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$39920350d7e166d1d4085c2965203d1eda7b863288bb0d79277a92fd30cc5644$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
In May 2023, Neuralink, a start-up company established by the South African-born entrepreneur Elon Musk, was granted approval by the US Food and Drug Administration to conduct human testing. This green light was given mainly due to an impressive demonstration presented previously in April. __73__, then regarded as a significant progress in neurotechnology.

The motivation behind Neuralink was to create a brain-machine interface that could restore both sensory and motor function in individuals with disabilities. Filled with electrodes, the coin-size chip serves as the connection between the brain and external electronics. __74__, such as helping people with paralysis to communicate and walk again, or for people with blindness to regain their vision, or assisting those with obesity, autism, depression and schizophrenia.

However, in September nonprofit organizations of animal rights released further documents from the lab at the University of California, where the chip implantation was carried out. __75__, including partial paralysis, and brain swelling. In response, Neuralink restates those tests were carefully conducted and only done on terminally-ill primates. It also added that the initial goal of this invention is to enable handicapped people to control a computer cursor or keyboard using their thoughts alone. __76__, heading for its breakthrough ambition to translate human thoughts into action.

This green light was given mainly due to an impressive demonstration presented previously in April. __73__, then regarded as a significant progress in neurotechnology.$r$, $r$["They revealed that at least a dozen monkeys tested in the lab were euthanized after suffering various complications", "As Musk claims, the computer-brain device has the potential for an array of treatment applications", "Despite the controversy surrounding the invention, Neuralink keeps on its recruitment of volunteers for human trials", "In the presentation, moneys implanted with a coin-size chip into their skulls were observed playing simple video games and using a computer"]$r$::jsonb, $r$["In the presentation, moneys implanted with a coin-size chip into their skulls were observed playing simple video games and using a computer"]$r$::jsonb, $r$正確答案：(D)In the presentation, moneys implanted with a coin-size chip into their skulls were observed playing simple video games and using a computer。$r$, $r${"paperNumber": 73, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "73-76"}$r$::jsonb, $r$9935f4d76fb567557e7f20d507c86e4d4a5bcbb5f403a37d8559f7940ecf105e$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9935f4d76fb567557e7f20d507c86e4d4a5bcbb5f403a37d8559f7940ecf105e$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
In May 2023, Neuralink, a start-up company established by the South African-born entrepreneur Elon Musk, was granted approval by the US Food and Drug Administration to conduct human testing. This green light was given mainly due to an impressive demonstration presented previously in April. __73__, then regarded as a significant progress in neurotechnology.

The motivation behind Neuralink was to create a brain-machine interface that could restore both sensory and motor function in individuals with disabilities. Filled with electrodes, the coin-size chip serves as the connection between the brain and external electronics. __74__, such as helping people with paralysis to communicate and walk again, or for people with blindness to regain their vision, or assisting those with obesity, autism, depression and schizophrenia.

However, in September nonprofit organizations of animal rights released further documents from the lab at the University of California, where the chip implantation was carried out. __75__, including partial paralysis, and brain swelling. In response, Neuralink restates those tests were carefully conducted and only done on terminally-ill primates. It also added that the initial goal of this invention is to enable handicapped people to control a computer cursor or keyboard using their thoughts alone. __76__, heading for its breakthrough ambition to translate human thoughts into action.

Filled with electrodes, the coin-size chip serves as the connection between the brain and external electronics. __74__, such as helping people with paralysis to communicate and walk again, or for people with blindness to regain their vision, or assisting those with obesity, autism, depression and schizophrenia.$r$, $r$["They revealed that at least a dozen monkeys tested in the lab were euthanized after suffering various complications", "As Musk claims, the computer-brain device has the potential for an array of treatment applications", "Despite the controversy surrounding the invention, Neuralink keeps on its recruitment of volunteers for human trials", "In the presentation, moneys implanted with a coin-size chip into their skulls were observed playing simple video games and using a computer"]$r$::jsonb, $r$["As Musk claims, the computer-brain device has the potential for an array of treatment applications"]$r$::jsonb, $r$正確答案：(B)As Musk claims, the computer-brain device has the potential for an array of treatment applications。$r$, $r${"paperNumber": 74, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "73-76"}$r$::jsonb, $r$2f98d8d4e47fc5c53a54f696f72ea894934056120254d10f06f720c3c02284ed$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2f98d8d4e47fc5c53a54f696f72ea894934056120254d10f06f720c3c02284ed$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
In May 2023, Neuralink, a start-up company established by the South African-born entrepreneur Elon Musk, was granted approval by the US Food and Drug Administration to conduct human testing. This green light was given mainly due to an impressive demonstration presented previously in April. __73__, then regarded as a significant progress in neurotechnology.

The motivation behind Neuralink was to create a brain-machine interface that could restore both sensory and motor function in individuals with disabilities. Filled with electrodes, the coin-size chip serves as the connection between the brain and external electronics. __74__, such as helping people with paralysis to communicate and walk again, or for people with blindness to regain their vision, or assisting those with obesity, autism, depression and schizophrenia.

However, in September nonprofit organizations of animal rights released further documents from the lab at the University of California, where the chip implantation was carried out. __75__, including partial paralysis, and brain swelling. In response, Neuralink restates those tests were carefully conducted and only done on terminally-ill primates. It also added that the initial goal of this invention is to enable handicapped people to control a computer cursor or keyboard using their thoughts alone. __76__, heading for its breakthrough ambition to translate human thoughts into action.

However, in September nonprofit organizations of animal rights released further documents from the lab at the University of California, where the chip implantation was carried out. __75__, including partial paralysis, and brain swelling.$r$, $r$["They revealed that at least a dozen monkeys tested in the lab were euthanized after suffering various complications", "As Musk claims, the computer-brain device has the potential for an array of treatment applications", "Despite the controversy surrounding the invention, Neuralink keeps on its recruitment of volunteers for human trials", "In the presentation, moneys implanted with a coin-size chip into their skulls were observed playing simple video games and using a computer"]$r$::jsonb, $r$["They revealed that at least a dozen monkeys tested in the lab were euthanized after suffering various complications"]$r$::jsonb, $r$正確答案：(A)They revealed that at least a dozen monkeys tested in the lab were euthanized after suffering various complications。$r$, $r${"paperNumber": 75, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "73-76"}$r$::jsonb, $r$bcc4e8bd39a28b3fcab9f15c67ee6cc5adaf41a428ae40893cb826e255d4741c$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bcc4e8bd39a28b3fcab9f15c67ee6cc5adaf41a428ae40893cb826e255d4741c$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 73-76 題】
In May 2023, Neuralink, a start-up company established by the South African-born entrepreneur Elon Musk, was granted approval by the US Food and Drug Administration to conduct human testing. This green light was given mainly due to an impressive demonstration presented previously in April. __73__, then regarded as a significant progress in neurotechnology.

The motivation behind Neuralink was to create a brain-machine interface that could restore both sensory and motor function in individuals with disabilities. Filled with electrodes, the coin-size chip serves as the connection between the brain and external electronics. __74__, such as helping people with paralysis to communicate and walk again, or for people with blindness to regain their vision, or assisting those with obesity, autism, depression and schizophrenia.

However, in September nonprofit organizations of animal rights released further documents from the lab at the University of California, where the chip implantation was carried out. __75__, including partial paralysis, and brain swelling. In response, Neuralink restates those tests were carefully conducted and only done on terminally-ill primates. It also added that the initial goal of this invention is to enable handicapped people to control a computer cursor or keyboard using their thoughts alone. __76__, heading for its breakthrough ambition to translate human thoughts into action.

It also added that the initial goal of this invention is to enable handicapped people to control a computer cursor or keyboard using their thoughts alone. __76__, heading for its breakthrough ambition to translate human thoughts into action.$r$, $r$["They revealed that at least a dozen monkeys tested in the lab were euthanized after suffering various complications", "As Musk claims, the computer-brain device has the potential for an array of treatment applications", "Despite the controversy surrounding the invention, Neuralink keeps on its recruitment of volunteers for human trials", "In the presentation, moneys implanted with a coin-size chip into their skulls were observed playing simple video games and using a computer"]$r$::jsonb, $r$["Despite the controversy surrounding the invention, Neuralink keeps on its recruitment of volunteers for human trials"]$r$::jsonb, $r$正確答案：(C)Despite the controversy surrounding the invention, Neuralink keeps on its recruitment of volunteers for human trials。$r$, $r${"paperNumber": 76, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "73-76"}$r$::jsonb, $r$dd94cc87f7ca2dd068dbdc1290084f6db47d3052702d19658c81a7e1f0515211$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dd94cc87f7ca2dd068dbdc1290084f6db47d3052702d19658c81a7e1f0515211$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Many people enjoy a nice, rich cappuccino. However, this tasty coffee drink is more than just a variation on the latte; they are actually made in different ways. Latte, which literally means "milk" in Italian, is a simply milk coffee, with one or two shots of espresso, the strong black coffee, plus double or more amount of steamed milk and a thin layer of milk foam on top. Cappuccino, on the other hand, is made with 25 milliliters (ml) of espresso plus an equal amount of hot milk and milk foam and served in a cup of 150–180ml. In the US and other places, larger cappuccinos are sold in coffee shops, and comprise one to three shots of espresso with hot milk, opped with milk foam. These cappuccinos are served in standard coffee cups or mugs, but in Italy, people drink them in smaller cups with handles. In North America, cinnamon is often sprinkled on top, but in Italy and other European countries, chocolate powder is a more common topping.

The difference in preparation reflects a difference in culture. Italians consider cappuccinos a morning drink, often as part of breakfast, and seldom consume them after 11 a.m. This is because they're perceived as heavy drinks due to their milk content. Elsewhere, people drink a cappuccino whenever the mood takes them. This has led to some cultural confusion when tourists find their order of the drink during lunch or dinner might not be served in Italy.

There are a number of variations on the cappuccino. One, the cappuccino freddo, is a cold version. In Italy, the drink is made with cold milk foam and is usually prepared and chilled in advance rather than to order. A freddo cappuccino is another cold version found in Greece and Cyprus, but for this drink, a cold milk foam is made in a blender and added to an iced espresso, giving the drink a different taste. Finally, the babyccino or "steamer" is a caffeine-free version made with milk foam for any caffeine-sensitive drinkers.

It should come as no surprise that the name cappuccino is also Italian in origin. The drink is named after the order of Capuchin monks. Some think it's because their robes had hoods or caps, in the same way that the US version of the drink has a "cap" of milk foam, but it's actually because these monks wore dark brown robes that matched the color of the drink.

This article covers the following topics:
1. Similar drinks to a cappuccino. 2. Cappuccino culture. 3. Ingredients of a cappuccino. 4. Origin of cappuccino's name. 5. Ingredients of a latte.

Which is the correct order of appearance in the article?$r$, $r$["5, 3, 2, 1, 4", "3, 4, 5, 2, 1", "1, 3, 4, 2, 5", "5, 4, 3, 2, 1"]$r$::jsonb, $r$["5, 3, 2, 1, 4"]$r$::jsonb, $r$正確答案：(A)5, 3, 2, 1, 4。$r$, $r${"paperNumber": 77, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "77-80"}$r$::jsonb, $r$5f8defe13a53641925f920262e243c0128abbda72598a832f8f4ead918aafd7b$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5f8defe13a53641925f920262e243c0128abbda72598a832f8f4ead918aafd7b$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Many people enjoy a nice, rich cappuccino. However, this tasty coffee drink is more than just a variation on the latte; they are actually made in different ways. Latte, which literally means "milk" in Italian, is a simply milk coffee, with one or two shots of espresso, the strong black coffee, plus double or more amount of steamed milk and a thin layer of milk foam on top. Cappuccino, on the other hand, is made with 25 milliliters (ml) of espresso plus an equal amount of hot milk and milk foam and served in a cup of 150–180ml. In the US and other places, larger cappuccinos are sold in coffee shops, and comprise one to three shots of espresso with hot milk, opped with milk foam. These cappuccinos are served in standard coffee cups or mugs, but in Italy, people drink them in smaller cups with handles. In North America, cinnamon is often sprinkled on top, but in Italy and other European countries, chocolate powder is a more common topping.

The difference in preparation reflects a difference in culture. Italians consider cappuccinos a morning drink, often as part of breakfast, and seldom consume them after 11 a.m. This is because they're perceived as heavy drinks due to their milk content. Elsewhere, people drink a cappuccino whenever the mood takes them. This has led to some cultural confusion when tourists find their order of the drink during lunch or dinner might not be served in Italy.

There are a number of variations on the cappuccino. One, the cappuccino freddo, is a cold version. In Italy, the drink is made with cold milk foam and is usually prepared and chilled in advance rather than to order. A freddo cappuccino is another cold version found in Greece and Cyprus, but for this drink, a cold milk foam is made in a blender and added to an iced espresso, giving the drink a different taste. Finally, the babyccino or "steamer" is a caffeine-free version made with milk foam for any caffeine-sensitive drinkers.

It should come as no surprise that the name cappuccino is also Italian in origin. The drink is named after the order of Capuchin monks. Some think it's because their robes had hoods or caps, in the same way that the US version of the drink has a "cap" of milk foam, but it's actually because these monks wore dark brown robes that matched the color of the drink.

Which variation of a cappuccino would likely be made before a coffee shop opens?$r$, $r$["A freddo cappuccino.", "A cappuccino freddo.", "A babyccino.", "A steamer."]$r$::jsonb, $r$["A cappuccino freddo."]$r$::jsonb, $r$正確答案：(B)A cappuccino freddo.。$r$, $r${"paperNumber": 78, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "77-80"}$r$::jsonb, $r$a7fe941caeea64c3abecbae3605284c79ca5444c07f4c9664d31d694f7eafb50$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a7fe941caeea64c3abecbae3605284c79ca5444c07f4c9664d31d694f7eafb50$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Many people enjoy a nice, rich cappuccino. However, this tasty coffee drink is more than just a variation on the latte; they are actually made in different ways. Latte, which literally means "milk" in Italian, is a simply milk coffee, with one or two shots of espresso, the strong black coffee, plus double or more amount of steamed milk and a thin layer of milk foam on top. Cappuccino, on the other hand, is made with 25 milliliters (ml) of espresso plus an equal amount of hot milk and milk foam and served in a cup of 150–180ml. In the US and other places, larger cappuccinos are sold in coffee shops, and comprise one to three shots of espresso with hot milk, opped with milk foam. These cappuccinos are served in standard coffee cups or mugs, but in Italy, people drink them in smaller cups with handles. In North America, cinnamon is often sprinkled on top, but in Italy and other European countries, chocolate powder is a more common topping.

The difference in preparation reflects a difference in culture. Italians consider cappuccinos a morning drink, often as part of breakfast, and seldom consume them after 11 a.m. This is because they're perceived as heavy drinks due to their milk content. Elsewhere, people drink a cappuccino whenever the mood takes them. This has led to some cultural confusion when tourists find their order of the drink during lunch or dinner might not be served in Italy.

There are a number of variations on the cappuccino. One, the cappuccino freddo, is a cold version. In Italy, the drink is made with cold milk foam and is usually prepared and chilled in advance rather than to order. A freddo cappuccino is another cold version found in Greece and Cyprus, but for this drink, a cold milk foam is made in a blender and added to an iced espresso, giving the drink a different taste. Finally, the babyccino or "steamer" is a caffeine-free version made with milk foam for any caffeine-sensitive drinkers.

It should come as no surprise that the name cappuccino is also Italian in origin. The drink is named after the order of Capuchin monks. Some think it's because their robes had hoods or caps, in the same way that the US version of the drink has a "cap" of milk foam, but it's actually because these monks wore dark brown robes that matched the color of the drink.

Which image best shows a cappuccino?$r$, $r$["A", "B", "C", "D"]$r$::jsonb, $r$["A"]$r$::jsonb, $r$正確答案：(A)A。$r$, $r${"paperNumber": 79, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "77-80", "images": [{"src": "/the-road-not-taken-q79-cappuccino.png", "alt": "第 79 題圖：圖例（ESPRESSO 斜線、MILK 空白、MILK FOAM 圓點）與四杯咖啡圖 A、B、C、D；A 杯由下而上為斜線、空白、圓點三層"}]}$r$::jsonb, $r$7c87c9405fdf661dd512ae8b613fe192197c501818aba35f85efb84026b851f0$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7c87c9405fdf661dd512ae8b613fe192197c501818aba35f85efb84026b851f0$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 77-80 題】
Many people enjoy a nice, rich cappuccino. However, this tasty coffee drink is more than just a variation on the latte; they are actually made in different ways. Latte, which literally means "milk" in Italian, is a simply milk coffee, with one or two shots of espresso, the strong black coffee, plus double or more amount of steamed milk and a thin layer of milk foam on top. Cappuccino, on the other hand, is made with 25 milliliters (ml) of espresso plus an equal amount of hot milk and milk foam and served in a cup of 150–180ml. In the US and other places, larger cappuccinos are sold in coffee shops, and comprise one to three shots of espresso with hot milk, opped with milk foam. These cappuccinos are served in standard coffee cups or mugs, but in Italy, people drink them in smaller cups with handles. In North America, cinnamon is often sprinkled on top, but in Italy and other European countries, chocolate powder is a more common topping.

The difference in preparation reflects a difference in culture. Italians consider cappuccinos a morning drink, often as part of breakfast, and seldom consume them after 11 a.m. This is because they're perceived as heavy drinks due to their milk content. Elsewhere, people drink a cappuccino whenever the mood takes them. This has led to some cultural confusion when tourists find their order of the drink during lunch or dinner might not be served in Italy.

There are a number of variations on the cappuccino. One, the cappuccino freddo, is a cold version. In Italy, the drink is made with cold milk foam and is usually prepared and chilled in advance rather than to order. A freddo cappuccino is another cold version found in Greece and Cyprus, but for this drink, a cold milk foam is made in a blender and added to an iced espresso, giving the drink a different taste. Finally, the babyccino or "steamer" is a caffeine-free version made with milk foam for any caffeine-sensitive drinkers.

It should come as no surprise that the name cappuccino is also Italian in origin. The drink is named after the order of Capuchin monks. Some think it's because their robes had hoods or caps, in the same way that the US version of the drink has a "cap" of milk foam, but it's actually because these monks wore dark brown robes that matched the color of the drink.

Which of the following sentences is true?$r$, $r$["A freddo cappuccino is made in the same way as a latte.", "Cappuccinos tend to be served in smaller cups in North America.", "A cappuccino is usually served all day long in Italy with three meals.", "Cappuccinos are named after Italian monks who wear their robes that share the same color of the drink."]$r$::jsonb, $r$["Cappuccinos are named after Italian monks who wear their robes that share the same color of the drink."]$r$::jsonb, $r$正確答案：(D)Cappuccinos are named after Italian monks who wear their robes that share the same color of the drink.。$r$, $r${"paperNumber": 80, "paper": "明倫高中 112 學年度第 1 學期期末考 三年級英文科試題卷", "source": "minglun-112-1-grade3", "group": "77-80"}$r$::jsonb, $r$87a6f93ec7aed095ca8b8a9d8de1b2e03233998833d3ef31496d8272bb09a43a$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$87a6f93ec7aed095ca8b8a9d8de1b2e03233998833d3ef31496d8272bb09a43a$r$);

-- Q47 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$That scores of migrants crowded onto small and unsafe boats are trying desperately to cross the sea has become an increasingly common scenario in the Mediterranean, which is the gateway path to Europe, where ＿＿＿＿ can escape conflict, seek better living conditions, or be in search of work.$r$, $r$[]$r$::jsonb, $r$["migrants"]$r$::jsonb, $r$正確答案：migrants。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["migrants"]}], "wordBank": ["(A) inequality", "(B) forced", "(C) compelling", "(D) migrants", "(E) tension", "(AB) with"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$e4503430d7bcfaf43c3eaca3816334d57e414474fc646c2f0078b00260157ce7$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e4503430d7bcfaf43c3eaca3816334d57e414474fc646c2f0078b00260157ce7$r$);

-- Q48 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$They are people ＿＿＿＿ to abandon their homelands as a result of dangerous conditions, such as war or political persecution, that put their survival in peril.$r$, $r$[]$r$::jsonb, $r$["forced"]$r$::jsonb, $r$正確答案：forced。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["forced"]}], "wordBank": ["(A) inequality", "(B) forced", "(C) compelling", "(D) migrants", "(E) tension", "(AB) with"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$bfa54c929b532ccd4c44087306de81f2d57b7898abaa00b24062f9764b29dfe5$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bfa54c929b532ccd4c44087306de81f2d57b7898abaa00b24062f9764b29dfe5$r$);

-- Q49 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$However, waves of immigrants have created considerable ＿＿＿＿ in Europe, prompting European countries to impose gradually rigorous border controls that only deal with the symptoms without addressing the root causes of mass migration.$r$, $r$[]$r$::jsonb, $r$["tension"]$r$::jsonb, $r$正確答案：tension。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["tension"]}], "wordBank": ["(A) inequality", "(B) forced", "(C) compelling", "(D) migrants", "(E) tension", "(AB) with"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$ae5ea315a85f7bedbf863c298757d190627881ac95658bf31b0258bc33d28e7e$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ae5ea315a85f7bedbf863c298757d190627881ac95658bf31b0258bc33d28e7e$r$);

-- Q50 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$If the global ＿＿＿＿ cannot be properly resolved, the grim and hopeless realities of the ongoing refugee crisis in the Mediterranean will have no possibility to disappear.$r$, $r$[]$r$::jsonb, $r$["inequality"]$r$::jsonb, $r$正確答案：inequality。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["inequality"]}], "wordBank": ["(A) inequality", "(B) forced", "(C) compelling", "(D) migrants", "(E) tension", "(AB) with"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$5983a167cfb5e4f3d8eeae036e16bb376dced3a642ff690cc33b4908b5d84d0e$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5983a167cfb5e4f3d8eeae036e16bb376dced3a642ff690cc33b4908b5d84d0e$r$);

-- Q51 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Tragedies such as overcrowded fishing vessels sinking off the coast will keep occurring, ＿＿＿＿ normally only a few of those on board surviving and most meeting their doom.$r$, $r$[]$r$::jsonb, $r$["with"]$r$::jsonb, $r$正確答案：with。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["with"]}], "wordBank": ["(A) inequality", "(B) forced", "(C) compelling", "(D) migrants", "(E) tension", "(AB) with"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$bab6224a2c2588f829437c60bc84ae236c7654b332c9130ce933cfdb21e9811f$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bab6224a2c2588f829437c60bc84ae236c7654b332c9130ce933cfdb21e9811f$r$);

-- Q52 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Also, the custom of tipping has an extensive history and is deeply ＿＿＿＿ into the cultural fabric of societies worldwide.$r$, $r$[]$r$::jsonb, $r$["woven"]$r$::jsonb, $r$正確答案：woven。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["woven"]}], "wordBank": ["(A) rather than", "(B) regardless of", "(C) craftsman", "(D) equals", "(E) moderate", "(AB) woven"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$d6fe703bedf2bedb1cc31be3f2ca5b25cb9f7b0c57cb6f735f573cdbb79b520d$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d6fe703bedf2bedb1cc31be3f2ca5b25cb9f7b0c57cb6f735f573cdbb79b520d$r$);

-- Q53 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$In most European countries, the practice of tipping strikes a ＿＿＿＿ stance by letting the customers decide whether they will give the tip or not.$r$, $r$[]$r$::jsonb, $r$["moderate"]$r$::jsonb, $r$正確答案：moderate。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["moderate"]}], "wordBank": ["(A) rather than", "(B) regardless of", "(C) craftsman", "(D) equals", "(E) moderate", "(AB) woven"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$99adcc71a9a94750c1f1b40f6ef21bed0b6549a9d5a73dcb64aed0c86c641bfc$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$99adcc71a9a94750c1f1b40f6ef21bed0b6549a9d5a73dcb64aed0c86c641bfc$r$);

-- Q54 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Tipping is not obligatory there, but if you go to a fancier restaurant, a tip typically ＿＿＿＿ 5-10% of the total bill unless a service charge has already been included, or the service was exceptionally poor.$r$, $r$[]$r$::jsonb, $r$["equals"]$r$::jsonb, $r$正確答案：equals。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["equals"]}], "wordBank": ["(A) rather than", "(B) regardless of", "(C) craftsman", "(D) equals", "(E) moderate", "(AB) woven"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$1c2eda99f007bcc408e5eab49b3e79092e5c34b86b9be42bd6cf4f135fafa6f3$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1c2eda99f007bcc408e5eab49b3e79092e5c34b86b9be42bd6cf4f135fafa6f3$r$);

-- Q55 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$However, tipping in Japan can be regarded as an insult to their sincere service. Tipping is almost unheard of there because the Japanese highly value "the spirit of ＿＿＿＿", a belief that offering perfect service to customers is an inherent responsibility.$r$, $r$[]$r$::jsonb, $r$["craftsman"]$r$::jsonb, $r$正確答案：craftsman。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["craftsman"]}], "wordBank": ["(A) rather than", "(B) regardless of", "(C) craftsman", "(D) equals", "(E) moderate", "(AB) woven"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$c1745a04fec257e533882b6a1914e2047f909acd79cd69e8d3bc907bee846a60$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c1745a04fec257e533882b6a1914e2047f909acd79cd69e8d3bc907bee846a60$r$);

-- Q56 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$If customers are satisfied with their service, compliments and respectful bows are preferable to express their gratitude ＿＿＿＿ monetary tips, which might reduce the worth of their remarkable service.$r$, $r$[]$r$::jsonb, $r$["rather than"]$r$::jsonb, $r$正確答案：rather than。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["rather than"]}], "wordBank": ["(A) rather than", "(B) regardless of", "(C) craftsman", "(D) equals", "(E) moderate", "(AB) woven"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$348a1c9a0e53dd06e556c67b43f9c3b6778fbe4debc2aded2ea59d6f77f638e1$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$348a1c9a0e53dd06e556c67b43f9c3b6778fbe4debc2aded2ea59d6f77f638e1$r$);

-- Q57 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The narrative follows the Watchmen, a group of retired and semi-retired superheroes, as they try to ＿＿＿＿ the truth behind the murder of The Comedian, another superhero.$r$, $r$[]$r$::jsonb, $r$["uncover"]$r$::jsonb, $r$正確答案：uncover。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["uncover"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$c59812b72f085be4e9913cc49bd28d0530f45de17c623a554e0ec7d290d47694$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c59812b72f085be4e9913cc49bd28d0530f45de17c623a554e0ec7d290d47694$r$);

-- Q58 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The story delves into complex lives of these morally ambiguous superheroes, who struggle with complex ＿＿＿＿ dilemmas.$r$, $r$[]$r$::jsonb, $r$["ethical"]$r$::jsonb, $r$正確答案：ethical。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["ethical"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$8cfc69cafd6f994c93633157011dbf88cb413937dcd4ffc69acc3f711ccfc6fc$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$8cfc69cafd6f994c93633157011dbf88cb413937dcd4ffc69acc3f711ccfc6fc$r$);

-- Q59 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The story builds toward a shocking ＿＿＿＿ that challenges traditional ideas about heroes and morality.$r$, $r$[]$r$::jsonb, $r$["revelation"]$r$::jsonb, $r$正確答案：revelation。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["revelation"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$11f6b63031c0006a6006509e3c39539f355f93d6edfd4990cb9612b0dbae65eb$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$11f6b63031c0006a6006509e3c39539f355f93d6edfd4990cb9612b0dbae65eb$r$);

-- Q60 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$This approach ＿＿＿＿ the way for more subtle and rich character explorations across comics, film, and television.$r$, $r$[]$r$::jsonb, $r$["paved"]$r$::jsonb, $r$正確答案：paved。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["paved"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$6ee2169ecb93d449b9f7103b56861bb32792d3042b56702b47450fbdfb8d576d$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6ee2169ecb93d449b9f7103b56861bb32792d3042b56702b47450fbdfb8d576d$r$);

-- Q61 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$If it hadn't been for the influence of Watchmen, the Marvel Cinematic Universe might still feature nothing more than one-dimensional, ＿＿＿＿ crime fighters.$r$, $r$[]$r$::jsonb, $r$["muscular"]$r$::jsonb, $r$正確答案：muscular。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["muscular"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$7bc0722a83e6a850dcbb831ca778646577a2d85e68f54f421553b00380861fc8$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7bc0722a83e6a850dcbb831ca778646577a2d85e68f54f421553b00380861fc8$r$);

-- Q62 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Watchmen also ＿＿＿＿ a new wave of storytelling in the comic book industry with its innovative writing and sophisticated themes.$r$, $r$[]$r$::jsonb, $r$["inspired"]$r$::jsonb, $r$正確答案：inspired。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["inspired"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$7fc661eb8e954de4ed474f50a5fcb648dc20e84140e1cf9e69b72ac0c658c54f$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7fc661eb8e954de4ed474f50a5fcb648dc20e84140e1cf9e69b72ac0c658c54f$r$);

-- Q63 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$This motivated writers and artists to challenge the perceived limitations of the superhero ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["genre"]$r$::jsonb, $r$正確答案：genre。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["genre"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$4ae6f39da1f93e8b8067dd7c9cca56dfb351db88bd32469bca7087f8e41efa95$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$4ae6f39da1f93e8b8067dd7c9cca56dfb351db88bd32469bca7087f8e41efa95$r$);

-- Q64 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Watchmen has managed to leave behind an enduring cultural impact and ＿＿＿＿ itself as a truly revolutionary work of art.$r$, $r$[]$r$::jsonb, $r$["cement"]$r$::jsonb, $r$正確答案：cement。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["cement"]}], "wordBank": ["(A) cement", "(B) ethical", "(C) genre", "(D) uncover", "(E) paved", "(AB) muscular", "(AC) revelation", "(AD) inspired"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$dff7679ae19fd037936f6ae73ea707e507e9e32b88368461c79af1c86770249a$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$dff7679ae19fd037936f6ae73ea707e507e9e32b88368461c79af1c86770249a$r$);

-- Q65 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$A 2018 report revealed that 70% of Taiwanese people fail to eat the ＿＿＿＿ quantity of vegetables.$r$, $r$[]$r$::jsonb, $r$["recommended"]$r$::jsonb, $r$正確答案：recommended。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["recommended"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$9e3f4c8cf9405ac396d2d6e742e1370dbf1312bb4725a536f421f6667b3bd36b$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9e3f4c8cf9405ac396d2d6e742e1370dbf1312bb4725a536f421f6667b3bd36b$r$);

-- Q66 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Green vegetables are known to be full of ＿＿＿＿, being rich in minerals like iron and calcium, and containing a variety of vitamins.$r$, $r$[]$r$::jsonb, $r$["nutrition"]$r$::jsonb, $r$正確答案：nutrition。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["nutrition"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$2ba2e4c83086414a071e2b5bbdc7329e4ee8b4aecf1db1f9f1c2c770e2c55490$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ba2e4c83086414a071e2b5bbdc7329e4ee8b4aecf1db1f9f1c2c770e2c55490$r$);

-- Q67 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Now, let's ＿＿＿＿ from vegetable facts to some stories behind them.$r$, $r$[]$r$::jsonb, $r$["transition"]$r$::jsonb, $r$正確答案：transition。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["transition"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$429d56dc7ac2cd6b435894d67847b8070faedee183730cb3ffc35fbdf48001fd$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$429d56dc7ac2cd6b435894d67847b8070faedee183730cb3ffc35fbdf48001fd$r$);

-- Q68 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$Several vegetables have cultural ＿＿＿＿ in different parts of the world.$r$, $r$[]$r$::jsonb, $r$["significance"]$r$::jsonb, $r$正確答案：significance。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["significance"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$90a597b5539998c5ed8d4470f0e0aaa62cb722bea8beeb589b6bf0a91d53ce10$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$90a597b5539998c5ed8d4470f0e0aaa62cb722bea8beeb589b6bf0a91d53ce10$r$);

-- Q69 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$He eats large amounts of spinach to gain super strength, which is ＿＿＿＿ to the vegetable's high iron content.$r$, $r$[]$r$::jsonb, $r$["attributed"]$r$::jsonb, $r$正確答案：attributed。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["attributed"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$91d41d9718d4c78867819eec7fa393c5e382552677da844317e6daaaf43ef8a9$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$91d41d9718d4c78867819eec7fa393c5e382552677da844317e6daaaf43ef8a9$r$);

-- Q70 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The common ＿＿＿＿ of children refusing to eat broccoli is often depicted in TV shows and movies.$r$, $r$[]$r$::jsonb, $r$["stereotype"]$r$::jsonb, $r$正確答案：stereotype。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["stereotype"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$516eda2374d92e13fea1188cf85fc003cbe83628156ce0fa3ad195ada8bc0060$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$516eda2374d92e13fea1188cf85fc003cbe83628156ce0fa3ad195ada8bc0060$r$);

-- Q71 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$However, the vegetable was ＿＿＿＿ when the film was released in Japan because Japanese children generally like broccoli, but they can't stand green bell peppers.$r$, $r$[]$r$::jsonb, $r$["altered"]$r$::jsonb, $r$正確答案：altered。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["altered"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$b430c800284be595e1cb32d1da41091517f8a30ea3761f1748069dc2f3d20ea8$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b430c800284be595e1cb32d1da41091517f8a30ea3761f1748069dc2f3d20ea8$r$);

-- Q72 (fill)
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r$英文$r$, $r$英文段考$r$, $r$三民課本 L5、L6；空美雜誌 12 月選文；107-110 年歷屆指考題詞彙$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$The switch was made so Japanese audiences could ＿＿＿＿ the situation.$r$, $r$[]$r$::jsonb, $r$["relate to"]$r$::jsonb, $r$正確答案：relate to。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["relate to"]}], "wordBank": ["(A) relate to", "(B) attributed", "(C) significance", "(D) stereotype", "(E) recommended", "(AB) transition", "(AC) nutrition", "(AD) altered"], "paperNumber": "112-1", "paper": "高三 上學期 第三次段考"}$r$::jsonb, $r$bc1887995b24618ce2c77cfc14c2eb432796c9f865f5eba5104f32e10c0ca7e6$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$bc1887995b24618ce2c77cfc14c2eb432796c9f865f5eba5104f32e10c0ca7e6$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2b7ed4bd7f76872d97078af132c580a03dfb59657814a71e0dd5ebb8d3638696$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f428704aa01cc7b5daf6cdd10169f926e7a0b394eec027aa9fde5221074102ef$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$97abe696d74ffa8af3be334090460903d4eadfb76d74ad166344fa3daec6b690$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e320d48237ed3aadc89cac239dca67de0fba3b2d4dc0f8dfaded89a0a336ae4f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b3e1b7a10a68dd7722fa33723a578cfe58f27d5a25067ff3a8d8d68922ce018$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e0a1b6ec1426b1a8786b3d8ef4161874da64f392a5d87f91f9cf7015c426ff7a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$296d84d56c26ced9e7003ddb2a417dd656c507de64438bf78d5820c9fe09d3e2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$84bdcb33ac6704482cc17dd1efffe3914e5fe024aa7ed7c77ae7834ba879ed38$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f3b64403a6be930327edac34b94afe355c91eefad12cc5f20420e744f50ac92$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$decb5edc14e4cd166ce9dfaa343ee5776e84d06c30cf640d05b2705748ba461e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$50f1f1d1d0b700ef2e06add076e8af6d7a7d63d768d1652c6d8ce38ffc1a504a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4935aac6a3cb0d50fa257a44ac1b6056f43115de1b97aa4e74a3e0b572e48066$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$98cf429f4ba93655e36c8f66395edbff0a1c708dc3c9503515441414b82ab865$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bfc1d3e6a37da55e5576e4bbcd62f19577821b4d68a810f1a7027c73c6a9899d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$af7086167c7cfcd0c6e20e36495d48248b565dc5ca118974edee675fe541be70$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$20fe2da73606289a447488bf2c05df408f7bc07a06800a246666384169794744$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6c8074b551e5af0cf60fb03de5ec0cb694552bce58d890d97758709d68aa1572$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8466284966929d84adf641592300f05573be4e1d3cc349b67aa456d232b9558b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2931fac1318207029f3cc4ee00a99c8eac062e4c0fe1a3a8653937532a71cd4b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d0d1bc7e35f75c44388a9c66f5ef974237973e83885c7ce0d1566986f1a23af6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8dfc0a3f2f39e9b2c197f481cbff65d57b15329afe9e5aa851b075ea38a4ff2f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b9a508e8f28220b29ccb69775facec60f8c1a92f1f994c8b4b76a7428bfafac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67a74e775fe293f37a7371826d7d7e411e3f2bd8019197ee86eda6acdc8082dc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dc7d1d84c449d8f3c6e9e8b174453c3be8e0d635b12735f605719cf0dea33009$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9493fc9462465a6e33bc284d1a9d67b6d5a8884a50c429305eb0657147af3a3b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d2717a67719df3d1dcfb53898ed30a0556541e4fe68753331a887873aa6fc2ee$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6837a2bc6e9baa10d83972fb3037555963d78d1f4c8e84cdd0006c026ecd4d25$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$96df7fb4924cfbbda5c88a19b901ed8d66e4abcf679a9c426169e3b3d3389a61$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aa9b31672bbfc51b08d3073f5d62a61d1b6768b554ca72dedfbbebbb53ed9c6b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$853af318ef99cd15e46e8d313b18846f58965ce65b3a41d45fe58c9661a608e8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4442c22f8c9031eb0bbcccacbce2f3f63071778cbdf79e4727bbca822848b6ea$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e7e29ea31a7cd0c2cd2f75abcaa89784604a1f7b1609d937285032399ad5f443$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f2e44df99c46ca0e0e764602cd6245bea3793b542fa5065cc400017e449182d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$083a7253fd2c0efeee4b84fe8f71d82864f0d8cc3c19cbfa9983dcce67971003$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a560116b444ad74bbe0a75ad7742cb43a44ae6faac5a6fe784800d0347934442$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4290ceb617c8fe619b07c811d0d3178113bb0e1343c8e23a22cb13089e0b8496$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2566e116f98cdfb8a53731e2063cf71abb54f7f19022f7946cc6c77adc0cbf8e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1c4ff0a7583de1c0b06f03e568998cf9b23d29328188df6f598f5914c3641d24$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ad1e6d2241b5a74198e4593dee49496cd7f6bef2a4da187deff8fb035c72632e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a9cf0df8bcb494399651014806210f79b830fec5433c522cadde44df63bd89f2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ca0f827f22cf86d752d20939bdd76c423c392952b581741246f0bc6e8c10a528$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$511f8a76f57aca7bc570c1d872cb192fa53dcf4fb63cc448b3cdbdbee3a05fe4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ff90c5aa4f18a89b12fb42499b0041992473033914d04e092b1b4d078789bc8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea75c08c518a619a6fa8cf77665d7775d2f5dba499e05134057498461f73d515$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6862a8436e1eda569c4a9e4a5f3bd8239e8ada2781f4415465cb8a492553ebba$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$39920350d7e166d1d4085c2965203d1eda7b863288bb0d79277a92fd30cc5644$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9935f4d76fb567557e7f20d507c86e4d4a5bcbb5f403a37d8559f7940ecf105e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2f98d8d4e47fc5c53a54f696f72ea894934056120254d10f06f720c3c02284ed$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bcc4e8bd39a28b3fcab9f15c67ee6cc5adaf41a428ae40893cb826e255d4741c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dd94cc87f7ca2dd068dbdc1290084f6db47d3052702d19658c81a7e1f0515211$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5f8defe13a53641925f920262e243c0128abbda72598a832f8f4ead918aafd7b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a7fe941caeea64c3abecbae3605284c79ca5444c07f4c9664d31d694f7eafb50$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7c87c9405fdf661dd512ae8b613fe192197c501818aba35f85efb84026b851f0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$87a6f93ec7aed095ca8b8a9d8de1b2e03233998833d3ef31496d8272bb09a43a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e4503430d7bcfaf43c3eaca3816334d57e414474fc646c2f0078b00260157ce7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bfa54c929b532ccd4c44087306de81f2d57b7898abaa00b24062f9764b29dfe5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ae5ea315a85f7bedbf863c298757d190627881ac95658bf31b0258bc33d28e7e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5983a167cfb5e4f3d8eeae036e16bb376dced3a642ff690cc33b4908b5d84d0e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bab6224a2c2588f829437c60bc84ae236c7654b332c9130ce933cfdb21e9811f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d6fe703bedf2bedb1cc31be3f2ca5b25cb9f7b0c57cb6f735f573cdbb79b520d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$99adcc71a9a94750c1f1b40f6ef21bed0b6549a9d5a73dcb64aed0c86c641bfc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1c2eda99f007bcc408e5eab49b3e79092e5c34b86b9be42bd6cf4f135fafa6f3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c1745a04fec257e533882b6a1914e2047f909acd79cd69e8d3bc907bee846a60$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$348a1c9a0e53dd06e556c67b43f9c3b6778fbe4debc2aded2ea59d6f77f638e1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c59812b72f085be4e9913cc49bd28d0530f45de17c623a554e0ec7d290d47694$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$8cfc69cafd6f994c93633157011dbf88cb413937dcd4ffc69acc3f711ccfc6fc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$11f6b63031c0006a6006509e3c39539f355f93d6edfd4990cb9612b0dbae65eb$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6ee2169ecb93d449b9f7103b56861bb32792d3042b56702b47450fbdfb8d576d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7bc0722a83e6a850dcbb831ca778646577a2d85e68f54f421553b00380861fc8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7fc661eb8e954de4ed474f50a5fcb648dc20e84140e1cf9e69b72ac0c658c54f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$4ae6f39da1f93e8b8067dd7c9cca56dfb351db88bd32469bca7087f8e41efa95$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$dff7679ae19fd037936f6ae73ea707e507e9e32b88368461c79af1c86770249a$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9e3f4c8cf9405ac396d2d6e742e1370dbf1312bb4725a536f421f6667b3bd36b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ba2e4c83086414a071e2b5bbdc7329e4ee8b4aecf1db1f9f1c2c770e2c55490$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$429d56dc7ac2cd6b435894d67847b8070faedee183730cb3ffc35fbdf48001fd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$90a597b5539998c5ed8d4470f0e0aaa62cb722bea8beeb589b6bf0a91d53ce10$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$91d41d9718d4c78867819eec7fa393c5e382552677da844317e6daaaf43ef8a9$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$516eda2374d92e13fea1188cf85fc003cbe83628156ce0fa3ad195ada8bc0060$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b430c800284be595e1cb32d1da41091517f8a30ea3761f1748069dc2f3d20ea8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$827344fe-92e1-4ac9-bf59-23b77dd08233$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:a261e0e7-c4e3-4211-ac3d-c164a58595e2", "source": "minglun-112-1-grade3"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$bc1887995b24618ce2c77cfc14c2eb432796c9f865f5eba5104f32e10c0ca7e6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 1, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2b7ed4bd7f76872d97078af132c580a03dfb59657814a71e0dd5ebb8d3638696$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 2, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f428704aa01cc7b5daf6cdd10169f926e7a0b394eec027aa9fde5221074102ef$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 3, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$97abe696d74ffa8af3be334090460903d4eadfb76d74ad166344fa3daec6b690$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 4, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e320d48237ed3aadc89cac239dca67de0fba3b2d4dc0f8dfaded89a0a336ae4f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 5, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b3e1b7a10a68dd7722fa33723a578cfe58f27d5a25067ff3a8d8d68922ce018$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 6, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e0a1b6ec1426b1a8786b3d8ef4161874da64f392a5d87f91f9cf7015c426ff7a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 7, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$296d84d56c26ced9e7003ddb2a417dd656c507de64438bf78d5820c9fe09d3e2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 8, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$84bdcb33ac6704482cc17dd1efffe3914e5fe024aa7ed7c77ae7834ba879ed38$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 9, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f3b64403a6be930327edac34b94afe355c91eefad12cc5f20420e744f50ac92$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 10, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$decb5edc14e4cd166ce9dfaa343ee5776e84d06c30cf640d05b2705748ba461e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 11, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$50f1f1d1d0b700ef2e06add076e8af6d7a7d63d768d1652c6d8ce38ffc1a504a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 12, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4935aac6a3cb0d50fa257a44ac1b6056f43115de1b97aa4e74a3e0b572e48066$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 13, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$98cf429f4ba93655e36c8f66395edbff0a1c708dc3c9503515441414b82ab865$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 14, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bfc1d3e6a37da55e5576e4bbcd62f19577821b4d68a810f1a7027c73c6a9899d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 15, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$af7086167c7cfcd0c6e20e36495d48248b565dc5ca118974edee675fe541be70$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 16, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$20fe2da73606289a447488bf2c05df408f7bc07a06800a246666384169794744$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 17, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6c8074b551e5af0cf60fb03de5ec0cb694552bce58d890d97758709d68aa1572$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 18, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8466284966929d84adf641592300f05573be4e1d3cc349b67aa456d232b9558b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 19, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2931fac1318207029f3cc4ee00a99c8eac062e4c0fe1a3a8653937532a71cd4b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 20, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d0d1bc7e35f75c44388a9c66f5ef974237973e83885c7ce0d1566986f1a23af6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 21, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8dfc0a3f2f39e9b2c197f481cbff65d57b15329afe9e5aa851b075ea38a4ff2f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 22, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b9a508e8f28220b29ccb69775facec60f8c1a92f1f994c8b4b76a7428bfafac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 23, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67a74e775fe293f37a7371826d7d7e411e3f2bd8019197ee86eda6acdc8082dc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 24, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dc7d1d84c449d8f3c6e9e8b174453c3be8e0d635b12735f605719cf0dea33009$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 25, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9493fc9462465a6e33bc284d1a9d67b6d5a8884a50c429305eb0657147af3a3b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 26, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d2717a67719df3d1dcfb53898ed30a0556541e4fe68753331a887873aa6fc2ee$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 27, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6837a2bc6e9baa10d83972fb3037555963d78d1f4c8e84cdd0006c026ecd4d25$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 28, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$96df7fb4924cfbbda5c88a19b901ed8d66e4abcf679a9c426169e3b3d3389a61$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 29, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aa9b31672bbfc51b08d3073f5d62a61d1b6768b554ca72dedfbbebbb53ed9c6b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 30, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$853af318ef99cd15e46e8d313b18846f58965ce65b3a41d45fe58c9661a608e8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 31, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4442c22f8c9031eb0bbcccacbce2f3f63071778cbdf79e4727bbca822848b6ea$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 32, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e7e29ea31a7cd0c2cd2f75abcaa89784604a1f7b1609d937285032399ad5f443$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 33, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f2e44df99c46ca0e0e764602cd6245bea3793b542fa5065cc400017e449182d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 34, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$083a7253fd2c0efeee4b84fe8f71d82864f0d8cc3c19cbfa9983dcce67971003$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 35, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a560116b444ad74bbe0a75ad7742cb43a44ae6faac5a6fe784800d0347934442$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 36, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4290ceb617c8fe619b07c811d0d3178113bb0e1343c8e23a22cb13089e0b8496$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 37, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2566e116f98cdfb8a53731e2063cf71abb54f7f19022f7946cc6c77adc0cbf8e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 38, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1c4ff0a7583de1c0b06f03e568998cf9b23d29328188df6f598f5914c3641d24$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 39, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ad1e6d2241b5a74198e4593dee49496cd7f6bef2a4da187deff8fb035c72632e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 40, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a9cf0df8bcb494399651014806210f79b830fec5433c522cadde44df63bd89f2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 41, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ca0f827f22cf86d752d20939bdd76c423c392952b581741246f0bc6e8c10a528$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 42, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$511f8a76f57aca7bc570c1d872cb192fa53dcf4fb63cc448b3cdbdbee3a05fe4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 43, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ff90c5aa4f18a89b12fb42499b0041992473033914d04e092b1b4d078789bc8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 44, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea75c08c518a619a6fa8cf77665d7775d2f5dba499e05134057498461f73d515$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 45, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6862a8436e1eda569c4a9e4a5f3bd8239e8ada2781f4415465cb8a492553ebba$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 46, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$39920350d7e166d1d4085c2965203d1eda7b863288bb0d79277a92fd30cc5644$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 73, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9935f4d76fb567557e7f20d507c86e4d4a5bcbb5f403a37d8559f7940ecf105e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 74, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2f98d8d4e47fc5c53a54f696f72ea894934056120254d10f06f720c3c02284ed$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 75, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bcc4e8bd39a28b3fcab9f15c67ee6cc5adaf41a428ae40893cb826e255d4741c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 76, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dd94cc87f7ca2dd068dbdc1290084f6db47d3052702d19658c81a7e1f0515211$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 77, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5f8defe13a53641925f920262e243c0128abbda72598a832f8f4ead918aafd7b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 78, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a7fe941caeea64c3abecbae3605284c79ca5444c07f4c9664d31d694f7eafb50$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 79, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7c87c9405fdf661dd512ae8b613fe192197c501818aba35f85efb84026b851f0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 80, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$87a6f93ec7aed095ca8b8a9d8de1b2e03233998833d3ef31496d8272bb09a43a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 47, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e4503430d7bcfaf43c3eaca3816334d57e414474fc646c2f0078b00260157ce7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 48, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bfa54c929b532ccd4c44087306de81f2d57b7898abaa00b24062f9764b29dfe5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 49, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ae5ea315a85f7bedbf863c298757d190627881ac95658bf31b0258bc33d28e7e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 50, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5983a167cfb5e4f3d8eeae036e16bb376dced3a642ff690cc33b4908b5d84d0e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 51, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bab6224a2c2588f829437c60bc84ae236c7654b332c9130ce933cfdb21e9811f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 52, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d6fe703bedf2bedb1cc31be3f2ca5b25cb9f7b0c57cb6f735f573cdbb79b520d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 53, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$99adcc71a9a94750c1f1b40f6ef21bed0b6549a9d5a73dcb64aed0c86c641bfc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 54, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1c2eda99f007bcc408e5eab49b3e79092e5c34b86b9be42bd6cf4f135fafa6f3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 55, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c1745a04fec257e533882b6a1914e2047f909acd79cd69e8d3bc907bee846a60$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 56, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$348a1c9a0e53dd06e556c67b43f9c3b6778fbe4debc2aded2ea59d6f77f638e1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 57, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c59812b72f085be4e9913cc49bd28d0530f45de17c623a554e0ec7d290d47694$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 58, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$8cfc69cafd6f994c93633157011dbf88cb413937dcd4ffc69acc3f711ccfc6fc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 59, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$11f6b63031c0006a6006509e3c39539f355f93d6edfd4990cb9612b0dbae65eb$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 60, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6ee2169ecb93d449b9f7103b56861bb32792d3042b56702b47450fbdfb8d576d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 61, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7bc0722a83e6a850dcbb831ca778646577a2d85e68f54f421553b00380861fc8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 62, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7fc661eb8e954de4ed474f50a5fcb648dc20e84140e1cf9e69b72ac0c658c54f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 63, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$4ae6f39da1f93e8b8067dd7c9cca56dfb351db88bd32469bca7087f8e41efa95$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 64, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$dff7679ae19fd037936f6ae73ea707e507e9e32b88368461c79af1c86770249a$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 65, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9e3f4c8cf9405ac396d2d6e742e1370dbf1312bb4725a536f421f6667b3bd36b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 66, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ba2e4c83086414a071e2b5bbdc7329e4ee8b4aecf1db1f9f1c2c770e2c55490$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 67, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$429d56dc7ac2cd6b435894d67847b8070faedee183730cb3ffc35fbdf48001fd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 68, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$90a597b5539998c5ed8d4470f0e0aaa62cb722bea8beeb589b6bf0a91d53ce10$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 69, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$91d41d9718d4c78867819eec7fa393c5e382552677da844317e6daaaf43ef8a9$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 70, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$516eda2374d92e13fea1188cf85fc003cbe83628156ce0fa3ad195ada8bc0060$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 71, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b430c800284be595e1cb32d1da41091517f8a30ea3761f1748069dc2f3d20ea8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 112-1 期末考 英文（三年級）$r$, $r${"paperNumber": 72, "source": "minglun-112-1-grade3"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$bc1887995b24618ce2c77cfc14c2eb432796c9f865f5eba5104f32e10c0ca7e6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
