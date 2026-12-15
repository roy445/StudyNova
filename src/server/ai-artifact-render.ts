/**
 * AI 產物渲染（修正版）。
 *
 * 修掉 2026-12-05 檢查清單 A/B/C 的根因：
 * 1. PDF 曾用固定 72 字切行、把 Markdown 標記原樣印出、字型不 subset（14 MB）。
 *    現在用字型實際寬度換行、解析最基本的 Markdown（標題／粗體／條列）、字型 subset。
 * 2. 筆記圖片曾走 SVG + Sharp/librsvg，librsvg 吃不到 data-URL 內嵌字型，
 *    線上中文全部變豆腐塊。現在改走 @napi-rs/canvas，直接用磁碟上的中文字型檔畫字，
 *    螢光底的寬度用實測文字寬度算，不再用假的隨機寬度。
 * 3. 內容被 token 上限截斷時，舊流程會把殘缺句子當成完整筆記匯出。
 *    findIncompleteFinalLine 會在匯出前擋下這種情況。
 */
import { existsSync } from "node:fs";
import { readFile } from "node:fs/promises";
import { join } from "node:path";
import sharp from "sharp";
import { PDFDocument, degrees, rgb, type PDFImage, type PDFFont } from "pdf-lib";
import { createCanvas, GlobalFonts } from "@napi-rs/canvas";
import {
  assertCjkPdfGlyphCoverage,
  assertMathGlyphCoverage,
  cjkFontPath,
  embedCjkFont,
  embedMathFont,
  hasCjkGlyph,
  hasMathGlyph,
  sanitizeTextForCjkPdf,
} from "./cjk-font";
import { normalizeMathMarkup } from "./math-markup";
import {
  assertArtifactBodyComplete,
  collapseSplitDigits,
  drawWrappedText,
  parseNoteMarkdown,
  sanitizeNumberStandardsWithoutPopulation,
  stripEmoji,
  wrapLine,
  wrapMeasuredText,
  type NoteLine,
} from "./note-text";
import { ARTIFACT_STICKERS_ENABLED, NOVI_STICKER_CATALOG, type NoviStickerKind } from "./novi-sticker-catalog";
import { parseArtifactImageZones, type ArtifactImageZone, type ParseArtifactImageZonesOptions } from "./artifact-image-zones";
import { DEFAULT_ARTIFACT_STYLE, type ArtifactStyle } from "../lib/novi-artifact-style";
export { parseArtifactImageZones } from "./artifact-image-zones";
export type { ArtifactImageZone, ArtifactImageZoneItem, ArtifactImageZoneKind } from "./artifact-image-zones";

export {
  assertArtifactBodyComplete,
  collapseSplitDigits,
  exampleContainsWord,
  extractHighlights,
  extractVocabExample,
  findIncompleteFinalLine,
  findMissingConfusedSection,
  findMissingGrammarSection,
  findMissingHighlights,
  findNumberStandardsWithoutPopulation,
  findVocabItemsWithInvalidExample,
  findVocabItemsWithPlaceholderExample,
  findVocabItemsWithoutExample,
  findVocabItems,
  findWordbankWithoutHeading,
  findWordsNotInSource,
  isPlaceholderExample,
  isRealEnglishExample,
  parseNoteMarkdown,
  parseWordbankItems,
  stripEmoji,
  vocabItemWord,
  wrapLine,
  wrapMeasuredText,
  resolveArtifactKind,
  sanitizeNumberStandardsWithoutPopulation,
} from "./note-text";
export type { ArtifactKind, FoundVocabItem, NoteLine, WordbankItem } from "./note-text";
export { NOVI_STICKER_CATALOG, isNoviStickerKind, parseStickerKinds } from "./novi-sticker-catalog";
export type { NoviStickerKind } from "./novi-sticker-catalog";

const LOGO_PATH = join(process.cwd(), "public", "brand", "studynova-logo-sn-mark.png");
const STICKER_PNG_PATH = join(process.cwd(), "public", "brand", "novi-stellar-avatar.png");

let cachedLogoBytes: Buffer | null | undefined;
async function loadLogoBytes(): Promise<Buffer | null> {
  if (cachedLogoBytes !== undefined) return cachedLogoBytes;
  try {
    cachedLogoBytes = await readFile(LOGO_PATH);
  } catch {
    cachedLogoBytes = null;
  }
  return cachedLogoBytes;
}

let cachedStickerBytes: Buffer | null | undefined;
/**
 * Novi 貼圖 PNG（方形、淺色底）：用 sharp 切成圓形（透明角），跟聊天室的
 * 圓形貼圖長一樣。檔案讀不到時回傳 null，檔案照常產生、只是沒有貼圖，
 * 不要為了裝飾擋下整份檔案。
 */
async function loadCircularStickerPng(): Promise<Buffer | null> {
  if (cachedStickerBytes !== undefined) return cachedStickerBytes;
  try {
    const raw = await readFile(STICKER_PNG_PATH);
    const mask = `<svg width="512" height="512"><circle cx="256" cy="256" r="256" fill="#fff"/></svg>`;
    cachedStickerBytes = await sharp(raw)
      .composite([{ input: Buffer.from(mask), blend: "dest-in" }])
      .png()
      .toBuffer();
  } catch {
    cachedStickerBytes = null;
  }
  return cachedStickerBytes;
}

