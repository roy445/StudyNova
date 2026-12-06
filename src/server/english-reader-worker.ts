import { and, asc, eq, lte, sql } from "drizzle-orm";
import { z } from "zod";
import { db } from "@/db";
import { englishReadingDocuments, englishReadingItems, jobQueue } from "@/db/schema";
import { sanitizeText } from "./core";
import { readObject } from "./storage";
import { runAiJson } from "./ai";
import { formatDbFailureReason, getDbErrorInfo, isTransientDbError } from "./db-errors";
import { consumeFeature } from "./economy";
import { extractText } from "./routes/content-routes";

async function setProgress(documentId: string, progress: number, status: string, progressStage: string) {
  await db.update(englishReadingDocuments).set({ progress, status, progressStage, errorMessage: "", updatedAt: new Date() }).where(eq(englishReadingDocuments.id, documentId));
}

const wordSchema = z.object({ word: z.preprocess((value) => typeof value === "string" ? value : "", z.string().trim().max(120).default("")), meaning: z.preprocess((value) => typeof value === "string" ? value : "", z.string().max(500).default("")), partOfSpeech: z.preprocess((value) => typeof value === "string" ? value : "", z.string().max(80).default("")), phonetic: z.preprocess((value) => typeof value === "string" ? value : "", z.string().max(120).default("")) });
const sentenceSchema = z.object({ sentence: z.preprocess((value) => typeof value === "string" ? value : "", z.string().trim().max(2000).default("")), meaning: z.preprocess((value) => typeof value === "string" ? value : "", z.string().max(1000).default("")) });
const analysisSchema = z.object({ summary: z.string().max(4000).default(""), vocabulary: z.array(wordSchema).max(120).default([]), sentences: z.array(sentenceSchema).max(80).default([]) });

export async function processEnglishReaderDocument(documentId: string) {
  const document = (await db.select().from(englishReadingDocuments).where(eq(englishReadingDocuments.id, documentId)).limit(1))[0];
  if (!document) throw new Error("找不到英文閱讀文件");
  if (!document.sourceObjectId) throw new Error("英文閱讀文件缺少雲端檔案");
  await setProgress(documentId, 10, "extracting", "正在讀取雲端檔案");
  const object = await readObject(document.sourceObjectId);
  await setProgress(documentId, 25, "extracting", "正在擷取英文文字");
  const extracted = await extractText(object.mimeType, object.data, document.userId, "英文");
  const sourceText = sanitizeText(extracted).slice(0, 120_000);
  if (sourceText.length < 20) throw new Error("沒有取得足夠英文文字；請確認圖片清楚或 PDF 有文字層");
  await setProgress(documentId, 40, "analyzing", "文字擷取完成，AI 正在分析單字與句子");
  const { data } = await runAiJson<z.infer<typeof analysisSchema>>({
    feature: "english_reader",
    userId: document.userId,
    system: "你是台灣高中英文閱讀教師。只分析英文內容，不得把中文說明或檔案雜訊當成英文。回傳 JSON：summary、vocabulary、sentences。vocabulary 擷取值得學習的英文單字或片語，提供繁體中文意思、詞性、KK 音標（不確定就留白）；sentences 擷取原文中適合朗讀與學習的完整英文句子，meaning 提供自然繁體中文翻譯。只根據原文，不要杜撰，不要輸出 Markdown。",
    parts: [{ kind: "text", text: `標題：${document.title}\n請分析以下英文內容：\n${sourceText}` }],
    maxOutputTokens: 7000,
    temperature: 0.1,
  }, { summary: "", vocabulary: [], sentences: [] });
  const analysis = analysisSchema.parse(data);
  const vocabulary = analysis.vocabulary.filter((item) => /[A-Za-z]/.test(item.word));
  const sentences = analysis.sentences.filter((item) => /[A-Za-z]/.test(item.sentence));
  await setProgress(documentId, 82, "saving", "AI 分析完成，正在整理學習清單");
  await db.delete(englishReadingItems).where(eq(englishReadingItems.documentId, document.id));
  await db.insert(englishReadingItems).values([
    ...vocabulary.map((item, index) => ({ documentId: document.id, itemType: "vocabulary", orderIndex: index, word: item.word, meaning: item.meaning, partOfSpeech: item.partOfSpeech, phonetic: item.phonetic, sentence: "", sentenceZh: "" })),
    ...sentences.map((item, index) => ({ documentId: document.id, itemType: "sentence", orderIndex: vocabulary.length + index, word: "", meaning: "", partOfSpeech: "", phonetic: "", sentence: item.sentence, sentenceZh: item.meaning })),
  ]);
  await consumeFeature(document.userId, "english_reader", 1, `english-reader:${document.id}`);
  await db.update(englishReadingDocuments).set({ originalText: sourceText, summary: analysis.summary, status: "ready", progress: 100, progressStage: "分析完成", errorMessage: "", updatedAt: new Date() }).where(eq(englishReadingDocuments.id, document.id));
  return { vocabulary: vocabulary.length, sentences: sentences.length };
}

