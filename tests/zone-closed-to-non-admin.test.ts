import { describe, expect, it } from "vitest";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { isAdminRole } from "../src/lib/is-admin";

const root = process.cwd();
const read = (rel: string) => readFileSync(resolve(root, rel), "utf8");

/**
 * Temporary closure (Wei 2026-12-10): the IELTS / TOEIC zones are
 * admin-only until they are finished. Non-admins (including logged-out
 * visitors who reach the URL) see an honest 尚未完成 state everywhere
 * the zones appear, and cannot enter them; admins (owner `roy` included)
 * use the zones normally. No fake content, no fake progress, no launch
 * date or countdown anywhere in the closure.
 */
describe("zone closure: shared admin-role check", () => {
  it("isAdminRole admits admin/owner (and the legacy uppercase variants) only", () => {
    for (const role of ["admin", "owner", "ADMIN", "SUPER_ADMIN"]) expect(isAdminRole(role)).toBe(true);
    for (const role of ["student", "tester", "", null, undefined]) expect(isAdminRole(role)).toBe(false);
  });

  it("src/server/auth.ts reuses the shared helper (single source of truth)", () => {
    const auth = read("src/server/auth.ts");
    expect(auth).toContain('import { isAdminRole } from "@/lib/is-admin";');
    expect(auth).toContain("export { isAdminRole };");
    expect(auth).not.toMatch(/return role === "admin" \|\| role === "owner"/);
  });
});

describe("zone closure: server-side gate on the zone pages", () => {
  it("each zone has its own server layout that gates on the session role", () => {
    for (const zone of ["ielts", "toeic"]) {
      const layout = read(`src/app/(zones)/${zone}/layout.tsx`);
      expect(layout).toContain("getSession");
      expect(layout).toContain("isAdminRole");
      expect(layout).toContain(`<ZoneNotReady zone="${zone}"`);
      expect(layout).toContain("{children}");
      expect(layout).not.toContain("redirect(");
    }
  });

  it("the shared (zones) layout still sends logged-out visitors to /login first", () => {
    const layout = read("src/app/(zones)/layout.tsx");
    expect(layout).toContain("getSession");
    expect(layout).toContain('redirect("/login")');
  });

  it("ZoneNotReady is honest: 尚未完成，敬請期待 — no date, countdown or progress", () => {
    const component = read("src/components/ZoneNotReady.tsx");
    expect(component).toContain("專區尚未完成，敬請期待");
    // Title is `{zoneName} 專區尚未完成` with zoneName = IELTS / TOEIC.
    expect(component).toContain("{zoneName} 專區尚未完成");
    expect(component).toContain('const zoneName = isIelts ? "IELTS" : "TOEIC";');
    expect(component).toContain('href="/dashboard"');
    expect(component).toContain("返回首頁");
    expect(component).not.toMatch(/倒數|倒計時|即將推出|上線日期|預計|進度|完成度/);
  });

  it("ZoneNotReady keeps the zone shell look (one teal pill for both zones, logo)", () => {
    const component = read("src/components/ZoneNotReady.tsx");
    expect(component).toContain("/ielts-zone-logo.webp");
    expect(component).toContain("/toeic-zone-logo.webp");
    expect(component).toContain('const pillClass = "border-[#0e9f8a] bg-[#d9f2ee] text-[#0b7a6b]";');
    expect(component).not.toContain("cyan");
    expect(component).not.toContain("violet");
  });

  it("no zone content, questions or quotas were changed by the closure", () => {
    // The gate lives only in layouts + the new component; the zone pages
    // themselves are untouched.
    expect(read("src/app/(zones)/ielts/page.tsx")).not.toContain("ZoneNotReady");
    expect(read("src/app/(zones)/toeic/page.tsx")).not.toContain("ZoneNotReady");
  });
});

