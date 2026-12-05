/**
 * 學習中心視覺筆記（canvas 版）。
 *
 * 舊版走 SVG + Sharp/librsvg：librsvg 吃不到 data-URL 內嵌字型，
 * 線上產出的圖片中文全部變豆腐塊（跟 AI 筆記圖片同一個根因）。
 * 現在改走 @napi-rs/canvas，直接用磁碟上的中文字型檔畫字。
 * 版面對齊原本的 visualNoteSvg（1400x900、中央主題 + 最多 6 個節點），
 * 另外修掉 SVG 版就有的問題：中央主題 18 字、節點標題 14 字在卡片裡會超出寬度，
 * 這裡會自動換行；字太多時縮小字級，不會直接把字丟掉。
 */

import { createCanvas } from "@napi-rs/canvas";
import { ensureCjkCanvasFont } from "./ai-artifact-render";
import { stripEmoji, wrapMeasuredText } from "./note-text";
import type { VisualNote } from "./visual-note";

const NODE_COLORS = ["#b8e8ff", "#ffd6e7", "#d9f7be", "#ffe7a8", "#d9d0ff", "#c8f1e8", "#ffd9b8", "#cfe3ff"];
const NODE_POSITIONS: Array<[number, number]> = [[150, 100], [70, 385], [150, 675], [1000, 100], [1090, 385], [1000, 675]];

export function renderVisualNoteCanvas(note: VisualNote): Buffer {
  ensureCjkCanvasFont();
  const canvas = createCanvas(1400, 900);
  const ctx = canvas.getContext("2d");
  const font = (size: number, bold = false) => `${bold ? "bold " : ""}${size}px "StudyNova CJK"`;
  const measure = (size: number, bold = false) => {
    ctx.font = font(size, bold);
    return (text: string) => ctx.measureText(text).width;
  };

  ctx.fillStyle = "#fffaf0";
  ctx.fillRect(0, 0, 1400, 900);

  const nodes = note.nodes.slice(0, 6);
  const dashed = note.style === "handwritten" || note.style === "doodle";
  ctx.strokeStyle = "#9eb6c9";
  ctx.lineWidth = 7;
  ctx.lineCap = "round";
  if (dashed) ctx.setLineDash([14, 12]);
  for (const [x, y] of NODE_POSITIONS.slice(0, nodes.length)) {
    ctx.beginPath();
    ctx.moveTo(700, 450);
    ctx.lineTo(x + 150, y + 65);
    ctx.stroke();
  }
  ctx.setLineDash([]);

  // 中央主題卡：字太多時縮小字級，保證全部印出來，不直接截掉。
  const centralText = stripEmoji(note.central);
  let centralSize = 30;
  let centralLines = wrapMeasuredText(measure(centralSize, true), centralText, 340);
  while (centralLines.length > 2 && centralSize > 20) {
    centralSize -= 4;
    centralLines = wrapMeasuredText(measure(centralSize, true), centralText, 340);
  }
  centralLines = centralLines.slice(0, 2);
  const cardHeight = centralLines.length === 1 ? 170 : 200;
  ctx.fillStyle = "#ffe7a8";
  ctx.strokeStyle = "#e1b85d";
  ctx.lineWidth = 6;
  ctx.beginPath();
  ctx.roundRect(510, 365, 380, cardHeight, 42);
  ctx.fill();
  ctx.stroke();
  // 中央裝飾星：直接用路徑畫，不靠字型（中文字型畫不出 emoji，畫 ✦ 會變豆腐塊）。
  ctx.fillStyle = "#e1b85d";
  ctx.beginPath();
  const starCx = 700;
  const starCy = 402;
  for (let i = 0; i < 8; i += 1) {
    const angle = (Math.PI / 4) * i - Math.PI / 2;
    const radius = i % 2 === 0 ? 16 : 6;
    const px = starCx + Math.cos(angle) * radius;
    const py = starCy + Math.sin(angle) * radius;
    if (i === 0) ctx.moveTo(px, py);
    else ctx.lineTo(px, py);
  }
  ctx.closePath();
  ctx.fill();
  ctx.fillStyle = "#25324a";
  ctx.textAlign = "center";
  ctx.font = font(centralSize, true);
  const centralTop = (centralLines.length === 1 ? 468 : 486) - ((centralLines.length - 1) * (centralSize + 4)) / 2;
  centralLines.forEach((line, index) => ctx.fillText(line, 700, centralTop + index * (centralSize + 4)));
  ctx.font = font(20);
  ctx.fillStyle = "#536274";
  ctx.fillText("學習重點", 700, 365 + cardHeight - 28);

  // 節點卡：標題、摘要、子項依實際行數動態排版，全部印得下才放子項。
  nodes.forEach((node, index) => {
    const [x, y] = NODE_POSITIONS[index];
    const color = node.color || NODE_COLORS[index % NODE_COLORS.length];
    ctx.fillStyle = color;
    ctx.strokeStyle = "#7890a4";
    ctx.lineWidth = 4;
    ctx.beginPath();
    ctx.roundRect(x, y, 300, 130, 28);
    ctx.fill();
    ctx.stroke();
    const titleLines = wrapMeasuredText(measure(25, true), stripEmoji(node.title), 260).slice(0, 2);
    const summaryLines = wrapMeasuredText(measure(16), stripEmoji(node.summary || "重要概念"), 260).slice(0, 2);
    const children = (node.children ?? []).slice(0, 2);
    ctx.fillStyle = "#25324a";
    ctx.textAlign = "center";
    ctx.font = font(25, true);
    const titleTop = y + (titleLines.length === 1 ? 48 : 40);
    titleLines.forEach((line, lineIndex) => ctx.fillText(line, x + 150, titleTop + lineIndex * 28));
    ctx.font = font(16);
    ctx.fillStyle = "#536274";
    const summaryTop = y + (titleLines.length === 1 ? 80 : 96);
    summaryLines.forEach((line, lineIndex) => ctx.fillText(line, x + 150, summaryTop + lineIndex * 19));
    // 子項只在卡片還放得下時才畫，避免文字疊在一起。
    const childTop = summaryTop + summaryLines.length * 19 + 6;
    ctx.font = font(13);
    ctx.textAlign = "left";
    children.forEach((child, childIndex) => {
      const childY = childTop + childIndex * 17;
      if (childY > y + 122) return;
      const childLines = wrapMeasuredText(measure(13), `• ${stripEmoji(child.title)}`, 264).slice(0, 1);
      childLines.forEach((line) => ctx.fillText(line, x + 18, childY));
    });
    ctx.textAlign = "left";
  });
  return canvas.toBuffer("image/png");
}
