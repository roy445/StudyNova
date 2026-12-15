import { describe, expect, it } from "vitest";
import {
  artifactBodyRules,
  CHAT_DEFAULT_MAX_OUTPUT_TOKENS,
  CHAT_HIGHLIGHT_RULE,
  CHAT_TRANSLATION_MAX_OUTPUT_TOKENS,
  CHAT_TRANSLATION_RULE,
  chatReplyMaxOutputTokens,
  isDirectGenerateRequest,
  isHighlighterRequest,
  isImpatientRequest,
  isLongFormChatRequest,
  isTranslationArtifactRequest,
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

describe("ai-chat-rules: translation-to-artifact routing", () => {
  it("routes an explicit whole-article translation to a PDF to translation mode", () => {
    expect(isTranslationArtifactRequest("把整篇翻譯用PDF檔案")).toBe(true);
    expect(isTranslationArtifactRequest("幫我把這篇文章翻譯成 PDF")).toBe(true);
    expect(isTranslationArtifactRequest("把這篇翻成中文並做成檔案")).toBe(true);
  });

  it("does not treat a chat-only translation as an artifact request", () => {
    expect(isTranslationArtifactRequest("請把整篇文章翻譯成中文")).toBe(false);
    expect(isTranslationArtifactRequest("幫我翻譯這段英文")).toBe(false);
  });

  it("detects an explicit highlighter request", () => {
    expect(isHighlighterRequest("把重點單字和片語用螢光筆畫記")).toBe(true);
    expect(isHighlighterRequest("幫我用螢光筆標出重點")).toBe(true);
    expect(isHighlighterRequest("請用 highlight 標記關鍵字")).toBe(true);
  });

  it("does not treat an ordinary note request as a highlighter request", () => {
    expect(isHighlighterRequest("幫我整理這課的重點")).toBe(false);
    expect(isHighlighterRequest("把這篇翻成中文")).toBe(false);
  });

  it("translation mode puts the full translation in the body, not a summary", () => {
    const rules = artifactBodyRules("把整篇翻譯用PDF檔案，並且把重點單字用螢光筆畫記");
    expect(rules).toContain("完整譯文");
    expect(rules).toContain("不要寫摘要");
    expect(rules).toContain("不要寫重點整理");
    expect(rules).toContain("好，我先列出來給你確認");
    expect(rules).toContain("不要在 reply 裡重複譯文");
    expect(rules).toContain("加「翻譯」");
  });

  it("translation mode requires highlighter markers and lifts the max-2 limit", () => {
    const rules = artifactBodyRules("把整篇翻譯用PDF檔案，並且把重點單字用螢光筆畫記");
    expect(rules).toContain("==...==");
    expect(rules).toContain("不要只標 2 個");
    expect(rules).toContain("只管聊天回覆");
  });

  it("note mode keeps key points and treats the highlighter as standard, not opt-in", () => {
    const rules = artifactBodyRules("幫我把這課的重點做成 PDF");
    expect(rules).toContain("筆記模式");
    expect(rules).toContain("只放本次對話已確認的重點");
    // 2026-12-06 改版：螢光筆是標準配備，不用等學生開口；舊的「不要加 ==...==」規則已刪除。
    expect(rules).toContain("螢光筆畫記是標準配備");
    expect(rules).not.toContain("不要加 ==...== 螢光標記");
    expect(rules).toContain("好，我先列出來給你確認");
    expect(rules).not.toContain("完整譯文");
  });

  it("both modes require a Wordbank heading, grammar, confused notes and real examples", () => {
    for (const request of ["把整篇翻譯用PDF檔案", "幫我把這課的重點做成 PDF"]) {
      const rules = artifactBodyRules(request);
      expect(rules).toContain("單字與片語 Wordbank");
      expect(rules).toContain("文法結構");
      expect(rules).toContain("易混淆");
      expect(rules).toContain("絕對不可以用「待補」當例句");
      expect(rules).toContain("先同意才生成");
      expect(rules).toContain("先問清楚");
      expect(rules).toContain("直接生成");
    }
  });

  it("both modes forbid merging two articles and require source sentences", () => {
    for (const request of ["把整篇翻譯用PDF檔案", "幫我把這課的重點做成 PDF"]) {
      const rules = artifactBodyRules(request);
      expect(rules).toContain("不要把兩個不同主題併成一篇");
      expect(rules).toContain("先在 reply 問清楚");
      expect(rules).toContain("出處例句");
      // 數字標準：原文有適用對象要註明，沒有就不要列；絕對不准寫「待補」。
      expect(rules).toContain("絕對不可以寫「待補」");
      expect(rules).not.toContain("不知道就寫");
      expect(rules).toContain("不要把數字當成通用標準");
    }
  });
});

describe("ai-chat-rules: direct-generate and impatience detection", () => {
  it("treats an explicit 直接生成 as a go-ahead", () => {
    expect(isDirectGenerateRequest("直接生成")).toBe(true);
    expect(isDirectGenerateRequest("就這樣做吧")).toBe(true);
    expect(isDirectGenerateRequest("開始做")).toBe(true);
  });

  it("does not treat an ordinary request as a direct-generate signal", () => {
    expect(isDirectGenerateRequest("幫我整理這課的重點")).toBe(false);
    expect(isDirectGenerateRequest("請把整篇文章翻譯成中文")).toBe(false);
  });

  it("treats 催促 and 隨便 as impatience, so the AI stops asking and generates", () => {
    expect(isImpatientRequest("快點啦")).toBe(true);
    expect(isImpatientRequest("隨便，你自己決定")).toBe(true);
    expect(isImpatientRequest("不要再問了")).toBe(true);
  });

  it("does not treat a polite request as impatience", () => {
    expect(isImpatientRequest("請幫我整理重點")).toBe(false);
    expect(isImpatientRequest("可以先問我嗎？")).toBe(false);
  });
});

describe("novi-sticker-catalog: artifact stickers are off for now (2026-12-14)", () => {
  it("parses sticker kinds, dedups, drops invalid ones and caps at 2", async () => {
    const { parseStickerKinds, isNoviStickerKind } = await import("@/server/novi-sticker-catalog");
    expect(parseStickerKinds(["hello", "great", "hello", "nope"])).toEqual(["hello", "great"]);
    expect(parseStickerKinds(["hello", "great", "night"])).toEqual(["hello", "great"]);
    expect(parseStickerKinds(undefined)).toEqual([]);
    // 只接受陣列：AI 的 payload 本來就是陣列（zod 驗證過），單一字串不算。
    expect(parseStickerKinds("hello")).toEqual([]);
    expect(isNoviStickerKind("hello")).toBe(true);
    expect(isNoviStickerKind("robot")).toBe(false);
  });

  it("artifact stickers are disabled and sticker markup is stripped from the body", async () => {
    const { ARTIFACT_STICKERS_ENABLED, stripArtifactStickerMarkup } = await import("@/server/novi-sticker-catalog");
    expect(ARTIFACT_STICKERS_ENABLED).toBe(false);
    expect(stripArtifactStickerMarkup("重點整理 [貼圖:hello] 繼續")).toBe("重點整理  繼續");
    expect(stripArtifactStickerMarkup("【貼圖：great】\n內文")).not.toContain("貼圖");
    const rules = artifactBodyRules("幫我把這課的重點做成 PDF");
    expect(rules).toContain("不要放貼圖");
    expect(rules).not.toContain("stickers 欄位");
  });

  it("has exactly the 6 pre-made Stellar sticker kinds", async () => {
    const { NOVI_STICKER_CATALOG } = await import("@/server/novi-sticker-catalog");
    expect(Object.keys(NOVI_STICKER_CATALOG).sort()).toEqual(
      ["cheer", "confused", "great", "hello", "night", "thinking"],
    );
  });
});

describe("ai artifact failure message is plain Chinese (2026-12-14 SN-AI-6020)", () => {
  it("keeps code/requestId for support but no stage/table jargon in the hint", async () => {
    const { fail } = await import("@/server/errors");
    const err = fail("AI_ARTIFACT_WRITE_FAILED", { details: { kind: "pdf" } });
    expect(err.code).toBe("SN-AI-6020");
    expect(err.message).toContain("AI 產物建立失敗");
    expect(err.hint).not.toMatch(/stage|table|資料表|ai_artifacts/);
    expect(JSON.stringify(err.details)).not.toMatch(/stage|table|cause/);
  });
});
