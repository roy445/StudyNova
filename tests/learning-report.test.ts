// Learning report (Wei 2026-12-13): per-question 詳解 + post-session
// report with weakness analysis, highlights, charts, and image/PDF/MD/TXT
// exports. Pure-builder + render tests (no DB); the loader is covered by
// the scratch-DB test at the bottom of this file.
import { randomUUID } from "node:crypto";
import { describe, expect, it } from "vitest";
import { eq, sql } from "drizzle-orm";
import JSZip from "jszip";
import { Pool } from "pg";
import sharp from "sharp";
import { db } from "@/db";
import { examHubs, examHubUsageLogs, questionBankMemberships, questionBanks, questions, userSettings, users } from "@/db/schema";
import {
  barChartSvg,
  buildLearningReport,
  donutChartSvg,
  hBarChartSvg,
  hasDetailedExplanation,
  isMinimalExplanation,
  learningReportCards,
  loadLearningReport,
  parseReportFormat,
  renderLearningReportPdf,
  renderLearningReportText,
  renderReportCardPng,
  renderReportCardsZip,
  wrapSvgLines,
  type BuildReportInput,
  type LearningReport,
} from "@/server/learning-report";

function fixtureInput(): BuildReportInput {
  const questions = [
    ...[1, 2, 3, 4, 5, 6].map((n) => ({
      id: `q-single-${n}`,
      type: "single",
      topic: "詞彙題",
      stem: `第 ${n} 題：選出正確的單字。`,
      options: ["margins", "margines", "marging", "margined"],
      answer: ["margins"],
      // Q6 has no stored explanation at all: the honest "尚無詳細解析" state.
      explanation: n === 6 ? "" : "正確答案：(A)margins。",
      points: 2,
      metadata: {},
      images: [],
    })),
    ...[7, 8].map((n) => ({
      id: `q-multi-${n}`,
      type: "multiple",
      topic: "文法題",
      stem: `第 ${n} 題：選出所有正確的選項。`,
      options: ["A", "B", "C", "D"],
      answer: ["A", "B"],
      explanation: "正確答案：(A)(B)。",
      points: 3,
      metadata: { pickCount: 2 },
      images: [],
    })),
    {
      id: "q-fill-9",
      type: "fill",
      topic: "克漏字",
      stem: "第 9 題：填入適當的單字。＿＿＿＿",
      options: [],
      answer: ["however", "therefore"],
      explanation: "正確答案：however / therefore。",
      points: 4,
      metadata: { blanks: [{ hint: "轉折", points: 2, answers: ["however"] }, { hint: "結果", points: 2, answers: ["therefore"] }] },
      images: [],
    },
    {
      id: "q-tr-10",
      type: "translation",
      topic: "翻譯題",
      stem: "第 10 題：將下列句子翻譯成英文。",
      options: [],
      answer: [],
      explanation: "The official answer is here.",
      points: 4,
      metadata: { referenceAnswer: "The official answer is here." },
      images: [],
    },
    {
      id: "q-essay-11",
      type: "essay",
      topic: "作文",
      stem: "第 11 題：寫一篇短文。",
      options: [],
      answer: [],
      explanation: "評分標準：內容 8 分、組織 6 分、語言 6 分。",
      points: 20,
      metadata: { rubric: "內容 8 分、組織 6 分、語言 6 分。" },
      images: [],
    },
  ];
  const perQuestion = [
    ...[1, 2, 3].map((n) => ({
      questionId: `q-single-${n}`,
      number: n,
      type: "single",
      topic: "詞彙題",
      answered: true,
      correct: true,
      earnedPoints: 2,
      points: 2,
      studentAnswer: "margins",
      correctAnswer: ["margins"],
    })),
    ...[4, 5, 6].map((n) => ({
      questionId: `q-single-${n}`,
      number: n,
      type: "single",
      topic: "詞彙題",
      answered: true,
      correct: false,
      earnedPoints: 0,
      points: 2,
      studentAnswer: "margines",
      correctAnswer: ["margins"],
    })),
    {
      questionId: "q-multi-7",
      number: 7,
      type: "multiple",
      topic: "文法題",
      answered: true,
      correct: true,
      earnedPoints: 3,
      points: 3,
      studentAnswer: ["A", "B"],
      correctAnswer: ["A", "B"],
    },
    {
      questionId: "q-multi-8",
      number: 8,
      type: "multiple",
      topic: "文法題",
      answered: true,
      correct: false,
      earnedPoints: 0,
      points: 3,
      studentAnswer: ["A"],
      correctAnswer: ["A", "B"],
    },
    {
      questionId: "q-fill-9",
      number: 9,
      type: "fill",
      topic: "克漏字",
      answered: true,
      correct: false,
      earnedPoints: 2,
      points: 4,
      studentAnswer: ["however", "wrong"],
      correctAnswer: ["however", "therefore"],
      blankAnswers: [["however"], ["therefore"]],
    },
    {
      questionId: "q-tr-10",
      number: 10,
      type: "translation",
      topic: "翻譯題",
      answered: true,
      correct: null,
      earnedPoints: 0,
      points: 4,
      studentAnswer: "My translation here.",
      correctAnswer: ["The official answer is here."],
    },
    {
      questionId: "q-essay-11",
      number: 11,
      type: "essay",
      topic: "作文",
      answered: true,
      correct: null,
      earnedPoints: 0,
      points: 20,
      studentAnswer: "My essay here.",
      correctAnswer: [],
    },
  ];
  return {
    hub: { id: "hub-1", name: "高一 上學期 第三次段考", examNumber: "第三次段考", grade: 1, educationLevel: "senior", targetScore: 88 },
    student: { displayName: "王小明", novaId: "nova123", gradeLabel: "高一" },
    attempt: {
      sessionId: "00000000-0000-4000-8000-000000000001",
      startedAt: new Date("2026-12-13T02:00:00.000Z"),
      completedAt: new Date("2026-12-13T02:30:00.000Z"),
      durationSeconds: 1800,
      score: 11,
      total: 22,
      metadata: {
        perQuestion,
        translationJudgments: [
          { questionId: "q-tr-10", studentAnswer: "My translation here.", referenceAnswer: "The official answer is here.", maxPoints: 4, score: 3.5, reason: "意思相近，文法小錯。", comment: "寫得不錯。", wrongWords: [], suggestions: [], status: "judged" },
        ],
        essays: [{ questionId: "q-essay-11", studentAnswer: "My essay here." }],
      },
    },
    questions,
  };
}

