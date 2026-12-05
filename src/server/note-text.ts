/**
 * 純文字工具：AI 產物、資料匯出、錯誤報告、管理員分析 PDF 共用。
 * 這個檔案沒有任何執行期依賴（只有 pdf-lib 的型別），所以瀏覽器端
 * （管理員分析頁）也可以直接 import，不會把伺服器程式碼包進前端。
 *
 * 修掉的同一類問題：
 * - 固定字數切行（舊的 72 字、46 字、125 字切法）→ 用字型實際寬度換行。
 * - 換行把英文字從中間切開（"specific" → "specif c"）。
 * - 換行把句號、逗號丟到下一行開頭，變成孤兒標點。
 * - 標題只畫一行，太長就被頁面右緣切掉。
 */

import type { PDFFont, PDFPage } from "pdf-lib";

export type NoteLine = { kind: "h" | "p" | "li"; text: string; level: number };

export type ArtifactKind = "pdf" | "handwritten_note" | "mind_map";

/** 句尾標點：換行時不可以出現在下一行開頭，寧可讓上一行稍微超出。 */
export const CLOSING_PUNCT = new Set([
  "。", "、", "，", "！", "？", "；", "：", "」", "』", "）", "”", "’",
  "!", "?", ";", ":", ")", ".", ",",
]);

const TERMINAL_PUNCT = new Set([
  "。", "！", "？", "!", "?", "…", "」", "』", "）", ")", "”", "’",
  "；", ";", "：", ":",
]);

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

const LATIN_WORD = /[A-Za-z0-9]/;

/**
 * 用實際寬度換行（width 函式由呼叫端提供：PDF 用 font.widthOfTextAtSize，
 * canvas 用 ctx.measureText().width）。
 * - 英文字不會從中間切開：整組拉到下一行。
 * - 句尾標點不會出現在行首：直接留在上一行，寧可稍微超出寬度。
 */
export function wrapMeasuredText(measure: (text: string) => number, text: string, maxWidth: number): string[] {
  const lines: string[] = [];
  let current = "";
  for (const char of Array.from(text)) {
    const next = current + char;
    if (current === "" || measure(next) <= maxWidth || CLOSING_PUNCT.has(char)) {
      current = next;
      continue;
    }
    if (LATIN_WORD.test(char) && LATIN_WORD.test(current[current.length - 1])) {
      const match = current.match(/[A-Za-z0-9]+$/);
      if (match && match.index !== undefined && match.index > 0) {
        lines.push(current.slice(0, match.index));
        current = match[0] + char;
        continue;
      }
    }
    lines.push(current);
    current = char;
  }
  if (current) lines.push(current);
  return lines.length ? lines : [""];
}

/** PDF 版換行：用字型實際寬度量，不再固定字數切行。 */
export function wrapLine(text: string, font: PDFFont, size: number, maxWidth: number): string[] {
  return wrapMeasuredText((value) => font.widthOfTextAtSize(value, size), text, maxWidth);
}

/**
 * 在 PDF 上畫一段可能需要換行的文字（例如標題），回傳畫完後的 y。
 * 太長的標題會自動換到第二行，不再被頁面右緣切掉。
 */
export function drawWrappedText(
  page: PDFPage,
  font: PDFFont,
  text: string,
  x: number,
  y: number,
  size: number,
  maxWidth: number,
  color: NonNullable<NonNullable<Parameters<PDFPage["drawText"]>[1]>["color"]>,
  lineHeight: number,
  newPage: () => PDFPage,
): number {
  let currentY = y;
  let currentPage = page;
  for (const line of wrapLine(text, font, size, maxWidth)) {
    if (currentY < 48) {
      currentPage = newPage();
      currentY = 800;
    }
    currentPage.drawText(line, { x, y: currentY, size, font, color });
    currentY -= lineHeight;
  }
  return currentY;
}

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

/**
 * 產物種類以學生的話為準，AI 選錯時由伺服器端糾正。
 * 學生說「圖片／手寫／手繪／做成圖」卻拿到 PDF，就是這個函式要擋的情況。
 * 明確要求轉成 PDF（做成 PDF／匯出 PDF）時 PDF 優先；說心智圖時心智圖優先。
 */
export function resolveArtifactKind(kind: string, userText: string): ArtifactKind {
  const text = userText ?? "";
  if (/做成\s*PDF|轉成\s*PDF|匯出\s*PDF|輸出\s*PDF|PDF\s*檔|PDF\s*檔案/i.test(text)) return "pdf";
  if (/心智圖|思維導圖|mind\s*map/i.test(text)) return "mind_map";
  if (/圖片|手寫|手繪|做成圖|生圖|畫一張|生成圖|插圖|圖像/.test(text)) return "handwritten_note";
  if (/PDF|pdf|ＰＤＦ|下載|檔案|文件/.test(text)) return "pdf";
  if (kind === "image") return "handwritten_note";
  if (kind === "pdf" || kind === "handwritten_note" || kind === "mind_map") return kind;
  return "handwritten_note";
}
