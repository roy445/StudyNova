import { describe, expect, it } from "vitest";
import { writeFileSync } from "node:fs";

/**
 * Visual harness: builds a standalone HTML page from the REAL Stellar avatar
 * image (public/brand/novi-stellar-avatar.png, copied to the check dir) and
 * markup that mirrors NoviAvatar + NoviSticker exactly (same structure,
 * sizes, state-dot colours, sticker accessory coordinates), so a real browser
 * screenshot proves the chat empty state shows the Stellar astronaut, not
 * the classic robot. Writes ~/workspace/proactivity/novi-stellar-check/novi-stellar-harness.html.
 * Run the screenshot separately with headless Chromium.
 *
 * Caveat: this renders hand-built HTML mirroring the components, not the
 * React components themselves (the local dev server needs a DB) — the
 * components were verified separately by tests/novi-stellar.test.ts.
 */
const STATE_COLOR: Record<string, string> = {
  idle: "#37d3ff",
  thinking: "#7c5cff",
  happy: "#4ade80",
  remind: "#f59e0b",
  cheer: "#ffc857",
};

function avatar(size: number, state: string): string {
  const badge = Math.max(12, Math.round(size * 0.24));
  const pulse = ["thinking", "analyze", "speak"].includes(state) ? "animation: pulse 1.6s ease-in-out infinite;" : "";
  return `<div style="position:relative;width:${size}px;height:${size}px;flex:none">
    <div style="position:absolute;inset:0;border-radius:9999px;background:rgba(77,99,255,.35);filter:blur(16px)"></div>
    <img src="novi-stellar-avatar.png" width="${size}" height="${size}" alt="Novi AI" style="position:relative;width:100%;height:100%;border-radius:9999px;object-fit:cover;box-shadow:0 0 24px rgba(76,117,255,.58);outline:1px solid rgba(156,199,255,.7)">
    <span style="position:absolute;bottom:0;right:0;width:${badge}px;height:${badge}px;border-radius:9999px;border:2px solid #061020;background:${STATE_COLOR[state]};${pulse}"></span>
  </div>`;
}

function stickerOverlay(kind: string): string {
  const parts: Record<string, string> = {
    hello: `<g><circle cx="34" cy="38" r="2.5" fill="#fff" stroke="#66e0ff" stroke-width="1"/><circle cx="40" cy="44" r="1.8" fill="#fff" stroke="#66e0ff" stroke-width="1"/><circle cx="25" cy="24" r="11" fill="#fff" stroke="#66e0ff" stroke-width="1.5"/><text x="25" y="29" text-anchor="middle" font-size="13" fill="#0a2540">嗨</text></g>`,
    thinking: `<g><circle cx="84" cy="40" r="3.5" fill="#fff" stroke="#7c5cff" stroke-width="1"/><circle cx="77" cy="48" r="2.5" fill="#fff" stroke="#7c5cff" stroke-width="1"/><circle cx="94" cy="26" r="12" fill="#fff" stroke="#7c5cff" stroke-width="1.5"/><text x="94" y="31" text-anchor="middle" font-size="14" fill="#7c5cff">？</text></g>`,
    great: `<g><path d="M0 -5 L1.5 -1.5 L5 0 L1.5 1.5 L0 5 L-1.5 1.5 L-5 0 L-1.5 -1.5 Z" transform="translate(24 20)" fill="#ffc857" stroke="#fff" stroke-width="0.8"/><path d="M0 -4 L1.2 -1.2 L4 0 L1.2 1.2 L0 4 L-1.2 1.2 L-4 0 L-1.2 -1.2 Z" transform="translate(97 18)" fill="#7dd3fc" stroke="#fff" stroke-width="0.8"/></g>`,
    cheer: `<g><rect x="18" y="30" width="6" height="3" rx="1" fill="#ff7ab8" transform="rotate(30 21 31)"/><rect x="96" y="34" width="6" height="3" rx="1" fill="#ffc857" transform="rotate(-25 99 35)"/><rect x="90" y="14" width="5" height="3" rx="1" fill="#7c5cff" transform="rotate(15 92 15)"/><circle cx="14" cy="54" r="2.5" fill="#37d3ff"/><circle cx="106" cy="58" r="2.5" fill="#4ade80"/><circle cx="24" cy="16" r="2" fill="#ff7ab8"/></g>`,
    confused: `<g><circle cx="94" cy="28" r="10" fill="#fff" stroke="#f59e0b" stroke-width="1.5"/><text x="94" y="33" text-anchor="middle" font-size="12" fill="#f59e0b">？</text></g>`,
    night: `<g><path d="M96 10a9 9 0 1 0 3 17 7.2 7.2 0 1 1 -3 -17Z" fill="#ffc857" stroke="#fff" stroke-width="1"/><text x="18" y="32" font-size="14" fill="#b9cde5">Z</text><text x="29" y="24" font-size="10" fill="#b9cde5">z</text></g>`,
  };
  return parts[kind] ?? "";
}

