import { describe, expect, it } from "vitest";
import sharp from "sharp";
import {
  detectNoviOutputIntent,
  enforceNoviOutputIntent,
  shouldShowArtifactPreview,
} from "@/lib/novi-output-intent";
import { artifactBodyRules } from "@/server/ai-chat-rules";
import { parseArtifactImageZones } from "@/server/artifact-image-zones";
import {
  NOTE_IMAGE_MIN_BODY_FONT,
  NOTE_IMAGE_WIDTH,
  renderNoteImagesFromBody,
  renderZonedNoteImages,
} from "@/server/ai-artifact-render";
import { getArtifactView } from "@/components/ArtifactResult";

const ARTICLE_BODY = [
  "## 英文文章重點筆記",
  "## 翻譯摘要",
  "文章探討英國年輕人失業與 Neet 現象，並介紹男性體能檢測標準。",
  "## 單字與片語 Wordbank",
  "· ==specific==：具體的；特定的（例句：Galpin's standards are useful because they're specific.）",
  "· ==jobless==：失業的（例句：One in six jobless under-25s say there's no point working.）",
  "· ==numerous==：許多的；大量的（例句：Numerous young people are jobless.）",
  "· ==disclosure==：揭露；披露（例句：The disclosure surprised readers.）",
  "· ==under-25s==：25 歲以下的人（例句：Jobless under-25s say there is no point working.）",
  "## Phrase Vault 片語寶庫",
  "· ==resulting in==：導致；造成（例句：It is resulting in more jobless young people.）",
  "· ==standards useful for training==：對訓練有用的標準（例句：They are standards useful for training.）",
  "## 文法結構",
  "· 現在分詞作形容詞：resulting in... 表結果。",
  "· 形容詞片語作後位修飾：standards useful for training。",
  "## 易混淆",
  "· ==affect== 是動詞（影響），==effect== 是名詞（效果）。",
  "## 檢測標準（男性）",
  "· Front Plank：目標 60 秒",
].join("\n");

describe("Novi output intent (Wei 2026-12-14: image only means image only)", () => {
  it("detects the intent matrix", () => {
    expect(detectNoviOutputIntent("幫我生成圖片").kind).toBe("image_only");
    expect(detectNoviOutputIntent("把這篇文章做成圖片就好").kind).toBe("image_only");
    expect(detectNoviOutputIntent("只要文字，不要圖片").kind).toBe("text_only");
    expect(detectNoviOutputIntent("圖片和文字都要").kind).toBe("image_and_text");
    expect(detectNoviOutputIntent("把翻譯做成 PDF").kind).toBe("pdf");
    expect(detectNoviOutputIntent("整理成筆記").kind).toBe("note");
    expect(detectNoviOutputIntent("分析這篇文章的重點").kind).toBe("unspecified");
    expect(detectNoviOutputIntent("分析這篇文章的重點").articleAnalysis).toBe(true);
  });

  it("image-only reply is forced to one short line even if the model dumps text", () => {
    const enforced = enforceNoviOutputIntent({
      userText: "生成圖片",
      reply: "英文文章重點筆記\n翻譯摘要：文章探討英國年輕人失業……\n重點單字：specific、jobless……",
      action: { type: "create_artifact", payload: { kind: "handwritten_note", body: ARTICLE_BODY } },
    });
    expect(enforced.reply).toBe("好，我先列出來給你確認，你同意我再生成。");
    expect(enforced.action?.type).toBe("create_artifact");
  });

  it("text-only strips a偷做 artifact action", () => {
    const enforced = enforceNoviOutputIntent({
      userText: "只要文字就好",
      reply: "好，我先列出來給你確認，你同意我再生成。",
      action: { type: "create_artifact", payload: { kind: "handwritten_note", body: ARTICLE_BODY } },
    });
    expect(enforced.action).toBeNull();
  });

  it("unspecified article analysis offers an image instead of dumping both", () => {
    const enforced = enforceNoviOutputIntent({
      userText: "分析這篇文章的重點",
      reply: "重點單字有 specific、jobless；文法是 resulting in。",
      action: { type: "create_artifact", payload: { kind: "handwritten_note", body: ARTICLE_BODY } },
    });
    expect(enforced.action).toBeNull();
    expect(enforced.reply).toContain("需要我把重點做成分區圖片嗎？");
  });

  it("image results never show a duplicate text preview in chat", () => {
    expect(shouldShowArtifactPreview({ isImage: true, intent: "image_only", preview: ARTICLE_BODY })).toBe(false);
    expect(shouldShowArtifactPreview({ isImage: true, intent: "image_and_text", preview: ARTICLE_BODY })).toBe(false);
    expect(shouldShowArtifactPreview({ isImage: false, intent: "pdf", preview: "譯文預覽" })).toBe(true);
    const view = getArtifactView({
      artifact: { kind: "handwritten_note", metadata: { mimeType: "image/png", filename: "x.png" } },
      images: [
        { openUrl: "/api/files/a", filename: "x-1.png", title: "重點（1/2）" },
        { openUrl: "/api/files/b", filename: "x-2.png", title: "重點（2/2）" },
      ],
      outputIntent: "image_only",
      preview: ARTICLE_BODY,
      downloadable: true,
      openUrl: "/api/files/a",
    });
    expect(view.images).toHaveLength(2);
    expect(view.showPreview).toBe(false);
  });

  it("prompt rules carry intent and zone instructions", () => {
    const rules = artifactBodyRules("把這篇文章生成圖片");
    expect(rules).toContain("圖片-only");
    expect(rules).toContain("WordBank 單字區");
    expect(rules).toContain("Phrase Vault 片語寶庫");
    expect(rules).toContain("不要放全文翻譯");
    expect(artifactBodyRules("只要文字")).toContain("文字-only");
  });
});

