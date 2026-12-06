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
import { PDFDocument, rgb, type PDFFont } from "pdf-lib";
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
  extractHighlights,
  findIncompleteFinalLine,
  findNumberStandardsWithoutPopulation,
  findVocabItemsWithoutExample,
  parseNoteMarkdown,
  stripEmoji,
  wrapLine,
  wrapMeasuredText,
  type NoteLine,
} from "./note-text";

export {
  assertArtifactBodyComplete,
  collapseSplitDigits,
  extractHighlights,
  findIncompleteFinalLine,
  findNumberStandardsWithoutPopulation,
  findVocabItemsWithoutExample,
  parseNoteMarkdown,
  stripEmoji,
  wrapLine,
  wrapMeasuredText,
  resolveArtifactKind,
} from "./note-text";
export type { ArtifactKind, NoteLine } from "./note-text";

export async function renderArtifactPdf(title: string, body: string): Promise<Buffer> {
  assertArtifactBodyComplete(body);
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
  let page = pdf.addPage([595, 842]);
  let y = 800;

  const newPage = () => {
    page = pdf.addPage([595, 842]);
    y = 800;
  };
  const drawRun = (text: string, size: number, xStart: number) => {
    let x = xStart;
    let run = "";
    let runUsesMath = false;
    const flush = () => {
      if (!run) return;
      const runFont = runUsesMath ? mathFont : font;
      page.drawText(run, { x, y, size, font: runFont, color: rgb(0.08, 0.12, 0.22) });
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
  const drawWrapped = (line: NoteLine, size: number, xStart: number, maxWidth: number, lineHeight: number) => {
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
      drawRun(wrapped, size, xStart);
      searchFrom = end;
      y -= lineHeight;
    }
  };

  // 標題行：太長會自動換到第二行，不再被頁面右緣切掉。
  y = drawWrappedText(page, font, `StudyNova · ${safeTitle}`, margin, y, 16, contentWidth, rgb(0.08, 0.12, 0.22), 22, () => {
    newPage();
    return page;
  });
  y -= 8;

  for (const line of safeLines) {
    if (line.kind === "h") {
      y -= 8;
      drawWrapped(line, 14, margin, contentWidth, 20);
      y -= 4;
    } else if (line.kind === "li") {
      if (y < 48) newPage();
      page.drawText("•", { x: margin, y, size: 11, font, color: rgb(0.08, 0.12, 0.22) });
      drawWrapped(line, 11, margin + 14, contentWidth - 14, 17);
    } else {
      drawWrapped(line, 11, margin, contentWidth, 17);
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

const NOTE_COLORS = ["#fff3a6", "#c8f7e2", "#ffd6e7", "#cfe4ff"];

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
  ctx.fillStyle = "#fffef7";
  ctx.fillRect(0, 0, width, height);
  for (const lineY of textLineYs) {
    ctx.strokeStyle = "#b8d5e6";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.moveTo(80, lineY + 24);
    ctx.lineTo(1120, lineY + 24);
    ctx.stroke();
  }

  ctx.font = titleFont;
  ctx.fillStyle = "#263b66";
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
      ctx.fillStyle = "#263b66";
      ctx.fillText(text, 100, y);
      y += 62;
    });
    y += 24;
  });

  ctx.fillStyle = "#ffd6e7";
  ctx.strokeStyle = "#c46b91";
  ctx.lineWidth = 3;
  ctx.beginPath();
  ctx.roundRect(870, 42, 240, 58, 28);
  ctx.fill();
  ctx.stroke();
  ctx.font = '24px "StudyNova CJK"';
  ctx.fillStyle = "#7b3456";
  ctx.textAlign = "center";
  ctx.fillText("加油學習", 990, 78);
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
  ctx.fillStyle = "#fffdf5";
  ctx.fillRect(0, 0, 1400, 900);

  const coords: Array<[number, number]> = [[120, 150], [90, 450], [120, 760], [1280, 150], [1310, 450], [1280, 760]];
  ctx.strokeStyle = "#8b6f47";
  ctx.lineWidth = 5;
  ctx.globalAlpha = 0.75;
  for (const [x, y] of coords.slice(0, cleanItems.length)) {
    ctx.beginPath();
    ctx.moveTo(700, 450);
    ctx.lineTo(x, y);
    ctx.stroke();
  }
  ctx.globalAlpha = 1;

  ctx.fillStyle = "#ffe79a";
  ctx.strokeStyle = "#8b6f47";
  ctx.beginPath();
  ctx.ellipse(700, 450, 190, 70, 0, 0, Math.PI * 2);
  ctx.fill();
  ctx.stroke();
  ctx.font = '34px "StudyNova CJK"';
  ctx.fillStyle = "#25324a";
  ctx.textAlign = "center";
  ctx.fillText(cleanTitle, 700, 462);
  ctx.textAlign = "left";

  ctx.font = '20px "StudyNova CJK"';
  cleanItems.forEach((item, index) => {
    const [x, y] = coords[index];
    const lines = wrapCanvasText(ctx, item, 180);
    const boxHeight = 34 + lines.length * 26;
    ctx.fillStyle = "#d9f3ff";
    ctx.strokeStyle = "#6487a0";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.roundRect(x - 100, y - boxHeight / 2, 200, boxHeight, 18);
    ctx.fill();
    ctx.stroke();
    ctx.fillStyle = "#25324a";
    ctx.textAlign = "center";
    lines.forEach((line, lineIndex) => ctx.fillText(line, x, y - ((lines.length - 1) * 13) + lineIndex * 26 + 7));
    ctx.textAlign = "left";
  });
  return canvas.toBuffer("image/png");
}