/* ------------------------------------------- stuck-job timeout (30 min) */

/** A document that has not made any progress for this long is treated as stuck. */
export const ENGLISH_READER_STUCK_TIMEOUT_MS = 30 * 60_000;

export const ENGLISH_READER_STUCK_MESSAGE =
  "背景分析超過 30 分鐘沒有進度，背景工作排程可能沒有執行；請按「重試」重新加入佇列，若再次失敗請刪除後重新上傳。";

export type EnglishReaderQueueJobState = { status: string; runAt: Date | null };

/**
 * Pure decision: is this document's queue work stuck?
 * A job is still alive only when one is pending with a future runAt (a scheduled retry).
 * A running job that has not updated the document for the whole timeout is hung, not alive.
 */
export function isEnglishReaderStuck(jobs: EnglishReaderQueueJobState[], now: Date): boolean {
  return !jobs.some((job) => job.status === "pending" && job.runAt !== null && job.runAt.getTime() > now.getTime());
}

/**
 * Fail loudly any of the user's documents that have sat in an active state
 * (queued / extracting / analyzing / saving) without a progress update for
 * longer than the timeout. Called from the documents list endpoint, which the
 * page polls every few seconds, so a stuck job surfaces as 分析失敗 + a retry
 * button instead of 0% forever. A single analysis (OCR + AI + save) takes a
 * few minutes and the queue estimates ~45s per job, so 30 分鐘 is safely
 * beyond normal waiting while far below "stuck for hours".
 */
export async function sweepStuckEnglishReaderDocuments(userId: string, now = new Date()): Promise<{ checked: number; failed: string[] }> {
  const staleBefore = new Date(now.getTime() - ENGLISH_READER_STUCK_TIMEOUT_MS);
  const stuck = await db
    .select({ id: englishReadingDocuments.id })
    .from(englishReadingDocuments)
    .where(
      and(
        eq(englishReadingDocuments.userId, userId),
        sql`${englishReadingDocuments.status} in ('queued', 'extracting', 'analyzing', 'saving')`,
        lte(englishReadingDocuments.updatedAt, staleBefore),
      ),
    );
  const failed: string[] = [];
  for (const document of stuck) {
    const jobs = await db
      .select({ status: jobQueue.status, runAt: jobQueue.runAt })
      .from(jobQueue)
      .where(and(eq(jobQueue.name, "english_reader_analyze"), sql`${jobQueue.uniqueKey} like ${`english-reader:${document.id}%`}`));
    if (!isEnglishReaderStuck(jobs, now)) continue;
    await markEnglishReaderFailed(document.id, ENGLISH_READER_STUCK_MESSAGE);
    failed.push(document.id);
  }
  return { checked: stuck.length, failed };
}

export async function markEnglishReaderFailed(documentId: string, message: string) {
  const errorMessage = message.slice(0, 4000);
  await db.update(englishReadingDocuments).set({ status: "failed", progressStage: "分析失敗", errorMessage, summary: errorMessage, updatedAt: new Date() }).where(eq(englishReadingDocuments.id, documentId));
}

/**
 * Failure reason to store on a document. Database errors get the real
 * Postgres code + a plain-language line; business errors (missing file,
 * not enough text) keep their original message unchanged.
 */
export function formatReaderFailureReason(error: unknown, options?: { exhausted?: boolean }): string {
  const looksLikeDbError =
    getDbErrorInfo(error).code !== undefined ||
    (error instanceof Error && error.message.startsWith("Failed query")) ||
    isTransientDbError(error);
  if (!looksLikeDbError) {
    const message = error instanceof Error ? error.message : "英文閱讀分析失敗";
    return options?.exhausted ? `重試多次後仍失敗，${message}` : message;
  }
  return formatDbFailureReason(error, options);
}

/** Only a real (non-transient) failure marks the document failed at once. A transient DB blip is retried by the queue first. */
export function shouldFailReaderImmediately(error: unknown): boolean {
  return !isTransientDbError(error);
}
