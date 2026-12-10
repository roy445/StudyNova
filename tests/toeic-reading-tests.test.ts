import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const sql = read("drizzle/0161_toeic_reading_tests.sql");

// 0161 inserts use $r$...$r$ dollar-quoting (same as 0157/0159):
//   SELECT $r$toeic$r$, $r$reading-test$r$, $r$<title>$r$, $r$<passage>$r$, $r$hard$r$, <n>
//   SELECT p.id, <qIndex>, $r$<question>$r$, $r$[<options json>]$r$::jsonb,
//          $r$<answer>$r$, $r$<explanation>$r$
//   FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = <n>
type ParsedQuestion = { qIndex: number; question: string; options: string[]; answer: string; explanation: string; order: number };

function parseQuestions(text: string): ParsedQuestion[] {
  const re =
    /INSERT INTO reading_questions \(passage_id, q_index, question, options, answer, explanation\)\s+SELECT p\.id, (\d+), \$r\$([\s\S]*?)\$r\$, \$r\$(\[[\s\S]*?\])\$r\$::jsonb, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$\s+FROM reading_passages p WHERE p\.zone = \$r\$toeic\$r\$ AND p\.sort_order = (\d+)/g;
  return [...text.matchAll(re)].map((m) => ({
    qIndex: Number(m[1]),
    question: m[2],
    options: JSON.parse(m[3]) as string[],
    answer: m[4],
    explanation: m[5],
    order: Number(m[6]),
  }));
}

type ParsedPassage = { title: string; passage: string; order: number };

function parsePassages(text: string): ParsedPassage[] {
  const re =
    /INSERT INTO reading_passages \(zone, category, title, passage, difficulty, sort_order\)\s+SELECT \$r\$toeic\$r\$, \$r\$reading-test\$r\$, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$, \$r\$hard\$r\$, (\d+)/g;
  return [...text.matchAll(re)].map((m) => ({ title: m[1], passage: m[2], order: Number(m[3]) }));
}

const questions = parseQuestions(sql);
const passages = parsePassages(sql);

// sort_order 23-40: 6 tests x (Part 5, Part 6, Part 7). Part 5 orders are
// 23/26/29/32/35/38, Part 6 +1, Part 7 +2.
const PART5 = [23, 26, 29, 32, 35, 38];
const PART6 = PART5.map((n) => n + 1);
const PART7 = PART5.map((n) => n + 2);

describe("0161 reading tests: passages", () => {
  it("has 18 passages, sort_order 23-40, one per test-Part", () => {
    expect(passages).toHaveLength(18);
    expect(passages.map((p) => p.order).sort((a, b) => a - b)).toEqual(
      Array.from({ length: 18 }, (_, i) => 23 + i),
    );
  });

  it("titles name the test and part", () => {
    for (const p of passages) {
      expect(p.title).toMatch(/^多益閱讀測驗 [1-6] — Part [567] /);
    }
  });

  it("Part 6/7 passage texts are substantial (the source texts, not stubs)", () => {
    for (const p of passages) {
      if (PART6.includes(p.order) || PART7.includes(p.order)) {
        expect(p.passage.length).toBeGreaterThan(200);
      }
    }
  });

  it("Part 7 passage texts carry per-set headers", () => {
    for (const p of passages) {
      if (PART7.includes(p.order)) {
        expect(p.passage).toMatch(/【第 \d+–\d+ 題】/);
      }
    }
  });

  it("Part 6 passage texts carry per-text headers and blanks", () => {
    for (const p of passages) {
      if (PART6.includes(p.order)) {
        expect(p.passage).toMatch(/【第 \d+–\d+ 題】/);
        expect(p.passage).toContain("______");
      }
    }
  });
});

