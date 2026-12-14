// Post-exam 解析 + 評語 (Wei 2026-12-14): official 詳解 wins, missing
// detailed text is AI-generated + labelled AI生成 + cached on the
// question, 評語 is per-attempt, generation is one explicit batch =
// 1 ask-AI quota unit (no Nova), failures refund and never fabricate.
import { readFileSync } from "node:fs";
import { join } from "node:path";
import { describe, expect, it } from "vitest";
import {
  explanationSourceLabel,
  questionExplanationFingerprint,
  readCachedAiExplanation,
  resolveExplanation,
} from "@/lib/explanation-source";
import {
  POST_EXAM_BATCH_SIZE,
  chunkPostExamInputs,
  generatePostExamAnalysis,
  parseStoredPostExamAnalysis,
  postExamPrompt,
  validatePostExamBatch,
  type PostExamQuestionInput,
} from "@/server/post-exam-analysis";
import { buildLearningReport, labelledExplanation, renderLearningReportText } from "@/server/learning-report";

const root = process.cwd();
const read = (path: string) => readFileSync(join(root, path), "utf8");

function input(overrides: Partial<PostExamQuestionInput> = {}): PostExamQuestionInput {
  return {
    questionId: "q1",
    number: 1,
    type: "single",
    topic: "詞彙題",
    stem: "The new policy will ___ small businesses.",
    options: ["benefit", "benefits", "benefited", "beneficial"],
    correctAnswer: ["benefit"],
    studentAnswer: "benefits",
    answered: true,
    correct: false,
    needExplanation: true,
    knownExplanation: "",
    ...overrides,
  };
}

describe("explanation source resolution", () => {
  const base = {
    type: "single",
    stem: "The new policy will ___ small businesses.",
    options: ["benefit", "benefits", "benefited", "beneficial"],
    answer: ["benefit"],
  };

  it("official detailed 詳解 wins over cached AI", () => {
    const fingerprint = questionExplanationFingerprint(base);
    const resolved = resolveExplanation({
      ...base,
      explanation: "官方詳解：will 後接原形動詞，故選 benefit。",
      metadata: { aiExplanation: { text: "AI 的解析文字，內容足夠長。", fingerprint, generatedAt: "2026-12-14T00:00:00Z", version: 1 } },
    });
    expect(resolved.source).toBe("official");
    expect(resolved.text).toContain("官方詳解");
  });

  it("minimal answer fact + valid cache resolves to AI生成", () => {
    const fingerprint = questionExplanationFingerprint(base);
    const resolved = resolveExplanation({
      ...base,
      explanation: "正確答案：(A)benefit。",
      metadata: { aiExplanation: { text: "will 是助動詞，後面接原形動詞 benefit。", fingerprint, generatedAt: "2026-12-14T00:00:00Z", version: 1 } },
    });
    expect(resolved.source).toBe("ai");
    expect(resolved.hasDetailed).toBe(true);
    expect(explanationSourceLabel(resolved.source)).toBe("AI生成");
  });

  it("stale cache (question edited) is ignored, not shown", () => {
    const resolved = resolveExplanation({
      ...base,
      stem: "Edited stem ___ here.",
      explanation: "正確答案：(A)benefit。",
      metadata: {
        aiExplanation: {
          text: "舊題目的解析，不應該再出現。",
          fingerprint: questionExplanationFingerprint(base),
          generatedAt: "2026-12-14T00:00:00Z",
          version: 1,
        },
      },
    });
    expect(resolved.source).toBe("none");
    expect(resolved.text).toBe("正確答案：(A)benefit。");
  });

  it("no detailed text and no cache is honestly none", () => {
    const resolved = resolveExplanation({ ...base, explanation: "", metadata: {} });
    expect(resolved).toEqual({ text: "", source: "none", hasDetailed: false });
    expect(readCachedAiExplanation({}, "x")).toBeNull();
    expect(readCachedAiExplanation({ aiExplanation: "junk" }, "x")).toBeNull();
  });
});

