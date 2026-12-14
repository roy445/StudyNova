import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import {
  announcementCategoryLabel,
  announcementExcerpt,
  announcementImportanceLabel,
  announcementTypeLabel,
  formatAnnouncementDate,
  isImportantAnnouncement,
  linkifyAnnouncementBody,
  resolveAnnouncementCta,
  safeAnnouncementUrl,
} from "@/lib/announcement-display";
import {
  canViewAnnouncement,
  filterAnnouncementsForViewer,
  publicAnnouncement,
} from "@/server/announcement-visibility";

const NOW = new Date("2026-12-14T17:00:00+08:00");
const live = {
  status: "published",
  showHome: true,
  audience: "all",
  audienceIds: [] as string[],
  startsAt: new Date("2026-12-14T09:00:00+08:00"),
  endsAt: null as Date | null,
};
const student = { userId: "u1", isPro: false, role: "student", groupIds: ["g1"] };
const pro = { userId: "u2", isPro: true, role: "student", groupIds: [] as string[] };
const admin = { userId: "a1", isPro: false, role: "admin", groupIds: [] as string[] };

describe("announcement visibility: guest vs logged-in vs audience", () => {
  it("guest can read showHome=true audience=all only", () => {
    expect(canViewAnnouncement(live, null, NOW)).toBe(true);
    expect(canViewAnnouncement({ ...live, showHome: false }, null, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, audience: "pro" }, null, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, audience: "users", audienceIds: ["u1"] }, null, NOW)).toBe(false);
  });

  it("logged-in student reads non-home announcements, pro audience is gated", () => {
    expect(canViewAnnouncement({ ...live, showHome: false }, student, NOW)).toBe(true);
    expect(canViewAnnouncement({ ...live, audience: "pro" }, student, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, audience: "pro" }, pro, NOW)).toBe(true);
    expect(canViewAnnouncement({ ...live, audience: "pro" }, admin, NOW)).toBe(true);
  });

  it("users/group audiences match by id", () => {
    expect(canViewAnnouncement({ ...live, audience: "users", audienceIds: ["u1"] }, student, NOW)).toBe(true);
    expect(canViewAnnouncement({ ...live, audience: "users", audienceIds: ["u9"] }, student, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, audience: "group", audienceIds: ["g1"] }, student, NOW)).toBe(true);
    expect(canViewAnnouncement({ ...live, audience: "group", audienceIds: ["g9"] }, student, NOW)).toBe(false);
  });

  it("draft/scheduled/expired hidden from everyone; homeOnly applies guest rules even when logged in", () => {
    expect(canViewAnnouncement({ ...live, status: "draft" }, admin, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, startsAt: new Date("2026-12-15T00:00:00+08:00") }, student, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, endsAt: new Date("2026-12-14T10:00:00+08:00") }, student, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, showHome: false }, student, NOW, { homeOnly: true })).toBe(false);
    expect(canViewAnnouncement({ ...live, audience: "pro" }, pro, NOW, { homeOnly: true })).toBe(false);
  });

  it("unknown audience never leaks public", () => {
    expect(canViewAnnouncement({ ...live, audience: "everybody" }, student, NOW)).toBe(false);
    expect(canViewAnnouncement({ ...live, audience: "everybody" }, null, NOW)).toBe(false);
  });

  it("filter + public projection strips internal fields", () => {
    const rows = [live, { ...live, showHome: false }, { ...live, audience: "pro" }];
    expect(filterAnnouncementsForViewer(rows, null, NOW)).toHaveLength(1);
    expect(filterAnnouncementsForViewer(rows, student, NOW)).toHaveLength(2);
    const pub = publicAnnouncement({ ...live, id: "x", title: "t", createdBy: "secret", notify: true });
    expect(pub).not.toHaveProperty("audienceIds");
    expect(pub).not.toHaveProperty("createdBy");
    expect(pub).not.toHaveProperty("notify");
  });
});

describe("announcement labels are Chinese, importance is honest", () => {
  it("category/type codes translate, unknown codes do not print raw English", () => {
    expect(announcementCategoryLabel("general")).toBe("一般公告");
    expect(announcementCategoryLabel("feature")).toBe("新功能");
    expect(announcementCategoryLabel("activity")).toBe("活動");
    expect(announcementCategoryLabel("whatever")).toBe("一般公告");
    expect(announcementTypeLabel("release")).toBe("版本更新");
    expect(announcementTypeLabel("maintenance")).toBe("系統維護");
  });

  it("only pinned/high/critical say 重要公告", () => {
    expect(announcementImportanceLabel({ importance: "normal" })).toBe("公告");
    expect(announcementImportanceLabel({ importance: "low" })).toBe("一般公告");
    expect(announcementImportanceLabel({ importance: "high" })).toBe("重要公告");
    expect(announcementImportanceLabel({ importance: "critical" })).toBe("重要公告");
    expect(announcementImportanceLabel({ importance: "normal", pinned: true })).toBe("重要公告");
    expect(isImportantAnnouncement({ importance: "normal" })).toBe(false);
  });
});

