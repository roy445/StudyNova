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
import { reconcileExamVocabularyJobs, registerExamVocabularyUpload } from "../exam-vocabulary-register";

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
export async function createExamVocabularyPdf(set: typeof examVocabularySets.$inferSelect, units: Array<typeof examVocabularyUnits.$inferSelect>, items: Array<typeof examVocabularyItems.$inferSelect>) {
  const { PDFDocument, rgb, degrees } = await import("pdf-lib");
  const pdf = await PDFDocument.create();
  const font = await embedCjkFont(pdf);
  const mathFont = await embedMathFont(pdf);
  const logoPath = path.join(process.cwd(), "public", "brand", "studynova-logo-sn-mark.png");
  const logo = fs.existsSync(logoPath) ? await pdf.embedPng(fs.readFileSync(logoPath)) : null;
  const unitNames = new Map(units.map((unit) => [unit.id, unit.title]));
  const safe = (value: string) => sanitizeTextForCjkPdf(value).text;
  // Landscape A4 study sheet. Every field carries its Chinese field name
  // (Wei 2026-12-14): 英文單字/詞性/音標/中文意思/相關片語/片語中文/
  // 英文例句/例句中文/補充・小提點 (metadata.importantInfo, previously
  // dropped from the PDF entirely).
  const pageWidth = 842;
  const pageHeight = 595;
  const left = 28;
  const tableTop = 440;
  const columns = [
    { key: "no", label: "項次", width: 30 },
    { key: "word", label: "英文單字", width: 118 },
    { key: "meaning", label: "中文意思", width: 128 },
    { key: "phrase", label: "相關片語", width: 140 },
    { key: "example", label: "例句", width: 232 },
    { key: "tips", label: "補充／小提點", width: 138 },
  ] as const;
  const fontSize = 8.5;
  const lineHeight = 11.5;
  const cellPadding = 6;
  const tableWidth = columns.reduce((sum, column) => sum + column.width, 0);
  const wrapText = (value: string, width: number, maxLines = 6) => {
    const text = safe(value || "—").replace(/\r/g, "");
    const lines: string[] = [];
    for (const paragraph of text.split("\n")) {
      let line = "";
      let lineWidth = 0;
      for (const char of paragraph || " ") {
        const charWidth = /[\x00-\xff]/.test(char) ? fontSize * 0.52 : fontSize;
        if (line && lineWidth + charWidth > width) {
          lines.push(line);
          line = "";
          lineWidth = 0;
        }
        line += char;
        lineWidth += charWidth;
      }
      if (line) lines.push(line);
    }
    if (lines.length > maxLines) {
      lines.length = maxLines;
      lines[maxLines - 1] = `${lines[maxLines - 1].slice(0, Math.max(1, lines[maxLines - 1].length - 1))}…`;
    }
    return lines.length ? lines : ["—"];
  };
  const generatedAt = new Intl.DateTimeFormat("zh-TW", { timeZone: "Asia/Taipei", year: "numeric", month: "2-digit", day: "2-digit", hour: "2-digit", minute: "2-digit", hourCycle: "h23" }).format(new Date());
  let pageNumber = 0;
  let page = pdf.addPage([pageWidth, pageHeight]);
  const drawHeader = () => {
    pageNumber += 1;
    page.drawRectangle({ x: 0, y: pageHeight - 64, width: pageWidth, height: 64, color: rgb(0.85, 0.95, 0.93) });
    if (logo) page.drawImage(logo, { x: left, y: pageHeight - 54, width: 44, height: 44 });
    page.drawText(safe("StudyNova 高中英文題庫"), { x: left + 54, y: pageHeight - 34, size: 14, font, color: rgb(0.043, 0.478, 0.42) });
    page.drawText(safe("單字總匯三明治・單字總覽表"), { x: left + 54, y: pageHeight - 50, size: 9, font, color: rgb(0.35, 0.4, 0.5) });
    page.drawText(safe(`${set.examLabel}｜${set.title}`), { x: left, y: 502, size: 18, font, color: rgb(0.118, 0.161, 0.231) });
    page.drawText(safe(`共 ${items.length} 個單字／片語・${units.length} 個單元・匯出時間 ${generatedAt}（台灣時間）`), { x: left, y: 484, size: 9, font, color: rgb(0.35, 0.4, 0.5) });
    page.drawRectangle({ x: left, y: 470, width: tableWidth, height: 3, color: rgb(0.055, 0.624, 0.541) });
    page.drawRectangle({ x: left, y: 465, width: 120, height: 3, color: rgb(0.98, 0.78, 0.25) });
    page.drawText("STUDYNOVA", { x: 300, y: 250, size: 48, font: mathFont, color: rgb(0.055, 0.624, 0.541), rotate: degrees(25), opacity: 0.06 });
    page.drawText(safe(`第 ${pageNumber} 頁`), { x: pageWidth - 70, y: 20, size: 8, font, color: rgb(0.4, 0.45, 0.55) });
    page.drawText(safe("StudyNova 高中英文題庫"), { x: left, y: 20, size: 8, font, color: rgb(0.4, 0.45, 0.55) });
  };
  drawHeader();
  let y = tableTop;
  const drawTableHeader = () => {
    let x = left;
    page.drawRectangle({ x: left, y: y - 25, width: tableWidth, height: 25, color: rgb(0.043, 0.478, 0.42), borderColor: rgb(0.03, 0.38, 0.33), borderWidth: 0.8 });
    for (const column of columns) {
      page.drawText(safe(column.label), { x: x + cellPadding, y: y - 17, size: 9, font, color: rgb(1, 1, 1) });
      x += column.width;
      page.drawLine({ start: { x, y: y - 25 }, end: { x, y }, thickness: 0.6, color: rgb(0.03, 0.38, 0.33) });
    }
    y -= 25;
  };
  drawTableHeader();
  const newPage = () => {
    page = pdf.addPage([pageWidth, pageHeight]);
    drawHeader();
    y = tableTop;
    drawTableHeader();
  };
  let currentUnit = "";
  for (const [index, item] of items.entries()) {
    const unit = unitNames.get(item.unitId) ?? "未分類單元";
    if (unit !== currentUnit) {
      currentUnit = unit;
      if (y - 24 < 38) newPage();
      page.drawRectangle({ x: left, y: y - 22, width: tableWidth, height: 22, color: rgb(1, 0.95, 0.82), borderColor: rgb(0.9, 0.8, 0.55), borderWidth: 0.5 });
      page.drawText(safe(`單元：${unit}`), { x: left + cellPadding, y: y - 15, size: 9.5, font, color: rgb(0.45, 0.32, 0.05) });
      y -= 22;
    }
    const importantInfo = typeof item.metadata?.importantInfo === "string" ? item.metadata.importantInfo.trim() : "";
    const cells = [
      String(index + 1),
      [item.word, item.partOfSpeech ? `詞性：${item.partOfSpeech}` : "", item.phonetic ? `音標：${item.phonetic}` : ""].filter(Boolean).join("\n"),
      item.meaning || "—",
      item.phrase ? [`片語：${item.phrase}`, item.phraseMeaning ? `片語中文：${item.phraseMeaning}` : ""].filter(Boolean).join("\n") : "—",
      item.example ? [`英文例句：${item.example}`, item.exampleZh ? `例句中文：${item.exampleZh}` : ""].filter(Boolean).join("\n") : "—",
      importantInfo || "—",
    ];
    const wrapped = cells.map((value, cellIndex) => wrapText(value, columns[cellIndex].width - cellPadding * 2));
    const rowHeight = Math.max(36, ...wrapped.map((lines) => lines.length * lineHeight + cellPadding * 2));
    if (y - rowHeight < 34) {
      newPage();
      page.drawRectangle({ x: left, y: y - 22, width: tableWidth, height: 22, color: rgb(1, 0.95, 0.82), borderColor: rgb(0.9, 0.8, 0.55), borderWidth: 0.5 });
      page.drawText(safe(`單元：${unit}（續）`), { x: left + cellPadding, y: y - 15, size: 9.5, font, color: rgb(0.45, 0.32, 0.05) });
      y -= 22;
    }
    let x = left;
    page.drawRectangle({ x: left, y: y - rowHeight, width: tableWidth, height: rowHeight, color: index % 2 === 0 ? rgb(1, 1, 1) : rgb(0.94, 0.98, 0.97), borderColor: rgb(0.79, 0.88, 0.86), borderWidth: 0.5 });
    // Highlighter accent behind the Chinese meaning column.
    page.drawRectangle({ x: left + columns[0].width + columns[1].width + 3, y: y - rowHeight + 3, width: columns[2].width - 6, height: rowHeight - 6, color: rgb(1, 0.96, 0.72), opacity: 0.55 });
    wrapped.forEach((lines, cellIndex) => {
      lines.forEach((line, lineIndex) => {
        const isWord = cellIndex === 1 && lineIndex === 0;
        const size = isWord ? 10.5 : fontSize;
        // Mixed runs: CJK label text uses the CJK font, phonetic symbols the
        // math font — drawing a whole mixed line in one font turned the
        // Chinese 音標 label into boxes.
        let cursor = x + cellPadding;
        let run = ""; let runMath: boolean | null = null;
        const flush = () => { if (!run) return; const runFont = runMath ? mathFont : font; page.drawText(run, { x: cursor, y: y - cellPadding - lineIndex * lineHeight - fontSize, size, font: runFont, color: cellIndex === 0 ? rgb(0.043, 0.478, 0.42) : rgb(0.08, 0.12, 0.2) }); cursor += runFont.widthOfTextAtSize(run, size); run = ""; };
        for (const character of line) {
          const useMath = !hasCjkGlyph(character) && hasMathGlyph(character);
          if (runMath !== null && useMath !== runMath) flush();
          runMath = useMath; run += character;
        }
        flush();
      });
      x += columns[cellIndex].width;
      page.drawLine({ start: { x, y: y - rowHeight }, end: { x, y }, thickness: 0.45, color: rgb(0.79, 0.88, 0.86) });
    });
    y -= rowHeight;
  }
  if (!items.length) {
    page.drawText(safe("這個單字集目前沒有單字。"), { x: left, y: y - 30, size: 11, font, color: rgb(0.35, 0.4, 0.5) });
  }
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
    // 對帳再消費：queued/processing 卻沒有可跑佇列列的 job 先補排回去
    // （回呼失敗、重試耗盡、函式被砍都會留下這種卡住狀態），刷新後圖片
    // 與狀態還在、分析自己續跑，不靠管理員發現再按重試。
    await reconcileExamVocabularyJobs().catch((error) => console.error("[exam-vocabulary] reconcile failed", error));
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
        // jobs 已依 createdAt 新到舊排序：同檔名重傳時狀態以最新一筆為準，
        // 不要被舊 job 的 completed/failed 蓋掉（以前迴圈覆寫、舊的贏）。
        if (!current.jobId) { current.jobId = job.id; current.status = job.status; current.progress = job.progress; current.errorMessage = job.errorMessage; }
        current.accepted += job.accepted; current.skipped += job.skipped;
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
  route({ method: "POST", path: "/admin/exam-vocabulary/:id/import-jobs/complete", auth: "admin", handler: async (ctx) => {
    // 前端直傳完 Blob 立刻打這裡補登記：onUploadCompleted 回呼是 Vercel
    // 非同步呼叫的，還沒跑／跑失敗時靠這裡把 storage_objects＋import
    // job＋佇列補齊，前端拿到 jobId 才算上傳成功（2026-12-22 圖片刷新
    // 消失、沒分析的修法）。同 pathname 重打只回既有 job，不重複 OCR。
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const body = await ctx.json(z.object({
      pathname: z.string().min(1).max(1000),
      filename: z.string().min(1).max(500),
      unitTitle: z.string().max(160).optional(),
    }));
    const { job, duplicate } = await registerExamVocabularyUpload({
      adminId: admin.userId,
      setId: set.id,
      unitTitle: body.unitTitle,
      filename: body.filename,
      pathname: body.pathname,
    });
    await writeAudit({ userId: admin.userId, eventType: "admin_operation", module: "exam_vocabulary", action: "items.upload.complete", resourceId: set.id, ip: ctx.ip, metadata: { jobId: job.id, filename: job.filename, duplicate } });
    return { jobId: job.id, filename: job.filename, status: job.status, duplicate };
  }}),
  route({ method: "POST", path: "/admin/exam-vocabulary/:id/import-jobs/:jobId/retry", auth: "admin", handler: async (ctx) => {
    const admin = ctx.requireUser();
    const set = await getSet(ctx.params.id);
    const job = (await db.select().from(examVocabularyImportJobs).where(and(eq(examVocabularyImportJobs.id, ctx.params.jobId), eq(examVocabularyImportJobs.setId, set.id))).limit(1))[0];
    if (!job) throw notFound("找不到這筆 OCR 工作");
    if (job.status === "completed") throw fail("ADMIN_TEXTBOOK_REQUEST_INVALID", { message: "這張圖片已完成 OCR，不需要重試。" });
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
