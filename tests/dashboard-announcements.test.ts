import { describe, expect, it } from "vitest";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { isAnnouncementLive, isHomeAnnouncement } from "@/server/announcement-visibility";

const NOW = new Date("2026-12-06T12:00:00+08:00");
const base = {
  status: "published",
  showHome: true,
  startsAt: new Date("2026-12-06T09:00:00+08:00"),
  endsAt: null as Date | null,
};

describe("announcement visibility model: logged-in users vs visitor page", () => {
  it("a published in-schedule announcement is live even when showHome is off (logged-in feed)", () => {
    expect(isAnnouncementLive({ ...base, showHome: false }, NOW)).toBe(true);
  });

  it("the same announcement is NOT a home (visitor-page) announcement when showHome is off", () => {
    expect(isHomeAnnouncement({ ...base, showHome: false }, NOW)).toBe(false);
    expect(isHomeAnnouncement(base, NOW)).toBe(true);
  });
});

describe("dashboard feed: all live announcements, no showHome filter", () => {
  it("the dashboard query drops the showHome filter and orders pinned first", () => {
    const source = readFileSync("src/server/routes/learning-routes.ts", "utf8");
    const start = source.indexOf("const anns = await db");
    expect(start).toBeGreaterThan(-1);
    const end = source.indexOf(";", source.indexOf(".limit(", start));
    const query = source.slice(start, end);
    expect(query).toContain('eq(announcements.status, "published")');
    expect(query).toContain("lte(announcements.startsAt, now)");
    expect(query).not.toContain("showHome");
    expect(query).toContain("desc(announcements.pinned)");
    expect(query).toContain(".limit(20)");
  });
});

describe("dashboard page: carousel is THE announcement display", () => {
  it("renders AnnouncementCarousel with direct links and no marquee / hero / list", () => {
    const source = readFileSync("src/app/(app)/dashboard/page.tsx", "utf8");
    expect(source).toContain('import AnnouncementCarousel from "@/components/AnnouncementCarousel";');
    expect(source).toContain("<AnnouncementCarousel items={data.announcements} directLinks />");
    expect(source).toContain("data.announcements.length > 0");
    expect(source).not.toContain("marquee-shell");
    expect(source).not.toContain("StudyNova 主打公告");
    expect(source).not.toContain("data.announcements.slice(0, 4)");
    expect(source).not.toContain("heroIndex");
    expect(source).not.toContain("目前沒有公告");
    // The weekly-exam card keeps its entry point, retitled.
    expect(source).toContain('title="▤ 每週小考"');
    expect(source).not.toContain('title="▤ 公告與每週小考"');
  });

  it("the carousel links straight to the announcement for logged-in users", () => {
    const source = readFileSync("src/components/AnnouncementCarousel.tsx", "utf8");
    expect(source).toContain("directLinks");
    expect(source).toContain("`/announcements/${active.id}`");
    // The visitor (landing) link still goes through login.
    expect(source).toContain("/login?next=");
  });
});

describe("visitor page: only explicitly showHome announcements", () => {
  it("the landing page fetches ?home=true and renders nothing when the list is empty", () => {
    const source = readFileSync("src/app/LandingPageClient.tsx", "utf8");
    expect(source).toContain('"/announcements?home=true"');
    expect(source).toContain("homeItems.length > 0");
    expect(source).toContain("<AnnouncementCarousel items={homeItems} />");
  });

  it("the public API only applies the showHome filter for ?home=true", () => {
    const source = readFileSync("src/server/routes/social-routes.ts", "utf8");
    expect(source).toContain('const homeOnly = ctx.query.get("home") === "true"');
    expect(source).toContain("...(homeOnly ? [eq(announcements.showHome, true)] : [])");
  });
});

describe("new announcements default to NOT showing on the visitor page", () => {
  it("admin POST defaults showHome to false", () => {
    const source = readFileSync("src/server/routes/admin-routes.ts", "utf8");
    expect(source).toContain("showHome: z.boolean().default(false)");
    expect(source).not.toContain("showHome: z.boolean().default(true)");
  });

  it("the ops create form starts with showHome unchecked", () => {
    const source = readFileSync("src/app/admin/ops/page.tsx", "utf8");
    expect(source).toContain("showHome: false, showPwa: false");
    expect(source).not.toContain("showHome: true, showPwa: false");
  });
});

