import { del } from "@vercel/blob";
import { and, eq, inArray, sql } from "drizzle-orm";
import { db } from "@/db";
import { examVocabularyImportJobs, examVocabularySets, examVocabularyUnits, jobQueue, storageObjects } from "@/db/schema";
import { fail, notFound } from "./core";
import { queue } from "./queue";
import { blobToken, headBlobWithRetry, isBlobTypeMismatch, verifyBlobFileType } from "./storage";

/**
 * 單字總匯圖片直傳的「登記」步驟：Blob 裡的檔案 → storage_objects →
 * exam_vocabulary_import_jobs → 背景佇列。
 *
 * 2026-12-22 Wei 回報：後台上傳圖片後刷新，圖片不見、也沒在分析。
 * 根因是這一步以前只靠 Vercel Blob 的 onUploadCompleted 回呼，而且回呼
 * 第一件事是沒帶 token、沒重試的 head()——剛直傳完的 Blob 常還查不到
 * （2026-12-13 已實測），回呼一丟錯，DB 就沒有 job、沒有佇列，前端卻
 * 已顯示「OCR 已排隊」；刷新後來源清單（由 DB 推導）當然什麼都沒有。
 *
 * 現在登記抽成共用函式，兩個入口都走它：
 * 1. onUploadCompleted 回呼（照舊，但改用帶 token＋退避重試的查詢）。
 * 2. 前端上傳完立刻打的補登記端點（complete）——回呼還沒跑／跑失敗
 *    都能在這裡補上，前端拿到 jobId 才算上傳成功。
 * 同一個 pathname 用 advisory lock 序列化，兩個入口同時到也只建一筆 job。
 */

export const EXAM_VOCABULARY_MAX_FILE_BYTES = 50 * 1024 * 1024;
export const EXAM_VOCABULARY_ALLOWED_TYPES = ["application/pdf", "image/png", "image/jpeg", "image/webp"];

export function examVocabularyQueueKey(jobId: string) {
  return `exam-vocabulary-import:${jobId}`;
}

/** 確保這筆 import job 在背景佇列裡有一列可跑的 pending 工作。 */
export async function ensureExamVocabularyJobQueued(jobId: string): Promise<boolean> {
  const key = examVocabularyQueueKey(jobId);
  const existing = (await db.select({ id: jobQueue.id, status: jobQueue.status }).from(jobQueue).where(eq(jobQueue.uniqueKey, key)).limit(1))[0];
  if (!existing) {
    const { queued } = await queue().enqueue({ name: "exam_vocabulary_import", payload: { jobId }, uniqueKey: key });
    return queued;
  }
  if (existing.status === "pending" || existing.status === "running") return false;
  // 佇列列已 done/failed、但 import job 還沒完成（例如暫時錯誤重試耗盡後
  // import job 停在 queued）：重置成 pending 讓它真的再跑，不要永遠卡住。
  await db.update(jobQueue)
    .set({ status: "pending", payload: { jobId }, runAt: new Date(), attempts: 0, lastError: "", startedAt: null, finishedAt: null })
    .where(eq(jobQueue.id, existing.id));
  return true;
}

/**
 * 頁面載入／刷新時對帳：queued/processing 的 import job 若沒有可跑的
 * 佇列列，補排回去；processing 卡超過 10 分鐘（函式被砍）先退回 queued。
 * 這樣刷新不只看得到圖片與狀態，分析也會自己續跑，不靠管理員按重試
 * （重試鈕以前只給 failed，卡在 queued 的完全沒救）。
 */
export async function reconcileExamVocabularyJobs(setId?: string): Promise<number> {
  const staleBefore = new Date(Date.now() - 10 * 60_000);
  const jobs = await db.select({
    id: examVocabularyImportJobs.id,
    status: examVocabularyImportJobs.status,
    updatedAt: examVocabularyImportJobs.updatedAt,
  }).from(examVocabularyImportJobs)
    .where(and(
      inArray(examVocabularyImportJobs.status, ["queued", "processing"]),
      setId ? eq(examVocabularyImportJobs.setId, setId) : undefined,
    ));
  let revived = 0;
  for (const job of jobs) {
    if (job.status === "processing" && job.updatedAt > staleBefore) continue;
    if (job.status === "processing") {
      await db.update(examVocabularyImportJobs)
        .set({ status: "queued", errorMessage: "分析中斷，已自動重新排隊。", updatedAt: new Date() })
        .where(eq(examVocabularyImportJobs.id, job.id));
    }
    if (await ensureExamVocabularyJobQueued(job.id)) revived += 1;
  }
  return revived;
}

export type RegisterExamVocabularyUploadInput = {
  adminId: string;
  setId: string;
  unitTitle?: string;
  filename: string;
  pathname: string;
};

