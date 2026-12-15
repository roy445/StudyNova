import React from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { ArtifactImageCard, ArtifactPreviewText, getArtifactView } from "@/components/ArtifactResult";

describe("ArtifactPreviewText (Wei 2026-12-13: highlighter on the generated content)", () => {
  it("renders ==...== as a real highlighter instead of literal markers", () => {
    const html = renderToStaticMarkup(
      React.createElement(ArtifactPreviewText, {
        text: "## 單字與片語 Wordbank\n==politics==: 政治 (例句：==It's not polite to talk about politics with people you don't know well.==)\n## 易混淆\n==polite== 是形容詞「有禮貌的」",
      }),
    );
    expect(html).not.toContain("==");
    expect(html).not.toContain("##");
    expect(html).toContain("<mark");
    expect(html).toContain("fff3a6"); // 標準螢光黃
    expect(html).toContain("politics");
    expect(html).toContain("polite");
  });

  it("keeps a lone == in a formula as plain text", () => {
    const html = renderToStaticMarkup(
      React.createElement(ArtifactPreviewText, { text: "x == 2 時成立" }),
    );
    expect(html).toContain("x == 2 時成立");
    expect(html).not.toContain("<mark");
  });

  it("renders **bold** without printing the markers", () => {
    const html = renderToStaticMarkup(
      React.createElement(ArtifactPreviewText, { text: "重點是 **politics** 這個字" }),
    );
    expect(html).toContain("<strong");
    expect(html).not.toContain("**");
  });
});

describe("ArtifactImageCard (Wei 2026-12-13: show the image, tap it to preview)", () => {
  it("shows the image directly, tap opens preview not share", () => {
    const html = renderToStaticMarkup(
      React.createElement(ArtifactImageCard, {
        imageUrl: "/api/files/abc",
        filename: "politics.png",
        title: "politics 單字圖片卡",
        onShare: () => {},
      }),
    );
    expect(html).toContain('<img src="/api/files/abc"');
    expect(html).toContain("點一下圖片預覽");
    expect(html).toContain("<button");
    expect(html).not.toContain("開啟／下載");
  });
});

describe("getArtifactView", () => {
  it("treats a png artifact as an image and a pdf as a file", () => {
    const img = getArtifactView({
      artifact: { kind: "handwritten_note", metadata: { mimeType: "image/png", filename: "politics.png" } },
      downloadable: true,
      openUrl: "/api/files/abc",
    });
    expect(img.isImage).toBe(true);
    expect(img.filename).toBe("politics.png");
    const pdf = getArtifactView({
      artifact: { kind: "pdf", metadata: { mimeType: "application/pdf", filename: "x.pdf" } },
      downloadable: true,
      openUrl: "/api/files/def",
    });
    expect(pdf.isImage).toBe(false);
  });

  it("falls back to the requested kind when metadata is missing; own artifact stays downloadable even when old payload says downloadable:false (Wei 2026-12-15: PDF preview was blocked though no permission lock was set)", () => {
    const view = getArtifactView({
      kind: "mind_map",
      downloadable: false,
      openUrl: "/api/files/abc",
    });
    expect(view.isImage).toBe(true);
    expect(view.downloadable).toBe(true);
    expect(view).not.toHaveProperty("studyCenterUrl"); // Wei 2026-12-15: no 前往學習中心預覽 card
  });
});
