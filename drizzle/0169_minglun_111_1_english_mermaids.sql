-- 明倫高中 111-1 期末考 英文（二年級）：92 題（72 單選 + 20 填空），段考衝刺題庫。
-- Source: Wei's own paper (明倫高中 111 學年度第 1 學期期末考 二年級英文科
-- 試題，PDF 8 頁：p.1 答案表、p.2 空白、p.3-7 試卷第 1-5 頁、p.8 空白）。
-- 題目、選項與題組文章逐字轉錄自試卷原文，未改寫、未改述、未生成任何題目；
-- 答案取自 PDF p.1 答案表（已逐題核對：72 題答案字母皆對應其選項，無不符）。
-- 解析僅為最簡事實：正確選項的字母與其選項原文，不做推論、不寫分析。
--
-- TITLE: hub name is "高二 上學期 第三次段考" (Wei's format 2026-12-13: {Grade} {上/下}學期
-- 第{N}次段考, N = 段 number: 一段=第一次, 二段=第二次, 三段=第三次). This replaces the earlier
-- "one meaningful English name" rule; the old title "Mermaids" is retired.
-- Mermaids is Part V's whole reading passage (Q85-92, incl. the paper's only
-- image question Q88) — the paper's most prominent single topic.
-- School/year/scope live only in this header comment and in question metadata
-- (provenance), never in the title.
--
-- EXAM IDENTITY: this is the 期末考 (final exam) for 111-1 高二. The answer-key
-- header says 第01次期末考; the paper header says 期末考 — same exam, the key
-- just adds 第01次. Do NOT confuse with the old 1111.pdf (6 pp, 第三次期中考,
-- 97 questions, generator 0166): different exam, different questions, nothing
-- reused from it — this paper was re-transcribed from scratch.
--
-- GRADE + SEMESTER: grade 2 (高二) per the paper header and the key header
-- (2年級); semester 第1學期 (上學期) per both headers. Grade IS in the SQL
-- (formal_scope.grade + bank grade). Semester IS in the SQL as
-- formal_scope "semester": 1 (1 = 上學期, 2 = 下學期; decided 2026-12-12 —
-- formalScope is jsonb, no migration needed; /exam-hubs/available returns
-- formalScope; do NOT use questionBanks.semester). Semester is also recorded
-- in the working notes (transcription.md + JSON metadata) and in this header.
--
-- SCOPE: the paper prints NO 範圍 line (header is only the title + the
-- computer-card instruction box), so formal_scope.chapters is [] and the
-- per-question chapter field is empty — honest empty, not a guessed scope.
--
-- SCORE: raw count only. 1 point per auto-scored question (72 single-choice
-- + 20 fill), target 92. The timed-attempt endpoint scores `points` per
-- correct answer (total 92). No translation in this paper.
-- The paper's own percentages (I 15% + II 45% + III 20% + IV 8% + V 12% =
-- 100%) do not map to uniform integer points per question (IV is 2 pts per
-- question, V 85-88 are 2 pts, 89-92 are 1 pt), so no percentage conversion
-- is attempted. Nothing converts to any other scale, no band / TOEIC / 學測
-- conversion, no fake content.
--
-- Q88 IMAGE: the paper's 4-picture table (Disney movie poster / Odyssey siren
-- / Sirenas Academy mermaiding / Denmark statue, with captions 1-4) is NOT in
-- the repo. Q88 metadata.images points at /english-1111-g2-q88-fig.png (Wei
-- uploads the file to public/; the <img> hides silently until it exists).
-- This crop is shared with the sibling transcription (english-1111-g2/) so
-- there is only one upload path for the figure; a copy lives in this work
-- dir too. The sibling crop (1200x370) was verified against this paper's own
-- render — same four pictures + captions as the 300 dpi crop made here.
-- Q88's stem also lists the four table captions verbatim so the question stays
-- readable. Q88's options are the paper's order strings ("2 → 1 → 3 → 4" etc.).
-- Q89-92 print no option text on the paper — only the instruction to mark A if
-- the statement IS the advantage of mermaiding, or B if NOT — so their options
-- are the bare labels "A"/"B" (precedent: 0164 Q53) and the full instruction
-- is in each stem.
--
-- CLOZE / GROUPED STEMS: the paper prints no separate question sentence for
-- cloze / discourse blanks — the blank sits in the passage. Each such
-- question's stem is the verbatim sentence containing its blank (for discourse,
-- the two verbatim sentences around the blank), so the stem is distinct per
-- question and no wording is invented. EXCEPTION, shared sentences: several
-- blanks share one printed sentence (Q16+17, Q21+22, Q25+26, Q32+33, Q37+38,
-- Q39+40+41, Q50+51+52, Q55+56, Q58+59+60). For those, the stem is that
-- sentence plus adjacent verbatim sentence(s) as needed so every stem stays
-- distinct — preceding sentence for the first blank, following sentence for
-- the second, both for the third (Q39+40+41 needed a different split because
-- Q38's following sentence IS Q39's sentence: Q39 is shared+following, Q40
-- is preceding+shared+following, Q41 is the shared sentence alone). Still
-- 100% verbatim, only extended, so every fingerprint stays unique.
-- The full group passage is prefixed as 【第 X-Y 題】 like 0163/0164.
-- Double blanks with the SAME number in one sentence (Q20, Q27, Q46) are one
-- question each; the sentence is used once, with both blanks shown.
--
-- PRINT QUIRKS (transcribed verbatim, NOT corrected): "Fireworks displays
-- usually symbols of celebration." (no verb), "the fireworks causes serious
-- effects", "Pingxi Lantern Festival ... cause environmental damage",
-- "Capturing animals or swallowed by those poor creatures", "Since Paris had
-- fell in love with Helen", "Thank to the Choose Love store" (Q21 option D),
-- "the goddess of wisdom suggested that a horse __57__ to end the war starting
-- with an apple". See transcription.md for the full list.
--
-- TIMING: each question's created_at is now() + (N * interval '1 second')
-- with N = paper number - 1 (0-91, full paper order Q1-Q92). now() is
-- constant inside one transaction, so without the offset all 92 rows would
-- tie and ORDER BY created_at (the /exam-hubs/:id/questions endpoint)
-- could return them out of paper order.
--
-- IDEMPOTENCY: hub guarded on id, bank on scope, questions on fingerprint,
-- memberships ON CONFLICT DO NOTHING, question_sources guarded on
-- (question_id, source_type). Safe to rerun; second run changes nothing.
--
-- BANK createdBy: (SELECT id FROM users WHERE role='owner' ORDER BY
-- created_at ASC LIMIT 1) — question_banks.created_by is NOT NULL and the
-- live DB's owner is roy. Same pattern as 0163/0164.
--
-- COUNT RECONCILIATION (verified against the scanned paper, PDF pp.1-8):
--   Q1-15 Vocabulary: 15; Q16-30 Cloze (Choose Love): 15; Q31-45 Cloze
--   (fireworks / Pingxi lanterns): 15; Q46-60 Cloze (Greek myths / Trojan
--   War): 15; Q61-80 文意選填: 20 (61-65 Sydney, 66-75 memory, 76-80
--   Taiwan wildlife) — included as type "fill" (one blank each, 1 pt);
--   Q81-84 Discourse Structure (Amanda Seyfried): 4; Q85-92 Reading
--   (mermaids): 8 (85-88 four-option, 89-92 A/B). TOTAL on the paper: 92
--   questions. TOTAL in this SQL: 92 questions (72 single-choice + 20 fill),
--   1 hub, 1 bank. Key rows 93-100 are blank on the paper's own key table
--   — no Q93-100 exist.
--
-- ANSWER-KEY COVERAGE: all 72 letters read from the PDF p.1 answer table;
-- none guessed. Cross-check (this generator, fail-loud): every answer letter
-- exists in that question's options. Semantic spot-checks pass: e.g. Q51 A
-- (make, subjunctive after "ordered that"), Q60 C (Considered), Q67 AE
-- (physical — two-letter bank label, not two answers), Q88 B (2 → 4 → 1 → 3:
-- Odyssey sirens → 1836 statue → 1989 Disney film → 2013 academy).
-- LOW-CONFIDENCE ANSWERS: none. UNCERTAIN READINGS: none — every word was
-- re-checked at 300 dpi where the 150 dpi render was ambiguous.
-- FILL / 文意選填 (Q61-80, type "fill", 1 pt each): stem = the verbatim
-- sentence containing the blank, prefixed with its 【第 X-Y 題】 group range,
-- blank marker replaced with ＿＿＿＿ (4x U+FF3F); answer = the key word;
-- metadata.blanks = [{hint: "", points: 1, answers: [word]}]; paperNumber
-- "111-1", paper "Mermaids". No letter hints on this paper, so hint is "".
-- FIDELITY GAP: on the paper each bank shares one option bank (61-65 A-E,
-- 66-75 A-E + AB/BC/CD/DE/AE, 76-80 A-E; each option used once — verified
-- by this generator) and the student picks from the bank. UPDATE 2026-12-12
-- (Wei): each fill now carries metadata.wordBank, the bank's printed
-- option list (66-75 combos in printed order AB, BC, CD, DE, AE), display
-- only -- the fidelity gap is closed. Keys: 61 C, 62 B, 63 E, 64 D, 65 A;
-- 66 A, 67 AE,
-- 63 E, 64 D, 65 A; 66 A, 67 AE,
-- 68 D, 69 BC, 70 C, 71 AB, 72 DE, 73 E, 74 CD, 75 B; 76 E, 77 D, 78 C,
-- 79 B, 80 A.

-- Dedicated question bank for the hub (inserted BEFORE the hub:
-- exam_hubs.question_bank_id is a real FK to question_banks(id))
INSERT INTO question_banks (id, name, description, subject, grade, education_level, scope, bank_kind, scope_metadata, visibility, status, created_by)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$高二 上學期 第三次段考 專屬題庫$r$, $r$明倫高中 111 學年度第 1 學期期末考 二年級英文科試題：管理員匯入的原卷題目$r$, $r$英文$r$, $r$2$r$, $r$senior$r$, $r$exam:9dba49a5-6aae-47c4-a32e-07a618446b5c$r$, $r$exam$r$, $r${"examHubId": "9dba49a5-6aae-47c4-a32e-07a618446b5c"}$r$::jsonb, $r$private$r$, $r$published$r$, (SELECT id FROM users WHERE role = 'owner' ORDER BY created_at ASC LIMIT 1)
WHERE NOT EXISTS (SELECT 1 FROM question_banks WHERE scope = $r$exam:9dba49a5-6aae-47c4-a32e-07a618446b5c$r$);

-- Exam hub (published, any school, grade 2, final exam)
INSERT INTO exam_hubs (id, name, education_level, school_name, grade, exam_number, target_score, open_at, close_at, status, announcement, allow_vocabulary, allow_self_quiz, allow_timed_exam, allow_score_analysis, formal_scope, question_bank_id, created_by)
SELECT $r$9dba49a5-6aae-47c4-a32e-07a618446b5c$r$::uuid, $r$高二 上學期 第三次段考$r$, $r$senior$r$, $r$$r$, 2, $r$期末考$r$, 92, NULL, NULL, $r$published$r$, $r$高二 上學期 第三次段考：92 題（單選 72 題、填空 20 題），每題 1 分，滿分 92 分，答錯不倒扣。$r$, false, false, true, true, $r${"educationLevel": "senior", "schoolName": "", "grade": 2, "semester": 1, "subject": "英文", "examNumber": "期末考", "chapters": [], "units": [], "vocabularyRange": [], "questionTypes": ["single", "fill"], "difficulty": "normal", "timeLimitSeconds": 5520}$r$::jsonb, $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, NULL
WHERE NOT EXISTS (SELECT 1 FROM exam_hubs WHERE id = $r$9dba49a5-6aae-47c4-a32e-07a618446b5c$r$::uuid);

-- Q1
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$It's natural to feel some ___ and to shake like a leaf at the first time you give a public speech.$r$, $r$["anxiety", "gratitude", "privacy", "charity"]$r$::jsonb, $r$["anxiety"]$r$::jsonb, $r$正確答案：(A)anxiety。$r$, $r${"paperNumber": 1, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$100f7d2a326bccd2e8b29648958db45c099ed33c885e15bb5d2b942d9939753b$r$, now() + (0 * interval '1 second'), now() + (0 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$100f7d2a326bccd2e8b29648958db45c099ed33c885e15bb5d2b942d9939753b$r$);

