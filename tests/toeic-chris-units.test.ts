import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import {
  chrisToeicChapter,
  chrisToeicLessons,
  chrisToeicVocabChapters,
  chrisVocabStudyGuide,
  toeicExamStructure,
  toeicUnitZeroGuide,
} from "@/content/toeic-chris-lessons";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// 0159 inserts use $r$...$r$ dollar-quoting (same as 0157):
//   SELECT p.id, <qIndex>, $r$<question>$r$, $r$[<options json>]$r$::jsonb,
//          $r$<answer>$r$, $r$<explanation>$r$
//   FROM reading_passages p WHERE p.zone = $r$<zone>$r$ AND p.sort_order = <n>
type ParsedQuestion = { order: number; qIndex: number; question: string; options: string[]; answer: string; explanation: string };

function parseGrammarQuestions(sql: string): ParsedQuestion[] {
  const re =
    /INSERT INTO reading_questions \(passage_id, q_index, question, options, answer, explanation\)\s+SELECT p\.id, (\d+), \$r\$([\s\S]*?)\$r\$, \$r\$(\[[\s\S]*?\])\$r\$::jsonb, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$\s+FROM reading_passages p WHERE p\.zone = \$r\$toeic\$r\$ AND p\.sort_order = (\d+)/g;
  return [...sql.matchAll(re)].map((m) => ({
    qIndex: Number(m[1]),
    question: m[2],
    options: JSON.parse(m[3]) as string[],
    answer: m[4],
    explanation: m[5],
    order: Number(m[6]),
  }));
}

function parseGrammarPassages(sql: string): Array<{ title: string; order: number; difficulty: string }> {
  const re =
    /INSERT INTO reading_passages \(zone, category, title, passage, difficulty, sort_order\)\s+SELECT \$r\$toeic\$r\$, \$r\$grammar\$r\$, \$r\$([\s\S]*?)\$r\$, \$r\$[\s\S]*?\$r\$, \$r\$(\w+)\$r\$, (\d+)/g;
  return [...sql.matchAll(re)].map((m) => ({ title: m[1], difficulty: m[2], order: Number(m[3]) }));
}

// Word rows in 0160:
//   ('<setId>', '<unitId>', $r$<word>$r$, $r$<meaning>$r$, '<pos>', '', '', '', '', '', 'chris-vocab', $r$<meta>$r$::jsonb, <n>)
type VocabRow = { word: string; meaning: string; pos: string };
function parseVocabWords(sql: string): VocabRow[] {
  const re =
    /\('[0-9a-f-]{36}', '[0-9a-f-]{36}', \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$, '([^']*)', '', '', '', '', '', 'chris-vocab'/g;
  return [...sql.matchAll(re)].map((m) => ({ word: m[1], meaning: m[2], pos: m[3] }));
}

// Lesson plan §2 order (Units 1-10), sort_order 13-22.
const PLAN_TITLES = [
  "時態與語態",
  "假設語態",
  "介係詞",
  "連接副詞",
  "代名詞",
  "分詞與動名詞",
  "詞性",
  "易混淆詞",
  "多益精選單字",
  "文法綜合模擬考",
];
const PLAN_COUNTS = [18, 10, 20, 10, 20, 20, 20, 10, 20, 49];

