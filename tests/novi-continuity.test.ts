import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import {
  detectNoviOutputIntent,
  enforceNoviOutputIntent,
  isFollowUpReference,
  resolveEffectiveUserText,
} from "@/lib/novi-output-intent";
import { buildConversationHistoryPart, NOVI_CONTINUITY_RULE } from "@/server/ai-chat-rules";

const artifact = {
  type: "create_artifact",
  payload: { kind: "handwritten_note", title: "重點", body: "## WordBank 單字區\n· apple：蘋果" },
  preview: "生成重點圖片",
};

describe("novi continuity: follow-up reference detection", () => {
  it("recognises continuation / reference / affirmation / edit phrases", () => {
    for (const text of ["繼續", "接著講", "那個", "剛剛的", "好", "要", "就這樣", "換塗鴉風", "那個再加易混淆", "第 2 頁", "第2個"]) {
      expect(isFollowUpReference(text), text).toBe(true);
    }
  });

  it("does not treat a brand-new topic as a follow-up", () => {
    expect(isFollowUpReference("幫我解釋現在完成式和過去式的差別，並給三個例句")).toBe(false);
    expect(isFollowUpReference("")).toBe(false);
  });
});

describe("novi continuity: effective intent inherits the previous turn", () => {
  it("「好」 answering Novi's image offer keeps the artifact (was stripped before)", () => {
    const out = enforceNoviOutputIntent({
      userText: "好",
      reply: "好，我先列出來給你確認，你同意我再生成。",
      action: artifact,
      previousUserText: "分析這篇文章的重點單字",
      previousAssistantText: "重點如下……需要我把重點做成分區圖片嗎？",
    });
    expect(out.action?.type).toBe("create_artifact");
    expect(out.intent.wantsArtifact).toBe(true);
    expect(out.intent.wantsImage).toBe(true);
  });

  it("「那個再加易混淆」 inherits the previous image request", () => {
    const out = enforceNoviOutputIntent({
      userText: "那個再加易混淆",
      reply: "好，我先列出來給你確認，你同意我再生成。",
      action: artifact,
      previousUserText: "把這篇文章重點挑10個單字做成一張圖片",
      previousAssistantText: "好，我先列出來給你確認，你同意我再生成。",
    });
    expect(out.action?.type).toBe("create_artifact");
    expect(out.intent.wantsImage).toBe(true);
  });

  it("new style in the follow-up wins over the previous style", () => {
    const effective = resolveEffectiveUserText({
      current: "換塗鴉風再做一張",
      previousUserText: "挑10個單字用手寫風格生成圖片",
      previousAssistantText: "好，我先列出來給你確認，你同意我再生成。",
    });
    expect(detectNoviOutputIntent(effective).style.ids[0]).toBe("doodle");
  });

  it("「繼續」 inherits a full-article translation request for output sizing", () => {
    const effective = resolveEffectiveUserText({
      current: "繼續",
      previousUserText: `翻譯整篇文章：${"The quick brown fox. ".repeat(60)}`,
      previousAssistantText: "（提醒：本次回覆因字數上限被截斷，請說「繼續」讓我寫完）",
    });
    expect(effective).toContain("翻譯整篇文章");
    expect(detectNoviOutputIntent(effective).wantsTranslation).toBe(true);
  });

  it("explicit decline / text-only in the follow-up overrides inheritance", () => {
    const declined = enforceNoviOutputIntent({
      userText: "不要了",
      reply: "好，不生成。",
      action: artifact,
      previousUserText: "把重點做成一張圖片",
      previousAssistantText: "需要我把重點做成分區圖片嗎？",
    });
    expect(declined.action).toBeNull();
    expect(
      resolveEffectiveUserText({
        current: "那個只要文字就好",
        previousUserText: "把重點做成一張圖片",
        previousAssistantText: "好，我先列出來給你確認，你同意我再生成。",
      }),
    ).toBe("那個只要文字就好");
  });

  it("a pure reference question does not inherit artifact intent", () => {
    const out = enforceNoviOutputIntent({
      userText: "那個單字什麼意思",
      reply: "那個單字是……",
      action: artifact,
      previousUserText: "把重點做成一張圖片",
      previousAssistantText: "好，我先列出來給你確認，你同意我再生成。",
    });
    expect(out.action).toBeNull();
  });

  it("without previous turns, behaviour is unchanged", () => {
    const out = enforceNoviOutputIntent({ userText: "好", reply: "好", action: artifact });
    expect(out.action).toBeNull();
  });
});

