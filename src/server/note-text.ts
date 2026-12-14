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
export function assertArtifactBodyComplete(
  body: string,
  options: { isTranslationArtifact?: boolean; sourceText?: string } = {},
): void {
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
  const placeholderExample = findVocabItemsWithPlaceholderExample(body);
  if (placeholderExample.length) {
    throw new Error(
      `AI 產物單字的例句不可以寫「待補」（例如「${placeholderExample[0].slice(0, 40)}」）。產物任何地方都不可以寫「待補」，例句一定要是文章裡的真實句子，請 AI 從文章裡找真實例句後再匯出。`,
    );
  }
  const invalidExample = findVocabItemsWithInvalidExample(body);
  if (invalidExample.length) {
    throw new Error(
      `AI 產物單字的例句不是文章裡的真實句子（例如「${invalidExample[0].slice(0, 40)}」）。例句一定要是文章裡出現過的英文句子，而且句子裡要有這個單字，請 AI 換成真實例句後再匯出。`,
    );
  }
  if (findWordbankWithoutHeading(body)) {
    throw new Error(
      `AI 產物有單字表，卻沒有單字區標題。請在單字區前面加上「## 單字與片語 Wordbank」標題後再匯出。`,
    );
  }
  const standardsWithoutPopulation = findNumberStandardsWithoutPopulation(body);
  if (standardsWithoutPopulation.length) {
    throw new Error(
      `AI 產物數字標準沒有註明適用對象（例如「${standardsWithoutPopulation[0].slice(0, 40)}」）。原文有寫適用對象就註明（男性／女性／青少年／年齡層等）；原文沒寫就不要把這個數字當成通用標準列出來，也不要寫「待補」或編造適用對象。`,
    );
  }
  if (options.isTranslationArtifact) {
    if (findMissingHighlights(body)) {
      throw new Error(
        `AI 產物是翻譯檔案，卻沒有任何螢光筆標記。請把重點單字、片語和重點用 ==...== 包起來後再匯出。`,
      );
    }
    if (findMissingGrammarSection(body)) {
      throw new Error(
        `AI 產物是翻譯檔案，卻沒有文法結構。請加上「## 文法結構」，從文章裡挑 2 到 4 個重點文法再匯出。`,
      );
    }
    if (findMissingConfusedSection(body)) {
      throw new Error(
        `AI 產物是翻譯檔案，卻沒有易混淆提醒。請加上「## 易混淆」，列出文章裡容易混淆的單字或片語再匯出。`,
      );
    }
    if (options.sourceText?.trim()) {
      const notInSource = findWordsNotInSource(body, options.sourceText);
      if (notInSource.length) {
        throw new Error(
          `AI 產物單字「${notInSource.slice(0, 3).join("、")}」沒有出現在文章裡，卻混在文章的單字區。請把文章以外的單字移到「### 補充單字」小節並註明來源，或直接刪掉。`,
        );
      }
    }
  }
}

const VOCAB_SECTION_RE = /單字|片語|詞彙|vocabulary|wordbank/i;
/** 單字區的標題：含單字／片語／詞彙／Wordbank 的標題行，或以 ： 結尾的同類行。 */
const isVocabSectionHeading = (line: NoteLine): boolean =>
  (line.kind === "h" || /[：:]\s*$/.test(line.text)) && VOCAB_SECTION_RE.test(line.text);
