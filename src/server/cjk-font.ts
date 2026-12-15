import fs from "node:fs";
import path from "node:path";
import fontkit from "@pdf-lib/fontkit";
import subsetFont from "subset-font";
import { PDFDict, PDFDocument, PDFName, PDFRef } from "pdf-lib";
import { VISUAL_NOTE_ICONS } from "@/lib/visual-note-icons";

const FONT_FILENAME = "NotoSansCJKTC-Regular.ttf";
const FONT_PATH = path.join(process.cwd(), "src", "server", "fonts", FONT_FILENAME);
const FALLBACK_FONT_PATH = path.join(process.cwd(), "public", "fonts", "NotoSansCJKsc-Light.otf");
const MATH_FONT_FILENAME = "DejaVuSans.ttf";
const MATH_FONT_PATH = path.join(process.cwd(), "src", "server", "fonts", MATH_FONT_FILENAME);
export const PDF_MATH_REGRESSION_TEXT = "H₂O x² a₃ log₂x √ ∑ ∫ ≤ ≥ ∞ ⁿ";
const TEST_TEXT = `這是一段繁體中文測試文字。國文、英文、數學、自然、社會、AI 學習助手、錯題本、智慧複習、線上 PK、回報專員 StudyNova ${VISUAL_NOTE_ICONS.join(" ")}`;
let cachedFont: Buffer | null = null;
let cachedDataUrl: string | null = null;
let cachedFace: ReturnType<typeof fontkit.create> | null = null;
let cachedMathFont: Buffer | null = null;
let cachedMathFace: ReturnType<typeof fontkit.create> | null = null;

export function cjkFontPath() {
  return FONT_PATH;
}

export function getCjkFont(): Buffer {
  if (!cachedFont) {
    const fontPath = fs.existsSync(FONT_PATH) ? FONT_PATH : FALLBACK_FONT_PATH;
    if (!fs.existsSync(fontPath)) throw new Error(`CJK font unavailable: ${FONT_PATH}`);
    cachedFont = fs.readFileSync(fontPath);
    if (cachedFont.length < 1_000_000) throw new Error("CJK font file is unexpectedly small");
  }
  return cachedFont;
}

function getCjkFontFace() {
  if (!cachedFace) cachedFace = fontkit.create(getCjkFont());
  return cachedFace;
}

function getMathFont(): Buffer {
  if (!cachedMathFont) {
    // Some serverless bundles omit the secondary math font. The CJK font
    // still covers the common ASCII/math glyphs, so use it as a safe fallback
    // instead of failing the entire PDF export.
    cachedMathFont = fs.existsSync(MATH_FONT_PATH) ? fs.readFileSync(MATH_FONT_PATH) : getCjkFont();
  }
  return cachedMathFont;
}

function getMathFontFace() {
  if (!cachedMathFace) cachedMathFace = fontkit.create(getMathFont());
  return cachedMathFace;
}

function isIgnoredCodePoint(codePoint: number | undefined) {
  return codePoint === undefined || codePoint <= 0x1f || (codePoint >= 0x7f && codePoint <= 0x9f) || codePoint === 0x200c || codePoint === 0x200d || (codePoint >= 0xfe00 && codePoint <= 0xfe0f) || (codePoint >= 0xe0100 && codePoint <= 0xe01ef);
}

export function hasCjkGlyph(character: string) {
  const codePoint = character.codePointAt(0);
  return isIgnoredCodePoint(codePoint) || getCjkFontFace().hasGlyphForCodePoint(codePoint as number);
}

export function hasMathGlyph(character: string) {
  const codePoint = character.codePointAt(0);
  return codePoint !== undefined && getMathFontFace().hasGlyphForCodePoint(codePoint);
}

/**
 * Runtime guard for the glyphs most often produced by chemistry and math explanations.
 * Keep this separate from CJK coverage: these characters are intentionally rendered
 * by the fallback math font and must never be normalized into plain ASCII.
 */