describe("zone closure: zone APIs are admin-only", () => {
  const zoneRouteFiles = [
    "src/server/routes/listening-routes.ts",
    "src/server/routes/zone-reading-routes.ts",
    "src/server/routes/zone-assistant-routes.ts",
    "src/server/routes/zone-pk-routes.ts",
    "src/server/routes/ielts-toeic-admin-routes.ts",
    "src/server/routes/speaking-routes.ts",
  ];

  it("every route in the zone API files requires admin (no auth: user left)", () => {
    for (const file of zoneRouteFiles) {
      const source = read(file);
      expect(source, file).not.toContain('auth: "user"');
      expect(source, file).toContain('auth: "admin"');
    }
  });

  it("the router enforces auth: admin through requireAdmin (isAdminRole)", () => {
    const router = read("src/server/router.ts");
    expect(router).toContain('if (def.auth === "admin") user = await requireAdmin();');
    const auth = read("src/server/auth.ts");
    expect(auth).toContain("isAdminRole(user.role)");
  });

  it("general reading/material routes were NOT swept into the closure", () => {
    const reading = read("src/server/routes/reading-routes.ts");
    expect(reading).toContain('auth: "user"');
    expect(reading).not.toContain('auth: "admin"');
  });
});

describe("zone closure: dashboard hero + feature grid", () => {
  const dashboard = read("src/app/(app)/dashboard/page.tsx");

  it("dashboard has no 公民 entry at all (pivot 2026-12-12: civics hidden)", () => {
    // Mint rebuild (plan §2.1): the dashboard no longer renders IELTS/TOEIC
    // zone cards and no longer reads /auth/me at all. Pivot 2026-12-12
    // (Wei: 全心全力做英文): the 公民 hub is hidden from the dashboard
    // entirely — the LevelMap node and the recommendation line are both gone
    // (the server-filtered /exam-hubs/available returns no civics hub).
    // The old admin-only reading API is gone, so a non-admin no longer gets
    // a 403 that closes the entry. The server gate on /toeic itself
    // (ZoneNotReady) remains the backstop for the zones.
    expect(dashboard).not.toContain("/auth/me");
    expect(dashboard).not.toContain("isAdminRole");
    expect(dashboard).not.toContain('"/reading/passages?zone=toeic&category=civics"');
    expect(dashboard).not.toContain('href="/toeic"');
    expect(dashboard).not.toContain('hub.formalScope?.subject === "公民"');
    expect(dashboard).not.toContain("civicsHub");
    expect(dashboard).not.toContain("今天不如來刷點");
    expect(dashboard).not.toContain('aria-label="科目複習"');
    expect(dashboard).not.toContain("return subject.open && subject.href ? (");
  });

  it("closed subjects have no LevelMap node at all — the map is English-only (Wei 2026-12-12: 兩個都藏)", () => {
    // Campus redesign: the rotating hero carousel (and its zone slides) was
    // removed; the zone entries now live only in the dashboard feature grid.
    expect(dashboard).not.toContain("heroSlides");
    // No IELTS entry point on the dashboard at all.
    expect(dashboard).not.toContain('href="/ielts"');
    expect(dashboard).not.toContain("grayscale");
    // Fix batch 9: the subject-card grid is gone from the dashboard — the
    // closed branch now lives in LevelMap, as a plain non-link div.
    expect(dashboard).not.toContain('<div key={subject.name} aria-disabled="true"');
    expect(dashboard).not.toContain("opacity-75");
    // Hide 2026-12-12 (Wei: 兩個都藏): closed subjects are dropped in the
    // lib — groupTracks only yields 英文 tracks — so they are not grey
    // nodes any more. Coming-soon rendering still exists, but only for an
    // 英文 hub with no published questions yet.
    const levelMap = read("src/components/LevelMap.tsx");
    expect(levelMap).toContain("coming-soon");
    expect(levelMap).toContain('"題目準備中"');
    expect(levelMap).toContain("opacity-90");
    const lib = read("src/lib/level-map.ts");
    expect(lib).not.toContain("LEVEL_SUBJECT_ORDER");
    expect(lib).toContain('=== "英文"');
    // Pivot 2026-12-12: the recommendation line under the map is gone —
    // the dashboard never looks up a civics hub any more.
    expect(dashboard).not.toContain("civicsHub");
    expect(dashboard).not.toContain("if (!civicsHub");
  });

  it("geography, history and civics are dropped from the map entirely; there are no IELTS/TOEIC zone cards", () => {
    // Hide 2026-12-12 (Wei: 兩個都藏): 地理/歷史/公民 are dropped from
    // the level map entirely (groupTracks filters to 英文), never
    // coming-soon nodes, never fake-locked.
    expect(dashboard).not.toContain('open: false, status: "題目準備中"');
    expect(dashboard).not.toContain("IELTS 專區{!isAdmin &&");
    expect(dashboard).not.toContain("TOEIC 專區{!isAdmin &&");
    const levelMap = read("src/lib/level-map.ts");
    expect(levelMap).not.toContain('LEVEL_SUBJECT_ORDER = ["公民", "地理", "歷史"]');
    expect(levelMap).toContain('if (hub.questionCount <= 0) return "coming-soon";');
  });

  it("DB announcements stay visible as a marquee under the hero (no carousel; Wei 2026-12-13 21:09)", () => {
    expect(dashboard).toContain("topAnnouncements");
    expect(dashboard).toContain('aria-label="最新公告"');
    expect(dashboard).toContain("AnnouncementMarquee");
    expect(dashboard).not.toContain("setInterval");
  });
});