describe("AI batch validation", () => {
  it("keeps usable 解析+評語 matched by question number", () => {
    const out = validatePostExamBatch(
      { items: [{ number: 1, explanation: "will 後面接原形動詞，所以用 benefit；benefits 是第三人稱單數現在式，不能放在 will 後面。", comment: "你把 will 後面的動詞加了 s，下次看到助動詞先檢查後面是不是原形。" }] },
      [input()],
    );
    expect(out).toHaveLength(1);
    expect(out[0].questionId).toBe("q1");
    expect(out[0].explanation).toContain("benefit");
    expect(out[0].comment).toContain("原形");
  });

  it("drops unusable text instead of caching fabrication", () => {
    const cases = [
      { number: 1, explanation: "資訊不足，無法判斷這題。", comment: "這題要再加油，下次仔細看題目再作答喔。" },
      { number: 1, explanation: "太短", comment: "短" },
      { number: 1, explanation: "根據 OpenAI 的分析，will 後接原形動詞 benefit，這是正確的用法說明。", comment: "你這題錯在動詞形式，下次先看助動詞再選答案。" },
      { number: 99, explanation: "不存在的題號，解析寫得再長也不能收下這筆資料喔。", comment: "不存在的題號評語也不能收下。" },
    ];
    for (const item of cases) {
      const out = validatePostExamBatch({ items: [item] }, [input()]);
      // Explanation must never survive; a clean comment may.
      expect(out[0]?.explanation).toBeUndefined();
    }
    expect(validatePostExamBatch(null, [input()])).toEqual([]);
    expect(validatePostExamBatch({ items: "nope" }, [input()])).toEqual([]);
  });

  it("does not accept a rewritten explanation when one already exists", () => {
    const out = validatePostExamBatch(
      { items: [{ number: 1, explanation: "AI 想重寫官方詳解，這段文字不應該被收下或顯示出來。", comment: "你這題錯在動詞形式，下次看到 will 先想原形動詞。" }] },
      [input({ needExplanation: false, knownExplanation: "官方詳解文字。" })],
    );
    expect(out[0].explanation).toBeUndefined();
    expect(out[0].comment).toBeTruthy();
  });

  it("prompt carries ground-truth answer, student answer, and no provider names", () => {
    const { system, user } = postExamPrompt([input()]);
    expect(user).toContain("正確答案：benefit");
    expect(user).toContain("學生答案：benefits（答錯）");
    expect(system).toContain("不可以質疑或改答案");
    expect(`${system}${user}`).not.toMatch(/openai|gemini|nvidia/i);
  });

  it("chunks by count and input size", () => {
    const many = Array.from({ length: 13 }, (_, i) => input({ questionId: `q${i}`, number: i + 1 }));
    expect(chunkPostExamInputs(many).map((c) => c.length)).toEqual([6, 6, 1]);
    const long = [input({ stem: "x".repeat(8000) }), input({ questionId: "q2", number: 2, stem: "y".repeat(8000) })];
    expect(chunkPostExamInputs(long)).toHaveLength(2);
    expect(POST_EXAM_BATCH_SIZE).toBe(16);
  });

  it("a failed chunk does not sink the batch; total failure returns empty", async () => {
    const inputs = Array.from({ length: 7 }, (_, i) => input({ questionId: `q${i + 1}`, number: i + 1 }));
    let call = 0;
    const out = await generatePostExamAnalysis({
      inputs,
      userId: "u1",
      aiCall: async () => {
        call += 1;
        if (call === 1) throw new Error("provider down");
        return { text: JSON.stringify({ items: [{ number: 7, explanation: "will 後面接原形動詞，所以正確答案是 benefit，其他選項形式都不對。", comment: "這題你錯在動詞形式，下次看到助動詞先檢查原形。" }] }) };
      },
    });
    expect(out.map((g) => g.questionId)).toEqual(["q7"]);

    const none = await generatePostExamAnalysis({
      inputs: [input()],
      userId: "u1",
      aiCall: async () => { throw new Error("down"); },
    });
    expect(none).toEqual([]);
  });

  it("parses stored per-attempt 評語 defensively", () => {
    const parsed = parseStoredPostExamAnalysis({
      postExamAnalysis: { items: { q1: { comment: "評語文字", generatedAt: "t" }, q2: { comment: "  " }, q3: "junk" } },
    });
    expect(Object.keys(parsed.items)).toEqual(["q1"]);
    expect(parseStoredPostExamAnalysis({}).items).toEqual({});
  });
});

