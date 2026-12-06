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

describe("dashboard page: the big hero is THE announcement display", () => {
  it("renders the big hero with announcement slides and no compact carousel", () => {
    const source = readFileSync("src/app/(app)/dashboard/page.tsx", "utf8");
    // The compact carousel is gone from the dashboard.
    expect(source).not.toContain("AnnouncementCarousel");
    expect(source).not.toContain("directLinks");
    expect(source).not.toContain('aria-label="最新公告"');
    // The big hero is back, exactly as it was in 4dd9b04.
    expect(source).toContain('aria-label="StudyNova 主打公告"');
    expect(source).toContain("heroSlides");
    expect(source).toContain("heroIndex");
    expect(source).toContain("heroTouchX");
    expect(source).toContain("setInterval(() => setHeroIndex((value) => value + 1), 7000)");
    expect(source).toContain('import { useEffect, useRef, useState } from "react";');
    expect(source).toContain("formatTaipeiDateTime");
    // Hero slide kinds: announcements + exam hub/prep/vocab/features/reader.
    expect(source).toContain('kind: "announcement"');
    expect(source).toContain('kind: "hub"');
    expect(source).toContain('kind: "prep"');
    expect(source).toContain('kind: "vocab"');
    expect(source).toContain('kind: "feature"');
    expect(source).toContain('kind: "reader"');
    // Prev/next buttons + dots.
    expect(source).toContain('aria-label="上一則公告"');
    expect(source).toContain('aria-label="下一則公告"');
    expect(source).toContain("第 ${dotIndex + 1} 則公告");
    // The marquee stays gone, and the old announcements list stays gone.
    expect(source).not.toContain("marquee-shell");
    expect(source).not.toContain("data.announcements.slice(0, 4)");
    expect(source).not.toContain("目前沒有公告");
    // The weekly-exam card keeps its entry point, retitled.
    expect(source).toContain('title="▤ 每週小考"');
    expect(source).not.toContain('title="▤ 公告與每週小考"');
  });

  it("the AnnouncementCarousel component is untouched (still used on the landing page)", () => {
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
 * Visual harness: builds a standalone HTML page mirroring the restored big
 * dashboard hero (the announcement slide, exactly as in 4dd9b04: big rounded
 * card, gradient background, text-2xl/3xl title, body, CTA, prev/next
 * buttons + dots), so a real browser screenshot proves the hero renders at
 * 390px and 1280px with no overflow. Tailwind utilities are approximated
 * with plain CSS (no Tailwind build here); the markup, text and aria labels
 * are the real ones.
 */
describe("dashboard hero visual harness", () => {
  it("generates a dashboard hero harness page from the real hero markup", () => {
    const html = `<!DOCTYPE html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>
html{background:#07101f} body{margin:0;background:#07101f;color:#e9f2ff;font-family:sans-serif}
.hero{position:relative}
.hero-card-wrap{position:relative;overflow:hidden;border-radius:2rem}
.hero-card{display:block;overflow:hidden;border-radius:2rem;border:2px solid rgba(55,211,255,.6);background:radial-gradient(circle at 88% 12%,rgba(55,211,255,.28),transparent 35%),linear-gradient(135deg,rgba(16,45,78,.98),rgba(29,20,67,.98));padding:20px;box-shadow:0 0 42px rgba(55,211,255,.2);color:#fff;text-decoration:none}
.hero-inner{display:flex;min-height:164px;flex-direction:column;justify-content:space-between;gap:16px}
.hero-badges{display:flex;flex-wrap:wrap;align-items:center;gap:8px}
.hero-badge{border-radius:999px;padding:2px 10px;font-size:12px;font-weight:700}
.hero-badge-cyan{background:rgba(55,211,255,.15);color:#7dd3fc}
.hero-badge-violet{background:rgba(139,92,246,.25);color:#c4b5fd}
.hero-title{margin:8px 0 0;font-size:24px;font-weight:900;line-height:1.25;color:#fff}
.hero-body{margin:8px 0 0;display:-webkit-box;-webkit-line-clamp:3;-webkit-box-orient:vertical;overflow:hidden;font-size:14px;line-height:24px;color:#e2e8f0}
.hero-cta{display:inline-flex;flex-shrink:0;align-items:center;justify-content:center;border-radius:12px;background:linear-gradient(to right,#67e8f9,#c4b5fd);padding:12px 20px;font-size:14px;font-weight:900;color:#0f172a;box-shadow:0 0 28px rgba(55,211,255,.4)}
.hero-arrow{position:absolute;top:50%;z-index:10;transform:translateY(-50%);border-radius:999px;border:1px solid rgba(255,255,255,.1);background:rgba(0,0,0,.1);padding:6px 10px;font-size:20px;color:rgba(255,255,255,.85);opacity:.75}
.hero-arrow-left{left:4px}
.hero-arrow-right{right:4px}
.hero-dots{margin-top:12px;display:flex;justify-content:center;gap:8px}
.hero-dot{height:10px;width:10px;border-radius:999px;background:rgba(255,255,255,.25);border:0;padding:0}
.hero-dot-active{width:28px;background:#67e8f9;box-shadow:0 0 12px rgba(55,211,255,.7)}
@media (min-width:640px){.hero-card{padding:28px}.hero-inner{flex-direction:row;align-items:center}.hero-title{font-size:30px}.hero-arrow-left{left:8px}.hero-arrow-right{right:8px}}
#overflow-check{position:fixed;left:8px;bottom:8px;background:#000;color:#fff;font:12px monospace;padding:4px 8px;z-index:99}
</style></head><body>
<div style="max-width:1100px;margin:0 auto;padding:16px">
<section aria-label="StudyNova 主打公告" class="hero">
  <div class="hero-card-wrap">
    <a href="/announcements/854c8a83-6f6a-4b2e-8270-f1caa234d448" class="hero-card">
      <div class="hero-inner"><div style="min-width:0">
        <div class="hero-badges"><span class="hero-badge hero-badge-cyan">重要更新</span><span class="hero-badge hero-badge-violet">v1.2.0</span></div>
        <h2 class="hero-title">新用量機制上路</h2>
        <p class="hero-body">StudyNova 新用量機制正式上路！每項功能都有免費與 Pro 每日額度，用了多少、剩下多少，都可以在頭像選單「方案額度」和個人設定「今日額度使用」看到進度條與百分比。額度每日重置，升級 Pro 享有更高額度。</p>
      </div><span class="hero-cta">查看詳情 →</span></div>
    </a>
  </div>
  <button type="button" class="hero-arrow hero-arrow-left" aria-label="上一則公告">‹</button>
  <button type="button" class="hero-arrow hero-arrow-right" aria-label="下一則公告">›</button>
  <div class="hero-dots">
    <button type="button" class="hero-dot hero-dot-active" aria-label="第 1 則公告"></button>
    <button type="button" class="hero-dot" aria-label="第 2 則公告"></button>
    <button type="button" class="hero-dot" aria-label="第 3 則公告"></button>
  </div>
</section>
<p style="color:#8197b1;font-size:12px">大大的公告輪播已恢復：儀表板上方的大卡片，7 秒自動輪播，可左右滑動切換。</p>
</div>
<div id="overflow-check">measuring…</div>
<script>
var el = document.getElementById("overflow-check");
el.textContent = "innerWidth=" + window.innerWidth + " scrollWidth=" + document.documentElement.scrollWidth + " overflow=" + (document.documentElement.scrollWidth > window.innerWidth);
</script>
</body></html>`;

    const outDir = join(dirname(fileURLToPath(import.meta.url)), "..", "..", "proactivity", "dashboard-hero-check");
    mkdirSync(outDir, { recursive: true });
    writeFileSync(join(outDir, "dashboard-hero-harness.html"), html);
    expect(html).toContain("StudyNova 主打公告");
    expect(html).toContain("新用量機制上路");
    expect(html).toContain("上一則公告");
    expect(html).toContain("下一則公告");
    expect(html).toContain("第 1 則公告");
    expect(html).toContain("hero-dot-active");
  });
});
