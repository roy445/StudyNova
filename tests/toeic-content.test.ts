import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

// Structural validation of the TOEIC seed data: parse the generated SQL files
// (no database needed) and check every set, question, and vocabulary row.
const repoRoot = process.cwd();
const listeningSql = readFileSync(resolve(repoRoot, "drizzle/0149_toeic_listening_sets.sql"), "utf8");
const vocabSql = readFileSync(resolve(repoRoot, "drizzle/0151_toeic_vocab.sql"), "utf8");

// A SQL string literal: '...' with '' as an escaped quote.
const LIT = "'((?:[^']|'')*)'";
const unescapeSql = (s: string) => s.replace(/''/g, "'");

type ListeningSet = { part: string; title: string; script: string; difficulty: string; sortOrder: number };
type ListeningQuestion = { part: string; qIndex: number; question: string; options: string[]; answer: string; explanation: string };

function parseSets(sql: string): ListeningSet[] {
  const re = new RegExp(
    `VALUES \\('[^']*', 'toeic', '(\\d)', ${LIT}, ${LIT}, '', '(\\w+)', (\\d+)\\)`,
    "g",
  );
  const sets: ListeningSet[] = [];
  for (const m of sql.matchAll(re)) {
    sets.push({
      part: m[1],
      title: unescapeSql(m[2]),
      script: unescapeSql(m[3]),
      difficulty: m[4],
      sortOrder: Number(m[5]),
    });
  }
  return sets;
}

function parseQuestions(sql: string): ListeningQuestion[] {
  const re = new RegExp(
    `SELECT '[^']*', id, (\\d+), ${LIT}, ${LIT}::jsonb, ${LIT}, ${LIT} FROM listening_sets WHERE zone = 'toeic' AND part = '(\\d)' AND sort_order = \\d+`,
    "g",
  );
  const questions: ListeningQuestion[] = [];
  for (const m of sql.matchAll(re)) {
    questions.push({
      qIndex: Number(m[1]),
      question: unescapeSql(m[2]),
      options: JSON.parse(unescapeSql(m[3])) as string[],
      answer: unescapeSql(m[4]),
      explanation: unescapeSql(m[5]),
      part: m[6],
    });
  }
  return questions;
}

// Vocabulary item rows start with two spaces and "('<set-id>', '<unit-id>', '<word>', '<meaning>', ..."
function parseVocabItems(sql: string): { word: string; meaning: string; sourceFile: string; metadata: string }[] {
  const rowRe = new RegExp(`^  \\('[^']*', '[^']*', ${LIT}, ${LIT}, '', '', '', '', '', '', '(tsl|ngsl)', ${LIT}::jsonb, \\d+\\)`, "gm");
  const items = [];
  for (const m of sql.matchAll(rowRe)) {
    items.push({
      word: unescapeSql(m[1]),
      meaning: unescapeSql(m[2]),
      sourceFile: m[3],
      metadata: unescapeSql(m[4]),
    });
  }
  return items;
}

const sets = parseSets(listeningSql);
const questions = parseQuestions(listeningSql);
const vocabItems = parseVocabItems(vocabSql);

describe("TOEIC listening sets (drizzle/0149)", () => {
  it("has 24 sets, 6 per Part", () => {
    expect(sets).toHaveLength(24);
    for (const part of ["1", "2", "3", "4"]) {
      expect(sets.filter((s) => s.part === part)).toHaveLength(6);
    }
  });

  it("every set has a non-empty title and script, a valid difficulty, and sort_order 1-6 per Part", () => {
    expect(sets.every((s) => s.title.trim().length > 0)).toBe(true);
    expect(sets.every((s) => s.script.trim().length > 0)).toBe(true);
    expect(sets.every((s) => ["easy", "medium", "hard"].includes(s.difficulty))).toBe(true);
    for (const part of ["1", "2", "3", "4"]) {
      const orders = sets.filter((s) => s.part === part).map((s) => s.sortOrder).sort();
      expect(orders).toEqual([1, 2, 3, 4, 5, 6]);
    }
  });

  it("Part 1 scripts are original English photo descriptions and Part 2 scripts list the spoken questions", () => {
    // Part 1 was rewritten 2026-12-07 (Wei's decision): the scripts are now
    // ORIGINAL English photo-description audio text, not Chinese descriptions,
    // so Kokoro/Cloud TTS can read them. No CJK characters may remain.
    const cjk = /[\u4e00-\u9fff]/;
    for (const s of sets.filter((s) => s.part === "1")) {
      expect(cjk.test(s.script)).toBe(false);
      // 12 sentences (2 per question x 6 questions), substantial description.
      expect(s.script.split(". ").length).toBeGreaterThanOrEqual(10);
      expect(s.script.split(/\s+/).length).toBeGreaterThan(100);
    }
    expect(sets.filter((s) => s.part === "2").every((s) => s.script.includes("請聽問題"))).toBe(true);
  });

  it("has at least 120 questions in total", () => {
    expect(questions.length).toBeGreaterThanOrEqual(120);
    expect(questions.length).toBe(174);
  });

  it("every question has 3 options (Part 2) or 4 options (Parts 1, 3, 4), with no duplicate options", () => {
    expect(questions.length).toBeGreaterThan(0);
    for (const q of questions) {
      expect(q.options.length).toBe(q.part === "2" ? 3 : 4);
      expect(new Set(q.options).size).toBe(q.options.length);
      expect(q.options.every((o) => o.trim().length > 0)).toBe(true);
    }
  });

  it("every question has exactly one correct answer that matches one of its options", () => {
    for (const q of questions) {
      expect(q.options.filter((o) => o === q.answer)).toHaveLength(1);
      expect(q.question.trim().length).toBeGreaterThan(0);
    }
  });

  it("every question has a non-empty explanation", () => {
    expect(questions.every((q) => q.explanation.trim().length > 0)).toBe(true);
  });

  it("contains no placeholder text", () => {
    expect(listeningSql).not.toContain("待補");
    expect(vocabSql).not.toContain("待補");
  });
});

describe("TOEIC vocabulary import (drizzle/0151)", () => {
  it("creates the 'TOEIC 核心單字' set with the required source credit", () => {
    expect(vocabSql).toContain("'TOEIC 核心單字'");
    expect(vocabSql).toContain("單字資料來源：TOEIC Service List (CC，須註明作者) 與 New General Service List (CC，須註明出處）");
    expect(vocabSql).toContain("'多益'");
  });

  it("imports at least 4062 words with non-empty meanings", () => {
    expect(vocabItems.length).toBeGreaterThanOrEqual(4062);
    expect(vocabItems.every((item) => item.word.trim().length > 0 && item.meaning.trim().length > 0)).toBe(true);
    expect(new Set(vocabItems.map((item) => item.word.toLowerCase())).size).toBe(vocabItems.length);
  });

  it("covers both sources and flags the missing Chinese glosses in metadata", () => {
    const tsl = vocabItems.filter((item) => item.sourceFile === "tsl");
    const ngsl = vocabItems.filter((item) => item.sourceFile === "ngsl");
    expect(tsl.length).toBeGreaterThanOrEqual(1200);
    expect(ngsl.length).toBeGreaterThanOrEqual(2800);
    expect(vocabItems.every((item) => item.metadata.includes("noZhGloss\":true"))).toBe(true);
    expect(vocabItems.some((item) => item.metadata.includes('"source":"TSL (CC)"'))).toBe(true);
    expect(vocabItems.some((item) => item.metadata.includes('"source":"NGSL (CC)"'))).toBe(true);
  });
});
