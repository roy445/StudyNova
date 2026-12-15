/**
 * Novi 真實狀態（Wei 2026-12-15：「狀態請如實顯示 思考／回覆／生圖／
 * 查看頁面等等，現在她都顯示回覆中」）。
 *
 * 狀態只能由伺服器在真的做到那一步時送出（SSE status 事件），前端
 * 不自己猜、不輪播假進度。沒收到事件前只顯示「正在傳送」。
 */
export type NoviStatusKind =
  | "sending"
  | "reading_message"
  | "viewing_page"
  | "viewing_zone"
  | "viewing_attachment"
  | "thinking"
  | "replying"
  | "generating_image"
  | "generating_file"
  | "executing";

export type NoviStatus = { kind: NoviStatusKind; label: string };

export const NOVI_STATUS_LABEL: Record<NoviStatusKind, string> = {
  sending: "正在傳送",
  reading_message: "正在讀你的訊息",
  viewing_page: "正在查看這個頁面",
  viewing_zone: "正在查看專區",
  viewing_attachment: "正在查看你傳的檔案",
  thinking: "正在思考",
  replying: "正在整理回覆",
  generating_image: "正在生成圖片",
  generating_file: "正在生成檔案",
  executing: "正在執行",
};

export function noviStatus(kind: NoviStatusKind, detail?: string): NoviStatus {
  return { kind, label: detail ? `${NOVI_STATUS_LABEL[kind]}：${detail}` : NOVI_STATUS_LABEL[kind] };
}

export function isNoviStatus(value: unknown): value is NoviStatus {
  if (!value || typeof value !== "object") return false;
  const v = value as { kind?: unknown; label?: unknown };
  return typeof v.kind === "string" && v.kind in NOVI_STATUS_LABEL && typeof v.label === "string" && v.label.length > 0;
}

/** 解析一段 SSE 文字，回傳事件與未完整的尾巴（串流分段用）。 */
export function parseSseChunk(buffer: string): { events: Array<{ event: string; data: unknown }>; rest: string } {
  const events: Array<{ event: string; data: unknown }> = [];
  let rest = buffer;
  for (;;) {
    const idx = rest.indexOf("\n\n");
    if (idx < 0) break;
    const block = rest.slice(0, idx);
    rest = rest.slice(idx + 2);
    let event = "message";
    const dataLines: string[] = [];
    for (const line of block.split("\n")) {
      if (line.startsWith("event:")) event = line.slice(6).trim();
      else if (line.startsWith("data:")) dataLines.push(line.slice(5).trim());
    }
    if (!dataLines.length) continue;
    try {
      events.push({ event, data: JSON.parse(dataLines.join("\n")) });
    } catch {
      /* 壞掉的事件略過，不讓聊天壞掉 */
    }
  }
  return { events, rest };
}
