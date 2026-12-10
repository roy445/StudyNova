import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");
const sql = read("drizzle/0162_minglun_113_1_civics.sql");

// 0162 inserts use $r$...$r$ dollar-quoting (same as 0157/0159/0161):
//   SELECT $r$toeic$r$, $r$civics$r$, $r$<title>$r$, $r$<passage>$r$, $r$hard$r$, 41
//   SELECT p.id, <qIndex>, $r$<question>$r$, $r$[<options json>]$r$::jsonb,
//          $r$<answer>$r$, $r$<explanation>$r$
//   FROM reading_passages p WHERE p.zone = $r$toeic$r$ AND p.sort_order = 41
type ParsedQuestion = { qIndex: number; question: string; options: string[]; answer: string; explanation: string };

function parseQuestions(text: string): ParsedQuestion[] {
  const re =
    /INSERT INTO reading_questions \(passage_id, q_index, question, options, answer, explanation\)\s+SELECT p\.id, (\d+), \$r\$([\s\S]*?)\$r\$, \$r\$(\[[\s\S]*?\])\$r\$::jsonb, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$\s+FROM reading_passages p WHERE p\.zone = \$r\$toeic\$r\$ AND p\.sort_order = 41/g;
  return [...text.matchAll(re)].map((m) => ({
    qIndex: Number(m[1]),
    question: m[2],
    options: JSON.parse(m[3]) as string[],
    answer: m[4],
    explanation: m[5],
  }));
}

type ParsedPassage = { title: string; passage: string };

function parsePassage(text: string): ParsedPassage {
  const re =
    /INSERT INTO reading_passages \(zone, category, title, passage, difficulty, sort_order\)\s+SELECT \$r\$toeic\$r\$, \$r\$civics\$r\$, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$, \$r\$hard\$r\$, 41/;
  const m = text.match(re);
  if (!m) throw new Error("civics passage insert not found");
  return { title: m[1], passage: m[2] };
}

const questions = parseQuestions(sql);
const passage = parsePassage(sql);

// Answer key read from the paper's page-7 answer table (answers.json in
// ~/workspace/proactivity/minglun-113-1-civics/). Letters, 1-based paper
// question number -> option letter. Independently re-checked here against
// the SQL: the parsed answer must equal options[letter].
const ANSWER_KEY: Record<number, string> = {
  1: "D", 2: "C", 3: "C", 4: "C", 5: "B", 6: "A", 7: "B", 8: "D", 9: "D", 10: "A",
  11: "B", 12: "A", 13: "C", 14: "A", 15: "C", 16: "A", 17: "D", 18: "C", 19: "B", 20: "C",
  21: "D", 22: "B", 23: "B", 24: "D", 25: "C", 26: "C", 27: "D", 28: "C", 29: "A", 30: "C",
  31: "C", 32: "B", 33: "A", 34: "D", 35: "C", 36: "C", 37: "B", 38: "D", 39: "B", 40: "A",
  41: "D", 42: "C", 43: "B", 44: "D", 45: "C", 46: "B", 47: "A", 48: "B", 49: "C", 50: "C",
};

describe("0162 civics exam: passage", () => {
  it("is one passage, TOEIC zone carrier, category civics, sort_order 41", () => {
    expect(passage.title).toBe("明倫高中 113-1 期末考 公民與社會");
    expect(sql).toContain("$r$toeic$r$, $r$civics$r$");
    expect(sql).toContain("sort_order = 41");
  });

  it("passage intro states the paper rules (50 單選，每題 2 分，滿分 100 分）", () => {
    expect(passage.passage).toContain("以下 1～50 題均為單選題，每題 2 分，滿分 100 分，答錯不倒扣");
    expect(passage.passage).toContain("第 1–40 題為單題；第 41–50 題為題組題");
  });

  it("題組 linkage: all four group passages are in the passage text under their range headers", () => {
    for (const range of ["41-43", "44-46", "47-48", "49-50"]) {
      expect(passage.passage).toContain(`【第 ${range} 題】`);
    }
    expect(passage.passage).toContain("美國哈佛大學基於《平權法案》設立「種族多元」招生政策");
    expect(passage.passage).toContain("國內某新聞台依《衛星廣播電視法》申請換照");
    expect(passage.passage).toContain("教育部YouTube頻道2023年9月推出「0-6歲國家一起養」宣傳廣告片");
    expect(passage.passage).toContain("政府為將經濟成長與全民共享，111年7月正式實施「300億元中央擴大租金補貼專案計畫」");
  });
});

