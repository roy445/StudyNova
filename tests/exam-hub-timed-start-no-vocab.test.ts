import { describe, expect, it } from "vitest";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

const routes = read("src/server/routes/exam-hub-routes.ts");
const hubPage = read("src/app/(app)/exam-hubs/[id]/page.tsx");
const hubListPage = read("src/app/(app)/exam-hubs/page.tsx");
const dashboard = read("src/app/(app)/dashboard/page.tsx");
const examVocabulary = read("src/app/(app)/exam-vocabulary/page.tsx");

// The timed-start handler block, from its route line to its closing "}}),".
function handlerBlock(source: string, path: string) {
  const start = source.indexOf(`path: "${path}"`);
  expect(start).toBeGreaterThan(-1);
  const end = source.indexOf("  }}),", start);
  expect(end).toBeGreaterThan(start);
  return source.slice(start, end);
}

describe("Task 1 — timed-start must not reference questions without joining it", () => {
  it("selects the question id from the membership row, not from questions", () => {
    const block = handlerBlock(routes, "/exam-hubs/:id/timed-start");
    expect(block).toContain("questionBankMemberships.questionId");
    expect(block).not.toContain("questions.id");
  });

  it("looks the questions up BEFORE logging the start (no phantom started row)", () => {
    const block = handlerBlock(routes, "/exam-hubs/:id/timed-start");
    const lookup = block.indexOf("questionBankMemberships.questionId");
    const insert = block.indexOf("db.insert(examHubUsageLogs)");
    expect(lookup).toBeGreaterThan(-1);
    expect(insert).toBeGreaterThan(-1);
    expect(lookup).toBeLessThan(insert);
  });

  it("still records an appearance per bank question and returns the session", () => {
    const block = handlerBlock(routes, "/exam-hubs/:id/timed-start");
    expect(block).toContain("recordQuestionAppearance(question.id)");
    expect(block).toContain("sessionId");
    expect(block).toContain("timeLimitSeconds");
  });
});

describe("Task 2 — no vocabulary on the exam hub", () => {
  it("hub detail page has no vocabulary UI", () => {
    for (const banned of [
      "尚未發布單字",
      "記憶卡模式",
      "自我測驗",
      "word-progress",
      "MemoryCard",
      "正式範圍",
      "allowVocabulary",
      "allowSelfQuiz",
    ]) {
      expect(hubPage).not.toContain(banned);
    }
    // No word-quiz submit route either (timed-attempt is the timed exam).
    expect(hubPage).not.toContain("`/exam-hubs/${params.id}/attempt`");
    expect(hubPage).not.toContain("type Word =");
  });

  it("hub detail page keeps the timed exam only", () => {
    expect(hubPage).toContain("開始限時段考");
    expect(hubPage).toContain("timed-start");
    expect(hubPage).toContain("timed-attempt");
    expect(hubPage).toContain("限時段考結果");
    expect(hubPage).toContain("useApi<{ hub: HubControls }>");
  });

  it("hub list page is removed and redirects to 題庫大雜燴 (Wei 2026-12-14)", () => {
    expect(hubListPage).not.toContain("查看本次段考單字");
    expect(hubListPage).toContain('redirect("/question-bank")');
  });

  it("student word routes are gone from the server", () => {
    expect(routes).not.toContain('path: "/exam-hubs/:id/word-progress"');
    expect(routes).not.toContain('path: "/exam-hubs/:id/attempt"');
    // Timed routes stay.
    expect(routes).toContain('path: "/exam-hubs/:id/timed-start"');
    expect(routes).toContain('path: "/exam-hubs/:id/timed-attempt"');
    expect(routes).toContain('path: "/exam-hubs/:id/questions"');
  });

  it("GET /exam-hubs/:id returns the hub only (no words fetch)", () => {
    const block = handlerBlock(routes, "/exam-hubs/:id");
    expect(block).toContain("return { hub };");
    expect(block).not.toContain("examHubWords");
    expect(block).not.toContain("examHubWordProgress");
  });

  it("standalone 單字區 is untouched (not over-deleted)", () => {
    expect(examVocabulary).toContain("ExamVocabularyFlashcard");
    expect(dashboard).toContain("單字總匯三明治");
  });
});
