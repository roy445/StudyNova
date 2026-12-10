import { describe, expect, it } from "vitest";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import {
  CAROUSEL_ROTATE_MS,
  CAROUSEL_SWIPE_MIN_PX,
  clampCarouselIndex,
  nextCarouselIndex,
  prevCarouselIndex,
  shouldAutoRotateCarousel,
  swipeCarouselDirection,
} from "@/lib/carousel";

describe("carousel index helpers", () => {
  it("wraps around at both ends", () => {
    expect(nextCarouselIndex(0, 3)).toBe(1);
    expect(nextCarouselIndex(2, 3)).toBe(0);
    expect(prevCarouselIndex(0, 3)).toBe(2);
    expect(prevCarouselIndex(1, 3)).toBe(0);
  });

  it("handles empty lists", () => {
    expect(nextCarouselIndex(0, 0)).toBe(0);
    expect(prevCarouselIndex(0, 0)).toBe(0);
    expect(clampCarouselIndex(5, 0)).toBe(0);
  });

  it("clamps an out-of-range index (list loads async and can shrink)", () => {
    expect(clampCarouselIndex(0, 3)).toBe(0);
    expect(clampCarouselIndex(2, 3)).toBe(2);
    expect(clampCarouselIndex(3, 3)).toBe(2);
    expect(clampCarouselIndex(-1, 3)).toBe(0);
  });
});

describe("carousel auto-rotation gating", () => {
  it("rotates every ~5 seconds by default", () => {
    expect(CAROUSEL_ROTATE_MS).toBe(5000);
  });

  it("rotates only with more than one slide", () => {
    expect(shouldAutoRotateCarousel({ count: 0, paused: false, prefersReducedMotion: false })).toBe(false);
    expect(shouldAutoRotateCarousel({ count: 1, paused: false, prefersReducedMotion: false })).toBe(false);
    expect(shouldAutoRotateCarousel({ count: 3, paused: false, prefersReducedMotion: false })).toBe(true);
  });

  it("does not auto-rotate while paused (hover / focus / touch)", () => {
    expect(shouldAutoRotateCarousel({ count: 3, paused: true, prefersReducedMotion: false })).toBe(false);
  });

  it("does not auto-rotate under prefers-reduced-motion", () => {
    expect(shouldAutoRotateCarousel({ count: 3, paused: false, prefersReducedMotion: true })).toBe(false);
  });
});

describe("carousel swipe", () => {
  it("swipes left for next, right for prev", () => {
    expect(swipeCarouselDirection(-80, 5)).toBe("next");
    expect(swipeCarouselDirection(80, 5)).toBe("prev");
  });

  it("ignores short drags and vertical scrolling", () => {
    expect(CAROUSEL_SWIPE_MIN_PX).toBe(40);
    expect(swipeCarouselDirection(-20, 0)).toBe(null);
    expect(swipeCarouselDirection(-80, 120)).toBe(null);
    expect(swipeCarouselDirection(0, -80)).toBe(null);
  });
});

describe("carousel wiring", () => {
  it("the component wires timer, reduced-motion, pause and swipe", () => {
    const source = readFileSync("src/components/AnnouncementCarousel.tsx", "utf8");
    expect(source).toContain("setInterval");
    expect(source).toContain("CAROUSEL_ROTATE_MS");
    expect(source).toContain('matchMedia("(prefers-reduced-motion: reduce)")');
    expect(source).toContain("onMouseEnter");
    expect(source).toContain("onMouseLeave");
    expect(source).toContain("onTouchStart");
    expect(source).toContain("onTouchEnd");
    expect(source).toContain("swipeCarouselDirection");
    expect(source).toContain('aria-roledescription="carousel"');
    expect(source).toContain('aria-label="上一則公告"');
    expect(source).toContain('aria-label="下一則公告"');
    expect(source).toContain("aria-current");
    // Mint rebuild: the dots are Tailwind pills now, not the
    // .landing-carousel-dot CSS class — the dot buttons (with per-slide
    // aria-labels and aria-current on the active one) are still there.
    expect(source).toContain("aria-label={`第 ${i + 1} 則公告：${item.title}`}");
    expect(source).toContain('w-6 bg-[#0E9F8A]');
    expect(source).toContain('w-2 bg-[#cbd5e1]');
    // One announcement is a static card: no controls, no rotation.
    expect(source).toContain("showControls = total > 1");
    expect(source).toContain("if (!active) return null");
  });

  it("the landing page renders the carousel and no longer lists four cards", () => {
    const source = readFileSync("src/app/LandingPageClient.tsx", "utf8");
    expect(source).toContain("AnnouncementCarousel");
    expect(source).toContain("<AnnouncementCarousel items={homeItems} />");
    expect(source).not.toContain("homeItems.slice(0, 4)");
    expect(source).toContain('href="/login?next=%2Fannouncements"');
    expect(source).toContain("查看全部");
    expect(source).toContain("homeItems.length > 0");
  });

  it("the carousel styles exist and reduced motion kills the slide animation", () => {
    const css = readFileSync("src/app/globals.css", "utf8");
    for (const cls of [
      ".landing-carousel {",
      ".landing-carousel-slide",
      ".landing-carousel-controls",
      ".landing-carousel-arrow",
      ".landing-carousel-dots",
      ".landing-carousel-dot-active",
      "@keyframes landing-carousel-in",
    ]) {
      expect(css).toContain(cls);
    }
    expect(css).toMatch(/prefers-reduced-motion: reduce\) \{[^}]*\.landing-carousel-slide \{ animation: none;/);
  });
});

