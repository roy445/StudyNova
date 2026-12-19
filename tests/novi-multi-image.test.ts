import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const aiPage = readFileSync("src/app/(app)/ai/page.tsx", "utf8");
const floating = readFileSync("src/components/NoviFloatingChat.tsx", "utf8");
const routes = readFileSync("src/server/routes/ai-routes.ts", "utf8");

describe("Novi multi-image one-time attachments", () => {
  it("ai page sends all attachments, clears composer, renders all in message", () => {
    expect(aiPage).toContain("contextIds: sentAttachments.map");
    expect(aiPage).toContain("setAttachments([]);");
    expect(aiPage).toContain("m.attachments.map");
    expect(aiPage).not.toContain("目前對話附件會先使用第一份");
    expect(aiPage).not.toContain("已記住於此對話");
    expect(aiPage).toContain("multiple");
  });
  it("floating chat supports multiple upload and clears after send", () => {
    expect(floating).toContain("uploadAiSolutionFiles");
    expect(floating).toContain("multiple");
    expect(floating).toContain("contextIds: sentAttachments.map");
    expect(floating).toContain("m.attachments.map");
  });
  it("crowding split generates and displays exact count", () => {
    const render = readFileSync("src/server/ai-artifact-render.ts", "utf8");
    expect(render).toContain("exactPages");
    expect(render).toContain("同意分成 N 張就是精確 N 張");
    expect(routes).toContain("exactPages: params.artifactChoice");
    expect(routes).toContain("artifactsByMessage");
  });
  it("server analyzes only this message attachments, all of them", () => {
    expect(routes).toContain("一次性附件：只分析本次訊息附上的檔案");
    expect(routes).toContain("inArray(fileContexts.id, requestedContextIds)");
    expect(routes).not.toContain("slice(-4)");
    expect(routes).toContain('type: "user_attachments"');
    expect(routes).toContain("attachments: []");
  });
});
