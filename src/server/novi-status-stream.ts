import { AppError } from "./errors";
import type { NoviStatus } from "@/lib/novi-status";

/**
 * 把一次 Novi 工作包成 SSE：工作做到哪一步就送 status 事件，
 * 完成送 done（結果與原本 JSON 的 data 相同），失敗送 error
 * （格式與一般 API 錯誤相同，前端照舊顯示錯誤代碼）。
 */
export function noviStatusStream(run: (emit: (status: NoviStatus) => void) => Promise<unknown>): Response {
  const encoder = new TextEncoder();
  const stream = new ReadableStream<Uint8Array>({
    async start(controller) {
      let closed = false;
      const send = (event: string, data: unknown) => {
        if (closed) return;
        try {
          controller.enqueue(encoder.encode(`event: ${event}\ndata: ${JSON.stringify(data)}\n\n`));
        } catch {
          closed = true;
        }
      };
      try {
        const result = await run((status) => send("status", status));
        send("done", result ?? null);
      } catch (err) {
        if (err instanceof AppError) {
          send("error", { code: err.code, message: err.message, hint: err.hint, requestId: err.requestId, details: err.details, docs: `/faq?code=${encodeURIComponent(err.code)}` });
        } else {
          console.error("[novi-status-stream] failed", err);
          send("error", { code: "SN-SYS-9901", message: err instanceof Error ? err.message : "未知錯誤", hint: "請稍後再試。", docs: "/faq?code=SN-SYS-9901" });
        }
      } finally {
        closed = true;
        try {
          controller.close();
        } catch {
          /* already closed */
        }
      }
    },
  });
  return new Response(stream, {
    headers: {
      "content-type": "text/event-stream; charset=utf-8",
      "cache-control": "private, no-cache, no-transform",
      connection: "keep-alive",
      "x-accel-buffering": "no",
    },
  });
}