-- Q2
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Nick Vujicic, a world-renowned speaker without arms and legs, is a living example of living with a positive ___ and love in his heart.$r$, $r$["companion", "attitude", "assistance", "institute"]$r$::jsonb, $r$["attitude"]$r$::jsonb, $r$正確答案：(B)attitude。$r$, $r${"paperNumber": 2, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$ad8411623acc5da61a9bcf29cc917d6e7b786790c87e4f32ddf52aacc783a986$r$, now() + (1 * interval '1 second'), now() + (1 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ad8411623acc5da61a9bcf29cc917d6e7b786790c87e4f32ddf52aacc783a986$r$);

-- Q3
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Sarah shouted excitedly right after she caught a ___ of the famous singer when she ran from the hotel to his car.$r$, $r$["fraud", "stroke", "sweep", "glimpse"]$r$::jsonb, $r$["glimpse"]$r$::jsonb, $r$正確答案：(D)glimpse。$r$, $r${"paperNumber": 3, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$ac292901da707dcd4053944f708837c17d801b517ad57d252da154b1063b7440$r$, now() + (2 * interval '1 second'), now() + (2 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ac292901da707dcd4053944f708837c17d801b517ad57d252da154b1063b7440$r$);

-- Q4
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Ethan searched the house ___, but he just couldn't find his wallet anywhere in the house.$r$, $r$["irregularly", "internationally", "thoroughly", "subsequently"]$r$::jsonb, $r$["thoroughly"]$r$::jsonb, $r$正確答案：(C)thoroughly。$r$, $r${"paperNumber": 4, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$47fdebba69b6d364ddc93e86f8643ffa6bfff975070f5c013d6479abd8dd6f2e$r$, now() + (3 * interval '1 second'), now() + (3 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$47fdebba69b6d364ddc93e86f8643ffa6bfff975070f5c013d6479abd8dd6f2e$r$);

-- Q5
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Gotham City, best known as the home of the superhero Batman, gains a bad ___ in the story due to its high crime rate.$r$, $r$["reception", "restriction", "reputation", "recommendation"]$r$::jsonb, $r$["reputation"]$r$::jsonb, $r$正確答案：(C)reputation。$r$, $r${"paperNumber": 5, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$1266a181469c9a4d539423f8ab2cad8b2637f35a816e8a7f503f702204b04767$r$, now() + (4 * interval '1 second'), now() + (4 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1266a181469c9a4d539423f8ab2cad8b2637f35a816e8a7f503f702204b04767$r$);

-- Q6
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The tennis competition was ___ due to the sudden heavy rain and was delayed until tomorrow.$r$, $r$["conducted", "rescued", "interrupted", "exiled"]$r$::jsonb, $r$["interrupted"]$r$::jsonb, $r$正確答案：(C)interrupted。$r$, $r${"paperNumber": 6, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$f5aef95f9b3a882cb5327ca007de25fe8de9b695e6d2406de51e6ebba603d0a3$r$, now() + (5 * interval '1 second'), now() + (5 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f5aef95f9b3a882cb5327ca007de25fe8de9b695e6d2406de51e6ebba603d0a3$r$);

-- Q7
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Totally believing in her manager over decades, the movie star had ___ confidence in his ability to handle the press well.$r$, $r$["absolute", "widespread", "singular", "practical"]$r$::jsonb, $r$["absolute"]$r$::jsonb, $r$正確答案：(A)absolute。$r$, $r${"paperNumber": 7, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$33d47f0bb1177417ec6225247c3c57fb1e8fbc1cd316ad6e84db5e6e5694cf44$r$, now() + (6 * interval '1 second'), now() + (6 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$33d47f0bb1177417ec6225247c3c57fb1e8fbc1cd316ad6e84db5e6e5694cf44$r$);

-- Q8
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Yanai, the founder of Uniqlo, puts his success down to his "One Win, Nine Losses" motto, which was also the title of his ___ published in 2003.$r$, $r$["institute", "autobiography", "cemetery", "workout"]$r$::jsonb, $r$["autobiography"]$r$::jsonb, $r$正確答案：(B)autobiography。$r$, $r${"paperNumber": 8, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$f22d9f2e6727508ecf342a17eb4301a0b813b091ed678f6832584806a200b245$r$, now() + (7 * interval '1 second'), now() + (7 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f22d9f2e6727508ecf342a17eb4301a0b813b091ed678f6832584806a200b245$r$);

-- Q9
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The K-drama My Love from the Star was streamed more than 1.3 billion times in China. ___, the lipstick used by the female lead in the drama also sold out elsewhere in Asia.$r$, $r$["Worldwide", "Otherwise", "Nowadays", "Meanwhile"]$r$::jsonb, $r$["Meanwhile"]$r$::jsonb, $r$正確答案：(D)Meanwhile。$r$, $r${"paperNumber": 9, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$e961d71cce02d5bc0227447a148231bab058d544a15d767580141aa34be222f8$r$, now() + (8 * interval '1 second'), now() + (8 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e961d71cce02d5bc0227447a148231bab058d544a15d767580141aa34be222f8$r$);

-- Q10
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The metaverse is defined as a(n) ___ universe that blends aspects of digital technologies including video-conferencing, email, social media and live-streaming.$r$, $r$["virtual", "economic", "mammal", "crystal"]$r$::jsonb, $r$["virtual"]$r$::jsonb, $r$正確答案：(A)virtual。$r$, $r${"paperNumber": 10, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$ab624ca4676d45d879b27d7426057ec8a6351f328b14c01859d826a0ec531dce$r$, now() + (9 * interval '1 second'), now() + (9 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ab624ca4676d45d879b27d7426057ec8a6351f328b14c01859d826a0ec531dce$r$);

-- Q11
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The Argentina team finally won the championship of the FIFA World Cup because they performed aggressively and almost ___ every game after entering the knockout stage.$r$, $r$["dominated", "departed", "disputed", "defeated"]$r$::jsonb, $r$["dominated"]$r$::jsonb, $r$正確答案：(A)dominated。$r$, $r${"paperNumber": 11, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$b69cf81f2b89c60a910385f1bd65e8814ed44920420507a4fc38fd6687e2c899$r$, now() + (10 * interval '1 second'), now() + (10 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b69cf81f2b89c60a910385f1bd65e8814ed44920420507a4fc38fd6687e2c899$r$);

-- Q12
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$After Maria's father had passed away, she ___ the business from her father.$r$, $r$["ended up", "tore apart", "spoke for", "took over"]$r$::jsonb, $r$["took over"]$r$::jsonb, $r$正確答案：(D)took over。$r$, $r${"paperNumber": 12, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$f6deb39519b65b3ff6f13a70ff359c440e84b4ad910ed4a3267c89b2970b3389$r$, now() + (11 * interval '1 second'), now() + (11 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f6deb39519b65b3ff6f13a70ff359c440e84b4ad910ed4a3267c89b2970b3389$r$);

-- Q13
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The city is a natural playground with many outdoor activities available for tourists to ___.$r$, $r$["participate", "involve in", "take part in", "be engaged"]$r$::jsonb, $r$["take part in"]$r$::jsonb, $r$正確答案：(C)take part in。$r$, $r${"paperNumber": 13, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$926a05442291c92f828a22a6ec96982652649f49fc5c1a47e0591f3906e0c388$r$, now() + (12 * interval '1 second'), now() + (12 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$926a05442291c92f828a22a6ec96982652649f49fc5c1a47e0591f3906e0c388$r$);

-- Q14
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$The car comes ___ a camera to assist the driver when parking.$r$, $r$["satisfied with", "referred to", "indebted to", "equipped with"]$r$::jsonb, $r$["equipped with"]$r$::jsonb, $r$正確答案：(D)equipped with。$r$, $r${"paperNumber": 14, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$e1c3bc381e58f9fc073a27efa95e39c9486224ebe6acb22b256efa9d53d6a064$r$, now() + (13 * interval '1 second'), now() + (13 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e1c3bc381e58f9fc073a27efa95e39c9486224ebe6acb22b256efa9d53d6a064$r$);

-- Q15
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$Similar to mortal government officials taking care of the affairs of the people in life, Tainan City God Temple actually ___ souls in the afterlife.$r$, $r$["looks over", "looks after", "looks for", "looks up"]$r$::jsonb, $r$["looks after"]$r$::jsonb, $r$正確答案：(B)looks after。$r$, $r${"paperNumber": 15, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1"}$r$::jsonb, $r$28e4f578b6809be1e1230ee1a98ccec4d077ec55d221265b4329c2deeef5334e$r$, now() + (14 * interval '1 second'), now() + (14 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$28e4f578b6809be1e1230ee1a98ccec4d077ec55d221265b4329c2deeef5334e$r$);

-- Q16
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees.$r$, $r$["Unless", "Unlike", "Despite", "Instead"]$r$::jsonb, $r$["Unlike"]$r$::jsonb, $r$正確答案：(B)Unlike。$r$, $r${"paperNumber": 16, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$e4d652dbe703a0dfa9388ac83bf6f747cd5587032291c953d727caa7e8ed1115$r$, now() + (15 * interval '1 second'), now() + (15 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e4d652dbe703a0dfa9388ac83bf6f747cd5587032291c953d727caa7e8ed1115$r$);

-- Q17
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

__16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store.$r$, $r$["which is empty", "are empty", "empty", "to be empty"]$r$::jsonb, $r$["empty"]$r$::jsonb, $r$正確答案：(C)empty。$r$, $r${"paperNumber": 17, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$86b9be3bce153f2c2b2dc81a0997ac6013b25c95ad5507a61ea308abead71921$r$, now() + (16 * interval '1 second'), now() + (16 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$86b9be3bce153f2c2b2dc81a0997ac6013b25c95ad5507a61ea308abead71921$r$);

-- Q18
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

"Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store.$r$, $r$["slogan", "curtain", "channel", "accent"]$r$::jsonb, $r$["slogan"]$r$::jsonb, $r$正確答案：(A)slogan。$r$, $r${"paperNumber": 18, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$a2ec1dc8980c3f03d11e0528f52215053526e3dfb290298765d58f09c822e22b$r$, now() + (17 * interval '1 second'), now() + (17 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a2ec1dc8980c3f03d11e0528f52215053526e3dfb290298765d58f09c822e22b$r$);

-- Q19
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future.$r$, $r$["raising", "to have raised", "that raised", "to be raised"]$r$::jsonb, $r$["to have raised"]$r$::jsonb, $r$正確答案：(B)to have raised。$r$, $r${"paperNumber": 19, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$a6c4ba5898e278d48ce027ebf2f34fe337a1359236950c9d618be51016cd0307$r$, now() + (18 * interval '1 second'), now() + (18 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a6c4ba5898e278d48ce027ebf2f34fe337a1359236950c9d618be51016cd0307$r$);

-- Q20
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.$r$, $r$["work; on", "compare; with", "devote; to", "depend; on"]$r$::jsonb, $r$["devote; to"]$r$::jsonb, $r$正確答案：(C)devote; to。$r$, $r${"paperNumber": 20, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$a558e2109a56571dc28669eb6d06effead78b078ce7f8fffa36937aa84d43c62$r$, now() + (19 * interval '1 second'), now() + (19 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a558e2109a56571dc28669eb6d06effead78b078ce7f8fffa36937aa84d43c62$r$);

-- Q21
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe. __21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases.$r$, $r$["Instead of", "Up to", "In addition to", "Thank to"]$r$::jsonb, $r$["Thank to"]$r$::jsonb, $r$正確答案：(D)Thank to。$r$, $r${"paperNumber": 21, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$0b020581954a6b5cbbc7128c913b590f024a39490c5086640ba15fac8b3c688e$r$, now() + (20 * interval '1 second'), now() + (20 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$0b020581954a6b5cbbc7128c913b590f024a39490c5086640ba15fac8b3c688e$r$);

-- Q22
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people.$r$, $r$["genuine", "grateful", "loyal", "nervous"]$r$::jsonb, $r$["genuine"]$r$::jsonb, $r$正確答案：(A)genuine。$r$, $r${"paperNumber": 22, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$40ef5ce437b99ef1af5f22ce23317665a352efb012281dbb161021f86a68ca66$r$, now() + (21 * interval '1 second'), now() + (21 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$40ef5ce437b99ef1af5f22ce23317665a352efb012281dbb161021f86a68ca66$r$);

-- Q23
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people.$r$, $r$["help out", "ask for", "think through", "pass on"]$r$::jsonb, $r$["think through"]$r$::jsonb, $r$正確答案：(C)think through。$r$, $r${"paperNumber": 23, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$c9d4dc114f622cce3acd5f3b7a10da7d93db20d5e3e006eec3a837243f984403$r$, now() + (22 * interval '1 second'), now() + (22 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c9d4dc114f622cce3acd5f3b7a10da7d93db20d5e3e006eec3a837243f984403$r$);

-- Q24
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

The items __24__ in the Choose Love store demonstrate the different needs refugees have.$r$, $r$["feature", "featured", "features", "featuring"]$r$::jsonb, $r$["featured"]$r$::jsonb, $r$正確答案：(B)featured。$r$, $r${"paperNumber": 24, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$de0998423f39d81589cb2ff602813ebf8d6a7e2a619c1a4d6f6e88c7febac297$r$, now() + (23 * interval '1 second'), now() + (23 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$de0998423f39d81589cb2ff602813ebf8d6a7e2a619c1a4d6f6e88c7febac297$r$);

-- Q25
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders.$r$, $r$["Fleeing", "Fled", "They fled", "Since they flee"]$r$::jsonb, $r$["Fleeing"]$r$::jsonb, $r$正確答案：(A)Fleeing。$r$, $r${"paperNumber": 25, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$e848a509ea3205933efce4b2ca10baae3a492d1e46d954d61ea48b6c76a7c383$r$, now() + (24 * interval '1 second'), now() + (24 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e848a509ea3205933efce4b2ca10baae3a492d1e46d954d61ea48b6c76a7c383$r$);

-- Q26
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

__25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill.$r$, $r$["may seek", "could be sought", "might have sought", "must have been sought"]$r$::jsonb, $r$["might have sought"]$r$::jsonb, $r$正確答案：(C)might have sought。$r$, $r${"paperNumber": 26, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$17ff44360780dcf252ef6eec5bac5693c8c4803c2e051f7bb4dcccf4a4e33e53$r$, now() + (25 * interval '1 second'), now() + (25 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$17ff44360780dcf252ef6eec5bac5693c8c4803c2e051f7bb4dcccf4a4e33e53$r$);

-- Q27
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill.$r$, $r$["shelter; from", "praise; for", "assure; of", "crowd; out"]$r$::jsonb, $r$["shelter; from"]$r$::jsonb, $r$正確答案：(A)shelter; from。$r$, $r${"paperNumber": 27, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$291b60bb8f0e6b4f427d728c6e2a74ed708fc91aa2b066c49366004829d1d721$r$, now() + (26 * interval '1 second'), now() + (26 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$291b60bb8f0e6b4f427d728c6e2a74ed708fc91aa2b066c49366004829d1d721$r$);

-- Q28
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees.$r$, $r$["call off", "insist on", "cater to", "turn to"]$r$::jsonb, $r$["cater to"]$r$::jsonb, $r$正確答案：(C)cater to。$r$, $r${"paperNumber": 28, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$2678d32fdf638255ca6d142adc48d7a434f6072594f940ab47a7135d86d380d7$r$, now() + (27 * interval '1 second'), now() + (27 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2678d32fdf638255ca6d142adc48d7a434f6072594f940ab47a7135d86d380d7$r$);

-- Q29
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

As the number of refugees __29__ since the war occurred, no one should ignore this problem.$r$, $r$["was increasing", "had increased", "have increased", "has been increasing"]$r$::jsonb, $r$["has been increasing"]$r$::jsonb, $r$正確答案：(D)has been increasing。$r$, $r${"paperNumber": 29, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$be09dc2b2495fcc1b323d1414be70da8471bbc6fd952bd62bc47c02c1f09e750$r$, now() + (28 * interval '1 second'), now() + (28 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$be09dc2b2495fcc1b323d1414be70da8471bbc6fd952bd62bc47c02c1f09e750$r$);

-- Q30
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 16-30 題】
Choose Love, a pop-up store run by an English charity, works on the serious refugee crisis in Europe. __16__ people shopping for themselves in other regular stores, customers in Choose Love are seen to walk out with their hands __17__ because they shop for refugees. "Shop your heart out, leave with nothing, and feel the love" is the __18__ of the store. It is seen as one of the most active organizations trying so hard to improve the situation of refugees. In fact, Choose Love is reported __19__ 750 thousand pounds in 2017, which helped refugees have a better future. Volunteers there also __20__ themselves __20__ raising awareness of the serious refugee crisis in Europe.

__21__ the Choose Love store, people are able to express their love and __22__ concern to refugees in need of help by making purchases. The aim of such stores is to urge buyers to __23__ how to satisfy the demands of less fortunate people. The items __24__ in the Choose Love store demonstrate the different needs refugees have. __25__ from their countries due to severe persecution, refugees __26__ day-to-day survival, hot meals and immediate protection when they arrived at Europe's borders. Hence, food, clothing, and blankets are items that have been provided in the store to __27__ refugees __27__ the chill. They also need other items for daily life after they find a place to settle and thus, the store also provides lamps and meal ingredients to __28__ these refugees. Aside from daily necessities, the store also offers legal services and medical care which help refugees start a new life when they move out of the camps.

As the number of refugees __29__ since the war occurred, no one should ignore this problem. Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need. Hopefully, with such aid, the people who are forced to abandon their countries can feel at home in the new land.

Next time, if you have a chance to visit Choose Love __30__ you can purchase for homeless refugees, don't hesitate to show your love to refugees in need.$r$, $r$["which", "where", "that", "what"]$r$::jsonb, $r$["where"]$r$::jsonb, $r$正確答案：(B)where。$r$, $r${"paperNumber": 30, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "16-30"}$r$::jsonb, $r$473a21fd32611fae0b4be0cc8b180141f6cd3fdd5b765a627be1df646cda7f2d$r$, now() + (29 * interval '1 second'), now() + (29 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$473a21fd32611fae0b4be0cc8b180141f6cd3fdd5b765a627be1df646cda7f2d$r$);

-- Q31
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

However, it may hardly __31__ to people that the fireworks causes serious effects.$r$, $r$["occur", "happen", "think", "strike"]$r$::jsonb, $r$["occur"]$r$::jsonb, $r$正確答案：(A)occur。$r$, $r${"paperNumber": 31, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$9da59b9a69a76595809ad98ee89be498ef07a9205c6ad0945e135b7d8c80e447$r$, now() + (30 * interval '1 second'), now() + (30 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9da59b9a69a76595809ad98ee89be498ef07a9205c6ad0945e135b7d8c80e447$r$);

-- Q32
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems.$r$, $r$["producing", "that produces", "is produced", "produced"]$r$::jsonb, $r$["produced"]$r$::jsonb, $r$正確答案：(D)produced。$r$, $r${"paperNumber": 32, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$2f0299bc87bc1e8288e2e8539bcfffd47cbe05b82036b117d3a01d26d8f812c5$r$, now() + (31 * interval '1 second'), now() + (31 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2f0299bc87bc1e8288e2e8539bcfffd47cbe05b82036b117d3a01d26d8f812c5$r$);

-- Q33
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect.$r$, $r$["fantastic", "precious", "poisonous", "domestic"]$r$::jsonb, $r$["poisonous"]$r$::jsonb, $r$正確答案：(C)poisonous。$r$, $r${"paperNumber": 33, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$b4aabd32b06e0ccf361bb1364072cdddbef1dab9f4f24f1fdda6a7d663da2932$r$, now() + (32 * interval '1 second'), now() + (32 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b4aabd32b06e0ccf361bb1364072cdddbef1dab9f4f24f1fdda6a7d663da2932$r$);

-- Q34
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect.$r$, $r$["put out", "put aside", "given up", "given off"]$r$::jsonb, $r$["given off"]$r$::jsonb, $r$正確答案：(D)given off。$r$, $r${"paperNumber": 34, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$cae5239d222ae00c823f4c8e2cd58c5fd0fd19567360418f681124b2c1a10ebf$r$, now() + (33 * interval '1 second'), now() + (33 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cae5239d222ae00c823f4c8e2cd58c5fd0fd19567360418f681124b2c1a10ebf$r$);

-- Q35
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground.$r$, $r$["reversed", "released", "relieved", "recalled"]$r$::jsonb, $r$["released"]$r$::jsonb, $r$正確答案：(B)released。$r$, $r${"paperNumber": 35, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$06700948ac97961548edbaff579aeffcc43b55f98cc89c6844c95b16b57f7062$r$, now() + (34 * interval '1 second'), now() + (34 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$06700948ac97961548edbaff579aeffcc43b55f98cc89c6844c95b16b57f7062$r$);

-- Q36
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife.$r$, $r$["reporting that", "reporting to", "reported that", "reported to"]$r$::jsonb, $r$["reported to"]$r$::jsonb, $r$正確答案：(D)reported to。$r$, $r${"paperNumber": 36, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$1eb6e57736e0f47d7248d43b33f4f7ae4b4c2d08835d3f3363a3c54231966a33$r$, now() + (35 * interval '1 second'), now() + (35 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1eb6e57736e0f47d7248d43b33f4f7ae4b4c2d08835d3f3363a3c54231966a33$r$);

-- Q37
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.$r$, $r$["Otherwise", "What's worse", "Surprisingly", "All in all"]$r$::jsonb, $r$["What's worse"]$r$::jsonb, $r$正確答案：(B)What's worse。$r$, $r${"paperNumber": 37, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$5402d02e3f0eae4343978473dea2719f36dc140f8b84ecb7fb23555600127d82$r$, now() + (36 * interval '1 second'), now() + (36 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5402d02e3f0eae4343978473dea2719f36dc140f8b84ecb7fb23555600127d82$r$);

-- Q38
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

__37__, falling lanterns which are still burning might even __38__ fires. In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__.$r$, $r$["result from", "lead by", "rise to", "contribute to"]$r$::jsonb, $r$["contribute to"]$r$::jsonb, $r$正確答案：(D)contribute to。$r$, $r${"paperNumber": 38, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$22ead5a51365291a19fcb2dcab526fb3d06aa060c1181ea0cf1bba6b4fd1abd0$r$, now() + (37 * interval '1 second'), now() + (37 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$22ead5a51365291a19fcb2dcab526fb3d06aa060c1181ea0cf1bba6b4fd1abd0$r$);

-- Q39
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted.$r$, $r$["of", "on", "in", "at"]$r$::jsonb, $r$["on"]$r$::jsonb, $r$正確答案：(B)on。$r$, $r${"paperNumber": 39, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$cb4bbd90bbf7ae5f923fb138c0e609c1db8d51954fdd75b78bcc6311c75f9d00$r$, now() + (38 * interval '1 second'), now() + (38 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cb4bbd90bbf7ae5f923fb138c0e609c1db8d51954fdd75b78bcc6311c75f9d00$r$);

-- Q40
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

__37__, falling lanterns which are still burning might even __38__ fires. In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted.$r$, $r$["ruin", "retain", "fetch", "quote"]$r$::jsonb, $r$["retain"]$r$::jsonb, $r$正確答案：(B)retain。$r$, $r${"paperNumber": 40, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$6dff77489b214c482cdff52c8c9189dde5af94eb9cb74d2e47936f3ac0634d5c$r$, now() + (39 * interval '1 second'), now() + (39 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6dff77489b214c482cdff52c8c9189dde5af94eb9cb74d2e47936f3ac0634d5c$r$);

-- Q41
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__.$r$, $r$["spoiled", "doubted", "furnished", "switched"]$r$::jsonb, $r$["spoiled"]$r$::jsonb, $r$正確答案：(A)spoiled。$r$, $r${"paperNumber": 41, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$67b4c086a5e9237a70cf8f13fbddb2b5a80005b815a5af9d60d00f50153c9437$r$, now() + (40 * interval '1 second'), now() + (40 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$67b4c086a5e9237a70cf8f13fbddb2b5a80005b815a5af9d60d00f50153c9437$r$);

-- Q42
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

Thankfully, some useful approaches to __42__ the pollution have already been adopted.$r$, $r$["decreased", "decrease", "decreasing", "be decreased"]$r$::jsonb, $r$["decreasing"]$r$::jsonb, $r$正確答案：(C)decreasing。$r$, $r${"paperNumber": 42, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$e056e127b4c15f96322a08813347ac9729e5705e3dc5489a73f64aa62a780f42$r$, now() + (41 * interval '1 second'), now() + (41 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$e056e127b4c15f96322a08813347ac9729e5705e3dc5489a73f64aa62a780f42$r$);

-- Q43
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

For instance, the government has cut down the number of fireworks __43__ fifty percent.$r$, $r$["at", "to", "with", "by"]$r$::jsonb, $r$["by"]$r$::jsonb, $r$正確答案：(D)by。$r$, $r${"paperNumber": 43, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$d6814d2c5d14ae762bbbed459abc511361b470b4dfce61c2aa535245835f7b2b$r$, now() + (42 * interval '1 second'), now() + (42 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d6814d2c5d14ae762bbbed459abc511361b470b4dfce61c2aa535245835f7b2b$r$);

-- Q44
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks.$r$, $r$["forming from", "making up", "composing of", "consisting of"]$r$::jsonb, $r$["consisting of"]$r$::jsonb, $r$正確答案：(D)consisting of。$r$, $r${"paperNumber": 44, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$6952512b226a209330753f898becd844e4f654a7a9bc33e2965e5b2dcf117644$r$, now() + (43 * interval '1 second'), now() + (43 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$6952512b226a209330753f898becd844e4f654a7a9bc33e2965e5b2dcf117644$r$);

-- Q45
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 31-45 題】
Fireworks displays usually symbols of celebration. Countless major events, especially the New Year's Eve countdown, have a wide variety of firework shows with colorful light effects. However, it may hardly __31__ to people that the fireworks causes serious effects. The dust __32__ by fireworks usually contains harmful and __33__ chemicals which can cause serious breathing problems. Moreover, the gas __34__ during letting off fireworks may generate the greenhouse effect. Similarly, Pingxi Lantern Festival, a unique ancient tradition, cause environmental damage as well after hundreds of thousands of beautiful sky lanterns __35__ into the night sky end up with becoming messy trash on the ground. Capturing animals or swallowed by those poor creatures, the metal wires of the lantern frames is widely __36__ endanger the wildlife. __37__, falling lanterns which are still burning might even __38__ fires.

In spite of the negative effects __39__ the environment, people in Taiwan still want to __40__ the enjoyable and profitable events and at the same time prevent our beautiful Formosa from being __41__. Thankfully, some useful approaches to __42__ the pollution have already been adopted. For instance, the government has cut down the number of fireworks __43__ fifty percent. One side of TAIPEI 101 is covered with a screen __44__ 140,000 LEDs to replace some of the fireworks. Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart. In brief, we are still a long way from being eco-friendly but it is our responsibility to get one step closer to sustainable development.

Besides, encouraged to use recyclable lanterns and to pick up the fallen ones, people can still enjoy the ancient cultural tradition which has __45__ in Taiwanese people's heart.$r$, $r$["taken root", "taken notice", "taken place", "taken part"]$r$::jsonb, $r$["taken root"]$r$::jsonb, $r$正確答案：(A)taken root。$r$, $r${"paperNumber": 45, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "31-45"}$r$::jsonb, $r$b44656d8a3292ed3ac1dde70593667b5d46301222b802a6e9287c24554aa3214$r$, now() + (44 * interval '1 second'), now() + (44 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b44656d8a3292ed3ac1dde70593667b5d46301222b802a6e9287c24554aa3214$r$);

-- Q46
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

They __46__ behaved well __46__ intended to set a good role model.$r$, $r$["rather; than", "either; or", "neither; nor", "not; but"]$r$::jsonb, $r$["neither; nor"]$r$::jsonb, $r$正確答案：(C)neither; nor。$r$, $r${"paperNumber": 46, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$d832dd5c38f9ffc557a0823a08767c8110ff2295ebe925fb93c30093d258deaf$r$, now() + (45 * interval '1 second'), now() + (45 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d832dd5c38f9ffc557a0823a08767c8110ff2295ebe925fb93c30093d258deaf$r$);

-- Q47
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses.$r$, $r$["promises", "conflicts", "surroundings", "commands"]$r$::jsonb, $r$["conflicts"]$r$::jsonb, $r$正確答案：(B)conflicts。$r$, $r${"paperNumber": 47, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$aca32637910b6e9d0eeb27639df30a2edde7844f9b4808686c973ad336cce468$r$, now() + (46 * interval '1 second'), now() + (46 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$aca32637910b6e9d0eeb27639df30a2edde7844f9b4808686c973ad336cce468$r$);

-- Q48
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

However, humans were __48__ chess pieces in the hands of the gods.$r$, $r$["not only", "rather than", "anything but", "nothing more than"]$r$::jsonb, $r$["nothing more than"]$r$::jsonb, $r$正確答案：(D)nothing more than。$r$, $r${"paperNumber": 48, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$2ba307a7fc0790fbab328ace431ea78a1d4103dc565d144b0c09707e4ca95027$r$, now() + (47 * interval '1 second'), now() + (47 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2ba307a7fc0790fbab328ace431ea78a1d4103dc565d144b0c09707e4ca95027$r$);

-- Q49
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

The seeds of Troy's destruction __49__ before the Trojan War started.$r$, $r$["have sown", "is sown", "had been sown", "sowed"]$r$::jsonb, $r$["had been sown"]$r$::jsonb, $r$正確答案：(C)had been sown。$r$, $r${"paperNumber": 49, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$cf712869e2fd32bb37e44872ab12f3e0bd3d280cc8d94acfccfe1896710aa013$r$, now() + (48 * interval '1 second'), now() + (48 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$cf712869e2fd32bb37e44872ab12f3e0bd3d280cc8d94acfccfe1896710aa013$r$);

-- Q50
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice.$r$, $r$["offend", "defend", "deserve", "overlook"]$r$::jsonb, $r$["offend"]$r$::jsonb, $r$正確答案：(A)offend。$r$, $r${"paperNumber": 50, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$171e8fb91d3ff74ce6a7e659570d36662c3d32c659c35e859d8ef41d73306f12$r$, now() + (49 * interval '1 second'), now() + (49 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$171e8fb91d3ff74ce6a7e659570d36662c3d32c659c35e859d8ef41d73306f12$r$);

-- Q51
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits.$r$, $r$["make", "was made", "makes", "making"]$r$::jsonb, $r$["make"]$r$::jsonb, $r$正確答案：(A)make。$r$, $r${"paperNumber": 51, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$d407bae347f4e269fa1a466edbc89580d6586b6bb2f1302cec8110e64222c5cd$r$, now() + (50 * interval '1 second'), now() + (50 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d407bae347f4e269fa1a466edbc89580d6586b6bb2f1302cec8110e64222c5cd$r$);

-- Q52
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen.$r$, $r$["because", "if only", "though", "unless"]$r$::jsonb, $r$["unless"]$r$::jsonb, $r$正確答案：(D)unless。$r$, $r${"paperNumber": 52, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$42b2a28f694772678dd8bbbe7d7bf4905006da0bf2dd37e0bb851eb7222a2ab6$r$, now() + (51 * interval '1 second'), now() + (51 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$42b2a28f694772678dd8bbbe7d7bf4905006da0bf2dd37e0bb851eb7222a2ab6$r$);

-- Q53
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him.$r$, $r$["as well as", "upon", "as soon as", "until"]$r$::jsonb, $r$["upon"]$r$::jsonb, $r$正確答案：(B)upon。$r$, $r${"paperNumber": 53, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$07e478cbdc5ada8c107286a77536dcfff128527fcb56f12555eb5e76246ae273$r$, now() + (52 * interval '1 second'), now() + (52 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$07e478cbdc5ada8c107286a77536dcfff128527fcb56f12555eb5e76246ae273$r$);

-- Q54
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king.$r$, $r$[", which sparked", "sparked", ", sparking", "that sparked"]$r$::jsonb, $r$[", which sparked"]$r$::jsonb, $r$正確答案：(A), which sparked。$r$, $r${"paperNumber": 54, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$eef0fbff4e9a741816c632187cdcdb7e3a654dee1477d6c1589bf203ba6bf418$r$, now() + (53 * interval '1 second'), now() + (53 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$eef0fbff4e9a741816c632187cdcdb7e3a654dee1477d6c1589bf203ba6bf418$r$);

-- Q55
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war.$r$, $r$["burnt down", "broke out", "set off", "swept across"]$r$::jsonb, $r$["broke out"]$r$::jsonb, $r$正確答案：(B)broke out。$r$, $r${"paperNumber": 55, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$30f7d1ce00aff5f42035ebdf6ca95f9f4bad395d77b8cf9a2ca1400b475c6ba0$r$, now() + (54 * interval '1 second'), now() + (54 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$30f7d1ce00aff5f42035ebdf6ca95f9f4bad395d77b8cf9a2ca1400b475c6ba0$r$);

-- Q56
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.$r$, $r$["give praise for", "go on tours of", "take revenge on", "raise doubts about"]$r$::jsonb, $r$["take revenge on"]$r$::jsonb, $r$正確答案：(C)take revenge on。$r$, $r${"paperNumber": 56, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$ea306c4885659e7edbd87798173f294211d581afd97e20f6b92f2635bbb73e45$r$, now() + (55 * interval '1 second'), now() + (55 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$ea306c4885659e7edbd87798173f294211d581afd97e20f6b92f2635bbb73e45$r$);

-- Q57
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple.$r$, $r$["used", "use", "was using", "be used"]$r$::jsonb, $r$["be used"]$r$::jsonb, $r$正確答案：(D)be used。$r$, $r${"paperNumber": 57, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$264e8ad6c98441a3999b77646783e2a3183c729d799eefc426e0a93d75fbe27c$r$, now() + (56 * interval '1 second'), now() + (56 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$264e8ad6c98441a3999b77646783e2a3183c729d799eefc426e0a93d75fbe27c$r$);

-- Q58
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy.$r$, $r$["pretended", "supposed", "prompted", "assumed"]$r$::jsonb, $r$["pretended"]$r$::jsonb, $r$正確答案：(A)pretended。$r$, $r${"paperNumber": 58, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$609a4a2384e140322520761a7bbf373bec6e9d324a23d8c8b88110bb15382d3c$r$, now() + (57 * interval '1 second'), now() + (57 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$609a4a2384e140322520761a7bbf373bec6e9d324a23d8c8b88110bb15382d3c$r$);

-- Q59
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on.$r$, $r$["stood", "standing", "stand", "was standing"]$r$::jsonb, $r$["standing"]$r$::jsonb, $r$正確答案：(B)standing。$r$, $r${"paperNumber": 59, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$505a7eb8dd21a42d4f9311b9ea658f97344049b0dc51636daed1c411e2639a86$r$, now() + (58 * interval '1 second'), now() + (58 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$505a7eb8dd21a42d4f9311b9ea658f97344049b0dc51636daed1c411e2639a86$r$);

-- Q60
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 46-60 題】
In ancient Greek mythology, the gods and goddesses were powerful and immortal but sometimes behaved childishly. They __46__ behaved well __46__ intended to set a good role model. As in many Greek myths, mortals were often involved in the __47__ and fights between gods and goddesses. However, humans were __48__ chess pieces in the hands of the gods. The Trojan War is one of the most famous examples of Greek myths.

The seeds of Troy's destruction __49__ before the Trojan War started. In the beginning, the three goddesses, Hera, Athena, and Aphrodite, fought for a golden apple that marked, "For the Fairest." They wanted Zeus to be the judge. However, in order to avoid __50__ any of them and then getting involved into the quarrel, Zeus ordered that The Trojan Prince, Paris, __51__ the choice. Paris told the goddesses that he couldn't make a decision __52__ they could provide him with some benefits. Hence, Hera guaranteed him the power, Athena the wisdom and Aphrodite the heart of the most beautiful woman in the world, Helen. Since Paris had fell in love with Helen __53__ seeing her, he chose Aphrodite, who could make Helen fall in love with him. With Aphrodite's help, Paris successfully persuaded Helen to run off with him __54__ the war launched by Helen's husband, the Spartan king. The war __55__ since the king of Sparta was so furious that he decided to __56__ Troy by declaring war. He even called on other Greek states to fight Troy.

However, ten years passed and thousands died, but the Greek allies were still not able to conquer Troy. The Greek asked Athena for help. Still angry about Paris's decision, the goddess of wisdom suggested that a horse __57__ to end the war starting with an apple. Eventually, a Greek hero named Odysseus came up with a very clever idea thanks to Athena's advice. He had a huge wooden horse hollow inside built and ordered a group of armed soldiers to hide inside it. Next, the Greek army __58__ to admit failure and left the wooden horse __59__ in front of the gate of Troy. __60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night. The rest of the Greek army launched a successful surprise attack, putting an end to the Trojan war and achieving victory.

__60__ a gift of peace, the wooden horse was dragged into the city by the Trojans who started feasting later on. Later, the Greek soldiers hiding inside the horse opened the city gate in the dead of the night.$r$, $r$["Seen", "Thought of", "Considered", "Regarded"]$r$::jsonb, $r$["Considered"]$r$::jsonb, $r$正確答案：(C)Considered。$r$, $r${"paperNumber": 60, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "46-60"}$r$::jsonb, $r$d57c9b1194740cedbda62be5a8e4f8b399156e70ec0a06091e4f7181d813dd87$r$, now() + (59 * interval '1 second'), now() + (59 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d57c9b1194740cedbda62be5a8e4f8b399156e70ec0a06091e4f7181d813dd87$r$);

-- Q61
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 61-65 題】
Its ＿＿＿＿ streets are surrounded by sparkling waters, and it is a sight to behold.$r$, $r$[]$r$::jsonb, $r$["metropolitan"]$r$::jsonb, $r$正確答案：metropolitan。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["metropolitan"]}], "wordBank": ["(A) coastal", "(B) sightseeing", "(C) metropolitan", "(D) heritage", "(E) elegant"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$50e3208e18c5dfc2b03d6287284c7c302f0e59b2bd134b85527ff61c653b7f53$r$, now() + (60 * interval '1 second'), now() + (60 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$50e3208e18c5dfc2b03d6287284c7c302f0e59b2bd134b85527ff61c653b7f53$r$);

-- Q62
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 61-65 題】
There is no better way to experience Sydney Harbour than a(n) ＿＿＿＿ cruise.$r$, $r$[]$r$::jsonb, $r$["sightseeing"]$r$::jsonb, $r$正確答案：sightseeing。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["sightseeing"]}], "wordBank": ["(A) coastal", "(B) sightseeing", "(C) metropolitan", "(D) heritage", "(E) elegant"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$57e4309d28ad263ac8be076578f39db79a4b816317fa2253681d31fab1811eb2$r$, now() + (61 * interval '1 second'), now() + (61 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$57e4309d28ad263ac8be076578f39db79a4b816317fa2253681d31fab1811eb2$r$);

-- Q63
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 61-65 題】
Nearby is the well-known Sydney Opera House, a(n) ＿＿＿＿ and gorgeous building on the water known for its white sail-shaped roofs.$r$, $r$[]$r$::jsonb, $r$["elegant"]$r$::jsonb, $r$正確答案：elegant。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["elegant"]}], "wordBank": ["(A) coastal", "(B) sightseeing", "(C) metropolitan", "(D) heritage", "(E) elegant"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$5c9c4c3d4ce742781ae3fd99cab11a6f0b592229e34be92df9735b6ceed39188$r$, now() + (62 * interval '1 second'), now() + (62 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$5c9c4c3d4ce742781ae3fd99cab11a6f0b592229e34be92df9735b6ceed39188$r$);

-- Q64
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 61-65 題】
You may find over a hundred ＿＿＿＿ sites and building there.$r$, $r$[]$r$::jsonb, $r$["heritage"]$r$::jsonb, $r$正確答案：heritage。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["heritage"]}], "wordBank": ["(A) coastal", "(B) sightseeing", "(C) metropolitan", "(D) heritage", "(E) elegant"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$3f1a3113422a0efa8787fb3f3d8fceb8e9656a527836fb13868a7ae5ed6c5fbc$r$, now() + (63 * interval '1 second'), now() + (63 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$3f1a3113422a0efa8787fb3f3d8fceb8e9656a527836fb13868a7ae5ed6c5fbc$r$);

-- Q65
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 61-65 題】
If you like hiking, check out the Bondi-to-Coogee ＿＿＿＿ walk.$r$, $r$[]$r$::jsonb, $r$["coastal"]$r$::jsonb, $r$正確答案：coastal。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["coastal"]}], "wordBank": ["(A) coastal", "(B) sightseeing", "(C) metropolitan", "(D) heritage", "(E) elegant"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$f525a093383a34ba871780161dad290ca6f68865b9ef888fc8c47ff8e9245515$r$, now() + (64 * interval '1 second'), now() + (64 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f525a093383a34ba871780161dad290ca6f68865b9ef888fc8c47ff8e9245515$r$);

-- Q66
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
You may try any kinds of ＿＿＿＿ to memorize yet the effect sometimes is not as good as you expect.$r$, $r$[]$r$::jsonb, $r$["tactics"]$r$::jsonb, $r$正確答案：tactics。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["tactics"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$1b7a50f8e6c5687df87cf6e3ada87128c0603047b2845071689d2a845263f662$r$, now() + (65 * interval '1 second'), now() + (65 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1b7a50f8e6c5687df87cf6e3ada87128c0603047b2845071689d2a845263f662$r$);

-- Q67
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
As great as doing ＿＿＿＿ exercise, we should also exercise our brains directly, such as reading, playing games, and learning new things.$r$, $r$[]$r$::jsonb, $r$["physical"]$r$::jsonb, $r$正確答案：physical。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["physical"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$1b955eb82af35fe6367d4375083f9d39bb6e75c852a5f5209929e9a38da66cac$r$, now() + (66 * interval '1 second'), now() + (66 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1b955eb82af35fe6367d4375083f9d39bb6e75c852a5f5209929e9a38da66cac$r$);

-- Q68
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
Hence, we can ＿＿＿＿ growth in our minds.$r$, $r$[]$r$::jsonb, $r$["stimulate"]$r$::jsonb, $r$正確答案：stimulate。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["stimulate"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$16a0f5befdb5fd3112fb3febe847c3a69b53274c908a40ab2a045170095c344b$r$, now() + (67 * interval '1 second'), now() + (67 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$16a0f5befdb5fd3112fb3febe847c3a69b53274c908a40ab2a045170095c344b$r$);

-- Q69
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
In addition to exercising, memory can also be boosted by ＿＿＿＿ foods such as green vegetables and fresh fish, as well as nuts, berries, and other fruits.$r$, $r$[]$r$::jsonb, $r$["nutritious"]$r$::jsonb, $r$正確答案：nutritious。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["nutritious"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$1287335d05357fc3a935df41183e24f43a4038fb79a9b95465e4d3edf425e4fc$r$, now() + (68 * interval '1 second'), now() + (68 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$1287335d05357fc3a935df41183e24f43a4038fb79a9b95465e4d3edf425e4fc$r$);

-- Q70
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
Good diets help us avoid conditions such as high blood pressure and diabetes, which are ＿＿＿＿ with memory loss.$r$, $r$[]$r$::jsonb, $r$["linked"]$r$::jsonb, $r$正確答案：linked。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["linked"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$d55f2b0b54148687cb6f33a5ea9ab66be60a53c25cce6aa52bc7f06f687684b4$r$, now() + (69 * interval '1 second'), now() + (69 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$d55f2b0b54148687cb6f33a5ea9ab66be60a53c25cce6aa52bc7f06f687684b4$r$);

-- Q71
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
Sleeping is another basic behavior that ＿＿＿＿ our ability to remember new information.$r$, $r$[]$r$::jsonb, $r$["reinforces"]$r$::jsonb, $r$正確答案：reinforces。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["reinforces"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$05e9363c264bd9b9514c689770c5bd991d3ab30f8b4aea070af2d885801a0b84$r$, now() + (70 * interval '1 second'), now() + (70 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$05e9363c264bd9b9514c689770c5bd991d3ab30f8b4aea070af2d885801a0b84$r$);

-- Q72
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
Experts have reported that sleeping for over seven hours allows the brain to be ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["restored"]$r$::jsonb, $r$正確答案：restored。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["restored"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$a15bef7a7622cbc6f510372b2cd5086e5a6926d88553a49ec42642f528f7dd89$r$, now() + (71 * interval '1 second'), now() + (71 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a15bef7a7622cbc6f510372b2cd5086e5a6926d88553a49ec42642f528f7dd89$r$);

-- Q73
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
When trying to remember ＿＿＿＿, it's best not to try to do too many things at once but to focus on one thing at a time.$r$, $r$[]$r$::jsonb, $r$["details"]$r$::jsonb, $r$正確答案：details。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["details"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$191f7073adcbb7f402369bcce42c0b536e4c16b3fd780775896227fe4ce0ae0c$r$, now() + (72 * interval '1 second'), now() + (72 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$191f7073adcbb7f402369bcce42c0b536e4c16b3fd780775896227fe4ce0ae0c$r$);

-- Q74
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
A ＿＿＿＿ workplace can negatively affect your ability to focus.$r$, $r$[]$r$::jsonb, $r$["messy"]$r$::jsonb, $r$正確答案：messy。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["messy"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$acf640f7632a2ec79f457f8d399a2a2a552704f6442c39e88381384829000c78$r$, now() + (73 * interval '1 second'), now() + (73 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$acf640f7632a2ec79f457f8d399a2a2a552704f6442c39e88381384829000c78$r$);

-- Q75
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 66-75 題】
If your workspace is untidy you are more likely to lose concentration and get ＿＿＿＿.$r$, $r$[]$r$::jsonb, $r$["distracted"]$r$::jsonb, $r$正確答案：distracted。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["distracted"]}], "wordBank": ["(A) tactics", "(B) distracted", "(C) linked", "(D) stimulate", "(E) details", "(AB) reinforces", "(BC) nutritious", "(CD) messy", "(DE) restored", "(AE) physical"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$14fe66f2183f0380b789a063ce9afcfcc6fe9e02cfcb44a9f96f89daa2952289$r$, now() + (74 * interval '1 second'), now() + (74 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$14fe66f2183f0380b789a063ce9afcfcc6fe9e02cfcb44a9f96f89daa2952289$r$);

-- Q76
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 76-80 題】
The Formosan black bear, also known as moon bears for the ＿＿＿＿-shaped white fur on their chests, is another one.$r$, $r$[]$r$::jsonb, $r$["crescent"]$r$::jsonb, $r$正確答案：crescent。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["crescent"]}], "wordBank": ["(A) measure", "(B) endangered", "(C) destruction", "(D) mountainous", "(E) crescent"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$434360a65971d2b76f5cde9e63196deef278c00412af6f27391c8751a5e8ed56$r$, now() + (75 * interval '1 second'), now() + (75 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$434360a65971d2b76f5cde9e63196deef278c00412af6f27391c8751a5e8ed56$r$);

-- Q77
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 76-80 題】
Despite currently only living in ＿＿＿＿ forests, they once roamed all across the island.$r$, $r$[]$r$::jsonb, $r$["mountainous"]$r$::jsonb, $r$正確答案：mountainous。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["mountainous"]}], "wordBank": ["(A) measure", "(B) endangered", "(C) destruction", "(D) mountainous", "(E) crescent"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$9767fedbd5f9370d2fdf2889a3eba8ceac9418deeaf5d64ae0e8b575fedd972d$r$, now() + (76 * interval '1 second'), now() + (76 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9767fedbd5f9370d2fdf2889a3eba8ceac9418deeaf5d64ae0e8b575fedd972d$r$);

-- Q78
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 76-80 題】
Due to hunting and their habitat ＿＿＿＿, there are only about 200–600 remaining in Taiwan.$r$, $r$[]$r$::jsonb, $r$["destruction"]$r$::jsonb, $r$正確答案：destruction。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["destruction"]}], "wordBank": ["(A) measure", "(B) endangered", "(C) destruction", "(D) mountainous", "(E) crescent"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$7fc5350e4fee3a062fa1e03b907034ca2ef6a4b40ba00dec479f1ce84f3fe616$r$, now() + (77 * interval '1 second'), now() + (77 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$7fc5350e4fee3a062fa1e03b907034ca2ef6a4b40ba00dec479f1ce84f3fe616$r$);

-- Q79
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 76-80 題】
Moving from the mountains to the beaches, green turtles are viewed as ＿＿＿＿ animals.$r$, $r$[]$r$::jsonb, $r$["endangered"]$r$::jsonb, $r$正確答案：endangered。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["endangered"]}], "wordBank": ["(A) measure", "(B) endangered", "(C) destruction", "(D) mountainous", "(E) crescent"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$9b51aed2009dfbfebc6bdddf6db28c1d416bfdf9af433cb4d0f11e26c08e36bd$r$, now() + (78 * interval '1 second'), now() + (78 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$9b51aed2009dfbfebc6bdddf6db28c1d416bfdf9af433cb4d0f11e26c08e36bd$r$);

-- Q80
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$fill$r$, $r$【第 76-80 題】
Although the ＿＿＿＿ may be slow acting, it is hoped that slow and steady will win the race.$r$, $r$[]$r$::jsonb, $r$["measure"]$r$::jsonb, $r$正確答案：measure。$r$, $r${"blanks": [{"hint": "", "points": 1, "answers": ["measure"]}], "wordBank": ["(A) measure", "(B) endangered", "(C) destruction", "(D) mountainous", "(E) crescent"], "paperNumber": "111-1", "paper": "高二 上學期 第三次段考"}$r$::jsonb, $r$60570ede741572e87e0207a98ed8c908e3287bee4e3d397cadc8682a754545ab$r$, now() + (79 * interval '1 second'), now() + (79 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$60570ede741572e87e0207a98ed8c908e3287bee4e3d397cadc8682a754545ab$r$);

-- Q81
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
Amanda Seyfried's breakout role in Mean Girls charmed audiences in dozens of films. After Mean Girls, she acted in the HBO series Big Love, starred in the musical film Mamma Mia!, and then played Cosette in Les Misérables. More recently, Seyfried appeared in the Netflix film Mank, rewarded with her first Oscar nomination. __81__ The series is based on the true story of Elizabeth Holmes, a billion-dollar business owner who was sent to prison for lying about the technology she had created. Seyfried's intense portrayal of the character has earned her lots of positive feedback. __82__

When she's not acting, Seyfried lives a rather normal life. She lives on a farm in upstate New York with her husband — who is also an actor, and her two young children. There, Seyfried takes care of chickens, goats, and other animals. She'll also start her own company soon. Her hobbies are quite simple, and include crocheting and jumping rope. __83__

Seyfried has come a long way since her first significant role at the age of 15. Choosing diverse roles for herself, she has worked hard and managed to avoid becoming known as just a pretty face. __84__ The series is based on inspirational stories of people dealing with mental illness. With her recent achievements, her performance in the new series would be worth expecting.

More recently, Seyfried appeared in the Netflix film Mank, rewarded with her first Oscar nomination. __81__ The series is based on the true story of Elizabeth Holmes, a billion-dollar business owner who was sent to prison for lying about the technology she had created.$r$, $r$["However, it is her recent role in the hit series The Dropout that takes her career to another level like never before.", "Besides, she involved with the International Network for Aid Relief and Assistance, a charity that helps children affected by war.", "The actress claimed that transforming into someone so different from herself was the most fun she has ever had.", "Next up, her new project will be The Crowded Room, where she will star alongside Spider-Man actor Tom Holland."]$r$::jsonb, $r$["However, it is her recent role in the hit series The Dropout that takes her career to another level like never before."]$r$::jsonb, $r$正確答案：(A)However, it is her recent role in the hit series The Dropout that takes her career to another level like never before.。$r$, $r${"paperNumber": 81, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$a38497839bf030a2c17403996ef9bdd6292b121f060ef3441581bb3594e34816$r$, now() + (80 * interval '1 second'), now() + (80 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a38497839bf030a2c17403996ef9bdd6292b121f060ef3441581bb3594e34816$r$);

-- Q82
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
Amanda Seyfried's breakout role in Mean Girls charmed audiences in dozens of films. After Mean Girls, she acted in the HBO series Big Love, starred in the musical film Mamma Mia!, and then played Cosette in Les Misérables. More recently, Seyfried appeared in the Netflix film Mank, rewarded with her first Oscar nomination. __81__ The series is based on the true story of Elizabeth Holmes, a billion-dollar business owner who was sent to prison for lying about the technology she had created. Seyfried's intense portrayal of the character has earned her lots of positive feedback. __82__

When she's not acting, Seyfried lives a rather normal life. She lives on a farm in upstate New York with her husband — who is also an actor, and her two young children. There, Seyfried takes care of chickens, goats, and other animals. She'll also start her own company soon. Her hobbies are quite simple, and include crocheting and jumping rope. __83__

Seyfried has come a long way since her first significant role at the age of 15. Choosing diverse roles for herself, she has worked hard and managed to avoid becoming known as just a pretty face. __84__ The series is based on inspirational stories of people dealing with mental illness. With her recent achievements, her performance in the new series would be worth expecting.

Seyfried's intense portrayal of the character has earned her lots of positive feedback. __82__ When she's not acting, Seyfried lives a rather normal life.$r$, $r$["However, it is her recent role in the hit series The Dropout that takes her career to another level like never before.", "Besides, she involved with the International Network for Aid Relief and Assistance, a charity that helps children affected by war.", "The actress claimed that transforming into someone so different from herself was the most fun she has ever had.", "Next up, her new project will be The Crowded Room, where she will star alongside Spider-Man actor Tom Holland."]$r$::jsonb, $r$["The actress claimed that transforming into someone so different from herself was the most fun she has ever had."]$r$::jsonb, $r$正確答案：(C)The actress claimed that transforming into someone so different from herself was the most fun she has ever had.。$r$, $r${"paperNumber": 82, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$48cd6a7c2d71f14102e152cffb28117dc038558097774f69fb6fe2c210230d03$r$, now() + (81 * interval '1 second'), now() + (81 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$48cd6a7c2d71f14102e152cffb28117dc038558097774f69fb6fe2c210230d03$r$);

-- Q83
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
Amanda Seyfried's breakout role in Mean Girls charmed audiences in dozens of films. After Mean Girls, she acted in the HBO series Big Love, starred in the musical film Mamma Mia!, and then played Cosette in Les Misérables. More recently, Seyfried appeared in the Netflix film Mank, rewarded with her first Oscar nomination. __81__ The series is based on the true story of Elizabeth Holmes, a billion-dollar business owner who was sent to prison for lying about the technology she had created. Seyfried's intense portrayal of the character has earned her lots of positive feedback. __82__

When she's not acting, Seyfried lives a rather normal life. She lives on a farm in upstate New York with her husband — who is also an actor, and her two young children. There, Seyfried takes care of chickens, goats, and other animals. She'll also start her own company soon. Her hobbies are quite simple, and include crocheting and jumping rope. __83__

Seyfried has come a long way since her first significant role at the age of 15. Choosing diverse roles for herself, she has worked hard and managed to avoid becoming known as just a pretty face. __84__ The series is based on inspirational stories of people dealing with mental illness. With her recent achievements, her performance in the new series would be worth expecting.

Her hobbies are quite simple, and include crocheting and jumping rope. __83__ Seyfried has come a long way since her first significant role at the age of 15.$r$, $r$["However, it is her recent role in the hit series The Dropout that takes her career to another level like never before.", "Besides, she involved with the International Network for Aid Relief and Assistance, a charity that helps children affected by war.", "The actress claimed that transforming into someone so different from herself was the most fun she has ever had.", "Next up, her new project will be The Crowded Room, where she will star alongside Spider-Man actor Tom Holland."]$r$::jsonb, $r$["Besides, she involved with the International Network for Aid Relief and Assistance, a charity that helps children affected by war."]$r$::jsonb, $r$正確答案：(B)Besides, she involved with the International Network for Aid Relief and Assistance, a charity that helps children affected by war.。$r$, $r${"paperNumber": 83, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$29cc978e6ff04d7c65dcaa26422430675e7565f519570d2aec9514a4da35b2ec$r$, now() + (82 * interval '1 second'), now() + (82 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$29cc978e6ff04d7c65dcaa26422430675e7565f519570d2aec9514a4da35b2ec$r$);

-- Q84
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 81-84 題】
Amanda Seyfried's breakout role in Mean Girls charmed audiences in dozens of films. After Mean Girls, she acted in the HBO series Big Love, starred in the musical film Mamma Mia!, and then played Cosette in Les Misérables. More recently, Seyfried appeared in the Netflix film Mank, rewarded with her first Oscar nomination. __81__ The series is based on the true story of Elizabeth Holmes, a billion-dollar business owner who was sent to prison for lying about the technology she had created. Seyfried's intense portrayal of the character has earned her lots of positive feedback. __82__

When she's not acting, Seyfried lives a rather normal life. She lives on a farm in upstate New York with her husband — who is also an actor, and her two young children. There, Seyfried takes care of chickens, goats, and other animals. She'll also start her own company soon. Her hobbies are quite simple, and include crocheting and jumping rope. __83__

Seyfried has come a long way since her first significant role at the age of 15. Choosing diverse roles for herself, she has worked hard and managed to avoid becoming known as just a pretty face. __84__ The series is based on inspirational stories of people dealing with mental illness. With her recent achievements, her performance in the new series would be worth expecting.

Choosing diverse roles for herself, she has worked hard and managed to avoid becoming known as just a pretty face. __84__ The series is based on inspirational stories of people dealing with mental illness.$r$, $r$["However, it is her recent role in the hit series The Dropout that takes her career to another level like never before.", "Besides, she involved with the International Network for Aid Relief and Assistance, a charity that helps children affected by war.", "The actress claimed that transforming into someone so different from herself was the most fun she has ever had.", "Next up, her new project will be The Crowded Room, where she will star alongside Spider-Man actor Tom Holland."]$r$::jsonb, $r$["Next up, her new project will be The Crowded Room, where she will star alongside Spider-Man actor Tom Holland."]$r$::jsonb, $r$正確答案：(D)Next up, her new project will be The Crowded Room, where she will star alongside Spider-Man actor Tom Holland.。$r$, $r${"paperNumber": 84, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "81-84"}$r$::jsonb, $r$2633efe7aaeb53af9992eef04bc34254db01d0721dab2a66751d56bb794783e1$r$, now() + (83 * interval '1 second'), now() + (83 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$2633efe7aaeb53af9992eef04bc34254db01d0721dab2a66751d56bb794783e1$r$);

-- Q85
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

What is the passage mainly about?$r$, $r$["Myths about mermaids.", "Mermaids in literature and movies.", "The popularity of mermaids.", "Scientific evidence of mermaids."]$r$::jsonb, $r$["The popularity of mermaids."]$r$::jsonb, $r$正確答案：(C)The popularity of mermaids.。$r$, $r${"paperNumber": 85, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92"}$r$::jsonb, $r$fea82517e39200c67b06593b3dc626ccbe79f50d27988678de8369ef3eb75da6$r$, now() + (84 * interval '1 second'), now() + (84 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$fea82517e39200c67b06593b3dc626ccbe79f50d27988678de8369ef3eb75da6$r$);

-- Q86
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

Which of the following statements about mermaiding is NOT true?$r$, $r$["It is easy to become a mermaid.", "Men can also learn mermaiding.", "Mermaiding started before 2001.", "Mermaiding can be a person's job."]$r$::jsonb, $r$["It is easy to become a mermaid."]$r$::jsonb, $r$正確答案：(A)It is easy to become a mermaid.。$r$, $r${"paperNumber": 86, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92"}$r$::jsonb, $r$b99069e5c9052af5e5a4409cf91ee7f4932074b0f99ed41ca78c71f2fc5be1a3$r$, now() + (85 * interval '1 second'), now() + (85 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$b99069e5c9052af5e5a4409cf91ee7f4932074b0f99ed41ca78c71f2fc5be1a3$r$);

-- Q87
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

Which of the environmental problems is NOT mentioned in the passage?$r$, $r$["Taking too many fish from the oceans.", "The increasing waste poured into the oceans.", "The increasing acid content in ocean water.", "The death of ocean species due to global warming."]$r$::jsonb, $r$["The death of ocean species due to global warming."]$r$::jsonb, $r$正確答案：(D)The death of ocean species due to global warming.。$r$, $r${"paperNumber": 87, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92"}$r$::jsonb, $r$f5aae6b1caf3abe94c52b3b6e7bcd060af7b159c10b9dd1e5cfeb11cb95cf69f$r$, now() + (86 * interval '1 second'), now() + (86 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f5aae6b1caf3abe94c52b3b6e7bcd060af7b159c10b9dd1e5cfeb11cb95cf69f$r$);

-- Q88
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

The following pictures represent mermaids in human cultures in different periods. In what order do mermaids appear in human cultures around the world?
(Pictures: 1. Disney's movie, The Little Mermaid; 2. Sirens in the Odyssey; 3. Mermaiding in Sirenas Mediterranean Academy; 4. The little mermaid statue in Denmark)$r$, $r$["2 → 1 → 3 → 4", "2 → 4 → 1 → 3", "1 → 4 → 2 → 3", "1 → 2 → 3 → 4"]$r$::jsonb, $r$["2 → 4 → 1 → 3"]$r$::jsonb, $r$正確答案：(B)2 → 4 → 1 → 3。$r$, $r${"paperNumber": 88, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92", "images": [{"src": "/english-1111-g2-q88-fig.png", "alt": "第 88 題圖：四張人魚文化圖片 — 1. Disney's movie, The Little Mermaid；2. Sirens in the Odyssey；3. Mermaiding in Sirenas Mediterranean Academy；4. The little mermaid statue in Denmark"}]}$r$::jsonb, $r$f7971a7fa02d5d200a6b1b92d63980b86c2a594de866b563a504deaf7de15772$r$, now() + (87 * interval '1 second'), now() + (87 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$f7971a7fa02d5d200a6b1b92d63980b86c2a594de866b563a504deaf7de15772$r$);

-- Q89
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

From Question 89 to 92 mark "A" if the statement IS the advantage of mermaiding, or mark "B" if NOT: Making participants having a good mood.$r$, $r$["A", "B"]$r$::jsonb, $r$["A"]$r$::jsonb, $r$正確答案：(A)A。$r$, $r${"paperNumber": 89, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92"}$r$::jsonb, $r$a431ea33264b741cb98b301ffc5d29fb84dea84232072658e525f6fe1301c4a1$r$, now() + (88 * interval '1 second'), now() + (88 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$a431ea33264b741cb98b301ffc5d29fb84dea84232072658e525f6fe1301c4a1$r$);

-- Q90
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

From Question 89 to 92 mark "A" if the statement IS the advantage of mermaiding, or mark "B" if NOT: Making new friends with classmates.$r$, $r$["A", "B"]$r$::jsonb, $r$["B"]$r$::jsonb, $r$正確答案：(B)B。$r$, $r${"paperNumber": 90, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92"}$r$::jsonb, $r$c640572e52ee267729d7ae580b6f4905845b6ad75a8071620a491063315b4f81$r$, now() + (89 * interval '1 second'), now() + (89 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$c640572e52ee267729d7ae580b6f4905845b6ad75a8071620a491063315b4f81$r$);

-- Q91
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

From Question 89 to 92 mark "A" if the statement IS the advantage of mermaiding, or mark "B" if NOT: Raising awareness of marine preservation.$r$, $r$["A", "B"]$r$::jsonb, $r$["A"]$r$::jsonb, $r$正確答案：(A)A。$r$, $r${"paperNumber": 91, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92"}$r$::jsonb, $r$52a6edf320495728d43670465634372035706ec344ae2a741aeeaeaaa0afec84$r$, now() + (90 * interval '1 second'), now() + (90 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$52a6edf320495728d43670465634372035706ec344ae2a741aeeaeaaa0afec84$r$);

-- Q92
INSERT INTO questions (bank_id, origin, target_bank, bank_category, source_label, subject, topic, chapter, unit, source_type, estimated_seconds, points, status, level, difficulty, type, stem, options, answer, explanation, metadata, fingerprint, created_at, updated_at)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, $r$admin$r$, $r$exam$r$, $r$exam$r$, $r$明倫高中 111-1 期末考 英文$r$, $r$英文$r$, $r$英文段考$r$, $r$$r$, $r$$r$, $r$uploaded_exam_paper$r$, 60, 1, $r$published$r$, $r$senior$r$, $r$hard$r$, $r$single$r$, $r$【第 85-92 題】
Long before the release of Disney's The Little Mermaid in 1989, mermaids were written about in ancient Assyrian and Greek mythology, the Odyssey, referred to as sirens which could sing beautifully to capture sailors. Christopher Columbus swore he saw them on his voyages to the new world in the 15th century. In the same century, there is reference in Chinese literature to a mermaid who wept tears that become pearls. Almost a century after Hans Christian Anderson's fairy tale The Little Mermaid in 1836, a statue of a little mermaid has been established and has become a national treasure in Denmark. The idea that a human with a fish's tail could survive under the sea has universally captivated people's imagination.

Science has no record of these aquatic creatures, but that has not stopped mermaid fans around the world from establishing mermaid swimming schools. In the Philippines, with its thousands of islands and warm waters, more than half a dozen such schools have sprouted up. Courses in mermaid swimming, snorkeling, scuba diving, and fitness, among others, are offered. Only when students are comfortable, fit, and able to swim well does advanced training begin. These schools train anyone regardless of gender or age. Even private lessons can be arranged, though small classes are usually the norm. Classes are not held in classrooms, however. Swimming pools and beach are where one finds the wannabe mermaids. The graduating moment of the training is the donning of a mermaid tail.

In Tarragona, Spain, the Sirenas Mediterranean Academy is also open for business in 2013. The owners boast of the benefits mermaiding can bring. As a non-contact activity, it is much safer than playing ball games. Many muscles in the body are exercised, as well as the heart and lungs, too. It even improves one's mood, they say.

Most people attend mermaid swimming schools to get into shape, fulfill a dream, or just have fun. It is surprising to many people that being a mermaid can also be a full-time occupation. Even more importantly, mermaids are raising people's consciousness about the importance of oceans not only to the survival of plants and animals within them but to the sustainability of humans.

Mermaids occasionally appeared in films and traveling shows during the 20th century. Mermaid performances were, and still are, quite popular. Many theme parks employ mermaids to attract attention from a curious public. Mermaids often perform ballet underwater as part of the show. Though the shows make mermaiding look easy and natural, it is anything but simple. Rigorous training and dedication are required. Mermaids can also be hired as the main attraction at private parties.

Mermaiding has become more than a business, however. The most famous mermaid is undoubtedly Mermaid Melissa, her real name. She has dedicated herself to making mermaiding popular and to drawing attention to the need to keep our oceans clean and healthy. She has appeared at many events and shows around the world with her own company, Mermaid Melissa LLC. Her underwater entertainment includes other mermaids, mermen, and even pirates. She says her company is trying to promote the concept of ocean education through underwater entertainment. With ocean acidification, overfishing, and marine pollution on the rise, it is necessary for people, even those not living near the oceans, to become aware of how important the health of the oceans is to every living being on the planet. What better way to do so than by paying attention to beautiful mermaids?

From Question 89 to 92 mark "A" if the statement IS the advantage of mermaiding, or mark "B" if NOT: Reducing the chance of injury during exercising.$r$, $r$["A", "B"]$r$::jsonb, $r$["A"]$r$::jsonb, $r$正確答案：(A)A。$r$, $r${"paperNumber": 92, "paper": "明倫高中 111 學年度第 1 學期期末考 二年級英文科試題", "source": "minglun-111-1", "group": "85-92"}$r$::jsonb, $r$87456fc88517ac42940d904c360d384b264ef6d1df932b34e9d0796f512cd347$r$, now() + (91 * interval '1 second'), now() + (91 * interval '1 second')
WHERE NOT EXISTS (SELECT 1 FROM questions WHERE fingerprint = $r$87456fc88517ac42940d904c360d384b264ef6d1df932b34e9d0796f512cd347$r$);

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$100f7d2a326bccd2e8b29648958db45c099ed33c885e15bb5d2b942d9939753b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ad8411623acc5da61a9bcf29cc917d6e7b786790c87e4f32ddf52aacc783a986$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ac292901da707dcd4053944f708837c17d801b517ad57d252da154b1063b7440$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$47fdebba69b6d364ddc93e86f8643ffa6bfff975070f5c013d6479abd8dd6f2e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1266a181469c9a4d539423f8ab2cad8b2637f35a816e8a7f503f702204b04767$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f5aef95f9b3a882cb5327ca007de25fe8de9b695e6d2406de51e6ebba603d0a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$33d47f0bb1177417ec6225247c3c57fb1e8fbc1cd316ad6e84db5e6e5694cf44$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f22d9f2e6727508ecf342a17eb4301a0b813b091ed678f6832584806a200b245$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e961d71cce02d5bc0227447a148231bab058d544a15d767580141aa34be222f8$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ab624ca4676d45d879b27d7426057ec8a6351f328b14c01859d826a0ec531dce$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b69cf81f2b89c60a910385f1bd65e8814ed44920420507a4fc38fd6687e2c899$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f6deb39519b65b3ff6f13a70ff359c440e84b4ad910ed4a3267c89b2970b3389$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$926a05442291c92f828a22a6ec96982652649f49fc5c1a47e0591f3906e0c388$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e1c3bc381e58f9fc073a27efa95e39c9486224ebe6acb22b256efa9d53d6a064$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$28e4f578b6809be1e1230ee1a98ccec4d077ec55d221265b4329c2deeef5334e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e4d652dbe703a0dfa9388ac83bf6f747cd5587032291c953d727caa7e8ed1115$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$86b9be3bce153f2c2b2dc81a0997ac6013b25c95ad5507a61ea308abead71921$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a2ec1dc8980c3f03d11e0528f52215053526e3dfb290298765d58f09c822e22b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a6c4ba5898e278d48ce027ebf2f34fe337a1359236950c9d618be51016cd0307$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a558e2109a56571dc28669eb6d06effead78b078ce7f8fffa36937aa84d43c62$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$0b020581954a6b5cbbc7128c913b590f024a39490c5086640ba15fac8b3c688e$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$40ef5ce437b99ef1af5f22ce23317665a352efb012281dbb161021f86a68ca66$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c9d4dc114f622cce3acd5f3b7a10da7d93db20d5e3e006eec3a837243f984403$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$de0998423f39d81589cb2ff602813ebf8d6a7e2a619c1a4d6f6e88c7febac297$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e848a509ea3205933efce4b2ca10baae3a492d1e46d954d61ea48b6c76a7c383$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$17ff44360780dcf252ef6eec5bac5693c8c4803c2e051f7bb4dcccf4a4e33e53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$291b60bb8f0e6b4f427d728c6e2a74ed708fc91aa2b066c49366004829d1d721$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2678d32fdf638255ca6d142adc48d7a434f6072594f940ab47a7135d86d380d7$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$be09dc2b2495fcc1b323d1414be70da8471bbc6fd952bd62bc47c02c1f09e750$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$473a21fd32611fae0b4be0cc8b180141f6cd3fdd5b765a627be1df646cda7f2d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9da59b9a69a76595809ad98ee89be498ef07a9205c6ad0945e135b7d8c80e447$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2f0299bc87bc1e8288e2e8539bcfffd47cbe05b82036b117d3a01d26d8f812c5$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b4aabd32b06e0ccf361bb1364072cdddbef1dab9f4f24f1fdda6a7d663da2932$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cae5239d222ae00c823f4c8e2cd58c5fd0fd19567360418f681124b2c1a10ebf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$06700948ac97961548edbaff579aeffcc43b55f98cc89c6844c95b16b57f7062$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1eb6e57736e0f47d7248d43b33f4f7ae4b4c2d08835d3f3363a3c54231966a33$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5402d02e3f0eae4343978473dea2719f36dc140f8b84ecb7fb23555600127d82$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$22ead5a51365291a19fcb2dcab526fb3d06aa060c1181ea0cf1bba6b4fd1abd0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cb4bbd90bbf7ae5f923fb138c0e609c1db8d51954fdd75b78bcc6311c75f9d00$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6dff77489b214c482cdff52c8c9189dde5af94eb9cb74d2e47936f3ac0634d5c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$67b4c086a5e9237a70cf8f13fbddb2b5a80005b815a5af9d60d00f50153c9437$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$e056e127b4c15f96322a08813347ac9729e5705e3dc5489a73f64aa62a780f42$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d6814d2c5d14ae762bbbed459abc511361b470b4dfce61c2aa535245835f7b2b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$6952512b226a209330753f898becd844e4f654a7a9bc33e2965e5b2dcf117644$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b44656d8a3292ed3ac1dde70593667b5d46301222b802a6e9287c24554aa3214$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d832dd5c38f9ffc557a0823a08767c8110ff2295ebe925fb93c30093d258deaf$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$aca32637910b6e9d0eeb27639df30a2edde7844f9b4808686c973ad336cce468$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2ba307a7fc0790fbab328ace431ea78a1d4103dc565d144b0c09707e4ca95027$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$cf712869e2fd32bb37e44872ab12f3e0bd3d280cc8d94acfccfe1896710aa013$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$171e8fb91d3ff74ce6a7e659570d36662c3d32c659c35e859d8ef41d73306f12$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d407bae347f4e269fa1a466edbc89580d6586b6bb2f1302cec8110e64222c5cd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$42b2a28f694772678dd8bbbe7d7bf4905006da0bf2dd37e0bb851eb7222a2ab6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$07e478cbdc5ada8c107286a77536dcfff128527fcb56f12555eb5e76246ae273$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$eef0fbff4e9a741816c632187cdcdb7e3a654dee1477d6c1589bf203ba6bf418$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$30f7d1ce00aff5f42035ebdf6ca95f9f4bad395d77b8cf9a2ca1400b475c6ba0$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$ea306c4885659e7edbd87798173f294211d581afd97e20f6b92f2635bbb73e45$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$264e8ad6c98441a3999b77646783e2a3183c729d799eefc426e0a93d75fbe27c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$609a4a2384e140322520761a7bbf373bec6e9d324a23d8c8b88110bb15382d3c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$505a7eb8dd21a42d4f9311b9ea658f97344049b0dc51636daed1c411e2639a86$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d57c9b1194740cedbda62be5a8e4f8b399156e70ec0a06091e4f7181d813dd87$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$50e3208e18c5dfc2b03d6287284c7c302f0e59b2bd134b85527ff61c653b7f53$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$57e4309d28ad263ac8be076578f39db79a4b816317fa2253681d31fab1811eb2$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$5c9c4c3d4ce742781ae3fd99cab11a6f0b592229e34be92df9735b6ceed39188$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$3f1a3113422a0efa8787fb3f3d8fceb8e9656a527836fb13868a7ae5ed6c5fbc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f525a093383a34ba871780161dad290ca6f68865b9ef888fc8c47ff8e9245515$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1b7a50f8e6c5687df87cf6e3ada87128c0603047b2845071689d2a845263f662$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1b955eb82af35fe6367d4375083f9d39bb6e75c852a5f5209929e9a38da66cac$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$16a0f5befdb5fd3112fb3febe847c3a69b53274c908a40ab2a045170095c344b$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$1287335d05357fc3a935df41183e24f43a4038fb79a9b95465e4d3edf425e4fc$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$d55f2b0b54148687cb6f33a5ea9ab66be60a53c25cce6aa52bc7f06f687684b4$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$05e9363c264bd9b9514c689770c5bd991d3ab30f8b4aea070af2d885801a0b84$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a15bef7a7622cbc6f510372b2cd5086e5a6926d88553a49ec42642f528f7dd89$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$191f7073adcbb7f402369bcce42c0b536e4c16b3fd780775896227fe4ce0ae0c$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$acf640f7632a2ec79f457f8d399a2a2a552704f6442c39e88381384829000c78$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$14fe66f2183f0380b789a063ce9afcfcc6fe9e02cfcb44a9f96f89daa2952289$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$434360a65971d2b76f5cde9e63196deef278c00412af6f27391c8751a5e8ed56$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9767fedbd5f9370d2fdf2889a3eba8ceac9418deeaf5d64ae0e8b575fedd972d$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$7fc5350e4fee3a062fa1e03b907034ca2ef6a4b40ba00dec479f1ce84f3fe616$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$9b51aed2009dfbfebc6bdddf6db28c1d416bfdf9af433cb4d0f11e26c08e36bd$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$60570ede741572e87e0207a98ed8c908e3287bee4e3d397cadc8682a754545ab$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a38497839bf030a2c17403996ef9bdd6292b121f060ef3441581bb3594e34816$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$48cd6a7c2d71f14102e152cffb28117dc038558097774f69fb6fe2c210230d03$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$29cc978e6ff04d7c65dcaa26422430675e7565f519570d2aec9514a4da35b2ec$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$2633efe7aaeb53af9992eef04bc34254db01d0721dab2a66751d56bb794783e1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$fea82517e39200c67b06593b3dc626ccbe79f50d27988678de8369ef3eb75da6$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$b99069e5c9052af5e5a4409cf91ee7f4932074b0f99ed41ca78c71f2fc5be1a3$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f5aae6b1caf3abe94c52b3b6e7bcd060af7b159c10b9dd1e5cfeb11cb95cf69f$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$f7971a7fa02d5d200a6b1b92d63980b86c2a594de866b563a504deaf7de15772$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$a431ea33264b741cb98b301ffc5d29fb84dea84232072658e525f6fe1301c4a1$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$c640572e52ee267729d7ae580b6f4905845b6ad75a8071620a491063315b4f81$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$52a6edf320495728d43670465634372035706ec344ae2a741aeeaeaaa0afec84$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_bank_memberships (bank_id, question_id, relation, source_metadata)
SELECT $r$fdc9e6f6-1f34-42db-84c5-e37e612d11a7$r$::uuid, q.id, $r$included$r$, $r${"scope": "exam:9dba49a5-6aae-47c4-a32e-07a618446b5c", "source": "minglun-111-1"}$r$::jsonb
FROM questions q WHERE q.fingerprint = $r$87456fc88517ac42940d904c360d384b264ef6d1df932b34e9d0796f512cd347$r$
ON CONFLICT DO NOTHING;

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 1, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$100f7d2a326bccd2e8b29648958db45c099ed33c885e15bb5d2b942d9939753b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 2, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ad8411623acc5da61a9bcf29cc917d6e7b786790c87e4f32ddf52aacc783a986$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 3, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ac292901da707dcd4053944f708837c17d801b517ad57d252da154b1063b7440$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 4, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$47fdebba69b6d364ddc93e86f8643ffa6bfff975070f5c013d6479abd8dd6f2e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 5, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1266a181469c9a4d539423f8ab2cad8b2637f35a816e8a7f503f702204b04767$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 6, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f5aef95f9b3a882cb5327ca007de25fe8de9b695e6d2406de51e6ebba603d0a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 7, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$33d47f0bb1177417ec6225247c3c57fb1e8fbc1cd316ad6e84db5e6e5694cf44$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 8, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f22d9f2e6727508ecf342a17eb4301a0b813b091ed678f6832584806a200b245$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 9, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e961d71cce02d5bc0227447a148231bab058d544a15d767580141aa34be222f8$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 10, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ab624ca4676d45d879b27d7426057ec8a6351f328b14c01859d826a0ec531dce$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 11, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b69cf81f2b89c60a910385f1bd65e8814ed44920420507a4fc38fd6687e2c899$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 12, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f6deb39519b65b3ff6f13a70ff359c440e84b4ad910ed4a3267c89b2970b3389$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 13, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$926a05442291c92f828a22a6ec96982652649f49fc5c1a47e0591f3906e0c388$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 14, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e1c3bc381e58f9fc073a27efa95e39c9486224ebe6acb22b256efa9d53d6a064$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 15, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$28e4f578b6809be1e1230ee1a98ccec4d077ec55d221265b4329c2deeef5334e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 16, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e4d652dbe703a0dfa9388ac83bf6f747cd5587032291c953d727caa7e8ed1115$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 17, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$86b9be3bce153f2c2b2dc81a0997ac6013b25c95ad5507a61ea308abead71921$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 18, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a2ec1dc8980c3f03d11e0528f52215053526e3dfb290298765d58f09c822e22b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 19, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a6c4ba5898e278d48ce027ebf2f34fe337a1359236950c9d618be51016cd0307$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 20, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a558e2109a56571dc28669eb6d06effead78b078ce7f8fffa36937aa84d43c62$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 21, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$0b020581954a6b5cbbc7128c913b590f024a39490c5086640ba15fac8b3c688e$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 22, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$40ef5ce437b99ef1af5f22ce23317665a352efb012281dbb161021f86a68ca66$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 23, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c9d4dc114f622cce3acd5f3b7a10da7d93db20d5e3e006eec3a837243f984403$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 24, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$de0998423f39d81589cb2ff602813ebf8d6a7e2a619c1a4d6f6e88c7febac297$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 25, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e848a509ea3205933efce4b2ca10baae3a492d1e46d954d61ea48b6c76a7c383$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 26, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$17ff44360780dcf252ef6eec5bac5693c8c4803c2e051f7bb4dcccf4a4e33e53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 27, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$291b60bb8f0e6b4f427d728c6e2a74ed708fc91aa2b066c49366004829d1d721$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 28, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2678d32fdf638255ca6d142adc48d7a434f6072594f940ab47a7135d86d380d7$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 29, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$be09dc2b2495fcc1b323d1414be70da8471bbc6fd952bd62bc47c02c1f09e750$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 30, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$473a21fd32611fae0b4be0cc8b180141f6cd3fdd5b765a627be1df646cda7f2d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 31, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9da59b9a69a76595809ad98ee89be498ef07a9205c6ad0945e135b7d8c80e447$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 32, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2f0299bc87bc1e8288e2e8539bcfffd47cbe05b82036b117d3a01d26d8f812c5$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 33, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b4aabd32b06e0ccf361bb1364072cdddbef1dab9f4f24f1fdda6a7d663da2932$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 34, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cae5239d222ae00c823f4c8e2cd58c5fd0fd19567360418f681124b2c1a10ebf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 35, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$06700948ac97961548edbaff579aeffcc43b55f98cc89c6844c95b16b57f7062$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 36, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1eb6e57736e0f47d7248d43b33f4f7ae4b4c2d08835d3f3363a3c54231966a33$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 37, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5402d02e3f0eae4343978473dea2719f36dc140f8b84ecb7fb23555600127d82$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 38, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$22ead5a51365291a19fcb2dcab526fb3d06aa060c1181ea0cf1bba6b4fd1abd0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 39, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cb4bbd90bbf7ae5f923fb138c0e609c1db8d51954fdd75b78bcc6311c75f9d00$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 40, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6dff77489b214c482cdff52c8c9189dde5af94eb9cb74d2e47936f3ac0634d5c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 41, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$67b4c086a5e9237a70cf8f13fbddb2b5a80005b815a5af9d60d00f50153c9437$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 42, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$e056e127b4c15f96322a08813347ac9729e5705e3dc5489a73f64aa62a780f42$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 43, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d6814d2c5d14ae762bbbed459abc511361b470b4dfce61c2aa535245835f7b2b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 44, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$6952512b226a209330753f898becd844e4f654a7a9bc33e2965e5b2dcf117644$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 45, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b44656d8a3292ed3ac1dde70593667b5d46301222b802a6e9287c24554aa3214$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 46, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d832dd5c38f9ffc557a0823a08767c8110ff2295ebe925fb93c30093d258deaf$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 47, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$aca32637910b6e9d0eeb27639df30a2edde7844f9b4808686c973ad336cce468$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 48, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2ba307a7fc0790fbab328ace431ea78a1d4103dc565d144b0c09707e4ca95027$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 49, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$cf712869e2fd32bb37e44872ab12f3e0bd3d280cc8d94acfccfe1896710aa013$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 50, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$171e8fb91d3ff74ce6a7e659570d36662c3d32c659c35e859d8ef41d73306f12$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 51, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d407bae347f4e269fa1a466edbc89580d6586b6bb2f1302cec8110e64222c5cd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 52, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$42b2a28f694772678dd8bbbe7d7bf4905006da0bf2dd37e0bb851eb7222a2ab6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 53, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$07e478cbdc5ada8c107286a77536dcfff128527fcb56f12555eb5e76246ae273$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 54, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$eef0fbff4e9a741816c632187cdcdb7e3a654dee1477d6c1589bf203ba6bf418$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 55, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$30f7d1ce00aff5f42035ebdf6ca95f9f4bad395d77b8cf9a2ca1400b475c6ba0$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 56, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$ea306c4885659e7edbd87798173f294211d581afd97e20f6b92f2635bbb73e45$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 57, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$264e8ad6c98441a3999b77646783e2a3183c729d799eefc426e0a93d75fbe27c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 58, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$609a4a2384e140322520761a7bbf373bec6e9d324a23d8c8b88110bb15382d3c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 59, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$505a7eb8dd21a42d4f9311b9ea658f97344049b0dc51636daed1c411e2639a86$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 60, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d57c9b1194740cedbda62be5a8e4f8b399156e70ec0a06091e4f7181d813dd87$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 61, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$50e3208e18c5dfc2b03d6287284c7c302f0e59b2bd134b85527ff61c653b7f53$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 62, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$57e4309d28ad263ac8be076578f39db79a4b816317fa2253681d31fab1811eb2$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 63, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$5c9c4c3d4ce742781ae3fd99cab11a6f0b592229e34be92df9735b6ceed39188$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 64, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$3f1a3113422a0efa8787fb3f3d8fceb8e9656a527836fb13868a7ae5ed6c5fbc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 65, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f525a093383a34ba871780161dad290ca6f68865b9ef888fc8c47ff8e9245515$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 66, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1b7a50f8e6c5687df87cf6e3ada87128c0603047b2845071689d2a845263f662$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 67, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1b955eb82af35fe6367d4375083f9d39bb6e75c852a5f5209929e9a38da66cac$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 68, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$16a0f5befdb5fd3112fb3febe847c3a69b53274c908a40ab2a045170095c344b$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 69, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$1287335d05357fc3a935df41183e24f43a4038fb79a9b95465e4d3edf425e4fc$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 70, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$d55f2b0b54148687cb6f33a5ea9ab66be60a53c25cce6aa52bc7f06f687684b4$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 71, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$05e9363c264bd9b9514c689770c5bd991d3ab30f8b4aea070af2d885801a0b84$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 72, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a15bef7a7622cbc6f510372b2cd5086e5a6926d88553a49ec42642f528f7dd89$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 73, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$191f7073adcbb7f402369bcce42c0b536e4c16b3fd780775896227fe4ce0ae0c$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 74, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$acf640f7632a2ec79f457f8d399a2a2a552704f6442c39e88381384829000c78$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 75, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$14fe66f2183f0380b789a063ce9afcfcc6fe9e02cfcb44a9f96f89daa2952289$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 76, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$434360a65971d2b76f5cde9e63196deef278c00412af6f27391c8751a5e8ed56$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 77, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9767fedbd5f9370d2fdf2889a3eba8ceac9418deeaf5d64ae0e8b575fedd972d$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 78, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$7fc5350e4fee3a062fa1e03b907034ca2ef6a4b40ba00dec479f1ce84f3fe616$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 79, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$9b51aed2009dfbfebc6bdddf6db28c1d416bfdf9af433cb4d0f11e26c08e36bd$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 80, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$60570ede741572e87e0207a98ed8c908e3287bee4e3d397cadc8682a754545ab$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 81, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a38497839bf030a2c17403996ef9bdd6292b121f060ef3441581bb3594e34816$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 82, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$48cd6a7c2d71f14102e152cffb28117dc038558097774f69fb6fe2c210230d03$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 83, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$29cc978e6ff04d7c65dcaa26422430675e7565f519570d2aec9514a4da35b2ec$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 84, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$2633efe7aaeb53af9992eef04bc34254db01d0721dab2a66751d56bb794783e1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 85, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$fea82517e39200c67b06593b3dc626ccbe79f50d27988678de8369ef3eb75da6$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 86, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$b99069e5c9052af5e5a4409cf91ee7f4932074b0f99ed41ca78c71f2fc5be1a3$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 87, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f5aae6b1caf3abe94c52b3b6e7bcd060af7b159c10b9dd1e5cfeb11cb95cf69f$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 88, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$f7971a7fa02d5d200a6b1b92d63980b86c2a594de866b563a504deaf7de15772$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 89, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$a431ea33264b741cb98b301ffc5d29fb84dea84232072658e525f6fe1301c4a1$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 90, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$c640572e52ee267729d7ae580b6f4905845b6ad75a8071620a491063315b4f81$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 91, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$52a6edf320495728d43670465634372035706ec344ae2a741aeeaeaaa0afec84$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);

INSERT INTO question_sources (question_id, source_type, source_id, source_label, metadata, created_by)
SELECT q.id, $r$uploaded_exam_paper$r$, NULL, $r$明倫高中 111-1 期末考 英文$r$, $r${"paperNumber": 92, "source": "minglun-111-1"}$r$::jsonb, NULL
FROM questions q WHERE q.fingerprint = $r$87456fc88517ac42940d904c360d384b264ef6d1df932b34e9d0796f512cd347$r$
AND NOT EXISTS (SELECT 1 FROM question_sources qs WHERE qs.question_id = q.id AND qs.source_type = $r$uploaded_exam_paper$r$);
