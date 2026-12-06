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

export type NoteLine = {
  kind: "h" | "p" | "li";
  text: string;
  level: number;
  /** 螢光標記在 text 裡的區間（已去掉 == 標記後的座標）；PDF 會在這些區間畫螢光底。 */
  highlights: Array<{ start: number; end: number }>;
};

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

/**
 * 從已去 Markdown 標記的文字裡抽出螢光標記 ==...==，回傳去掉標記的文字與標記區間。
 * 沒有標記時回傳空陣列；只有成對的 == 才算標記，單獨的 ==（例如算式）會原樣保留。
 */
export function extractHighlights(text: string): { text: string; highlights: Array<{ start: number; end: number }> } {
  const highlights: Array<{ start: number; end: number }> = [];
  let out = "";
  const pattern = /==([^=]+)==/g;
  let last = 0;
  let match: RegExpExecArray | null;
  while ((match = pattern.exec(text))) {
    out += text.slice(last, match.index);
    const start = out.length;
    out += match[1];
    if (out.length > start) highlights.push({ start, end: out.length });
    last = match.index + match[0].length;
  }
  out += text.slice(last);
  return { text: out, highlights };
}

/** 把 AI 回傳的 Markdown 內文轉成渲染用的行，不再把 ###、** 原樣印出。 */
export function parseNoteMarkdown(body: string): NoteLine[] {
  const lines: NoteLine[] = [];
  for (const raw of body.replace(/\r/g, "").split("\n")) {
    const line = raw.trim();
    if (!line) continue;
    const heading = line.match(/^(#{1,4})\s+(.*)$/);
    if (heading) {
      const parsed = extractHighlights(stripEmoji(stripInlineMarkdown(heading[2])));
      lines.push({ kind: "h", text: parsed.text, level: heading[1].length, highlights: parsed.highlights });
      continue;
    }
    const bullet = line.match(/^[-*•]\s+(.*)$/);
    if (bullet) {
      const parsed = extractHighlights(stripEmoji(stripInlineMarkdown(bullet[1])));
      lines.push({ kind: "li", text: parsed.text, level: 1, highlights: parsed.highlights });
      continue;
    }
    const numbered = line.match(/^\d+[.)]\s+(.*)$/);
    if (numbered) {
      const parsed = extractHighlights(stripEmoji(stripInlineMarkdown(numbered[1])));
      lines.push({ kind: "li", text: parsed.text, level: 1, highlights: parsed.highlights });
      continue;
    }
    const parsed = extractHighlights(stripEmoji(stripInlineMarkdown(line)));
    lines.push({ kind: "p", text: parsed.text, level: 1, highlights: parsed.highlights });
  }
  return lines.filter((line) => line.text.length > 0);
}

const LATIN_WORD = /[A-Za-z0-9]/;

/** 在一段文字裡找最後一個自然斷行點（空白或句尾標點之後的位置），沒有就回傳 -1。 */
function lastBreakOpportunity(text: string): number {
  let at = -1;
  for (let i = 0; i < text.length; i++) {
    if (text[i] === " " || CLOSING_PUNCT.has(text[i])) at = i + 1;
  }
  return at;
}

/**
 * 用實際寬度換行（width 函式由呼叫端提供：PDF 用 font.widthOfTextAtSize，
 * canvas 用 ctx.measureText().width）。
 * - 英文字不會從中間切開：整組拉到下一行。
 * - 句尾標點不會出現在行首：直接留在上一行，寧可稍微超出寬度。
 * - 行滿時優先在最後一個自然斷行點（空白或 、，。；：！？之後）斷開，而不是
 *   在行寬上限處硬切：中文詞（例如「肌肉」）不會被從中間切成兩行。
 */
export function wrapMeasuredText(measure: (text: string) => number, text: string, maxWidth: number): string[] {
  const lines: string[] = [];
  let current = "";
  let breakAt = -1;
  for (const char of Array.from(text)) {
    const next = current + char;
    if (current === "" || measure(next) <= maxWidth || CLOSING_PUNCT.has(char)) {
      current = next;
      if (char === " " || CLOSING_PUNCT.has(char)) breakAt = current.length;
      continue;
    }
    if (breakAt > 0 && breakAt < current.length) {
      const head = current.slice(0, breakAt);
      if (head.trim().length > 0) {
        lines.push(head);
        current = current.slice(breakAt) + char;
        breakAt = lastBreakOpportunity(current);
        continue;
      }
    }
    if (LATIN_WORD.test(char) && LATIN_WORD.test(current[current.length - 1])) {
      const match = current.match(/[A-Za-z0-9]+$/);
      if (match && match.index !== undefined && match.index > 0) {
        lines.push(current.slice(0, match.index));
        current = match[0] + char;
        breakAt = lastBreakOpportunity(current);
        continue;
      }
    }
    lines.push(current);
    current = char;
    breakAt = lastBreakOpportunity(current);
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
      `AI 產物內容尚未寫完，最後一句被截斷（「${bad.slice(0, 40)}……」）。請 AI 說「繼續」把內容寫完後再匯出，不要直接匯出殘缺的筆記。`,
    );
  }
  const vocabWithoutExample = findVocabItemsWithoutExample(body);
  if (vocabWithoutExample.length) {
    throw new Error(
      `AI 產物單字缺少出處例句（例如「${vocabWithoutExample[0].slice(0, 40)}」）。單字一律要寫成「· word：中文意思（例句：出處原文句子）」，請 AI 補上例句後再匯出，不要匯出沒有例句的單字表。`,
    );
  }
  const standardsWithoutPopulation = findNumberStandardsWithoutPopulation(body);
  if (standardsWithoutPopulation.length) {
    throw new Error(
      `AI 產物數字標準沒有註明適用對象（例如「${standardsWithoutPopulation[0].slice(0, 40)}」）。請註明適用對象（男性／女性／青少年等），不知道就寫「待補」，不要編造數字標準。`,
    );
  }
}