export type RenderArtifactPdfOptions = {
  /** 是不是翻譯檔案（是的話，驗證器會要求螢光標記、文法結構、易混淆、Wordbank 標題）。 */
  isTranslationArtifact?: boolean;
  /** 原文文字（用來檢查單字是不是真的出現在文章裡）；沒有就跳過這項檢查。 */
  sourceText?: string;
  /** 非 Pro 要不要打浮水印（由呼叫端依使用者資格決定；Pro 一律不打）。 */
  watermark?: boolean;
  /** AI 從貼圖目錄挑的貼圖（最多 2 張），放在第一頁標題區。 */
  stickers?: NoviStickerKind[];
  /** 維持原本頁數時用長頁排版完整放完（頁高倍數），不縮字、不省略。 */
  longPageFactor?: number;
};

export async function renderArtifactPdf(title: string, rawBody: string, options: RenderArtifactPdfOptions = {}): Promise<Buffer> {
  // 沒有適用對象的數字標準行直接拿掉，不要讓整份 PDF 建立失敗。
  const body = sanitizeNumberStandardsWithoutPopulation(rawBody).body;
  assertArtifactBodyComplete(body, {
    isTranslationArtifact: options.isTranslationArtifact,
    sourceText: options.sourceText,
  });
  assertMathGlyphCoverage();
  const cleanTitle = collapseSplitDigits(stripEmoji(title)).slice(0, 120);
  const lines = parseNoteMarkdown(collapseSplitDigits(normalizeMathMarkup(body)));
  const plainText = [`StudyNova · ${cleanTitle}`, ...lines.map((line) => line.text)].join("\n");
  const safeTitle = sanitizeTextForCjkPdf(cleanTitle).text;
  const safeLines = lines.map((line) => ({ ...line, text: sanitizeTextForCjkPdf(line.text).text }));
  assertCjkPdfGlyphCoverage(`StudyNova · ${safeTitle}\n${plainText}`, "AI PDF");

  const pdf = await PDFDocument.create();
  const font = await embedCjkFont(pdf);
  const mathFont = await embedMathFont(pdf);
  const margin = 42;
  const contentWidth = 595 - margin * 2;
  // 貼圖先砍掉（ARTIFACT_STICKERS_ENABLED=false）：標題區全寬給文字排版。
  const stickerKinds = ARTIFACT_STICKERS_ENABLED ? (options.stickers ?? []).filter((kind) => kind in NOVI_STICKER_CATALOG) : [];
  const stickerSize = 72;
  const stickerGap = 8;
  const stickerAreaWidth = stickerKinds.length
    ? stickerKinds.length * stickerSize + (stickerKinds.length - 1) * stickerGap + 12
    : 0;
  const titleWidth = contentWidth - stickerAreaWidth;
  let stickerImage: PDFImage | null = null;
  if (stickerKinds.length) {
    const png = await loadCircularStickerPng();
    if (png) stickerImage = await pdf.embedPng(png);
  }
  let logoImage: PDFImage | null = null;
  if (options.watermark) {
    const logoBytes = await loadLogoBytes();
    if (logoBytes) logoImage = await pdf.embedPng(logoBytes);
  }
  const pageHeight = 842 * Math.max(1, Math.min(8, options.longPageFactor ?? 1));
  let page = pdf.addPage([595, pageHeight]);
  let y = pageHeight - 42;

  /** 每頁右下角的淡淡 StudyNova 標誌浮水印（跟資料匯出 PDF 同一套做法）。 */
  let artifactPageNumber = 0;
  const stampWatermark = (target: ReturnType<PDFDocument["addPage"]>) => {
    artifactPageNumber += 1;
    if (logoImage) target.drawImage(logoImage, { x: 485, y: 34, width: 72, height: 72, opacity: 0.2 });
    target.drawText(sanitizeTextForCjkPdf(`StudyNova 高中英文題庫・第 ${artifactPageNumber} 頁`).text, { x: margin, y: 28, size: 8, font, color: rgb(0.4, 0.45, 0.55) });
  };
  stampWatermark(page);
  const newPage = () => {
    page = pdf.addPage([595, 842]);
    y = 800;
    stampWatermark(page);
  };
  const drawRun = (text: string, size: number, xStart: number, color = rgb(0.08, 0.12, 0.22)) => {
    let x = xStart;
    let run = "";
    let runUsesMath = false;
    const flush = () => {
      if (!run) return;
      const runFont = runUsesMath ? mathFont : font;
      page.drawText(run, { x, y, size, font: runFont, color });
      x += runFont.widthOfTextAtSize(run, size);
      run = "";
    };
    for (const character of Array.from(text)) {
      const usesMath = !hasCjkGlyph(character) && hasMathGlyph(character);
      if (run && usesMath !== runUsesMath) flush();
      runUsesMath = usesMath;
      run += character;
    }
    flush();
  };

  /** 量一段文字的寬度（中文字型／數學字型的分段算法與 drawRun 一致，螢光底定位才對得上）。 */
  const measureRun = (text: string, size: number): number => {
    let width = 0;
    let run = "";
    let runUsesMath = false;
    const flush = () => {
      if (!run) return;
      width += (runUsesMath ? mathFont : font).widthOfTextAtSize(run, size);
      run = "";
    };
    for (const character of Array.from(text)) {
      const usesMath = !hasCjkGlyph(character) && hasMathGlyph(character);
      if (run && usesMath !== runUsesMath) flush();
      runUsesMath = usesMath;
      run += character;
    }
    flush();
    return width;
  };

  /**
   * 畫一行可能換行的文字；==...== 標記的區段先畫螢光底（#fff3a6）再印字。
   * 換行後的每一段用 indexOf 對回原文座標，標記才不會錯位。
   */
  const HIGHLIGHT_FILL = rgb(1, 0.953, 0.651);
  const drawWrapped = (line: NoteLine, size: number, xStart: number, maxWidth: number, lineHeight: number, color = rgb(0.08, 0.12, 0.22)) => {
    const text = line.text;
    let searchFrom = 0;
    for (const wrapped of wrapLine(text, font, size, maxWidth)) {
      if (y < 48) newPage();
      const start = text.indexOf(wrapped, searchFrom);
      const offset = start >= 0 ? start : searchFrom;
      const end = offset + wrapped.length;
      for (const span of line.highlights) {
        const segStart = Math.max(span.start, offset);
        const segEnd = Math.min(span.end, end);
        if (segStart >= segEnd) continue;
        const before = wrapped.slice(0, segStart - offset);
        const segText = wrapped.slice(segStart - offset, segEnd - offset);
        page.drawRectangle({
          x: xStart + measureRun(before, size) - 2,
          y: y - 2,
          width: measureRun(segText, size) + 4,
          height: size + 4,
          color: HIGHLIGHT_FILL,
          opacity: 0.65,
        });
      }
      drawRun(wrapped, size, xStart, color);
      searchFrom = end;
      y -= lineHeight;
    }
  };

  /**
   * 在第一頁標題區畫一張貼圖：中央是圓形 Novi 頭像，配件對照
   * NoviStickers.tsx 的 120x120 座標空間（泡泡／星星／彩帶／月亮）。
   * (x, yBottom) 是貼圖左下角；SVG 的 y 向下、PDF 的 y 向上，sy 要換算。
   */
  const drawSticker = (kind: NoviStickerKind, x: number, yBottom: number) => {
    if (!stickerImage) return;
    page.drawImage(stickerImage, { x, y: yBottom, width: stickerSize, height: stickerSize });
    const info = NOVI_STICKER_CATALOG[kind];
    const px = (sx: number) => x + (sx / 120) * stickerSize;
    const py = (sy: number) => yBottom + ((120 - sy) / 120) * stickerSize;
    const unit = stickerSize / 120;
    const bubble = (
      cx: number,
      cy: number,
      r: number,
      text: string,
      textColor: [number, number, number],
      stroke: [number, number, number],
    ) => {
      page.drawCircle({
        x: px(cx),
        y: py(cy),
        size: r * unit,
        color: rgb(1, 1, 1),
        borderColor: rgb(stroke[0], stroke[1], stroke[2]),
        borderWidth: 1.2,
      });
      const textWidth = font.widthOfTextAtSize(text, 9);
      page.drawText(text, {
        x: px(cx) - textWidth / 2,
        y: py(cy) - 3,
        size: 9,
        font,
        color: rgb(textColor[0], textColor[1], textColor[2]),
      });
    };
    const trail = (cx: number, cy: number, r: number, stroke: [number, number, number]) => {
      page.drawCircle({
        x: px(cx),
        y: py(cy),
        size: r * unit,
        color: rgb(1, 1, 1),
        borderColor: rgb(stroke[0], stroke[1], stroke[2]),
        borderWidth: 1,
      });
    };
    if (info.accessory === "hello-bubble") {
      trail(34, 38, 2.5, [0.4, 0.88, 1]);
      trail(40, 44, 1.8, [0.4, 0.88, 1]);
      bubble(25, 24, 11, "嗨", [0.04, 0.15, 0.25], [0.4, 0.88, 1]);
    } else if (info.accessory === "thinking-bubble") {
      trail(84, 40, 3.5, [0.49, 0.36, 1]);
      trail(77, 48, 2.5, [0.49, 0.36, 1]);
      bubble(94, 26, 12, "？", [0.49, 0.36, 1], [0.49, 0.36, 1]);
    } else if (info.accessory === "sparkles") {
      const star = "M0 -5 L1.5 -1.5 L5 0 L1.5 1.5 L0 5 L-1.5 1.5 L-5 0 L-1.5 -1.5 Z";
      page.drawSvgPath(star, { x: px(24), y: py(20), scale: unit, color: rgb(1, 0.78, 0.34), borderColor: rgb(1, 1, 1), borderWidth: 0.8 });
      page.drawSvgPath(star, { x: px(97), y: py(18), scale: unit * 0.8, color: rgb(0.49, 0.83, 0.99), borderColor: rgb(1, 1, 1), borderWidth: 0.8 });
    } else if (info.accessory === "confetti") {
      const confetti: Array<{ x: number; y: number; w: number; h: number; rotate: number; color: [number, number, number] }> = [
        { x: 18, y: 30, w: 6, h: 3, rotate: 30, color: [1, 0.48, 0.72] },
        { x: 96, y: 34, w: 6, h: 3, rotate: -25, color: [1, 0.78, 0.34] },
        { x: 90, y: 14, w: 5, h: 3, rotate: 15, color: [0.49, 0.36, 1] },
      ];
      for (const piece of confetti) {
        page.drawRectangle({
          x: px(piece.x),
          y: py(piece.y),
          width: piece.w * unit,
          height: piece.h * unit,
          rotate: degrees(piece.rotate),
          color: rgb(piece.color[0], piece.color[1], piece.color[2]),
        });
      }
      page.drawCircle({ x: px(14), y: py(54), size: 2.5 * unit, color: rgb(0.22, 0.83, 1) });
      page.drawCircle({ x: px(106), y: py(58), size: 2.5 * unit, color: rgb(0.29, 0.87, 0.5) });
      page.drawCircle({ x: px(24), y: py(16), size: 2 * unit, color: rgb(1, 0.48, 0.72) });
    } else if (info.accessory === "confused-bubble") {
      bubble(94, 28, 10, "？", [0.96, 0.62, 0.04], [0.96, 0.62, 0.04]);
    } else if (info.accessory === "moon") {
      page.drawSvgPath("M96 10a9 9 0 1 0 3 17 7.2 7.2 0 1 1 -3 -17Z", {
        x: px(96),
        y: py(10),
        scale: unit,
        color: rgb(1, 0.78, 0.34),
        borderColor: rgb(1, 1, 1),
        borderWidth: 1,
      });
      page.drawText("Z", { x: px(18) - 3, y: py(32) - 5, size: 13, font, color: rgb(0.39, 0.45, 0.55) });
      page.drawText("z", { x: px(29) - 2, y: py(24) - 4, size: 9, font, color: rgb(0.39, 0.45, 0.55) });
    }
  };

  // 標題行：太長會自動換到第二行，不再被頁面右緣切掉。有貼圖時標題寬度
  // 讓出右邊的貼圖區，標題和貼圖不會疊在一起。
  y = drawWrappedText(page, font, `StudyNova 高中英文題庫 · ${safeTitle}`, margin, y, 16, titleWidth, rgb(0.043, 0.478, 0.42), 26, () => {
    newPage();
    return page;
  });
  // 清新薄荷標題線：標題下方一條薄荷綠短線，呼應站內風格（只改視覺，不改內容）。
  page.drawRectangle({ x: margin, y: y + 6, width: 72, height: 3, color: rgb(0.055, 0.624, 0.541) });
  y -= 14;
  if (stickerImage && stickerKinds.length) {
    const totalWidth = stickerKinds.length * stickerSize + (stickerKinds.length - 1) * stickerGap;
    const startX = 595 - margin - totalWidth;
    stickerKinds.forEach((kind, index) => {
      drawSticker(kind, startX + index * (stickerSize + stickerGap), pageHeight - 42 - stickerSize);
    });
  }

  // 段落間距（2026-12-06 學生抱怨譯文整坨擠在一起）：內文行高 17→20，
  // 每段結束多留 8pt 段落間距；標題前後、條列之間也都拉開，文字不再是
  // 一整面牆。
  for (const line of safeLines) {
    if (line.kind === "h") {
      y -= 12;
      drawWrapped(line, 14, margin, contentWidth, 24, rgb(0.043, 0.478, 0.42));
      y -= 6;
    } else if (line.kind === "li") {
      if (y < 48) newPage();
      page.drawText("•", { x: margin, y, size: 11, font, color: rgb(0.055, 0.624, 0.541) });
      drawWrapped(line, 11, margin + 14, contentWidth - 14, 19);
      y -= 2;
    } else {
      drawWrapped(line, 11, margin, contentWidth, 20);
      y -= 8;
    }
  }
  return Buffer.from(await pdf.save());
}

