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

export type NoteLine = { kind: "h" | "p" | "li"; text: string; level: number };

const EMOJI_RE = /[\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{2B00}-\u{2BFF}\u{FE0F}\u{200D}]/gu;

export function stripEmoji(text: string): string {
  return text.replace(EMOJI_RE, "").replace(/\s{2,}/g, " ").trim();
}

/**
 * 防禦性修正：數字被拆散（例如 "6 0"）時合併回來。
 * 只處理「單個數字 + 一個空格 + 單個數字」，不會動到 "1 000" 或日期這種多位數。
 */
export function collapseSplitDigits(text: string): string {
  return text.replace(/(?<!\d)(\d) (\d)(?!\d)/g, "$1$2");
}

function stripInlineMarkdown(text: string): string {
  return text
    .replace(/\*\*([^*]+)\*\*/g, "$1")
    .replace(/__([^_]+)__/g, "$1")
    .replace(/`([^`]+)`/g, "$1")
    .replace(/\[([^\]]+)\]\([^)]+\)/g, "$1")
    .trim();
}

/** 把 AI 回傳的 Markdown 內文轉成渲染用的行，不再把 ###、** 原樣印出。 */
export function parseNoteMarkdown(body: string): NoteLine[] {
  const lines: NoteLine[] = [];
  for (const raw of body.replace(/\r/g, "").split("\n")) {
    const line = raw.trim();
    if (!line) continue;
    const heading = line.match(/^(#{1,4})\s+(.*)$/);
    if (heading) {
      lines.push({ kind: "h", text: stripEmoji(stripInlineMarkdown(heading[2])), level: heading[1].length });
      continue;
    }
    const bullet = line.match(/^[-*•]\s+(.*)$/);
    if (bullet) {
      lines.push({ kind: "li", text: stripEmoji(stripInlineMarkdown(bullet[1])), level: 1 });
      continue;
    }
    const numbered = line.match(/^\d+[.)]\s+(.*)$/);
    if (numbered) {
      lines.push({ kind: "li", text: stripEmoji(stripInlineMarkdown(numbered[1])), level: 1 });
      continue;
    }
    lines.push({ kind: "p", text: stripEmoji(stripInlineMarkdown(line)), level: 1 });
  }
  return lines.filter((line) => line.text.length > 0);
}

/** 用字型實際寬度換行：中文一個字約一個字寬，英文按比例算，不再固定 72 字切行。 */
export function wrapLine(text: string, font: PDFFont, size: number, maxWidth: number): string[] {
  const lines: string[] = [];
  let current = "";
  for (const char of Array.from(text)) {
    const next = current + char;
    if (font.widthOfTextAtSize(next, size) <= maxWidth || current === "") {
      current = next;
    } else {
      lines.push(current);
      current = char;
    }
  }
  if (current) lines.push(current);
  return lines.length ? lines : [""];
}

const TERMINAL_PUNCT = new Set(["。", "！", "？", "!", "?", "…", "」", "』", "）", ")", "”", "’", "；", ";", "：", ":"]);

/**
 * 檢查內文最後一句是不是被截斷的殘句。
 * 規則：最後一行是長句（>=20 字）、含有逗號、沒有冒號開頭的條列格式、
 * 且結尾不是句號類標點。符合就回傳那一行，匯出端要拒絕並請 AI 繼續寫完。
 * 單字條列（短、含：）與標準數字行（短）不會誤判。
 */
export function findIncompleteFinalLine(body: string): string | null {
  const lines = parseNoteMarkdown(body);
  if (!lines.length) return null;
  const last = lines[lines.length - 1];
  if (last.kind !== "p") return null;
  const text = last.text;
  if (text.length < 20) return null;
  if (TERMINAL_PUNCT.has(text[text.length - 1])) return null;
  if (!text.includes("，")) return null;
  if (text.slice(0, 15).includes("：") || text.slice(0, 15).includes(":")) return null;
  return text;
}

/** 匯出前檢查：殘句就直接拒絕，不要把沒寫完的筆記存成檔案。 */
export function assertArtifactBodyComplete(body: string): void {
  const bad = findIncompleteFinalLine(body);
  if (bad) {
    throw new Error(
      `AI 產物內容尚未寫完，最後一句被截斷（「${bad.slice(0, 40)}……」）。請請 AI 說「繼續」把內容寫完後再匯出，不要直接匯出殘缺的筆記。`,
    );
  }
}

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

  const drawWrapped = (text: string, size: number, xStart: number, maxWidth: number, lineHeight: number) => {
    for (const wrapped of wrapLine(text, font, size, maxWidth)) {
      if (y < 48) newPage();
      drawRun(wrapped, size, xStart);
      y -= lineHeight;
    }
  };

  // 標題行
  if (y < 48) newPage();
  drawRun(`StudyNova · ${safeTitle}`, 16, margin);
  y -= 30;

  for (const line of safeLines) {
    if (line.kind === "h") {
      y -= 8;
      drawWrapped(line.text, 14, margin, contentWidth, 20);
      y -= 4;
    } else if (line.kind === "li") {
      if (y < 48) newPage();
      page.drawText("•", { x: margin, y, size: 11, font, color: rgb(0.08, 0.12, 0.22) });
      drawWrapped(line.text, 11, margin + 14, contentWidth - 14, 17);
    } else {
      drawWrapped(line.text, 11, margin, contentWidth, 17);
    }
  }
  return Buffer.from(await pdf.save());
}

let cjkCanvasFontRegistered = false;

function ensureCanvasFont(): void {
  if (cjkCanvasFontRegistered) return;
  const registered = GlobalFonts.registerFromPath(cjkFontPath(), "StudyNova CJK");
  if (!registered) throw new Error("無法註冊 StudyNova CJK Canvas 字型");
  cjkCanvasFontRegistered = true;
}

function wrapCanvasText(ctx: { measureText: (text: string) => { width: number } }, text: string, maxWidth: number): string[] {
  const lines: string[] = [];
  let current = "";
  for (const char of Array.from(text)) {
    const next = current + char;
    if (ctx.measureText(next).width <= maxWidth || current === "") {
      current = next;
    } else {
      lines.push(current);
      current = char;
    }
  }
  if (current) lines.push(current);
  return lines.length ? lines : [""];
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
