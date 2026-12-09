import { describe, expect, it } from "vitest";
import {
  scoreListeningAnswers,
  toClientQuestionIndex,
  toDbQuestionIndex,
  type ListeningQuestionInput,
} from "../src/server/listening";
import { getQuestionSpeechText } from "../src/lib/listening-sync";

/**
 * Regression tests for the off-by-one question numbering bug reported live
 * 2026-12-08: audio played question 1's content while the screen showed
 * "第 2 題" and there was no "第 1 題" at all.
 *
 * Root cause: listening_questions.q_index is 1-BASED in the DB (0148/0149
 * seed q_index 1..N), but the client is 0-based everywhere (segments,
 * currentQ, positional answers arrays). The server used to leak the raw DB
 * value to the client, so every displayed number was +1, the playing
 * highlight matched the wrong card, and submit scoring read the next
 * question's answer. The fix normalizes at the server boundary
 * (toClientQuestionIndex / toDbQuestionIndex in src/server/listening.ts);
 * these tests pin that contract using DB-style 1-based rows.
 */

// DB-style rows for the TOEIC Part 1 office whiteboard set (0149):
// q_index 1..6 in the database.
const TOEIC_P1_DB_ROWS = [
  { qIndex: 1, answer: "Two people are discussing a chart on a whiteboard." },
  { qIndex: 2, answer: "A woman is pointing at a graph on the whiteboard." },
  { qIndex: 3, answer: "A man is holding a whiteboard marker." },
  { qIndex: 4, answer: "Two laptops are open on the table." },
  { qIndex: 5, answer: "A plant is standing next to the window." },
  { qIndex: 6, answer: "Some documents are lying on the table." },
];

/** What getListeningSet does with DB rows: normalize to 0-based. */
function toPublicQuestions(rows: typeof TOEIC_P1_DB_ROWS) {
  return rows.map((q) => ({ qIndex: toClientQuestionIndex(q.qIndex), question: `Q${q.qIndex}`, options: [] as string[] }));
}

describe("listening qIndex boundary (DB 1-based -> client 0-based)", () => {
  it("helpers round-trip", () => {
    expect(toClientQuestionIndex(1)).toBe(0);
    expect(toClientQuestionIndex(6)).toBe(5);
    expect(toDbQuestionIndex(0)).toBe(1);
    expect(toDbQuestionIndex(5)).toBe(6);
    for (let db = 1; db <= 9; db += 1) {
      expect(toDbQuestionIndex(toClientQuestionIndex(db))).toBe(db);
    }
  });

  it("TOEIC Part 1 first set maps to 6 questions numbered 1-6", () => {
    const questions = toPublicQuestions(TOEIC_P1_DB_ROWS);
    expect(questions.map((q) => q.qIndex)).toEqual([0, 1, 2, 3, 4, 5]);
    // What the zone pages render: 第 {q.qIndex + 1} 題
    expect(questions.map((q) => q.qIndex + 1)).toEqual([1, 2, 3, 4, 5, 6]);
  });

  it("playing highlight matches the question being read", () => {
    const questions = toPublicQuestions(TOEIC_P1_DB_ROWS);
    // The player reports currentQ as the 0-based segment index; the zone
    // page highlights the card with q.qIndex === currentQ.
    for (let currentQ = 0; currentQ < questions.length; currentQ += 1) {
      const highlighted = questions.filter((q) => q.qIndex === currentQ);
      expect(highlighted).toHaveLength(1);
      // The highlighted card is displayed as 第 currentQ+1 題 — the same
      // number as the segment being played.
      expect(highlighted[0].qIndex + 1).toBe(currentQ + 1);
    }
  });

  it("submit scoring reads each question's own answer (positional array)", () => {
    const inputs: ListeningQuestionInput[] = TOEIC_P1_DB_ROWS.map((q) => ({
      qIndex: toClientQuestionIndex(q.qIndex),
      answer: q.answer,
      explanation: "",
    }));
    // Positional answers array, as the client submits it: answers[i] is
    // question i's answer. Q1 correct, Q2 wrong, rest blank.
    const answers = [
      "Two people are discussing a chart on a whiteboard.",
      "A woman is writing a letter at her desk.",
      "",
      "",
      "",
      "",
    ];
    const result = scoreListeningAnswers(inputs, answers);
    expect(result.score).toBe(1);
    expect(result.total).toBe(6);
    expect(result.results[0]).toMatchObject({ qIndex: 0, correct: true });
    expect(result.results[1]).toMatchObject({ qIndex: 1, correct: false });
    // Regression guard for the old bug: with raw DB indexes the scorer
    // would have read answers[1] for question 1 and marked it wrong.
    expect(result.results.map((r) => r.qIndex)).toEqual([0, 1, 2, 3, 4, 5]);
  });

  it("mistake book lines up user answers with the right question", () => {
    // A stored attempt's answers[] is positional. The /listening/wrong
    // handler must index it with the normalized (0-based) qIndex.
    const storedAnswers = [
      "Two people are discussing a chart on a whiteboard.",
      "A woman is writing a letter at her desk.",
      "A man is holding a whiteboard marker.",
      "",
      "",
      "",
    ];
    const wrongItems = TOEIC_P1_DB_ROWS.filter((q) => {
      const given = String(storedAnswers[toClientQuestionIndex(q.qIndex)] ?? "").trim();
      return given.length > 0 && given !== q.answer;
    }).map((q) => ({
      qIndex: toClientQuestionIndex(q.qIndex),
      userAnswer: storedAnswers[toClientQuestionIndex(q.qIndex)],
    }));
    // Only Q2 was answered wrong; it is item qIndex 1, displayed 第 2 題.
    expect(wrongItems).toEqual([
      { qIndex: 1, userAnswer: "A woman is writing a letter at her desk." },
    ]);
    expect(wrongItems[0].qIndex + 1).toBe(2);
  });

  it("question read-aloud speaks the normalized display number", () => {
    const first = { qIndex: toClientQuestionIndex(1), question: "Which statement best describes the photo?", options: [] as string[] };
    expect(getQuestionSpeechText(first)).toBe("Question 1. Which statement best describes the photo?");
    const third = { qIndex: toClientQuestionIndex(3), question: "What is the man holding?", options: ["A marker.", "A cup."] };
    expect(getQuestionSpeechText(third)).toContain("Question 3.");
  });

  it("checkSingleAnswer targets the DB row one above the client index", () => {
    // The DB query in checkSingleAnswer uses toDbQuestionIndex, so a
    // client check for the first question (0-based 0) hits DB q_index 1.
    expect(toDbQuestionIndex(0)).toBe(1);
    expect(toDbQuestionIndex(5)).toBe(6);
  });
});