describe("zoned article image content", () => {
  it("splits WordBank / Phrase Vault / Grammar Lab / 易混淆 with distinct colours", () => {
    const zones = parseArtifactImageZones(ARTICLE_BODY);
    expect(zones.map((zone) => zone.kind)).toEqual(["wordbank", "phrase", "grammar", "confused"]);
    expect(zones.map((zone) => zone.title)).toEqual(["WordBank", "Phrase Vault", "Grammar Lab", "易混淆提醒"]);
    expect(new Set(zones.map((zone) => zone.color)).size).toBe(4);
    expect(zones[0].items.map((item) => item.term)).toContain("specific");
    expect(zones[1].items.map((item) => item.term)).toContain("resulting in");
    expect(zones[2].items[0].term).toContain("現在分詞");
    expect(zones[3].items[0].detail).toContain("effect");
  });

  it("article image excludes summary, translation and numeric standards unless asked", () => {
    const zones = parseArtifactImageZones(ARTICLE_BODY);
    const allText = JSON.stringify(zones);
    expect(allText).not.toContain("翻譯摘要");
    expect(allText).not.toContain("Front Plank");
    expect(allText).not.toContain("60 秒");
    const withSummary = parseArtifactImageZones(ARTICLE_BODY, { includeSummary: true, includeStandards: true });
    expect(withSummary.some((zone) => zone.kind === "summary")).toBe(true);
  });

  it("renders a readable portrait zoned image with no stickers", async () => {
    const { images, zones, omittedCount } = renderNoteImagesFromBody("英文文章重點筆記", ARTICLE_BODY);
    expect(zones).toHaveLength(4);
    expect(omittedCount).toBe(0);
    expect(images).toHaveLength(1);
    const metadata = await sharp(images[0]).metadata();
    expect(metadata.width).toBe(NOTE_IMAGE_WIDTH);
    expect(metadata.height).toBeGreaterThanOrEqual(900);
    expect(metadata.height).toBeLessThanOrEqual(3600);
    expect(NOTE_IMAGE_MIN_BODY_FONT).toBeGreaterThanOrEqual(30);
  });

  it("paginates instead of shrinking text when content is long", async () => {
    const manyItems = Array.from({ length: 30 }, (_, index) => ({
      term: `word${index + 1}`,
      detail: `中文意思 ${index + 1}，這是一段夠長的詳細說明，讓每一項都佔據可讀的版面高度。`,
      example: `This is example sentence number ${index + 1} with word${index + 1} inside it.`,
    }));
    const { images } = renderZonedNoteImages("大量單字", [
      { kind: "wordbank", title: "WordBank", subtitle: "單字區", color: "#0E9F8A", softColor: "#EAF7F5", items: manyItems },
    ]);
    expect(images.length).toBeGreaterThan(1);
    for (const image of images) {
      const metadata = await sharp(image).metadata();
      expect(metadata.width).toBe(NOTE_IMAGE_WIDTH);
      expect(metadata.height).toBeLessThanOrEqual(2600);
    }
  });
});