function fixtureReport(): LearningReport {
  return buildLearningReport(fixtureInput());
}

describe("learning report: explanation honesty", () => {
  it("classifies the stored minimal answer fact as NOT a detailed explanation", () => {
    expect(isMinimalExplanation("正確答案：(A)margins。")).toBe(true);
    expect(isMinimalExplanation("正確答案：(B)delivered。")).toBe(true);
    expect(hasDetailedExplanation("正確答案：(A)margins。")).toBe(false);
    expect(hasDetailedExplanation("")).toBe(false);
  });

  it("treats longer explanatory text as a detailed explanation", () => {
    expect(hasDetailedExplanation("因為 margins 是名詞複數，指頁邊空白，動詞需用單數。")).toBe(true);
    expect(isMinimalExplanation("因為 margins 是名詞複數，指頁邊空白，動詞需用單數。")).toBe(false);
  });
});

describe("learning report: pure builder", () => {
  it("computes totals from the real attempt only", () => {
    const report = fixtureReport();
    expect(report.totals.questionCount).toBe(11);
    expect(report.totals.autoCount).toBe(9);
    expect(report.totals.answeredCount).toBe(9);
    expect(report.totals.correctCount).toBe(4);
    expect(report.totals.wrongCount).toBe(5);
    expect(report.totals.unansweredCount).toBe(0);
    expect(report.totals.accuracy).toBe(44);
    expect(report.attempt.score).toBe(11);
    expect(report.attempt.total).toBe(22);
    expect(report.attempt.percentage).toBe(50);
  });

  it("breaks down accuracy per type and never folds translation into it", () => {
    const report = fixtureReport();
    const byType = new Map(report.breakdown.map((b) => [b.type, b]));
    expect(byType.get("single")?.accuracy).toBe(50);
    expect(byType.get("multiple")?.accuracy).toBe(50);
    expect(byType.get("fill")?.accuracy).toBe(0);
    expect(byType.has("translation")).toBe(false);
    expect(byType.has("essay")).toBe(false);
  });

  it("finds the weakness only where the group has >= 3 answered questions", () => {
    const report = fixtureReport();
    expect(report.weakness).toHaveLength(1);
    expect(report.weakness[0].label).toBe("詞彙題");
    expect(report.weakness[0].accuracy).toBe(50);
    expect(report.weaknessNote).toBeNull();
  });

  it("derives highlights from the attempt data", () => {
    const report = fixtureReport();
    expect(report.highlights.some((h) => h.includes("詞彙題") && h.includes("50%"))).toBe(true);
    expect(report.highlights.some((h) => h.includes("錯最多的是「詞彙題」"))).toBe(true);
    expect(report.highlights.some((h) => h.includes("用時 30 分"))).toBe(true);
  });

  it("keeps translation judged separately with the combined total", () => {
    const report = fixtureReport();
    expect(report.translations).toHaveLength(1);
    expect(report.translations[0].score).toBe(3.5);
    expect(report.attempt.translationScore).toBe(3.5);
    expect(report.attempt.combinedScore).toBe(14.5);
    expect(report.attempt.combinedTotal).toBe(26);
    expect(report.essays).toHaveLength(1);
    expect(report.essays[0].rubric).toContain("內容 8 分");
  });

  it("lists wrong questions in order with their stored explanations", () => {
    const report = fixtureReport();
    expect(report.wrongQuestions.map((q) => q.number)).toEqual([4, 5, 6, 8, 9]);
    for (const q of report.wrongQuestions) expect(q.hasDetailedExplanation).toBe(false);
  });

  it("says honestly when an old attempt has no per-question data", () => {
    const input = fixtureInput();
    input.attempt.metadata = {};
    const report = buildLearningReport(input);
    expect(report.attempt.hasPerQuestion).toBe(false);
    expect(report.totals.accuracy).toBeNull();
    expect(report.weakness).toHaveLength(0);
    expect(report.weaknessNote).toContain("未記錄逐題結果");
  });

  it("says the sample is too small when every group has < 3 answered", () => {
    const input = fixtureInput();
    input.questions = input.questions.slice(0, 2);
    input.attempt.metadata = {
      perQuestion: (input.attempt.metadata.perQuestion as unknown[]).slice(0, 2),
    };
    const report = buildLearningReport(input);
    expect(report.weakness).toHaveLength(0);
    expect(report.weaknessNote).toContain("樣本太少");
  });

  it("charts come from the real numbers", () => {
    const report = fixtureReport();
    expect(report.charts.outcomeSplit).toEqual([
      { label: "答對", value: 4 },
      { label: "答錯", value: 5 },
      { label: "未作答", value: 0 },
    ]);
    expect(report.charts.perTypeAccuracy).toEqual([
      { label: "單選題", value: 50 },
      { label: "多選題", value: 50 },
      { label: "填空題", value: 0 },
    ]);
    expect(report.charts.weaknessBars).toEqual([{ label: "詞彙題", value: 50 }]);
  });
});

