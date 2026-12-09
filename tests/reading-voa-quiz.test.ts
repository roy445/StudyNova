import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { scoreReadingAnswers, type ReadingQuestionInput } from "../src/server/reading";
import { computeDailyGoalProgress, ZONE_DAILY_GOAL, ZONE_DAILY_GOAL_TEXT } from "../src/lib/zone-progress";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

// ---- SQL parsing helpers ----
// Question inserts use $r$...$r$ dollar-quoting (see the generator):
//   SELECT p.id, <qIndex>, $r$<question>$r$, $r$[<options json>]$r$::jsonb,
//          $r$<answer>$r$, $r$<explanation>$r$
//   FROM reading_passages p WHERE p.zone = $r$<zone>$r$ AND p.sort_order = <n>
type ParsedQuestion = { zone: string; order: number; qIndex: number; question: string; options: string[]; answer: string; explanation: string };

function parseReadingQuestions(sql: string): ParsedQuestion[] {
  const re =
    /INSERT INTO reading_questions \(passage_id, q_index, question, options, answer, explanation\)\s+SELECT p\.id, (\d+), \$r\$([\s\S]*?)\$r\$, \$r\$(\[[\s\S]*?\])\$r\$::jsonb, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$\s+FROM reading_passages p WHERE p\.zone = \$r\$([\s\S]*?)\$r\$ AND p\.sort_order = (\d+)/g;
  return [...sql.matchAll(re)].map((m) => ({
    qIndex: Number(m[1]),
    question: m[2],
    options: JSON.parse(m[3]) as string[],
    answer: m[4],
    explanation: m[5],
    zone: m[6],
    order: Number(m[7]),
  }));
}

function parseReadingPassages(sql: string): Array<{ zone: string; category: string; order: number }> {
  const re =
    /INSERT INTO reading_passages \(zone, category, title, passage, difficulty, sort_order\)\s+SELECT \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$, \$r\$[\s\S]*?\$r\$, \$r\$[\s\S]*?\$r\$, \$r\$[\s\S]*?\$r\$, (\d+)/g;
  return [...sql.matchAll(re)].map((m) => ({ zone: m[1], category: m[2], order: Number(m[3]) }));
}

function parseVoaQuiz(sql: string): Array<{ qIndex: number; question: string; options: string[]; answer: string; explanation: string; sourceUrl: string }> {
  const re =
    /INSERT INTO voa_quiz_questions \(story_id, q_index, question, options, answer, explanation\)\s+SELECT s\.id, (\d+), \$r\$([\s\S]*?)\$r\$, \$r\$(\[[\s\S]*?\])\$r\$::jsonb, \$r\$([\s\S]*?)\$r\$, \$r\$([\s\S]*?)\$r\$\s+FROM voa_stories s WHERE s\.source_url = \$r\$([\s\S]*?)\$r\$/g;
  return [...sql.matchAll(re)].map((m) => ({
    qIndex: Number(m[1]),
    question: m[2],
    options: JSON.parse(m[3]) as string[],
    answer: m[4],
    explanation: m[5],
    sourceUrl: m[6],
  }));
}

describe("reading starter bank (drizzle/0157)", () => {
  const sql = read("drizzle/0157_reading.sql");

  it("has 12 passages per zone: 6 academic + 6 general (IELTS), 6 workplace + 6 business (TOEIC)", () => {
    const passages = parseReadingPassages(sql);
    expect(passages).toHaveLength(24);
    const byZoneCat = new Map<string, number>();
    for (const p of passages) byZoneCat.set(`${p.zone}:${p.category}`, (byZoneCat.get(`${p.zone}:${p.category}`) ?? 0) + 1);
    expect(byZoneCat.get("ielts:academic")).toBe(6);
    expect(byZoneCat.get("ielts:general")).toBe(6);
    expect(byZoneCat.get("toeic:workplace")).toBe(6);
    expect(byZoneCat.get("toeic:business")).toBe(6);
    // sort orders 1..12 per zone, no duplicates
    for (const zone of ["ielts", "toeic"]) {
      const orders = passages.filter((p) => p.zone === zone).map((p) => p.order).sort((a, b) => a - b);
      expect(orders).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
    }
  });

  it("has 4 questions per passage (48 per zone, 96 total), each with a valid answer + explanation", () => {
    const questions = parseReadingQuestions(sql);
    expect(questions).toHaveLength(96);
    const perPassage = new Map<string, number>();
    for (const q of questions) {
      perPassage.set(`${q.zone}:${q.order}`, (perPassage.get(`${q.zone}:${q.order}`) ?? 0) + 1);
      expect(q.options).toHaveLength(4);
      expect(q.options).toContain(q.answer);
      expect(q.explanation.trim().length).toBeGreaterThan(0);
      expect(q.question.trim().length).toBeGreaterThan(0);
    }
    expect(perPassage.size).toBe(24);
    for (const count of perPassage.values()) expect(count).toBe(4);
    // q_index 0..3 per passage
    for (const key of perPassage.keys()) {
      const indexes = questions.filter((q) => `${q.zone}:${q.order}` === key).map((q) => q.qIndex).sort();
      expect(indexes).toEqual([0, 1, 2, 3]);
    }
  });

  it("creates the tables + feature rows and stays idempotent (guards + unique indexes)", () => {
    expect(sql).toContain('CREATE TABLE IF NOT EXISTS "reading_passages"');
    expect(sql).toContain('CREATE TABLE IF NOT EXISTS "reading_questions"');
    expect(sql).toContain('CREATE TABLE IF NOT EXISTS "reading_attempts"');
    expect(sql).toContain("reading_passages_zone_order_uq");
    expect(sql).toContain("reading_questions_passage_q_uq");
    expect(sql).toContain("'ielts_reading'");
    expect(sql).toContain("'toeic_reading'");
    expect(sql).toContain("WHERE NOT EXISTS");
    // Valid PostgreSQL: -- comments only (no // comments; https:// URLs are string literals, not comments).
    expect(sql.replaceAll("https://", "")).not.toContain("//");
  });
});

