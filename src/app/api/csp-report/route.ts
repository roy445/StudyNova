export const dynamic = "force-dynamic";
export const runtime = "nodejs";

/**
 * CSP 違規回報端點（搭配 Content-Security-Policy-Report-Only）。
 * 只記錄到伺服器日誌，不寫資料庫、不回傳內容，避免被濫用灌爆。
 */
export async function POST(request: Request): Promise<Response> {
  try {
    const body = (await request.json()) as Record<string, unknown>;
    const report = (body["csp-report"] ?? body) as Record<string, unknown>;
    if (report && typeof report === "object") {
      const summary = {
        blockedUri: typeof report["blocked-uri"] === "string" ? report["blocked-uri"] : undefined,
        violatedDirective: typeof report["violated-directive"] === "string" ? report["violated-directive"] : undefined,
        effectiveDirective: typeof report["effective-directive"] === "string" ? report["effective-directive"] : undefined,
        documentUri: typeof report["document-uri"] === "string" ? report["document-uri"] : undefined,
      };
      console.warn("[csp-report]", summary);
    }
  } catch {
    // 回報解析失敗就忽略——這個端點永遠不該影響站台。
  }
  return new Response(null, { status: 204 });
}