export function assertMathGlyphCoverage(text = PDF_MATH_REGRESSION_TEXT, context = "數學文字") {
  const missing = Array.from(new Set(Array.from(text).filter((character) => {
    if (/\s/.test(character) || hasCjkGlyph(character)) return false;
    return !hasMathGlyph(character);
  })));
  if (missing.length) {
    const details = missing.map((character) => `${character} (U+${character.codePointAt(0)?.toString(16).toUpperCase()})`).join("、");
    throw new Error(`${context}缺少數學字型 glyph：${details}。`);
  }
}

export function findMissingCjkGlyphs(text: string) {
  const face = getCjkFontFace();
  return Array.from(new Set(Array.from(text).filter((character) => {
    const codePoint = character.codePointAt(0);
    if (isIgnoredCodePoint(codePoint)) return false;
    return !face.hasGlyphForCodePoint(codePoint as number);
  })));
}

const PDF_GLYPH_REPLACEMENTS: Record<string, string> = {
  "📖": "閱讀",
  "🔍": "分析",
  "💡": "提示",
  "✨": "重點",
  "🎯": "目標",
  "✅": "完成",
  "❌": "錯誤",
  "⚠️": "注意",
  "⚠": "注意",
  "📌": "重點",
  "📚": "教材",
  "🎉": "完成",
  "🎊": "慶祝",
  "❤️": "愛心",
  "❤": "愛心",
};

/** AI 產物可保留數學 fallback 字型支援的上下標、根號、積分與 log 格式；只有兩種字型都沒有的字元才替換。 */
export function sanitizeTextForCjkPdf(text: string): { text: string; replaced: Array<{ from: string; to: string }> } {
  const replaced = new Map<string, string>();
  const sanitized = Array.from(text).map((character) => {
    const codePoint = character.codePointAt(0);
    if (isIgnoredCodePoint(codePoint) || hasCjkGlyph(character) || hasMathGlyph(character)) return character;
    const replacement = PDF_GLYPH_REPLACEMENTS[character] ?? "?";
    replaced.set(character, replacement);
    return replacement;
  }).join("");
  return { text: sanitized, replaced: Array.from(replaced, ([from, to]) => ({ from, to })) };
}

export function assertCjkGlyphCoverage(text: string, context = "輸出文字") {
  const missing = findMissingCjkGlyphs(text);
  if (missing.length) {
    const details = missing.slice(0, 12).map((character) => `${character} (U+${character.codePointAt(0)?.toString(16).toUpperCase()})`).join("、");
    const remainder = missing.length > 12 ? `，另有 ${missing.length - 12} 個字元` : "";
    throw new Error(`${context}含有目前 Noto Sans CJK TC 未支援的字元：${details}${remainder}。請移除或改用字型支援的文字後再產生檔案。`);
  }
}

export function assertCjkPdfGlyphCoverage(text: string, context = "PDF 文字") {
  const missing = Array.from(new Set(Array.from(text).filter((character) => !hasCjkGlyph(character) && !hasMathGlyph(character))));
  if (missing.length) {
    const details = missing.slice(0, 12).map((character) => `${character} (U+${character.codePointAt(0)?.toString(16).toUpperCase()})`).join("、");
    const remainder = missing.length > 12 ? `，另有 ${missing.length - 12} 個字元` : "";
    throw new Error(`${context}含有目前字型未支援的字元：${details}${remainder}。`);
  }
}

export function getCjkFontDataUrl(): string {
  if (!cachedDataUrl) cachedDataUrl = `data:font/ttf;base64,${getCjkFont().toString("base64")}`;
  return cachedDataUrl;
}

export function cjkSvgStyle() {
  // Keep the data URL MIME explicit for librsvg in Vercel's production
  // runtime. A generic font/ttf URL can pass local checks yet silently fall
  // back to tofu squares when the SVG is rasterized remotely.
  const dataUrl = getCjkFontDataUrl().replace("data:font/ttf;", "data:application/font-ttf;");
  return `<style type="text/css">@font-face{font-family:"StudyNova CJK";src:url("${dataUrl}") format("truetype");font-weight:400;font-style:normal}text{font-family:"StudyNova CJK","Noto Sans TC",sans-serif}</style>`;
}

