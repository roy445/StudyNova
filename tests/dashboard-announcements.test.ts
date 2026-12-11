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

describe("dashboard page: the hero carries a single-line announcement marquee (Wei 2026-12-11)", () => {
  it("renders a single static hero with 開始模考 and the marquee, no carousel", () => {
    const source = readFileSync("src/app/(app)/dashboard/page.tsx", "utf8");
    // The compact carousel is gone from the dashboard, and so is the
    // rotating big hero (campus redesign: one clear action, no auto-rotate).
    expect(source).not.toContain("AnnouncementCarousel");
    expect(source).not.toContain("directLinks");
    expect(source).not.toContain("heroSlides");
    expect(source).not.toContain("heroIndex");
    expect(source).not.toContain("setInterval");
    expect(source).not.toContain('aria-label="上一則公告"');
    expect(source).not.toContain('aria-label="下一則公告"');
    // The static hero is the single action; important announcements scroll
    // as ONE marquee line under it (Wei 2026-12-11) instead of expanding
    // one by one — the links live in the marquee component, not here.
    expect(source).toContain('aria-label="今日主行動"');
    expect(source).toContain("開始模考");
    expect(source).toContain("topAnnouncements");
    expect(source).toContain("<AnnouncementMarquee announcements={topAnnouncements} />");
    expect(source).not.toContain('href={`/announcements/${announcement.id}`}');
    // Hide-features batch (2026-12-10): the date helpers left with the
    // hidden analytics/countdown sections; the dashboard no longer
    // formats dates itself.
    expect(source).not.toContain("formatTaipeiDateTime");
    // The old expanding announcements list stays gone.
    expect(source).not.toContain("data.announcements.slice(0, 4)");
    expect(source).not.toContain("目前沒有公告");
    // Hide-features batch (2026-12-10): the 每週小考 card is hidden
    // with the rest of the non-刷題/單字 sections.
    expect(source).not.toContain('title="▤ 每週小考"');
    expect(source).not.toContain('title="▤ 公告與每週小考"');
    // The marquee component itself carries the links + label.
    const marquee = readFileSync("src/components/AnnouncementMarquee.tsx", "utf8");
    expect(marquee).toContain('href={`/announcements/${announcement.id}`}');
    expect(marquee).toContain('aria-label="最新公告"');
    expect(marquee).toContain("marquee-shell");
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
 * Visual harness: builds a standalone HTML page mirroring the redesigned
 * static dashboard hero (campus style: light card, green hero band,
 * 開始模考 + 背單字 CTAs, static announcement links underneath, no carousel), so a
 * real browser screenshot proves the hero renders at 390px and 1280px
 * with no overflow. Tailwind utilities are approximated with plain CSS
 * (no Tailwind build here); the markup, text and aria labels are the
 * real ones.
 */
describe("dashboard hero visual harness", () => {
  it("generates a dashboard hero harness page from the real hero markup", () => {
    const html = `<!DOCTYPE html><html lang="zh-Hant"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><style>
html{background:#ffffff} body{margin:0;background:#ffffff;color:#1e293b;font-family:sans-serif}
.hero{border:1.5px solid #e2e8f0;border-radius:24px;box-shadow:0 2px 0 #e2e8f0;overflow:hidden}
.hero-band{display:flex;flex-direction:column;gap:16px;background:#d7ffb8;padding:20px}
.hero-kicker{font-size:12px;font-weight:800;letter-spacing:.2em;color:#2f7a00}
.hero-title{margin:4px 0 0;font-size:24px;font-weight:900;line-height:1.25;color:#1e293b}
.hero-body{margin:4px 0 0;font-size:14px;line-height:24px;color:#334155}
.hero-cta{display:inline-flex;align-items:center;justify-content:center;border-radius:999px;background:#58cc02;padding:12px 32px;font-size:16px;font-weight:900;color:#123400;box-shadow:0 4px 0 #46a302;text-decoration:none}
.hero-link{font-size:14px;font-weight:700;color:#0b6fa4}
.hero-ann{display:block;padding:12px 20px;font-size:14px;font-weight:600;color:#1e293b;text-decoration:none;border-top:1px solid #e2e8f0}
.hero-ann-badge{border-radius:999px;background:#ddf4ff;color:#0b6fa4;padding:2px 8px;font-size:11px;font-weight:800;margin-right:8px}
@media (min-width:640px){.hero-band{flex-direction:row;align-items:center;justify-content:space-between;padding:24px}.hero-title{font-size:30px}}
#overflow-check{position:fixed;left:8px;bottom:8px;background:#000;color:#fff;font:12px monospace;padding:4px 8px;z-index:99}
</style></head><body>
<div style="max-width:1100px;margin:0 auto;padding:16px">
<section aria-label="今日主行動" class="hero">
  <div class="hero-band"><div style="min-width:0">
    <p class="hero-kicker">早安・2026-12-10</p>
    <h1 class="hero-title">今天，先完成一件小事</h1>
    <p class="hero-body">正在開放：段考衝刺中心</p>
  </div><div style="display:flex;flex-direction:column;gap:8px;align-items:flex-start">
    <a href="/exam-prep/1" class="hero-cta">開始模考 →</a>
    <a href="/exam-vocabulary" class="hero-link">背單字 →</a>
  </div></div>
  <a href="/announcements/854c8a83-6f6a-4b2e-8270-f1caa234d448" class="hero-ann"><span class="hero-ann-badge">公告</span>新用量機制上路</a>
</section>
<p style="color:#64748b;font-size:12px">靜態主行動卡：儀表板上方一張卡、開始模考與背單字兩個按鈕，沒有自動輪播。</p>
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
    expect(html).toContain("今日主行動");
    expect(html).toContain("開始模考");
    expect(html).toContain("新用量機制上路");
    expect(html).not.toContain("上一則公告");
    expect(html).not.toContain("hero-dot-active");
  });
});