/** 補充單字區的標題：文章以外的單字只能放在這裡。 */
const SUPPLEMENT_HEADING_RE = /補充單字|額外單字|延伸單字|補充詞彙/;
/** 不是單字條目的行（文法、易混淆說明等），就算長得像「詞：解釋」也不算單字。 */
const NON_VOCAB_LINE_RE = /^(易混淆|文法|句型|語法|注意|提醒|補充單字|重點|小結)/;
/** 英文字開頭的單字條目：word：中文意思（例句：…）或 word（詞性）中文意思。冒號後面一定要有中文（意思），英文引言不會被誤認。 */
function isLatinVocabItem(text: string): boolean {
  if (NON_VOCAB_LINE_RE.test(text)) return false;
  const colon = text.match(/^([A-Za-z][A-Za-z'’\- ]{0,28})(?:\s*（[^）]{1,12}）)?\s*[：:]\s*(.*)$/);
  if (colon) {
    if (/ vs |／|、/.test(colon[1])) return false;
    return /[\u4e00-\u9fff]/.test(colon[2]);
  }
  const paren = text.match(/^([A-Za-z][A-Za-z'’\- ]{0,28})\s*（[^）]{1,12}）\s*([\u4e00-\u9fff])/);
  return Boolean(paren && !/ vs |／|、/.test(paren[1]));
}
/** 中文字開頭的單字條目：只在單字區裡才算（避免「運動科學家：…」這種小標被誤認）。 */
function isCjkVocabItem(text: string): boolean {
  if (NON_VOCAB_LINE_RE.test(text)) return false;
  return (
    /^[\u4e00-\u9fff]{1,6}(?:\s*（[^）]{1,12}）)?\s*[：:]\s*[\u4e00-\u9fff]/.test(text) ||
    /^[\u4e00-\u9fff]{1,6}\s*（[^）]{1,12}）\s*[\u4e00-\u9fff]/.test(text)
  );
}

export type FoundVocabItem = { text: string; index: number; section: string };

/**
 * 找出內文裡所有的單字條目（回傳文字、行號、所在區段標題）。
 * 英文字開頭的條目在全文都認得出來；中文字開頭的條目只在單字區裡認；
 * 遇到第一行不符合格式的行就結束該單字區。2026-12-06 上傳的 PDF 單字表
 * 沒有標題，舊版「只在標題下找」永遠找不到，才讓沒例句的單字表溜出去。
 */
export function findVocabItems(body: string): FoundVocabItem[] {
  const lines = parseNoteMarkdown(body);
  const items: FoundVocabItem[] = [];
  let inSection = false;
  let section = "";
  // 數字標準段落（例如「檢測標準（男性）」下的 Front Plank：60 秒）長得像
  // 「word：中文」，但那是標準不是單字：不要把標準行誤認成沒有例句的單字條目。
  let inStandardsSection = false;
  for (let index = 0; index < lines.length; index++) {
    const line = lines[index];
    if (isVocabSectionHeading(line)) {
      inSection = true;
      section = line.text;
      inStandardsSection = false;
      continue;
    }
    if (line.kind === "h") {
      inSection = false;
      section = line.text;
      inStandardsSection = /標準|檢測/.test(line.text);
      continue;
    }
    if (!inStandardsSection && isLatinVocabItem(line.text)) {
      items.push({ text: line.text, index, section });
      continue;
    }
    if (inSection && isCjkVocabItem(line.text)) {
      items.push({ text: line.text, index, section });
      continue;
    }
    if (inSection) inSection = false;
  }
  return items;
}

const VOCAB_EXAMPLE_RE = /例句|出處/;

/**
 * 找出單字條目裡沒有出處例句的項目（回傳違規的項目文字，最多 3 條）。
 * 規則來源：產物規則「單字要附出處例句」——2026-12-06 上傳的 PDF 單字表 5 項全都
 * 沒有例句，這個檢查就是為了擋下這種成品。
 */
export function findVocabItemsWithoutExample(body: string): string[] {
  const bad: string[] = [];
  for (const item of findVocabItems(body)) {
    if (!VOCAB_EXAMPLE_RE.test(item.text)) bad.push(item.text);
    if (bad.length >= 3) break;
  }
  return bad;
}

/** 從單字條目裡抽出（例句：…）的內容；沒有例句標記就回傳 null。 */
export function extractVocabExample(itemText: string): string | null {
  const paren = itemText.match(/[（(]\s*(?:例句|出處)[：:]\s*([^）)]*)[）)]/);
  if (paren) return paren[1].trim();
  const bare = itemText.match(/(?:例句|出處)[：:]\s*(.+)$/);
  return bare ? bare[1].trim() : null;
}

/** 從單字條目裡抽出（易混淆：…）的內容；沒有就回傳 null。 */
export function extractVocabConfused(itemText: string): string | null {
  const match = itemText.match(/[（(]\s*易混淆[：:]\s*([^）)]*)[）)]/);
  return match ? match[1].trim() : null;
}

const PLACEHOLDER_EXAMPLE_RE = /待補|待定|TBD|未提供|暫無|待填|尚待補充/;
/** 例句是不是占位文字（待補、未提供這類），而不是真實句子。 */
export function isPlaceholderExample(example: string): boolean {
  return PLACEHOLDER_EXAMPLE_RE.test(example ?? "");
}

/**
 * 例句裡有沒有這個單字（不分大小寫，允許常見詞形變化：加 s/es/ed/ing/d/e）。
 * 片語先比整句，再比其中每個長度 >= 4 的詞。
 */
export function exampleContainsWord(example: string, word: string): boolean {
  const lower = (example ?? "").toLowerCase();
  const target = (word ?? "").toLowerCase().trim();
  if (!target) return false;
  if (lower.includes(target)) return true;
  const parts = target.split(/[\s\-]+/).filter((part) => part.length >= 4);
  for (const part of parts) {
    if (lower.includes(part)) return true;
    const stem = part.replace(/(ing|ed|es|s|e)$/, "");
    if (stem.length >= 4 && lower.includes(stem)) return true;
  }
  return false;
}

/** 單字條目開頭的英文單字或片語（「· specific：…」→ "specific"）。 */
export function vocabItemWord(itemText: string): string {
  const match = itemText.match(/^([A-Za-z][A-Za-z'’\- ]{0,28})(?:\s*（[^）]{1,12}）)?\s*[：:]/);
  if (match) return match[1].trim();
  const paren = itemText.match(/^([A-Za-z][A-Za-z'’\- ]{0,28})\s*（[^）]{1,12}）/);
  return paren ? paren[1].trim() : "";
}

/** 例句是不是文章裡的真實英文句子：夠長、有英文字母、而且句子裡有這個單字。 */
export function isRealEnglishExample(example: string, word: string): boolean {
  const text = (example ?? "").trim();
  if (text.length < 8) return false;
  if (!/[A-Za-z]/.test(text)) return false;
  return exampleContainsWord(text, word);
}

/**
 * 找出例句寫了占位文字的單字條目（回傳違規的項目文字，最多 3 條）。
 * 根因：2026-12-06 上傳的 PDF 裡 funeral、ankle 等 7 個單字全寫「（例句：待補，青少年）」——
 * 舊規則叫 AI 不知道就寫「待補」，AI 把它套到例句上。現在產物任何地方都不准寫「待補」。
 */
export function findVocabItemsWithPlaceholderExample(body: string): string[] {
  const bad: string[] = [];
  for (const item of findVocabItems(body)) {
    const example = extractVocabExample(item.text);
    if (example !== null && isPlaceholderExample(example)) bad.push(item.text);
    if (bad.length >= 3) break;
  }
  return bad;
}

/**
 * 找出例句不是真實句子的單字條目（回傳違規的項目文字，最多 3 條）：
 * 例句太短、沒有英文字母（例如只寫「青少年」）、或句子裡根本沒有這個單字。
 */
export function findVocabItemsWithInvalidExample(body: string): string[] {
  const bad: string[] = [];
  for (const item of findVocabItems(body)) {
    const example = extractVocabExample(item.text);
    if (example === null) continue;
    if (isPlaceholderExample(example)) continue;
    if (!isRealEnglishExample(example, vocabItemWord(item.text))) bad.push(item.text);
    if (bad.length >= 3) break;
  }
  return bad;
}

/** 有單字條目，卻沒有任何單字區標題（Wordbank 標題）——2026-12-06 上傳的 PDF 就是這樣。 */
export function findWordbankWithoutHeading(body: string): boolean {
  const items = findVocabItems(body);
  if (!items.length) return false;
  const lines = parseNoteMarkdown(body);
  for (let i = 0; i < items[0].index; i++) {
    if (isVocabSectionHeading(lines[i])) return false;
  }
  return true;
}

/** 產物裡完全沒有 ==...== 螢光標記。 */
export function findMissingHighlights(body: string): boolean {
  return parseNoteMarkdown(body).every((line) => line.highlights.length === 0);
}

/** 產物裡沒有文法結構小節（文法／句型／語法／時態）。 */
export function findMissingGrammarSection(body: string): boolean {
  return !parseNoteMarkdown(body).some((line) => /文法|句型|語法|時態|grammar/i.test(line.text));
}

/** 產物裡沒有易混淆小節。 */
export function findMissingConfusedSection(body: string): boolean {
  return !parseNoteMarkdown(body).some((line) => /易混淆|易混|混淆|confus/i.test(line.text));
}

export type WordbankItem = { word: string; meaning: string; example: string; confused?: string };

/**
 * 把單字區解析成結構化資料（給手寫筆記渲染用：單字／片語要能畫成筆記，
 * 不能只是一串沒有結構的文字）。
 */
export function parseWordbankItems(body: string): WordbankItem[] {
  const items: WordbankItem[] = [];
  for (const found of findVocabItems(body)) {
    const text = found.text;
    const match = text.match(/^([A-Za-z][A-Za-z'’\- ]{0,28})(?:\s*（[^）]{1,12}）)?\s*[：:]\s*(.*)$/);
    if (!match) continue;
    const word = match[1].trim();
    const rest = match[2] ?? "";
    const example = extractVocabExample(text) ?? "";
    const confused = extractVocabConfused(text) ?? undefined;
    const meaning = rest
      .replace(/[（(]\s*(?:例句|出處|易混淆)[：:][^）)]*[）)]/g, "")
      .replace(/\s{2,}/g, " ")
      .trim();
    items.push({ word, meaning, example, ...(confused ? { confused } : {}) });
  }
  return items;
}

/**
 * 找出沒有出現在原文裡、卻混在文章單字區的單字（回傳單字，最多 5 個）。
 * 放在「補充單字／額外單字／延伸單字」小節的單字不檢查；沒有原文可對照時
 * 回傳空陣列（不擋），只靠提示詞要求 AI 只列文章裡的單字。
 */
export function findWordsNotInSource(body: string, sourceText: string): string[] {
  const source = (sourceText ?? "").toLowerCase();
  if (!source.trim()) return [];
  const bad: string[] = [];
  for (const found of findVocabItems(body)) {
    if (SUPPLEMENT_HEADING_RE.test(found.section)) continue;
    const word = vocabItemWord(found.text);
    if (!word) continue;
    if (!exampleContainsWord(source, word) && !bad.includes(word)) bad.push(word);
    if (bad.length >= 5) break;
  }
  return bad;
}

const POPULATION_TERMS = [
  "男性", "女性", "男生", "女生", "男人", "女人", "男女", "成年", "成人", "青少年", "兒童",
  "國中", "高中", "大學", "初學者", "進階", "運動員", "一般人", "學生", "老人", "長者",
  "孕婦", "年齡層", "全齡", "所有人", "每個人",
];
const POPULATION_AGE_RE = /\d+\s*(?:-|~|～|至)?\s*\d*\s*歲/;
const STANDARD_UNIT_RE = /\d+\s*(秒|下|次|公斤|kg|公尺|分鐘|組)/;
const STANDARD_CLAIM_RE = /(目標|標準|至少|門檻|合格|及格|達標)/;

function hasPopulation(text: string): boolean {
  // 「待補」不是適用對象：產物任何地方都不准寫「待補」，寫了視同沒註明。
  return POPULATION_AGE_RE.test(text) || POPULATION_TERMS.some((term) => text.includes(term));
}

/**
 * 找出沒有註明適用對象的數字標準行（回傳 parseNoteMarkdown 的行索引）。
 * 只抓真正的數字主張：數字＋單位，而且該行寫了目標／標準／至少等字眼，
 * 或位在標題含「標準」的段落裡。單獨一個「運動科學標準」標題本身不是
 * 數字主張，不會被抓；標題或往前 3 行有適用對象（男性／青少年／年齡等）
 * 就算有註明。只檢查數字標準，不檢查讀書計畫那種「今日目標」。
 */
function findNumberStandardLineIndexes(body: string): number[] {
  const lines = parseNoteMarkdown(body);
  const bad: number[] = [];
  let sectionHeading = "";
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const isHeading = line.kind === "h" || /[：:]\s*$/.test(line.text);
    if (isHeading) {
      sectionHeading = line.text;
      continue;
    }
    if (!STANDARD_UNIT_RE.test(line.text)) continue;
    // 帶原文脈絡的數字（文章提到／研究顯示／受試者平均）是引用，不是通用標準，不抓。
    if (/(文章提到|原文提到|研究顯示|受試者|專家表示|報告指出)/.test(line.text)) continue;
    const isClaim = STANDARD_CLAIM_RE.test(line.text) || sectionHeading.includes("標準");
    if (!isClaim) continue;
    // 脈絡只看本段落：往前最多 3 行，遇到標題就停，上一段的適用對象不算數。
    const contextLines: string[] = [sectionHeading];
    for (let k = i; k >= 0 && contextLines.length <= 4; k--) {
      if (k < i && (lines[k].kind === "h" || /[：:]\s*$/.test(lines[k].text))) break;
      contextLines.push(lines[k].text);
    }
    const context = contextLines.join("\n");
    if (!hasPopulation(context)) bad.push(i);
  }
  return bad;
}

/** 找出數字標準沒有註明適用對象的行（回傳違規行文字，最多 3 條）。 */
export function findNumberStandardsWithoutPopulation(body: string): string[] {
  const lines = parseNoteMarkdown(body);
  return findNumberStandardLineIndexes(body).slice(0, 3).map((i) => lines[i].text);
}

/**
 * 自動修復：拿掉沒有註明適用對象的數字標準行，其餘內容照常匯出，
 * 不要為了少數幾行讓整份產物建立失敗。原文沒寫適用對象時，
 * 寧可不列這個數字，也不要編造適用對象或寫「待補」。
 * 段落因此變空時，連「標準」標題一起拿掉，不留孤兒標題。
 */
export function sanitizeNumberStandardsWithoutPopulation(body: string): { body: string; removed: string[] } {
  const badIndexes = new Set(findNumberStandardLineIndexes(body));
  if (!badIndexes.size) return { body, removed: [] };
  const rawLines = body.replace(/\r/g, "").split("\n");
  const removed: string[] = [];
  const kept: string[] = [];
  let parsedIndex = -1;
  for (const raw of rawLines) {
    const parsed = parseNoteMarkdown(raw)[0];
    if (parsed) parsedIndex += 1;
    if (parsed && badIndexes.has(parsedIndex)) {
      removed.push(parsed.text);
      continue;
    }
    kept.push(raw);
  }
  // 拿掉變成空段落的「標準」標題。
  const result: string[] = [];
  for (let i = 0; i < kept.length; i++) {
    const parsed = parseNoteMarkdown(kept[i])[0];
    const isStandardHeading = parsed && (parsed.kind === "h" || /[：:]\s*$/.test(parsed.text)) && parsed.text.includes("標準");
    if (isStandardHeading) {
      let hasContent = false;
      for (let k = i + 1; k < kept.length; k++) {
        const next = parseNoteMarkdown(kept[k])[0];
        if (!next) continue;
        if (next.kind === "h" || /[：:]\s*$/.test(next.text)) break;
        hasContent = true;
        break;
      }
      if (!hasContent) continue;
    }
    result.push(kept[i]);
  }
  return { body: result.join("\n").replace(/\n{3,}/g, "\n\n").trim(), removed };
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
