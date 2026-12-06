import { describe, expect, it } from "vitest";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const screenSrc = readFileSync("src/components/MaintenanceScreen.tsx", "utf8");
const countdownSrc = readFileSync("src/components/MaintenanceCountdown.tsx", "utf8");
const noticeSrc = readFileSync("src/components/MaintenanceNotice.tsx", "utf8");
const css = readFileSync("src/app/globals.css", "utf8");

describe("maintenance screen improvements", () => {
  it("shows an honest 未設定 state instead of hiding the recovery info when no recovery time is set", () => {
    expect(screenSrc).toContain("尚未公告");
    // The recovery card must not be conditional on estimatedRecoveryAt any more.
    expect(screenSrc).not.toContain("{state.estimatedRecoveryAt &&");
    // The started-time card stays conditional (nothing invented when it is missing).
    expect(screenSrc).toContain("{state.startedAt &&");
    // A lone recovery card spans the full grid width instead of half a row.
    expect(screenSrc).toContain("sm:col-span-2");
  });

  it("keeps the category visible as a tinted pill, one tint per category", () => {
    expect(screenSrc).toContain("CATEGORY_TONE");
    for (const key of ["maintenance", "repair", "major_release"]) {
      expect(screenSrc).toContain(key);
    }
    expect(screenSrc).toContain("border-amber-200/30");
    expect(screenSrc).toContain("border-cyan-200/30");
    expect(screenSrc).toContain("border-violet-300/30");
    expect(screenSrc).toContain("maintenanceCategoryLabel(state.category)");
  });

  it("keeps all real data and the account reassurance", () => {
    for (const piece of ["state.title", "state.reason", "state.description", "state.notice", "state.startedAt", "state.estimatedRecoveryAt", "MaintenanceCountdown", "你的帳號沒有被登出"]) {
      expect(screenSrc).toContain(piece);
    }
    // No invented progress, percentage, or status line.
    expect(screenSrc).not.toMatch(/修復進度|完成度|百分比|progress/i);
  });

  it("tape text repeats so it fills the tape at desktop widths", () => {
    expect(screenSrc).toContain("TAPE_TOP.repeat(6)");
    expect(screenSrc).toContain("TAPE_BOTTOM.repeat(8)");
  });

  it("lets tall content scroll vertically instead of clipping it", () => {
    expect(screenSrc).toContain("overflow-x-hidden");
    expect(screenSrc).not.toContain("overflow-hidden");
  });

  it("countdown renders an honest panel instead of disappearing when no recovery time is set", () => {
    expect(countdownSrc).not.toContain("if (!targetAt) return null");
    expect(countdownSrc).toContain("預計恢復時間尚未公告");
    expect(countdownSrc).toContain('role="status"');
    // The ticking clock only mounts when there is a target, so no 1s interval runs for the static panel.
    expect(countdownSrc).toContain("TickingCountdown");
    // Countdown is more prominent: larger digits and a stronger label.
    expect(countdownSrc).toContain("text-2xl");
    expect(countdownSrc).toContain("sm:text-3xl");
    expect(countdownSrc).toContain("text-sm font-black tracking-wide");
  });

  it("countdown does not spam screen readers", () => {
    expect(countdownSrc).toContain('role="timer"');
    expect(countdownSrc).toContain('aria-live="off"');
    expect(countdownSrc).toContain('aria-label="距離預計恢復時間倒數"');
  });

  it("maintenance notice modal scrolls when its content is taller than the viewport", () => {
    expect(noticeSrc).toContain("overflow-y-auto");
    expect(noticeSrc).toContain("m-auto w-full max-w-lg");
    // The overlay must not center with place-items-center: when the dialog is
    // taller than the viewport that clips its top with no way to scroll to it.
    // (The ⚠ circle inside the dialog still uses place-items-center legitimately.)
    expect(noticeSrc).not.toContain("grid place-items-center bg-black/45");
  });

  it("reduced-motion still calms every maintenance animation", () => {
    expect(css).toMatch(/prefers-reduced-motion: reduce\) \{[^}]*\.maintenance-warning[^}]*animation: none;/);
    expect(css).toContain(".maintenance-tape span { animation: none; }");
  });
});

/**
 * Visual harness: builds standalone HTML pages from the REAL maintenance CSS
 * (extracted verbatim from src/app/globals.css) and markup mirroring the new
 * MaintenanceScreen (same classes/structure, realistic sample data), so a real
 * browser screenshot proves the hierarchy, countdown prominence, and mobile
 * layout at 390px and 1280px with no overflow — once with a recovery time
 * set, once with it unset (the honest 尚未公告 state). Tailwind utilities
 * are approximated with plain CSS in the harness (no Tailwind build here);
 * the maintenance CSS itself is the real one.
 */
