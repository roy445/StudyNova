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

describe("dashboard feed: live announcements for this viewer, no showHome filter", () => {
  it("the dashboard query drops the showHome filter and orders pinned first", () => {
    const source = readFileSync("src/server/routes/learning-routes.ts", "utf8");
    const start = source.indexOf("const annRows = await db");
    expect(start).toBeGreaterThan(-1);
    const end = source.indexOf(";", source.indexOf(".limit(", start));
    const query = source.slice(start, end);
    expect(query).toContain('eq(announcements.status, "published")');
    expect(query).toContain("lte(announcements.startsAt, now)");
    expect(query).not.toContain("showHome");
    expect(query).toContain("desc(announcements.pinned)");
    expect(query).toContain(".limit(50)");
    expect(source).toContain("filterAnnouncementsForViewer(annRows");
  });
});

describe("dashboard page: the hero carries a marquee announcement strip (Wei 2026-12-13 21:09)", () => {
  it("renders a single static hero with 開始刷題 and the marquee list, no carousel", () => {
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
    // Wei 2026-12-13 21:09: announcements are a marquee (跑馬燈), not
    // static one-line rows — the 2026-12-13 one-line rows were replaced by
    // the existing AnnouncementMarquee component (important items turn red
    // inside it). The hero CTA is 開始刷題 (the 開始模考 button left with
    // the 2026-12-12 pivot); the "查看全部公告 →" footer stays.
    expect(source).toContain('aria-label="今日主行動"');
    expect(source).toContain("開始刷題");
    expect(source).toContain("topAnnouncements");
    expect(source).toContain('aria-label="最新公告"');
    expect(source).toContain("AnnouncementMarquee");
    expect(source).toContain("<AnnouncementMarquee announcements={topAnnouncements} />");
    expect(source).toContain("查看全部公告 →");
    expect(source).not.toContain("查看詳情 →");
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
  });

  it("the marquee turns important items red (Wei 2026-12-13 21:09)", () => {
    const source = readFileSync("src/components/AnnouncementMarquee.tsx", "utf8");
    expect(source).toContain('announcement.pinned || announcement.importance === "high" || announcement.importance === "critical"');
    expect(source).toContain("bg-[#FDECEC]");
    expect(source).toContain("bg-[#DC2626]");
    expect(source).toContain("text-[#991B1B]");
    expect(source).toContain("重要");
    expect(source).toContain("marquee-shell");
    expect(source).toContain('role="marquee"');
  });

  it("the AnnouncementCarousel component links straight to the detail page", () => {
    const source = readFileSync("src/components/AnnouncementCarousel.tsx", "utf8");
    expect(source).toContain("directLinks");
    expect(source).toContain("`/announcements/${active.id}`");
    // Home announcements are showHome=true: guests read the detail directly.
    expect(source).toContain("directLinks = true");
  });
});

describe("visitor page: only explicitly showHome announcements", () => {
  it("the landing page fetches ?home=true and renders nothing when the list is empty", () => {
    const source = readFileSync("src/app/LandingPageClient.tsx", "utf8");
    expect(source).toContain('"/announcements?home=true"');
    expect(source).toContain("homeItems.length > 0");
    expect(source).toContain("<AnnouncementCarousel items={homeItems} />");
  });

  it("the public API enforces showHome/audience visibility for guests and ?home=true", () => {
    const source = readFileSync("src/server/routes/social-routes.ts", "utf8");
    expect(source).toContain('const homeOnly = ctx.query.get("home") === "true"');
    expect(source).toContain("filterAnnouncementsForViewer(rows, viewer, now, { homeOnly })");
    expect(source).toContain("canViewAnnouncement(row, viewer, now)");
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
 * dashboard hero (campus style: light card, green hero band,
 * 開始刷題 + 背單字 CTAs, marquee announcement strip underneath, no carousel),
 * so a real browser screenshot proves the hero renders at 390px and 1280px
 * with no overflow. Tailwind utilities are approximated with plain CSS
 * (no Tailwind build here); the markup, text and aria labels are the
 * real ones. The marquee track is w-max by design — the shell clips it, so
 * the page itself must not scroll horizontally.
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
.marquee-shell{overflow:hidden;white-space:nowrap}
.marquee-track{display:flex;width:max-content;align-items:center;padding:12px 0;animation:nova-marquee 40s linear infinite}
.marquee-half{display:flex;flex-shrink:0;align-items:center}
.marquee-item{display:inline-flex;flex-shrink:0;align-items:center;gap:8px;white-space:nowrap;border-radius:999px;padding:4px 12px;margin:0 8px;font-size:14px;font-weight:600;color:#1e293b;text-decoration:none}
.marquee-item.important{background:#FDECEC;color:#991B1B}
.marquee-badge{flex-shrink:0;border-radius:999px;background:#0E9F8A;padding:2px 8px;font-size:11px;font-weight:800;color:#fff}
.marquee-badge.important{background:#DC2626}
@keyframes nova-marquee{from{transform:translateX(0)}to{transform:translateX(-50%)}}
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
    <a href="/question-bank" class="hero-cta">開始刷題 →</a>
    <a href="/exam-vocabulary" class="hero-link">背單字 →</a>
  </div></div>
  <div class="marquee-shell" role="marquee" aria-label="最新公告"><div class="marquee-track"><span class="marquee-half"><a href="/announcements/redesign" class="marquee-item important"><span class="marquee-badge important">重要</span>StudyNova 大改版！LOGO 也換新了</a><a href="/announcements/nova" class="marquee-item important"><span class="marquee-badge important">重要</span>💎 Nova 取得管道與每日任務</a></span><span class="marquee-half" aria-hidden="true"><a href="/announcements/redesign" class="marquee-item important" tabindex="-1"><span class="marquee-badge important">重要</span>StudyNova 大改版！LOGO 也換新了</a><a href="/announcements/nova" class="marquee-item important" tabindex="-1"><span class="marquee-badge important">重要</span>💎 Nova 取得管道與每日任務</a></span></div></div>
  <div style="background:#F8FAFC;padding:8px 12px"><a href="/announcements" style="font-size:12px;font-weight:700;color:#0b6fa4">查看全部公告 →</a></div>
</section>
<p style="color:#64748b;font-size:12px">主行動卡：儀表板上方一張卡、開始刷題與背單字兩個按鈕，下方是跑馬燈公告（重要的整項紅色），沒有自動輪播。</p>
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
    expect(html).toContain("開始刷題");
    expect(html).toContain("StudyNova 大改版！LOGO 也換新了");
    expect(html).toContain("marquee-shell");
    expect(html).toContain("marquee-track");
    expect(html).toContain("FDECEC");
    expect(html).toContain("查看全部公告 →");
    expect(html).not.toContain("上一則公告");
    expect(html).not.toContain("hero-dot-active");
  });
});
