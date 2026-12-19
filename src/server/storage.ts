import { createHmac, randomUUID, timingSafeEqual } from "node:crypto";
import { eq } from "drizzle-orm";
import { db } from "@/db";
import { storageObjects } from "@/db/schema";
import { fail, randomToken } from "./core";
import { assertRealFileType } from "./file-type-check";
import { del as deleteBlob, get as getBlob, head as headBlob } from "@vercel/blob";

export type StorageDriver = "db" | "s3";

const MAX_BYTES = Number(process.env.MAX_UPLOAD_BYTES || 50 * 1024 * 1024);

export const ALLOWED_MIME: Record<string, string[]> = {
  image: ["image/png", "image/jpeg", "image/jpg", "image/webp", "image/avif", "image/heic"],
  pdf: ["application/pdf"],
  text: ["text/plain", "text/markdown", "application/json"],
  audio: ["audio/webm", "audio/ogg", "audio/mpeg", "audio/mp4", "audio/wav", "audio/x-wav", "audio/mp3"],
  video: ["video/mp4", "video/webm", "video/quicktime"],
  archive: ["application/zip"],
};

export function s3Configured(): boolean {
  return Boolean(process.env.S3_BUCKET && process.env.S3_ACCESS_KEY_ID && process.env.S3_SECRET_ACCESS_KEY);
}

export function activeDriver(): StorageDriver {
  return s3Configured() ? "s3" : "db";
}

function extensionOf(filename: string) {
  const m = /\.([a-z0-9]{1,8})$/i.exec(filename);
  return m ? m[1].toLowerCase() : "";
}

const EXT_WHITELIST = new Set([
  "png", "jpg", "jpeg", "webp", "avif", "heic", "pdf", "txt", "md", "json", "webm", "mp4", "mov", "ogg", "mp3", "m4a", "wav", "zip",
]);

async function s3Client() {
  const { S3Client } = await import("@aws-sdk/client-s3");
  return new S3Client({
    region: process.env.S3_REGION || "auto",
    endpoint: process.env.S3_ENDPOINT || undefined,
    forcePathStyle: Boolean(process.env.S3_FORCE_PATH_STYLE === "true" || process.env.S3_ENDPOINT),
    credentials: {
      accessKeyId: process.env.S3_ACCESS_KEY_ID!,
      secretAccessKey: process.env.S3_SECRET_ACCESS_KEY!,
    },
  });
}

export async function createPresignedUpload(params: { userId: string; filename: string; mimeType: string; sizeBytes: number; allow?: Array<keyof typeof ALLOWED_MIME>; maxBytes?: number }) {
  const { userId, filename, mimeType, sizeBytes } = params;
  if (!s3Configured()) throw fail("FILE_STORAGE_MISCONFIG", { message: "Vercel 直傳需要設定 S3 / R2 Object Storage" });
  const maxBytes = params.maxBytes ?? MAX_BYTES;
  if (!sizeBytes || sizeBytes > maxBytes) throw fail("FILE_TOO_LARGE", { hint: `單檔上限為 ${(maxBytes / 1024 / 1024).toFixed(0)}MB，請壓縮後再上傳。` });
  const baseMime = mimeType.split(";")[0].trim().toLowerCase();
  const allowedMimes = (params.allow ?? ["image", "pdf"]).flatMap((key) => ALLOWED_MIME[key]);
  if (!allowedMimes.includes(baseMime)) throw fail("FILE_MIME_UNSUPPORTED", { message: `不支援的檔案類型：${baseMime}` });
  const ext = extensionOf(filename);
  if (ext && !EXT_WHITELIST.has(ext)) throw fail("FILE_EXT_UNSUPPORTED", { message: `不支援的副檔名：.${ext}` });
  const storageKey = `${userId}/weekly/${new Date().toISOString().slice(0, 10)}/${randomToken(18)}${ext ? `.${ext}` : ""}`;
  const rows = await db.insert(storageObjects).values({ userId, driver: "s3", storageKey, bucket: process.env.S3_BUCKET!, mimeType: baseMime, sizeBytes, filename: filename.slice(0, 180), data: null }).returning({ id: storageObjects.id });
  const { PutObjectCommand } = await import("@aws-sdk/client-s3");
  const { getSignedUrl } = await import("@aws-sdk/s3-request-presigner");
  const uploadUrl = await getSignedUrl(await s3Client(), new PutObjectCommand({ Bucket: process.env.S3_BUCKET!, Key: storageKey, ContentType: baseMime, ContentLength: sizeBytes }), { expiresIn: 900 });
  return { objectId: rows[0].id, objectKey: storageKey, uploadUrl, contentType: baseMime, expiresAt: new Date(Date.now() + 900_000).toISOString() };
}

