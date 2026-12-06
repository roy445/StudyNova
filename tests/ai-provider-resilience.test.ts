import { describe, expect, it } from "vitest";
import { categorizeProviderResponse, extractOpenAiCompatibleText, isProviderCooling, providerRetryDelayMs, shouldProbeTransientCooldowns } from "../src/server/ai";
import { draftQualityGate } from "../src/server/exam-prep-draft-analysis";

const draft = {
  subject: "英文",
  type: "single",
  stem: "Choose the correct answer.",
  options: ["A", "B", "C", "D"],
  answer: ["B"],
  explanation: "",
};

describe("AI provider resilience", () => {
  it("classifies timeout, rate limit, and gateway failures separately", () => {
    expect(categorizeProviderResponse(429, "too many requests")).toBe("rate_limited");
    expect(categorizeProviderResponse(429, "quota exceeded")).toBe("quota_exhausted");
    expect(categorizeProviderResponse(502, "bad gateway")).toBe("bad_gateway");
    expect(categorizeProviderResponse(503, "temporarily unavailable")).toBe("service_unavailable");
    expect(categorizeProviderResponse(504, "gateway timeout")).toBe("gateway_timeout");
  });

  it("uses bounded exponential backoff with jitter", () => {
    expect(providerRetryDelayMs(0, () => 0)).toBe(263);
    expect(providerRetryDelayMs(1, () => 1)).toBe(875);
    expect(providerRetryDelayMs(20, () => 0.5)).toBe(4000);
  });

  it("probes transient cooldowns but never bypasses quota cooldowns", () => {
    const now = new Date("2026-12-05T10:00:00.000Z");
    expect(shouldProbeTransientCooldowns([
      { enabled: true, cooldownUntil: new Date("2026-12-05T10:01:00.000Z"), lastFailureCategory: "timeout" },
      { enabled: true, cooldownUntil: new Date("2026-12-05T10:02:00.000Z"), lastFailureCategory: "service_unavailable" },
    ], now)).toBe(true);
    expect(shouldProbeTransientCooldowns([
      { enabled: true, cooldownUntil: new Date("2026-12-05T10:01:00.000Z"), lastFailureCategory: "quota_exhausted" },
      { enabled: true, cooldownUntil: new Date("2026-12-05T10:02:00.000Z"), lastFailureCategory: "timeout" },
    ], now)).toBe(false);
  });

  it("keeps the fallback contract strict when a generated answer is incomplete", () => {
    const result = draftQualityGate(draft, {
      understanding: "這題要判斷句子的正確用法。",
      verifiedAnswer: ["B"],
      approach: "逐一檢查每個選項的文法與語意。",
      detailedExplanation: "B 符合題幹要求，其他選項在語意或文法上不符合。",
      optionAnalysis: [{ option: "B", reason: "符合題意。" }],
      coreConcept: "英文句型與語意判斷。",
      commonErrors: ["只看單字而忽略句意。"],
      memoryTip: "先讀完整句子再判斷。",
    });
    expect(result.passed).toBe(false);
    expect(result.failed).toContain("hasOptionAnalysis");
    expect(result.answerConflict).toBe(false);
  });
});

describe("stale provider cooldown display", () => {
  const now = new Date("2026-12-06T09:35:00+08:00");
  it("reads an expired cooldown as available, not cooling", () => {
    expect(isProviderCooling(null, now)).toBe(false);
    expect(isProviderCooling(undefined, now)).toBe(false);
    // A 2-minute transient cooldown set on 12/5 must not read as cooling on 12/6.
    expect(isProviderCooling(new Date("2026-12-05T15:00:00+08:00"), now)).toBe(false);
    expect(isProviderCooling("2026-12-05T15:00:00+08:00", now)).toBe(false);
  });
  it("still reads a future cooldown as cooling", () => {
    expect(isProviderCooling(new Date("2026-12-06T09:37:00+08:00"), now)).toBe(true);
  });
});

describe("OpenAI-compatible empty completion", () => {
  it("returns plain content when present", () => {
    expect(extractOpenAiCompatibleText({ choices: [{ message: { content: "  hello  " }, finish_reason: "stop" }] })).toEqual({ text: "hello", truncated: false });
  });
  it("marks a length stop as truncated", () => {
    expect(extractOpenAiCompatibleText({ choices: [{ message: { content: "partial" }, finish_reason: "length" }] })).toEqual({ text: "partial", truncated: true });
  });
  it("falls back to reasoning_content when content is empty (reasoning model used up max_tokens thinking)", () => {
    expect(extractOpenAiCompatibleText({
      choices: [{ message: { content: "", reasoning_content: "The user wants the exact reply." }, finish_reason: "length" }],
    })).toEqual({ text: "The user wants the exact reply.", truncated: true });
  });
  it("throws a diagnostic error — not a bare empty completion — when nothing is usable", () => {
    expect(() => extractOpenAiCompatibleText({
      choices: [{ message: { content: "" }, finish_reason: "length" }],
    })).toThrow(/empty completion \(finish_reason=length, choices=1, reasoning=0 chars, errorField=no\)/);
    expect(() => extractOpenAiCompatibleText({ choices: [] })).toThrow(/choices=0/);
    expect(() => extractOpenAiCompatibleText({ choices: [{ message: { content: "" }, finish_reason: "content_filter" }], error: { message: "blocked" } })).toThrow(/finish_reason=content_filter.*errorField=yes/);
  });
});