describe("learning report integration", () => {
  it("report questions carry source + comment; exports label AI生成", () => {
    const stem = "The new policy will ___ small businesses.";
    const options = ["benefit", "benefits", "benefited", "beneficial"];
    const fingerprint = questionExplanationFingerprint({ type: "single", stem, options, answer: ["benefit"] });
    const report = buildLearningReport({
      hub: { id: "h1", name: "高一 上學期 第三次段考", examNumber: "第三次段考", grade: 1, educationLevel: "senior", targetScore: 60 },
      student: { displayName: "學生", novaId: "", gradeLabel: "高一" },
      attempt: {
        sessionId: "s1",
        startedAt: null,
        completedAt: null,
        durationSeconds: 600,
        score: 0,
        total: 2,
        metadata: {
          perQuestion: [
            { questionId: "q1", number: 1, type: "single", topic: "詞彙題", answered: true, correct: false, earnedPoints: 0, points: 2, studentAnswer: "benefits", correctAnswer: ["benefit"] },
          ],
          postExamAnalysis: { items: { q1: { comment: "你把 will 後面的動詞加了 s，下次先檢查原形。", generatedAt: "t" } } },
        },
      },
      questions: [
        {
          id: "q1", type: "single", topic: "詞彙題", stem, options, answer: ["benefit"],
          explanation: "正確答案：(A)benefit。", points: 2, images: [],
          metadata: { aiExplanation: { text: "will 後接原形動詞 benefit。", fingerprint, generatedAt: "t", version: 1 } },
        },
      ],
    });
    const q = report.wrongQuestions[0];
    expect(q.explanationSource).toBe("ai");
    expect(q.comment).toContain("原形");
    expect(labelledExplanation(q)).toContain("解析（AI生成）");
    const text = renderLearningReportText(report, true);
    expect(text).toContain("解析（AI生成）：will 後接原形動詞 benefit。");
    expect(text).toContain("評語（AI生成）：");
  });
});

describe("route + UI wiring (source pins)", () => {
  const routes = read("src/server/routes/exam-hub-routes.ts");
  const resultPage = read("src/app/(app)/exam-hubs/[id]/page.tsx");
  const reportPage = read("src/app/(app)/exam-hubs/[id]/report/page.tsx");
  const shared = read("src/components/post-exam-review.tsx");

  it("timed-analysis is owner-checked, rate-limited, 1 quota unit, no Nova, refunds on zero", () => {
    expect(routes).toContain('"/exam-hubs/:id/timed-analysis"');
    expect(routes).toContain('rate: { limit: 10, windowSec: 3600, key: "post-exam-analysis" }');
    expect(routes).toContain("eq(examHubUsageLogs.userId, user.userId)");
    expect(routes).toContain("consumeFeature(user.userId, AI_SOLUTION_FEATURE, 1");
    expect(routes).toContain("{ chargeNova: false }");
    expect(routes).toContain("refundFeatureUnit(user.userId, AI_SOLUTION_FEATURE)");
    // Cache write is conditional (concurrent generation never overwrites).
    expect(routes).toContain("aiExplanation");
    expect(routes).toContain("postExamAnalysis: { items: freshComments");
  });

  it("both student surfaces use the shared labelled 解析+評語 section", () => {
    expect(resultPage).toContain("PostExamReviewSection");
    expect(resultPage).toContain("timed-analysis");
    expect(reportPage).toContain("PostExamReviewSection");
    expect(reportPage).toContain("timed-analysis");
    expect(shared).toContain("AI生成");
    expect(shared).toContain("官方詳解");
    expect(shared).toContain("尚無詳細解析");
    expect(shared).toContain("評語");
    // Quota cost is stated before the tap, with real numbers from server.
    expect(shared).toContain("使用 1 次 AI 解題額度、不扣 Nova");
    expect(shared).toContain("今日 AI 解題額度剩");
  });
});