let cjkCanvasFontRegistered = false;

/** 註冊磁碟上的中文字型給 canvas 用；視覺筆記的 canvas 渲染也共用。 */
export function ensureCjkCanvasFont(): void {
  if (cjkCanvasFontRegistered) return;
  const registered = GlobalFonts.registerFromPath(cjkFontPath(), "StudyNova CJK");
  if (!registered) throw new Error("無法註冊 StudyNova CJK Canvas 字型");
  cjkCanvasFontRegistered = true;
}

function ensureCanvasFont(): void {
  ensureCjkCanvasFont();
}

let handwrittenCanvasFontsRegistered: boolean | null = null;

/**
 * 真手寫字型（Wei 2026-12-15：要真的手寫字，不是印刷字加裝飾）。
 * 芫荽 Iansui（中文手寫）＋ Caveat（英文手寫），build 時 subset 到
 * src/server/fonts/（scripts/subset-handwritten-font.mjs），tracing 已涵蓋
 * 該目錄。檔案不存在（subset 失敗）就回 false，渲染退回印刷字不中斷。
 * 字集外的罕用字由字型堆疊 fallback 到 Noto，不會變豆腐。
 */
export function ensureHandwrittenCanvasFonts(): boolean {
  if (handwrittenCanvasFontsRegistered !== null) return handwrittenCanvasFontsRegistered;
  ensureCjkCanvasFont();
  const dir = join(process.cwd(), "src", "server", "fonts");
  const iansui = join(dir, "Iansui-Subset.ttf");
  const caveat = join(dir, "Caveat-Subset.ttf");
  handwrittenCanvasFontsRegistered =
    existsSync(iansui) &&
    GlobalFonts.registerFromPath(iansui, "StudyNova Handwritten") !== null &&
    (!existsSync(caveat) || GlobalFonts.registerFromPath(caveat, "StudyNova Handwritten EN") !== null);
  return handwrittenCanvasFontsRegistered;
}

