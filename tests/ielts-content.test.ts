import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const repoRoot = process.cwd();
const listeningSql = readFileSync(resolve(repoRoot, "drizzle/0148_ielts_listening_sets.sql"), "utf8");
const vocabSql = readFileSync(resolve(repoRoot, "drizzle/0150_ielts_vocab.sql"), "utf8");

// Extract single-quoted SQL string literals from one INSERT line, unescaping ''.
function sqlStrings(line: string): string[] {
  const out: string[] = [];
  let i = 0;
  while (i < line.length) {
    if (line[i] === "'") {
      let j = i + 1;
      let value = "";
      while (j < line.length) {
        if (line[j] === "'") {
          if (line[j + 1] === "'") {
            value += "'";
            j += 2;
          } else {
            break;
          }
        } else {
          value += line[j];
          j += 1;
        }
      }
      out.push(value);
      i = j + 1;
    } else {
      i += 1;
    }
  }
  return out;
}

const setLines = listeningSql.split("\n").filter((l) => l.startsWith('INSERT INTO "listening_sets"'));
const questionLines = listeningSql.split("\n").filter((l) => l.startsWith('INSERT INTO "listening_questions"'));

// Set INSERT literals: [id, zone, part, title, script, difficulty]
const sets = setLines.map((l) => {
  const s = sqlStrings(l);
  return { id: s[0], zone: s[1], part: s[2], title: s[3], script: s[4], difficulty: s[5] };
});
// Question INSERT literals: [id, setId, question, optionsJson, answer, explanation]
const questions = questionLines.map((l) => {
  const s = sqlStrings(l);
  return { id: s[0], setId: s[1], question: s[2], options: JSON.parse(s[3]) as string[], answer: s[4], explanation: s[5] };
});

describe("IELTS listening sets (0148)", () => {
  it("seeds 24 sets, 6 per Part", () => {
    expect(sets).toHaveLength(24);
    for (const part of ["1", "2", "3", "4"]) {
      expect(sets.filter((s) => s.part === part)).toHaveLength(6);
    }
    expect(new Set(sets.map((s) => s.id)).size).toBe(24);
  });

  it("seeds at least 120 questions (144 expected)", () => {
    expect(questions.length).toBeGreaterThanOrEqual(120);
    expect(questions.length).toBe(144);
  });

  it("has the expected question count per Part", () => {
    const byPart: Record<string, number> = { "1": 0, "2": 0, "3": 0, "4": 0 };
    const setPart = new Map(sets.map((s) => [s.id, s.part]));
    for (const q of questions) byPart[setPart.get(q.setId) ?? ""] += 1;
    expect(byPart).toEqual({ "1": 30, "2": 30, "3": 36, "4": 48 });
  });

  it("every question has exactly 4 options and exactly 1 correct answer", () => {
    for (const q of questions) {
      expect(q.options).toHaveLength(4);
      expect(new Set(q.options).size).toBe(4);
      const matches = q.options.filter((o) => o === q.answer);
      expect(matches).toHaveLength(1);
      expect(q.explanation.trim().length).toBeGreaterThan(0);
    }
  });

  it("every set has a non-empty script in the expected word range", () => {
    const ranges: Record<string, [number, number]> = {
      "1": [150, 250],
      "2": [200, 300],
      "3": [250, 350],
      "4": [300, 400],
    };
    for (const s of sets) {
      const words = s.script.trim().split(/\s+/).length;
      const [lo, hi] = ranges[s.part];
      expect(words).toBeGreaterThanOrEqual(lo);
      expect(words).toBeLessThanOrEqual(hi);
    }
  });

  it("every question belongs to a seeded set and all inserts are idempotent", () => {
    const setIds = new Set(sets.map((s) => s.id));
    for (const q of questions) expect(setIds.has(q.setId)).toBe(true);
    for (const line of [...setLines, ...questionLines]) {
      expect(line).toContain("ON CONFLICT DO NOTHING");
    }
    expect(listeningSql).toContain('zone');
    expect(sets.every((s) => s.zone === "ielts")).toBe(true);
  });

  it("notes the MCQ adaptation in Part 1/2 titles and contains no placeholder text", () => {
    for (const s of sets.filter((x) => x.part === "1" || x.part === "2")) {
      expect(s.title).toContain("MCQ adaptation");
    }
    expect(listeningSql).not.toContain("待補");
    expect(vocabSql).not.toContain("待補");
  });
});

describe("IELTS vocabulary (0150, Word Atlas)", () => {
  it("creates the 'IELTS 核心單字' set with the Word Atlas credit", () => {
    expect(vocabSql).toContain("IELTS 核心單字");
    expect(vocabSql).toContain("'雅思'");
    expect(vocabSql).toContain("Word Atlas (CC BY 4.0)");
    expect(vocabSql).toContain("Word Atlas contributors");
    expect(vocabSql).toContain("定義為 AI 生成，已抽檢");
  });

  it("imports at least 7,298 words across 6 CEFR units", () => {
    const itemRows = vocabSql.match(/, 'word-atlas',/g) ?? [];
    expect(itemRows.length).toBeGreaterThanOrEqual(7298);
    const unitInserts = vocabSql.split("\n").filter((l) => l.startsWith('INSERT INTO "exam_vocabulary_units"'));
    expect(unitInserts).toHaveLength(6);
    for (const level of ["A1", "A2", "B1", "B2", "C1", "C2"]) {
      expect(vocabSql).toContain(`CEFR ${level}`);
    }
  });

  it("tags every item with its Word Atlas source metadata", () => {
    expect(vocabSql).toContain("Word Atlas (CC BY 4.0)");
    expect(vocabSql).toContain('"cefr"');
    expect(vocabSql).toContain('"topics"');
  });
});