describe("VOA quiz bank (drizzle/0158)", () => {
  const sql = read("drizzle/0158_voa_quiz.sql");
  const stories0152 = read("drizzle/0152_voa_stories.sql");

  it("has 3 questions per story for all 14 VOA stories (42 total)", () => {
    const quiz = parseVoaQuiz(sql);
    expect(quiz).toHaveLength(42);
    const perStory = new Map<string, number>();
    for (const q of quiz) {
      perStory.set(q.sourceUrl, (perStory.get(q.sourceUrl) ?? 0) + 1);
      expect(q.options).toHaveLength(4);
      expect(q.options).toContain(q.answer);
      expect(q.explanation.trim().length).toBeGreaterThan(0);
    }
    expect(perStory.size).toBe(14);
    for (const count of perStory.values()) expect(count).toBe(3);
  });

  it("every quiz story is one of the 14 stories seeded by migration 0152", () => {
    const seeded = new Set([...stories0152.matchAll(/WHERE source_url = '(https:\/\/learningenglish\.voanews\.com\/[^']+)'/g)].map((m) => m[1]));
    expect(seeded.size).toBe(14);
    const quiz = parseVoaQuiz(sql);
    for (const q of quiz) expect(seeded.has(q.sourceUrl)).toBe(true);
  });

  it("creates the quiz table with a (story_id, q_index) unique index and guards", () => {
    expect(sql).toContain('CREATE TABLE IF NOT EXISTS "voa_quiz_questions"');
    expect(sql).toContain("voa_quiz_questions_story_q_uq");
    expect(sql).toContain("NOT EXISTS"); // "AND NOT EXISTS" — the SELECT already has a WHERE clause
    expect(sql.replaceAll("https://", "")).not.toContain("//");
  });
});

const QUESTIONS: ReadingQuestionInput[] = [
  { qIndex: 0, answer: "blocking sunlight and releasing water vapour", explanation: "Trees cool by shade and transpiration." },
  { qIndex: 1, answer: "The release of water vapour from leaves", explanation: "Transpiration is water vapour leaving the leaves." },
  { qIndex: 2, answer: "Their roots have limited space, water and nutrients.", explanation: "Street trees grow in small pits of soil." },
];

describe("scoreReadingAnswers", () => {
  it("scores all correct", () => {
    const result = scoreReadingAnswers(QUESTIONS, [
      "blocking sunlight and releasing water vapour",
      "The release of water vapour from leaves",
      "Their roots have limited space, water and nutrients.",
    ]);
    expect(result.score).toBe(3);
    expect(result.total).toBe(3);
    expect(result.results.every((r) => r.correct)).toBe(true);
  });

  it("scores a partial attempt and returns the key + explanation for wrong answers", () => {
    const result = scoreReadingAnswers(QUESTIONS, ["blocking sunlight and releasing water vapour", "wrong", "Their roots have limited space, water and nutrients."]);
    expect(result.score).toBe(2);
    expect(result.results[1].correct).toBe(false);
    expect(result.results[1].correctAnswer).toBe("The release of water vapour from leaves");
    expect(result.results[1].explanation).toBe("Transpiration is water vapour leaving the leaves.");
  });

  it("scores all wrong / blank as zero", () => {
    expect(scoreReadingAnswers(QUESTIONS, ["a", "b", "c"]).score).toBe(0);
    expect(scoreReadingAnswers(QUESTIONS, []).score).toBe(0);
  });
});

describe("daily goal with reading (zone-progress)", () => {
  it("goal text is 3 listening + 10 vocab + 1 VOA + 1 reading", () => {
    expect(ZONE_DAILY_GOAL_TEXT).toBe("每天：完成 3 份聽力・複習 10 個單字・完成 1 篇 VOA・完成 1 篇閱讀");
    expect(ZONE_DAILY_GOAL.readingSets).toBe(1);
  });

  it("a reading completion is the fourth sub-goal", () => {
    const withoutReading = computeDailyGoalProgress({ listeningSetsToday: 3, vocabWordsToday: 10, voaDone: true });
    expect(withoutReading.doneCount).toBe(3);
    expect(withoutReading.pct).toBe(75);
    const withReading = computeDailyGoalProgress({ listeningSetsToday: 3, vocabWordsToday: 10, voaDone: true, readingSetsToday: 1 });
    expect(withReading.doneCount).toBe(4);
    expect(withReading.pct).toBe(100);
    const readingOnly = computeDailyGoalProgress({ listeningSetsToday: 0, vocabWordsToday: 0, voaDone: false, readingSetsToday: 1 });
    expect(readingOnly.doneCount).toBe(1);
    expect(readingOnly.pct).toBe(25);
  });
});

describe("select-first flow wiring (source-level)", () => {
  it("ReadingSection is a default export with {zone} props and a select → formal flow", () => {
    const src = read("src/components/ReadingSection.tsx");
    expect(src).toContain("export default function ReadingSection({ zone }: { zone: ReadingZone })");
    expect(src).toContain('useState<Stage>("select")');
    expect(src).toContain("進入正式閱讀區");
    expect(src).toContain("正式閱讀區");
    expect(src).toContain("離開正式區");
    expect(src).toContain("返回選擇畫面");
    // The selection screen lists titles only: passage text renders only in the formal stage.
    expect(src).toContain('stage === "select"');
    expect(src).toContain('stage === "formal"');
    expect(src).toContain("/reading/passages?zone=");
    expect(src).toContain("/reading/passages/${passage.id}/submit");
    expect(src).toContain("/reading/passages/${passage.id}/check");
    // Modes reuse the listening mode system; exam has a forced timer:
    // 20-minute base, ~45s per question for full reading tests.
    expect(src).toContain("LISTENING_MODE_META");
    expect(src).toContain("EXAM_BASE_SECONDS = 20 * 60");
    expect(src).toContain("examSecondsFor");
    // Honest raw scores, non-official disclaimers, no band/score conversion.
    expect(src).toContain("不換算雅思級分");
    expect(src).toContain("不換算多益分數");
    expect(src).toContain("British Council");
    expect(src).toContain("ETS");
    expect(src).not.toMatch(/Band\s*[0-9]/);
  });

  it("VoaDaily is select-first too: pick the story, then listen + quiz in the formal zone", () => {
    const src = read("src/components/VoaDaily.tsx");
    expect(src).toContain("VOA_CREDIT");
    expect(src).toContain("進入正式區");
    expect(src).toContain("正式 VOA 區");
    expect(src).toContain("離開正式區");
    expect(src).toContain("理解測驗");
    expect(src).toContain("交卷完成測驗");
    expect(src).toContain("/voa/${story.id}/quiz");
    expect(src).toContain("/voa/${story.id}/quiz/submit");
    expect(src).toContain("/voa/${story.id}/complete");
    // Listen-only completion is kept; quiz submit is the path that counts toward the goal.
    expect(src).toContain("完成今日聽力");
  });

  it("zone reading routes are registered (separate file — reading-routes.ts belongs to the English reader)", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain('import("./routes/zone-reading-routes")');
    const routes = read("src/server/routes/zone-reading-routes.ts");
    for (const path of ["/reading/passages", "/reading/passages/:id", "/reading/passages/:id/submit", "/reading/passages/:id/check", "/reading/history", "/voa/:id/quiz", "/voa/:id/quiz/check", "/voa/:id/quiz/submit"]) {
      expect(routes).toContain(`path: "${path}"`);
    }
    expect(routes).toContain("ielts_reading");
    expect(routes).toContain("toeic_reading");
    // The pre-existing English-reader routes file is untouched.
    expect(read("src/server/routes/reading-routes.ts")).toContain("contentReadingSegments");
  });

  it("migrations 0157 + 0158 are registered after 0156", () => {
    const mjs = read("scripts/apply-release-migrations.mjs");
    const i156 = mjs.indexOf("0156_listening_segments.sql");
    const i157 = mjs.indexOf("0157_reading.sql");
    const i158 = mjs.indexOf("0158_voa_quiz.sql");
    expect(i156).toBeGreaterThan(-1);
    expect(i157).toBeGreaterThan(i156);
    expect(i158).toBeGreaterThan(i157);
  });
});
