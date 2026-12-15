/**
 * VAPID 金鑰格式檢查（client / server 共用，純函式）。
 *
 * 2026-12-15 Wei 回報「通知還是開啟不了」後稽核發現：伺服器以前只檢查
 * VAPID_PUBLIC_KEY / VAPID_PRIVATE_KEY「有沒有值」，不檢查格式。金鑰貼錯
 * （多帶引號、公私鑰貼反、貼到 PEM、只設在 Preview 沒設 Production…）時，
 * /push/config 仍回 configured: true，學生按下開啟才在訂閱或送出時失敗，
 * 而且錯誤訊息還會誤導成「還沒有裝置訂閱」。
 *
 * 這裡把「格式正確」定義清楚，server 的 pushConfigured() 與 client 的
 * 訂閱前檢查共用同一套標準。注意：格式正確不保證公私鑰是同一對，
 * 配對錯誤只能在真的送出推播（401/403）時發現，見 notify.ts 的 log。
 */

/** 去掉貼上環境變數時常見的雜質：前後空白、換行、包住整串的引號。 */
export function cleanVapidKey(value: string | null | undefined): string {
  let cleaned = (value ?? "").trim().replace(/\s+/g, "");
  if (cleaned.length >= 2) {
    const first = cleaned[0];
    const last = cleaned[cleaned.length - 1];
    if ((first === '"' && last === '"') || (first === "'" && last === "'")) {
      cleaned = cleaned.slice(1, -1).trim();
    }
  }
  return cleaned;
}

export function decodeBase64Url(value: string): Uint8Array | null {
  const cleaned = cleanVapidKey(value);
  if (!cleaned || !/^[A-Za-z0-9_-]+={0,2}$/.test(cleaned)) return null;
  const padding = "=".repeat((4 - (cleaned.length % 4)) % 4);
  const base64 = (cleaned.replace(/=+$/, "") + padding).replace(/-/g, "+").replace(/_/g, "/");
  try {
    const raw = atob(base64);
    return Uint8Array.from(raw, (char) => char.charCodeAt(0));
  } catch {
    return null;
  }
}

/** VAPID 公鑰是未壓縮的 P-256 點：65 bytes、第一個 byte 是 0x04。 */
export function isValidVapidPublicKey(value: string | null | undefined): boolean {
  const bytes = decodeBase64Url(value ?? "");
  return Boolean(bytes && bytes.length === 65 && bytes[0] === 0x04);
}

/** VAPID 私鑰是 32 bytes 的 P-256 私鑰純量（base64url 約 43 字元）。 */
export function isValidVapidPrivateKey(value: string | null | undefined): boolean {
  const bytes = decodeBase64Url(value ?? "");
  return Boolean(bytes && bytes.length === 32);
}

/** VAPID subject 必須是 mailto: 或 https: 開頭，web-push 會直接 throw。 */
export function isValidVapidSubject(value: string | null | undefined): boolean {
  const cleaned = (value ?? "").trim();
  return cleaned.startsWith("mailto:") || cleaned.startsWith("https:");
}

export function vapidConfigValid(input: {
  publicKey: string | null | undefined;
  privateKey: string | null | undefined;
  subject: string | null | undefined;
}): boolean {
  return isValidVapidPublicKey(input.publicKey)
    && isValidVapidPrivateKey(input.privateKey)
    && isValidVapidSubject(input.subject);
}