describe("learning report: svg text wrapping", () => {
  it("wraps a long spaceless CJK sentence instead of one overflowing line", () => {
    const lines = wrapSvgLines("柱狀圖是各題型的正確率，越高代表該題型越拿手；圓餅圖是整份試卷的作答結果分布。", 34, 3);
    expect(lines.length).toBeGreaterThan(1);
    expect(lines.length).toBeLessThanOrEqual(3);
    for (const line of lines) expect(line.length).toBeLessThanOrEqual(34);
    expect(lines.join("")).toContain("柱狀圖");
  });

  it("marks truncation with an ellipsis when maxLines is reached", () => {
    const lines = wrapSvgLines("這是一段很長很長很長很長很長很長很長很長的文字內容", 10, 2);
    expect(lines).toHaveLength(2);
    expect(lines[1].endsWith("…")).toBe(true);
  });
});

describe("learning report: charts", () => {
  it("bar chart renders an SVG with one bar per type", () => {
    const svg = barChartSvg([
      { label: "單選題", value: 50 },
      { label: "多選題", value: 80 },
    ]);
    expect(svg).toContain("<svg");
    expect(svg).toContain("50%");
    expect(svg).toContain("80%");
  });

  it("donut chart shows 無資料 honestly when there is nothing to split", () => {
    const svg = donutChartSvg([
      { label: "答對", value: 0 },
      { label: "答錯", value: 0 },
      { label: "未作答", value: 0 },
    ]);
    expect(svg).toContain("無資料");
    expect(donutChartSvg([{ label: "答對", value: 4 }, { label: "答錯", value: 5 }, { label: "未作答", value: 0 }])).toContain("44%");
  });

  it("horizontal bar chart renders weakness rows", () => {
    const svg = hBarChartSvg([{ label: "詞彙題", value: 50 }]);
    expect(svg).toContain("詞彙題");
    expect(svg).toContain("50%");
  });
});