/** 手寫風的字型堆疊：英文詞走 Caveat、中文走芫荽、罕用字 fallback Noto。 */
export function handwrittenFontStack(kind: "term" | "body"): string {
  return kind === "term"
    ? '"StudyNova Handwritten EN", "StudyNova Handwritten", "StudyNova CJK"'
    : '"StudyNova Handwritten", "StudyNova CJK"';
}

function wrapCanvasText(ctx: { measureText: (text: string) => { width: number } }, text: string, maxWidth: number): string[] {
  return wrapMeasuredText((value) => ctx.measureText(value).width, text, maxWidth);
}

const NOTE_COLORS = ["#fff3a6", "#d9f2ee", "#e3f3fb", "#fef3c7"]; // 網站配色：標準螢光黃 + 薄荷綠淡 + 天空藍淡 + 琥珀淡
const MINDMAP_NODE_COLORS = ["#e3f3fb", "#d9f2ee", "#fef3c7", "#ffe4e0", "#eaf7f5", "#fff3a6"]; // 心智圖節點：網站淡色循環

/**
 * 分大區筆記圖（Wei 2026-12-14）。
 * 每個主題一個大區：彩色標題帶（WordBank／Phrase Vault／Grammar Lab／
 * 易混淆提醒）在上，詳細條目在下。字級以手機可讀為準（內文 31px 起，
 * 畫布 1080 寬），內容放不下就分頁成多張圖，絕不縮小字體硬塞。
 */