describe("TOEIC Chris grammar units (drizzle/0159)", () => {
  const sql = read("drizzle/0159_toeic_chris_grammar.sql");

  it("has 10 TOEIC grammar passages in lesson-plan order (Units 1-10, sort_order 13-22)", () => {
    const passages = parseGrammarPassages(sql);
    expect(passages).toHaveLength(10);
    expect(passages.map((p) => p.order).sort((a, b) => a - b)).toEqual([13, 14, 15, 16, 17, 18, 19, 20, 21, 22]);
    expect(passages.sort((a, b) => a.order - b.order).map((p) => p.title)).toEqual(PLAN_TITLES);
  });

  it("has 197 questions (18 + 10 + 20 + 10 + 20 + 20 + 20 + 10 + 20 + 49), each with 4 options, an answer in the options, and an explanation", () => {
    const questions = parseGrammarQuestions(sql);
    expect(questions).toHaveLength(197);
    const perPassage = new Map<number, number>();
    for (const q of questions) {
      perPassage.set(q.order, (perPassage.get(q.order) ?? 0) + 1);
      expect(q.options).toHaveLength(4);
      expect(q.options).toContain(q.answer);
      expect(q.question.trim().length).toBeGreaterThan(0);
      expect(q.explanation.trim().length).toBeGreaterThan(0);
      // no placeholder / TODO content
      expect(q.question).not.toMatch(/TODO|待補|範例/);
      expect(q.explanation).not.toMatch(/TODO|待補/);
    }
    expect([...perPassage.entries()].sort((a, b) => a[0] - b[0]).map(([, n]) => n)).toEqual(PLAN_COUNTS);
    // q_index is 0-based and contiguous per passage (matches the listening qIndex fix)
    for (const [order, count] of perPassage) {
      const indexes = questions.filter((q) => q.order === order).map((q) => q.qIndex).sort((a, b) => a - b);
      expect(indexes).toEqual(Array.from({ length: count }, (_, i) => i));
    }
  });

  it("excludes the broken mock Q23 (duplicate options) and the 3 duplicated tense-voice items: 201 raw -> 197 importable", () => {
    const questions = parseGrammarQuestions(sql);
    // Unit 10 mock = sort_order 22 has 49 questions, not 50
    expect(questions.filter((q) => q.order === 22)).toHaveLength(49);
    // Unit 1 tense-voice = sort_order 13 has 18 unique questions, not 21
    expect(questions.filter((q) => q.order === 13)).toHaveLength(18);
    // Unit 11 (ReadingTest) is not imported at all: no ReadingTest content in any
    // SQL statement (the header comment only documents the exclusion)
    const nonComments = sql.split("\n").filter((l) => !l.startsWith("--")).join("\n");
    expect(nonComments).not.toMatch(/ReadingTest|reading_test/i);
  });
});

describe("TOEIC Chris vocab set (drizzle/0160)", () => {
  const sql = read("drizzle/0160_toeic_chris_vocab.sql");

  it("creates one published set and 9 chapter units", () => {
    expect(sql).toContain("'多益衝刺單字'");
    expect(sql).toMatch(/'多益', true, true, 1\)/); // enabled=true, published=true
    expect([...sql.matchAll(/INSERT INTO exam_vocabulary_units/g)]).toHaveLength(9);
    for (const title of ["職業人員", "文具物品", "錢財費用", "公司會議", "地點所在", "重要片語", "必會名詞", "必會形容詞", "必會動詞"]) {
      expect(sql).toContain(title);
    }
  });

  it("has 451 unique words (479 entries incl. 28 cross-list repeats); every word has a Chinese gloss except jobless (no gloss in the source book)", () => {
    const words = parseVocabWords(sql);
    expect(words).toHaveLength(451);
    expect(new Set(words.map((w) => w.word.toLowerCase())).size).toBe(451);
    const noGloss = words.filter((w) => w.meaning.trim().length === 0);
    expect(noGloss.map((w) => w.word)).toEqual(["jobless"]);
  });
});