describe("learning report: exports", () => {
  it("parseReportFormat accepts png/pdf/md/txt and rejects the rest", () => {
    expect(parseReportFormat("PNG")).toBe("png");
    expect(parseReportFormat("pdf")).toBe("pdf");
    expect(parseReportFormat("md")).toBe("md");
    expect(parseReportFormat("txt")).toBe("txt");
    expect(parseReportFormat(null)).toBe("pdf");
    expect(() => parseReportFormat("zip")).toThrow(/匯出格式無效/);
  });

  it("renders text and markdown with the same real sections", () => {
    const report = fixtureReport();
    const md = renderLearningReportText(report, true);
    const txt = renderLearningReportText(report, false);
    for (const text of [md, txt]) {
      expect(text).toContain("成績總覽");
      expect(text).toContain("弱點分析");
      expect(text).toContain("精華重點");
      expect(text).toContain("錯題檢討");
      expect(text).toContain("詞彙題");
      expect(text).toContain("尚無詳細解析");
    }
    expect(md).toContain("# StudyNova 學習報表");
    expect(txt).not.toContain("# StudyNova");
  });

  it("renders a real PDF", async () => {
    const pdf = await renderLearningReportPdf(fixtureReport());
    expect(pdf.subarray(0, 5).toString("ascii")).toBe("%PDF-");
    expect(pdf.length).toBeGreaterThan(10000);
  }, 120000);

  it("renders one PNG card per section, 1080x1350, with the SN logo", async () => {
    const report = fixtureReport();
    const cards = await learningReportCards(report);
    // overview + charts + weakness + 2 wrong-question cards + highlights
    expect(cards.map((c) => c.key)).toEqual(["overview", "charts", "weakness", "wrong-1", "wrong-2", "highlights"]);
    for (const card of cards) {
      expect(card.svg).toContain("data:image/png;base64,");
      const png = await renderReportCardPng(card.svg);
      expect(png.subarray(0, 8).toString("hex")).toBe("89504e470d0a1a0a");
      const meta = await sharp(png).metadata();
      expect(meta.width).toBe(1080);
      expect(meta.height).toBe(1350);
      expect(meta.format).toBe("png");
    }
  }, 180000);

  it("zips all cards into one real ZIP", async () => {
    const report = fixtureReport();
    const cards = await learningReportCards(report);
    const zipBuffer = await renderReportCardsZip(cards, report);
    expect(zipBuffer.subarray(0, 2).toString("ascii")).toBe("PK");
    const zip = await JSZip.loadAsync(zipBuffer);
    const names = Object.keys(zip.files);
    expect(names).toHaveLength(cards.length);
    expect(names[0]).toContain("總覽");
    for (const name of names) {
      const data = await zip.files[name].async("nodebuffer");
      expect(data.subarray(0, 8).toString("hex")).toBe("89504e470d0a1a0a");
    }
  }, 180000);
});