describe("0162 civics exam: questions", () => {
  it("has 50 questions, q_index 0-49 continuous (paper Q1-Q50)", () => {
    expect(questions).toHaveLength(50);
    expect(questions.map((q) => q.qIndex).sort((a, b) => a - b)).toEqual(
      Array.from({ length: 50 }, (_, i) => i),
    );
  });

  it("every question has 4 distinct options, answer inside options, non-empty explanation", () => {
    for (const q of questions) {
      expect(q.options).toHaveLength(4);
      expect(new Set(q.options).size).toBe(4);
      expect(q.options).toContain(q.answer);
      expect(q.question.trim().length).toBeGreaterThan(0);
      expect(q.explanation.trim().length).toBeGreaterThan(0);
    }
  });

  it("answers match the paper answer key (letter -> option text)", () => {
    for (const q of questions) {
      const paperNo = q.qIndex + 1;
      const letter = ANSWER_KEY[paperNo];
      expect(letter).toBeDefined();
      expect(q.answer).toBe(q.options["ABCD".indexOf(letter)]);
    }
  });

  it("explanations are minimal factual only: correct letter + its option text, nothing else", () => {
    for (const q of questions) {
      const paperNo = q.qIndex + 1;
      const letter = ANSWER_KEY[paperNo];
      expect(q.explanation).toBe(`正確答案：(${letter})${q.answer}。`);
    }
  });

  it("question stems carry no printed number prefix; options carry no (A) prefix", () => {
    for (const q of questions) {
      expect(q.question).not.toMatch(/^\s*\d+\./);
      for (const o of q.options) expect(o).not.toMatch(/^\([A-D]\)/);
    }
  });

  it("Q31 asks about 圖2 and its correct option is the 原住民族教育法 one", () => {
    const q31 = questions.find((q) => q.qIndex === 30);
    expect(q31).toBeDefined();
    expect(q31!.question).toContain("「圖2」所呈現的精神與意涵");
    expect(q31!.answer).toContain("《原住民族教育法》");
  });
});

describe("0162 civics exam: verbatim spot-checks (read back against the scanned paper)", () => {
  it("Q1 stem matches page 1", () => {
    const q1 = questions.find((q) => q.qIndex === 0)!;
    expect(q1.question).toContain("台灣同志諮詢熱線協會於2024年1月發布《2023台灣跨性別族群生活處境報告》");
    expect(q1.question).toContain("32%跨性別者甚至直接選擇憋尿不如廁");
    expect(q1.options[3]).toContain("推動空間去性別化");
  });

  it("Q5 stem matches page 1", () => {
    const q5 = questions.find((q) => q.qIndex === 4)!;
    expect(q5.question).toContain("教育部線上辭典因編修年代較早，許多詞條被批評不合時宜");
    expect(q5.question).toContain("加註「今亦稱祖父、祖母、阿公、阿嬤」");
  });

  it("Q31 stem and options match page 4", () => {
    const q31 = questions.find((q) => q.qIndex === 30)!;
    expect(q31.question).toContain("課堂中老師以右圖解釋權利平等與公平正義的關聯");
    expect(q31.options[0]).toContain("《身心障礙者權益保障法》");
    expect(q31.options[3]).toContain("《司法院釋字第748號解釋施行法》");
  });

  it("Q34 stem matches page 5", () => {
    const q34 = questions.find((q) => q.qIndex === 33)!;
    expect(q34.question).toContain("媒體近用權包括「接近權」與「使用權」");
  });

  it("題組 41-43 question stems match the group (page 5-6)", () => {
    const q41 = questions.find((q) => q.qIndex === 40)!;
    expect(q41.question).toContain("根據題文，哪一個說法最符合反向歧視論者的觀點？");
    const q43 = questions.find((q) => q.qIndex === 42)!;
    expect(q43.question).toContain("若以羅爾斯正義論的角度分析美國最高法院認定違憲的理由");
  });

  it("Q50 stem matches the 49-50 group", () => {
    const q50 = questions.find((q) => q.qIndex === 49)!;
    expect(q50.question).toContain("單身青年、新婚家庭、育有未成年子女家庭、社會經濟弱勢家庭可加碼補助");
    expect(q50.question).toContain("此種差別待遇是為了實現何種平等？");
  });
});

