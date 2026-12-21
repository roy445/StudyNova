import sharp from "sharp";
import type { HighlightBox, HighlightColor } from "@/lib/novi-highlight";

/** 原圖疊螢光筆（純影像處理，不碰 AI/DB，可獨立測試）。 */
const COLOR_HEX: Record<HighlightColor, string> = {
  yellow: "#ffe14d", pink: "#ff9ecb", mint: "#7dffc4", blue: "#8fd0ff", orange: "#ffb35c",
};

/** 把螢光筆觸畫成 SVG 疊層：圓角、微傾、邊緣不完全筆直，像手畫的一筆。 */
export function highlightOverlaySvg(width: number, height: number, boxes: HighlightBox[]): string {
  const strokes = boxes.map((box, index) => {
    const x = (box.x / 1000) * width;
    const y = (box.y / 1000) * height;
    const w = Math.max(6, (box.w / 1000) * width);
    const h = Math.max(6, (box.h / 1000) * height);
    // 上下各多留一點，筆觸包住整行字而不是只壓字中間
    const padY = h * 0.14;
    const top = Math.max(0, y - padY);
    const strokeH = Math.min(height - top, h + padY * 2);
    const tilt = (index % 3 - 1) * 0.35; // 每筆微傾不同，避免整齊得像色塊
    const rx = Math.min(strokeH / 2, 14);
    return `<rect x="${x.toFixed(1)}" y="${top.toFixed(1)}" width="${w.toFixed(1)}" height="${strokeH.toFixed(1)}" rx="${rx.toFixed(1)}" fill="${COLOR_HEX[box.color]}" fill-opacity="0.88" transform="rotate(${tilt} ${(x + w / 2).toFixed(1)} ${(top + strokeH / 2).toFixed(1)})"/>`;
  }).join("");
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}">${strokes}</svg>`;
}

/** 手機直拍照片常帶 EXIF 方向：找座標與疊圖必須看同一張轉正的圖，
 * 否則視覺模型照未轉正的圖回座標、疊圖卻轉正，筆觸會整片偏掉。
 * 方向正常（1 或無）就原封不動，不重新編碼、不降畫質。 */
export async function orientImageForHighlight(data: Buffer): Promise<{ data: Buffer; mimeType: string | null }> {
  const meta = await sharp(data, { limitInputPixels: 50_000_000 }).metadata();
  if (!meta.orientation || meta.orientation === 1) return { data, mimeType: null };
  const oriented = await sharp(data, { limitInputPixels: 50_000_000 }).rotate().jpeg({ quality: 92 }).toBuffer();
  return { data: oriented, mimeType: "image/jpeg" };
}

/** 原圖 + 螢光筆 → PNG。EXIF 方向先轉正，尺寸與原圖一致（完整給出）。 */
export async function renderHighlightedImage(data: Buffer, boxes: HighlightBox[]): Promise<{ data: Buffer; width: number; height: number }> {
  const base = sharp(data, { limitInputPixels: 50_000_000 }).rotate();
  const meta = await base.metadata();
  // rotate 後寬高可能互換（EXIF 5–8）
  const swap = (meta.orientation ?? 1) >= 5;
  const width = (swap ? meta.height : meta.width) ?? 0;
  const height = (swap ? meta.width : meta.height) ?? 0;
  if (!width || !height) throw new Error("highlight: unreadable image size");
  const overlay = Buffer.from(highlightOverlaySvg(width, height, boxes));
  const out = await base
    .composite([{ input: overlay, blend: "multiply" }])
    .png()
    .toBuffer();
  return { data: out, width, height };
}