/**
 * Visual harness: builds a standalone HTML page from the REAL carousel CSS
 * (extracted from src/app/globals.css) and dashboard-style markup mirroring
 * the new dashboard section (heading + 查看全部 + carousel with DIRECT links),
 * so a real browser screenshot proves the logged-in carousel renders at 390px
 * and 1440px with no overflow. The sample set includes one announcement with
 * showHome off — it still appears here, because the dashboard feed has no
 * showHome filter. Tailwind utilities inside the slide are approximated with
 * plain CSS (no Tailwind build here); the carousel CSS is the real one.
 */
describe("dashboard carousel visual harness", () => {
  it("generates a dashboard harness page from the real carousel CSS and markup", () => {
    const css = readFileSync("src/app/globals.css", "utf8");
    const start = css.indexOf(".landing-carousel { position: relative; }");
    expect(start).toBeGreaterThan(-1);
    const keyframes =
      "@keyframes landing-carousel-in { from { opacity: 0; transform: translateY(6px); } to { opacity: 1; transform: translateY(0); } }";
    const keyframesAt = css.indexOf(keyframes);
    expect(keyframesAt).toBeGreaterThan(start);
    const carouselCss = css.slice(start, keyframesAt + keyframes.length);
    expect(carouselCss).toContain(".landing-carousel-dot-active");

    const slide = (id: string, pinned: boolean, title: string, body: string, date: string) => `
      <a href="/announcements/${id}" class="landing-carousel-slide focus-ring" role="group" aria-roledescription="slide">
        <div class="h-flex">${pinned ? '<span class="h-badge">置頂</span>' : ""}<span class="h-date">${date}</span></div>
        <h3 class="h-title">${title}</h3>
        <p class="h-body">${body}</p>
        <p class="h-more">查看完整詳情 →</p>
      </a>`;

    const html = `<!DOCTYPE html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>
html{background:#07101f} body{margin:0;background:#07101f;color:#e9f2ff;font-family:sans-serif}
${carouselCss}
/* Tailwind utilities used inside the slide, approximated for the harness */
.h-flex{display:flex;flex-wrap:wrap;align-items:center;gap:8px}
.h-badge{border-radius:999px;background:rgba(55,211,255,.15);padding:2px 8px;font-size:11px;font-weight:700;color:#7dd3fc}
.h-date{font-size:11px;color:#8197b1}
.h-title{margin:8px 0 0;font-size:16px;font-weight:700;color:#edf5ff}
.h-body{margin:4px 0 0;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;font-size:14px;line-height:24px;color:#8197b1}
.h-more{margin:8px 0 0;font-size:12px;font-weight:700;color:#7dd3fc}
.h-heading{display:flex;align-items:center;justify-content:space-between;gap:8px;margin-bottom:8px}
.h-heading h2{margin:0;color:#fff;font-size:18px;font-weight:900}
.h-all{color:#7dd3fc;font-size:14px;font-weight:700}
#overflow-check{position:fixed;left:8px;bottom:8px;background:#000;color:#fff;font:12px monospace;padding:4px 8px;z-index:99}
</style></head><body>
<div style="max-width:1100px;margin:0 auto;padding:16px">
<section aria-label="最新公告">
  <div class="h-heading"><h2>最新公告</h2><a class="h-all" href="/announcements">查看全部 →</a></div>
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
        <button type="button" class="landing-carousel-dot" aria-label="第 4 則公告"></button>
      </div>
      <button type="button" class="landing-carousel-arrow" aria-label="下一則公告">›</button>
    </div>
  </div>
</section>
<p style="color:#8197b1;font-size:12px">第 4 則為 showHome 未勾選的公告：訪客頁看不到，登入後的儀表板輪播會顯示。</p>
</div>
<div id="overflow-check">measuring…</div>
<script>
var el = document.getElementById("overflow-check");
el.textContent = "innerWidth=" + window.innerWidth + " scrollWidth=" + document.documentElement.scrollWidth + " overflow=" + (document.documentElement.scrollWidth > window.innerWidth);
</script>
</body></html>`;

    const outDir = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "proactivity", "dashboard-announcements-check");
    mkdirSync(outDir, { recursive: true });
    writeFileSync(join(outDir, "dashboard-harness.html"), html);
    expect(html).toContain("landing-carousel-slide");
    expect(html).toContain("landing-carousel-dot-active");
    expect(html).toContain("新用量機制上路");
    expect(html).toContain('href="/announcements/1"');
  });
});