describe("0162 civics exam: Q31 images", () => {
  it("Q31 figures are wired to the two public paths (Wei uploads the files)", async () => {
    const mod = await import("../src/lib/civics-question-images");
    expect(mod.CIVICS_EXAM_TITLE).toBe("明倫高中 113-1 期末考 公民與社會");
    expect(mod.CIVICS_Q31_Q_INDEX).toBe(30);
    expect(mod.getCivicsQuestionImages("明倫高中 113-1 期末考 公民與社會", 30)).toEqual([
      expect.objectContaining({ src: "/civics-q31-fig1.png" }),
      expect.objectContaining({ src: "/civics-q31-fig2.png" }),
    ]);
    expect(mod.getCivicsQuestionImages("明倫高中 113-1 期末考 公民與社會", 29)).toEqual([]);
    expect(mod.getCivicsQuestionImages("其他文章", 30)).toEqual([]);
  });

  it("ReadingSection renders question images (Q31 figures) in the formal zone", () => {
    const section = read("src/components/ReadingSection.tsx");
    expect(section).toContain("getCivicsQuestionImages");
    expect(section).toContain("<QuestionImages title={passage.title} qIndex={q.qIndex} />");
  });
});

describe("0162 civics exam: header honesty", () => {
  it("records the total, the key coverage and the low-confidence list", () => {
    expect(sql).toMatch(/-- TOTAL: 50 questions, 1 passage\./);
    expect(sql).toMatch(/-- LOW-CONFIDENCE ANSWERS: none\./);
    expect(sql).toMatch(/-- EXCLUDED QUESTIONS: none\./);
  });

  it("states raw score /100 only and no conversion", () => {
    expect(sql).toMatch(/50 x 2 pts = 100/);
    expect(sql).toMatch(/Nothing converts to any other scale/);
    expect(sql).not.toMatch(/金色證書|860|730|470|學測級分/);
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

describe("0162 civics exam: wiring", () => {
  it("reading routes accept category=civics", () => {
    const routes = read("src/server/routes/zone-reading-routes.ts");
    expect(routes).toContain('"civics"');
    expect(routes).toContain("category 必須是 academic、general、workplace、business、grammar、reading-test 或 civics");
  });

  it("ReadingSection lists 公民段考 for TOEIC and overrides the TOEIC disclaimer for civics", () => {
    const section = read("src/components/ReadingSection.tsx");
    expect(section).toContain('civics: "公民段考"');
    expect(section).toContain('toeic: ["workplace", "business", "grammar", "reading-test", "civics"]');
    expect(section).toContain("CIVICS_DISCLAIMER");
    expect(section).toContain("每題 2 分，滿分 100 分。");
  });

  it("migration runner registers 0162 after 0161", () => {
    const runner = read("scripts/apply-release-migrations.mjs");
    expect(runner.indexOf("0162_minglun_113_1_civics.sql")).toBeGreaterThan(
      runner.indexOf("0161_toeic_reading_tests.sql"),
    );
  });

  it("exam time scales with question count (50 questions -> 45s each, above the 20-min base)", () => {
    const section = read("src/components/ReadingSection.tsx");
    expect(section).toContain("examSecondsFor(passage.questions.length)");
  });
});