export async function verifyPresignedUpload(objectId: string, expectedSize: number, expectedMime: string) {
  const row = (await db.select().from(storageObjects).where(eq(storageObjects.id, objectId)).limit(1))[0];
  if (!row || row.driver !== "s3") throw fail("FILE_NOT_FOUND");
  const { HeadObjectCommand } = await import("@aws-sdk/client-s3");
  const res = await (await s3Client()).send(new HeadObjectCommand({ Bucket: row.bucket, Key: row.storageKey }));
  const size = Number(res.ContentLength ?? 0);
  const mime = String(res.ContentType ?? "").split(";")[0].toLowerCase();
  if (size !== expectedSize || mime !== expectedMime.toLowerCase()) throw fail("FILE_UPLOAD_INCOMPLETE", { message: "檔案尚未完整上傳，或檔案大小／格式與原本不一致" });
  // 以 magic bytes 驗證真實類型：只抓檔頭 8KB 就夠 file-type 判斷（真實檔案的檔頭一定在這裡）。
  const { GetObjectCommand } = await import("@aws-sdk/client-s3");
  const ranged = await (await s3Client()).send(new GetObjectCommand({ Bucket: row.bucket, Key: row.storageKey, Range: "bytes=0-8191" }));
  const head = await ranged.Body?.transformToByteArray();
  if (!head) throw fail("FILE_READ_FAILED");
  await assertRealFileType(Buffer.from(head), mime);
  return row;
}

export async function putObject(params: {
  userId: string | null;
  filename: string;
  mimeType: string;
  data: Buffer;
  allow: Array<keyof typeof ALLOWED_MIME>;
}) {
  const { userId, filename, mimeType, data, allow } = params;
  if (!data.length) throw fail("FILE_EMPTY");
  if (data.length > MAX_BYTES) throw fail("FILE_TOO_LARGE", { hint: `單檔上限為 ${(MAX_BYTES / 1024 / 1024).toFixed(0)}MB，請壓縮後再上傳。` });
  const allowedMimes = allow.flatMap((k) => ALLOWED_MIME[k]);
  const baseMime = mimeType.split(";")[0].trim().toLowerCase();
  if (!allowedMimes.includes(baseMime)) throw fail("FILE_MIME_UNSUPPORTED", { message: `不支援的檔案類型：${baseMime}` });
  const ext = extensionOf(filename);
  if (ext && !EXT_WHITELIST.has(ext)) throw fail("FILE_EXT_UNSUPPORTED", { message: `不支援的副檔名：.${ext}` });
  // 以 magic bytes 驗證真實類型，不只相信客戶端宣稱的 MIME 與副檔名。
  await assertRealFileType(data, baseMime);

  const driver = activeDriver();
  const storageKey = `${userId ?? "system"}/${new Date().toISOString().slice(0, 10)}/${randomUUID()}${ext ? `.${ext}` : ""}`;

  if (driver === "s3") {
    const { PutObjectCommand } = await import("@aws-sdk/client-s3");
    const client = await s3Client();
    await client.send(
      new PutObjectCommand({
        Bucket: process.env.S3_BUCKET!,
        Key: storageKey,
        Body: data,
        ContentType: baseMime,
      }),
    );
  }

  const rows = await db
    .insert(storageObjects)
    .values({
      userId,
      driver,
      storageKey,
      bucket: driver === "s3" ? process.env.S3_BUCKET! : "",
      mimeType: baseMime,
      sizeBytes: data.length,
      filename: filename.slice(0, 180),
      data: driver === "db" ? data : null,
    })
    .returning({ id: storageObjects.id, storageKey: storageObjects.storageKey, mimeType: storageObjects.mimeType, sizeBytes: storageObjects.sizeBytes });
  return rows[0];
}

