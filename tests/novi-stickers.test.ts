import React from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { HandwrittenNote, NoviSticker, type NoviStickerKind } from "@/components/NoviStickers";

const KINDS: NoviStickerKind[] = ["hello", "thinking", "great", "cheer", "confused", "night"];

describe("NoviStickers", () => {
  it("renders all six expressions as valid SVG with an accessible label", () => {
    for (const kind of KINDS) {
      const html = renderToStaticMarkup(React.createElement(NoviSticker, { kind, size: 72 }));
      expect(html).toContain("<svg");
      expect(html).toContain("Novi");
      expect(html).toContain("viewBox=\"0 0 120 120\"");
    }
  });

  it("renders the handwritten note with the handwriting font stack", () => {
    const html = renderToStaticMarkup(React.createElement(HandwrittenNote, null, "嗨，我是 Novi！"));
    expect(html).toContain("嗨，我是 Novi！");
    expect(html).toContain("Ma Shan Zheng");
  });
});