export const NOTE_IMAGE_WIDTH = 1080;
export const NOTE_IMAGE_MAX_HEIGHT = 1350;
export const NOTE_IMAGE_MIN_BODY_FONT = 31;

type MeasuredZoneItem = {
  zone: ArtifactImageZone;
  termLines: string[];
  detailLines: string[];
  exampleLines: string[];
  height: number;
};

function measureZoneItems(zones: ArtifactImageZone[], hand = false): MeasuredZoneItem[] {
  const measure = createCanvas(10, 10).getContext("2d");
  const items: MeasuredZoneItem[] = [];
  for (const zone of zones) {
    for (const item of zone.items) {
      measure.font = hand ? `700 46px ${handwrittenFontStack("term")}` : '700 34px "StudyNova CJK"';
      const termLines = item.term ? wrapCanvasText(measure, stripEmoji(item.term), 880) : [];
      measure.font = hand ? `34px ${handwrittenFontStack("body")}` : '31px "StudyNova CJK"';
      const detailLines = item.detail ? wrapCanvasText(measure, stripEmoji(item.detail), 880) : [];
      measure.font = hand ? `34px ${handwrittenFontStack("term")}` : '28px "StudyNova CJK"';
      const exampleLines = item.example ? wrapCanvasText(measure, stripEmoji(item.example), 840) : [];
      const height =
        28 +
        termLines.length * 44 +
        detailLines.length * 42 +
        (exampleLines.length ? 10 + exampleLines.length * 38 : 0) +
        18;
      items.push({ zone, termLines, detailLines, exampleLines, height });
    }
  }
  return items;
}