const BLOB_HEAD_BYTES = 8192;

/** 讀取 Response body 最多 maxBytes；超過就取消串流，避免 Range 被忽略時下載整個檔案。 */
async function readResponseHead(response: Response, maxBytes: number): Promise<Buffer> {
  const reader = response.body?.getReader();
  if (!reader) return Buffer.from(await response.arrayBuffer()).subarray(0, maxBytes);
  const chunks: Buffer[] = [];
  let total = 0;
  try {
    for (;;) {
      const { done, value } = await reader.read();
      if (done || !value) break;
      const take = Math.min(value.length, maxBytes - total);
      chunks.push(Buffer.from(value.subarray(0, take)));
      total += take;
      if (total >= maxBytes) {
        await reader.cancel().catch(() => undefined);
        break;
      }
    }
  } finally {
    reader.releaseLock();
  }
  return Buffer.concat(chunks);
}

/**
 * 以 magic bytes 驗證 Vercel Blob 上檔案的真實類型（給直傳路徑用）。
 * 只用 ranged fetch 抓檔頭 8KB（與 verifyPresignedUpload 相同做法），不下載整個檔案。
 * 抓不到／驗不過一律 fail closed：丟 FILE_READ_FAILED 或 FILE_TYPE_MISMATCH。
 * 呼叫端要在失敗時刪除該 Blob，不要讓未驗證的檔案留在儲存空間。
 * 回傳 head() 的 size 與 contentType，供呼叫端續用。
 */
/**
 * Vercel Blob 直傳後，剛上傳的檔案要過一小段時間才會被 head() 看到。
 * 2026-12-13 實測：onUploadCompleted 與上傳完成端點立刻呼叫 head() 會拿到
 * 404（"The requested blob does not exist"），接著舊程式把 Blob 刪掉、
 * 回報 SN-FILE-7006／7008，使用者被迫重新上傳。這裡用退避重試等它出現，
 * 只有重試完還看不到才回傳 null（fail closed）。重試總長約 6.75 秒。
 */
const BLOB_HEAD_RETRY_DELAYS_MS = [250, 500, 1000, 2000, 3000, 5000];

/** 上傳 token 與 head/get/del 必須用同一個 Blob store；不帶 token 時 SDK 可能改用 OIDC/BLOB_STORE_ID 指向另一個 store，剛上傳的檔案就會查不到。 */
export function blobToken(): string | undefined {
  return process.env.BLOB_READ_WRITE_TOKEN || undefined;
}

/** 只有真的驗出假檔案（類型不符）才刪 Blob；查不到/讀不到可能是還沒登記完成，刪了就救不回來。 */
export function isBlobTypeMismatch(error: unknown): boolean {
  return Boolean(error && typeof error === "object" && "code" in error && (error as {code?:unknown}).code === "SN-FILE-7009");
}

export async function headBlobWithRetry(pathname: string): Promise<Awaited<ReturnType<typeof headBlob>> | null> {
  let lastError: unknown = null;
  for (let attempt = 0; attempt <= BLOB_HEAD_RETRY_DELAYS_MS.length; attempt++) {
    try {
      const metadata = await headBlob(pathname, { token: blobToken() });
      if (metadata) return metadata;
    } catch (error) {
      lastError = error;
    }
    if (attempt < BLOB_HEAD_RETRY_DELAYS_MS.length) {
      await new Promise((resolve) => setTimeout(resolve, BLOB_HEAD_RETRY_DELAYS_MS[attempt]));
    }
  }
  if (lastError) console.error("[blob] head() retry exhausted", { pathname: pathname.slice(0, 180), error: lastError instanceof Error ? lastError.message.slice(0, 180) : "unknown" });
  return null;
}