describe("maintenance screen visual harness", () => {
  it("generates harness pages from the real maintenance CSS and markup", () => {
    const start = css.indexOf(".maintenance-screen {");
    expect(start).toBeGreaterThan(-1);
    const reducedMotion = "@media (prefers-reduced-motion: reduce) { .maintenance-warning, .maintenance-fade-in, .maintenance-tape span { animation: none; } }";
    const reducedAt = css.indexOf(reducedMotion);
    expect(reducedAt).toBeGreaterThan(start);
    const maintenanceCss = css.slice(start, reducedAt + reducedMotion.length);
    expect(maintenanceCss).toContain(".maintenance-tape");
    expect(maintenanceCss).toContain("@keyframes maintenance-tape-slide");

    const warningSvg = `<svg viewBox="0 0 240 210" class="m-svg" aria-hidden="true"><defs><linearGradient id="maintenanceTriangle" x1="0" x2="1" y1="0" y2="1"><stop offset="0" stop-color="#ffe59a" /><stop offset="0.45" stop-color="#ffc857" /><stop offset="1" stop-color="#e87522" /></linearGradient><filter id="maintenanceGlow" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="6" result="blur" /><feMerge><feMergeNode in="blur" /><feMergeNode in="SourceGraphic" /></feMerge></filter></defs><path d="M120 12 226 196H14Z" fill="rgba(255,200,87,.08)" stroke="rgba(255,200,87,.28)" stroke-width="14" stroke-linejoin="round" filter="url(#maintenanceGlow)" /><path d="M120 12 226 196H14Z" fill="url(#maintenanceTriangle)" stroke="#ffe7a3" stroke-width="5" stroke-linejoin="round" /><path d="m73 157 94-76M103 178l94-76" stroke="#51351d" stroke-width="11" stroke-linecap="round" opacity=".84" /><circle cx="120" cy="93" r="18" fill="#261b15" /><path d="m120 81 5 9 10 1-7 7 2 10-10-5-10 5 2-10-7-7 10-1Z" fill="#ffc857" /><path d="M84 131h72" stroke="#261b15" stroke-width="8" stroke-linecap="round" /></svg>`;

    const countdown = (days: string, hours: string, minutes: string, seconds: string) => `
      <div class="m-countdown" role="timer" aria-live="off" aria-label="距離預計恢復時間倒數">
        <p class="m-countdown-label">距離預計恢復</p>
        <div class="m-units">
          <div class="m-unit"><span class="m-value">${days}</span><span class="m-unit-label">日</span></div>
          <div class="m-unit"><span class="m-value">${hours}</span><span class="m-unit-label">時</span></div>
          <div class="m-unit"><span class="m-value">${minutes}</span><span class="m-unit-label">分</span></div>
          <div class="m-unit"><span class="m-value">${seconds}</span><span class="m-unit-label">秒</span></div>
        </div>
      </div>`;

    const unsetPanel = `
      <div class="m-unset" role="status">
        <p class="m-unset-title">預計恢復時間尚未公告</p>
        <p class="m-unset-sub">目前尚未公告恢復時間，維護完成後請重新整理查看。</p>
      </div>`;

    const build = (opts: {
      pillClass: string;
      pillLabel: string;
      title: string;
      reason: string | null;
      description: string;
      notice: string | null;
      middle: string;
      startedAt: string | null;
      recoveryValue: string;
      recoveryHint: string | null;
      recoveryWide: boolean;
    }) => `<!DOCTYPE html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>
html{background:#060915} body{margin:0;background:#060915;color:#fff;font-family:sans-serif}
${maintenanceCss}
/* Tailwind utilities used by the screen, approximated for the harness */
.m-main{position:relative;display:grid;place-items:center;min-height:100dvh;width:100%;overflow-x:hidden;background:#060915;padding:40px 16px;color:#fff;box-sizing:border-box}
.m-card{position:relative;z-index:10;width:100%;max-width:672px;border-radius:32px;border:1px solid rgba(254,243,199,.2);background:rgba(12,20,42,.95);padding:32px 20px;text-align:center;box-shadow:0 28px 120px rgba(0,0,0,.58);box-sizing:border-box}
@media(min-width:640px){.m-card{padding:44px 40px}}
.m-graphic{margin:0 auto;width:min(38vw,10rem)}
@media(min-width:640px){.m-graphic{width:11rem}}
.m-svg{height:auto;width:100%}
.m-pillrow{margin-top:24px;display:flex;flex-wrap:wrap;align-items:center;justify-content:center;gap:8px}
.m-pill{border-radius:999px;border:1px solid;padding:4px 12px;font-size:12px;font-weight:900}
.m-pill-amber{border-color:rgba(253,230,138,.3);background:rgba(252,211,77,.1);color:#fef3c7}
.m-pill-cyan{border-color:rgba(165,243,252,.3);background:rgba(103,232,249,.1);color:#cffafe}
.m-pill-violet{border-color:rgba(196,181,253,.3);background:rgba(167,139,250,.1);color:#ede9fe}
.m-badge{font-size:12px;font-weight:700;color:#94a3b8}
.m-title{margin:12px 0 0;font-size:24px;font-weight:900;letter-spacing:-.02em;color:#fff}
@media(min-width:640px){.m-title{font-size:36px}}
.m-reason{margin:12px 0 0;font-size:14px;font-weight:600;color:#fef3c7}
.m-desc{margin:16px auto 0;max-width:576px;font-size:14px;line-height:28px;color:#cbd5e1;white-space:pre-line}
@media(min-width:640px){.m-desc{font-size:16px}}
.m-notice{margin:20px auto 0;max-width:576px;border-radius:16px;border:1px solid rgba(253,230,138,.15);background:rgba(252,211,77,.07);padding:12px 16px;font-size:14px;line-height:24px;color:#fffbeb}
.m-countdown{margin:20px auto 0;max-width:576px;border-radius:16px;border:1px solid rgba(253,230,138,.25);background:rgba(252,211,77,.06);padding:16px;text-align:center;box-sizing:border-box}
@media(min-width:640px){.m-countdown{padding:20px}}
.m-countdown-label{margin:0 0 12px;font-size:14px;font-weight:900;letter-spacing:.05em;color:#fef3c7}
.m-units{display:grid;grid-template-columns:repeat(4,1fr);gap:8px}
.m-unit{min-width:0;border-radius:12px;border:1px solid rgba(253,230,138,.15);background:rgba(8,13,28,.8);padding:8px}
.m-value{display:block;font-family:monospace;font-size:24px;font-weight:900;color:#fef3c7}
@media(min-width:640px){.m-value{font-size:30px}}
.m-unit-label{display:block;margin-top:2px;font-size:10px;font-weight:600;color:#94a3b8}
.m-unset{margin:20px auto 0;max-width:576px;border-radius:16px;border:1px solid rgba(255,255,255,.1);background:rgba(255,255,255,.03);padding:16px;text-align:center;box-sizing:border-box}
.m-unset-title{margin:0;font-size:14px;font-weight:700;color:#e2e8f0}
.m-unset-sub{margin:4px 0 0;font-size:12px;line-height:20px;color:#94a3b8}
.m-info{margin:24px auto 0;max-width:576px;display:grid;gap:12px;text-align:left}
@media(min-width:640px){.m-info{grid-template-columns:1fr 1fr}}
.m-info-wide{grid-column:1 / -1}
.m-infocard{border-radius:16px;border:1px solid rgba(255,255,255,.1);background:rgba(255,255,255,.035);padding:16px;box-sizing:border-box}
.m-infocard-amber{border-color:rgba(253,230,138,.2);background:rgba(252,211,77,.06)}
.m-infolabel{margin:0;font-size:11px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;color:#94a3b8}
.m-infolabel-amber{color:rgba(253,230,138,.75)}
.m-infovalue{margin:4px 0 0;font-size:14px;font-weight:600;color:#e2e8f0}
.m-infovalue-amber{color:#fffbeb}
.m-infohint{margin:4px 0 0;font-size:12px;line-height:20px;color:rgba(254,243,199,.7)}
.m-safe{margin:24px auto 0;max-width:576px;border-radius:16px;border:1px solid rgba(165,243,252,.15);background:rgba(103,232,249,.045);padding:12px 16px;font-size:14px;line-height:24px;color:#ecfeff}
.m-safe-sub{margin:4px 0 0;font-size:12px;color:rgba(207,250,254,.7)}
#overflow-check{position:fixed;left:8px;bottom:8px;background:#000;color:#fff;font:12px monospace;padding:4px 8px;z-index:99}
</style></head><body>
<main class="maintenance-screen m-main">
  <div class="maintenance-grid" aria-hidden="true" style="position:absolute;inset:0;pointer-events:none;opacity:.6"></div>
  <div class="maintenance-tape maintenance-tape-top" aria-hidden="true"><span>🚧 SYSTEM MAINTENANCE · STUDYNOVA · 🚧 SYSTEM MAINTENANCE · STUDYNOVA · 🚧 SYSTEM MAINTENANCE · STUDYNOVA · 🚧 SYSTEM MAINTENANCE · STUDYNOVA · 🚧 SYSTEM MAINTENANCE · STUDYNOVA · 🚧 SYSTEM MAINTENANCE · STUDYNOVA · </span></div>
  <div class="maintenance-tape maintenance-tape-bottom" aria-hidden="true"><span>MAINTENANCE MODE · 暫時維護 · MAINTENANCE MODE · 暫時維護 · MAINTENANCE MODE · 暫時維護 · MAINTENANCE MODE · 暫時維護 · MAINTENANCE MODE · 暫時維護 · MAINTENANCE MODE · 暫時維護 · MAINTENANCE MODE · 暫時維護 · MAINTENANCE MODE · 暫時維護 · </span></div>
  <section class="m-card">
    <div class="maintenance-fade-in">
      <div class="maintenance-warning m-graphic" role="img" aria-label="系統維護施工警示">${warningSvg}</div>
      <p class="m-pillrow"><span class="m-pill ${opts.pillClass}">${opts.pillLabel}</span><span class="m-badge">系統維護中，請稍候</span></p>
      <h1 class="m-title">${opts.title}</h1>
      ${opts.reason ? `<p class="m-reason">維護原因：${opts.reason}</p>` : ""}
      <p class="m-desc">${opts.description}</p>
      ${opts.notice ? `<p class="m-notice">${opts.notice}</p>` : ""}
      ${opts.middle}
      <div class="m-info">
        ${opts.startedAt ? `<div class="m-infocard"><p class="m-infolabel">開始時間</p><p class="m-infovalue">${opts.startedAt}</p></div>` : ""}
        <div class="m-infocard m-infocard-amber${opts.recoveryWide ? " m-info-wide" : ""}"><p class="m-infolabel m-infolabel-amber">預計恢復時間（台灣時間）</p><p class="m-infovalue m-infovalue-amber">${opts.recoveryValue}</p>${opts.recoveryHint ? `<p class="m-infohint">${opts.recoveryHint}</p>` : ""}</div>
      </div>
      <div class="m-safe"><p style="margin:0;font-weight:700">你的帳號沒有被登出</p><p class="m-safe-sub">帳號與學習資料都會保留，維護完成後重新整理即可繼續使用。</p></div>
    </div>
  </section>
</main>
<div id="overflow-check">measuring…</div>
<script>
var el = document.getElementById("overflow-check");
el.textContent = "innerWidth=" + window.innerWidth + " scrollWidth=" + document.documentElement.scrollWidth + " overflow=" + (document.documentElement.scrollWidth > window.innerWidth) + " scrollHeight=" + document.documentElement.scrollHeight + " innerHeight=" + window.innerHeight;
</script>
</body></html>`;

    const outDir = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "proactivity", "maintenance-check");
    mkdirSync(outDir, { recursive: true });

    const withRecovery = build({
      pillClass: "m-pill-amber",
      pillLabel: "系統維護",
      title: "StudyNova 正在進行系統維護",
      reason: "資料庫升級",
      description: "我們正在升級資料庫與修復已知問題，期間暫時無法使用。",
      notice: "維護期間請勿重複重新整理，恢復後會第一時間公告。",
      middle: countdown("01", "05", "32", "18"),
      startedAt: "2026/12/6 21:00",
      recoveryValue: "2026/12/6 23:00",
      recoveryHint: null,
      recoveryWide: false,
    });
    writeFileSync(join(outDir, "maintenance-harness.html"), withRecovery);

    const noRecovery = build({
      pillClass: "m-pill-cyan",
      pillLabel: "系統修復",
      title: "StudyNova 正在進行系統修復",
      reason: "緊急修復登入問題",
      description: "我們正在修復登入異常，期間暫時無法使用。",
      notice: null,
      middle: unsetPanel,
      startedAt: "2026/12/6 21:00",
      recoveryValue: "尚未公告",
      recoveryHint: "恢復時間尚未公告，請稍候再回來查看。",
      recoveryWide: false,
    });
    writeFileSync(join(outDir, "maintenance-harness-no-recovery.html"), noRecovery);

    expect(withRecovery).toContain("距離預計恢復");
    expect(withRecovery).toContain("2026/12/6 23:00");
    expect(noRecovery).toContain("預計恢復時間尚未公告");
    expect(noRecovery).toContain("尚未公告");
  });
});
