import fs from "node:fs";
import path from "node:path";
import { and, asc, count, desc, eq, inArray, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "@/db";
import { examVocabularyImportJobs, examVocabularyItems, examVocabularySets, examVocabularyUnits, jobQueue, quizAttempts, quizzes, reviewItems } from "@/db/schema";
import { recordReviewOutcome } from "../review-service";
import { bumpAchievement, grantLearningReward, progressActivities, progressDailyTask } from "../economy";
import { recordStudy } from "../study-record-service";
import { ratingForVocabAnswer, type VocabReviewProgress } from "@/lib/vocab-review";
import { summarizeSetProgress, type ExamVocabProgress } from "@/lib/exam-vocabulary-review";
import { route, type RouteDef } from "../router";
import { fail, notFound } from "../core";
import { deleteObject, putObject, readObject } from "../storage";
import { embedCjkFont, embedMathFont, hasCjkGlyph, hasMathGlyph, sanitizeTextForCjkPdf } from "../cjk-font";
import { writeAudit } from "../audit";
import { queue } from "../queue";
import { normalizeKkPhonetic } from "../pronunciation";

const setId = z.string().uuid();
const unitId = z.string().uuid();
type ExtractedWord = { word?: string; meaning?: string; partOfSpeech?: string; phonetic?: string; phrase?: string; phraseMeaning?: string; example?: string; exampleZh?: string };

function normalizeWord(value: unknown) {
  return String(value ?? "").trim().toLowerCase().replace(/\s+/g, " ").slice(0, 160);
}
function isDisplayableMeaning(value: unknown) {
  const text = String(value ?? "").trim();
  return Boolean(text) && !/不確定|不清楚|看不清|待確認|無法辨識|unknown|unclear|\?{1,}/i.test(text);
}
function uniqueUnits(units: Array<typeof examVocabularyUnits.$inferSelect>) {
  const seen = new Set<string>();
  return units.filter((unit) => { const key = unit.title.trim().toLowerCase(); if (seen.has(key)) return false; seen.add(key); return true; });
}
function publicSet(row: typeof examVocabularySets.$inferSelect, unitCount: number, itemCount: number, progress?: ReturnType<typeof summarizeSetProgress>) {
  return { id: row.id, title: row.title, description: row.description, examLabel: row.examLabel, enabled: row.enabled, published: row.published, unitCount, itemCount, progress };
}
async function getSet(id: string, publicOnly = false) {
  const row = (await db.select().from(examVocabularySets).where(and(eq(examVocabularySets.id, id), publicOnly ? and(eq(examVocabularySets.enabled, true), eq(examVocabularySets.published, true)) : undefined)).limit(1))[0];
  if (!row) throw notFound("找不到段考單字總範圍");
  return row;
}
/**
 * 補充／小提點只讀既有 metadata，不杜撰內容。正式欄位是
 * metadata.importantInfo；supplement / tip(s) / note(s) 是匯出列曾用過的
 * 別名，一併檢查，任一有非空字串就顯示，全部沒有就整欄隱藏。
 */
export function vocabPdfSupplement(metadata: unknown): string {
  if (!metadata || typeof metadata !== "object") return "";
  const record = metadata as Record<string, unknown>;
  for (const key of ["importantInfo", "supplement", "tip", "tips", "note", "notes"]) {
    const value = record[key];
    if (typeof value === "string" && value.trim()) return value.trim();
  }
  return "";
}

/**
 * Landscape A4（842pt）扣左右邊界 24pt 後的欄寬，合計一律 794pt。
 * 補充／片語／例句欄只在真的有資料時出現；整欄都是「—」的欄位
 * 直接隱藏，寬度按比例分給剩下的欄位（單字／中文欄有上限，
 * 多出來的給例句等長內容欄）。
 */
export function vocabPdfColumns(presence: { phrase?: boolean; example?: boolean; tips?: boolean } = {}) {
  const { phrase = true, example = true, tips = true } = presence;
  const specs = [
    { key: "word", label: "英文單字", weight: 150, cap: 190 },
    { key: "meaning", label: "中文意思", weight: 140, cap: 185 },
    ...(phrase ? [{ key: "phrase", label: "相關片語", weight: 155, cap: 215 }] : []),
    ...(example ? [{ key: "example", label: "例句", weight: 210, cap: Number.POSITIVE_INFINITY }] : []),
    ...(tips ? [{ key: "tips", label: "補充／小提點", weight: 125, cap: 175 }] : []),
  ];
  const noWidth = 36;
  let remaining = 794 - noWidth;
  const widths = new Map<string, number>();
  let active = [...specs];
  while (active.length) {
    const totalWeight = active.reduce((sum, spec) => sum + spec.weight, 0);
    const capped = active.filter((spec) => (remaining * spec.weight) / totalWeight > spec.cap);
    if (!capped.length) {
      for (const spec of active) widths.set(spec.key, Math.round((remaining * spec.weight) / totalWeight));
      break;
    }
    for (const spec of capped) {
      widths.set(spec.key, spec.cap);
      remaining -= spec.cap;
    }
    active = active.filter((spec) => !capped.includes(spec));
  }
  const columns = [
    { key: "no", label: "項次", width: noWidth },
    ...specs.map((spec) => ({ key: spec.key, label: spec.label, width: widths.get(spec.key) ?? spec.weight })),
  ];
  // 四捨五入的差額補到最寬的內容欄，總寬精確 794。
  const diff = 794 - columns.reduce((sum, column) => sum + column.width, 0);
  if (diff !== 0) {
    const widest = columns.slice(1).sort((a, b) => b.width - a.width)[0];
    widest.width += diff;
  }
  return columns;
}

/** 音標括號統一成 /.../：原本 [..]、/..／、沒括號、全形斜線都正規化，不改內容。 */
export function normalizeVocabPdfPhonetic(value: unknown): string {
  let text = String(value ?? "").trim().replace(/／/g, "/");
  text = text.replace(/^(?:KK\s*(?:音標)?|音標|IPA)\s*[:：]\s*/iu, "").trim();
  for (let i = 0; i < 3; i += 1) {
    const stripped = text.replace(/^[/[\(（【]\s*/, "").replace(/\s*[/\]\)）】]$/, "").trim();
    if (stripped === text) break;
    text = stripped;
  }
  return text ? `/${text}/` : "";
}

/**
 * fi/ff/fl 等連字（ligature）在子集字型裡會壞掉、字頭被吃掉。
 * 畫字時把 f 與後面的 f/i/l 切成不同 drawText 段落，字型就不會
 * 組成連字 glyph；輸入裡既有的連字字元（ﬁ 等）另外在 safe() 展開。
 */
export function splitVocabPdfLigatures(text: string): string[] {
  const segments: string[] = [];
  let current = "";
  for (const char of text) {
    if (current.endsWith("f") && "fil".includes(char)) {
      segments.push(current);
      current = char;
    } else {
      current += char;
    }
  }
  if (current) segments.push(current);
  return segments;
}

/** 匯出時間固定「YYYY/MM/DD HH:mm」，日期與時間之間必有空格。 */
export function formatVocabPdfExportTime(date = new Date()): string {
  const parts = new Intl.DateTimeFormat("zh-TW", {
    timeZone: "Asia/Taipei",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
    hourCycle: "h23",
  }).formatToParts(date);
  const get = (type: string) => parts.find((part) => part.type === type)?.value ?? "";
  return `${get("year")}/${get("month")}/${get("day")} ${get("hour")}:${get("minute")}`;
}

const VOCAB_PDF_CLOSING_PUNCT = new Set(Array.from("，。、；：！？）」』】》〉…,.!?;:)]}%"));

/**
 * 以實際字型寬度換行（measure 由呼叫端提供）：
 * - 英文以完整單字為單位，只在空格處換行，絕不從單字中間切開；
 *   只有單一 token 本身就比整欄還寬（縮字後仍放不下）時，才在
 *   連字號後、最後才逐字切，保證不溢出、不裁切。
 * - 中文逐字可斷，但句尾標點不落行首。
 * - 不截斷行數：再長的內容都完整排完（跨頁由呼叫端分段）。
 */
export function wrapVocabPdfText(text: string, maxWidth: number, measure: (value: string) => number): string[] {
  const lines: string[] = [];
  const splitLongToken = (token: string) => {
    // 先試著在連字號／斜線後斷，真的不行才逐字切。
    const segments = token.split(/(?<=[-/])/).filter(Boolean);
    const chunks: string[] = [];
    let chunk = "";
    const pushChunk = () => { if (chunk) { chunks.push(chunk); chunk = ""; } };
    for (const segment of segments.length > 1 ? segments : [token]) {
      if (measure(segment) <= maxWidth) {
        if (chunk && measure(chunk + segment) > maxWidth) pushChunk();
        chunk += segment;
        continue;
      }
      pushChunk();
      let piece = "";
      for (const char of segment) {
        if (piece && measure(piece + char) > maxWidth) { chunks.push(piece); piece = ""; }
        piece += char;
      }
      chunk = piece;
    }
    pushChunk();
    return chunks.length ? chunks : [token];
  };
  for (const paragraph of String(text ?? "").replace(/\r/g, "").split("\n")) {
    const tokens = paragraph.match(/\s+|\/[^\s/]+\/|\[[^\s\]]+\]|[A-Za-z0-9À-˿]+(?:['’.-][A-Za-z0-9À-˿]+)*|./gu) ?? [];
    let line = "";
    for (const token of tokens) {
      if (/^\s+$/.test(token)) {
        if (line && !line.endsWith(" ") && measure(`${line} `) <= maxWidth) line += " ";
        continue;
      }
      if (!line.trim()) {
        line = "";
        if (measure(token) <= maxWidth) { line = token; continue; }
        const chunks = splitLongToken(token);
        lines.push(...chunks.slice(0, -1));
        line = chunks[chunks.length - 1] ?? "";
        continue;
      }
      if (measure(line + token) <= maxWidth || VOCAB_PDF_CLOSING_PUNCT.has(token)) {
        line += token;
        continue;
      }
      lines.push(line.trimEnd());
      if (measure(token) <= maxWidth) { line = token; continue; }
      const chunks = splitLongToken(token);
      lines.push(...chunks.slice(0, -1));
      line = chunks[chunks.length - 1] ?? "";
    }
    if (line.trim()) lines.push(line.trimEnd());
  }
  return lines.length ? lines : ["—"];
}

/** 長單字先縮字級塞進欄寬（到 minimum 為止），而不是切斷單字。 */
export function fitVocabPdfFontSize(
  text: string,
  maxWidth: number,
  measureAtSize: (value: string, size: number) => number,
  preferred: number,
  minimum: number,
): number {
  let size = preferred;
  while (size > minimum && measureAtSize(text, size) > maxWidth) size = Math.max(minimum, size - 0.5);
  return size;
}

export async function createExamVocabularyPdf(set: typeof examVocabularySets.$inferSelect, units: Array<typeof examVocabularyUnits.$inferSelect>, items: Array<typeof examVocabularyItems.$inferSelect>) {
  const { PDFDocument, rgb } = await import("pdf-lib");
  const pdf = await PDFDocument.create();
  pdf.setTitle(`StudyNova 單字總匯：${set.title}`);
  pdf.setAuthor("StudyNova 高中英文題庫");
  const font = await embedCjkFont(pdf);
  const mathFont = await embedMathFont(pdf);
  const logoPath = path.join(process.cwd(), "public", "brand", "studynova-logo-sn-mark.png");
  const logo = fs.existsSync(logoPath) ? await pdf.embedPng(fs.readFileSync(logoPath)) : null;
  const unitNames = new Map(units.map((unit) => [unit.id, unit.title]));
  const safe = (value: string) =>
    sanitizeTextForCjkPdf(value.replace(/ﬀ/g, "ff").replace(/ﬁ/g, "fi").replace(/ﬂ/g, "fl").replace(/ﬃ/g, "ffi").replace(/ﬄ/g, "ffl")).text;

  // Landscape A4 學習表。設計原則（2026-12-15 重做）：
  // - 沒有斜向浮水印壓在內容上；品牌只出現在頁首與淡淡的頁尾。
  // - 項次畫在實心圓裡、每列（含跨頁續段）必畫，不經文字換行，
  //   不會被頁首／表頭／分頁吃掉。
  // - 補充欄只在真的有資料時出現；欄寬因此更寬，字級 9pt 起。
  // - 換行用實際字型寬度、英文不切字、內容不截斷；列太高就整列
  //   換頁，單列高過一頁才分段續排。
  const pageWidth = 842;
  const pageHeight = 595;
  const left = 24;
  const bottom = 38;
  // 依單元分組排序（單元順序照 units 陣列、同單元內保持原順序）：
  // 路由是照 sortOrder/單字排序，單元會逐列交錯，逐列畫單元橫條。
  const unitOrder = new Map(units.map((unit, unitIndex) => [unit.id, unitIndex]));
  const orderedItems = items
    .map((item) => ({ item, supplement: vocabPdfSupplement(item.metadata) }))
    .sort((a, b) => (unitOrder.get(a.item.unitId) ?? units.length) - (unitOrder.get(b.item.unitId) ?? units.length));
  const columns = vocabPdfColumns({
    phrase: orderedItems.some(({ item }) => String(item.phrase ?? "").trim() || String(item.phraseMeaning ?? "").trim()),
    example: orderedItems.some(({ item }) => String(item.example ?? "").trim() || String(item.exampleZh ?? "").trim()),
    tips: orderedItems.some(({ supplement }) => Boolean(supplement)),
  });
  const tableWidth = columns.reduce((sum, column) => sum + column.width, 0);
  const cellPadX = 7;
  const cellPadY = 6;
  const lineHeight = 12.8;
  const tableHeaderHeight = 26;
  const unitHeaderHeight = 22;

  const TEAL: [number, number, number] = [0.043, 0.478, 0.42];
  const INK: [number, number, number] = [0.08, 0.12, 0.2];
  const MUTED: [number, number, number] = [0.35, 0.4, 0.5];
  const BORDER: [number, number, number] = [0.79, 0.88, 0.86];

  // 實際寬度量測（逐字快取；CJK 字型與音標用的 math 字型分開量）。
  const widthCache = new Map<string, number>();
  const charWidth = (char: string, size: number) => {
    const key = `${size}:${char}`;
    let width = widthCache.get(key);
    if (width === undefined) {
      const useMath = !hasCjkGlyph(char) && hasMathGlyph(char);
      width = (useMath ? mathFont : font).widthOfTextAtSize(char, size);
      widthCache.set(key, width);
    }
    return width;
  };
  const measure = (text: string, size: number) => Array.from(text).reduce((sum, char) => sum + charWidth(char, size), 0);

  type PdfLine = { text: string; size: number; color: [number, number, number] };
  const wrapCell = (paragraphs: Array<{ text: string; size: number; color: [number, number, number] }>, columnWidth: number): PdfLine[] => {
    const inner = columnWidth - cellPadX * 2;
    const lines: PdfLine[] = [];
    for (const paragraph of paragraphs) {
      if (!paragraph.text.trim()) continue;
      for (const text of wrapVocabPdfText(safe(paragraph.text), inner, (value) => measure(value, paragraph.size))) {
        lines.push({ text, size: paragraph.size, color: paragraph.color });
      }
    }
    return lines.length ? lines : [{ text: "—", size: 9, color: MUTED }];
  };

  const generatedAt = formatVocabPdfExportTime();
  const titleText = safe(`${set.examLabel} | ${set.title}`);
  const titleSize = fitVocabPdfFontSize(titleText, tableWidth, measure, 17, 12);
  const titleLines = wrapVocabPdfText(titleText, tableWidth, (value) => measure(value, titleSize));
  const firstTableTop = pageHeight - 56 - 14 - titleLines.length * (titleSize + 5) - 30;
  const continuationTableTop = pageHeight - 38 - 12;

  let page = pdf.addPage([pageWidth, pageHeight]);
  let y = firstTableTop;

  const drawMixedText = (text: string, x: number, baselineY: number, size: number, color: [number, number, number]) => {
    let cursor = x;
    let run = "";
    let runMath: boolean | null = null;
    const flush = () => {
      if (!run) return;
      const runFont = runMath ? mathFont : font;
      for (const segment of splitVocabPdfLigatures(run)) {
        page.drawText(segment, { x: cursor, y: baselineY, size, font: runFont, color: rgb(...color) });
        cursor += runFont.widthOfTextAtSize(segment, size);
      }
      run = "";
    };
    for (const character of text) {
      const useMath = !hasCjkGlyph(character) && hasMathGlyph(character);
      if (runMath !== null && useMath !== runMath) flush();
      runMath = useMath;
      run += character;
    }
    flush();
    return cursor;
  };

  const drawTableHeader = () => {
    page.drawRectangle({ x: left, y: y - tableHeaderHeight, width: tableWidth, height: tableHeaderHeight, color: rgb(...TEAL) });
    let x = left;
    for (const column of columns) {
      const labelWidth = measure(safe(column.label), 9.5);
      const labelX = column.key === "no" ? x + (column.width - labelWidth) / 2 : x + cellPadX;
      drawMixedText(safe(column.label), labelX, y - 17.5, 9.5, [1, 1, 1]);
      x += column.width;
      if (x < left + tableWidth) page.drawLine({ start: { x, y: y - tableHeaderHeight }, end: { x, y }, thickness: 0.6, color: rgb(0.03, 0.38, 0.33) });
    }
    y -= tableHeaderHeight;
  };

  const drawFirstHeader = () => {
    page.drawRectangle({ x: 0, y: pageHeight - 56, width: pageWidth, height: 56, color: rgb(0.85, 0.95, 0.93) });
    if (logo) page.drawImage(logo, { x: left, y: pageHeight - 49, width: 42, height: 42 });
    drawMixedText(safe("StudyNova 高中英文題庫"), left + 52, pageHeight - 30, 14, TEAL);
    drawMixedText(safe("單字總匯三明治 - 單字總覽表"), left + 52, pageHeight - 46, 9, MUTED);
    let titleY = pageHeight - 56 - 14 - titleSize;
    for (const line of titleLines) {
      drawMixedText(line, left, titleY, titleSize, [0.118, 0.161, 0.231]);
      titleY -= titleSize + 5;
    }
    drawMixedText(
      safe(`共 ${items.length} 個單字／片語 | ${new Set(items.map((item) => item.unitId)).size || units.length} 個單元 | 匯出時間 ${generatedAt}（台灣時間）`),
      left,
      firstTableTop + 18,
      9,
      MUTED,
    );
    page.drawRectangle({ x: left, y: firstTableTop + 6, width: tableWidth, height: 3, color: rgb(0.055, 0.624, 0.541) });
    page.drawRectangle({ x: left, y: firstTableTop + 6, width: 120, height: 3, color: rgb(0.98, 0.78, 0.25) });
    y = firstTableTop;
    drawTableHeader();
  };

  const drawContinuationHeader = () => {
    page.drawRectangle({ x: 0, y: pageHeight - 38, width: pageWidth, height: 38, color: rgb(0.85, 0.95, 0.93) });
    if (logo) page.drawImage(logo, { x: left, y: pageHeight - 33, width: 28, height: 28 });
    drawMixedText(safe("StudyNova 高中英文題庫"), left + 36, pageHeight - 24, 11, TEAL);
    const rightSize = fitVocabPdfFontSize(titleText, 420, measure, 9, 7.5);
    const rightText = measure(titleText, rightSize) <= 420 ? titleText : `${wrapVocabPdfText(titleText, 400, (value) => measure(value, rightSize))[0]}…`;
    drawMixedText(rightText, left + tableWidth - measure(rightText, rightSize), pageHeight - 24, rightSize, MUTED);
    y = continuationTableTop;
    drawTableHeader();
  };

  const newPage = () => {
    page = pdf.addPage([pageWidth, pageHeight]);
    drawContinuationHeader();
  };

  const drawUnitHeader = (unit: string, continued: boolean) => {
    page.drawRectangle({ x: left, y: y - unitHeaderHeight, width: tableWidth, height: unitHeaderHeight, color: rgb(1, 0.95, 0.82), borderColor: rgb(0.9, 0.8, 0.55), borderWidth: 0.5 });
    const label = safe(`單元：${unit}${continued ? "（續）" : ""}`);
    const size = fitVocabPdfFontSize(label, tableWidth - cellPadX * 2, measure, 9.5, 8);
    drawMixedText(label, left + cellPadX, y - 15, size, [0.45, 0.32, 0.05]);
    y -= unitHeaderHeight;
  };

  drawFirstHeader();

  let currentUnit: string | null = null;
  let unitStarted = false;
  for (const [index, { item, supplement }] of orderedItems.entries()) {
    const unit = unitNames.get(item.unitId) ?? "未分類單元";
    let needUnitHeader = unit !== currentUnit;
    if (needUnitHeader) { currentUnit = unit; unitStarted = false; }

    const wordColumn = columns.find((column) => column.key === "word")!;
    const wordInner = wordColumn.width - cellPadX * 2;
    const longestWordToken = Math.max(0, ...safe(item.word || "—").split(/\s+/).map((token) => measure(token, 11.5)));
    const wordSize = longestWordToken > wordInner
      ? fitVocabPdfFontSize(safe(item.word || "—").split(/\s+/).sort((a, b) => measure(b, 11.5) - measure(a, 11.5))[0], wordInner, measure, 11.5, 8)
      : 11.5;
    const metaLines = [
      item.partOfSpeech ? `詞性：${item.partOfSpeech}` : "",
      item.phonetic ? `音標：${normalizeVocabPdfPhonetic(item.phonetic)}` : "",
    ].filter(Boolean);

    const cellParagraphs: Record<string, Array<{ text: string; size: number; color: [number, number, number] }>> = {
      word: [
        { text: item.word || "—", size: wordSize, color: [0.03, 0.38, 0.33] },
        ...metaLines.map((text) => ({ text, size: 8.5, color: MUTED })),
      ],
      meaning: [{ text: item.meaning || "—", size: 9.5, color: INK }],
      phrase: item.phrase
        ? [
            { text: item.phrase, size: 9.5, color: INK },
            ...(item.phraseMeaning ? [{ text: `片語中文：${item.phraseMeaning}`, size: 8.5, color: MUTED }] : []),
          ]
        : [{ text: "—", size: 9, color: MUTED }],
      example: item.example
        ? [
            { text: item.example, size: 9, color: INK },
            ...(item.exampleZh ? [{ text: `例句中文：${item.exampleZh}`, size: 8.5, color: MUTED }] : []),
          ]
        : [{ text: "—", size: 9, color: MUTED }],
      tips: [{ text: supplement || "—", size: 9, color: INK }],
    };
    const cells = columns.map((column) =>
      column.key === "no" ? [] : wrapCell(cellParagraphs[column.key] ?? [{ text: "—", size: 9, color: MUTED }], column.width),
    );
    const totalLines = Math.max(1, ...cells.map((lines) => lines.length));
    const rowHeight = Math.max(38, totalLines * lineHeight + cellPadY * 2);
    const freshRowSpace = continuationTableTop - tableHeaderHeight - unitHeaderHeight - bottom;

    let startLine = 0;
    let continuedChunk = false;
    while (startLine < totalLines) {
      const reserve = needUnitHeader ? unitHeaderHeight : 0;
      const remainingLines = totalLines - startLine;
      const chunkHeightFor = (count: number) => Math.max(38, count * lineHeight + cellPadY * 2);
      // 整列放得進新的一頁、但放不進目前剩餘空間：整列換頁，不切一半。
      if (startLine === 0 && rowHeight > y - reserve - bottom && rowHeight <= freshRowSpace) {
        newPage();
        needUnitHeader = true;
        continue;
      }
      const capacity = Math.floor((y - reserve - bottom - cellPadY * 2) / lineHeight);
      if (capacity < 1 || (remainingLines > capacity && capacity < 3)) {
        newPage();
        needUnitHeader = true;
        continue;
      }
      const chunkLines = Math.min(remainingLines, capacity);
      const chunkHeight = chunkHeightFor(chunkLines);
      if (chunkHeight > y - reserve - bottom) {
        newPage();
        needUnitHeader = true;
        continue;
      }

      if (needUnitHeader) {
        drawUnitHeader(unit, unitStarted);
        unitStarted = true;
        needUnitHeader = false;
      }

      const rowTop = y;
      page.drawRectangle({
        x: left,
        y: rowTop - chunkHeight,
        width: tableWidth,
        height: chunkHeight,
        color: index % 2 === 0 ? rgb(1, 1, 1) : rgb(0.95, 0.98, 0.97),
        borderColor: rgb(...BORDER),
        borderWidth: 0.5,
      });
      // 中文意思欄淡淡螢光底（在文字之下、列底之上）。
      const meaningIndex = columns.findIndex((column) => column.key === "meaning");
      const meaningX = left + columns.slice(0, meaningIndex).reduce((sum, column) => sum + column.width, 0);
      page.drawRectangle({
        x: meaningX + 3,
        y: rowTop - chunkHeight + 3,
        width: columns[meaningIndex].width - 6,
        height: chunkHeight - 6,
        color: rgb(1, 0.96, 0.72),
        opacity: 0.4,
      });

      let x = left;
      columns.forEach((column, columnIndex) => {
        if (column.key === "no") {
          // 項次：實心圓 + 白字置中，每列與每個續段都畫，永遠看得到。
          const label = String(index + 1);
          const numberSize = label.length >= 3 ? 8 : 9.5;
          const centerX = x + column.width / 2;
          const centerY = rowTop - 19;
          page.drawCircle({ x: centerX, y: centerY, size: 11, color: rgb(...TEAL) });
          const labelWidth = measure(label, numberSize);
          page.drawText(label, { x: centerX - labelWidth / 2, y: centerY - numberSize * 0.36, size: numberSize, font, color: rgb(1, 1, 1) });
          if (continuedChunk) {
            const contWidth = measure("續", 7.5);
            drawMixedText("續", centerX - contWidth / 2, centerY - 20, 7.5, MUTED);
          }
        } else {
          const lines = cells[columnIndex].slice(startLine, startLine + chunkLines);
          lines.forEach((line, lineIndex) => {
            drawMixedText(line.text, x + cellPadX, rowTop - cellPadY - lineIndex * lineHeight - line.size, line.size, line.color);
          });
        }
        x += column.width;
        if (x < left + tableWidth) {
          page.drawLine({ start: { x, y: rowTop - chunkHeight }, end: { x, y: rowTop }, thickness: 0.45, color: rgb(...BORDER) });
        }
      });

      y -= chunkHeight;
      startLine += chunkLines;
      if (startLine < totalLines) {
        continuedChunk = true;
        newPage();
        needUnitHeader = true;
      }
    }
  }

  if (!items.length) {
    drawMixedText(safe("這個單字集目前沒有單字。"), left, y - 30, 11, MUTED);
  }

  // 頁尾：淡淡的品牌字 + 頁碼，畫在最後才知道總頁數；不壓內容。
  const pages = pdf.getPages();
  pages.forEach((footerPage, pageIndex) => {
    footerPage.drawLine({ start: { x: left, y: 30 }, end: { x: left + tableWidth, y: 30 }, thickness: 0.5, color: rgb(...BORDER), opacity: 0.7 });
    footerPage.drawText(safe("StudyNova 高中英文題庫"), { x: left, y: 18, size: 7.5, font, color: rgb(...MUTED), opacity: 0.55 });
    const pageLabel = safe(`第 ${pageIndex + 1} / ${pages.length} 頁`);
    footerPage.drawText(pageLabel, {
      x: left + tableWidth - measure(pageLabel, 7.5),
      y: 18,
      size: 7.5,
      font,
      color: rgb(...MUTED),
      opacity: 0.55,
    });
  });

  return Buffer.from(await pdf.save());
}
const createPdf = createExamVocabularyPdf;

export const routes: RouteDef[] = [
  route({ method: "GET", path: "/exam-vocabulary/catalog", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const sets = await db.select().from(examVocabularySets).where(and(eq(examVocabularySets.enabled, true), eq(examVocabularySets.published, true))).orderBy(asc(examVocabularySets.sortOrder), asc(examVocabularySets.createdAt));
    const now = new Date();
    const result = [];
    for (const set of sets) {
      // Units + items + this user's FSRS rows in one batch, so the
      // dashboard renders the catalog AND every set's progress together
      // instead of fanning out one /exam-vocabulary/:id/progress call per
      // set after the catalog arrives. The per-set progress endpoint stays
      // for the exam-vocabulary page and the IELTS/TOEIC zones.
      const [rawUnits, itemRows] = await Promise.all([
        db.select().from(examVocabularyUnits).where(and(eq(examVocabularyUnits.setId, set.id), eq(examVocabularyUnits.enabled, true))).orderBy(asc(examVocabularyUnits.sortOrder), asc(examVocabularyUnits.createdAt)),
        db.select({ id: examVocabularyItems.id }).from(examVocabularyItems).where(eq(examVocabularyItems.setId, set.id)),
      ]);
      const ids = itemRows.map((item) => item.id);
      const reviewRows = ids.length
        ? await db.select().from(reviewItems).where(and(eq(reviewItems.userId, user.userId), eq(reviewItems.contentType, "exam_vocabulary"), inArray(reviewItems.contentId, ids)))
        : [];
      const progressMap: Record<string, VocabReviewProgress> = {};
      for (const row of reviewRows) {
        progressMap[row.contentId] = { dueAt: row.dueAt?.toISOString() ?? null, state: row.state, reps: row.reps, lapses: row.lapses, lastRating: row.lastRating, lastReviewedAt: row.lastReviewedAt?.toISOString() ?? null };
      }
      const byId = new Map(reviewRows.map((row) => [row.contentId, row]));
      const dueCount = ids.filter((id) => { const row = byId.get(id); return !row || row.dueAt <= now; }).length;
      const progress: ExamVocabProgress = { progress: progressMap, dueCount };
      result.push(publicSet(set, uniqueUnits(rawUnits).length, ids.length, summarizeSetProgress(progress, ids.length)));
    }
    return { enabled: result.length > 0, sets: result, totalItems: result.reduce((sum, item) => sum + item.itemCount, 0) };
  }}),
  route({ method: "GET", path: "/exam-vocabulary/:id", auth: "user", handler: async (ctx) => {
    const set = await getSet(ctx.params.id, true);
    const rawUnits = await db.select().from(examVocabularyUnits).where(and(eq(examVocabularyUnits.setId, set.id), eq(examVocabularyUnits.enabled, true))).orderBy(asc(examVocabularyUnits.sortOrder));
    const units = uniqueUnits(rawUnits);
    const items = await db.select().from(examVocabularyItems).where(eq(examVocabularyItems.setId, set.id)).orderBy(asc(examVocabularyItems.sortOrder), asc(examVocabularyItems.word));
    return { set, units, items: items.filter((item) => isDisplayableMeaning(item.meaning)) };
  }}),
  route({ method: "GET", path: "/exam-vocabulary/:id/progress", auth: "user", handler: async (ctx) => {
    const user = ctx.requireUser();
    const set = await getSet(ctx.params.id, true);
    const items = await db.select({ id: examVocabularyItems.id }).from(examVocabularyItems).where(eq(examVocabularyItems.setId, set.id));
    const ids = items.map((item) => item.id);
    const rows = ids.length
      ? await db.select().from(reviewItems).where(and(eq(reviewItems.userId, user.userId), eq(reviewItems.contentType, "exam_vocabulary"), inArray(reviewItems.contentId, ids)))
      : [];
    const progress: Record<string, VocabReviewProgress> = {};
    for (const row of rows) {
      progress[row.contentId] = { dueAt: row.dueAt?.toISOString() ?? null, state: row.state, reps: row.reps, lapses: row.lapses, lastRating: row.lastRating, lastReviewedAt: row.lastReviewedAt?.toISOString() ?? null };
    }
    const now = new Date();
    const byId = new Map(rows.map((row) => [row.contentId, row]));
    const dueCount = ids.filter((id) => { const row = byId.get(id); return !row || row.dueAt <= now; }).length;
    return { progress, dueCount };
  }}),
  route({ method: "POST", path: "/exam-vocabulary/:id/review", auth: "user", rate: { limit: 120, windowSec: 3600, key: "exam-vocabulary-review" }, handler: async (ctx) => {
    const user = ctx.requireUser();
    const set = await getSet(ctx.params.id, true);
    const body = await ctx.json(z.object({ itemId: z.string().uuid(), correct: z.boolean(), mode: z.string().max(20).default("cards"), selfRating: z.enum(["again", "hard", "good", "easy"]).optional() }));
    const item = (await db.select().from(examVocabularyItems).where(and(eq(examVocabularyItems.id, body.itemId), eq(examVocabularyItems.setId, set.id))).limit(1))[0];
    if (!item) throw notFound("找不到這個單字");
    // Exam-vocabulary items live in exam_vocabulary_items, not daily_words, so
    // the quiz /words/answer route (which needs a daily-word row plus a daily
    // unlock) cannot record them. This thin endpoint records the same FSRS
    // outcome under contentType "exam_vocabulary" instead, so progress survives
    // closing the page and the card order can be due-first. The later Mistakes
    // mode can reuse this endpoint plus GET .../progress (lastRating "again").
    const outcome = await recordReviewOutcome({
      userId: user.userId,
      contentType: "exam_vocabulary",
      contentId: item.id,
      rating: ratingForVocabAnswer(body.correct, body.selfRating),
      source: `exam_vocabulary:${body.mode}`,
      metadata: { word: item.word, mode: body.mode, setId: set.id },
    });
    const state: VocabReviewProgress | null = outcome
      ? { dueAt: outcome.dueAt?.toISOString() ?? null, state: outcome.state, reps: outcome.reps, lapses: outcome.lapses, lastRating: outcome.lastRating, lastReviewedAt: outcome.lastReviewedAt?.toISOString() ?? null }
      : null;
    return { item: state, nextReviewAt: state?.dueAt ?? null };
  }}),
  route({ method: "POST", path: "/exam-vocabulary/:id/mock-exam", auth: "user", rate: { limit: 20, windowSec: 3600, key: "exam-vocabulary-mock-exam" }, handler: async (ctx) => {
    const user = ctx.requireUser();
    const set = await getSet(ctx.params.id, true);
    const body = await ctx.json(z.object({ total: z.number().int().min(1).max(100), correct: z.number().int().min(0).max(100), durationSec: z.number().int().min(0).max(36000).default(0) }));
    if (body.correct > body.total) throw fail("REQ_VALIDATION", { message: "答對題數不能超過總題數" });
    // quizAttempts.quizId is NOT NULL, so a mock exam needs a quiz row. One
    // per user + set is reused across attempts (source marks it as a vocab
    // mock exam, questionIds stays empty: the cloze questions are generated
    // client-side per attempt and each answer is already recorded to FSRS
    // through POST .../review while the exam runs).
    const title = `段考單字模擬考：${set.title}`;
    let quiz = (await db.select().from(quizzes).where(and(eq(quizzes.userId, user.userId), eq(quizzes.source, "exam_vocabulary_mock"), eq(quizzes.title, title))).orderBy(desc(quizzes.createdAt)).limit(1))[0];
    if (!quiz) quiz = (await db.insert(quizzes).values({ userId: user.userId, title, subject: "英文", source: "exam_vocabulary_mock", timeLimitSec: Math.max(body.durationSec, 60), questionIds: [], visibility: "private" }).returning())[0];
    const score = Math.round((body.correct / body.total) * 1000) / 10;
    const attempt = (await db.insert(quizAttempts).values({ quizId: quiz.id, userId: user.userId, status: "submitted", score, total: body.total, correctCount: body.correct, durationSec: body.durationSec, submittedAt: new Date() }).returning())[0];
    // Mirror the normal quiz-submit reward path so a mock exam counts like a quiz.
    const reward = await grantLearningReward({ userId: user.userId, nova: 10 + Math.round(score / 10), reason: `完成段考單字模擬考：${set.title}`, idempotencyKey: `quiz:${attempt.id}` });
    await progressDailyTask(user.userId, "quiz", 1);
    await progressActivities(user.userId, "quiz", 1);
    await recordStudy({ userId: user.userId, kind: "quiz", subject: "英文", minutes: Math.max(1, Math.round(body.durationSec / 60)), detail: { score, setId: set.id } });
    const totalAttempts = await db.select({ c: sql<number>`count(*)::int` }).from(quizAttempts).where(and(eq(quizAttempts.userId, user.userId), eq(quizAttempts.status, "submitted")));
    await bumpAchievement(user.userId, "quiz_count", totalAttempts[0]?.c ?? 1);
    return { attempt, score, correct: body.correct, total: body.total, reward };
  }}),
  route({ method: "GET", path: "/exam-vocabulary/:id/pdf", auth: "user", handler: async (ctx) => {
    const set = await getSet(ctx.params.id, true);
    const rawUnits = await db.select().from(examVocabularyUnits).where(eq(examVocabularyUnits.setId, set.id)).orderBy(asc(examVocabularyUnits.sortOrder));
    const units = uniqueUnits(rawUnits);
    const requestedUnit = ctx.query.get("unitId");
    const unitFilter = requestedUnit && units.some((item) => item.id === requestedUnit) ? requestedUnit : null;
    const items = await db.select().from(examVocabularyItems).where(and(eq(examVocabularyItems.setId, set.id), unitFilter ? eq(examVocabularyItems.unitId, unitFilter) : undefined)).orderBy(asc(examVocabularyItems.sortOrder), asc(examVocabularyItems.word));
    const pdf = await createPdf(set, unitFilter ? units.filter((item) => item.id === unitFilter) : units, items);
    return new Response(pdf, { headers: { "content-type": "application/pdf", "content-disposition": `attachment; filename*=UTF-8''${encodeURIComponent(`StudyNova_單字總匯_${set.title}.pdf`)}` } });
  }}),
  route({ method: "GET", path: "/admin/exam-vocabulary", auth: "admin", handler: async () => {
    // Consume a few pending OCR jobs on page load/manual refresh so old queued jobs cannot remain stuck forever.
    await queue().drain(20);
    const sets = await db.select().from(examVocabularySets).orderBy(asc(examVocabularySets.sortOrder), asc(examVocabularySets.createdAt));
    const result = [];
    for (const set of sets) {
      const units = await db.select().from(examVocabularyUnits).where(eq(examVocabularyUnits.setId, set.id)).orderBy(asc(examVocabularyUnits.sortOrder));
      const items = await db.select({ id: examVocabularyItems.id, sourceFile: examVocabularyItems.sourceFile, word: examVocabularyItems.word, meaning: examVocabularyItems.meaning, partOfSpeech: examVocabularyItems.partOfSpeech, phonetic: examVocabularyItems.phonetic, phrase: examVocabularyItems.phrase, phraseMeaning: examVocabularyItems.phraseMeaning, example: examVocabularyItems.example, exampleZh: examVocabularyItems.exampleZh, metadata: examVocabularyItems.metadata }).from(examVocabularyItems).where(eq(examVocabularyItems.setId, set.id));
      const jobs = await db.select({ id: examVocabularyImportJobs.id, filename: examVocabularyImportJobs.filename, status: examVocabularyImportJobs.status, progress: examVocabularyImportJobs.progress, accepted: examVocabularyImportJobs.accepted, skipped: examVocabularyImportJobs.skipped, errorMessage: examVocabularyImportJobs.errorMessage, objectId: examVocabularyImportJobs.objectId }).from(examVocabularyImportJobs).where(eq(examVocabularyImportJobs.setId, set.id)).orderBy(desc(examVocabularyImportJobs.createdAt));
      type SourceDetail = { id: string; word: string; meaning: string; partOfSpeech: string; phonetic: string; phrase: string; phraseMeaning: string; example: string; exampleZh: string; importantInfo?: string };
      const sourceMap = new Map<string, { filename: string; jobId: string; itemCount: number; objectIds: string[]; status: string; progress: number; accepted: number; skipped: number; errorMessage: string; items: SourceDetail[] }>();
      for (const item of items) {
        const filename = item.sourceFile || "未命名來源";
        const current = sourceMap.get(filename) ?? { filename, jobId: "", itemCount: 0, objectIds: [], status: "completed", progress: 100, accepted: 0, skipped: 0, errorMessage: "", items: [] };
        current.itemCount += 1;
        current.items.push({ id: item.id, word: item.word, meaning: item.meaning, partOfSpeech: item.partOfSpeech, phonetic: normalizeKkPhonetic(item.phonetic), phrase: item.phrase, phraseMeaning: item.phraseMeaning, example: item.example, exampleZh: item.exampleZh, importantInfo: typeof item.metadata?.importantInfo === "string" ? item.metadata.importantInfo : "" });
        const objectId = typeof item.metadata?.objectId === "string" ? item.metadata.objectId : "";
        if (objectId && !current.objectIds.includes(objectId)) current.objectIds.push(objectId);
        sourceMap.set(filename, current);
      }
      for (const job of jobs) {
        const current = sourceMap.get(job.filename) ?? { filename: job.filename, jobId: job.id, itemCount: 0, objectIds: [], status: job.status, progress: job.progress, accepted: 0, skipped: 0, errorMessage: job.errorMessage, items: [] };
        current.jobId = job.id; current.status = job.status; current.progress = Math.max(current.progress, job.progress); current.accepted += job.accepted; current.skipped += job.skipped; current.errorMessage = job.errorMessage || current.errorMessage;
        if (!current.objectIds.includes(job.objectId)) current.objectIds.push(job.objectId);
        sourceMap.set(job.filename, current);
      }
      result.push({ ...set, units, itemCount: items.length, sources: Array.from(sourceMap.values()) });
    }
    return { sets: result };
  }}),
  route({ method: "POST", path: "/admin/exam-vocabulary", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const body = await ctx.json(z.object({ title: z.string().min(1).max(160), description: z.string().max(2000).default(""), examLabel: z.string().max(120).default("英文段考"), sortOrder: z.number().int().default(0) }));
    const row = (await db.insert(examVocabularySets).values({ ...body, createdBy: admin.userId }).returning())[0];
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "set.create", resourceId: row.id, ip: ctx.ip });
    return { set: row };
  }}),
  route({ method: "POST", path: "/admin/exam-vocabulary/:id/units", auth: "admin", handler: async (ctx) => {
    const body = await ctx.json(z.object({ title: z.string().min(1).max(160), description: z.string().max(1000).default(""), sortOrder: z.number().int().default(0) }));
    await getSet(ctx.params.id);
    const row = (await db.insert(examVocabularyUnits).values({ ...body, setId: ctx.params.id }).returning())[0];
    return { unit: row };
  }}),
  route({ method: "POST", path: "/admin/exam-vocabulary/:id/items", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const body = await ctx.json(z.object({
      unitId: unitId.optional(),
      unitTitle: z.string().trim().min(1).max(160).default("第一單元"),
      word: z.string().trim().min(1).max(160),
      meaning: z.string().trim().max(1000).default(""),
      partOfSpeech: z.string().trim().max(80).default(""),
      phonetic: z.string().trim().max(160).default(""),
      phrase: z.string().trim().max(300).default(""),
      phraseMeaning: z.string().trim().max(1000).default(""),
      example: z.string().trim().max(1200).default(""),
      exampleZh: z.string().trim().max(1200).default(""),
      importantInfo: z.string().trim().max(2000).default(""),
    }));
    const unit = body.unitId
      ? (await db.select().from(examVocabularyUnits).where(and(eq(examVocabularyUnits.id, body.unitId), eq(examVocabularyUnits.setId, set.id))).limit(1))[0]
      : (await db.select().from(examVocabularyUnits).where(and(eq(examVocabularyUnits.setId, set.id), eq(examVocabularyUnits.title, body.unitTitle))).orderBy(asc(examVocabularyUnits.sortOrder), asc(examVocabularyUnits.createdAt)).limit(1))[0];
    if (!unit) throw notFound("找不到指定單元");
    const normalizedWord = normalizeWord(body.word);
    const existing = (await db.select({ id: examVocabularyItems.id }).from(examVocabularyItems).where(and(eq(examVocabularyItems.setId, set.id), eq(examVocabularyItems.word, normalizedWord))).limit(1))[0];
    if (existing) throw fail("ADMIN_TEXTBOOK_REQUEST_INVALID", { message: `「${body.word}」已存在，沒有重複新增。` });
    const row = (await db.insert(examVocabularyItems).values({
      setId: set.id,
      unitId: unit.id,
      word: normalizedWord,
      meaning: body.meaning,
      partOfSpeech: body.partOfSpeech,
      phonetic: normalizeKkPhonetic(body.phonetic),
      phrase: body.phrase,
      phraseMeaning: body.phraseMeaning,
      example: body.example,
      exampleZh: body.exampleZh,
      sourceFile: "手動新增",
      metadata: { source: "manual", importantInfo: body.importantInfo, createdBy: admin.userId },
    }).returning())[0];
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "item.manual_create", resourceId: row.id, ip: ctx.ip, metadata: { setId: set.id, unitId: unit.id, word: row.word } });
    return { item: row, unit };
  }}),
  route({ method: "PATCH", path: "/admin/exam-vocabulary/:id", auth: "admin", handler: async (ctx) => {
    const body = await ctx.json(z.object({ title: z.string().min(1).max(160).optional(), description: z.string().max(2000).optional(), examLabel: z.string().max(120).optional(), enabled: z.boolean().optional(), published: z.boolean().optional(), sortOrder: z.number().int().optional() }));
    const rows = await db.update(examVocabularySets).set({ ...body, updatedAt: new Date() }).where(eq(examVocabularySets.id, ctx.params.id)).returning();
    if (!rows[0]) throw notFound("找不到段考單字總範圍");
    return { set: rows[0] };
  }}),
  route({ method: "DELETE", path: "/admin/exam-vocabulary/:id/units/:unitId", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const unit = (await db.select().from(examVocabularyUnits).where(and(eq(examVocabularyUnits.id, ctx.params.unitId), eq(examVocabularyUnits.setId, set.id))).limit(1))[0];
    if (!unit) throw notFound("找不到指定單元");
    const jobs = await db.select({ id: examVocabularyImportJobs.id, objectId: examVocabularyImportJobs.objectId }).from(examVocabularyImportJobs).where(eq(examVocabularyImportJobs.unitId, unit.id));
    const queueKeys = jobs.map((job) => `exam-vocabulary-import:${job.id}`);
    for (const job of jobs) await deleteObject(job.objectId, admin.userId, true).catch(() => undefined);
    if (queueKeys.length) await db.delete(jobQueue).where(inArray(jobQueue.uniqueKey, queueKeys));
    await db.delete(examVocabularyUnits).where(eq(examVocabularyUnits.id, unit.id));
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "unit.delete", resourceId: unit.id, ip: ctx.ip, metadata: { setId: set.id, title: unit.title, jobs: jobs.length } });
    return { deleted: true, unitId: unit.id, title: unit.title, jobsDeleted: jobs.length };
  }}),
  route({ method: "DELETE", path: "/admin/exam-vocabulary/:id", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const jobs = await db.select({ id: examVocabularyImportJobs.id, objectId: examVocabularyImportJobs.objectId }).from(examVocabularyImportJobs).where(eq(examVocabularyImportJobs.setId, set.id));
    const queueKeys = jobs.map((job) => `exam-vocabulary-import:${job.id}`);
    for (const job of jobs) await deleteObject(job.objectId, admin.userId, true).catch(() => undefined);
    if (queueKeys.length) await db.delete(jobQueue).where(inArray(jobQueue.uniqueKey, queueKeys));
    await db.delete(examVocabularySets).where(eq(examVocabularySets.id, set.id));
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "set.delete", resourceId: set.id, ip: ctx.ip, metadata: { title: set.title, jobs: jobs.length } });
    return { deleted: true, setId: set.id, title: set.title, jobsDeleted: jobs.length };
  }}),
  route({ method: "DELETE", path: "/admin/exam-vocabulary/:id/sources", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const body = await ctx.json(z.object({ sourceFiles: z.array(z.string().min(1).max(500)).min(1).max(100) }));
    const rows = await db.delete(examVocabularyItems).where(and(eq(examVocabularyItems.setId, set.id), inArray(examVocabularyItems.sourceFile, body.sourceFiles))).returning({ id: examVocabularyItems.id });
    const jobs = await db.delete(examVocabularyImportJobs).where(and(eq(examVocabularyImportJobs.setId, set.id), inArray(examVocabularyImportJobs.filename, body.sourceFiles))).returning({ objectId: examVocabularyImportJobs.objectId });
    for (const job of jobs) await deleteObject(job.objectId, admin.userId, true).catch(() => undefined);
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "items.sources.delete", resourceId: set.id, ip: ctx.ip, metadata: { sourceFiles: JSON.stringify(body.sourceFiles), deleted: rows.length } });
    return { deleted: rows.length, jobsDeleted: jobs.length, sourceFiles: body.sourceFiles };
  }}),
  route({ method: "POST", path: "/admin/exam-vocabulary/:id/import-jobs/:jobId/retry", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const job = (await db.select().from(examVocabularyImportJobs).where(and(eq(examVocabularyImportJobs.id, ctx.params.jobId), eq(examVocabularyImportJobs.setId, set.id))).limit(1))[0];
    if (!job) throw notFound("找不到這筆 OCR 工作");
    if (job.status !== "failed") throw fail("ADMIN_TEXTBOOK_REQUEST_INVALID", { message: "只有失敗的 OCR 工作可以重試。" });
    await db.update(examVocabularyImportJobs).set({ status: "queued", progress: 0, accepted: 0, skipped: 0, errorMessage: "", updatedAt: new Date() }).where(eq(examVocabularyImportJobs.id, job.id));
    const uniqueKey = `exam-vocabulary-import:${job.id}`;
    const existingQueue = (await db.update(jobQueue).set({ status: "pending", payload: { jobId: job.id }, runAt: new Date(), attempts: 0, lastError: "", startedAt: null, finishedAt: null }).where(eq(jobQueue.uniqueKey, uniqueKey)).returning({ id: jobQueue.id }))[0];
    if (!existingQueue) await queue().enqueue({ name: "exam_vocabulary_import", payload: { jobId: job.id }, uniqueKey });
    const drained = await queue().drain(1);
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "items.retry", resourceId: set.id, ip: ctx.ip, metadata: { jobId: job.id, filename: job.filename, drained: drained.processed, drainFailed: drained.failed } });
    return { jobId: job.id, filename: job.filename, status: "queued", drained: drained.processed, drainFailed: drained.failed };
  }}),
  route({ method: "POST", path: "/admin/exam-vocabulary/:id/upload", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const form = await ctx.formData();
    const unitTitle = String(form.get("unitTitle") ?? "未分類單元").trim().slice(0, 160) || "未分類單元";
    // Multiple client requests can upload files for the same unit. Reuse the existing
    // unit by set + title instead of creating one unit per image.
    const existingUnit = (await db.select().from(examVocabularyUnits).where(and(eq(examVocabularyUnits.setId, set.id), eq(examVocabularyUnits.title, unitTitle))).orderBy(asc(examVocabularyUnits.sortOrder), asc(examVocabularyUnits.createdAt)).limit(1))[0];
    const unit = existingUnit ?? (await db.insert(examVocabularyUnits).values({ setId: set.id, title: unitTitle, sortOrder: Number(form.get("unitSortOrder") ?? 0) || 0 }).returning())[0];
    const files = form.getAll("files").filter((value): value is File => typeof File !== "undefined" && value instanceof File).slice(0, 30);
    if (!files.length) throw fail("ADMIN_TEXTBOOK_REQUEST_INVALID", { message: "請至少選擇一張單字或片語圖片。" });
    let queued = 0; let failed = 0; const errors: string[] = [];
    for (const file of files) {
      try {
        const stored = await putObject({ userId: admin.userId, filename: file.name, mimeType: file.type || "image/jpeg", data: Buffer.from(await file.arrayBuffer()), allow: ["image", "pdf"] });
        const job = (await db.insert(examVocabularyImportJobs).values({ setId: set.id, unitId: unit.id, uploadedBy: admin.userId, objectId: stored.id, filename: file.name.slice(0, 500), status: "queued", progress: 0 }).returning({ id: examVocabularyImportJobs.id }))[0];
        await queue().enqueue({ name: "exam_vocabulary_import", payload: { jobId: job.id }, uniqueKey: `exam-vocabulary-import:${job.id}` });
        queued += 1;
      } catch (error) {
        failed += 1;
        errors.push(`${file.name}: ${error instanceof Error ? error.message.slice(0, 160) : "上傳失敗"}`);
      }
    }
    const drained = queued > 0 ? await queue().drain(Math.min(queued, 20)) : { processed: 0, failed: 0, results: [] };
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "items.upload", resourceId: set.id, ip: ctx.ip, metadata: { unitId: unit.id, files: files.length, queued, failed, drained: drained.processed, drainFailed: drained.failed, errors: JSON.stringify(errors) } });
    return { setId: set.id, unit, processedFiles: files.length, queued, failed, drained: drained.processed, drainFailed: drained.failed, errors };
  }}),
  route({ method: "POST", path: "/admin/exam-vocabulary/:id/pdf", auth: "admin", handler: async (ctx) => {
    const set = await getSet(ctx.params.id);
    const body = await ctx.json(z.object({ unitId: unitId.optional() }));
    const units = await db.select().from(examVocabularyUnits).where(eq(examVocabularyUnits.setId, set.id)).orderBy(asc(examVocabularyUnits.sortOrder));
    const items = await db.select().from(examVocabularyItems).where(and(eq(examVocabularyItems.setId, set.id), body.unitId ? eq(examVocabularyItems.unitId, body.unitId) : undefined)).orderBy(asc(examVocabularyItems.sortOrder), asc(examVocabularyItems.word));
    const pdf = await createPdf(set, units, items);
    return new Response(pdf, { headers: { "content-type": "application/pdf", "content-disposition": `attachment; filename*=UTF-8''${encodeURIComponent(`StudyNova_單字總匯_${set.title}.pdf`)}` } });
  }}),
];