export function renderZonedNoteImages(
  title: string,
  zones: ArtifactImageZone[],
  options: { maxPages?: number; fitAll?: boolean; style?: ArtifactStyle } = {},
): { images: Buffer[]; omittedCount: number } {
  ensureCanvasFont();
  const cleanTitle = stripEmoji(title) || "StudyNova 重點整理";
  const maxPages = Math.max(1, options.maxPages ?? 6);
  const styleEarly = options.style ?? DEFAULT_ARTIFACT_STYLE;
  const hand = (styleEarly.handwritten || styleEarly.doodle) && ensureHandwrittenCanvasFonts();
  const bodyFont = (size: number, weight = "") =>
    hand ? `${weight}${size + 3}px ${handwrittenFontStack("body")}` : `${weight}${size}px "StudyNova CJK"`;
  const measured = measureZoneItems(zones, hand);
  const headerHeight = 150;
  const footerHeight = 72;
  const zoneHeaderHeight = 84;
  const zoneGap = 28;
  // Wei 2026-12-15：沒說要幾張就只給 1 張，寧可做成長圖也不強制拆 3 張。
  // fitAll（學生不同意拆分、維持原本張數）：拉成長圖、字級不變，完整放完不省略。
  const estimatedHeight = headerHeight + footerHeight + measured.reduce((sum, item) => sum + item.height, 0) + zones.length * (zoneHeaderHeight + zoneGap) + 80;
  // 一張長圖優先（Wei 2026-12-15）：單張上限拉到 5200px，10 個單字完整意思＋例句＋補充放一張。
  const pageHeightCap = options.fitAll ? Math.max(5200, Math.ceil(estimatedHeight / maxPages) + 800) : maxPages === 1 ? 5200 : 2600;
  const style = options.style ?? DEFAULT_ARTIFACT_STYLE;
  const pal = style.palette;
  const usable = pageHeightCap - headerHeight - footerHeight;

  type PageSegment = { zone: ArtifactImageZone; items: MeasuredZoneItem[]; continued: boolean };
  const pages: PageSegment[][] = [];
  let page: PageSegment[] = [];
  let used = 0;
  let omittedCount = 0;

  for (const item of measured) {
    const last = page[page.length - 1];
    const sameZone = last?.zone.kind === item.zone.kind;
    const needed = item.height + (sameZone ? 0 : zoneHeaderHeight + (page.length ? zoneGap : 0));
    if (page.length && used + needed > usable) {
      if (pages.length + 1 >= maxPages) {
        omittedCount += 1;
        continue;
      }
      pages.push(page);
      page = [];
      used = 0;
    }
    const current = page[page.length - 1];
    if (current?.zone.kind === item.zone.kind) {
      current.items.push(item);
      used += item.height;
    } else {
      const continued = pages.some((segments) => segments.some((segment) => segment.zone.kind === item.zone.kind));
      page.push({ zone: item.zone, items: [item], continued });
      used += zoneHeaderHeight + (page.length > 1 ? zoneGap : 0) + item.height;
    }
  }
  if (page.length) pages.push(page);
  if (!pages.length) pages.push([]);

  const images = pages.map((segments, pageIndex) => {
    const contentHeight = segments.reduce(
      (sum, segment, index) =>
        sum + zoneHeaderHeight + segment.items.reduce((itemSum, item) => itemSum + item.height, 0) + (index ? zoneGap : 0),
      0,
    );
    const height = Math.min(
      pageHeightCap,
      Math.max(pages.length === 1 ? 900 : 720, headerHeight + contentHeight + footerHeight),
    );
    const canvas = createCanvas(NOTE_IMAGE_WIDTH, height);
    const ctx = canvas.getContext("2d");
    ctx.fillStyle = pal.bg;
    ctx.fillRect(0, 0, NOTE_IMAGE_WIDTH, height);
    if (pal.paperLine) {
      // 手寫／塗鴉：筆記紙橫線＋左邊紅色裝訂線，真的像手寫筆記紙。
      ctx.strokeStyle = pal.paperLine; ctx.lineWidth = 2;
      for (let ly = 120; ly < height - 40; ly += 56) { ctx.beginPath(); ctx.moveTo(0, ly); ctx.lineTo(NOTE_IMAGE_WIDTH, ly); ctx.stroke(); }
      ctx.strokeStyle = style.dark ? "rgba(248,113,113,0.35)" : "rgba(248,113,113,0.45)";
      ctx.beginPath(); ctx.moveTo(44, 0); ctx.lineTo(44, height); ctx.stroke();
    }
    if (style.doodle || style.cute) {
      // 塗鴉／可愛：手繪星星、愛心、箭頭散在邊角（不擋文字）。
      const doodle = (x: number, y: number, kind: number, color: string) => {
        ctx.strokeStyle = color; ctx.lineWidth = 4; ctx.lineCap = "round"; ctx.beginPath();
        if (kind === 0) { for (let i = 0; i < 5; i++) { const a = -Math.PI / 2 + i * (Math.PI * 4 / 5); const px = x + Math.cos(a) * 22, py = y + Math.sin(a) * 22; i ? ctx.lineTo(px, py) : ctx.moveTo(px, py); } ctx.closePath(); }
        else if (kind === 1) { ctx.moveTo(x, y + 16); ctx.bezierCurveTo(x - 30, y - 8, x - 12, y - 30, x, y - 12); ctx.bezierCurveTo(x + 12, y - 30, x + 30, y - 8, x, y + 16); }
        else { ctx.moveTo(x - 26, y + 10); ctx.quadraticCurveTo(x, y - 22, x + 26, y + 6); ctx.moveTo(x + 12, y - 8); ctx.lineTo(x + 27, y + 7); ctx.lineTo(x + 8, y + 12); }
        ctx.stroke();
      };
      doodle(NOTE_IMAGE_WIDTH - 70, 130, 0, style.cute ? "#F06FA8" : "#F59E0B");
      doodle(76, height - 110, 1, style.cute ? "#F06FA8" : "#EF4444");
      doodle(NOTE_IMAGE_WIDTH - 84, height - 120, 2, pal.accent);
    }

    // 標題列：SN 標誌感的薄荷膠囊＋標題，頁碼在右側。
    ctx.fillStyle = pal.accent;
    ctx.beginPath();
    ctx.roundRect(64, 48, 92, 56, 18);
    ctx.fill();
    ctx.fillStyle = "#ffffff";
    ctx.font = '700 30px "StudyNova CJK"';
    ctx.textAlign = "center";
    ctx.fillText("SN", 110, 86);
    ctx.textAlign = "left";
    ctx.fillStyle = pal.ink;
    ctx.font = bodyFont(42, "700 ");
    const titleLines = wrapCanvasText(ctx, cleanTitle, 700).slice(0, 2);
    titleLines.forEach((line, index) => ctx.fillText(line, 176, 72 + index * 48));
    if (pages.length > 1) {
      ctx.fillStyle = "#64748b";
      ctx.font = '28px "StudyNova CJK"';
      ctx.textAlign = "right";
      ctx.fillText(`${pageIndex + 1} / ${pages.length}`, NOTE_IMAGE_WIDTH - 64, 84);
      ctx.textAlign = "left";
    }

    let y = headerHeight;
    segments.forEach((segment, segmentIndex) => {
      if (segmentIndex) y += zoneGap;
      const zoneHeight =
        zoneHeaderHeight + segment.items.reduce((sum, item) => sum + item.height, 0);
      // 大區外框與淡色底。
      ctx.fillStyle = style.dark ? "rgba(255,255,255,0.06)" : style.minimal ? "#FFFFFF" : (style.handwritten || style.doodle) ? "rgba(255,253,244,0.55)" : segment.zone.softColor;
      ctx.strokeStyle = style.minimal ? "#CBD5E1" : segment.zone.color;
      ctx.lineWidth = style.minimal ? 2 : 3;
      ctx.beginPath();
      ctx.roundRect(56, y, NOTE_IMAGE_WIDTH - 112, zoneHeight, style.cute ? 40 : 28);
      ctx.fill();
      ctx.stroke();
      if (style.handwritten || style.doodle) {
        // 手繪感：外框再描一圈微微錯位的線，像手畫的框。
        ctx.strokeStyle = pal.ink; ctx.globalAlpha = 0.55; ctx.lineWidth = 2.5;
        ctx.beginPath(); ctx.roundRect(60, y + 4, NOTE_IMAGE_WIDTH - 120, zoneHeight - 4, 26); ctx.stroke();
        ctx.globalAlpha = 1;
      }
      // 標題帶。手寫風不用印刷色帶：墨色手寫字＋手畫波浪底線。
      if (!hand) {
        ctx.fillStyle = style.minimal ? "#F1F5F9" : segment.zone.color;
        ctx.beginPath();
        ctx.roundRect(56, y, NOTE_IMAGE_WIDTH - 112, 76, 28);
        ctx.fill();
        ctx.fillRect(56, y + 48, NOTE_IMAGE_WIDTH - 112, 28);
      }
      ctx.fillStyle = hand || style.minimal ? pal.ink : "#ffffff";
      ctx.font = bodyFont(36, "700 ");
      ctx.fillText(
        `${segment.zone.title}｜${segment.zone.subtitle}${segment.continued ? "（續）" : ""}`,
        92,
        y + 52,
      );
      if (hand) {
        ctx.strokeStyle = segment.zone.color; ctx.lineWidth = 5; ctx.lineCap = "round"; ctx.beginPath();
        for (let ux = 0; ux <= 420; ux += 16) { const uy = y + 64 + Math.sin(ux / 20) * 3; ux ? ctx.lineTo(92 + ux, uy) : ctx.moveTo(92, uy); }
        ctx.stroke();
      }
      ctx.font = bodyFont(26);
      ctx.textAlign = "right";
      ctx.fillText(`${segment.items.length} 項`, NOTE_IMAGE_WIDTH - 92, y + 50);
      ctx.textAlign = "left";
      y += zoneHeaderHeight;

      segment.items.forEach((item, itemIndex) => {
        let itemY = y + 42;
        item.termLines.forEach((line) => {
          // 螢光筆只上在重點詞上（標準螢光黃）。
          ctx.font = hand ? `700 46px ${handwrittenFontStack("term")}` : '700 34px "StudyNova CJK"';
          const textWidth = ctx.measureText(line).width;
          ctx.fillStyle = "#fff3a6";
          ctx.globalAlpha = 0.85;
          ctx.beginPath();
          ctx.roundRect(88, itemY - 32, Math.min(900, textWidth + 24), 42, 10);
          ctx.fill();
          ctx.globalAlpha = 1;
          ctx.fillStyle = pal.ink;
          ctx.fillText(line, 100, itemY);
          if (style.handwritten || style.doodle) {
            // 手寫重點：螢光筆下再加一條手畫波浪底線。
            ctx.strokeStyle = "#F59E0B"; ctx.lineWidth = 4; ctx.lineCap = "round"; ctx.beginPath();
            const uw = Math.min(880, textWidth + 16);
            for (let ux = 0; ux <= uw; ux += 16) { const uy = itemY + 12 + Math.sin(ux / 18) * 3; ux ? ctx.lineTo(96 + ux, uy) : ctx.moveTo(96, uy); }
            ctx.stroke();
          }
          itemY += 44;
        });
        ctx.font = bodyFont(31);
        ctx.fillStyle = pal.ink;
        item.detailLines.forEach((line) => {
          ctx.fillText(line, 100, itemY);
          itemY += 42;
        });
        if (item.exampleLines.length) {
          itemY += 4;
          ctx.strokeStyle = segment.zone.color;
          ctx.lineWidth = 5;
          ctx.beginPath();
          ctx.moveTo(100, itemY - 28);
          ctx.lineTo(100, itemY - 28 + item.exampleLines.length * 38);
          ctx.stroke();
          ctx.font = hand ? `34px ${handwrittenFontStack("term")}` : '28px "StudyNova CJK"';
          ctx.fillStyle = pal.muted;
          item.exampleLines.forEach((line) => {
            ctx.fillText(line, 124, itemY);
            itemY += 38;
          });
        }
        y += item.height;
        if (itemIndex < segment.items.length - 1) {
          ctx.strokeStyle = "rgba(100,116,139,0.22)";
          ctx.lineWidth = 2;
          ctx.beginPath();
          ctx.moveTo(92, y - 8);
          ctx.lineTo(NOTE_IMAGE_WIDTH - 92, y - 8);
          ctx.stroke();
        }
      });
    });

    ctx.fillStyle = pal.accent;
    ctx.font = '700 26px "StudyNova CJK"';
    ctx.fillText("StudyNova", 64, height - 34);
    if (omittedCount && pageIndex === pages.length - 1) {
      ctx.fillStyle = "#64748b";
      ctx.font = '24px "StudyNova CJK"';
      ctx.textAlign = "right";
      ctx.fillText(`另有 ${omittedCount} 項未放進圖片`, NOTE_IMAGE_WIDTH - 64, height - 34);
      ctx.textAlign = "left";
    }
    return canvas.toBuffer("image/png");
  });

  return { images, omittedCount };
}