describe("CTA resolution and URL safety", () => {
  it("ctaUrl wins over link; link is the fallback", () => {
    expect(resolveAnnouncementCta({ link: "/weekly", ctaUrl: "/faq?open=x", ctaLabel: "教學" })?.href).toBe("/faq?open=x");
    expect(resolveAnnouncementCta({ link: "/weekly", ctaUrl: "", ctaLabel: "" })?.href).toBe("/weekly");
  });

  it("default /dashboard without a label shows no button; with a label it shows", () => {
    expect(resolveAnnouncementCta({ link: "/dashboard", ctaLabel: "" })).toBeNull();
    expect(resolveAnnouncementCta({ link: "/dashboard", ctaLabel: "回首頁" })?.label).toBe("回首頁");
  });

  it("dangerous schemes are rejected", () => {
    expect(safeAnnouncementUrl("javascript:alert(1)")).toBeNull();
    expect(safeAnnouncementUrl("data:text/html,hi")).toBeNull();
    expect(safeAnnouncementUrl("//evil.example")).toBeNull();
    expect(safeAnnouncementUrl("https://example.com/a")).toBe("https://example.com/a");
    expect(safeAnnouncementUrl("/faq?open=reinstall")).toBe("/faq?open=reinstall");
    expect(resolveAnnouncementCta({ link: "javascript:alert(1)", ctaLabel: "點我" })).toBeNull();
  });
});

describe("body linkify, excerpt, dates", () => {
  it("URLs become links and trailing punctuation stays text", () => {
    const segments = linkifyAnnouncementBody("開啟 https://study-nova-psi.vercel.app ，重新加入主畫面。");
    const url = segments.find((s) => s.kind === "url");
    expect(url).toMatchObject({ href: "https://study-nova-psi.vercel.app" });
    expect(segments.map((s) => s.text).join("")).toContain("，重新加入主畫面。");
  });

  it("excerpt strips markdown and URLs", () => {
    expect(announcementExcerpt("## 標題\n**重點** [教學](https://example.com) https://x.example/a")).not.toContain("**");
    expect(announcementExcerpt("## 標題\n**重點** [教學](https://example.com)")).toContain("教學");
    expect(announcementExcerpt("看 https://example.com/very/long")).not.toContain("https://");
  });

  it("invalid dates render empty, valid dates use Taipei time", () => {
    expect(formatAnnouncementDate("not-a-date")).toBe("");
    expect(formatAnnouncementDate(null)).toBe("");
    expect(formatAnnouncementDate("2026-12-14T09:00:00+08:00")).toContain("2026");
  });
});

describe("announcement pages: guest route and honest badges (source)", () => {
  it("detail and list live outside the (app) login gate", () => {
    expect(existsSync("src/app/announcements/[id]/page.tsx")).toBe(true);
    expect(existsSync("src/app/announcements/page.tsx")).toBe(true);
    expect(existsSync("src/app/(app)/announcements/[id]/page.tsx")).toBe(false);
    expect(existsSync("src/app/(app)/announcements/page.tsx")).toBe(false);
  });

  it("detail page has no hardcoded 重要公告 / VERSION UPDATE / nested button", () => {
    const source = readFileSync("src/components/AnnouncementDetail.tsx", "utf8");
    expect(source).not.toContain("VERSION UPDATE");
    expect(source).not.toContain("<Badge tone=\"cyan\">重要公告</Badge>");
    expect(source).not.toMatch(/<Link[^>]*>\s*<Button/);
    expect(source).toContain("announcementImportanceLabel");
    expect(source).toContain("resolveAnnouncementCta");
    expect(source).toContain("回公告列表");
  });

  it("list page has no hardcoded 重要更新 badge or stale version", () => {
    const source = readFileSync("src/components/AnnouncementList.tsx", "utf8");
    expect(source).not.toContain("重要更新");
    expect(source).not.toContain("v1.2.0");
    expect(source).toContain("announcementExcerpt");
  });

  it("carousel links guests straight to the detail page", () => {
    const source = readFileSync("src/components/AnnouncementCarousel.tsx", "utf8");
    expect(source).toContain("directLinks = true");
    const landing = readFileSync("src/app/LandingPageClient.tsx", "utf8");
    expect(landing).not.toContain("/login?next=%2Fannouncements");
  });

  it("public API enforces visibility and projects fields", () => {
    const source = readFileSync("src/server/routes/social-routes.ts", "utf8");
    expect(source).toContain("canViewAnnouncement(row, viewer, now)");
    expect(source).toContain("filterAnnouncementsForViewer");
    expect(source).toContain("publicAnnouncement");
  });
});
