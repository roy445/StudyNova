import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";
import { detectNoviOutputIntent, enforceNoviOutputIntent } from "@/lib/novi-output-intent";
import { renderNoteImagesFromBody } from "@/server/ai-artifact-render";

const artifact = { type: "create_artifact", payload: { kind: "handwritten_note", title: "t", body: "x" }, preview: "生成手寫重點" };

describe("Novi artifact consent/count (Wei 2026-12-15)", () => {
  it("does not force an artifact when user only asked to pick 10 words", () => {
    const out = enforceNoviOutputIntent({ userText: "高一英文第10單元隨機挑10個單字整理", reply: "好，我現在就做。", action: artifact });
    expect(out.action).toBeNull();
    expect(out.intent.requestedWordCount).toBe(10);
    expect(out.intent.wantsArtifact).toBe(false);
  });
  it("removes artifact when user says 不要了", () => {
    const out = enforceNoviOutputIntent({ userText: "不要了，不要生成圖片", reply: "好", action: artifact });
    expect(out.action).toBeNull();
    expect(out.reply).toContain("不生成");
  });
  it("explicit image request keeps artifact for consent and parses counts", () => {
    const intent = detectNoviOutputIntent("挑10個單字做成一張圖片");
    expect(intent.wantsArtifact).toBe(true);
    expect(intent.requestedWordCount).toBe(10);
    expect(intent.requestedImageCount).toBe(1);
    const out = enforceNoviOutputIntent({ userText: "挑10個單字做成一張圖片", reply: "x", action: artifact });
    expect(out.action?.type).toBe("create_artifact"); expect((out.action?.payload as any)?.style?.label).toBeTruthy();
    expect(out.reply).toContain("同意我再生成");
  });
  it("10 words render as exactly 1 image, word zone only", () => {
    const body = ["## WordBank 單字區", ...Array.from({length:14},(_,i)=>`· word${i+1}：中文${i+1}（例句：Use word${i+1} here.）`), "## Grammar Lab 文法區", "· 現在式：說明", "## 易混淆提醒", "· a：b"].join("\n");
    const { images, zones } = renderNoteImagesFromBody("10個單字", body, { maxPages: 1, wordLimit: 10, wordOnly: true });
    expect(images).toHaveLength(1);
    expect(zones).toHaveLength(1);
    expect(zones[0].items).toHaveLength(10);
  });
  it("clients never auto-execute artifacts and offer 同意生成／不要", () => {
    for (const f of ["src/app/(app)/ai/page.tsx", "src/components/NoviFloatingChat.tsx"]) {
      const s = readFileSync(f, "utf8");
      expect(s).not.toContain('action?.type === "create_artifact") await executeAction');
      expect(s).not.toContain('action?.type === "create_artifact") void executeAction');
      expect(s).toContain("同意生成");
      expect(s).toContain("rejectAction");
    }
  });
  it("PRO never gets watermark and click previews before share", () => {
    const wm = readFileSync("src/server/logo-watermark.ts", "utf8");
    expect(wm).toContain("if (isPro) return false");
    const card = readFileSync("src/components/ArtifactResult.tsx", "utf8");
    expect(card).toContain("點一下圖片預覽");
    expect(card).toContain("setPreviewOpen(true)");
    expect(card).not.toContain("onClick={() => onShare(imageUrl, filename)}\n      aria-label");
  });
});
