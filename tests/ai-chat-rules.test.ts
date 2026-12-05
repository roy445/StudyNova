import { describe, expect, it } from "vitest";
import {
  CHAT_DEFAULT_MAX_OUTPUT_TOKENS,
  CHAT_HIGHLIGHT_RULE,
  CHAT_TRANSLATION_MAX_OUTPUT_TOKENS,
  CHAT_TRANSLATION_RULE,
  chatReplyMaxOutputTokens,
  isLongFormChatRequest,
  isTranslationRequest,
  needsLongTranslationOutput,
} from "@/server/ai-chat-rules";

describe("ai-chat-rules: translation detection", () => {
  it("detects explicit full-article translation requests", () => {
    expect(isTranslationRequest("請把整篇文章翻譯成中文")).toBe(true);
    expect(isTranslationRequest("幫我翻譯這段英文")).toBe(true);
    expect(isTranslationRequest("Please translate this article into Chinese.")).toBe(true);
    expect(isTranslationRequest("把這篇翻成英文")).toBe(true);
  });

  it("does not treat ordinary study questions as translation", () => {
    expect(isTranslationRequest("這題數學怎麼算？")).toBe(false);
    expect(isTranslationRequest("請解釋光合作用")).toBe(false);
    expect(isTranslationRequest("幫我整理這課的重點")).toBe(false);
  });

  it("treats whole-article requests as long-form", () => {
    expect(needsLongTranslationOutput("請把整篇文章翻譯成中文")).toBe(true);
    expect(needsLongTranslationOutput("幫我翻譯全文")).toBe(true);
    expect(needsLongTranslationOutput("translate the whole article")).toBe(true);
  });

  it("treats a long pasted passage as long-form even without 整篇", () => {
    expect(needsLongTranslationOutput(`請翻譯：${"The quick brown fox jumps over the lazy dog. ".repeat(30)}`)).toBe(true);
  });

  it("keeps short sentence translation at the normal cap", () => {
    expect(needsLongTranslationOutput("這句話怎麼翻譯？")).toBe(false);
    expect(needsLongTranslationOutput("請翻譯這句：Hello, world.")).toBe(false);
  });
});

describe("ai-chat-rules: output token cap", () => {
  it("raises the cap for full-article translation so it is not cut mid-way", () => {
    expect(chatReplyMaxOutputTokens("請把整篇文章翻譯成中文")).toBe(CHAT_TRANSLATION_MAX_OUTPUT_TOKENS);
    expect(CHAT_TRANSLATION_MAX_OUTPUT_TOKENS).toBeGreaterThan(CHAT_DEFAULT_MAX_OUTPUT_TOKENS);
    expect(isLongFormChatRequest("請把整篇文章翻譯成中文")).toBe(true);
  });

  it("keeps the default cap for ordinary chat", () => {
    expect(chatReplyMaxOutputTokens("這題數學怎麼算？")).toBe(CHAT_DEFAULT_MAX_OUTPUT_TOKENS);
    expect(isLongFormChatRequest("這題數學怎麼算？")).toBe(false);
  });
});

describe("ai-chat-rules: prompt wording", () => {
  it("translation rule forbids preamble, summary, commentary and splitting", () => {
    expect(CHAT_TRANSLATION_RULE).toContain("完整譯文");
    expect(CHAT_TRANSLATION_RULE).toContain("不要加任何前言、摘要、解說");
    expect(CHAT_TRANSLATION_RULE).toContain("一句都不能漏");
    expect(CHAT_TRANSLATION_RULE).toContain("未完待續");
  });

  it("highlight rule caps bold at two short terms and forbids whole sentences", () => {
    expect(CHAT_HIGHLIGHT_RULE).toContain("最多 2 個");
    expect(CHAT_HIGHLIGHT_RULE).toContain("不能是整句或整段");
    expect(CHAT_HIGHLIGHT_RULE).toContain("完全不要用粗體");
  });
});
