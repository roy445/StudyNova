import { fail } from "./core";

/**
 * CSRF Origin 檢查（REQ_CSRF_ORIGIN 曾經是死碼：定義了錯誤代碼卻沒有任何檢查，
 * 跨站請求只靠 SameSite=Lax cookie 在擋）。
 * 只擋「瀏覽器帶著本站以外的 Origin / Referer 來改狀態」的請求：
 * - GET / HEAD / OPTIONS 不改狀態，不檢查。
 * - 沒有 Origin 也沒有 Referer 的請求視為非瀏覽器呼叫（例如 cron-job.org 帶
 *   x-cron-secret 打 /system/cron、其他 API 客戶端），放行。
 * - 用 secret 驗證的端點（/system/cron）放行，驗證由 handler 自己做。
 * - Origin / Referer 屬於本站（請求本身的 origin、NEXT_PUBLIC_SITE_URL、開發環境
 *   的 localhost）才放行。
 */

/** 這個請求是否改狀態（需要 CSRF 檢查）。 */
export function isStateChangingMethod(method: string): boolean {
  return method !== "GET" && method !== "HEAD" && method !== "OPTIONS";
}

/** 從請求取出瀏覽器聲稱的來源：優先 Origin，其次 Referer 的 origin；都沒有回傳 null。 */
export function requestOrigin(req: Request): string | null {
  const origin = req.headers.get("origin")?.trim();
  if (origin) return origin;
  const referer = req.headers.get("referer")?.trim();
  if (!referer) return null;
  try {
    return new URL(referer).origin;
  } catch {
    return null;
  }
}

/** 本站合法的 origin 集合：請求本身的 origin、公開站台網址、開發環境的 localhost。 */
export function siteOrigins(req: Request): Set<string> {
  const origins = new Set<string>();
  try {
    origins.add(new URL(req.url).origin);
  } catch {
    // req.url 在 router 裡已經驗證過，這裡只是防禦。
  }
  const publicUrl = process.env.NEXT_PUBLIC_SITE_URL?.trim();
  if (publicUrl) {
    try {
      origins.add(new URL(publicUrl).origin);
    } catch {
      // 無效的環境變數值，忽略。
    }
  }
  if (process.env.NODE_ENV !== "production") {
    origins.add("http://localhost:3000");
    origins.add("http://127.0.0.1:3000");
  }
  return origins;
}

/** 這個路由是否用 secret 驗證（不是瀏覽器 cookie 驗證），不需要 Origin 檢查。 */
export function isSecretAuthenticatedPath(path: string): boolean {
  return path === "/system/cron";
}

/**
 * 檢查一個狀態改變請求的來源；不合規就丟出 REQ_CSRF_ORIGIN（403）。
 * @param req 請求
 * @param routePath 路由定義的路徑（例如 "/auth/login"）
 */
export function assertCsrfSafe(req: Request, routePath: string): void {
  if (!isStateChangingMethod(req.method)) return;
  if (isSecretAuthenticatedPath(routePath)) return;
  const origin = requestOrigin(req);
  if (!origin) return;
  if (siteOrigins(req).has(origin)) return;
  throw fail("REQ_CSRF_ORIGIN");
}