describe("zone closure: 功能總覽 (features page)", () => {
  const features = read("src/app/(app)/features/page.tsx");

  it("features page hides the zones entirely (hide, not reserve): no zone entry, no 尚未完成, no 預留 badge", () => {
    // Hide batch (Wei 2026-12-10): the zones are not listed at all on
    // 功能總覽 — the old greyed-out 尚未完成 treatment is gone with them.
    expect(features).not.toContain('"/ielts"');
    expect(features).not.toContain('"/toeic"');
    expect(features).not.toContain("IELTS 專區");
    expect(features).not.toContain("TOEIC 專區");
    expect(features).not.toContain("尚未完成");
    expect(features).not.toContain("預留");
    expect(features).not.toContain("reserved");
  });

  it("features page shows 題庫大雜燴 and 單字區 to students (vocab restored 2026-12-12)", () => {
    expect(features).toContain('title: "題庫大雜燴"');
    expect(features).toContain('title: "單字區"');
    expect(features).toContain('href: "/question-bank"');
    expect(features).not.toContain('href: "/exam-hubs"');
    expect(features).toContain('href: "/exam-vocabulary"');
  });

  it("admin section stays role-gated via /auth/me", () => {
    expect(features).toContain('useApi<{ user: { role: string } | null }>("/auth/me")');
    expect(features).toContain("isAdminRole(me.data?.user?.role)");
    expect(features).toContain("管理後台");
  });
});

describe("zone closure: every /ielts and /toeic entry point is covered", () => {
  it("neither the dashboard nor the features page links to the zones any more", () => {
    const gated = [
      read("src/app/(app)/dashboard/page.tsx"),
      read("src/app/(app)/features/page.tsx"),
    ];
    // Hide batch (Wei 2026-12-10): the dashboard has no /ielts link at
    // all and no /toeic link either — its 公民 card links to the sprint
    // hub (/exam-hubs/<id>) instead; the features page no longer lists
    // the zones at all, not even as reserved.
    expect(gated[0]).not.toContain('href="/ielts"');
    expect(gated[0]).not.toContain('href="/toeic"');
    expect(gated[0]).not.toContain('"/reading/passages?zone=toeic&category=civics"');
    expect(gated[1]).not.toContain('"/ielts"');
    expect(gated[1]).not.toContain('"/toeic"');
    // No nav, search, invite or PK surface links straight into a zone:
    // ZoneInvite links to /register?ref= (general referral) and only
    // renders inside the gated zone pages; ZonePk rooms are API-gated.
    expect(read("src/components/ZoneInvite.tsx")).not.toContain('href="/ielts"');
    expect(read("src/components/ZoneInvite.tsx")).not.toContain('href="/toeic"');
    expect(read("src/components/AppShell.tsx")).not.toContain("/ielts");
    expect(read("src/components/AppShell.tsx")).not.toContain("/toeic");
    expect(existsSync(resolve(root, "src/app/(app)/ielts/page.tsx"))).toBe(false);
    expect(existsSync(resolve(root, "src/app/(app)/toeic/page.tsx"))).toBe(false);
  });
});
