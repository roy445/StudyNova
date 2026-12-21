/** Novi 直接在學生上傳原圖上畫螢光筆（Wei 2026-12-20）。
 * 意圖判斷與座標正規化放這裡（純函式可測）；實際疊圖在 server。
 * 重點：不是重新生成一張圖，是保留原圖完整內容，只在重點上疊半透明筆觸。
 */
export type HighlightColor = "yellow" | "pink" | "mint" | "blue" | "orange";
export type HighlightCategory = "key" | "vocab" | "grammar" | "answer";
export type HighlightBox = {
  /** 0–1000 正規化座標（相對原圖寬高），模型回傳後一律夾在此範圍。 */
  x: number; y: number; w: number; h: number;
  text: string;
  category: HighlightCategory;
  color: HighlightColor;
};

const HIGHLIGHT_PATTERN = /螢光筆|螢光|畫記|劃記|標記重點|標示重點|畫重點|劃重點|圈重點|highlight/i;
const ON_IMAGE_PATTERN = /在(?:這張|那張|圖片|圖|照片|原圖)|直接(?:在|畫|劃|標)|原圖|圖片(?:上|裡|中)|圖(?:上|裡|中)|照片(?:上|裡|中)|on (?:the|this) (?:image|photo|picture)/i;
const DECLINED_PATTERN = /不要(?:畫|劃|標|螢光)|不用(?:畫|劃|標|螢光)|別(?:畫|劃|標)/;

/** 學生是不是要 Novi 在上傳圖片上畫螢光筆。有附圖時「畫重點」即成立；
 * 沒附圖但明說在圖片上，也成立（接續上一則上傳的圖）。 */
export function isHighlightOnImageRequest(text: string, hasAttachments: boolean): boolean {
  const t = text ?? "";
  if (DECLINED_PATTERN.test(t)) return false;
  if (!HIGHLIGHT_PATTERN.test(t)) return false;
  return hasAttachments || ON_IMAGE_PATTERN.test(t);
}

export function parseHighlightColor(text: string): HighlightColor | null {
  const t = text ?? "";
  if (/粉紅|粉色|桃紅|pink/i.test(t)) return "pink";
  if (/綠色|薄荷|mint|green/i.test(t)) return "mint";
  if (/藍色|blue/i.test(t)) return "blue";
  if (/橘色|橙色|orange/i.test(t)) return "orange";
  if (/黃色|yellow/i.test(t)) return "yellow";
  return null;
}

const CATEGORY_COLOR: Record<HighlightCategory, HighlightColor> = {
  key: "yellow", vocab: "mint", grammar: "pink", answer: "orange",
};

function clamp(n: unknown, min: number, max: number): number | null {
  const v = typeof n === "number" ? n : Number(n);
  if (!Number.isFinite(v)) return null;
  return Math.min(max, Math.max(min, v));
}

/** 模型座標一律驗證：支援 0–1000 與 0–1 兩種尺度、x1/y1/x2/y2 與 x/y/w/h。
 * 太小（點）或太大（整頁塗滿）直接丟棄，避免把原圖糊掉。 */
export function normalizeHighlightBoxes(raw: unknown, forcedColor?: HighlightColor | null): HighlightBox[] {
  const list = Array.isArray(raw) ? raw : [];
  const boxes: HighlightBox[] = [];
  for (const item of list.slice(0, 40)) {
    if (!item || typeof item !== "object") continue;
    const r = item as Record<string, unknown>;
    let x = clamp(r.x ?? r.x1 ?? r.left, 0, 1000);
    let y = clamp(r.y ?? r.y1 ?? r.top, 0, 1000);
    let w = clamp(r.w ?? r.width, 0, 1000);
    let h = clamp(r.h ?? r.height, 0, 1000);
    if ((w === null || h === null) && r.x2 !== undefined && r.y2 !== undefined) {
      const x2 = clamp(r.x2, 0, 1000); const y2 = clamp(r.y2, 0, 1000);
      if (x !== null && x2 !== null) w = Math.abs(x2 - x);
      if (y !== null && y2 !== null) h = Math.abs(y2 - y);
      if (x !== null && x2 !== null) x = Math.min(x, x2);
      if (y !== null && y2 !== null) y = Math.min(y, y2);
    }
    if (x === null || y === null || w === null || h === null) continue;
    // 0–1 尺度自動放大（四個值都 ≤1 才算，避免誤判小框）
    if (x <= 1 && y <= 1 && w <= 1 && h <= 1) { x *= 1000; y *= 1000; w *= 1000; h *= 1000; }
    w = Math.min(w, 1000 - x); h = Math.min(h, 1000 - y);
    if (w < 8 || h < 6) continue;               // 太小看不到
    if (w > 980 && h > 500) continue;           // 整頁塗滿不是重點
    const category: HighlightCategory = ["vocab", "grammar", "answer"].includes(String(r.category))
      ? (String(r.category) as HighlightCategory) : "key";
    boxes.push({
      x, y, w, h,
      text: typeof r.text === "string" ? r.text.slice(0, 120) : "",
      category,
      color: forcedColor ?? CATEGORY_COLOR[category],
    });
  }
  // 同一行重疊框合併，避免螢光筆疊兩層變太深
  boxes.sort((a, b) => a.y - b.y || a.x - b.x);
  const merged: HighlightBox[] = [];
  for (const box of boxes) {
    const prev = merged[merged.length - 1];
    const sameLine = prev && Math.abs(prev.y - box.y) < Math.max(prev.h, box.h) * 0.6
      && box.x < prev.x + prev.w + 12 && prev.color === box.color;
    if (sameLine) {
      const right = Math.max(prev.x + prev.w, box.x + box.w);
      prev.x = Math.min(prev.x, box.x); prev.w = right - prev.x;
      prev.y = Math.min(prev.y, box.y); prev.h = Math.max(prev.h, box.h);
      if (box.text && !prev.text.includes(box.text)) prev.text = `${prev.text} ${box.text}`.trim().slice(0, 160);
    } else merged.push({ ...box });
  }
  return merged.slice(0, 24);
}

/** 事後說「那張直接畫螢光筆」時，只接最近一次上傳的那一批。
 * 不能把整段對話所有舊附件都撈出來劃——附件是一次性的，學生說
 * 「那張」指的是最近那批，撈舊圖會多劃他沒要的圖。 */
export function latestAttachmentIds(
  messages: Array<{ action?: unknown }>,
): string[] {
  for (let i = messages.length - 1; i >= 0; i -= 1) {
    const a = messages[i]?.action as { type?: string; payload?: { contextIds?: unknown } } | null;
    if (a?.type !== "user_attachments" || !Array.isArray(a.payload?.contextIds)) continue;
    const ids = a.payload.contextIds.filter((id): id is string => typeof id === "string");
    if (ids.length) return [...new Set(ids)].slice(0, 8);
  }
  return [];
}

/** 有圖一處重點都沒找到時回白話錯誤（第幾張），全有才回 null。
 * 不能把沒劃的原圖當完成品給回——學生會以為劃好了。 */
export function highlightEmptyMessage(counts: number[]): string | null {
  const empty = counts.map((c, i) => (c > 0 ? null : i + 1)).filter((n): n is number => n !== null);
  if (!empty.length) return null;
  return `第 ${empty.join("、")} 張沒有找到可以劃的重點，圖沒有被改動。請說清楚要劃什麼（例如「劃單字」或「劃答案」）再試一次。`;
}