export async function verifyBlobFileType(pathname: string, claimedMime: string): Promise<{ size: number; contentType: string }> {
  // Private Blob 不能用未授權 fetch(metadata.url) 讀檔頭（會被拒，舊程式還會因此刪掉剛上傳的檔案）。
  // 用 get(access:"private") 同時拿到 metadata 與串流，只讀前 8KB 就取消。
  let lastError: unknown = null;
  for (let attempt = 0; attempt <= BLOB_HEAD_RETRY_DELAYS_MS.length; attempt++) {
    try {
      const result = await getBlob(pathname, { access: "private", token: blobToken() });
      if (result?.stream && result.blob) {
        const headBytes = await readResponseHead(new Response(result.stream), BLOB_HEAD_BYTES);
        if (!headBytes.length) throw fail("FILE_READ_FAILED", { message: "無法讀取上傳的檔案，請重新上傳。" });
        await assertRealFileType(headBytes, claimedMime);
        return { size: Number(result.blob.size), contentType: String(result.blob.contentType || claimedMime).split(";")[0].trim().toLowerCase() };
      }
      lastError = new Error("The requested blob does not exist");
    } catch (error) {
      if (isBlobTypeMismatch(error)) throw error;
      lastError = error;
    }
    if (attempt < BLOB_HEAD_RETRY_DELAYS_MS.length) {
      await new Promise((resolve) => setTimeout(resolve, BLOB_HEAD_RETRY_DELAYS_MS[attempt]));
    }
  }
  if (lastError) console.error("[blob] get() retry exhausted", { pathname: pathname.slice(0, 180), error: lastError instanceof Error ? lastError.message.slice(0, 180) : "unknown" });
  throw fail("FILE_READ_FAILED", { message: "無法讀取上傳的檔案，請重新上傳。" });
}

export async function registerBlobObject(params: { userId: string; pathname: string; filename: string; mimeType: string; sizeBytes: number }) {
  if (!process.env.BLOB_READ_WRITE_TOKEN) throw fail("FILE_STORAGE_MISCONFIG", { message: "Vercel Blob 尚未設定 BLOB_READ_WRITE_TOKEN" });
  const baseMime = params.mimeType.split(";")[0].trim().toLowerCase();
  // 直傳路徑：瀏覽器直接上傳到 Blob，伺服器只登記 metadata。登記前先驗真實類型，
  // 驗不過就刪除該 Blob 再拒絕，不讓假檔案留在儲存空間。
  try {
    await verifyBlobFileType(params.pathname, baseMime);
  } catch (error) {
    if (isBlobTypeMismatch(error)) await deleteBlob(params.pathname, { token: blobToken() }).catch(() => undefined);
    throw error;
  }
  const rows = await db.insert(storageObjects).values({ userId: params.userId, driver: "blob", storageKey: params.pathname, bucket: "", mimeType: baseMime, sizeBytes: params.sizeBytes, filename: params.filename.slice(0, 180), data: null }).returning({ id: storageObjects.id, storageKey: storageObjects.storageKey, mimeType: storageObjects.mimeType, sizeBytes: storageObjects.sizeBytes });
  return rows[0];
}

