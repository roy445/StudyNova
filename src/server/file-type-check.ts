import { fail } from "./core";

/**
 * 以 magic bytes 驗證上傳檔案的真實類型。
 * 過去只檢查客戶端宣稱的 MIME 字串與副檔名，一個宣稱 image/png 的檔案裡面
 * 可以是任何東西；這些檔案隨後會被 pdfjs-dist / sharp 在伺服器端解析。
 * 這裡用 file-type 讀檔頭的 magic number，比對真實類型與宣稱是否一致。
 */

/** MIME 別名正規化：同一個格式的不同寫法視為同一種。 */
const MIME_ALIASES: Record<string, string> = {
  "image/jpg": "image/jpeg",
  "audio/x-wav": "audio/wav",
  "audio/mp3": "audio/mpeg",
  "audio/x-m4a": "audio/mp4",
  // WebM 容器不分音訊／影片：file-type 一律辨識為 video/webm（已用 ffmpeg 產生的
  // 音訊／影片 webm 實測，連前 8KB 也一樣）。不加這個別名，合法的音訊 webm 會被誤擋。
  "audio/webm": "video/webm",
  // Office 文件是容器格式：.xls 是 OLE2 複合文件（file-type 辨識為 application/x-cfb），
  // .xlsx／.docx 是 ZIP 容器（file-type 辨識為 application/zip）。不加這個別名，
  // 題庫直傳的合法試算表／文件會被誤擋（zip 容器本身仍須是真的 zip，HTML 假冒仍會被擋）。
  "application/vnd.ms-excel": "application/x-cfb",
  "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet": "application/zip",
  "application/vnd.openxmlformats-officedocument.wordprocessingml.document": "application/zip",
};

export function normalizeMime(mime: string): string {
  const base = mime.split(";")[0].trim().toLowerCase();
  return MIME_ALIASES[base] ?? base;
}

/** 沒有 magic number 的純文字類型：file-type 無法辨識是正常的（CSV 也沒有檔頭，是純文字）。 */
const TEXT_MIMES = new Set(["text/plain", "text/markdown", "application/json", "text/csv"]);

export function isTextMime(mime: string): boolean {
  return TEXT_MIMES.has(normalizeMime(mime));
}

/**
 * 驗證 data 的真實類型是否與宣稱的 MIME 相符，不符就丟出 FILE_TYPE_MISMATCH。
 * - file-type 辨識出類型時，必須與宣稱一致（正規化後比較）。
 * - file-type 辨識不出時，只有純文字類型放行——二進位檔案一定有可辨識的檔頭，
 *   辨識不出代表內容可疑（例如把 HTML / 腳本檔改名成 .png）。
 */
export async function assertRealFileType(data: Buffer, claimedMime: string): Promise<void> {
  const claimed = normalizeMime(claimedMime);
  const { fileTypeFromBuffer } = await import("file-type");
  const detected = await fileTypeFromBuffer(data);
  if (detected) {
    const real = normalizeMime(detected.mime);
    if (real !== claimed) {
      throw fail("FILE_TYPE_MISMATCH", {
        message: `檔案內容是 ${detected.mime}，與宣稱的 ${claimedMime} 不符`,
        details: { detectedMime: detected.mime, detectedExt: detected.ext, claimedMime },
      });
    }
    return;
  }
  if (!isTextMime(claimed)) {
    throw fail("FILE_TYPE_MISMATCH", {
      message: `無法辨識檔案真實類型（宣稱 ${claimedMime}）`,
      details: { claimedMime },
    });
  }
}
