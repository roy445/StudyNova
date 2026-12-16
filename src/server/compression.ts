import sharp from "sharp";
import { PDFDocument } from "pdf-lib";
import { db } from "@/db";
import { compressionJobs } from "@/db/schema";
import { eq } from "drizzle-orm";
import { putObject, readObject } from "./storage";
import JSZip from "jszip";

export type CompressionMode = "precise" | "best" | "fast" | "custom";
export type CompressionOutputFormat = "original" | "webp" | "jpeg" | "avif" | "pdf";
export type CompressionSettings = {
  minImageQuality: number;
  maxIterations: number;
  maxImagePixels: number;
  maxPdfPages: number;
  maxProcessingSeconds: number;
};

const DEFAULTS: CompressionSettings = { minImageQuality: 35, maxIterations: 8, maxImagePixels: 144_000_000, maxPdfPages: 100, maxProcessingSeconds: 120 };

async function stage(jobId: string, value: string) {
  await db.update(compressionJobs).set({ stage: value, updatedAt: new Date() }).where(eq(compressionJobs.id, jobId));
}

function qualityLabel(original: number, compressed: number) {
  const ratio = compressed / Math.max(1, original);
  return ratio > 0.7 ? "極佳" : ratio > 0.45 ? "良好" : ratio > 0.25 ? "可接受" : "可能影響細節";
}

async function compressImage(input: Buffer, mime: string, target: number, settings: CompressionSettings, jobId: string, outputFormat: CompressionOutputFormat = "original", mode: CompressionMode = "precise", customQuality: number | null = null) {
  const metadata = await sharp(input).metadata();
  const width = metadata.width ?? 0;
  const height = metadata.height ?? 0;
  if (!width || !height || width * height > settings.maxImagePixels) throw new Error("IMAGE_PROCESSING_FAILED:圖片解析度超過管理員限制");
  await stage(jobId, "ANALYZING");
  const outputMime = outputFormat === "webp" ? "image/webp" : outputFormat === "avif" ? "image/avif" : outputFormat === "jpeg" ? "image/jpeg" : mime === "image/png" ? "image/webp" : mime === "image/avif" ? "image/avif" : "image/jpeg";
  // 模式真的改變編碼策略：best 守住較高品質下限、緩慢縮小尺寸並用較高編碼努力；
  // fast 少次嘗試、大步降品質/尺寸且用低努力編碼；custom 固定使用者選的品質，
  // 仍超過目標時只縮小尺寸、不偷偷改品質；precise 維持原本的目標導向搜尋。
  const chosenQuality = customQuality == null ? null : Math.min(100, Math.max(10, Math.round(customQuality)));
  const plan = mode === "best"
    ? { startQuality: 95, qualityStep: 4, qualityFloor: Math.max(settings.minImageQuality, 70), scaleStep: 0.92, passes: settings.maxIterations, minWidth: 1024, effort: 6 }
    : mode === "fast"
      ? { startQuality: 82, qualityStep: 14, qualityFloor: settings.minImageQuality, scaleStep: 0.7, passes: Math.min(3, settings.maxIterations), minWidth: 640, effort: 0 }
      : mode === "custom" && chosenQuality != null
        ? { startQuality: chosenQuality, qualityStep: 0, qualityFloor: chosenQuality, scaleStep: 0.82, passes: settings.maxIterations, minWidth: 800, effort: 4 }
        : { startQuality: 92, qualityStep: 7, qualityFloor: settings.minImageQuality, scaleStep: 0.82, passes: settings.maxIterations, minWidth: 800, effort: 4 };
  let scale = 1;
  let best: Buffer | null = null;
  let iterations = 0;
  let qualityUsed = plan.startQuality;
  for (let pass = 0; pass < plan.passes; pass += 1) {
    iterations = pass + 1;
    await stage(jobId, "COMPRESSING");
    const q = Math.max(plan.qualityFloor, Math.min(plan.startQuality, plan.startQuality - pass * plan.qualityStep));
    qualityUsed = q;
    const candidate = sharp(input).rotate().resize({ width: Math.max(plan.minWidth, Math.round(width * scale)), withoutEnlargement: true });
    const encoded = outputMime === "image/webp" ? candidate.webp({ quality: q, effort: plan.effort }) : outputMime === "image/avif" ? candidate.avif({ quality: q, effort: plan.effort }) : candidate.jpeg({ quality: q, mozjpeg: mode !== "fast" });
    const data = await encoded.toBuffer();
    if (!best || data.length < best.length) best = data;
    if (data.length <= target) break;
    scale *= plan.scaleStep;
  }
  if (!best) throw new Error("IMAGE_PROCESSING_FAILED:圖片壓縮失敗");
  await stage(jobId, "VERIFYING");
  return { data: best, mimeType: outputMime, filename: `${input.length ? "compressed" : "file"}.${outputMime === "image/webp" ? "webp" : outputMime === "image/avif" ? "avif" : "jpg"}`, iterations, width, height, qualityUsed };
}