// Loader test against a scratch Postgres (never the live DB): it only
// runs when DATABASE_URL points at a reachable database (pass the scratch
// URL on the command line); otherwise it skips with a note. It inserts
// one hub + one attempt, loads the report, asserts, and deletes its rows.
describe("learning report: loader (scratch DB)", () => {
  it("loads a real attempt with per-question rows, weakness and translation", async () => {
    const url = process.env.DATABASE_URL ?? "";
    const probe = new Pool({ connectionString: url, connectionTimeoutMillis: 3000 });
    try {
      await probe.query("SELECT 1");
    } catch {
      console.log("skipping loader test: no scratch DB reachable at DATABASE_URL");
      await probe.end().catch(() => undefined);
      return;
    }
    await probe.end().catch(() => undefined);

    const userId = randomUUID();
    const bankId = randomUUID();
    const hubId = randomUUID();
    const sessionId = randomUUID();
    const q1 = randomUUID();
    const q2 = randomUUID();
    const q3 = randomUUID();
    const base = new Date("2026-12-13T02:00:00.000Z");
    try {
      await db.insert(users).values({
        userId,
        novaId: `test-report-${userId.slice(0, 8)}`,
        email: `report-test-${userId.slice(0, 8)}@example.invalid`,
        passwordHash: "test-only",
        displayName: "測試學生",
      });
      await db.insert(userSettings).values({ userId, schoolLevel: "senior", grade: 1 });
      await db.insert(questionBanks).values({ id: bankId, name: "測試題庫", scope: `exam:${hubId}`, status: "published", createdBy: userId });
      await db.insert(examHubs).values({
        id: hubId,
        name: "高一 上學期 第三次段考",
        educationLevel: "senior",
        grade: 1,
        examNumber: "第三次段考",
        targetScore: 88,
        status: "published",
        questionBankId: bankId,
        allowScoreAnalysis: true,
      });
      const questionRows = [
        { id: q1, bankId, subject: "英文", type: "single", topic: "詞彙題", stem: "Q1 選出正確的單字。", options: ["a", "b"], answer: ["a"], explanation: "正確答案：(A)a。", points: 2, status: "published", fingerprint: `report-test-${q1}`, createdAt: new Date(base.getTime()) },
        { id: q2, bankId, subject: "英文", type: "single", topic: "詞彙題", stem: "Q2 選出正確的單字。", options: ["c", "d"], answer: ["c"], explanation: "", points: 2, status: "published", fingerprint: `report-test-${q2}`, createdAt: new Date(base.getTime() + 1000) },
        { id: q3, bankId, subject: "英文", type: "translation", topic: "翻譯題", stem: "Q3 翻譯。", options: [], answer: [], explanation: "Official.", points: 4, metadata: { referenceAnswer: "Official." }, status: "published", fingerprint: `report-test-${q3}`, createdAt: new Date(base.getTime() + 2000) },
      ];
      for (const row of questionRows) await db.insert(questions).values(row);
      for (const questionId of [q1, q2, q3]) {
        await db.insert(questionBankMemberships).values({ bankId, questionId });
      }
      await db.insert(examHubUsageLogs).values({
        hubId,
        userId,
        action: "completed",
        sessionId,
        startedAt: base,
        completedAt: new Date(base.getTime() + 600_000),
        durationSeconds: 600,
        score: 2,
        total: 4,
        metadata: {
          perQuestion: [
            { questionId: q1, number: 1, type: "single", topic: "詞彙題", answered: true, correct: true, earnedPoints: 2, points: 2, studentAnswer: "a", correctAnswer: ["a"] },
            { questionId: q2, number: 2, type: "single", topic: "詞彙題", answered: true, correct: false, earnedPoints: 0, points: 2, studentAnswer: "d", correctAnswer: ["c"] },
            { questionId: q3, number: 3, type: "translation", topic: "翻譯題", answered: true, correct: null, earnedPoints: 0, points: 4, studentAnswer: "Mine.", correctAnswer: ["Official."] },
          ],
          translationJudgments: [
            { questionId: q3, studentAnswer: "Mine.", referenceAnswer: "Official.", maxPoints: 4, score: 3, reason: "意思相近。", comment: null, wrongWords: [], suggestions: [], status: "judged" },
          ],
          essays: [],
        },
      });

      const { report } = await loadLearningReport({ hubId, sessionId, userId });
      expect(report.student.displayName).toBe("測試學生");
      expect(report.student.gradeLabel).toBe("高一");
      expect(report.totals.questionCount).toBe(3);
      expect(report.totals.autoCount).toBe(2);
      expect(report.totals.correctCount).toBe(1);
      expect(report.totals.wrongCount).toBe(1);
      expect(report.totals.accuracy).toBe(50);
      expect(report.wrongQuestions.map((item) => item.number)).toEqual([2]);
      expect(report.wrongQuestions[0].hasDetailedExplanation).toBe(false);
      expect(report.translations).toHaveLength(1);
      expect(report.translations[0].score).toBe(3);
      expect(report.attempt.combinedScore).toBe(5);
      expect(report.attempt.combinedTotal).toBe(8);
      expect(report.weaknessNote).toContain("樣本太少");
    } finally {
      await db.delete(examHubUsageLogs).where(eq(examHubUsageLogs.sessionId, sessionId)).catch(() => undefined);
      await db.delete(questionBankMemberships).where(eq(questionBankMemberships.bankId, bankId)).catch(() => undefined);
      await db.delete(questions).where(eq(questions.bankId, bankId)).catch(() => undefined);
      await db.delete(examHubs).where(eq(examHubs.id, hubId)).catch(() => undefined);
      await db.delete(questionBanks).where(eq(questionBanks.id, bankId)).catch(() => undefined);
      await db.delete(userSettings).where(eq(userSettings.userId, userId)).catch(() => undefined);
      await db.delete(users).where(eq(users.userId, userId)).catch(() => undefined);
      await db.execute(sql`SELECT 1`).catch(() => undefined);
    }
  }, 120000);
});