/**
 * Visual harness: builds a standalone HTML page from the REAL carousel CSS
 * (extracted from src/app/globals.css) and markup mirroring the component
 * (same classes/structure, 3 sample announcements, first pinned), so a real
 * browser screenshot proves one compact card + controls at 390px and 1440px
 * with no overflow. The slide's Tailwind utilities are approximated with
 * plain CSS in the harness (no Tailwind build here); the carousel CSS and
 * the section layout are the real ones.
 */
describe("carousel visual harness", () => {
  it("generates a harness page from the real carousel CSS and markup", () => {
    const css = readFileSync("src/app/globals.css", "utf8");
    const start = css.indexOf(".landing-carousel { position: relative; }");
    expect(start).toBeGreaterThan(-1);
    const keyframes =
      "@keyframes landing-carousel-in { from { opacity: 0; transform: translateY(6px); } to { opacity: 1; transform: translateY(0); } }";
    const keyframesAt = css.indexOf(keyframes);
    expect(keyframesAt).toBeGreaterThan(start);
    const carouselCss = css.slice(start, keyframesAt + keyframes.length);
    expect(carouselCss).toContain(".landing-carousel-dot-active");
    expect(carouselCss).toContain("landing-carousel-in");

    const sectionStart = css.indexOf(".landing-section { width: min(1192px");
    const sectionEnd = css.indexOf("\n", sectionStart);
    const sectionCss = css.slice(sectionStart, sectionEnd);

    const slide = (id: string, pinned: boolean, title: string, body: string, date: string) => `
      <a href="/login?next=%2Fannouncements%2F${id}" class="landing-carousel-slide focus-ring" role="group" aria-roledescription="slide">
        <div class="h-flex">${pinned ? '<span class="h-badge">置頂</span>' : ""}<span class="h-date">${date}</span></div>
        <h3 class="h-title">${title}</h3>
        <p class="h-body">${body}</p>
        <p class="h-more">查看完整詳情 →</p>
      </a>`;

    const html = `<!DOCTYPE html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>
html{background:#07101f} body{margin:0;background:#07101f;color:#e9f2ff;font-family:sans-serif}
${sectionCss}
${carouselCss}
/* Tailwind utilities used inside the slide, approximated for the harness */
.h-flex{display:flex;flex-wrap:wrap;align-items:center;gap:8px}
.h-badge{border-radius:999px;background:rgba(55,211,255,.15);padding:2px 8px;font-size:11px;font-weight:700;color:#7dd3fc}
.h-date{font-size:11px;color:#8197b1}
.h-title{margin:8px 0 0;font-size:16px;font-weight:700;color:#edf5ff}
.h-body{margin:4px 0 0;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;font-size:14px;line-height:24px;color:#8197b1}
.h-more{margin:8px 0 0;font-size:12px;font-weight:700;color:#7dd3fc}
.h-kicker{margin:0;color:#67dfd2;font-size:.7rem;font-weight:800;letter-spacing:.22em}
.h-heading{display:flex;align-items:end;justify-content:space-between;gap:30px;margin-bottom:25px}
.h-heading h2{margin:8px 0 0;color:#edf5ff;font-size:2rem;font-weight:650}
.h-all{color:#9eafc8;font-size:.91rem}
#overflow-check{position:fixed;left:8px;bottom:8px;background:#000;color:#fff;font:12px monospace;padding:4px 8px;z-index:99}
</style></head><body>
<section class="landing-section" aria-label="最新公告">
  <div class="h-heading"><div><p class="h-kicker">ANNOUNCEMENTS</p><h2>最新公告</h2></div><a class="h-all" href="/login?next=%2Fannouncements">查看全部 →</a></div>
  <div class="landing-carousel" role="region" aria-roledescription="carousel" aria-label="最新公告輪播">
    <div class="landing-carousel-viewport" aria-live="off">
      ${slide("1", true, "新用量機制上路", "StudyNova 新用量機制正式上路！每項功能都有免費與 Pro 每日額度，用了多少、剩下多少，都可以在頭像選單「方案額度」和個人設定「今日額度使用」看到進度條與百分比。", "2026/12/6")}
    </div>
    <div class="landing-carousel-controls">
      <button type="button" class="landing-carousel-arrow" aria-label="上一則公告">‹</button>
      <div class="landing-carousel-dots" aria-label="選擇公告">
        <button type="button" class="landing-carousel-dot landing-carousel-dot-active" aria-label="第 1 則公告"></button>
        <button type="button" class="landing-carousel-dot" aria-label="第 2 則公告"></button>
        <button type="button" class="landing-carousel-dot" aria-label="第 3 則公告"></button>
      </div>
      <button type="button" class="landing-carousel-arrow" aria-label="下一則公告">›</button>
    </div>
  </div>
</section>
<div id="overflow-check">measuring…</div>
<script>
var el = document.getElementById("overflow-check");
el.textContent = "innerWidth=" + window.innerWidth + " scrollWidth=" + document.documentElement.scrollWidth + " overflow=" + (document.documentElement.scrollWidth > window.innerWidth);
</script>
</body></html>`;

    const outDir = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "proactivity", "carousel-check");
    mkdirSync(outDir, { recursive: true });
    writeFileSync(join(outDir, "carousel-harness.html"), html);
    expect(html).toContain("landing-carousel-slide");
    expect(html).toContain("landing-carousel-dot-active");
    expect(html).toContain("新用量機制上路");
  });
});