async function compressPdf(input: Buffer, target: number, settings: CompressionSettings, jobId: string) {
  await stage(jobId, "ANALYZING");
  const source = await PDFDocument.load(input, { ignoreEncryption: false });
  if (source.getPageCount() > settings.maxPdfPages) throw new Error("PDF_PROCESSING_FAILED:PDF 頁數超過管理員限制");
  await stage(jobId, "COMPRESSING");
  source.setTitle(""); source.setAuthor(""); source.setSubject(""); source.setKeywords([]); source.setProducer("StudyNova Smart Compressor");
  const data = Buffer.from(await source.save({ useObjectStreams: true, addDefaultPage: false }));
  await stage(jobId, "VERIFYING");
  return { data, mimeType: "application/pdf", filename: "compressed.pdf", iterations: 1, pages: source.getPageCount(), targetReached: data.length <= target };
}

export async function processCompressionJob(jobId: string, settings: Partial<CompressionSettings> = {}) {
  const limits = { ...DEFAULTS, ...settings };
  const job = (await db.select().from(compressionJobs).where(eq(compressionJobs.id, jobId)).limit(1))[0];
  if (!job) throw new Error("COMPRESSION_JOB_NOT_FOUND");
  const started = Date.now();
  try {
    await db.update(compressionJobs).set({ status: "processing", stage: "ANALYZING", updatedAt: new Date() }).where(eq(compressionJobs.id, jobId));
    const source = await readObject(job.sourceObjectId);
    if (Date.now() - started > limits.maxProcessingSeconds * 1000) throw new Error("COMPRESSION_TIMEOUT");
    const mode = (["precise", "best", "fast", "custom"].includes(job.mode) ? job.mode : "precise") as CompressionMode;
    const customQuality = typeof job.preview?.customQuality === "number" ? job.preview.customQuality : null;
    const result = source.mimeType === "application/pdf" ? await compressPdf(source.data, job.targetSize, limits, jobId) : await compressImage(source.data, source.mimeType, job.targetSize, limits, jobId, (job.outputFormat as CompressionOutputFormat) ?? "original", mode, customQuality);
    const stored = await putObject({ userId: job.userId, filename: result.filename, mimeType: result.mimeType, data: result.data, allow: [result.mimeType === "application/pdf" ? "pdf" : "image"] });
    const ratio = Math.max(0, (1 - stored.sizeBytes / Math.max(1, job.originalSize)) * 100);
    const reached = stored.sizeBytes <= job.targetSize;
    await db.update(compressionJobs).set({ status: reached ? "completed" : "completed_with_warning", stage: "COMPLETED", resultObjectId: stored.id, compressedSize: stored.sizeBytes, compressionRatio: ratio, qualityScore: qualityLabel(job.originalSize, stored.sizeBytes), iterations: result.iterations, preview: { mode, customQuality: customQuality ?? undefined, qualityUsed: "qualityUsed" in result ? result.qualityUsed : undefined, pages: "pages" in result ? result.pages : undefined, targetReached: reached, targetWarning: reached ? "" : `無法在目前品質限制下壓縮至 ${(job.targetSize / 1024 / 1024).toFixed(2)} MB。` }, updatedAt: new Date(), completedAt: new Date() }).where(eq(compressionJobs.id, jobId));
  } catch (error) {
    const message = error instanceof Error ? error.message : "UNKNOWN_ERROR";
    const [code, ...rest] = message.split(":");
    await db.update(compressionJobs).set({ status: "failed", stage: "FAILED", errorCode: code, errorMessage: rest.join(":") || "壓縮失敗，請確認檔案完整且格式受支援。", updatedAt: new Date(), completedAt: new Date() }).where(eq(compressionJobs.id, jobId));
  }
}

export async function processCompressionBatch(batchId: string, settings: Partial<CompressionSettings> = {}) {
  const jobs = await db.select().from(compressionJobs).where(eq(compressionJobs.batchId, batchId));
  for (const job of jobs) await processCompressionJob(job.id, settings);
  const completed = await db.select().from(compressionJobs).where(eq(compressionJobs.batchId, batchId));
  const zip = new JSZip();
  let included = 0;
  for (const job of completed) {
    if (!job.resultObjectId || !["completed", "completed_with_warning"].includes(job.status)) continue;
    const result = await readObject(job.resultObjectId);
    zip.file(job.originalFilename.replace(/[\\/:*?"<>|]/g, "_"), result.data);
    included += 1;
  }
  if (!included) throw new Error("COMPRESSION_BATCH_EMPTY:沒有可加入 ZIP 的完成檔案");
  const zipData = Buffer.from(await zip.generateAsync({ type: "nodebuffer", compression: "DEFLATE", compressionOptions: { level: 6 } }));
  const owner = completed[0]?.userId;
  if (!owner) throw new Error("COMPRESSION_BATCH_OWNER_MISSING");
  const stored = await putObject({ userId: owner, filename: `studynova-compressed-${batchId.slice(0, 8)}.zip`, mimeType: "application/zip", data: zipData, allow: ["archive"] });
  await db.update(compressionJobs).set({ zipObjectId: stored.id, updatedAt: new Date() }).where(eq(compressionJobs.batchId, batchId));
  return { zipObjectId: stored.id, included, size: stored.sizeBytes };
}
