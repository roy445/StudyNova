import { describe, expect, it } from "vitest";
import { runCjkHealth } from "@/server/cjk-health";
import { assertCjkGlyphCoverage, assertCjkPdfGlyphCoverage, assertMathGlyphCoverage, embedCjkFont, findMissingCjkGlyphs, sanitizeTextForCjkPdf, validateCjkFont } from "@/server/cjk-font";
import { VISUAL_NOTE_ICONS } from "@/lib/visual-note-icons";

describe("StudyNova CJK output system", () => {
  it("ships a readable Traditional Chinese font with required glyphs", () => {
    const health = validateCjkFont();
    expect(health.readable).toBe(true);
    expect(health.valid).toBe(true);
    expect(health.missingGlyphs).toEqual([]);
    expect(health.family).toContain("Noto Sans CJK TC");
    expect(findMissingCjkGlyphs(VISUAL_NOTE_ICONS.join(""))).toEqual([]);
    expect(findMissingCjkGlyphs("國\n文\t字")).toEqual([]);
    expect(findMissingCjkGlyphs("💡")).toEqual(["💡"]);
    expect(() => assertCjkGlyphCoverage("💡", "圖片文字")).toThrow(/U\+1F4A1/);
  });

  it("replaces unsupported AI PDF glyphs without changing supported text", () => {
    const mathText = "H₂O、x²、a₃、log₂x、√、∑、∫、≤、≥、∞、ⁿ";
    const result = sanitizeTextForCjkPdf(`💡 本次重點：${mathText} ✅`);
    expect(result.text).toBe(`提示 本次重點：${mathText} 完成`);
    expect(result.replaced).toEqual([
      { from: "💡", to: "提示" },
      { from: "✅", to: "完成" },
    ]);
    expect(() => assertCjkPdfGlyphCoverage(result.text, "AI PDF")).not.toThrow();
    expect(() => assertMathGlyphCoverage(mathText, "AI PDF 數學格式")).not.toThrow();
    expect(result.text).not.toContain("H2O");
    expect(result.text).not.toContain("x2");
    expect(result.text).toContain("log₂x");
  });

  it("makes handwritten-note emoji safe for the CJK image renderer", () => {
    const result = sanitizeTextForCjkPdf("📖 閱讀重點 🔍 分析方法 💡 提示");
    expect(result.text).toBe("閱讀 閱讀重點 分析 分析方法 提示 提示");
    expect(result.replaced).toEqual([
      { from: "📖", to: "閱讀" },
      { from: "🔍", to: "分析" },
      { from: "💡", to: "提示" },
    ]);
    expect(() => assertCjkGlyphCoverage(result.text, "圖片文字")).not.toThrow();
  });

  it("embeds a valid HarfBuzz CJK subset, not the broken fontkit CFF subset", async () => {
    // Regression (2026-12-15): Chinese was blank in phone/browser PDF
    // viewers but fine in Edge, because @pdf-lib/fontkit subsetting the
    // CFF-flavoured NotoSansCJKTC font produces an invalid
    // CIDFontType0C stream that tolerant viewers paper over by
    // substituting a system font.
    const { PDFDict, PDFDocument, PDFName } = await import("pdf-lib");
    const pdf = await PDFDocument.create();
    const font = await embedCjkFont(pdf);
    const page = pdf.addPage([595, 842]);
    page.drawText("StudyNova 高中英文題庫", { x: 40, y: 780, size: 20, font });
    page.drawText("中文意思：熟悉的；常見的 之後生物政治噸織", { x: 40, y: 740, size: 16, font });
    // Digits after Latin letters go through a GSUB substitution; they must
    // survive the subset mapping too.
    page.drawText("afterward creature leap politics ton weave 123", { x: 40, y: 700, size: 14, font });
    const bytes = await pdf.save();
    // Subset, not the 14MB full font.
    expect(bytes.length).toBeLessThan(1_000_000);
    const reloaded = await PDFDocument.load(bytes);
    let descendantSubtype = "";
    let hasFontFile3OpenType = false;
    let hasCidToGidMap = false;
    for (const [, object] of reloaded.context.enumerateIndirectObjects()) {
      if (!(object instanceof PDFDict)) continue;
      const subtype = object.get(PDFName.of("Subtype"))?.toString();
      if (subtype === "/CIDFontType0") {
        descendantSubtype = subtype;
        const map = object.get(PDFName.of("CIDToGIDMap"));
        hasCidToGidMap = Boolean(map) && map?.toString() !== "/Identity";
        const descriptor = reloaded.context.lookup(object.get(PDFName.of("FontDescriptor")), PDFDict);
        expect(descriptor.get(PDFName.of("FontFile2"))).toBeUndefined();
        const streamRef = descriptor.get(PDFName.of("FontFile3"));
        const stream = streamRef ? reloaded.context.lookup(streamRef) : undefined;
        hasFontFile3OpenType = Boolean(
          stream && "dict" in stream && (stream as { dict: { get: (name: unknown) => { toString: () => string } | undefined } }).dict.get(PDFName.of("Subtype"))?.toString() === "/OpenType",
        );
      }
    }
    expect(descendantSubtype).toBe("/CIDFontType0");
    expect(hasFontFile3OpenType).toBe(true);
    expect(hasCidToGidMap).toBe(true);
  }, 30_000);

  it("renders Traditional Chinese through PDF, PNG and SVG paths", async () => {
    const health = await runCjkHealth();
    expect(health.healthy).toBe(true);
    expect(health.pdf.embedded).toBe(true);
    expect(health.image.rendered).toBe(true);
    expect(health.image.glyphRasterVerified).toBe(true);
    expect(health.image.distinctGlyphRasterChannels).toBeGreaterThan(0);
    expect(health.svg.embedded).toBe(true);
  }, 30_000);
});