const VOCAB_SECTION_RE = /單字|片語|詞彙|vocabulary/i;
/** 有冒號的格式：word：中文意思（例句：出處原文句子） */
const VOCAB_ITEM_COLON_RE = /^(?:[A-Za-z][A-Za-z'’\- ]{0,28}|[\u4e00-\u9fff]{1,6})(?:\s*（[^）]{1,12}）)?\s*[：:]/;
/** 沒冒號但有詞性括號的舊格式：word（形容詞）中文意思——詞性括號是必要條件，否則一般句子也會被誤認。 */
const VOCAB_ITEM_PAREN_RE = /^(?:[A-Za-z][A-Za-z'’\- ]{0,28}|[\u4e00-\u9fff]{1,6})\s*（[^）]{1,12}）\s*[\u4e00-\u9fff]/;
const isVocabItem = (text: string): boolean => VOCAB_ITEM_COLON_RE.test(text) || VOCAB_ITEM_PAREN_RE.test(text);
const VOCAB_EXAMPLE_RE = /例句|出處/;

/**
 * 找出單字區裡沒有出處例句的項目（回傳違規的項目文字，最多 3 條）。
 * 單字區 = 標題或行尾含「單字／片語／詞彙」的行，往下連續符合「詞：解釋」格式的行；
 * 遇到第一行不符合格式的行就結束該區。沒有單字區時回傳空陣列。
 * 規則來源：產物規則「單字要附出處例句」——2026-12-06 上傳的 PDF 單字表 5 項全都
 * 沒有例句，這個檢查就是為了擋下這種成品。
 */
export function findVocabItemsWithoutExample(body: string): string[] {
  const lines = parseNoteMarkdown(body);
  const bad: string[] = [];
  let inSection = false;
  for (const line of lines) {
    if (!inSection) {
      if (VOCAB_SECTION_RE.test(line.text) && (line.kind === "h" || /[：:]\s*$/.test(line.text))) {
        inSection = true;
      }
      continue;
    }
    if (!isVocabItem(line.text)) break;
    if (!VOCAB_EXAMPLE_RE.test(line.text)) bad.push(line.text);
    if (bad.length >= 3) break;
  }
  return bad;
}

const POPULATION_TERMS = [
  "男性", "女性", "男生", "女生", "男人", "女人", "成年", "青少年", "兒童",
  "國中", "高中", "大學", "初學者", "進階", "運動員", "一般人", "學生",
];
const STANDARD_UNIT_RE = /\d+\s*(秒|下|次|公斤|kg|公尺|分鐘|組)/;
const STANDARD_LINE_RE = /(目標|標準)/;

/**
 * 找出數字標準沒有註明適用對象的行（回傳違規行，最多 3 條）。
 * 兩種形狀都檢查：(1) 含「目標／標準」＋數字單位的行，看該行與往前 3 行有沒有
 * 適用對象或「待補」；(2) 標題含「標準」的段落，整段有數字單位卻沒有適用對象或
 * 「待補」。只檢查數字標準，不檢查讀書計畫那種「今日目標」。
 */
export function findNumberStandardsWithoutPopulation(body: string): string[] {
  const lines = parseNoteMarkdown(body);
  const bad: string[] = [];
  const hasPopulation = (text: string): boolean =>
    text.includes("待補") || POPULATION_TERMS.some((term) => text.includes(term));
  const pushUnique = (text: string): void => {
    if (bad.length < 3 && !bad.includes(text)) bad.push(text);
  };
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (STANDARD_LINE_RE.test(line.text) && STANDARD_UNIT_RE.test(line.text)) {
      const context = lines.slice(Math.max(0, i - 3), i + 1).map((l) => l.text).join("\n");
      if (!hasPopulation(context)) pushUnique(line.text);
    }
  }
  let sectionStart = -1;
  const checkSection = (end: number): void => {
    if (sectionStart < 0) return;
    const section = lines.slice(sectionStart, end);
    const heading = section[0].text;
    if (!heading.includes("標準")) return;
    const sectionText = section.map((l) => l.text).join("\n");
    if (STANDARD_UNIT_RE.test(sectionText) && !hasPopulation(sectionText)) {
      pushUnique(heading);
    }
  };
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const isHeading = line.kind === "h" || /[：:]\s*$/.test(line.text);
    if (isHeading) {
      checkSection(i);
      sectionStart = i;
    }
  }
  checkSection(lines.length);
  return bad;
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
