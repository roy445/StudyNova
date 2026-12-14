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

const LOGO_PATH = join(process.cwd(), "public", "brand", "studynova-logo-square-192.png");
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
  let page = pdf.addPage([595, 842]);
  let y = 800;

  /** 每頁右下角的淡淡 StudyNova 標誌浮水印（跟資料匯出 PDF 同一套做法）。 */
  const stampWatermark = (target: ReturnType<PDFDocument["addPage"]>) => {
    if (logoImage) target.drawImage(logoImage, { x: 485, y: 34, width: 72, height: 72, opacity: 0.2 });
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
  y = drawWrappedText(page, font, `StudyNova · ${safeTitle}`, margin, y, 16, titleWidth, rgb(0.043, 0.478, 0.42), 26, () => {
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
      drawSticker(kind, startX + index * (stickerSize + stickerGap), 800 - stickerSize);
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

function wrapCanvasText(ctx: { measureText: (text: string) => { width: number } }, text: string, maxWidth: number): string[] {
  return wrapMeasuredText((value) => ctx.measureText(value).width, text, maxWidth);
}

const NOTE_COLORS = ["#fff3a6", "#d9f2ee", "#e3f3fb", "#fef3c7"]; // 網站配色：標準螢光黃 + 薄荷綠淡 + 天空藍淡 + 琥珀淡
const MINDMAP_NODE_COLORS = ["#e3f3fb", "#d9f2ee", "#fef3c7", "#ffe4e0", "#eaf7f5", "#fff3a6"]; // 心智圖節點：網站淡色循環

/**
 * 手寫風格筆記圖（canvas 版）。
 * 螢光底寬度 = 實測文字寬度 + 留白；長句自動換行，不再截斷到 62 字；
 * 畫布高度依內容增長，最少 1600。
 */
export function renderNoteImageCanvas(title: string, items: string[]): Buffer {
  ensureCanvasFont();
  const cleanTitle = stripEmoji(title);
  const cleanItems = items.map((item) => stripEmoji(collapseSplitDigits(item))).filter(Boolean);
  const width = 1200;
  const titleFont = '38px "StudyNova CJK"';
  const bodyFont = '28px "StudyNova CJK"';

  // 先量好所有行，才能決定畫布高度。
  const measure = createCanvas(10, 10).getContext("2d");
  measure.font = titleFont;
  const titleLines = wrapCanvasText(measure, cleanTitle, 760);
  measure.font = bodyFont;
  const itemLines = cleanItems.map((item) => wrapCanvasText(measure, item, 1020));
  const bodyHeight = itemLines.reduce((sum, lines) => sum + lines.length * 62 + 24, 0);
  const height = Math.max(1600, 210 + titleLines.length * 52 + bodyHeight + 140);

  // 先算出每一行文字的 baseline，讓橫線對齊文字，不再用固定 100px 格線亂切文字。
  const textLineYs: number[] = [];
  titleLines.forEach((_, index) => textLineYs.push(80 + index * 52));
  let bodyY = 210 + titleLines.length * 52;
  itemLines.forEach((lines) => {
    lines.forEach(() => {
      textLineYs.push(bodyY);
      bodyY += 62;
    });
    bodyY += 24;
  });

  const canvas = createCanvas(width, height);
  const ctx = canvas.getContext("2d");
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, width, height);
  for (const lineY of textLineYs) {
    ctx.strokeStyle = "#e2e8f0";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(80, lineY + 24);
    ctx.lineTo(1120, lineY + 24);
    ctx.stroke();
  }

  ctx.font = titleFont;
  ctx.fillStyle = "#1e293b";
  titleLines.forEach((line, index) => ctx.fillText(line, 80, 80 + index * 52));

  ctx.font = bodyFont;
  let y = 210 + titleLines.length * 52;
  cleanItems.forEach((item, index) => {
    const lines = itemLines[index];
    lines.forEach((line, lineIndex) => {
      const text = lineIndex === 0 ? `${index + 1}. ${line}` : line;
      const textWidth = ctx.measureText(text).width;
      ctx.fillStyle = NOTE_COLORS[index % NOTE_COLORS.length];
      ctx.globalAlpha = 0.72;
      ctx.beginPath();
      ctx.roundRect(88, y - 34, Math.min(1010, textWidth + 30), 36, 10);
      ctx.fill();
      ctx.globalAlpha = 1;
      ctx.fillStyle = "#1e293b";
      ctx.fillText(text, 100, y);
      y += 62;
    });
    y += 24;
  });

  ctx.fillStyle = "#0e9f8a";
  ctx.strokeStyle = "#1e293b";
  ctx.lineWidth = 3;
  ctx.beginPath();
  ctx.roundRect(870, 42, 240, 58, 28);
  ctx.fill();
  ctx.stroke();
  ctx.font = '24px "StudyNova CJK"';
  ctx.fillStyle = "#ffffff";
  ctx.textAlign = "center";
  ctx.fillText("StudyNova", 990, 78);
  ctx.textAlign = "left";
  return canvas.toBuffer("image/png");
}

/** 心智圖（canvas 版）：中央主題 + 最多 6 個節點，文字換行不截斷。 */
export function renderMindMapImageCanvas(title: string, items: string[]): Buffer {
  ensureCanvasFont();
  const cleanTitle = stripEmoji(title).slice(0, 22);
  const cleanItems = items.map((item) => stripEmoji(collapseSplitDigits(item))).filter(Boolean).slice(0, 6);
  const canvas = createCanvas(1400, 900);
  const ctx = canvas.getContext("2d");
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, 1400, 900);

  const coords: Array<[number, number]> = [[120, 150], [90, 450], [120, 760], [1280, 150], [1310, 450], [1280, 760]];
  ctx.strokeStyle = "#0b7a6b";
  ctx.lineWidth = 5;
  ctx.globalAlpha = 0.75;
  for (const [x, y] of coords.slice(0, cleanItems.length)) {
    ctx.beginPath();
    ctx.moveTo(700, 450);
    ctx.lineTo(x, y);
    ctx.stroke();
  }
  ctx.globalAlpha = 1;

  ctx.fillStyle = "#fff3a6";
  ctx.strokeStyle = "#1e293b";
  ctx.beginPath();
  ctx.ellipse(700, 450, 190, 70, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.stroke();
  ctx.font = '34px "StudyNova CJK"';
  ctx.fillStyle = "#1e293b";
  ctx.textAlign = "center";
  ctx.fillText(cleanTitle, 700, 462);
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