export function withCjkSvgFont(svg: string) {
  return svg.replace(/<svg([^>]*)>/, `<svg$1>${cjkSvgStyle()}`);
}

/**
 * PDF CJK font embedding (fixed 2026-12-15, Wei: Chinese blank on phone /
 * browser PDF viewers, normal in Edge from file explorer).
 *
 * Root cause: NotoSansCJKTC-Regular.ttf is really a CFF-flavoured OpenType
 * font (OTTO), and @pdf-lib/fontkit's subsetter produces an invalid
 * CIDFontType0C stream for it (poppler: "Embedded font file may be
 * invalid"). Tolerant viewers (Edge) silently substitute a system CJK font
 * via ToUnicode, so it looked fine there; strict phone/browser viewers
 * render the Chinese glyphs blank. English survived because those glyphs
 * happened to subset cleanly / substitute easily.
 *
 * Fix: embed the full font while drawing (content codes = original glyph
 * IDs), record every string drawn with it, then at pdf.save() time replace
 * the embedded stream with a HarfBuzz subset of exactly the drawn text,
 * declare it correctly (CIDFontType0 descendant + FontFile3/OpenType), and
 * write a CIDToGIDMap from original glyph IDs to subset glyph IDs. The
 * mapping is built from fontkit layout() of the recorded strings on both
 * fonts, so GSUB substitutions (ligatures, digits after Latin letters,
 * fullwidth punctuation) map correctly, not just cmap entries.
 * If HarfBuzz subsetting ever fails, the full font is kept and only the
 * font dictionary is corrected: large, but valid in every viewer.
 */
type CjkRecorder = { texts: string[] };
const cjkRecorders = new WeakMap<PDFDocument, CjkRecorder[]>();