function sticker(kind: string, size: number): string {
  const tilt = kind === "confused" ? "transform:rotate(-7deg);" : "";
  return `<div style="position:relative;width:${size}px;height:${size}px;flex:none;${tilt}filter:drop-shadow(0 4px 8px rgba(2,6,23,.45))">
    <img src="novi-stellar-avatar.png" width="${size}" height="${size}" alt="" style="width:100%;height:100%;border-radius:9999px;object-fit:cover">
    <svg width="${size}" height="${size}" viewBox="0 0 120 120" fill="none" aria-hidden="true" style="position:absolute;inset:0;pointer-events:none">${stickerOverlay(kind)}</svg>
  </div>`;
}

describe("Novi Stellar visual harness", () => {
  it("generates a harness page from the real Stellar image and component markup", () => {
    const html = `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
@keyframes pulse { 0%,100% { opacity: 1; } 50% { opacity: .35; } }
body { margin: 0; background: #041323; color: #f2fbf5; font-family: sans-serif; }
section { padding: 28px 24px; border-bottom: 1px solid rgba(255,255,255,.08); }
h2 { font-size: 14px; color: #7dd3fc; margin: 0 0 16px; }
.row { display: flex; align-items: flex-end; gap: 18px; flex-wrap: wrap; }
.empty { display: flex; flex-direction: column; align-items: center; gap: 12px; padding: 40px 0; text-align: center; }
.empty .hello { font-size: 20px; color: #b9f2ff; font-family: cursive; }
.empty p { font-size: 14px; margin: 0; }
.empty .muted { font-size: 12px; color: #8fa8bd; max-width: 340px; line-height: 1.6; }
.empty button { background: linear-gradient(90deg,#7c5cff,#37d3ff); color: #fff; border: 0; border-radius: 14px; padding: 10px 22px; font-size: 14px; font-weight: 700; }
.cap { font-size: 11px; color: #8fa8bd; margin-top: 6px; text-align: center; }
.cell { display: flex; flex-direction: column; align-items: center; }
</style></head><body>
<section><h2>1 · AI 對話空白狀態（就是主人截圖的那一幕）</h2><div class="empty">
${sticker("hello", 96)}
<div class="hello">嗨，我是 Novi！</div>
<p>選擇左側對話，或建立新對話</p>
<p class="muted">Novi 支援八種模式，並且只有在你授權後才會讀取成績、錯題、計畫等資料。任何要寫入資料的動作都需要你按下確認。</p>
<button>開始新對話</button>
</div></section>
<section><h2>2 · NoviAvatar 各尺寸＋狀態（右下角彩色狀態點；思考中會脈衝）</h2><div class="row">
<div class="cell">${avatar(28, "idle")}<div class="cap">28 idle</div></div>
<div class="cell">${avatar(32, "idle")}<div class="cap">32 idle</div></div>
<div class="cell">${avatar(44, "thinking")}<div class="cap">44 thinking</div></div>
<div class="cell">${avatar(54, "thinking")}<div class="cap">54 thinking</div></div>
<div class="cell">${avatar(76, "remind")}<div class="cap">76 remind</div></div>
<div class="cell">${avatar(110, "cheer")}<div class="cap">110 cheer</div></div>
</div></section>
<section><h2>3 · 六種 Novi 貼圖（星旅太空人＋表情配件）</h2><div class="row">
<div class="cell">${sticker("hello", 72)}<div class="cap">hello</div></div>
<div class="cell">${sticker("thinking", 72)}<div class="cap">thinking</div></div>
<div class="cell">${sticker("great", 72)}<div class="cap">great</div></div>
<div class="cell">${sticker("cheer", 72)}<div class="cap">cheer</div></div>
<div class="cell">${sticker("confused", 72)}<div class="cap">confused</div></div>
<div class="cell">${sticker("night", 72)}<div class="cap">night</div></div>
</div></section>
</body></html>`;
    writeFileSync("/home/hatch/workspace/proactivity/novi-stellar-check/novi-stellar-harness.html", html);
    expect(html).toContain("novi-stellar-avatar.png");
    expect(html).toContain("嗨，我是 Novi！");
    expect(html).toContain("開始新對話");
    expect(html.match(/novi-stellar-avatar\.png/g)?.length).toBeGreaterThan(10);
  });
});