export async function registerExamVocabularyUpload(input: RegisterExamVocabularyUploadInput) {
  const { adminId, setId, pathname } = input;
  const filename = input.filename.slice(0, 500);
  if (!pathname.startsWith(`exam-vocabulary/${setId}/`)) {
    throw fail("PERM_FILE_DENIED", { message: "英文段考檔案路徑驗證失敗" });
  }
  const set = (await db.select({ id: examVocabularySets.id }).from(examVocabularySets).where(eq(examVocabularySets.id, setId)).limit(1))[0];
  if (!set) throw notFound("找不到英文段考總範圍");

  // 先看是不是已經登記過（回呼先到、或前端重打補登記）：有 job 就直接
  // 回既有的，並確保佇列還在跑，不要重複建 job 重複 OCR。
  const existingObject = (await db.select({ id: storageObjects.id }).from(storageObjects).where(eq(storageObjects.storageKey, pathname)).limit(1))[0];
  if (existingObject) {
    const existingJob = (await db.select().from(examVocabularyImportJobs)
      .where(and(eq(examVocabularyImportJobs.objectId, existingObject.id), eq(examVocabularyImportJobs.setId, setId)))
      .limit(1))[0];
    if (existingJob) {
      if (existingJob.status === "queued" || existingJob.status === "processing") {
        await ensureExamVocabularyJobQueued(existingJob.id);
      }
      return { job: existingJob, duplicate: true };
    }
  }

  // 帶同一個 token＋退避重試等 Blob 出現；查不到是「還沒登記完成」，
  // 回 SN-FILE-7008 讓前端稍候重打補登記，絕不刪 Blob。
  const metadata = await headBlobWithRetry(pathname);
  if (!metadata) throw fail("FILE_UPLOAD_INCOMPLETE", { message: "雲端檔案尚未完成登記，請稍候重試。" });
  const mimeType = String(metadata.contentType || "").split(";")[0].trim().toLowerCase();
  if (!metadata.size || metadata.size > EXAM_VOCABULARY_MAX_FILE_BYTES || !EXAM_VOCABULARY_ALLOWED_TYPES.includes(mimeType)) {
    throw fail("FILE_TYPE_MISMATCH", { message: "檔案大小或格式不符合限制" });
  }
  // 直傳路徑也要驗真實類型；只有證明是假檔案才刪 Blob。
  try {
    await verifyBlobFileType(pathname, mimeType);
  } catch (error) {
    if (isBlobTypeMismatch(error)) await del(pathname, { token: blobToken() }).catch(() => undefined);
    throw error;
  }

  const unitName = (input.unitTitle || "").trim().slice(0, 160) || "未分類單元";
  const job = await db.transaction(async (tx) => {
    // 回呼與補登記可能同時到：同 pathname 序列化，檢查＋插入不可交錯。
    await tx.execute(sql`select pg_advisory_xact_lock(hashtext(${pathname}))`);
    const objectRow = (await tx.select({ id: storageObjects.id }).from(storageObjects).where(eq(storageObjects.storageKey, pathname)).limit(1))[0]
      ?? (await tx.insert(storageObjects).values({
        userId: adminId,
        driver: "blob",
        storageKey: pathname,
        bucket: "vercel-blob",
        mimeType,
        sizeBytes: Number(metadata.size),
        filename: filename.slice(0, 180),
        visibility: "private",
        data: null,
      }).onConflictDoNothing({ target: storageObjects.storageKey }).returning({ id: storageObjects.id }))[0]
      ?? (await tx.select({ id: storageObjects.id }).from(storageObjects).where(eq(storageObjects.storageKey, pathname)).limit(1))[0];
    if (!objectRow) throw fail("FILE_UPLOAD_INCOMPLETE", { message: "雲端檔案尚未完成登記，請稍候重試。" });

    const racedJob = (await tx.select().from(examVocabularyImportJobs)
      .where(and(eq(examVocabularyImportJobs.objectId, objectRow.id), eq(examVocabularyImportJobs.setId, setId)))
      .limit(1))[0];
    if (racedJob) return racedJob;

    let unit = (await tx.select({ id: examVocabularyUnits.id }).from(examVocabularyUnits)
      .where(and(eq(examVocabularyUnits.setId, setId), eq(examVocabularyUnits.title, unitName))).limit(1))[0];
    if (!unit) {
      unit = (await tx.insert(examVocabularyUnits).values({ setId, title: unitName }).returning({ id: examVocabularyUnits.id }))[0];
    }
    return (await tx.insert(examVocabularyImportJobs).values({
      setId,
      unitId: unit.id,
      uploadedBy: adminId,
      objectId: objectRow.id,
      filename,
      status: "queued",
      progress: 0,
    }).returning())[0];
  });

  if (job.status === "queued" || job.status === "processing") {
    await ensureExamVocabularyJobQueued(job.id);
  }
  return { job, duplicate: false };
}