async function patchCjkFontStreams(bytes: Uint8Array, texts: string[]): Promise<Uint8Array> {
  const uniqueTexts = Array.from(new Set(texts.filter(Boolean)));
  if (!uniqueTexts.length) return bytes;
  const original = getCjkFont();
  const doc = await PDFDocument.load(bytes);
  const context = doc.context;
  let subset: Buffer | null = null;
  let cidToGid: Uint8Array | null = null;
  try {
    subset = await subsetFont(original, uniqueTexts.join("\n"), { targetFormat: "truetype" });
    const originalFace = getCjkFontFace();
    const subsetFace = fontkit.create(subset);
    const pairs = new Map<number, number>();
    for (const text of uniqueTexts) {
      const before = originalFace.layout(text).glyphs;
      const after = subsetFace.layout(text).glyphs;
      if (before.length !== after.length) throw new Error("subset layout glyph count mismatch");
      before.forEach((glyph, index) => pairs.set(glyph.id, after[index].id));
    }
    // Safety net for characters reached only through cmap (not layout).
    for (const character of new Set(uniqueTexts.join(""))) {
      const codePoint = character.codePointAt(0) as number;
      if (!originalFace.hasGlyphForCodePoint(codePoint)) continue;
      const oldId = originalFace.glyphForCodePoint(codePoint).id;
      if (!pairs.has(oldId) && subsetFace.hasGlyphForCodePoint(codePoint)) {
        pairs.set(oldId, subsetFace.glyphForCodePoint(codePoint).id);
      }
    }
    const maxCid = Math.max(...pairs.keys());
    cidToGid = new Uint8Array((maxCid + 1) * 2);
    for (const [oldId, newId] of pairs) {
      cidToGid[oldId * 2] = newId >> 8;
      cidToGid[oldId * 2 + 1] = newId & 0xff;
    }
  } catch {
    subset = null;
    cidToGid = null;
  }
  let patched = false;
  for (const [, object] of context.enumerateIndirectObjects()) {
    if (!(object instanceof PDFDict)) continue;
    if (object.get(PDFName.of("Subtype"))?.toString() !== "/Type0") continue;
    const baseFont = object.get(PDFName.of("BaseFont"))?.toString() ?? "";
    if (!/NotoSansCJK|NotoSansTC/i.test(baseFont)) continue;
    const descendantRef = object.get(PDFName.of("DescendantFonts"));
    const descendantArray = descendantRef ? context.lookup(descendantRef) : undefined;
    const descendantFirst =
      descendantArray && typeof descendantArray === "object" && "asArray" in descendantArray
        ? (descendantArray as { asArray: () => unknown[] }).asArray()[0]
        : undefined;
    if (!(descendantFirst instanceof PDFRef)) continue;
    const descendant = context.lookup(descendantFirst, PDFDict);
    const descriptorRef = descendant.get(PDFName.of("FontDescriptor"));
    if (!(descriptorRef instanceof PDFRef)) continue;
    const descriptor = context.lookup(descriptorRef, PDFDict);
    const oldStreamRef = descriptor.get(PDFName.of("FontFile2")) ?? descriptor.get(PDFName.of("FontFile3"));
    descendant.set(PDFName.of("Subtype"), PDFName.of("CIDFontType0"));
    if (subset && cidToGid) {
      descendant.set(PDFName.of("CIDToGIDMap"), context.register(context.flateStream(cidToGid)));
      descriptor.set(
        PDFName.of("FontFile3"),
        context.register(context.flateStream(subset, { Subtype: PDFName.of("OpenType") })),
      );
      descriptor.delete(PDFName.of("FontFile2"));
      if (oldStreamRef instanceof PDFRef) context.delete(oldStreamRef);
    } else if (oldStreamRef instanceof PDFRef) {
      // Full-font fallback: pdf-lib declares the OTTO stream as FontFile2 /
      // CIDFontType2, which strict viewers reject. Re-declare the same
      // stream as FontFile3/OpenType under a CIDFontType0 descendant.
      const stream = context.lookup(oldStreamRef);
      descriptor.delete(PDFName.of("FontFile2"));
      descriptor.set(PDFName.of("FontFile3"), oldStreamRef);
      if (stream && "dict" in stream) {
        (stream as { dict: PDFDict }).dict.set(PDFName.of("Subtype"), PDFName.of("OpenType"));
      }
    }
    patched = true;
  }
  return patched ? doc.save() : bytes;
}

export async function embedCjkFont(pdf: PDFDocument) {
  pdf.registerFontkit(fontkit);
  const font = await pdf.embedFont(getCjkFont(), { subset: false });
  const recorder: CjkRecorder = { texts: [] };
  const originalEncode = font.encodeText.bind(font);
  font.encodeText = (text: string) => {
    recorder.texts.push(text);
    return originalEncode(text);
  };
  const recorders = cjkRecorders.get(pdf);
  if (recorders) {
    recorders.push(recorder);
  } else {
    const list = [recorder];
    cjkRecorders.set(pdf, list);
    const originalSave = pdf.save.bind(pdf);
    pdf.save = async (options?: Parameters<PDFDocument["save"]>[0]) => {
      const bytes = await originalSave(options);
      return patchCjkFontStreams(bytes, list.flatMap((entry) => entry.texts));
    };
  }
  return font;
}

export async function embedMathFont(pdf: PDFDocument) {
  pdf.registerFontkit(fontkit);
  return pdf.embedFont(getMathFont(), { subset: true });
}

export function cjkTestText() {
  return TEST_TEXT;
}

export function validateCjkFont() {
  const data = getCjkFont();
  const face = getCjkFontFace();
  const missing = findMissingCjkGlyphs(TEST_TEXT);
  return {
    path: FONT_PATH,
    filename: FONT_FILENAME,
    bytes: data.length,
    readable: true,
    family: face.familyName,
    glyphs: face.numGlyphs,
    testText: TEST_TEXT,
    missingGlyphs: Array.from(new Set(missing)),
    valid: missing.length === 0,
  };
}