describe("0161 reading tests: questions", () => {
  it("has 100 questions per test (600 total, minus any header-recorded exclusions)", () => {
    const total = questions.length;
    expect(total).toBeGreaterThan(500);
    const excludedMatch = sql.match(/-- EXCLUDED QUESTIONS: none\./);
    if (excludedMatch) expect(total).toBe(600);
    // Old-format tests: Part 5 = 40, Part 6 = 12, Part 7 = 48.
    // New-format tests: Part 5 = 30, Part 6 = 16, Part 7 = 54.
    for (const order of PART5) {
      const n = questions.filter((q) => q.order === order).length;
      expect([30, 40]).toContain(n);
    }
    for (const order of PART6) {
      const n = questions.filter((q) => q.order === order).length;
      expect([12, 16]).toContain(n);
    }
    for (const order of PART7) {
      const n = questions.filter((q) => q.order === order).length;
      expect([48, 54]).toContain(n);
    }
  });

  it("every question has 4 options, answer inside options, non-empty explanation", () => {
    for (const q of questions) {
      expect(q.options).toHaveLength(4);
      expect(new Set(q.options).size).toBe(4);
      expect(q.options).toContain(q.answer);
      expect(q.question.trim().length).toBeGreaterThan(0);
      expect(q.explanation.trim().length).toBeGreaterThan(0);
    }
  });

  it("q_index is 0-based and continuous within each passage", () => {
    for (const order of [...PART5, ...PART6, ...PART7]) {
      const idx = questions
        .filter((q) => q.order === order)
        .map((q) => q.qIndex)
        .sort((a, b) => a - b);
      expect(idx).toEqual(Array.from({ length: idx.length }, (_, i) => i));
    }
  });

  it("question stems carry no printed number prefix; options carry no (A) prefix", () => {
    for (const q of questions) {
      expect(q.question).not.toMatch(/^\s*1\d\d\./);
      for (const o of q.options) expect(o).not.toMatch(/^\([A-D]\)/);
    }
  });

  it("Part 5/6 stems contain the blank", () => {
    for (const q of questions) {
      if (PART5.includes(q.order) || PART6.includes(q.order)) {
        expect(q.question).toContain("______");
      }
    }
  });

  it("no question text is a fragment of a neighbouring question (column interleave)", () => {
    for (const q of questions) {
      // A stem must not contain a second question number mid-text.
      expect(q.question).not.toMatch(/1\d\d\.\s+[A-Z]/);
      // Options must be short phrases, not run-on stems.
      for (const o of q.options) expect(o.length).toBeLessThan(200);
    }
  });
});

describe("0161 reading tests: header honesty", () => {
  it("records the total, the key coverage and the low-confidence list", () => {
    expect(sql).toMatch(/-- TOTAL: \d+ questions across \d+ tests\./);
    expect(sql).toMatch(/-- LOW-CONFIDENCE ANSWERS/);
    expect(sql).toMatch(/-- EXCLUDED QUESTIONS/);
  });

  it("states raw scores only and no TOEIC conversion", () => {
    expect(sql).toMatch(/nothing converts to a TOEIC score/);
    expect(sql).not.toMatch(/金色證書|860|730|470/);
  });

  it("is idempotent (WHERE NOT EXISTS guards on every insert)", () => {
    const passageInserts = (sql.match(/INSERT INTO reading_passages/g) ?? []).length;
    const passageGuards = (sql.match(/WHERE NOT EXISTS \(SELECT 1 FROM reading_passages/g) ?? []).length;
    expect(passageGuards).toBe(passageInserts);
    const qInserts = (sql.match(/INSERT INTO reading_questions/g) ?? []).length;
    const qGuards = (sql.match(/AND NOT EXISTS \(SELECT 1 FROM reading_questions/g) ?? []).length;
    expect(qGuards).toBe(qInserts);
    expect(qInserts).toBe(questions.length);
  });
});

describe("0161 reading tests: reading-test category wiring", () => {
  it("reading routes accept category=reading-test", () => {
    const routes = read("src/server/routes/zone-reading-routes.ts");
    expect(routes).toContain('"reading-test"');
    expect(routes).toContain("category 必須是 academic、general、workplace、business、grammar、reading-test 或 civics");
  });

  it("ReadingSection lists 閱讀測驗 for TOEIC", () => {
    const section = read("src/components/ReadingSection.tsx");
    expect(section).toContain('"reading-test": "閱讀測驗"');
    expect(section).toContain('toeic: ["workplace", "business", "grammar", "reading-test", "civics"]');
  });

  it("migration runner registers 0161 after 0160", () => {
    const runner = read("scripts/apply-release-migrations.mjs");
    expect(runner.indexOf("0161_toeic_reading_tests.sql")).toBeGreaterThan(
      runner.indexOf("0160_toeic_chris_vocab.sql"),
    );
  });

  it("exam time scales with question count (20-min base kept for short passages)", () => {
    const section = read("src/components/ReadingSection.tsx");
    expect(section).toContain("EXAM_BASE_SECONDS = 20 * 60");
    expect(section).toContain("EXAM_SECONDS_PER_QUESTION = 45");
    expect(section).toContain("examSecondsFor(passage.questions.length)");
  });
});