/** 從產物 body 直接渲染分區圖片（文章預設只放單字／片語／文法／易混淆）。 */
export function renderNoteImagesFromBody(
  title: string,
  body: string,
  options: ParseArtifactImageZonesOptions & { maxPages?: number; wordLimit?: number | null; wordOnly?: boolean; fitAll?: boolean; style?: ArtifactStyle } = {},
): { images: Buffer[]; zones: ArtifactImageZone[]; omittedCount: number } {
  let zones = parseArtifactImageZones(body, options);
  if (options.wordOnly) zones = zones.filter((zone) => zone.kind === "wordbank");
  if (options.wordLimit) {
    let remaining = options.wordLimit;
    zones = zones.map((zone) => {
      if (zone.kind !== "wordbank" && zone.kind !== "phrase") return zone;
      const items = zone.items.slice(0, Math.max(0, remaining));
      remaining -= items.length;
      return { ...zone, items };
    }).filter((zone) => zone.items.length);
  }
  const rendered = renderZonedNoteImages(title, zones, { maxPages: options.maxPages ?? 1, fitAll: options.fitAll, style: options.style });
  return { ...rendered, zones };
}

/**
 * 相容舊呼叫：純條目清單也走分區版面（重點整理區），不再是編號小字清單。
 */
export function renderNoteImageCanvas(title: string, items: string[]): Buffer {
  const cleanItems = items.map((item) => stripEmoji(collapseSplitDigits(item))).filter(Boolean);
  const { images } = renderZonedNoteImages(title, [
    {
      kind: "keypoints",
      title: "重點整理",
      subtitle: "Key Points",
      color: "#0E9F8A",
      softColor: "#EAF7F5",
      items: cleanItems.map((item) => {
        const colon = item.match(/^(.{1,48}?)\s*[：:]\s*(.+)$/);
        return colon ? { term: colon[1], detail: colon[2] } : { term: "", detail: item };
      }),
    },
  ]);
  return images[0];
}