export async function readObject(objectId: string): Promise<{ data: Buffer; mimeType: string; filename: string; userId: string | null }> {
  const rows = await db.select().from(storageObjects).where(eq(storageObjects.id, objectId)).limit(1);
  const row = rows[0];
  if (!row) throw fail("FILE_NOT_FOUND");
  if (row.driver === "s3") {
    const { GetObjectCommand } = await import("@aws-sdk/client-s3");
    const client = await s3Client();
    const res = await client.send(new GetObjectCommand({ Bucket: row.bucket, Key: row.storageKey }));
    const bytes = await res.Body?.transformToByteArray();
    if (!bytes) throw fail("FILE_READ_FAILED");
    return { data: Buffer.from(bytes), mimeType: row.mimeType, filename: row.filename, userId: row.userId };
  }
  if (row.driver === "blob") {
    if (/^https?:\/\//i.test(row.storageKey)) {
      const response = await fetch(row.storageKey);
      if (!response.ok) throw fail("FILE_READ_FAILED");
      return { data: Buffer.from(await response.arrayBuffer()), mimeType: row.mimeType, filename: row.filename, userId: row.userId };
    }
    const result = await getBlob(row.storageKey, { access: "private", token: blobToken() });
    if (!result?.stream) throw fail("FILE_READ_FAILED");
    return { data: Buffer.from(await new Response(result.stream).arrayBuffer()), mimeType: row.mimeType, filename: row.filename, userId: row.userId };
  }
  if (!row.data) throw fail("FILE_READ_FAILED", { message: "檔案內容遺失" });
  return { data: Buffer.from(row.data), mimeType: row.mimeType, filename: row.filename, userId: row.userId };
}

export async function objectOwner(objectId: string) {
  const rows = await db
    .select({ userId: storageObjects.userId, mimeType: storageObjects.mimeType })
    .from(storageObjects)
    .where(eq(storageObjects.id, objectId))
    .limit(1);
  return rows[0] ?? null;
}

export async function deleteObject(objectId: string, requesterId: string, isAdmin: boolean) {
  const owner = await objectOwner(objectId);
  if (!owner) throw fail("FILE_NOT_FOUND");
  if (owner.userId !== requesterId && !isAdmin) throw fail("PERM_FILE_DENIED");
  const rows = await db.select().from(storageObjects).where(eq(storageObjects.id, objectId)).limit(1);
  const row = rows[0];
  if (row?.driver === "s3") {
    const { DeleteObjectCommand } = await import("@aws-sdk/client-s3");
    const client = await s3Client();
    await client.send(new DeleteObjectCommand({ Bucket: row.bucket, Key: row.storageKey }));
  }
  if (row?.driver === "blob") await deleteBlob(row.storageKey, { token: blobToken() });
  await db.delete(storageObjects).where(eq(storageObjects.id, objectId));
}

/* ------------------------------------------------------- signed URLs */

function signingSecret() {
  const secret = process.env.SESSION_SECRET || process.env.STORAGE_SECRET;
  if (!secret) throw fail("FILE_STORAGE_MISCONFIG");
  return secret;
}

export function signObjectUrl(objectId: string, viewerId: string, ttlSec = 900): string {
  const exp = Math.floor(Date.now() / 1000) + ttlSec;
  const sig = createHmac("sha256", signingSecret()).update(`${objectId}.${viewerId}.${exp}`).digest("base64url");
  return `/api/files/${objectId}?exp=${exp}&sig=${sig}&v=${viewerId}`;
}

export function verifyObjectSignature(objectId: string, viewerId: string, exp: number, sig: string): boolean {
  if (!Number.isFinite(exp) || exp * 1000 < Date.now()) return false;
  const expected = createHmac("sha256", signingSecret()).update(`${objectId}.${viewerId}.${exp}`).digest("base64url");
  const a = Buffer.from(expected);
  const b = Buffer.from(sig);
  if (a.length !== b.length) return false;
  return timingSafeEqual(a, b);
}

export async function storageHealth() {
  const driver = activeDriver();
  try {
    if (driver === "s3") {
      const { HeadBucketCommand } = await import("@aws-sdk/client-s3");
      const client = await s3Client();
      await client.send(new HeadBucketCommand({ Bucket: process.env.S3_BUCKET! }));
      return { status: "healthy" as const, driver, detail: `S3 bucket ${process.env.S3_BUCKET}` };
    }
    await db.select({ id: storageObjects.id }).from(storageObjects).limit(1);
    return { status: "healthy" as const, driver, detail: "PostgreSQL 物件儲存（開發／單機模式）" };
  } catch {
    return { status: "error" as const, driver, detail: "儲存服務無法連線" };
  }
}