describe("TOEIC Chris teaching module (src/content/toeic-chris-lessons.ts)", () => {
  it("has 10 lessons in lesson-plan order whose question counts sum to 197 and match the SQL", () => {
    const sql = read("drizzle/0159_toeic_chris_grammar.sql");
    const questions = parseGrammarQuestions(sql);
    expect(chrisToeicLessons).toHaveLength(10);
    expect(chrisToeicLessons.map((l) => l.title)).toEqual(PLAN_TITLES);
    expect(chrisToeicLessons.map((l) => l.number)).toEqual(["01", "02", "03", "04", "05", "06", "07", "08", "09", "10"]);
    expect(chrisToeicLessons.map((l) => l.sortOrder)).toEqual([13, 14, 15, 16, 17, 18, 19, 20, 21, 22]);
    expect(chrisToeicLessons.reduce((n, l) => n + l.questionCount, 0)).toBe(197);
    for (const lesson of chrisToeicLessons) {
      expect(questions.filter((q) => q.order === lesson.sortOrder)).toHaveLength(lesson.questionCount);
      expect(lesson.summary.trim().length).toBeGreaterThan(0);
      expect(lesson.details.length).toBeGreaterThanOrEqual(2);
      expect(lesson.keyVocab.length).toBeGreaterThan(0);
      expect(lesson.commonErrors.length).toBeGreaterThan(0);
      expect(lesson.examTips.length).toBeGreaterThan(0);
    }
    expect(chrisToeicChapter.questionCount).toBe(197);
    expect(chrisToeicChapter.vocabWordCount).toBe(451);
  });

  it("teaching keyVocab words actually appear in their unit's questions", () => {
    const sql = read("drizzle/0159_toeic_chris_grammar.sql");
    const questions = parseGrammarQuestions(sql);
    for (const lesson of chrisToeicLessons) {
      const unitText = questions
        .filter((q) => q.order === lesson.sortOrder)
        .map((q) => `${q.question} ${q.options.join(" ")}`)
        .join(" ")
        .toLowerCase();
      for (const v of lesson.keyVocab) {
        expect(unitText, `lesson ${lesson.slug}: keyVocab "${v.word}" not found in its questions`).toContain(v.word.toLowerCase());
      }
    }
  });

  it("Unit 2 (假設語態) uses the approved lesson-plan §3 teaching material", () => {
    const unit2 = chrisToeicLessons.find((l) => l.number === "02");
    expect(unit2).toBeDefined();
    expect(unit2!.details.map((d) => d.title)).toContain("三種假設句，一張表記住");
    expect(unit2!.details.map((d) => d.title)).toContain("Unless = if not");
    expect(unit2!.details.map((d) => d.title)).toContain("混合條件句");
    expect(unit2!.commonErrors.join(" ")).toContain("if 子句不放 will");
    // plan §3.2 explanations are stored in the SQL too
    const sql = read("drizzle/0159_toeic_chris_grammar.sql");
    const q1 = parseGrammarQuestions(sql).find((q) => q.order === 14 && q.qIndex === 0);
    expect(q1!.answer).toBe("will go");
    expect(q1!.explanation).toContain("答案 A（will go）");
  });

  it("Unit 0 guide covers the exam format and the 0-10 suggested order", () => {
    expect(toeicUnitZeroGuide.title).toBe("認識多益考試");
    expect(toeicUnitZeroGuide.suggestedOrder).toHaveLength(11);
    expect(toeicUnitZeroGuide.suggestedOrder[0]).toContain("0 認識多益考試");
    expect(toeicUnitZeroGuide.suggestedOrder[10]).toContain("10 文法綜合模擬考");
    expect(toeicUnitZeroGuide.note).toContain("原始答對題數");
  });

  it("vocab study guide is Chris's 黃金四步驟 from the book preface", () => {
    expect(chrisVocabStudyGuide.title).toBe("黃金四步驟");
    expect(chrisVocabStudyGuide.steps.map((s) => s.step)).toEqual(["記聲音", "找例句", "刻意用", "看閱讀"]);
    expect(chrisVocabStudyGuide.intro).toContain("記住聲音是最重要的");
  });

  it("vocab chapters cover 9 chapters and 451 words", () => {
    expect(chrisToeicVocabChapters).toHaveLength(9);
    expect(chrisToeicVocabChapters.reduce((n, c) => n + c.wordCount, 0)).toBe(451);
  });

  it("exam structure reference totals 100 listening + 100 reading and states scores are raw counts only", () => {
    const listening = toeicExamStructure.listening.parts.reduce((n, p) => n + p.count, 0);
    const reading = toeicExamStructure.reading.parts.reduce((n, p) => n + p.count, 0);
    expect(listening).toBe(100);
    expect(reading).toBe(100);
    expect(toeicExamStructure.note).toContain("原始答對題數");
  });
});

describe("grammar category wiring", () => {
  it("reading routes accept category=grammar", () => {
    const routes = read("src/server/routes/zone-reading-routes.ts");
    expect(routes).toContain('z.enum(["academic", "general", "workplace", "business", "grammar", "reading-test", "civics"])');
  });

  it("ReadingSection lists 文法單元 for TOEIC", () => {
    const section = read("src/components/ReadingSection.tsx");
    expect(section).toContain('grammar: "文法單元"');
    expect(section).toContain('toeic: ["workplace", "business", "grammar", "reading-test", "civics"]');
  });

  it("migration runner registers 0159 and 0160 after 0158", () => {
    const runner = read("scripts/apply-release-migrations.mjs");
    expect(runner.indexOf("0159_toeic_chris_grammar.sql")).toBeGreaterThan(runner.indexOf("0158_voa_quiz.sql"));
    expect(runner.indexOf("0160_toeic_chris_vocab.sql")).toBeGreaterThan(runner.indexOf("0159_toeic_chris_grammar.sql"));
  });
});