/** 心智圖（canvas 版）：中央主題 + 最多 6 個節點，文字換行不截斷。 */
export function renderMindMapImageCanvas(title: string, items: string[]): Buffer {
  ensureCanvasFont();
  const cleanTitle = stripEmoji(title).slice(0, 22);
  const cleanItems = items.map((item) => stripEmoji(collapseSplitDigits(item))).filter(Boolean).slice(0, 24);
  const canvasHeight = cleanItems.length > 6 ? 900 + Math.ceil((cleanItems.length - 6) / 2) * 300 : 900;
  const canvas = createCanvas(1400, canvasHeight);
  const ctx = canvas.getContext("2d");
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, 1400, canvasHeight);

  const baseCoords: Array<[number, number]> = [[120, 150], [90, 450], [120, 760], [1280, 150], [1310, 450], [1280, 760]];
  const coords: Array<[number, number]> = cleanItems.map((_, i) => i < 6 ? baseCoords[i] : [i % 2 === 0 ? 120 : 1280, 760 + Math.ceil((i - 5) / 2) * 300] as [number, number]);
  ctx.strokeStyle = "#0b7a6b";
  ctx.lineWidth = 5;
  ctx.globalAlpha = 0.75;
  for (const [x, y] of coords.slice(0, cleanItems.length)) {
    ctx.beginPath();
    ctx.moveTo(700, canvasHeight / 2);
    ctx.lineTo(x, y);
    ctx.stroke();
  }
  ctx.globalAlpha = 1;

  ctx.fillStyle = "#fff3a6";
  ctx.strokeStyle = "#1e293b";
  ctx.beginPath();
  ctx.ellipse(700, canvasHeight / 2, 190, 70, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.stroke();
  ctx.font = '34px "StudyNova CJK"';
  ctx.fillStyle = "#1e293b";
  ctx.textAlign = "center";
  ctx.fillText(cleanTitle, 700, canvasHeight / 2 + 12);
  ctx.textAlign = "left";

  ctx.font = '20px "StudyNova CJK"';
  cleanItems.forEach((item, index) => {
    const [x, y] = coords[index];
    const lines = wrapCanvasText(ctx, item, 180);
    const boxHeight = 34 + lines.length * 26;
    ctx.fillStyle = MINDMAP_NODE_COLORS[index % MINDMAP_NODE_COLORS.length];
    ctx.strokeStyle = "#0b7a6b";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.roundRect(x - 100, y - boxHeight / 2, 200, boxHeight, 18);
    ctx.fill();
    ctx.stroke();
    ctx.fillStyle = "#1e293b";
    ctx.textAlign = "center";
    lines.forEach((line, lineIndex) => ctx.fillText(line, x, y - ((lines.length - 1) * 13) + lineIndex * 26 + 7));
    ctx.textAlign = "left";
  });
  return canvas.toBuffer("image/png");
}