describe("novi continuity: conversation history block", () => {
  it("labels speakers, marks the current message, and drops the self-intro", () => {
    const part = buildConversationHistoryPart(
      [
        { role: "assistant", content: "INTRO" },
        { role: "user", content: "分析這篇文章" },
        { role: "assistant", content: "重點是……" },
        { role: "user", content: "繼續" },
      ],
      { selfIntro: "INTRO" },
    );
    expect(part).not.toContain("INTRO");
    expect(part).toContain("〔學生〕\n分析這篇文章");
    expect(part).toContain("〔Novi〕\n重點是……");
    expect(part).toContain("〔學生・本次訊息〕\n繼續");
  });

  it("includes the previous artifact action content so 「那個」 has a referent", () => {
    const part = buildConversationHistoryPart([
      { role: "user", content: "挑10個單字做成圖片" },
      {
        role: "assistant",
        content: "好，我先列出來給你確認，你同意我再生成。",
        action: { type: "create_artifact", payload: { kind: "handwritten_note", title: "Unit 10 單字", body: "· apple：蘋果（例句：I eat an apple.）" }, preview: "生成圖片" },
        actionStatus: "applied",
      },
      { role: "user", content: "那個再加易混淆" },
    ]);
    expect(part).toContain("create_artifact「Unit 10 單字」");
    expect(part).toContain("已執行");
    expect(part).toContain("apple：蘋果");
  });

  it("keeps topic head and latest tail of a long article instead of an orphan slice", () => {
    const article = `TOPIC-ANCHOR ${"x".repeat(6000)} ARTICLE-END`;
    const part = buildConversationHistoryPart([
      { role: "user", content: article },
      { role: "assistant", content: `重點整理 ${"y".repeat(3000)}` },
      { role: "user", content: "那個做成圖片" },
    ]);
    expect(part).toContain("TOPIC-ANCHOR");
    expect(part).toContain("ARTICLE-END");
    expect(part).toContain("中間省略");
    expect(part.length).toBeLessThanOrEqual(10000);
    expect(part).toContain("〔學生・本次訊息〕\n那個做成圖片");
  });

  it("omits oldest messages with an explicit marker when over budget, keeping the last two", () => {
    const messages = Array.from({ length: 20 }, (_, i) => ({
      role: i % 2 ? "assistant" : "user",
      content: `msg-${i} ${"z".repeat(900)}`,
    }));
    messages.push({ role: "user", content: "繼續剛剛的" });
    const part = buildConversationHistoryPart(messages, { maxChars: 4000 });
    expect(part.length).toBeLessThanOrEqual(4000);
    expect(part).toContain("繼續剛剛的");
    expect(part).toContain("msg-19");
  });
});

describe("novi continuity: wiring", () => {
  const aiRoutes = readFileSync("src/server/routes/ai-routes.ts", "utf8");

  it("system prompt carries the continuity rule and history is no longer slice(-3500)", () => {
    expect(NOVI_CONTINUITY_RULE).toContain("不要反問");
    expect(aiRoutes).toContain("NOVI_CONTINUITY_RULE");
    expect(aiRoutes).toContain("buildConversationHistoryPart(history");
    expect(aiRoutes).not.toContain("slice(-3500)");
  });

  it("history query loads 20 messages including action payloads", () => {
    expect(aiRoutes).toContain("action: aiMessages.action, actionStatus: aiMessages.actionStatus");
    expect(aiRoutes).toContain(".limit(NOVI_HISTORY_MAX_MESSAGES)");
  });

  it("intent, zones, artifact rules and output cap use the effective follow-up text", () => {
    expect(aiRoutes).toContain("detectNoviZones(effectiveUserText)");
    expect(aiRoutes).toContain("artifactBodyRules(effectiveUserText)");
    expect(aiRoutes).toContain("chatReplyMaxOutputTokens(effectiveUserText)");
    expect(aiRoutes).toContain("previousUserText, previousAssistantText");
  });
});
